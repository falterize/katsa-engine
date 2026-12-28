package org.katsa.game;

import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.content.ClipData;
import android.content.Context;
import android.content.Intent;
import android.content.pm.ActivityInfo;
import android.content.pm.ApplicationInfo;
import android.content.pm.PackageManager;
import android.graphics.Matrix;
import android.graphics.Rect;
import android.net.Uri;
import android.os.Build;
import android.os.Bundle;
import android.view.MotionEvent;
import android.view.View;
import android.view.ViewGroup;
import android.widget.RelativeLayout;

import java.io.File;
import java.util.Locale;

import org.libsdl.app.SDLActivity;
import org.libsdl.app.SDLSurface;

/**
 * The whole app is SDL's activity. SDL loads the libraries in order and calls SDL_main from the last
 * one (libmain.so, built from native/source/host). The Lua runtime then opens SDL2, OpenAL and
 * the katsa_* libraries again with dlopen; the loader returns the copies loaded here.
 *
 * Render height: phones have far more pixels than their GPUs can fill every frame (a 2460x1080
 * screen on a mid-range Mali). The surface is given a fixed, smaller size and Android scales it to
 * the screen in hardware. Set meta-data `katsa.renderHeight` in the manifest: a height in pixels
 * (default 720) or 0 for the native resolution. Portrait and landscape both work.
 */
public class KatsaActivity extends SDLActivity {
    @Override
    protected String[] getLibraries() {
        return new String[] {
            "SDL2", "openal", "katsa_native", "katsa_box2d", "katsa_net", "main"
        };
    }

    /**
     * SDL divides touch positions by the buffer size, but Android reports them in view pixels. With
     * a fixed buffer smaller than the view that pushes every touch outward (the right side of the
     * screen falls outside 0..1 and the rest is offset), so touches are rescaled to buffer pixels.
     */
    private static final class KatsaSurface extends SDLSurface {
        KatsaSurface(Context context) {
            super(context);
        }

        @Override
        public boolean onTouch(View view, MotionEvent event) {
            Rect frame = getHolder().getSurfaceFrame();
            int viewWidth = getWidth();
            int viewHeight = getHeight();
            if (viewWidth <= 0 || viewHeight <= 0 || frame.width() <= 0) {
                return super.onTouch(view, event);
            }
            MotionEvent scaled = MotionEvent.obtain(event);
            Matrix matrix = new Matrix();
            matrix.setScale((float) frame.width() / viewWidth, (float) frame.height() / viewHeight);
            scaled.transform(matrix);
            boolean handled = super.onTouch(view, scaled);
            scaled.recycle();
            return handled;
        }
    }

    @Override
    protected SDLSurface createSDLSurface(Context context) {
        final KatsaSurface surface = new KatsaSurface(context);
        // A SurfaceView with a fixed buffer size and wrap_content would be measured as big as the
        // buffer; match_parent lets Android stretch the buffer over the whole screen.
        surface.setLayoutParams(new RelativeLayout.LayoutParams(
            ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT));
        // The view's own size is the truth after a rotation (display metrics can still describe the
        // old orientation in onConfigurationChanged), so the buffer is sized from each layout.
        surface.addOnLayoutChangeListener(new View.OnLayoutChangeListener() {
            @Override
            public void onLayoutChange(View v, int left, int top, int right, int bottom,
                                       int oldLeft, int oldTop, int oldRight, int oldBottom) {
                applyRenderSize(surface, right - left, bottom - top);
            }
        });
        return surface;
    }

    /** The short side of the buffer is renderHeight pixels in either orientation. */
    private void applyRenderSize(SDLSurface surface, int width, int height) {
        if (width <= 0 || height <= 0) {
            return;
        }
        int wanted = renderHeight();
        int shortSide = Math.min(width, height);
        if (wanted > 0 && shortSide > wanted) {
            float scale = (float) wanted / shortSide;
            surface.getHolder().setFixedSize(Math.round(width * scale), Math.round(height * scale));
        } else {
            // Native resolution: let the surface follow the view again.
            surface.getHolder().setSizeFromLayout();
        }
    }

    private int renderHeight() {
        try {
            ApplicationInfo info = getPackageManager()
                .getApplicationInfo(getPackageName(), PackageManager.GET_META_DATA);
            Bundle data = info.metaData;
            if (data != null) {
                return data.getInt("katsa.renderHeight", 720);
            }
        } catch (PackageManager.NameNotFoundException ignored) {
        }
        return 720;
    }

    // ---- Orientation (katsa.window.setOrientation; the C side is native/source/host/android.c) ----

