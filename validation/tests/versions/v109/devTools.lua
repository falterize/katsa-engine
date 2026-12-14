-- The devTools plugin: a scene runtime installs its scene modules where the module list says
-- '@plugins', the tool bar items come from the modules, and a tool hotkey wins over a game action
-- bound to the same key.
local Application = require('game.runtime.application')
local Plugins = require('source.engine.plugins')
local Modules = require('source.engine.scenes.runtime.modules')
local Module = {}

function Module.run(self)
    local list = Plugins.sceneModules({ 'devTools' })
    self:check(
        #list == 3 and list[1] == 'source.plugins.tools.devTools.editor',
        'A plugin names its scene modules in the manifest'
    )
    local paths = Modules.collect({ settings = { plugins = { devTools = true } } }, {
        'a',
        '@plugins',
        'b',
    })
    self:check(
        paths[1] == 'a' and paths[2] == list[1] and paths[#paths] == 'b',
        'The @plugins entry of a module list is replaced by the enabled plugins modules'
    )
    local off = Modules.collect({ settings = { plugins = { devTools = false } } }, { '@plugins' })
    self:check(#off == 0, 'A scene can switch the plugin modules off')

    local scene = Application.new(self.manager, 'physics2D')
    scene:load()
    self:check(
        scene:module('editor') and scene:module('debugMenu') and not scene:module('navigation'),
        'The devTools plugin installs the editor and the Debug menu on a scene'
    )
    local pressed = 0
    scene.input.map:addAction('probe', { 'key:f4' })
    scene.input.map:onPressed('probe', function()
        pressed = pressed + 1
    end)
    scene:keypressed('f4')
    scene.input.map:update()
    self:check(pressed == 0, 'A tool hotkey is consumed before a game action bound to it')
    local host = scene:module('editor').imgui
    if host then
        self:check(
            rawget(scene, 'workspace') == nil,
            'The ImGui editor does not build the Workspace panel on load'
        )
        scene:keypressed('x')
        scene:update(0.01)
        self:check(rawget(scene, 'workspace') == nil, 'Frames and keys do not build it either')
        local workspace = scene.workspace
        self:check(
            workspace ~= nil and rawget(scene, 'workspace') == workspace,
            'The Workspace is built on first use and kept'
        )
        self:check(workspace.tab.visible == false, 'A late Workspace keeps its tab hidden')
        local labels = {}
        for _, item in ipairs(host:toolbarItems()) do
            labels[#labels + 1] = item.label
        end
        self:check(
            table.concat(labels, ',') == 'Menu,Pause,Stats,Console,Debug,Explorer,Properties'
                or table.concat(labels, ',') == 'Pause,Stats,Console,Debug,Explorer,Properties',
            'The tool bar lists the project buttons first, then the devTools ones'
        )
    end
end

return Module
