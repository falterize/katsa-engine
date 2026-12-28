/*
 * The host on Android, where it is built as libmain.so (android/app/src/main/cpp/CMakeLists.txt).
 *
 * SDLActivity loads libmain.so and calls SDL_main (SDL.h renames main). The game archive is the
 * APK asset ASSET_NAME; the Lua runtime reads archives by path, so the asset is copied once to
 * internal storage and that copy becomes the image. stdout/stderr are forwarded to logcat.
 */
#if defined(__ANDROID__)

#include <stdint.h>
#include <stdio.h>
#include <string.h>

#include <android/log.h>
#include <jni.h>
#include <fcntl.h>
#include <pthread.h>
#include <signal.h>
#include <unistd.h>
#include <unwind.h>
#include <dlfcn.h>
#include <ucontext.h>

#include <SDL.h>

#include "host.h"

#define ASSET_NAME "game.katsa"
#define LOG_TAG "katsa"

/* Large enough to copy and compare the asset quickly, small enough for the stack. */
#define CHUNK_SIZE 65536

void host_report(const char* message, const char* detail) {
    __android_log_print(ANDROID_LOG_ERROR, LOG_TAG, "%s%s", message, detail ? detail : "");
}

/* ---------------------------------------------------------------------------------------------- */
/* stdout / stderr -> logcat                                                                      */
/* ---------------------------------------------------------------------------------------------- */

/* Thread body: reads the pipe in blocks and writes every complete line (or every 1023 bytes of a
 * longer one) to logcat. Runs for the lifetime of the process. Reading a byte per call cost a
 * system call per character, and a reader that falls behind fills the pipe and blocks the game's
 * writes. */
static void* forward_log(void* argument) {
    int pipe_read = (int)(intptr_t)argument;
    char line[1024];
    char block[4096];
    size_t used = 0;
    ssize_t got;
    while ((got = read(pipe_read, block, sizeof block)) > 0) {
        for (ssize_t i = 0; i < got; i++) {
            char c = block[i];
            if (c != '\n') {
                line[used++] = c;
            }
            /* A full buffer is written out and the byte that filled it is kept, not dropped. */
            if (c == '\n' || used == sizeof line - 1) {
                line[used] = '\0';
                __android_log_write(ANDROID_LOG_INFO, LOG_TAG, line);
                used = 0;
            }
        }
    }
    return NULL;
}

void host_android_redirect_output(void) {
    int fds[2];
    if (pipe(fds) != 0) {
        return; /* output stays invisible, the game still runs */
    }
    dup2(fds[1], STDOUT_FILENO);
    dup2(fds[1], STDERR_FILENO);
    setvbuf(stdout, NULL, _IOLBF, 0);
    setvbuf(stderr, NULL, _IONBF, 0);
    pthread_t thread;
    pthread_create(&thread, NULL, forward_log, (void*)(intptr_t)fds[0]);
    pthread_detach(thread);
}

/* ---------------------------------------------------------------------------------------------- */
/* Native crash report                                                                            */
/* ---------------------------------------------------------------------------------------------- */

/* A fault in native code kills the process before Lua can log anything. The handler writes the
 * signal, the fault address and a raw backtrace to a file in internal storage; the next start
 * moves it into the crash log (Session.start). Only async-signal-safe calls are used. */
static char crash_path[512];
static int crash_fd = -1;
static char breadcrumbs[2][192];

char* host_android_breadcrumb(int slot, size_t* size) {
    *size = sizeof breadcrumbs[0];
    return breadcrumbs[slot & 1];
}

static void crash_write(const char* text) {
    write(crash_fd, text, strlen(text));
}

static void crash_hex(const char* label, uintptr_t value) {
    char out[64];
    size_t n = 0;
    while (*label) {
        out[n++] = *label++;
    }
    out[n++] = '0';
    out[n++] = 'x';
    for (int shift = (int)sizeof(uintptr_t) * 8 - 4; shift >= 0; shift -= 4) {
        out[n++] = "0123456789abcdef"[(value >> shift) & 15];
    }
    out[n++] = '\n';
    write(crash_fd, out, n);
}

