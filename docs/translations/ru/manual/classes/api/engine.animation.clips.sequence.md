# engine.animation.clips.sequence

*Модуль API*

Проигрывает временную последовательность шагов, например скриптовую анимацию или сцену.

<!-- generated:begin -->
Engine module `source.engine.animation.clips.sequence`.

## `evaluate`

Source: source/engine/animation/clips/sequence.lua:122

    function Sequence.evaluate(points, time, interpolation, out)

NO COMMENT

## `handleTimes`

Source: source/engine/animation/clips/sequence.lua:11

    function Sequence.handleTimes(a, b)

NO COMMENT

## `linear`

Source: source/engine/animation/clips/sequence.lua:169

    function Sequence.linear(a, b)

NO COMMENT

## `validate`

Source: source/engine/animation/clips/sequence.lua:19

    function Sequence.validate(points)

A sequence has one point or more. One point (at any time) holds its value over the whole 0..1;
before the first point and after the last the end values hold.
<!-- generated:end -->
