-- The editor of the example scenes: the ImGui host (toolbar, Explorer, Properties, tool windows,
-- scene control panels, property dialogs) and the legacy Workspace panel that stands in when the
-- ImGui library is unavailable. Scenes reach it only as `scene:module('editor')`; without the
-- module (or without ImGui) they keep working.
local ipairs = require('source.engine.math.array').ipairs
local ToolKey = require('source.engine.debug.toolKey')

local Editor = { name = 'editor' }
Editor.__index = Editor

function Editor.install(scene)
    return setmetatable({ scene = scene }, Editor)
end

-- Scene API -----------------------------------------------------------------------------------

-- Shows a node in the editor: the ImGui Explorer and Properties windows, or the legacy Workspace
-- panel without ImGui.
function Editor:inspect(node)
    if self.imgui then
        self.imgui.selection = node
        self.imgui.open.explorer, self.imgui.open.properties = true, true
    else
        self.scene.workspace:toggle(true)
        self.scene.workspace:select(node)
    end
end

-- Opens the interaction-groups or shader-layers editor (ImGui window, or the legacy popup
-- without ImGui). `node` is the node the shader-layers popup starts from.
function Editor:openEditor(name, node)
    local workspace = self.scene.workspace
    if self.imgui then
        self.imgui:openDialog(name)
    elseif name == 'groups' then
        require('source.engine.editor.panels.groupEditor').open(workspace)
    elseif name == 'shaderLayers' then
        workspace.selected = node or workspace.selected
        require('source.engine.editor.panels.shaderLayers').open(workspace)
    end
end

-- F2: opens or closes the editor windows.
function Editor:toggleEditor()
    if self.imgui then
        local open = not (self.imgui.open.explorer and self.imgui.open.properties)
        self.imgui.open.explorer, self.imgui.open.properties = open, open
    else
        self.scene.workspace:toggle()
    end
end

-- A control panel a scene registers in `scene.controlPanels` (and announces with the
-- `controlPanel` hook) becomes an ImGui window; the engine panel and its toggle stay hidden and
-- keep owning the behaviour. Does nothing without ImGui.
function Editor:adoptControlPanel(entry)
    if not self.imgui or entry.adopted or entry.demo then
        return
    end
    entry.adopted = true
    if entry.onAdopt then
        entry.onAdopt()
    end
    if entry.nodes then
        -- Loose controls move into a hidden holder, keeping their own visibility flags.
        local ui = self.scene.root:find('World3D/World2D')
        entry.panel =
            ui:create('Frame', { name = entry.title .. 'Controls', visible = false }, ui.content)
        for _, node in ipairs(entry.nodes) do
            node.parent = entry.panel
        end
        return
    end
    entry.startOpen = entry.toggle == nil or entry.panel.visible ~= false
    entry.panel.visible = false
    if entry.toggle then
        entry.toggle.visible = false
    end
end

-- Hooks ---------------------------------------------------------------------------------------

function Editor:presentation()
    local scene = self.scene
    local ImGui = require('source.engine.plugins').require('imgui')
    local host, reason = ImGui.attach(scene)
    if not host then
        self.reason = reason
        return
    end
    self.imgui = host
    local presentation = scene.settings.presentation
    host.hidden = presentation ~= nil and presentation.navigation == false
    host:addToolbarItem({ id = 'stats', label = 'Stats', order = 30, tool = 'stats' })
    host:addToolbarItem({ id = 'console', label = 'Console', order = 40, tool = 'console' })
    host:addToolbarItem({ id = 'debug', label = 'Debug', order = 50, tool = 'debug' })
    host:addToolbarItem({ id = 'explorer', label = 'Explorer', order = 60, tool = 'explorer' })
    host:addToolbarItem({ id = 'properties', label = 'Properties', order = 70, tool = 'properties' })
    scene:emit('imguiAttached', host)
    for _, entry in ipairs(scene.controlPanels or {}) do
        self:adoptControlPanel(entry)
    end
end

function Editor:ready()
    local scene = self.scene
    ToolKey.bind(scene, 'editor', 'f2', function()
        self:toggleEditor()
    end)
    local presentation = scene.settings.presentation
    local hideTab = self.imgui ~= nil or presentation ~= nil and presentation.navigation == false
    local function build()
        local workspace = require('source.engine.editor.workspace').new(scene)
        if hideTab then
            workspace.tab.visible = false
        end
        return workspace
    end
    if self.imgui then
        -- The ImGui editor only needs the old Workspace model (selection, tree, popups) once a
        -- tool asks for it, so its UI is not built on every load.
        scene:lazyField('workspace', build)
    else
        scene.workspace = build()
    end
end

-- The Workspace once it exists; never builds it.
local function built(scene)
    return rawget(scene, 'workspace')
end

function Editor:controlPanel(entry)
    self:adoptControlPanel(entry)
end

function Editor:toggleDebug()
    if self.imgui then
        self.imgui:toggle('debug')
        return true
    end
    return false
end

function Editor:immersion(captured)
    local scene = self.scene
    if self.imgui then
        self.imgui.hidden = captured
    elseif built(scene) then
        scene.workspace.tab.visible = not captured
    end
    if captured and built(scene) then
        scene.workspace:toggle(false)
    end
end

function Editor:resize()
    if built(self.scene) then
        self.scene.workspace:resize()
    end
end

function Editor:update(dt)
    if built(self.scene) then
        self.scene.workspace:update(dt)
    end
end

function Editor:pointerpressed(id, x, y)
    return self.imgui ~= nil and self.imgui:pointerpressed(id, x, y)
end

function Editor:pointermoved(id, x, y)
    return self.imgui ~= nil and self.imgui:pointermoved(id, x, y)
end

function Editor:pointerreleased(id, x, y)
    if self.imgui then
        self.imgui:pointerreleased(id, x, y)
    end
end

function Editor:keypressed(key)
    local scene = self.scene
    if self.imgui and self.imgui:keypressed(key) then
        return true
    end
    -- The runtime's menu key goes to gameplay input, not to the Workspace.
    if
        scene.input.menuKey
        and key == scene.input.menuKey
        and not require('source.engine.ui.widgets.textFocus').current
    then
        return false
    end
    return built(scene) ~= nil and scene.workspace:keypressed(key)
end

function Editor:keyreleased(key)
    if self.imgui then
        self.imgui:keyreleased(key)
    end
end

function Editor:textinput(text)
    if self.imgui and self.imgui:textinput(text) then
        return true
    end
    if built(self.scene) and self.scene.workspace.editing then
        self.scene.workspace:textinput(text)
        return true
    end
    return false
end

function Editor:mousebutton(button, down)
    if self.imgui then
        self.imgui:mousebutton(button, down)
    end
end

function Editor:wheelmoved(x, y)
    return self.imgui ~= nil and self.imgui:wheelmoved(x, y)
end

-- Typing in a Workspace field or an open popup pauses gameplay input.
function Editor:blocksInput()
    local workspace = built(self.scene)
    return workspace ~= nil and (workspace.editing or workspace.popup) and true or false
end

function Editor:capturesInput()
    local workspace = built(self.scene)
    return workspace ~= nil and workspace.opened == true
end

function Editor:pause()
    if built(self.scene) then
        self.scene.workspace:cancelEdit()
    end
end

Editor.exit = Editor.pause

-- Runs the ImGui frame after the scene and its UI have been drawn.
function Editor:afterUI()
    local host = self.imgui
    if host then
        host:frame(katsa.timer.getDelta())
        host:draw()
    end
end

function Editor:release()
    if self.imgui then
        self.imgui:release()
        self.imgui = nil
    end
end

return Editor