/* One address of the report: the address, then the library that holds it, the offset inside that
 * library (what addr2line or ndk-stack takes) and the nearest exported symbol. dladdr is not on the
 * async-signal-safe list, but it only reads the loader's tables; the process is lost anyway, and
 * without library names the report cannot be resolved (the GPU driver, libc and libmain.so share
 * the address space). */
static void crash_address(const char* label, uintptr_t pc) {
    crash_hex(label, pc);
    Dl_info info;
    if (pc && dladdr((void*)pc, &info) && info.dli_fname) {
        crash_write("      in ");
        crash_write(info.dli_fname);
        crash_hex(" +", pc - (uintptr_t)info.dli_fbase);
        if (info.dli_sname) {
            crash_write("      near ");
            crash_write(info.dli_sname);
            crash_hex(" +", pc - (uintptr_t)info.dli_saddr);
        }
    }
}

static _Unwind_Reason_Code crash_frame(struct _Unwind_Context* context, void* argument) {
    int* count = (int*)argument;
    uintptr_t pc = _Unwind_GetIP(context);
    if (pc && *count < 48) {
        crash_address("  pc ", pc);
        (*count)++;
    }
    return *count < 48 ? _URC_NO_REASON : _URC_END_OF_STACK;
}

static void crash_handler(int signal_number, siginfo_t* info, void* context) {
    /* Opened here, not at install: Session.start deletes the previous run's report file. */
    crash_fd = open(crash_path, O_WRONLY | O_CREAT | O_APPEND, 0600);
    if (crash_fd >= 0) {
        crash_write("native crash: signal ");
        crash_hex("", (uintptr_t)signal_number);
        crash_hex("code ", (uintptr_t)info->si_code);
        crash_hex("fault address ", (uintptr_t)info->si_addr);
        /* The faulting instruction and its caller come from the interrupted context: the unwind
         * below starts inside this handler and may not get past the signal frame. */
#if defined(__aarch64__)
        const ucontext_t* interrupted = (const ucontext_t*)context;
        crash_address("faulting pc ", (uintptr_t)interrupted->uc_mcontext.pc);
        crash_address("return address (lr) ", (uintptr_t)interrupted->uc_mcontext.regs[30]);
#elif defined(__arm__)
        const ucontext_t* interrupted = (const ucontext_t*)context;
        crash_address("faulting pc ", (uintptr_t)interrupted->uc_mcontext.arm_pc);
        crash_address("return address (lr) ", (uintptr_t)interrupted->uc_mcontext.arm_lr);
#else
        (void)context;
#endif
        /* The buffers end in a NUL Lua never overwrites (it copies at most size - 1 bytes). */
        crash_write("engine phase: ");
        crash_write(breadcrumbs[0]);
        crash_write("\nlast shader: ");
        crash_write(breadcrumbs[1]);
        crash_write("\nbacktrace:\n");
        int count = 0;
        _Unwind_Backtrace(crash_frame, &count);
        fsync(crash_fd);
    }
    /* Restore the default action and re-raise so Android still records the tombstone. */
    signal(signal_number, SIG_DFL);
    raise(signal_number);
}

const char* host_android_install_crash_handler(void) {
    const char* base = SDL_AndroidGetInternalStoragePath();
    if (!base) {
        return NULL;
    }
    snprintf(crash_path, sizeof crash_path, "%s/native-crash.txt", base);
    struct sigaction action;
    memset(&action, 0, sizeof action);
    action.sa_sigaction = crash_handler;
    action.sa_flags = SA_SIGINFO;
    sigemptyset(&action.sa_mask);
    const int signals[] = {SIGSEGV, SIGBUS, SIGILL, SIGFPE, SIGABRT, SIGTRAP};
    for (size_t i = 0; i < sizeof signals / sizeof signals[0]; i++) {
        sigaction(signals[i], &action, NULL);
    }
    return crash_path;
}

