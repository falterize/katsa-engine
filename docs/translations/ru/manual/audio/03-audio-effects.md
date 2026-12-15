# Аудиоэффекты

Реверберация, эхо, фильтры и высота тона как дочерние узлы.

**Вы узнаете**

- какие бывают эффекты,
- куда их ставить,
- каковы их ограничения.

## Эффекты — дети

Эффект — узел, поставленный **непосредственно под** `Sound` или `SoundGroup`. У него есть `enabled` и `volume`, а также `status` только для чтения.

```lua
-- fragment
local voice = world:create('Sound', { name = 'Voice', source = 'shared://audio/effects/click.wav' })
local reverb = world:create('SoundReverb', { decayTime = 1.8, gain = 0.35 }, voice)
local echo = world:create('SoundEcho', { delay = 0.2, feedback = 0.4 }, voice)
reverb.enabled = false          -- выключить, не удаляя
```

| Узел | Основные настройки | Что делает |
| --- | --- | --- |
| `SoundReverb` | `gain`, `decayTime`, `density`, `diffusion` | комната или пещера |
| `SoundEcho` | `delay`, `tapDelay`, `damping`, `feedback`, `spread` | повторы |
| `SoundChorus` | `waveform`, `rate`, `depth`, `feedback`, `delay` | более густой, колеблющийся голос |
| `SoundDistortion` | `gain`, `edge` | грубый, перегруженный звук |
| `SoundPitch` | `playbackSpeed` | умножает скорость источника, меняя высоту и длительность (не растяжение времени) |
| `SoundFilter` | `filterType`, `highGain`, `lowGain`, `volume` | нижних, верхних или полосовых частот: приглушённый голос за стеной |

Поставьте эффект на `SoundGroup`, чтобы применить его ко всем звукам группы: одна реверберация на всю часть «внутри пещеры». Эффекты групп делят один родной слот.

## Ограничения

- Реверберация, эхо, хорус и искажение — это *ответвления*, добавляемые к сухому звуку, а не последовательная цепочка, и устройство допускает ограниченное число ответвлений на источник (`katsa.audio.getMaxSourceEffects()`). Лишние эффекты пропускаются, и `status` об этом сообщает.
- `highGain` и `lowGain` фильтра — нормированные усиления, а не частоты в герцах.
- Общий «хвост» эффекта группы может звучать после остановки одного звука.
- Без поддержки эффектов на устройстве (`katsa.audio.isEffectsSupported()` ложно) сухой звук всё равно играет.

Пример «listening lab» проигрывает короткий образец с пресетами Dry, Reverb, Echo, Chorus, Distortion, Low и High pitch, Low-pass и Group reverb: откройте его и послушайте каждую настройку.

!!! info "Реальное железо"
    Эффекты зависят от устройства и OpenAL. Песочница проверяет состояние и усиления, а не то, что вы слышите.

**Дальше:** [Эффекты: частицы](../effects/01-particles.md).
