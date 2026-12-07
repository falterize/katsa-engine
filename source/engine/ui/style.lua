-- Colours are RGB; each channel's alpha is its own `<channel>Transparency` property.
local Style = {}
local white = { 1, 1, 1 }

function Style.color(node, channel)
    if channel == 'background' then
        return node.backgroundColor
    end
    if channel == 'image' then
        return node.imageColor or white
    end
    return node.textColor or white
end

function Style.alpha(node, channel)
    local value = node[channel .. 'Transparency']
    value = value or 0
    if not (value >= 0 and value <= 1) then
        error(channel .. 'Transparency must be within 0..1')
    end
    local group = node:isA('CanvasGroup') and 1 or (1 - (node.transparency or 0))
    return (1 - value) * group
end

return Style