/* ---------------------------------------------------------------------------------------------- */
/* The archive: APK asset -> internal storage                                                     */
/* ---------------------------------------------------------------------------------------------- */

/* True when the copy at `path` has exactly the asset's bytes. Streams both files in chunks
 * instead of loading them, so a large game does not cost twice its size in memory. */
static int asset_matches(const char* path) {
    static unsigned char asset_chunk[CHUNK_SIZE], copy_chunk[CHUNK_SIZE];
    FILE* copy = fopen(path, "rb");
    SDL_RWops* asset = SDL_RWFromFile(ASSET_NAME, "rb");
    int same = copy && asset;
    while (same) {
        size_t count = SDL_RWread(asset, asset_chunk, 1, CHUNK_SIZE);
        if (fread(copy_chunk, 1, count, copy) != count
            || memcmp(asset_chunk, copy_chunk, count) != 0) {
            same = 0;
        }
        if (count < CHUNK_SIZE) {
            /* End of the asset: the copy must end here too. */
            same = same && fread(copy_chunk, 1, 1, copy) == 0;
            break;
        }
    }
    if (copy) {
        fclose(copy);
    }
    if (asset) {
        SDL_RWclose(asset);
    }
    return same;
}

static int copy_asset(const char* path) {
    static unsigned char chunk[CHUNK_SIZE];
    SDL_RWops* asset = SDL_RWFromFile(ASSET_NAME, "rb");
    FILE* copy = fopen(path, "wb");
    int ok = asset && copy;
    size_t count;
    while (ok && (count = SDL_RWread(asset, chunk, 1, CHUNK_SIZE)) > 0) {
        if (fwrite(chunk, 1, count, copy) != count) {
            ok = 0;
        }
    }
    if (copy && fclose(copy) != 0) {
        ok = 0; /* a full disk may only show up when the copy is flushed */
    }
    if (asset) {
        SDL_RWclose(asset);
    }
    return ok;
}

int host_load_image(HostImage* image, const char* argv0) {
    (void)argv0;
    const char* storage = SDL_AndroidGetInternalStoragePath();
    if (!storage) {
        host_report("katsa: no internal storage", NULL);
        return 0;
    }
    snprintf(image->path, sizeof image->path, "%s/" ASSET_NAME, storage);
    /* An unchanged copy is kept, which makes every start after the first one cheap. */
    if (!asset_matches(image->path) && !copy_asset(image->path)) {
        host_report("katsa: cannot copy the game archive from assets/" ASSET_NAME, NULL);
        return 0;
    }
    return host_read_image_file(image);
}

/* ---------------------------------------------------------------------------------------------- */
/* Notifications and sharing: methods of KatsaActivity                                            */
/* ---------------------------------------------------------------------------------------------- */

/* Calls an instance method of the activity from the game thread. The method is looked up on the
 * activity's own class: FindClass on a native thread would not see the app's classes. */
static jmethodID activity_method(JNIEnv* env, jobject activity, const char* name, const char* signature) {
    jclass type = (*env)->GetObjectClass(env, activity);
    jmethodID method = (*env)->GetMethodID(env, type, name, signature);
    (*env)->DeleteLocalRef(env, type);
    if ((*env)->ExceptionCheck(env)) {
        (*env)->ExceptionClear(env);
        return NULL;
    }
    return method;
}