    /**
     * Turns the activity to `orientation`, spelled as android:screenOrientation spells it (the
     * names come from source/katsa/core/system/orientations.lua). Returns false for another name.
     */
    public boolean setOrientation(String orientation) {
        final int requested;
        switch (orientation) {
            case "fullUser":
                requested = ActivityInfo.SCREEN_ORIENTATION_FULL_USER;
                break;
            case "sensorLandscape":
                requested = ActivityInfo.SCREEN_ORIENTATION_SENSOR_LANDSCAPE;
                break;
            case "sensorPortrait":
                requested = ActivityInfo.SCREEN_ORIENTATION_SENSOR_PORTRAIT;
                break;
            default:
                return false;
        }
        runOnUiThread(new Runnable() {
            @Override
            public void run() {
                setRequestedOrientation(requested);
            }
        });
        return true;
    }

    // ---- Sharing (katsa.system.shareFile; the C side is native/source/host/android.c) ----

    /** The MIME type of a file, by its extension; receiving apps filter on it. */
    public static String mimeType(String path) {
        String name = path == null ? "" : path.toLowerCase(Locale.ROOT);
        if (name.endsWith(".log") || name.endsWith(".txt")) {
            return "text/plain";
        }
        if (name.endsWith(".json")) {
            return "application/json";
        }
        if (name.endsWith(".csv")) {
            return "text/csv";
        }
        if (name.endsWith(".png")) {
            return "image/png";
        }
        if (name.endsWith(".jpg") || name.endsWith(".jpeg")) {
            return "image/jpeg";
        }
        return "application/octet-stream";
    }

    /**
     * Opens the system share sheet with one file of the app's storage (the save directory). Returns
     * false when the file is outside that storage or missing; the sheet itself opens on the UI
     * thread.
     */
    public boolean shareFile(String path, String title) {
        final Uri uri;
        try {
            File file = new File(path);
            if (!file.isFile()) {
                return false;
            }
            uri = KatsaFileProvider.uriFor(this, file);
        } catch (java.io.IOException problem) {
            return false;
        }
        if (uri == null) {
            return false;
        }
        final Intent send = new Intent(Intent.ACTION_SEND)
            .setType(mimeType(path))
            .putExtra(Intent.EXTRA_STREAM, uri)
            .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION);
        // The grant travels with the ClipData to the app chosen in the sheet.
        send.setClipData(ClipData.newRawUri(null, uri));
        final Intent chooser = Intent.createChooser(send, title);
        runOnUiThread(new Runnable() {
            @Override
            public void run() {
                startActivity(chooser);
            }
        });
        return true;
    }

    // ---- Notifications (katsa.notification; the C side is native/source/host/android.c) ----

    private static final String NOTIFICATION_CHANNEL = "katsa";
    private static final String NOTIFICATION_PERMISSION = "android.permission.POST_NOTIFICATIONS";

    /** kind: 0 information, 1 warning, 2 error. A new notification with the same id replaces the old one. */
    public boolean notifyUser(int id, String title, String text, int kind) {
        if (!notificationPermission(false)) {
            return false;
        }
        NotificationManager manager = (NotificationManager) getSystemService(Context.NOTIFICATION_SERVICE);
        Notification.Builder builder;
        if (Build.VERSION.SDK_INT >= 26) {
            manager.createNotificationChannel(new NotificationChannel(
                NOTIFICATION_CHANNEL, "Katsa", NotificationManager.IMPORTANCE_DEFAULT));
            builder = new Notification.Builder(this, NOTIFICATION_CHANNEL);
        } else {
            builder = new Notification.Builder(this);
        }
        int icon = getApplicationInfo().icon;
        Intent open = new Intent(this, getClass()).setFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP | Intent.FLAG_ACTIVITY_CLEAR_TOP);
        builder.setSmallIcon(icon != 0 ? icon : android.R.drawable.ic_dialog_info)
            .setContentTitle(title)
            .setContentText(text)
            .setStyle(new Notification.BigTextStyle().bigText(text))
            .setAutoCancel(true)
            .setContentIntent(PendingIntent.getActivity(
                this, 0, open, PendingIntent.FLAG_IMMUTABLE | PendingIntent.FLAG_UPDATE_CURRENT));
        if (kind == 2) {
            builder.setPriority(Notification.PRIORITY_HIGH);
        }
        manager.notify(id, builder.build());
        return true;
    }

    public void cancelNotification(int id) {
        ((NotificationManager) getSystemService(Context.NOTIFICATION_SERVICE)).cancel(id);
    }

    /**
     * Whether notifications may be shown. Android 13 and newer need the player's consent: with
     * request set the system dialog opens (the answer comes later, ask again with request false).
     */
    public boolean notificationPermission(boolean request) {
        if (Build.VERSION.SDK_INT >= 33
            && checkSelfPermission(NOTIFICATION_PERMISSION) != PackageManager.PERMISSION_GRANTED) {
            if (request) {
                runOnUiThread(new Runnable() {
                    @Override
                    public void run() {
                        requestPermissions(new String[] { NOTIFICATION_PERMISSION }, 4711);
                    }
                });
            }
            return false;
        }
        return ((NotificationManager) getSystemService(Context.NOTIFICATION_SERVICE)).areNotificationsEnabled();
    }
}
