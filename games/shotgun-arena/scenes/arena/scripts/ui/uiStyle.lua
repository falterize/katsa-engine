-- The look of every screen widget: chunky dark panels with a hard 2 px frame, bold outlined text and
-- a small palette, in the spirit of a PS1-era game. Widgets are built with these helpers so a
-- change here restyles the whole interface.
local UiStyle = { className = 'UiStyle' }

UiStyle.colors = {
    text = { 0.86, 0.82, 0.7 }, -- yellowed paper
    dim = { 0.5, 0.48, 0.42 },
    accent = { 0.78, 0.38, 0.2 }, -- rust
    danger = { 0.72, 0.1, 0.08 }, -- dried blood
    panel = { 0.045, 0.04, 0.04 },
    edge = { 0.42, 0.2, 0.12 },
}

-- A dark panel with a hard frame. `props` are the usual Frame properties.
function UiStyle.panel(ui, props, parent)
    props.backgroundColor = props.backgroundColor or UiStyle.colors.panel
    props.backgroundTransparency = props.backgroundTransparency or 0.12
    local node = ui:create('Frame', props, parent)
    ui:create('UIStroke', { target = 'Border', color = props.edge or UiStyle.colors.edge, thickness = { 0, 2 } }, node)
    return node
end

-- An outlined label (the outline keeps text readable over any part of the 3D view).
function UiStyle.text(ui, props, parent)
    props.textColor = props.textColor or UiStyle.colors.text
    props.backgroundTransparency = props.backgroundTransparency or 1
    props.interactable = props.interactable == nil and false or props.interactable
    local node = ui:create('Label', props, parent)
    node.stroke = ui:create('UIStroke', { target = 'Text', color = { 0, 0, 0 }, thickness = { 0, 2 } }, node)
    return node
end

return UiStyle
