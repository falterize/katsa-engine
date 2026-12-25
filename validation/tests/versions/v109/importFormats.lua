-- Model file details: OBJ keeps the active material across `g` lines, glTF file references are
-- URIs (`uri%20encoded.bin` is the file `uri encoded.bin`).
local OBJ = require('source.engine.import.formats.obj')
local GLB = require('source.engine.import.formats.glb')

local Module = {}
local FIXTURES = 'validation/tests/fixtures/models/'

function Module.run(self)
    local resources = self.manager.resources:scope()
    local obj = OBJ.load(FIXTURES .. 'usemtlGroups.obj', resources)
    local color = obj.parts[1].material.color
    self:check(
        #obj.parts == 1 and color[1] == 1 and color[2] == 0,
        'An OBJ group after usemtl keeps that material'
    )
    local ok, model = pcall(GLB.load, FIXTURES .. 'uriEncoded.gltf', resources)
    self:check(
        ok and model ~= nil,
        'A percent-encoded glTF buffer URI is decoded: ' .. tostring(ok or model)
    )
    resources:release()
end

return Module
