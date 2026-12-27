return {
    name = 'mediaDevices',
    title = 'Microphones and webcams',
    version = '1.0.0',
    description = 'Lists, selects and opens microphones and webcams from one place: device names '
        .. 'with hot-plug detection, microphone capture with gain and level, webcam frames as '
        .. 'ImageData and textures, plus the Microphone and Webcam nodes with a device dropdown. '
        .. 'Microphones use OpenAL capture on every desktop system; webcams use V4L2 on Linux '
        .. '(Windows and macOS have no webcam backend yet). `enableTestDevices` adds a test tone '
        .. 'and a test pattern for machines without hardware.',
    requires = {},
    nodes = {
        Microphone = './nodes.microphone',
        Webcam = './nodes.webcam',
    },
    -- Descriptions of the properties, for the editor's Inspector (plugins/extensions.lua).
    extensions = { propertyHints = './hints' },
}