int katsa_android_notify(int id, const char* title, const char* text, int kind) {
    JNIEnv* env = (JNIEnv*)SDL_AndroidGetJNIEnv();
    jobject activity = (jobject)SDL_AndroidGetActivity();
    int shown = 0;
    if (env && activity) {
        jmethodID method = activity_method(env, activity, "notifyUser", "(ILjava/lang/String;Ljava/lang/String;I)Z");
        if (method) {
            jstring java_title = (*env)->NewStringUTF(env, title);
            jstring java_text = (*env)->NewStringUTF(env, text);
            shown = (*env)->CallBooleanMethod(env, activity, method, (jint)id, java_title, java_text, (jint)kind);
            if ((*env)->ExceptionCheck(env)) {
                (*env)->ExceptionClear(env);
                shown = 0;
            }
            (*env)->DeleteLocalRef(env, java_title);
            (*env)->DeleteLocalRef(env, java_text);
        }
    }
    if (activity) {
        (*env)->DeleteLocalRef(env, activity);
    }
    return shown;
}

void katsa_android_cancel_notification(int id) {
    JNIEnv* env = (JNIEnv*)SDL_AndroidGetJNIEnv();
    jobject activity = (jobject)SDL_AndroidGetActivity();
    if (env && activity) {
        jmethodID method = activity_method(env, activity, "cancelNotification", "(I)V");
        if (method) {
            (*env)->CallVoidMethod(env, activity, method, (jint)id);
            if ((*env)->ExceptionCheck(env)) {
                (*env)->ExceptionClear(env);
            }
        }
    }
    if (activity) {
        (*env)->DeleteLocalRef(env, activity);
    }
}

int katsa_android_share_file(const char* path, const char* title) {
    JNIEnv* env = (JNIEnv*)SDL_AndroidGetJNIEnv();
    jobject activity = (jobject)SDL_AndroidGetActivity();
    int shared = 0;
    if (env && activity) {
        jmethodID method = activity_method(env, activity, "shareFile", "(Ljava/lang/String;Ljava/lang/String;)Z");
        if (method) {
            jstring java_path = (*env)->NewStringUTF(env, path);
            jstring java_title = (*env)->NewStringUTF(env, title);
            shared = (*env)->CallBooleanMethod(env, activity, method, java_path, java_title);
            if ((*env)->ExceptionCheck(env)) {
                (*env)->ExceptionClear(env);
                shared = 0;
            }
            (*env)->DeleteLocalRef(env, java_path);
            (*env)->DeleteLocalRef(env, java_title);
        }
    }
    if (activity) {
        (*env)->DeleteLocalRef(env, activity);
    }
    return shared;
}

int katsa_android_set_orientation(const char* orientation) {
    JNIEnv* env = (JNIEnv*)SDL_AndroidGetJNIEnv();
    jobject activity = (jobject)SDL_AndroidGetActivity();
    int applied = 0;
    if (env && activity) {
        jmethodID method = activity_method(env, activity, "setOrientation", "(Ljava/lang/String;)Z");
        if (method) {
            jstring java_orientation = (*env)->NewStringUTF(env, orientation);
            applied = (*env)->CallBooleanMethod(env, activity, method, java_orientation);
            if ((*env)->ExceptionCheck(env)) {
                (*env)->ExceptionClear(env);
                applied = 0;
            }
            (*env)->DeleteLocalRef(env, java_orientation);
        }
    }
    if (activity) {
        (*env)->DeleteLocalRef(env, activity);
    }
    return applied;
}

int katsa_android_notification_permission(int request) {
    JNIEnv* env = (JNIEnv*)SDL_AndroidGetJNIEnv();
    jobject activity = (jobject)SDL_AndroidGetActivity();
    int allowed = 0;
    if (env && activity) {
        jmethodID method = activity_method(env, activity, "notificationPermission", "(Z)Z");
        if (method) {
            allowed = (*env)->CallBooleanMethod(env, activity, method, (jboolean)(request != 0));
            if ((*env)->ExceptionCheck(env)) {
                (*env)->ExceptionClear(env);
                allowed = 0;
            }
        }
    }
    if (activity) {
        (*env)->DeleteLocalRef(env, activity);
    }
    return allowed;
}

#endif
