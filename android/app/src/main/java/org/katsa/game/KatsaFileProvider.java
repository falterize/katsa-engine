package org.katsa.game;

import android.content.ContentProvider;
import android.content.ContentValues;
import android.database.Cursor;
import android.database.MatrixCursor;
import android.net.Uri;
import android.os.ParcelFileDescriptor;
import android.provider.OpenableColumns;

import java.io.File;
import java.io.FileNotFoundException;
import java.io.IOException;

/**
 * Lends files of the app's own storage (the save directory lives there) to the app a person picks
 * in the share sheet (katsa.system.shareFile). Read-only, not exported: another app reads a file
 * only through the one-time grant on the share intent. URIs are
 * content://APPLICATION_ID.files/PATH, PATH relative to getFilesDir().
 */
public class KatsaFileProvider extends ContentProvider {
    /** The authority of this provider in the app `context`. */
    public static String authority(android.content.Context context) {
        return context.getPackageName() + ".files";
    }

    /** The content URI of `file`, or null when it is not inside the app's storage. */
    public static Uri uriFor(android.content.Context context, File file) throws IOException {
        String root = context.getFilesDir().getCanonicalPath() + File.separator;
        String path = file.getCanonicalPath();
        if (!path.startsWith(root)) {
            return null;
        }
        return new Uri.Builder().scheme("content").authority(authority(context))
            .encodedPath("/" + Uri.encode(path.substring(root.length()), "/")).build();
    }

    private File fileFor(Uri uri) throws FileNotFoundException {
        try {
            File root = getContext().getFilesDir().getCanonicalFile();
            File file = new File(root, uri.getPath()).getCanonicalFile();
            if (!file.getPath().startsWith(root.getPath() + File.separator) || !file.isFile()) {
                throw new FileNotFoundException(uri.toString());
            }
            return file;
        } catch (IOException problem) {
            throw new FileNotFoundException(problem.getMessage());
        }
    }

    @Override
    public boolean onCreate() {
        return true;
    }

    @Override
    public ParcelFileDescriptor openFile(Uri uri, String mode) throws FileNotFoundException {
        if (!"r".equals(mode)) {
            throw new FileNotFoundException("Read-only: " + uri);
        }
        return ParcelFileDescriptor.open(fileFor(uri), ParcelFileDescriptor.MODE_READ_ONLY);
    }

    /** Name and size: receiving apps show them and name their copy after the file. */
    @Override
    public Cursor query(Uri uri, String[] projection, String selection, String[] arguments, String order) {
        File file;
        try {
            file = fileFor(uri);
        } catch (FileNotFoundException missing) {
            return null;
        }
        String[] columns = { OpenableColumns.DISPLAY_NAME, OpenableColumns.SIZE };
        MatrixCursor cursor = new MatrixCursor(columns, 1);
        cursor.addRow(new Object[] { file.getName(), file.length() });
        return cursor;
    }

    @Override
    public String getType(Uri uri) {
        return KatsaActivity.mimeType(uri.getPath());
    }

    @Override
    public Uri insert(Uri uri, ContentValues values) {
        throw new UnsupportedOperationException("Read-only provider");
    }

    @Override
    public int delete(Uri uri, String selection, String[] arguments) {
        throw new UnsupportedOperationException("Read-only provider");
    }

    @Override
    public int update(Uri uri, ContentValues values, String selection, String[] arguments) {
        throw new UnsupportedOperationException("Read-only provider");
    }
}
