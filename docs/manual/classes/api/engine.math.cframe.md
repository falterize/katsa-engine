# engine.math.cframe

*API module*

Coordinate frames: a position and an orientation, with composition and inversion.

<!-- generated:begin -->
Engine module `source.engine.math.cframe`.

## `angles`

Source: source/engine/math/cframe.lua:58

    function CFrame.angles(x, y, z)

NO COMMENT

## `fromAffine`

Source: source/engine/math/cframe.lua:53

    function CFrame.fromAffine(matrix)

The rigid part (position and rotation, no scale) of an affine matrix.

## `fromAxisAngle`

Source: source/engine/math/cframe.lua:62

    function CFrame.fromAxisAngle(axis, angle)

NO COMMENT

## `fromMatrix`

Source: source/engine/math/cframe.lua:24

    function CFrame.fromMatrix(position, right, up, forward)

NO COMMENT

## `inverse`

Source: source/engine/math/cframe.lua:110

    function CFrame:inverse()

NO COMMENT

## `lerp`

Source: source/engine/math/cframe.lua:179

    function CFrame:lerp(other, t)

NO COMMENT

## `lookAt`

Source: source/engine/math/cframe.lua:71

    function CFrame.lookAt(position, target, up)

NO COMMENT

## `lookVector`

Source: source/engine/math/cframe.lua:97

    function CFrame:lookVector()

NO COMMENT

## `matrixToQuaternion`

Source: source/engine/math/cframe.lua:157

    local function quaternion(m)

NO COMMENT

## `new`

Source: source/engine/math/cframe.lua:15

    function CFrame.new(x, y, z)

NO COMMENT

## `pointToObjectSpace`

Source: source/engine/math/cframe.lua:132

    function CFrame:pointToObjectSpace(v)

NO COMMENT

## `pointToWorldSpace`

Source: source/engine/math/cframe.lua:102

    function CFrame:pointToWorldSpace(v)

NO COMMENT

## `position`

Source: source/engine/math/cframe.lua:82

    function CFrame:position()

NO COMMENT

## `rightVector`

Source: source/engine/math/cframe.lua:87

    function CFrame:rightVector()

NO COMMENT

## `toEulerAngles`

Source: source/engine/math/cframe.lua:148

    function CFrame:toEulerAngles()

NO COMMENT

## `toMatrix`

Source: source/engine/math/cframe.lua:210

    function CFrame:toMatrix()

NO COMMENT

## `toObjectSpace`

Source: source/engine/math/cframe.lua:144

    function CFrame:toObjectSpace(other)

NO COMMENT

## `toWorldSpace`

Source: source/engine/math/cframe.lua:140

    function CFrame:toWorldSpace(other)

NO COMMENT

## `upVector`

Source: source/engine/math/cframe.lua:92

    function CFrame:upVector()

NO COMMENT

## `vectorToObjectSpace`

Source: source/engine/math/cframe.lua:136

    function CFrame:vectorToObjectSpace(v)

NO COMMENT

## `vectorToWorldSpace`

Source: source/engine/math/cframe.lua:106

    function CFrame:vectorToWorldSpace(v)

NO COMMENT
<!-- generated:end -->
