# engine.audio.muLaw

*API module*

The μ-law codec used for voice: one byte per sample.

<!-- generated:begin -->
Engine module `source.engine.audio.muLaw`.

## `decode`

Source: source/engine/audio/muLaw.lua:62

    function MuLaw.decode(bytes)

Returns an int16 cdata array and its length.

## `decodeSample`

Source: source/engine/audio/muLaw.lua:42

    function MuLaw.decodeSample(byte)

NO COMMENT

## `encode`

Source: source/engine/audio/muLaw.lua:47

    function MuLaw.encode(samples, count)

`samples` is a 0-based int16 cdata array or a 1-based Lua table; returns a byte string.

## `encodeSample`

Source: source/engine/audio/muLaw.lua:38

    function MuLaw.encodeSample(sample)

NO COMMENT
<!-- generated:end -->
