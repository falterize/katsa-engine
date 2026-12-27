-- Inspector descriptions of the properties of this plugin's nodes. Read by the editor through
-- the propertyHints extension (manifest: extensions = { propertyHints = './hints' }); never
-- loaded by the plugin itself.
return {
    classes = {
        Microphone = {
            device = 'Microphone to record from. Default is the one the system uses.',
            sampleRate = 'Samples per second (mono, 16 bit). 12000 is enough for speech.',
            gain = 'Volume applied to what read() returns.',
            active = 'Record while this is on.',
            level = 'Loudness of the last frame, 0 to 1.',
            status = 'ready, stopped, or why the microphone cannot be used.',
        },
        Webcam = {
            device = 'Webcam to use. Default is the first one the system lists.',
            width = 'Requested picture width in pixels.',
            height = 'Requested picture height.',
            fps = 'Requested frames per second.',
            mirror = 'Flip the picture left to right (a selfie view).',
            active = 'Capture while this is on.',
            actualSize = 'The size the camera really delivers.',
            measuredFps = 'Frames per second received over the last second.',
            status = 'ready, stopped, or why the webcam cannot be used.',
        },
    },
}
