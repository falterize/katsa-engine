# Plugin nodes

Nodes added by plugins. Enable the plugin in the scene with `plugins = { name = true }` first.


Node index: [ImGuiLayer](#imguilayer), [InverseKinematics3D](#inversekinematics3d), [LODGroup](#lodgroup), [NavAgent3D](#navagent3d), [NavArea3D](#navarea3d), [NavLink3D](#navlink3d), [NavMap3D](#navmap3d), [NavObstacle3D](#navobstacle3d), [Ragdoll3D](#ragdoll3d), [UIStyler](#uistyler)

### ImGuiLayer

Dear ImGui layer used by tool windows and your own ImGui code. Plugin: imgui.

Example from the source:

```lua
local layer = world:create('ImGuiLayer', { theme = 'Dark', scale = 1 })
layer:connect('gui', function(ig)
    if ig.begin('Spawner') then
        if ig.button('Spawn') then spawn() end
    end
    ig.finish()
end)
```

Base class and inherited properties: [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `scale` | number | — | 0.5…3 | Size of text and widgets (1 = normal; 2 for high-density screens). |
| `showDemo` | boolean | `false` | — | Open the Dear ImGui demo window: every widget with its code in the ImGui sources. |
| `theme` | string | — | `Dark`, `Light`, `Classic` | Colour set of every ImGui window in this scene. |

Methods:

- `ImGuiLayer:apply(gui)` — Applies the style of this layer to the context the host owns.
- `ImGuiLayer:draw(gui)` — Draws the demo window when asked and lets scripts add theirs. Called by the host every frame.

### InverseKinematics3D

Bone solver node (TwoBone, CCD, FABRIK, Jacobian, Spline, LookAt, FK) that runs after animation sampling. Plugin: ik.

Example from the source:

```lua
local ik = world:create('InverseKinematics3D', {
    type = 'TwoBone',
    rootBone = 'mixamorig:RightArm', tipBone = 'mixamorig:RightHand',   -- mid = tip's parent
    target = ball, pole = elbowHint,
}, botRoot)
```

Base class and inherited properties: [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `damping` | number | — | 0… | Jacobian damping relative to the chain length; higher is steadier but slower. *Shown when `type` is one of `Jacobian`.* |
| `debug` | boolean | `false` | — | Draw the chain, target and pole over the 3D view. |
| `falloff` | number | `1` | — | Scale of the rotation per joint along the chain (0.8 curls a finger). *Shown when `type` is one of `FK`.* |
| `fkMode` | string | — | `Additive`, `FromRest` | Additive turns the animated pose; FromRest ignores the animation. *Shown when `type` is one of `FK`.* |
| `forward` | table | `{0, 0, 1}` | — | Bone-local axis that should face the target. *Shown when `type` is one of `LookAt`.* |
| `influence` | number | — | 0…1 | Blend between the animation (0) and the solved pose (1). |
| `iterations` | number | — | 1…64 | Solver passes per pose evaluation. *Shown when `type` is one of `CCD`, `FABRIK`, `Jacobian`.* |
| `jointLimit` | number | — | 0…180 | How far a joint may leave the animated pose, in degrees (0 = unlimited). *Shown when `type` is one of `CCD`, `Jacobian`.* |
| `maxAngle` | number | — | 0…180 | Largest turn away from the animated facing, in degrees (0 = unlimited). *Shown when `type` is one of `LookAt`.* |
| `maxStep` | number | — | 0… | Largest rotation of one joint per iteration, in degrees (0 = unlimited for CCD). *Shown when `type` is one of `CCD`, `Jacobian`.* |
| `midBone` | string | — | — | Middle bone (elbow, knee). Empty = the parent of the tip bone. *Shown when `type` is one of `TwoBone`.* |
| `pole` | node | — | — | Node the elbow / knee bends toward. *Shown when `type` is one of `TwoBone`, `FABRIK`.* |
| `priority` | number | `0` | — | Order among the modifiers of one model; lower runs first. |
| `rootBone` | string | — | — | First bone of the chain (TwoBone: the upper arm or thigh). |
| `rotation` | table | `{0, 0, 0}` | — | Euler degrees (Z * Y * X) applied to every bone of the chain. *Shown when `type` is one of `FK`.* |
| `smoothing` | number | — | 0… | Follow speed in 1/second; 0 turns instantly. *Shown when `type` is one of `LookAt`.* |
| `softness` | number | — | 0… | Model units over which the limb eases into full extension. *Shown when `type` is one of `TwoBone`.* |
| `splineOffset` | number | `0` | — | Slides the chain along the curve (model units). The curve goes through the Node3D children of this node, in order. *Shown when `type` is one of `Spline`.* |
| `target` | node | — | — | Node the end of the chain reaches for or looks at. *Shown when `type` is one of `TwoBone`, `CCD`, `FABRIK`, `Jacobian`, `LookAt`.* |
| `tipBone` | string | — | — | Last bone of the chain: the hand, foot, head or end effector. |
| `tolerance` | number | — | 0… | Stop when the tip is this close to the target (model units). *Shown when `type` is one of `CCD`, `FABRIK`, `Jacobian`.* |
| `type` | string | — | `TwoBone`, `CCD`, `FABRIK`, `Jacobian`, `Spline`, `LookAt`, `FK` | TwoBone: arm or leg. CCD / FABRIK / Jacobian: chains. Spline: chain follows a curve. LookAt: aim bones at a target. FK: pose bones by angles. |

Methods:

- `InverseKinematics3D:drawDebug(camera, g)` — Draws the debug lines of the solver (bones, target and pole) when debug is on.
- `InverseKinematics3D:process(animator, dt)` — Called by Animator after sampling the pose.
- `InverseKinematics3D:scriptUpdate()` — Connects the node to its model's Animator and keeps the solver registered every frame.
- `InverseKinematics3D:update()` — Connects the node to its model's Animator and keeps the solver registered every frame.

### LODGroup

Shows one child by camera distance or on-screen size, with cross-fade. Plugin: lod.

Base class and inherited properties: [Node3D](spatial.md#node3d) → [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `animationRates` | string | `''` | — | Animator pose rate (per second) for each level, comma separated (for example 60, 30, 10). Empty leaves the animation rate alone. |
| `bias` | number | — | 0.1…10 | Above 1 lowers the detail sooner (weak devices), below 1 keeps it longer. |
| `billboardHeight` | number | — | 0… | Billboard height in world units; 0 uses the group radius. *Shown when `billboardImage` is set.* |
| `billboardImage` | string | `''` | — | An image (with transparency) that becomes a last, flat level which turns to face the camera. |
| `billboardPivot` | string | — | `Bottom`, `Center` | Bottom puts the group position at the lower edge (trees), Center in the middle. *Shown when `billboardImage` is set.* |
| `billboardWidth` | number | — | 0… | Billboard width in world units; 0 uses the group radius. *Shown when `billboardImage` is set.* |
| `distances` | string | `''` | — | Where each next level starts, comma separated (for example 25, 60, 150): level 1 from 25, level 2 from 60, hidden beyond 150. Empty or 0 entries use defaults from the group radius. *Shown when `mode` = `Distance`.* |
| `fadeTime` | number | — | 0…5 | Seconds the old and the new level cross-fade; 0 switches at once. |
| `forceLevel` | number | — | -1… | Pins one level (0 = most detailed); -1 chooses by the camera. |
| `hysteresis` | number | — | 0…0.5 | A finer level returns only after passing its switch point by this fraction, so a group on the border does not flicker. |
| `level` | number | — | — | The level shown now; -1 when the group is hidden. |
| `mode` | string | — | `Distance`, `ScreenSize` | Distance switches by camera distance in world units; ScreenSize by how tall the group looks (fraction of the screen height). |
| `radius` | number | — | 0… | Size of the group for the defaults and for ScreenSize; 0 measures level 0. |
| `referenceFov` | number | — | 0…179 | The field of view the distances were set for. A zoomed-in camera counts as nearer, so zoom keeps its detail. 0 turns this off. *Shown when `mode` = `Distance`.* |
| `screenSizes` | string | `''` | — | Screen height fraction below which each next level starts, comma separated, falling (for example 0.3, 0.1, 0.02); one more entry hides the group below it. Empty or 0 entries use defaults. *Shown when `mode` = `ScreenSize`.* |
| `shadowLevel` | number | — | -1… | The last level that casts shadows; -1 keeps every level as authored. |

Methods:

- `LODGroup:getLevel()` — The level shown now: 0 is the most detailed, -1 means the whole group is hidden.
- `LODGroup:scriptUpdate(dt)` — Chooses the level of detail for the active camera every frame and switches the children, the billboard and the animation rates.
- `LODGroup:update(dt)` — Chooses the level of detail for the active camera every frame and switches the children, the billboard and the animation rates.

### NavAgent3D

Agent that finds and follows a path on a NavMap3D. Plugin: pathfinding.

Example from the source:

```lua
local agent = world:create('NavAgent3D', { navMap = map, speed = 4, radius = 0.5 }, body)
agent:setTarget({ 20, 0, 12 })                 -- or set `targetNode` to chase a node
-- every frame / physics step:
if not agent:isNavigationFinished() then
    local next = agent:getNextPathPosition()   -- walk toward this point
    local vx, _, vz = agent:getVelocity()      -- wanted velocity, neighbours avoided
    local action = agent:getNextAction()       -- '' or 'jump', 'climb', 'door' ...
    local landing = agent:getActionTarget()    -- where that action ends (or nil)
end
agent:connect('arrived', f)  -- also 'pathFailed' and 'linkReached' (link)
```

Base class and inherited properties: [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `action` | string | `''` | — | Action ahead on the route (jump, climb ...), empty otherwise. |
| `actionCosts` | string | `''` | — | Cost of link actions, e.g. 'jump = 3, climb = off'. Defaults: jump 2, others 1; 'off' forbids. |
| `areaCosts` | string | `''` | — | Cost of walking in areas, e.g. 'water = 50, mud = 3'. Empty = every area costs 1; 'off' forbids. |
| `avoidance` | boolean | `true` | — | Steer around other agents of the same map. |
| `feetOffset` | number | `0` | — | How far below the parent node the agent stands (half the body height for a centred body). |
| `fitProblem` | string | `''` | — | What to change when the agent does not fit. |
| `fits` | boolean | `true` | — | False when the baked mesh is too tight for radius / height. |
| `height` | number | — | 0.1… | Body height, checked against the NavMap3D agentHeight. |
| `navMap` | node | — | — | NavMap3D to walk on. Empty = the first baked NavMap3D of the world. |
| `pathDesiredDistance` | number | — | 0.05… | A route corner counts as reached this close. |
| `pathMaxDistance` | number | — | 0.1… | Farthest the body may stray from the route before a new route is planned. |
| `radius` | number | — | 0.05… | Body radius: space taken when avoiding others, checked against the baked clearance. |
| `speed` | number | — | 0… | Top walking speed the avoidance plans with, units per second. |
| `state` | string | `idle` | — | idle, moving, arrived or failed. |
| `targetDesiredDistance` | number | — | 0… | The target counts as reached this close. |
| `targetNode` | node | — | — | Node to walk to. The route is renewed when it moves. |

Methods:

- `NavAgent3D:clearTarget()` — Cancels the current target: the agent stops moving.
- `NavAgent3D:getActionTarget()` — Where the action ahead ends, { x, y, z }, or nil on plain ground.
- `NavAgent3D:getDistanceToTarget()` — Returns the remaining distance to the target along the route, or 0 without a target.
- `NavAgent3D:getNextAction()` — Action of the NavLink3D ahead ('jump', 'climb' ...), '' on plain ground.
- `NavAgent3D:getNextLink()` — The NavLink3D object ahead (see NavLink3D:getLink), its data table, or nil.
- `NavAgent3D:getNextPathPosition()` — The corner to walk to now, { x, y, z }; the node's own position when there is no route.
- `NavAgent3D:getPath()` — The route as a list of { x, y, z, action = name } (action is set on link starts).
- `NavAgent3D:getVelocity()` — Wanted velocity toward the next corner after steering around neighbours: (vx, 0, vz).
- `NavAgent3D:getWorldPosition()` — Where the agent stands: the point given to setPosition, otherwise the parent's world position lowered by `feetOffset`.
- `NavAgent3D:isMoving()` — Returns true while the agent is walking to a target.
- `NavAgent3D:isNavigationFinished()` — Returns true when the agent is not moving: it arrived, failed or has no target.
- `NavAgent3D:isTargetReached()` — Returns true when the agent reached its target.
- `NavAgent3D:scriptUpdate(dt)` — Steers the agent every frame: follows the route, avoids other agents and updates the state and the signals.
- `NavAgent3D:setActionCost(name, cost)` — Sets the extra cost of a navigation action (a link type such as 'jump') for this agent; routes avoid expensive actions.
- `NavAgent3D:setAreaCost(name, cost)` — Code-side costs: they replace the matching entry of the text properties until it changes.
- `NavAgent3D:setPosition(point)` — Places the agent at a point { x, y, z } on the navigation mesh.
- `NavAgent3D:setTarget(point)` — Walks to { x, y, z } (y = height of the surface there).
- `NavAgent3D:update(dt)` — Steers the agent every frame: follows the route, avoids other agents and updates the state and the signals.

### NavArea3D

Region that changes the cost of paths through it. Plugin: pathfinding.

Example from the source:

```lua
world:create('NavArea3D', { area = 'water', size = { 10, 4, 6 }, position = { 0, 0, 0 } })
```

Base class and inherited properties: [Node3D](spatial.md#node3d) → [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `active` | boolean | `true` | — | Turn the area on and off without removing the node. |
| `area` | string | `water` | — | Name of the area. Agents price it with areaCosts; unset areas cost 1. |
| `navMap` | node | — | — | NavMap3D this area belongs to. Empty = every NavMap3D of the world. |
| `size` | table | `{6, 4, 6}` | — | Width, height and depth (X, Y, Z) of the box, centered on the node. |

Methods:

- `NavArea3D:scriptUpdate()` — Registers the area with its NavMap3D and updates it when its shape or cost changes.
- `NavArea3D:update()` — Registers the area with its NavMap3D and updates it when its shape or cost changes.

### NavLink3D

Off-mesh connection (jump, ladder ...) between two places. Plugin: pathfinding.

Example from the source:

```lua
world:create('NavLink3D', { action = 'jump', position = { 0, 0, 0 }, endNode = landing })
```

Base class and inherited properties: [Node3D](spatial.md#node3d) → [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `action` | string | `jump` | — | Name of the action that crosses the link. Agents price it with actionCosts. |
| `active` | boolean | `true` | — | Turn the link on and off (a door, a bridge). Routes are renewed. |
| `arcHeight` | number | — | 0… | Height of the arc a jump script draws (the plugin only stores it). |
| `bidirectional` | boolean | `true` | — | Agents may cross both ways. Off: from this node to the far end only. |
| `duration` | number | — | 0… | Seconds the action should take for scripts that honour it (0 = their choice). |
| `endNode` | node | — | — | Node at the far end. Empty = the node position plus endOffset. |
| `endOffset` | table | `{0, 0, 4}` | — | Far end relative to this node (world axes), used when endNode is empty. |
| `navMap` | node | — | — | NavMap3D to join. Empty = the first baked NavMap3D of the world. |
| `state` | string | `unlinked` | — | linked once a NavMap3D has accepted the link. |

Methods:

- `NavLink3D:getLink()` — The link the NavMap3D holds for this node, or nil.
- `NavLink3D:scriptUpdate()` — Adds the link to its NavMap3D, or removes it when the map is gone, every frame.
- `NavLink3D:update()` — Adds the link to its NavMap3D, or removes it when the map is gone, every frame.

### NavMap3D

Navigation map (grid, waypoints, NavMesh) that agents search for paths on. Plugin: pathfinding.

Example from the source:

```lua
local map = world:create('NavMap3D', { position = { 0, 0, 0 }, areaSize = { 120, 120 } })
map:bake()                                        -- samples the physics world
local path = map:findPath({ x, y, z }, { x2, y2, z2 })
```

Base class and inherited properties: [Node3D](spatial.md#node3d) → [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `agentHeight` | number | — | 0… | Free height a cell needs above its surface. |
| `agentRadius` | number | — | 0… | Blocked cells grow by whole cells of this radius (radius / cellSize, rounded down) so routes keep clear of walls. |
| `areaSize` | table | `{100, 100}` | — | Width and depth (X, Z) of the baked region, centered on the node. |
| `castBottom` | number | `-50` | — | Height below the node where baking rays stop. |
| `castTop` | number | `50` | — | Height above the node where baking rays start. |
| `cellSize` | number | — | 0.05… | Edge of one navigation cell, in world units. Smaller is more exact and slower to bake. |
| `floors` | number | — | 1… | Number of storeys (car park, bridge). A collider belongs to a floor through its navFloor setting. |
| `maxSlope` | number | — | 0…89 | Steepest walkable surface, in degrees. |
| `maxStep` | number | — | 0… | Largest height jump between neighboring cells before the edge counts as a cliff; also joins floors. |
| `meshFlatness` | number | — | 0… | Largest height difference inside one NavMesh polygon. Lower values follow slopes more closely with more polygons. |
| `meshTile` | number | — | 4…64 | Cells per side of one NavMesh tile. Obstacles rebuild whole tiles, so smaller tiles update faster but make more polygons. |

Methods:

- `NavMap3D:addLink(options)` — Joins two places with an action; see Mesh:addLink. `options.from` / `options.to` are { x, y, z } world points (snapped to the nearest walkable cell). Returns the link or nil.
- `NavMap3D:addObstacle(shape)` — Blocks a shape until removed: { kind = 'circle', x, z, radius } or { kind = 'box', x, z, halfX, halfZ, angle }, optionally { y, height } to affect one floor. Returns a handle for moveObstacle / removeObstacle. NavObstacle3D nodes do this for you.
- `NavMap3D:applyAreas()` — Stamps the area name of every enabled NavArea3D of the world into the cells it covers (the first listed wins where boxes overlap). Called by the bake and whenever an area changes.
- `NavMap3D:bake(physics)` — Samples the physics world and builds the navigation layers. Returns the number of walkable cells. `physics` defaults to the node's world physics.
- `NavMap3D:findPath(from, to, options)` — Route between { x, y, z } points (y = the height of the surface, or of a car above it). Returns a Path with { x, y, z } points and `levels`, or nil, reason. The last routes are kept for the debug view.
- `NavMap3D:findSmoothPath(from, to, options)` — Straight route over the NavMesh between { x, y, z } points: the corners of the shortest path, not a cell chain. Returns a Path (`levels`, `revision`) or nil, reason. Obstacles added with addObstacle are already respected.
- `NavMap3D:getClearance()` — What a walker may be like to fit the baked mesh: blocked cells grew by whole cells of `agentRadius`, so a walker's centre stays at least `radius` from any wall, and `height` is the free space above every cell.
- `NavMap3D:getCrowd()` — The crowd that steers this map's NavAgent3D nodes (created on first use).
- `NavMap3D:getMap()` — Returns the baked navigation map object, or nil before baking.
- `NavMap3D:getMesh()` — Returns the navigation mesh object, or nil before baking.
- `NavMap3D:isBaked()` — Returns true once the map has been baked.
- `NavMap3D:levelAt(x, y, z, tolerance)` — Returns the floor level at a point x, y, z within a tolerance, or nil when there is no walkable floor there.
- `NavMap3D:moveObstacle(handle, x, z, change)` — Moves a dynamic obstacle handle to x, z; change is the allowed height change.
- `NavMap3D:removeLink(link)` — Removes a link added to the map.
- `NavMap3D:removeObstacle(handle)` — Removes a dynamic obstacle by its handle.
- `NavMap3D:scriptUpdate(dt)` — Runs the crowd every frame once something uses it.
- `NavMap3D:setLinkEnabled(link, enabled)` — Turns a link on or off without removing it.
- `NavMap3D:update(dt)` — Runs the crowd every frame once something uses it.

### NavObstacle3D

Dynamic obstacle that cuts the navigation map. Plugin: pathfinding.

Example from the source:

```lua
world:create('NavObstacle3D', { shape = 'Circle', radius = 2, position = { 10, 0, 4 } })
```

Base class and inherited properties: [Node3D](spatial.md#node3d) → [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `blocking` | boolean | `true` | — | Turn the obstacle on and off without removing the node. |
| `height` | number | — | 0… | Only block floors whose surface is within this height of the node (0 = every floor). |
| `navMap` | node | — | — | NavMap3D to block. Empty = the first baked NavMap3D of the world. |
| `radius` | number | — | 0.05… | Radius of the circle. *Shown when `shape` = `Circle`.* |
| `shape` | string | — | `Circle`, `Box` | Footprint on the ground. |
| `size` | table | `{2, 2}` | — | Width and depth (X, Z) of the box; it turns with the node around Y. *Shown when `shape` = `Box`.* |

Methods:

- `NavObstacle3D:scriptUpdate()` — Adds the obstacle to its NavMap3D while it is blocking, and removes it otherwise, every frame.
- `NavObstacle3D:update()` — Adds the obstacle to its NavMap3D while it is blocking, and removes it otherwise, every frame.

### Ragdoll3D

Turns a skinned humanoid into a physical ragdoll and back. Plugin: ragdoll.

Example from the source:

```lua
local ragdoll = world:create('Ragdoll3D', { source = characterBody }, modelRoot)
ragdoll.active = true          -- capsules per limb take over the animated pose
ragdoll:getBody('Hips')        -- the Body3D of a segment; follow it with a camera
ragdoll.active = false         -- the animation drives the skeleton again
```

Base class and inherited properties: [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `active` | boolean | `false` | — | On: the skeleton follows physical bodies. Off: the animation drives it. |
| `damping` | number | — | 0…10 | Linear and angular damping: higher settles sooner. |
| `density` | number | — | 0.01… | Mass per volume of every segment. |
| `friction` | number | — | 0…4 | Surface friction of the segments. |
| `jointLimit` | number | — | 0…180 | Swing and twist limit of the joints in degrees (scaled per joint). |
| `priority` | number | `100` | — | Order among the modifiers of one model; lower runs first. |
| `rig` | string | — | `Humanoid` | How the bones are grouped into segments. |
| `source` | node | — | — | Body whose velocity the ragdoll starts with (the character body). |
| `status` | string | `''` | — | Why the ragdoll could not start, if it could not. |
| `thickness` | number | — | 0.05…0.5 | Capsule radius as a fraction of the segment length. |

Methods:

- `Ragdoll3D:getBody(name)` — The Body3D of a segment ('Hips', 'Chest', 'Head', 'UpperArmL', 'ShinR', ...), or nil while the ragdoll is off.
- `Ragdoll3D:process()` — Called by the Animator after sampling the pose.
- `Ragdoll3D:scriptUpdate()` — Connects the ragdoll to its model and keeps the bodies and joints in step every frame.
- `Ragdoll3D:update()` — Connects the ragdoll to its model and keeps the bodies and joints in step every frame.

### UIStyler

Applies style sheets and themes to UI nodes. Plugin: uiStyler.

Example from the source:

```lua
local node = world:create('UIStyler', { theme = 'dark', stylesFolder = 'scene://styles' })
node:bind(scene.root:find('World3D/World2D'), scene.resources) -- the UI the sheet styles and the scope that resolves scene://
node:getStyler():style('Button2D', { backgroundColor = '$button' })   -- code rules still work
```

Base class and inherited properties: [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `stylesFolder` | string | `''` | — | Folder of style files (scene://styles). A file returns { selector = { property = value } }. |
| `theme` | string | — | `dark`, `light` | Token set the style rules read through $name values. Changing it restyles the UI. |

Methods:

- `UIStyler:bind(ui, resources)` — Connects the sheet to a screen UI (the scene's `ui`) and styles it.
- `UIStyler:getStyler()` — Returns the styler object that holds the rules and the theme (style, sheet, loadStyles, setTheme ...).
- `UIStyler:scriptUpdate()` — Applies the styles to the UI under the node every frame the rules or the theme changed.
- `UIStyler:setTheme(name)` — Switches the theme from code and keeps the `theme` property in step.
- `UIStyler:update()` — Applies the styles to the UI under the node every frame the rules or the theme changed.

<!-- book:nav -->
---
**Katsa book** · chapter 11, Node reference · page 13 of 13

[← UI nodes](ui.md) · [Contents](../../book/README.md) · [katsa API reference →](../api/README.md)
<!-- /book:nav -->
