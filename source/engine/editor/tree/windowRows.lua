-- The Explorer's top levels: every window, nested by parent window, each with the scene it runs:
--
--   Main window            Window
--     <scene>              Scene
--       Root ...
--     Tools                Window
--       <scene>            Scene
--       Color picker       Window   (a child window)
--
-- Only a view: the rows are made from the window registry (`katsa.window.getWindows`) and the
-- hosts of the windows, nothing here creates or closes anything. A window's row is a Window node
-- made by `Window.view` (see nodes/core/windowNode.lua), so selecting it opens the same
-- properties as the Window node.
local WindowNode = require('source.engine.nodes.core.windowNode')

local WindowRows = {}

local views = setmetatable({}, { __mode = 'k' }) -- window -> its row node
local sceneRows = setmetatable({}, { __mode = 'k' }) -- window -> its scene row

-- The node that made the window, else a view of it.
local function view(window)
    local owner = window._record.node
    if owner and not owner.destroyed then
        return owner
    end
    local node = views[window]
    if not node or node.destroyed then
        node = WindowNode.view(window)
        views[window] = node
    end
    return node
end

local function sceneName(scene)
    local package = scene and scene.package
    return package and (package.id or package.name) or 'Scene'
end

-- The scene row of a window: a plain row whose only child is the scene's root.
local function sceneRow(window, scene, root)
    local row = sceneRows[window]
    if not row then
        row = { className = 'Scene', _editorTarget = {}, children = {} }
        sceneRows[window] = row
    end
    row.name = sceneName(scene)
    row.children[1], row.children[2] = root, nil
    return row
end

-- The root of the scene a window runs, nil without one.
local function rootOf(host)
    local scene = host and host:getScene()
    if not scene then
        return nil
    end
    return scene.root or scene.world and scene.world._node, scene
end

-- Returns the main window's row. `mainScene` is the scene the Workspace edits (the main window's).
function WindowRows.tree(mainScene)
    local main = katsa.window.get('main')
    local windows = katsa.window.getWindows()
    local rows, children = {}, {}
    for _, window in ipairs(windows) do
        local row = view(window)
        local owned = window._record.node == row
        if not owned then
            -- A node that made its window syncs itself; a view is synced here.
            if not row:syncView() then
                views[window] = nil
            end
            row.name = window:isMain() and 'Main window' or window:getTitle()
        end
        rows[window] = row
        children[window] = {}
    end
    -- The scene first, then the windows that belong to this one.
    for _, window in ipairs(windows) do
        local list = children[window]
        local root, scene
        if window:isMain() then
            root, scene = mainScene.root, mainScene
        else
            root, scene = rootOf(window:getHost())
        end
        if root then
            list[#list + 1] = sceneRow(window, scene, root)
        end
    end
    for _, window in ipairs(windows) do
        if not window:isMain() then
            local parent = window:getParent() or main
            local list = children[parent] or children[main]
            list[#list + 1] = rows[window]
        end
    end
    for window, row in pairs(rows) do
        if window._record.node == row then
            -- The node's own children (its UI) follow the scene and the child windows.
            for _, child in ipairs(row.children) do
                table.insert(children[window], child)
            end
        end
        row._editorChildren = children[window]
    end
    return rows[main]
end

return WindowRows
