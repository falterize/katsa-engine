-- Tool hotkeys (Console F1, Editor F2, Stats F3, Debug F4, Stats export F6, the ImGui tool windows)
-- are ordinary InputMap actions named `tool.<id>`: the player sees and rebinds them like any other
-- action, and they carry a high priority and `consume`, so a game action bound to the same key
-- never fires with them (give the game action a higher priority to win the key instead).
-- A tool binds its action with `bind`; binding the same id again replaces the handler (the ImGui
-- host takes over from the legacy panels that way). The scene host calls `poll` once per frame.
local pairs = require('source.engine.math.array').pairs
local ipairs = require('source.engine.math.array').ipairs

local ToolKey = { PRIORITY = 1000 }

local function actionName(id)
    return 'tool.' .. id
end

-- Defines (once, a rebinding by the player is kept) the action `tool.<id>` on `key` and runs
-- `handler()` when it is pressed. A `fallback` handler (a legacy panel) gives way to any other
-- handler of the same tool, whichever is bound first.
function ToolKey.bind(scene, id, key, handler, fallback)
    local name = actionName(id)
    scene.input.map:addMissing({
        [name] = { events = { 'key:' .. key }, priority = ToolKey.PRIORITY, consume = true },
    })
    local known = scene.toolKeys or {}
    scene.toolKeys = known
    local current = known[name]
    if not (fallback and current) then
        known[name] = { run = handler, fallback = fallback }
    elseif current.fallback then
        known[name] = { run = handler, fallback = true }
    end
end

-- True when the action is bound to the scene's own menu key, which keeps the key to itself.
local function usesMenuKey(scene, name)
    local menuKey = scene.input.menuKey
    if not menuKey then
        return false
    end
    for _, event in ipairs(scene.input.map:getEvents(name)) do
        if event == 'key:' .. menuKey then
            return true
        end
    end
    return false
end

-- Runs the handlers of the tool actions pressed since the last frame. Typing in a text box never
-- reaches the map, so no tool key fires then.
function ToolKey.poll(scene)
    local handlers = scene.toolKeys
    if not handlers then
        return
    end
    local map = scene.input.map
    -- Edges last until the map's next update, so a frame that runs the scene twice acts once.
    if scene.toolKeyFrame == map.frame then
        return
    end
    scene.toolKeyFrame = map.frame
    for name, tool in pairs(handlers) do
        if map:justPressed(name) and not usesMenuKey(scene, name) then
            tool.run()
        end
    end
end

return ToolKey
