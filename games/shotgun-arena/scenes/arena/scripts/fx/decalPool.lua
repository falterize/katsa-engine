-- A ring of flat quads that stick to surfaces (bullet holes, blood). Placing one reuses the oldest;
-- each fades out over its last seconds. One pool per texture, because a material never changes.
local DecalPool = { className = 'DecalPool' }
DecalPool.__index = DecalPool

function DecalPool.new(world, texture, count, life, size)
    local self = setmetatable({ items = {}, next = 1, life = life, size = size }, DecalPool)
    for i = 1, count do
        local mesh = world:create('Mesh3D', {
            name = 'Decal',
            shape = 'Quad',
            size = { size, size, 1 },
            castShadow = false,
            receiveShadow = false,
            visible = false,
            lightInfluence = 0.6,
        })
        world:create('SurfaceAppearance3D', {
            colorMap = texture,
            alphaMode = 'Blend',
            pixelate = true,
        }, mesh)
        self.items[i] = { mesh = mesh, age = math.huge }
    end
    return self
end

-- Sticks a decal at `position`, facing along the surface `normal`; `scale` multiplies its size.
function DecalPool:place(position, normal, scale)
    local item = self.items[self.next]
    self.next = self.next % #self.items + 1
    local yaw, pitch = Ballistics.angles(-normal[1], -normal[2], -normal[3])
    local size = self.size * (scale or 1) * (0.8 + math.random() * 0.4)
    local mesh = item.mesh
    mesh.size = { size, size, 1 }
    -- A hair off the surface so it does not flicker against it.
    local lift = 0.008 + math.random() * 0.006
    mesh.position = {
        position[1] + normal[1] * lift,
        position[2] + normal[2] * lift,
        position[3] + normal[3] * lift,
    }
    mesh.rotation = { pitch, yaw, math.random() * 360 }
    mesh.transparency = 0
    mesh.visible = true
    item.age = 0
end

function DecalPool:update(dt)
    local life = self.life
    for _, item in ipairs(self.items) do
        if item.age < life then
            item.age = item.age + dt
            if item.age >= life then
                item.mesh.visible = false
            elseif item.age > life - 3 then
                item.mesh.transparency = (item.age - (life - 3)) / 3
            end
        end
    end
end

function DecalPool:release()
    for _, item in ipairs(self.items) do
        item.mesh:destroy()
    end
end

return DecalPool
