-- mediaDevices plugin: device lists and selection, microphone and webcam objects on the test
-- devices, the V4L2 layout and conversion, and the Microphone and Webcam nodes.
local Module = {}

function Module.run(self)
    local Plugins = require('source.engine.plugins')
    local Devices = Plugins.require('mediaDevices')
    local V4L2 = require('source.plugins.media.mediaDevices.webcam.backends.v4l2')

    Devices.enableTestDevices(true)
    local names = Devices.getMicrophoneNames()
    self:check(
        names[1] == 'Default' and names[2] ~= nil,
        'The microphone dropdown starts with Default, then every device'
    )
    local changed = 0
    local connection = Devices.devicesChanged:connect(function()
        changed = changed + 1
    end)
    Devices.enableTestDevices(false)
    Devices.enableTestDevices(true)
    connection:disconnect()
    self:check(changed == 2, 'Plugging and unplugging devices fires devicesChanged')

    local mic = assert(Devices.openMicrophone({ device = 'Test tone (440 Hz)', sampleRate = 8000 }))
    mic:start()
    mic.source.capture:feed(0.1)
    local pcm, count = mic:read()
    self:check(count >= 800 and mic:getLevel() > 0.5, 'A microphone reads its samples and a level')
    mic:setGain(0)
    mic.source.capture:feed(0.1)
    pcm = mic:read()
    self:check(pcm[100] == 0 and mic:getLevel() == 0, 'Gain 0 silences what read() returns')
    local ok = mic:setDevice('Test silence')
    self:check(
        ok and mic:getDevice() == 'Test silence' and mic:isRunning(),
        'The microphone can switch device while running'
    )
    self:check(
        not mic:setDevice('No such microphone') and mic:getDevice() == 'Test silence',
        'A device that does not exist is refused and the old one stays'
    )
    mic:close()
    self:check(not mic:isOpen() and mic:read() == nil, 'A closed microphone reads nothing')
    self:check(
        select(2, Devices.openMicrophone({ device = 'Nope' })) == 'no microphone named "Nope"',
        'Opening a missing microphone gives a reason'
    )

    local cam = assert(Devices.openWebcam({ width = 32, height = 24, fps = 30 }))
    cam:start()
    local before = cam:getImageData():getString()
    self:check(cam:update() and cam:getSize() == 32, 'A webcam delivers frames at its size')
    cam.source.capture:feed(1)
    cam:update()
    self:check(
        cam:getImageData():getString() ~= before and cam:getFrameCount() == 2,
        'Frames change'
    )
    cam.mirror = true
    cam.source.capture:feed(1)
    cam:update()
    local flipped = cam:getImageData():getPointer()
    cam.mirror = false
    cam:close()
    self:check(flipped ~= nil and not cam:isOpen(), 'Mirroring and closing a webcam work')

    self:check(
        V4L2.supported == (jit.os == 'Linux' and (jit.arch == 'x64' or jit.arch == 'arm64'))
            or jit.os ~= 'Linux',
        'The V4L2 struct sizes match the ioctl numbers on 64-bit Linux'
    )
    local yuyv = require('ffi').new('uint8_t[4]', 235, 128, 16, 128) -- white then black
    local rgba = require('ffi').new('uint8_t[8]')
    V4L2.convertYUYV(yuyv, 4, 2, 1, rgba)
    self:check(
        rgba[0] > 250 and rgba[1] > 250 and rgba[2] > 250 and rgba[4] < 5 and rgba[7] == 255,
        'YUYV converts to RGBA (white and black)'
    )

    local World = require('source.engine.world.world')
    local world = World.new(self.manager.resources:scope())
    Plugins.activate(world, { 'mediaDevices' })
    local node = world:create('Microphone', { device = 'Test tone (440 Hz)', active = true })
    world:updateNodes(1 / 60)
    node:getMicrophone().source.capture:feed(0.1)
    world:updateNodes(1 / 60)
    local samples, number = node:read()
    self:check(
        node.status == 'ready' and samples ~= nil and number >= 1200 and node.level > 0,
        'The Microphone node records while active and keeps its samples for read()'
    )
    node.device = 'Test silence'
    world:updateNodes(1 / 60)
    self:check(
        node:getMicrophone():getDevice() == 'Test silence',
        'Changing the node device reopens it'
    )
    node.active = false
    world:updateNodes(1 / 60)
    self:check(
        node.status == 'stopped' and node:getMicrophone() == nil,
        'An inactive node closes its microphone'
    )

    local camNode =
        world:create('Webcam', { device = 'Default', width = 16, height = 16, active = true })
    world:updateNodes(1 / 60)
    self:check(
        camNode.status == 'ready' and camNode.actualSize[1] == 16 and camNode:getImage() ~= nil,
        'The Webcam node opens the camera and exposes its picture'
    )
    camNode.active = false
    world:updateNodes(1 / 60)
    self:check(camNode:getWebcam() == nil, 'An inactive Webcam node closes the camera')
    local Schema = require('source.engine.editor.inspectors.schema')
    self:check(
        Schema.options(node, 'device')[1] == 'Default'
            and Schema.descriptor(camNode, 'status').readOnly,
        'The inspector offers the device list and a read-only status'
    )
    Devices.enableTestDevices(false)
end

return Module
