# Sliders

A `Slider` is a draggable control for a number.

**You will learn**

- how to create a slider and read it,
- the `changed` signal,
- a volume control as an example.

## Slider

```lua
-- example
local volume = ui:create('Slider', {
    position = { 0, 20, 0, 60 },
    size = { 0, 240, 0, 24 },
    value = 0.8,
}, ui.content)
volume.changed:connect(function(node, value)
    print('volume', value)
end)
volume.value = 0.5     -- set from code
print(volume.value)    -- 0.5
```

`value` runs from 0 to 1. Map it to your own range in code: `local db = -40 + volume.value * 40`. The signal `changed(node, value)` fires while the thumb is dragged and when the value is set by the code.

A horizontal slider keeps a drag even when it sits inside a `ScrollFrame`, so the list does not scroll away from under the finger.

## Putting it together

A small settings row: a label, a slider and the number.

```lua
-- example
local row = ui:create('Frame', { size = { 0, 320, 0, 32 } }, ui.content)
local name = ui:create('Label', { text = 'Music', size = { 0, 80, 1, 0 } }, row)
local slider = ui:create('Slider', { position = { 0, 90, 0.5, -12 }, size = { 0, 180, 0, 24 }, value = 0.5 }, row)
local number = ui:create('Label', { position = { 0, 280, 0, 0 }, size = { 0, 40, 1, 0 }, text = '50' }, row)
slider.changed:connect(function(_, value)
    number.text = tostring(math.floor(value * 100 + 0.5))
end)
```

Save the value with `scene.data` when it changes and set it again when the scene starts ([Saving data](../core-concepts/11-saving-data.md)).

For a number the player types, use a `TextBox` ([Text input](../input/04-text-input.md)).

**Next:** [Scrolling](07-scrolling.md).
