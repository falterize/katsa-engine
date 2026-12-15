# Animation trees

Blending many clips from a few numbers: walk speed, grounded, a jump request.

**You will learn**

- an `AnimationTree` with a state machine,
- the parameters you set,
- the graph nodes.

## A tree

An `AnimationTree` decides **weights and speeds** of the clips of one `Animator`. The clips stay normal tracks, so masks, layers and root motion still work.

```lua
-- fragment
local tree = world:create('AnimationTree', {
    definition = {
        type = 'StateMachine', start = 'Ground',
        states = {
            Ground = { type = 'Blend1D', param = 'speed', points = {
                { 0, 'Idle' }, { 1, 'Walk' }, { 2, 'Run' } } },
            Air = { clip = 'Fall' },
        },
        transitions = {
            { from = 'Ground', to = 'Air', when = function(p) return not p.grounded end, fade = 0.15 },
            { from = 'Air', to = 'Ground', when = 'grounded', fade = 0.1 },
        },
    },
}, modelRoot)              -- under the model, or set animator = model.animator
```

Every frame your code writes the facts and the tree turns them into poses:

```lua
-- fragment
tree:set('speed', character.speed)
tree:set('grounded', onGround)
tree:trigger('jump')           -- a one-frame request, read by a OneShot
tree:travel('Air')             -- go to a state by the shortest path
tree.stateChanged:connect(function(machine, from, to) print(from, to) end)
```

A large graph can live in a Lua file that returns the definition table: set `definitionFile`.

## Graph nodes

| Type | Does |
| --- | --- |
| `Animation` (a clip name, or `{ clip = 'Walk', speed, loopMode, startTime, endTime }`) | plays one clip |
| `Blend`, `Blend3` | mix two or three inputs by `amount` |
| `Blend1D` | clips along one parameter; neighbours are mixed |
| `Blend2D` | clips on a plane (`x`, `y`), triangulated |
| `Add2`, `Add3`, `Sub2` | additive clips over a base pose |
| `OneShot` | plays a clip once over an input when requested (an attack) |
| `Transition` | one of several inputs, chosen by a parameter, with a crossfade |
| `TimeScale`, `TimeSeek` | change the speed or move to a time |
| `StateMachine` | states, transitions (`when`, `onFinish`), `travel`, `priority` |

`Blend1D` and `Blend2D` keep their clips in step so a walk and a run do not drift apart. A `filter` (bone names or `{ Bone = weight }`) on a blend limits it to some bones: aim with the arms while the legs keep running.

## Retargeting

Clips made for one skeleton can drive another with matching bone names; the tree needs no change. Bones that do not exist in the target are skipped. Name mismatches are the usual reason a clip plays "half": compare the bone lists.

!!! tip
    Put your state logic in the tree and your gameplay logic in Lua. The tree answers "which clips, how strongly"; your code answers "is the player grounded".

**Next:** [Inverse kinematics](13-inverse-kinematics.md).
