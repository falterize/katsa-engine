-- The Explorer's window level: windows nested by parent, each with its scene.
local Tree = require('source.engine.editor.tree.traversal')
local WindowRows = require('source.engine.editor.tree.windowRows')

local Module = {}

local function find(rows, name, className)
    for index, row in ipairs(rows) do
        if row.node.name == name and (not className or row.node.className == className) then
            return row, index
        end
    end
end

function Module.run(self)
    local mainScene = self.manager.stack[#self.manager.stack]
    local root = { name = 'Root', className = 'Root', children = {} }
    local fake = { root = root, package = { id = 'mainProbe' } }
    local tools = assert(katsa.window.create(240, 160, { title = 'Tools', id = 'rowsTools' }))
    local hostTools = tools:runScene('objects', { fps = 1000 })
    local picker = assert(
        katsa.window.create(200, 120, { title = 'Picker', parent = tools, id = 'rowsPicker' })
    )
    local lone = assert(katsa.window.create(200, 120, { title = 'Lone', id = 'rowsLone' }))

    local top = WindowRows.tree(fake)
    self:check(
        top.name == 'Main window' and top.className == 'Window',
        'The tree starts at the main window'
    )
    local rows = Tree.rows({ top }, {}, nil, '', nil)
    local mainRow = find(rows, 'Main window')
    local sceneRow = find(rows, 'mainProbe', 'Scene')
    self:check(
        mainRow and sceneRow and sceneRow.depth == mainRow.depth + 1,
        'A window lists its scene below it'
    )
    local rootRow = find(rows, 'Root')
    self:check(
        rootRow and rootRow.depth == sceneRow.depth + 1,
        'The scene row holds the scene root'
    )
    local toolsRow = find(rows, 'Tools', 'Window')
    local pickerRow = find(rows, 'Picker', 'Window')
    local loneRow = find(rows, 'Lone', 'Window')
    self:check(
        toolsRow and toolsRow.depth == mainRow.depth + 1 and loneRow.depth == mainRow.depth + 1,
        'Windows without a parent sit under the main window'
    )
    self:check(
        pickerRow and pickerRow.depth == toolsRow.depth + 1,
        'A child window sits under its parent'
    )
    local toolsScene = find(rows, 'objects', 'Scene')
    self:check(
        toolsScene and toolsScene.depth == toolsRow.depth + 1,
        'Another window lists the scene it runs'
    )

    local again = WindowRows.tree(fake)
    self:check(
        again == top and WindowRows.tree(fake) == top,
        'A window keeps the same row between refreshes'
    )
    local collapsed = { [find(Tree.rows({ top }, {}, nil, '', nil), 'Tools').node] = true }
    local folded = Tree.rows({ top }, collapsed, nil, '', nil)
    self:check(
        not find(folded, 'Picker') and find(folded, 'Lone'),
        'Folding a window hides what is inside it'
    )

    -- A window made by a Window node is listed as that node (with its UI), once.
    local resources = self.manager.resources:scope()
    local world = require('source.engine.world.world').new(resources)
    local made =
        world:create('Window', { name = 'MadeWindow', title = 'Made', width = 200, height = 120 })
    world:updateNodes(0.02)
    local listed = Tree.rows({ WindowRows.tree(fake) }, {}, nil, '', nil)
    local madeRow = find(listed, 'MadeWindow', 'Window')
    self:check(
        madeRow and madeRow.node == made and find(listed, 'UI', 'World2D'),
        'A window made by a node is listed as that node, with its UI below it'
    )
    local count = 0
    for _, row in ipairs(listed) do
        if row.node == made then
            count = count + 1
        end
    end
    self:check(count == 1, 'It is listed once')
    made:destroy()
    world:release()

    picker:close()
    tools:close()
    lone:close()
    local rest = Tree.rows({ WindowRows.tree(fake) }, {}, nil, '', nil)
    self:check(
        not find(rest, 'Tools') and not find(rest, 'Picker') and not find(rest, 'Lone'),
        'Closed windows leave the tree'
    )
    local _ = hostTools
end

return Module
