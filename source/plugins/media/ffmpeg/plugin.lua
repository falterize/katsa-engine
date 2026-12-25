return {
    name = 'ffmpeg',
    title = 'FFmpeg video',
    version = '1.0.0',
    description = 'Video formats beyond Ogg Theora for VideoFrame: WebM (VP8/VP9/AV1), MKV, MP4 and '
        .. 'whatever else FFmpeg reads; scene:record writes .webm, .mp4, .mkv and .mov. Windows uses the one-file ffmpeg_merged.dll shipped in the '
        .. 'plugin; Linux and macOS use the installed FFmpeg 5.1 or newer; Android is not supported. Without the plugin '
        .. '.ogv plays on the built-in decoder.',
    requires = {},
    -- Entries for the `videoDecoder` extension point of the video player and the `videoEncoder`
    -- one of scene:record. `preload` lists the modules the worker thread needs; `library` finds
    -- the binaries on the main thread.
    extensions = {
        videoDecoder = {
            ffmpeg = {
                module = './decoder',
                preload = { './binding.libav', './decoder' },
                library = './binding.library',
            },
        },
        videoEncoder = {
            ffmpeg = {
                module = './encoder',
                preload = { './binding.libav', './encoder' },
                library = './binding.library',
                formats = { 'webm', 'mp4', 'mkv', 'mov' },
            },
        },
    },
}
