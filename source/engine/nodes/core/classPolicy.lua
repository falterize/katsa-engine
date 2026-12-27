local function inheritInitializers(class, instance)
    if class.base then
        inheritInitializers(class.base, instance)
    end
    if rawget(class, 'initialize') then
        class.initialize(instance)
    end
    require('source.engine.nodes.core.extensions').run(class.name, instance)
end
-- Properties a class never reads (spatial ones, or `visible` on nodes that draw nothing and own no
-- children). They do not exist on its nodes: no default value, no
-- inspector row, no clone entry. A plugin class lists its own in `omit = { 'scale', ... }`.
local omit = {
    NavMap3D = {
        'rotation',
        'scale',
        'inheritScale',
        'transparency',
        'layerGroup',
        'shadowGroup',
        'visible',
    },
    NavLink3D = {
        'rotation',
        'scale',
        'inheritScale',
        'transparency',
        'layerGroup',
        'shadowGroup',
        'visible',
    },
    NavArea3D = { 'transparency', 'layerGroup', 'shadowGroup', 'visible' },
    NavObstacle3D = { 'transparency', 'layerGroup', 'shadowGroup', 'visible' },
    Attachment3D = { 'transparency', 'layerGroup', 'shadowGroup' },
    RemoteTransform3D = { 'transparency', 'layerGroup', 'shadowGroup', 'visible' },
    PointLight3D = { 'transparency', 'scale', 'inheritScale', 'rotation' },
    SpotLight3D = { 'transparency', 'scale', 'inheritScale' },
    DirectionalLight3D = { 'transparency', 'scale', 'inheritScale', 'position' },
    Camera3D = { 'transparency', 'scale' },
    Beam3D = { 'position', 'rotation', 'scale', 'inheritScale' },
    Trail3D = { 'position', 'rotation', 'scale', 'inheritScale' },
    NavAgent3D = { 'visible' },
    UIStyler = { 'visible' },
    Camera2D = { 'transparency', 'visible' },
    Attachment2D = { 'transparency' },
    InverseKinematics3D = { 'visible' },
    Bone3D = { 'transparency' },
    AudioListener = { 'transparency', 'scale', 'inheritScale' },
    Sound = { 'transparency', 'scale', 'inheritScale' },
    StorageFolder = { 'replicated', 'replicatedProperties' },
    -- World3D UI is sized with `size`; an independent scale is unsupported.
    BillboardUI = { 'scale' },
    Decal3D = { 'scale' },
    -- A SurfaceUI lies on a face of its adornee: no screen or extents offset.
    SurfaceUI = {
        'offset',
        'offsetWorldSpace',
        'extentsOffset',
        'extentsOffsetWorldSpace',
        'screenPosition',
    },
    Root = { 'visible', 'replicated', 'replicatedProperties' },
}

-- A UI modifier (UICorner, UIStroke, Shader2D) acts on its parent: it has no rectangle, layer
-- group, visibility or drawing order of its own (a class that declares one itself keeps it:
-- Shader2D's zIndex orders the shaders on a node).
local modifierOmits = {
    'visible',
    'zIndex',
    'layoutStatus',
    'position',
    'size',
    'anchorPoint',
    'relativeTo',
    'sizeRelativeTo',
    'positionRelativeTo',
    'layerGroup',
}

local cache = setmetatable({}, { __mode = 'k' })

-- The set of omitted property names of a class (own list, plugin list and ancestors').
local function omitted(class)
    local set = class and cache[class]
    if set then
        return set
    end
    set = {}
    local node = class
    while node do
        for _, list in ipairs({ omit[node.name] or {}, rawget(node, 'omit') or {} }) do
            for _, key in ipairs(list) do
                set[key] = true
            end
        end
        node = node.base
    end
    if class and class.modifier then
        for _, key in ipairs(modifierOmits) do
            set[key] = true
        end
    end
    if class then
        cache[class] = set
    end
    return set
end

return { initialize = inheritInitializers, omitted = omitted }
