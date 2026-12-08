# Постобработка

Постобработка следует Environment из Godot: каждый эффект — отдельная секция 3D `Environment` с
переключателем `enabled`. Каждый эффект по умолчанию выключен, поэтому сцена выглядит так же, пока не
включит его. В Workspace секции — строки `Glow`, `SSAO`, `DepthOfField` и `Adjustments` под `Environment`;
экранное сглаживание — `screenSpaceAA` в `Rendering`. Объёмный туман — режим сцены `Fog` (ниже).

```lua
local e = scene.world.environment
e.glow.enabled = true
e.ssao.enabled, e.ssao.radius = true, 12      -- radius in world units
e.depthOfField.enabled, e.depthOfField.farDistance = true, 600
e.adjustments.enabled, e.adjustments.saturation = true, 1.2
e.fog.enabled, e.fog.volumetric = true, true  -- ray-marched fog with light shafts
e.render.screenSpaceAA = 'FXAA'
```

Порядок цепочки: сцена, SSAO, объёмный туман, глубина резкости, glow + adjustments, FXAA. Пользовательский
интерфейс рисуется после цепочки, поэтому он никогда не размывается и не затемняется. Выполняются только
включённые проходы.

| Секция | Свойства |
| --- | --- |
| `glow` | `intensity` 0.8, `strength` 1, `mix` 0.05, `bloom` 0, `blendMode` (Additive, Screen, Softlight, Replace, Mix), `hdrThreshold` 0.8, `hdrScale` 2, `levels` 5 |
| `ssao` | `quality` (Low 8, Medium 12, High 20 выборок), `radius` 1, `intensity` 2, `power` 1.5. При `intensity` 1 или меньше затенение угасает линейно; выше 1 кривая углубляет его без обрезки до чёрного (полное затенение остаётся 1). Затенение половинного разрешения повышается с весами по сходству глубины, поэтому не заходит за силуэты |
| `depthOfField` | `farEnabled`, `farDistance`, `farTransition`, `nearEnabled`, `nearDistance`, `nearTransition`, `amount` 0.1, `quality` (Low 8, Medium 16, High 32 выборки) |
| `adjustments` | `brightness`, `contrast`, `saturation`, `colorCorrection` (изображение-таблица поиска), `colorCorrectionStrength` |
| `fog` | Простой туман: `enabled`, `color`, `density`, `mode`, `offset`, `endDistance`, `maxOpacity`. Объёмный режим: `volumetric` (заменяет простое смешивание), `quality` (Low 16 шагов / Medium 32 шага, оба в половинном разрешении; High 48 шагов в полном), `volumetricDistance` 120, `heightFalloff`, `baseHeight`, `anisotropy` 0.6, `lightEnergy` 1, `lightClearing` (включено по умолчанию: точечные и прожекторные источники разрежают туман, сквозь который светят, каждый по своему `fogClearing`, по умолчанию 0.5), `ambient` 0.3, `shadows`, `skyAffect` |
| `render.screenSpaceAA` | `Disabled` или `FXAA` (работает вместе с MSAA) |

## Отличия от Godot

- Сцена рендерится в 8 битах и тонально компрессируется внутри шейдеров материалов, поэтому порог glow (`hdrThreshold`) измеряется после тональной компрессии, в диапазоне 0..1. Godot измеряет его в HDR.
- Цветокоррекция принимает полосу-таблицу поиска из N срезов, шириной N*N и высотой N (например, 256x16), а не 3D-текстуру.
- SSAO и глубина резкости читают глубину пакетной непрозрачной сцены; прозрачные поверхности и альфа-вырезы в неё не входят. SSAO применяется к готовому изображению, а не только к ambient-свету. Цели постобработки могут быть меньше текстуры глубины, поэтому SSAO всегда читает глубину в центрах текселей (`snapToDepthTexel` в `chunks/depth.glsl`); выборка nearest на границе текселя случайно берёт одного из соседей и ломала нормаль поверхности.
- Встроенного TAA нет, но его входы есть для `Shader2D`: `hint_velocity_texture` (покадровое движение 3D-рендера, вычисляется только когда шейдер просит) и `hint_history_texture` (собственный предыдущий кадр шейдера); см. `shaders.md`. Виньетки тоже нет: поместите поверх экрана `ImageRect` с радиальным градиентом.
- Объёмный туман — это трассировка лучей в экранном пространстве, а не froxel-сетка Godot. Он освещается солнцем (с его каскадными тенями, что даёт лучи света), каждым точечным и прожекторным источником (ореолы и конусы; их карты теней учитываются только в качестве High) и ambient-слагаемым. Свет, видимый сквозь туман, следует фазовой функции Хеньи–Гринстейна (`anisotropy`).

## Профили качества

`Environment:applyQualityProfile('Low' | 'Medium' | 'High')` также задаёт качество SSAO и глубины резкости и
число уровней glow; ни один эффект не отключается.

## Стоимость и кэширование

Кадр, который рендерер переиспользует (ничего не двигалось), всё равно выполняет включённые проходы; смена
любой настройки постобработки заставляет перерисовать саму сцену один раз, потому что глубина и цепочка
зависят от настроек. SSAO нужен проход глубины для непрозрачной геометрии, если ранний проход глубины не
выполнялся.

Тесты: `--test-v108.7.post` (`v108_7/postProcessing.lua`). Эталонная сцена — `graphicsLab` («Maximum
graphics»), в которой есть переключатель на каждый эффект.
