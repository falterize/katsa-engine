-- multiplayerCars head indicator: webcam thumbnails survive the 1-byte encoding and a fresh
-- picture expires; the microphone over a head is white at rest and fills with yellow by loudness.
local Module = {}

function Module.run(self)
    local WebcamShare = require('game.scenes.multiplayerCars.scripts.game.webcamShare')
    local HeadStatus = require('game.scenes.multiplayerCars.scripts.view.headStatus')

    local frame = katsa.image.newImageData(48, 36)
    for y = 0, 35 do
        for x = 0, 47 do
            frame:setPixel(x, y, 1, 0, 0, 1)
        end
    end
    local bytes = WebcamShare.encode(frame)
    local decoded = katsa.image.newImageData(WebcamShare.WIDTH, WebcamShare.HEIGHT)
    local r, g, b = nil, nil, nil
    self:check(
        #bytes == 432 and WebcamShare.decode(bytes, decoded),
        'A webcam frame shrinks to 24x18 bytes and decodes again'
    )
    r, g, b = decoded:getPixel(5, 5)
    self:check(r == 1 and g == 0 and b == 0, 'A red frame stays red after the 1-byte encoding')
    self:check(not WebcamShare.decode('short', decoded), 'A packet of the wrong size is refused')

    local solid = assert(self.manager:switch(require('game.runtime.application').new, 'objects'))
    local world = solid.root:find('World3D')
    local parent = world:create('Node3D', { name = 'Walker' })
    local status = HeadStatus.new(world, parent, 'Status')
    status:update(0.1, 0, nil, false)
    self:check(not status.fill.visible, 'A silent player shows no yellow fill')
    status:update(0.1, 0.9, nil, true)
    local loud = status.fill.size[3]
    status.shown = 0
    status:update(0.1, 0.2, nil, true)
    self:check(
        status.fill.visible and loud > status.fill.size[3] and status.board.visible,
        'A louder voice fills more of the microphone, and the board appears'
    )
    local image = katsa.graphics.newImage(decoded)
    status:update(0.1, 0, image, true)
    self:check(status.picture.visible, 'The webcam picture shows while it arrives')
    status:update(0.1, 0, nil, true)
    self:check(not status.picture.visible, 'The picture hides when the stream stops')
    for _ = 1, 50 do
        status:update(0.1, 0, nil, false)
    end
    self:check(not status.board.visible, 'A player who has been silent for a while loses the board')
    status:destroy()
    self.manager:switch(require('game.runtime.menu').new)
end

return Module
