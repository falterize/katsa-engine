# Плагин ImGui

`imgui` вводит [Dear ImGui](https://github.com/ocornut/imgui) (ветка docking, 1.93) в сцены. Это
плагин, остающийся внутри `source/plugins/tools/imgui`: там живут исходники, бинарные файлы, биндинг LuaJIT FFI
и бэкенд katsa, а ядро никогда его не подключает. Собственные инструменты движка
(Stats, Debug, Profiler, Console) — окна ImGui, когда библиотека загружается; без неё
остаются старые панели (Stats, Tools, меню Debug, консоль). Только Workspace и
Inspector остаются на собственном UI движка.

## Использование

Горячие клавиши в каждой сцене: **F1** Console, **F3** Stats, **F4** Debug, **F10** — строка меню
*Tools* (она также открывает Profiler). У **Debug** по вкладке на область (2D Physics, 3D Physics,
Rendering, Directions, Diagnostics) с переключателями старого меню Debug; **Profiler** показывает
тайминги стадий CPU, график кадров, запись и экспорт и журнал ошибок; **Console** следит за
`katsa.log` с фильтрами по уровню и тексту, экспортом и Clear.
Окна можно перетаскивать, менять размер и прокручивать. Мышь и касания захватываются только над окном,
так что игра продолжает получать всё остальное.

Ваши собственные окна — узел:

```lua
local layer = world:create('ImGuiLayer', { name = 'Gui', theme = 'Dark', scale = 1 })
layer.gui:connect(function(ig)
    if ig.begin('Spawner') then
        if ig.button('Spawn') then spawn() end
        ig.text('Bodies: ' .. count)
    end
    ig.finish()  -- always, even when the window is collapsed
end)
```

| Свойство | Значение |
| --- | --- |
| `theme` | `Dark`, `Light` или `Classic` |
| `scale` | масштаб UI (0.5 .. 3) |
| `showDemo` | демо-окно самого ImGui |

Сцены подключают его через `plugins = { imgui = true }` или берут хост, который `Game` присоединяет сам.

<details><summary>API Lua (`ig`)</summary><br>

`ig` оборачивает частые вызовы и для всего остального откатывается к сырой C-функции:
`ig.Name(...)` вызывает `C.igName(...)`.

| Группа | Функции |
| --- | --- |
| Окна | `begin(name, open, flags) -> visible, open`, `finish()`, `setNextWindowPos/Size/BgAlpha`, `beginChild/endChild` |
| Текст | `text`, `textDisabled`, `textWrapped`, `textColored` |
| Раскладка | `separator`, `sameLine`, `spacing`, `indent`, `unindent`, `pushID`, `popID`, `setNextItemWidth` |
| Виджеты | `button`, `checkbox -> changed, value`, `sliderFloat`, `sliderInt`, `dragFloat`, `combo(label, index, items)`, `colorEdit3`, `inputText(label, text) -> changed, text`, `selectable`, `progressBar`, `collapsingHeader`, `treeNode/treePop`, `plotLines` |
| Таблицы | `beginTable`, `endTable`, `tableSetupColumn`, `tableHeadersRow`, `tableNextRow`, `tableNextColumn` |
| Меню | `beginMainMenuBar/endMainMenuBar`, `beginMenu/endMenu`, `menuItem` |

`ig.C` — сырая таблица cimgui, а `ig.ffi` — модуль FFI для случаев, которые обёртка не покрывает.

</details>

<details><summary>Добавление окна инструмента движка</summary><br>

Инструмент — это файл в `source/plugins/tools/imgui/tools/`, перечисленный в `source/plugins/tools/imgui/tools/init.lua`:
`{ id, title, key?, new(), draw(ig, scene, state, host) }`. `new` возвращает приватное
состояние инструмента, `key` — горячая клавиша, `draw` выполняется каждый кадр, пока инструмент открыт (`host:close(id)` закрывает
его). Образцы — `stats.lua` и `debug.lua`. Инструменты читают сцену через её публичные
методы (`toggleMusic`, `playSound`, `toggleBillboards`, ...) и поля (`scene.manager.time`,
`scene.camera`); старые кнопки и окна хранят для остального по нескольку своих строк.

</details>

<details><summary>Как это устроено (архитектура)</summary><br>

| Папка | Роль |
| --- | --- |
| `vendor/cimgui` | исходники cimgui и Dear ImGui без изменений (закрепления в `vendor/cimgui/UPSTREAM.md`) |
| `native/<os>-<arch>/` | скомпилированная библиотека (`libcimgui.so`, `cimgui.dll`) |
| `binding/` | `cimgui.ffi.h` (сгенерированный cdef), `library.lua` (загружает бинарный файл), `api.lua` (обёртка `ig`) |
| `backend/` | клей katsa: `input`, `keymap`, `textures`, `renderer`, `init` (контекст и кадр) |
| `tools/`, `host.lua` | окна движка и интеграция со сценой |
| `build/` | скрипты, перегенерирующие cdef и собирающие бинарный файл |

Рендеринг использует меши `katsa.graphics`, а не сырой GL, поэтому кэш состояния рендера остаётся правдивым:
`ImDrawVert` (положение, uv, байты rgba) — ровно формат вершины katsa по умолчанию, индексы 16-битные,
а каждая команда отрисовки — `setDrawRange` с ножницами. Шрифты используют текстурный протокол ImGui
(`RendererHasTextures`); `backend/textures.lua` превращает его запросы в изображения katsa.

`Library.load()` возвращает `{ ffi, C, hash, platform }` либо `nil` и причину, когда для платформы
нет бинарного файла. Бинарный файл копируется в каталог сохранений под хешем содержимого до
загрузки (как в бэкенде Jolt), а Android загружает библиотеку, упакованную в APK.

</details>

<details><summary>Сборка нативной библиотеки</summary><br>

Бинарные файлы закоммичены для Linux x64, Windows x64 и трёх ABI Android (собираются workflow `imgui`). Для macOS их пока нет: соберите на этой платформе:

```sh
python3 source/plugins/tools/imgui/build/buildNative.py                      # Linux, macOS (g++)
python3 source/plugins/tools/imgui/build/buildNative.py                      # Windows: from an MSYS2 MinGW-w64 shell
ANDROID_NDK_HOME=/path/to/ndk python3 source/plugins/tools/imgui/build/buildNative.py --android-abi arm64-v8a
python3 source/plugins/tools/imgui/build/generateBindings.py                 # after updating vendor/cimgui
```

Workflow GitHub Actions `imgui` (`.github/workflows/imgui.yml`, его можно запускать и вручную) собирает
`cimgui.dll` для Windows x64 и `libcimgui.so` для трёх ABI Android и выгружает их как
артефакты; скопируйте их в `native/` и закоммитьте.

Результат попадает в `native/<os>-<arch>/`. Пока для платформы нет бинарного файла, сцена работает
со старой панелью Stats и кнопкой Tools, а `ImGui.reason()` сообщает, чего не хватает.

</details>

<details><summary>Привязка другой нативной библиотеки (шаблон)</summary><br>

Плагин — образец для любой C-библиотеки:

1. Положите её исходники в `vendor/`, а бинарные файлы в `native/<os>-<arch>/` внутри одной папки плагина.
2. Сгенерируйте заголовок cdef препроцессором (`build/generateBindings.py`) и выполните `ffi.cdef` один раз.
3. Напишите `library.lua`: выберите бинарный файл для платформы, загрузите его через
   `source.katsa.core.native.native`, возвращайте `nil, reason`, а не выбрасывайте ошибку, когда его нет.
4. Оберните используемые вызовы в небольшой API на Lua, остальное пусть проваливается к сырым функциям.
5. Платформенный клей (ввод, отрисовку) держите в бэкенде, который говорит только с API `katsa.*`.
6. Сделайте функцию необязательной: движок должен работать, с запасным вариантом, когда библиотека не загрузилась.

</details>

<details><summary>Устранение неполадок</summary><br>

- **`?` вместо букв**: встроенный шрифт ImGui только латинский; бэкенд загружает DejaVu Sans (`options.font` выбирает другой TTF).
- **`Missing ImGui native library`**: для этой платформы нет бинарного файла, соберите его (выше).
- **Процесс падает с `imgui.cpp: Assertion ...`**: ImGui делает assert при неверном использовании API (несбалансированные
  `begin`/`finish`, столбцы таблицы с размером без политики размеров). Сообщение называет окно.
- **Окна закрывают экранный джойстик**: окна стартуют в верхней половине; оттащите их.
- **Нет окна Stats**: F3 переключает его; проверьте `scene:module('editor').reason`, если библиотека не загрузилась.

</details>

## Панель инструментов, Explorer и Properties

Верхняя панель сцены — панель инструментов ImGui из записей `host:addToolbarItem`: плагин `devTools` добавляет Stats, Console, Debug, Explorer и Properties, проект — свои кнопки (примеры добавляют Menu и Pause). Она скрывается при `presentation.navigation = false` или после того, как сцена вызывает `immersion` со значением `true` (сцены от первого лица, пока они захватывают указатель). Explorer и Properties — обычные перемещаемые окна: перетаскивайте, меняйте размер и закрывайте независимо. Выбор строки в Explorer задаёт `host.selection`; Properties правит этот узел через `Properties.set`, поэтому диапазоны и причины «только для чтения» совпадают со старой панелью. Наведите курсор на имя, чтобы увидеть подсказку. Текстовые поля применяются при потере фокуса; числовые поля можно перетаскивать или вводить в них значение через Ctrl+клик. Поля последовательностей, целей, градиента, uniform-переменных, маски костей и таблиц значений, а также кнопки Groups / Shaders открывают собственные окна ImGui (`editors/`); перетаскивайте точки и зелёные ручки на графике кривой или вводите точные значения.

## Панели управления сцены

Панели, зарегистрированные через сцену (`ControlPanels.add` / `ControlPanels.adopt` проекта примеров, они заполняют `scene.controlPanels` и вызывают хук `controlPanel`; своего виджета панели в движке нет), появляются как окна ImGui, когда библиотека загружена; панель движка остаётся скрытой и сохраняет поведение, а окно лишь отражает по порядку её кнопки, ползунки, текстовые поля и метки. Откройте редактор из сцены через `local editor = scene:module('editor'); if editor then editor:inspect(node) end`: редактор — необязательный модуль `game/runtime/editor.lua` (см. `game/runtime/modules.lua`), поэтому сцена должна работать, когда `scene:module('editor')` равен nil. Новой панели сцены код ImGui не нужен: постройте панель и вызовите `ControlPanels.add(scene, panel, title)` (переключатель) или `ControlPanels.adopt(scene, title, nodes)`.
