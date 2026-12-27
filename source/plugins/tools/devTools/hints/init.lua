-- Descriptions the Inspector shows for properties: editor text only, so it lives in this plugin
-- and not in the engine. The manifest offers it as the propertyHints extension; the Inspector
-- reads every enabled plugin's (engine/editor/inspectors/hints.lua). Shape of a hints module:
--   classes  { ClassName = { property = 'text' } }; a subclass inherits its base class entries
--   settings { SettingsKind = { property = 'text' } } (Environment sections, input panels)
--   keys     { property = 'text' } shared by every class that has the property
--   rows     { name = 'text' } for the Inspector's own rows (tags, attributes ...)
local Common = require('./common')

local sections = {
    require('./core'),
    require('./spatial'),
    require('./render'),
    require('./lighting'),
    require('./physics'),
    require('./animation'),
    require('./effects'),
    require('./audio'),
    require('./interaction'),
    require('./ui'),
}
local classes = {}
for _, section in ipairs(sections) do
    for class, entries in pairs(section) do
        local merged = classes[class] or {}
        for key, text in pairs(entries) do
            assert(not merged[key], 'Hint ' .. class .. '.' .. key .. ' is listed twice')
            merged[key] = text
        end
        classes[class] = merged
    end
end

return {
    classes = classes,
    settings = require('./settings'),
    keys = Common.keys,
    rows = {
        embeddedMap = 'Replace with a project image path; an empty path removes this map.',
        replicatedProperties = 'Properties the server sends to every client, for example: '
            .. 'position, size, color.',
        tags = 'Tags separated by commas (Node:find({ tag = ... })). #shader-<group> binds a '
            .. 'Shader3D/Shader2D to the nodes carrying the same tag.',
        attribute = 'Attribute: a named value stored on this node (Node:setAttribute).',
        addAttribute = 'name = value adds or changes an attribute (true, false, a number, '
            .. '"1, 2, 3" for a vector, or text); name: node adds an empty node slot; name = '
            .. '(nothing) removes it.',
        blendShape = 'Blend shape weight, usually 0..1 (Blender Shape Key value).',
    },
}
