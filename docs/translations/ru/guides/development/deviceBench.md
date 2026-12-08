# Бенчмарк устройства

`tools/diagnostics/androidBench` — автономная игра (собственный `main.lua`, без сцен), замеряющая
места, в которых телефон, как подозревают, медленный, и печатающая таблицу на экране и в логе:

| Строка | О чём говорит |
| --- | --- |
| Lua math cold / warm, Lua strings | скорость процессора и прогрев JIT (холодный и тёплый) |
| shader compile, 4 programs | стоимость компилятора шейдеров драйвера (общая и худшая) |
| window size x20000 / x2000 | стоимость вызова SDL, который платформа кэширует на кадр |
| idle, 200 rects, 20 overdraws, 2000 rects, 120 text lines | fps и мс отрисовки на CPU при одной нагрузке за раз: филлрейт (overdraws) против отправки отрисовки и против текста |
| drag test | число касаний, доставленных за кадр, пока палец перетаскивает (после завершения таблицы) |

Касание завершённого экрана запускает его снова (второй запуск показывает тёплые значения).

## Сборка

Запустите workflow **native** на странице Actions с отмеченным *bench* и установите `katsa-bench-apk`. Это
приложение «Katsa Bench» (`org.katsa.bench`), оно ставится рядом с игрой.
Локально: `python3 android/prepare.py --abis arm64-v8a --project tools/diagnostics/androidBench`,
затем сборка Gradle, как в [сборке](../katsa/building.md). На ПК игра запускается из
архива: `python3 tools/build/packageKatsa.py --source . --project tools/diagnostics/androidBench
--with-runtime --output bench.katsa` и `luajit tools/dev/katsa.lua bench.katsa` (программный GL, поэтому
осмысленны только строки CPU).
