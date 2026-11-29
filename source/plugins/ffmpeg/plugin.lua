return {
    name = 'ffmpeg',
    title = 'FFmpeg video',
    version = '1.0.0',
    description = 'Video formats beyond Ogg Theora for VideoFrame: WebM (VP8/VP9/AV1), MKV, MP4 and '
        .. 'whatever else FFmpeg reads. Windows uses the one-file katsa_video.dll shipped in the '
        .. 'plugin; Linux and macOS use the installed FFmpeg 5.1 or newer. Without the plugin '
        .. '.ogv plays on the built-in decoder.',
    requires = {},
    -- Registers a decoder with the video player (source/engine/video/decoder.lua). `preload` lists
    -- the modules the decoder thread needs; `library` finds the binaries on the main thread.
    videoDecoders = {
        ffmpeg = {
            module = './decoder',
            preload = { './libav', './decoder' },
            library = './library',
        },
    },
}
