local Flipbook = require('../flipbook')
local Describe = require('../../../core.util.describe')
local FlipbookXml = {}
local entities = { amp = '&', lt = '<', gt = '>', quot = '"', apos = "'" }
local rootKeys = {
    version = true,
    image = true,
    columns = true,
    rows = true,
    frameWidth = true,
    frameHeight = true,
    pixelate = true,
    initial = true,
}
local animationKeys = { name = true, fps = true, loop = true }
local frameKeys = { index = true }

local function attributes(text, allowed)
    local values, position = {}, 1
    while text:sub(position):find('%S') do
        local key, quote, value, finish = text:sub(position)
            :match([[^%s*([%a_][%w_:%-]*)%s*=%s*(['"])(.-)%2()]])
        assert(key and allowed[key], 'Flipbook XML: unknown or malformed attribute')
        if not (values[key] == nil) then
            error('Flipbook XML: duplicate attribute ' .. key)
        end
        value = value:gsub('&([^;]+);', function(entity)
            return assert(entities[entity], 'Flipbook XML: unsupported entity ' .. entity)
        end)
        values[key], position = value, position + finish - 1
    end
    return values
end

local function integer(value, name, minimum)
    local number = tonumber(value)
    if not (number and number >= minimum and number < math.huge and number % 1 == 0) then
        error('Flipbook XML: invalid ' .. name)
    end
    return number
end

local function boolean(value, default)
    if value == nil then
        return default
    end
    if not (value == 'true' or value == 'false') then
        error('Flipbook XML: expected true or false, got ' .. Describe.value(value))
    end
    return value == 'true'
end

-- A strict animation-manifest reader, not a general XML document evaluator.
-- The narrow schema rejects unknown tags/attributes instead of ignoring typos.
function FlipbookXml.parse(text)
    if not (type(text) == 'string') then
        error('Flipbook XML requires text, got ' .. Describe.value(text))
    end
    text = text:gsub('^\239\187\191', ''):gsub('<!%-%-.-%-%->', ''):gsub('^%s*<%?xml.-%?>', '')
    assert(
        not text:find('<!', 1, true) and not text:find('<?', 1, true),
        'Flipbook XML: declarations other than the XML header are unsupported'
    )
    local header, body = text:match('^%s*<flipbook(%s.-)>(.*)</flipbook>%s*$')
    if not header then
        error('Flipbook XML: expected a flipbook root element, got ' .. Describe.value(header))
    end
    local settings = attributes(header, rootKeys)
    if not (settings.version == '1') then
        error('Flipbook XML: expected version="1", got ' .. Describe.value(settings.version))
    end
    if not (settings.image and settings.image:match('%S')) then
        error('Flipbook XML: missing image path, got ' .. Describe.value(settings.image))
    end
    local columns, rows = integer(settings.columns, 'columns', 1), integer(settings.rows, 'rows', 1)
    local definition = {
        image = settings.image,
        columns = columns,
        rows = rows,
        pixelate = boolean(settings.pixelate, false),
        clips = {},
    }
    if settings.frameWidth or settings.frameHeight then
        definition.frameWidth = integer(settings.frameWidth, 'frameWidth', 1)
        definition.frameHeight = integer(settings.frameHeight, 'frameHeight', 1)
    end
    local position, first = 1, nil
    while body:sub(position):find('%S') do
        local start, finish, clipText, frameText =
            body:find('%s*<animation(%s.-)>(.-)</animation>', position)
        assert(start == position, 'Flipbook XML: expected an animation element')
        local clip = attributes(clipText, animationKeys)
        assert(
            clip.name and clip.name:match('^[%a_][%w_%-]*$'),
            'Flipbook XML: invalid animation name'
        )
        if not not definition.clips[clip.name] then
            error('Flipbook XML: duplicate animation ' .. clip.name)
        end
        local fps = tonumber(clip.fps)
        if not (fps and fps > 0 and fps < math.huge) then
            error('Flipbook XML: fps must be finite and positive, got ' .. Describe.value(fps))
        end
        local frames, cursor = {}, 1
        while frameText:sub(cursor):find('%S') do
            local a, b, frame = frameText:find('%s*<frame(%s.-)/>', cursor)
            assert(a == cursor, 'Flipbook XML: expected a self-closing frame element')
            local index = integer(attributes(frame, frameKeys).index, 'frame index', 0)
            assert(index < columns * rows, 'Flipbook XML: frame index exceeds atlas dimensions')
            frames[#frames + 1], cursor = index, b + 1
        end
        assert(#frames > 0, 'Flipbook XML: animation must contain frames')
        definition.clips[clip.name] =
            { fps = fps, frames = frames, loop = boolean(clip.loop, true) }
        first, position = first or clip.name, finish + 1
    end
    definition.initial = settings.initial or first
    assert(
        definition.initial and definition.clips[definition.initial],
        'Flipbook XML: initial animation is missing'
    )
    return definition
end

function FlipbookXml.read(resources, path)
    local canonical = resources:canonical(path)
    local text =
        assert(katsa.filesystem.read(canonical), 'Missing flipbook XML: ' .. tostring(path))
    local ok, definition = pcall(FlipbookXml.parse, text)
    if not ok then
        error('Invalid flipbook XML ' .. tostring(path) .. ': ' .. tostring(definition))
    end
    return definition
end

function FlipbookXml.bind(resources, target, source)
    local path = target.xml
    if not (type(path) == 'string' and path ~= '') then
        error('XML image mode requires an xml path, got ' .. Describe.value(path))
    end
    local binding = target._xmlBinding
    local changed = not binding or binding.resources ~= resources or binding.path ~= path
    local definition = changed and FlipbookXml.read(resources, path) or binding.definition
    local field = target.colorMap ~= nil and 'colorMap'
        or target.texture ~= nil and 'texture'
        or 'image'
    source = source or target[field]
    local automatic = source == nil
        or source == ''
        or binding and binding.automatic and source == binding.source
    if automatic then
        source = definition.image
    end
    if changed or binding.source ~= source then
        local selected = source
        if definition.frameWidth then
            local image = type(source) == 'string' and resources:image(source) or source
            if
                not (type(source) == 'string' and resources:isMissingImage(source))
                and (
                    image:getWidth() ~= definition.columns * definition.frameWidth
                    or image:getHeight() ~= definition.rows * definition.frameHeight
                )
            then
                selected = 'assets/textures/engine/fallback/missing.png'
                if resources.store.journal then
                    resources.store.journal:record(
                        'Resources',
                        'XML atlas size mismatch: '
                            .. tostring(source)
                            .. '; expected '
                            .. definition.columns * definition.frameWidth
                            .. 'x'
                            .. definition.rows * definition.frameHeight,
                        target,
                        path
                    )
                end
            end
        end
        -- Validate before committing. Image overrides do not reparse metadata or
        -- restart playback, and rendering never resets a manually selected frame.
        if changed then
            target.atlasGrid = { definition.columns, definition.rows }
            target.pixelate = definition.pixelate
        end
        target._xmlBinding = {
            resources = resources,
            path = path,
            definition = definition,
            image = selected,
            source = source,
            automatic = automatic,
        }
    end
    target._xmlBinding.automatic = automatic
    if automatic and target[field] ~= source then
        target[field] = source
    end
    return definition
end

function FlipbookXml.playback(resources, target)
    local definition = FlipbookXml.bind(resources, target)
    local playback = Flipbook.new(target, definition.clips)
    playback.source = target.xml
    playback:play(definition.initial)
    return playback
end

function FlipbookXml.load(resources, path, target)
    target.xml, target.imageMode = path, 'XML'
    return FlipbookXml.playback(resources, target)
end

return FlipbookXml
