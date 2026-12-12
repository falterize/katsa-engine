-- The AnimationTree and NavMesh demo scenes load, run and react to their controls.
local Module = {}

local function open(name, width, height)
    local window = assert(katsa.window.create(width or 480, height or 300, { title = name }))
    local scene = window:runScene(name, { fps = 1000 })
    return window, scene, scene:getScene()
end

function Module.run(self)
    local window, scene, hosted = open('animationTreeLab')
    local lab = hosted.state
    scene:step(0.05)
    lab:setSpeed(1)
    lab:jump()
    for _ = 1, 6 do
        scene:step(0.05)
    end
    self:check(
        lab.tree:get('grounded') == false and lab.tree.tree:state() == 'Air',
        'The animationTreeLab jump button moves the AnimationTree into the Air state'
    )
    for _ = 1, 40 do
        scene:step(0.05)
    end
    self:check(lab.tree.tree:state() == 'Ground', 'The tree returns to Ground when the jump ends')
    window:close()

    window, scene, hosted = open('navMeshLab')
    lab = hosted.state
    local starts = {}
    for index, agent in ipairs(lab.agents) do
        local at = agent:getWorldPosition()
        starts[index] = { at[1], at[3] }
    end
    local visual = lab.walkers[1].body
    local startVisual = visual:getWorldPosition()
    local fastest = 0
    for _ = 1, 60 do
        scene:step(0.05)
        for _, agent in ipairs(lab.agents) do
            local speed = math.sqrt(agent._agent.vx ^ 2 + agent._agent.vz ^ 2)
            fastest = math.max(fastest, speed - agent.speed)
        end
    end
    local walking = 0
    for index, agent in ipairs(lab.agents) do
        local at = agent:getWorldPosition()
        local moved = math.abs(at[1] - starts[index][1]) + math.abs(at[3] - starts[index][2])
        walking = walking + (moved > 1 and 1 or 0)
    end
    local after = visual:getWorldPosition()
    local visualMoved = math.abs(after[1] - startVisual[1]) + math.abs(after[3] - startVisual[3])
    self:check(
        lab.map:isBaked() and walking == #lab.agents and visualMoved > 1,
        'Every navMeshLab agent and its visible walker moves toward the moving goal'
    )
    do
        -- The scene's own scripts perform the actions: count them per agent and track heights.
        local peak, jumps, climbs = {}, {}, {}
        for _, agent in ipairs(lab.agents) do
            local name = agent.name
            peak[name], jumps[name], climbs[name] = 0, 0, 0
            agent:connect('linkReached', function(link)
                local counts = link.action == 'jump' and jumps or climbs
                counts[name] = counts[name] + 1
            end)
        end
        for _ = 1, 500 do
            scene:step(0.05)
            for _, agent in ipairs(lab.agents) do
                peak[agent.name] = math.max(peak[agent.name], agent:getWorldPosition()[2])
            end
        end
        -- Walkers press jump like players; most presses must end with a landing at the link end.
        local pressed, crossed = 0, 0
        for _, w in ipairs(lab.walkers) do
            pressed = pressed + w.jumps
        end
        for _, count in pairs(jumps) do
            crossed = crossed + count
        end
        self:check(
            pressed > 0 and crossed >= pressed * 0.6,
            'Walkers jump by pressing jump and land on the link end ('
                .. crossed
                .. ' landings of '
                .. pressed
                .. ' jumps)'
        )
        local curbJumps = 0
        for index = 1, lab.crowdCount do
            curbJumps = curbJumps + jumps[lab.agents[index].name]
        end
        self:check(
            lab.jumpLinks > 20,
            'The scene script generates jump links over curbs and platform edges'
        )
        self:check(curbJumps > 0, 'Crowd agents jump the curbs when that is the shorter way')
        self:check(
            jumps.Jumper > 0 and climbs.Jumper == 0,
            'The jump-loving agent drops from the platform'
        )
        self:check(
            peak.Hiker > 1.9 and jumps.Hiker == 0,
            'An agent that forbids jumping reaches the platform by stairs or ramp'
        )
        self:check(
            climbs.Climber > 0 and peak.Climber > 1.9,
            'The climber uses the NavLink3D ladder to reach the platform'
        )
        local pond = {
            lab.map
                :getMesh()
                :findPath({ 18, 0, 36 }, { 38, 0, 36 }, { areaCosts = { water = 50 } }),
            lab.map:getMesh():findPath({ 18, 0, 36 }, { 38, 0, 36 }, { areaCosts = { water = 1 } }),
        }
        self:check(
            #pond[1].points > 2 and #pond[2].points == 2,
            'Pricing water decides between walking around the pond and wading'
        )
    end
    self:check(
        fastest < 0.01,
        'No navMeshLab agent ever exceeds its top speed (no sideways flings)'
    )
    window:close()

    -- Painting: a click on the TileMap puts the selected brush into the cell under the pointer.
    window, scene, hosted = open('tileMapLab', 1280, 720)
    lab = hosted.state
    scene:step(0.05)
    scene:step(0.05)
    self:check(
        hosted.world.activeCamera == nil,
        'tileMapLab has no active 3D camera (no 3D render or joystick)'
    )
    local map = lab.map
    local x0, y0 = map._x, map._y
    local cell = 32
    local cellX, cellY = 3, 3
    local px, py = x0 + cellX * cell + cell / 2, y0 + cellY * cell + cell / 2
    lab.brush = 17
    scene:handle('mousemoved', px, py, 0, 0)
    scene:handle('mousepressed', px, py, 1, false, 1)
    scene:handle('mousereleased', px, py, 1, false, 1)
    scene:step(0.05)
    self:check(
        map:getCell(cellX, cellY, 'Ground') == 17,
        'A click on the tileMapLab map paints the brush tile'
    )
    window:close()

    -- The node catalog lists plugin nodes in their own tab and filters by search text.
    window, scene, hosted = open('nodeCatalog', 800, 700)
    scene:step(0.05)
    local catalog = hosted.state
    catalog.tab = 'Plugins'
    catalog:refill()
    local link = false
    for _, entry in ipairs(catalog.entries) do
        link = link
            or (entry.name == 'NavLink3D' and entry.tab == 'Plugins' and entry.zone == 'navMeshLab')
    end
    self:check(link, 'The node catalog lists NavLink3D under Plugins with its demo scene')
    catalog.tab, catalog.query = 'All', 'navlink'
    catalog:refill()
    self:check(catalog.count.text == '1 nodes', 'The catalog search narrows the list')
    catalog.query = ''
    catalog.tab = '2D'
    catalog:refill()
    self:check(catalog.count.text ~= '0 nodes', 'The 2D tab lists 2D nodes')
    window:close()
end

return Module
