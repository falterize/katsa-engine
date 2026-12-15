# engine.animation.values.stepValue

*Модуль API*

Покадровые значения игры для фиксированного шага, сэмплируемые по коэффициенту интерполяции физики, чтобы визуал оставался плавным.

<!-- generated:begin -->
Engine module `source.engine.animation.values.stepValue`.

## `alphaOf`

Source: source/engine/animation/values/stepValue.lua:40

    function StepValue.alphaOf(physics)

Matches Body3D:getRenderMatrix: paused or non-interpolating solvers show the latest state.

## `capture`

Source: source/engine/animation/values/stepValue.lua:19

    function StepValue:capture(value)

Call exactly once per fixed step, after the step changed the value.

## `new`

Source: source/engine/animation/values/stepValue.lua:10

    function StepValue.new(initial, angular)

NO COMMENT

## `reset`

Source: source/engine/animation/values/stepValue.lua:25

    function StepValue:reset(value)

Teleports and scene starts must not blend from stale history.

## `sample`

Source: source/engine/animation/values/stepValue.lua:29

    function StepValue:sample(alpha)

NO COMMENT

## `sampleFor`

Source: source/engine/animation/values/stepValue.lua:47

    function StepValue:sampleFor(physics)

NO COMMENT
<!-- generated:end -->
