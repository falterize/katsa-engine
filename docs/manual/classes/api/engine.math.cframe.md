# engine.math.cframe

*API module*

Coordinate frames: a position and an orientation, with composition and inversion.

<!-- generated:begin -->
Engine module `source.engine.math.cframe`.

## `angles`

Source: source/engine/math/cframe.lua:61

    function CFrame.angles(x, y, z)

NO COMMENT

## `fromAffine`

Source: source/engine/math/cframe.lua:56

    function CFrame.fromAffine(matrix)

The rigid part (position and rotation, no scale) of an affine matrix.

## `fromAxisAngle`

Source: source/engine/math/cframe.lua:65

    function CFrame.fromAxisAngle(axis, angle)

NO COMMENT

## `fromMatrix`

Source: source/engine/math/cframe.lua:25

    function CFrame.fromMatrix(position, right, up, forward)

NO COMMENT

## `inverse`

Source: source/engine/math/cframe.lua:113

    function CFrame:inverse()

NO COMMENT

## `lerp`

Source: source/engine/math/cframe.lua:182

    function CFrame:lerp(other, t)

NO COMMENT

## `lookAt`

Source: source/engine/math/cframe.lua:74

    function CFrame.lookAt(position, target, up)

NO COMMENT

## `lookVector`

Source: source/engine/math/cframe.lua:100

    function CFrame:lookVector()

NO COMMENT

## `matrixToQuaternion`

Source: source/engine/math/cframe.lua:160

    local function quaternion(m)

NO COMMENT

## `new`

Source: source/engine/math/cframe.lua:16

    function CFrame.new(x, y, z)

NO COMMENT

## `pointToObjectSpace`

Source: source/engine/math/cframe.lua:135

    function CFrame:pointToObjectSpace(v)

NO COMMENT

## `pointToWorldSpace`

Source: source/engine/math/cframe.lua:105

    function CFrame:pointToWorldSpace(v)

NO COMMENT

## `position`

Source: source/engine/math/cframe.lua:85

    function CFrame:position()

NO COMMENT

## `rightVector`

Source: source/engine/math/cframe.lua:90

    function CFrame:rightVector()

NO COMMENT

## `toEulerAngles`

Source: source/engine/math/cframe.lua:151

    function CFrame:toEulerAngles()

NO COMMENT

## `toMatrix`

Source: source/engine/math/cframe.lua:213

    function CFrame:toMatrix()

NO COMMENT

## `toObjectSpace`

Source: source/engine/math/cframe.lua:147

    function CFrame:toObjectSpace(other)

NO COMMENT

## `toWorldSpace`

Source: source/engine/math/cframe.lua:143

    function CFrame:toWorldSpace(other)

NO COMMENT

## `upVector`

Source: source/engine/math/cframe.lua:95

    function CFrame:upVector()

NO COMMENT

## `vectorToObjectSpace`

Source: source/engine/math/cframe.lua:139

    function CFrame:vectorToObjectSpace(v)

NO COMMENT

## `vectorToWorldSpace`

Source: source/engine/math/cframe.lua:109

    function CFrame:vectorToWorldSpace(v)

NO COMMENT
<!-- generated:end -->
