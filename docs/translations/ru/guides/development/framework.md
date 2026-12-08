# Фреймворк и сцены

main.lua передаёт события katsa в SceneManager. Menu, Game и Pause — отдельные классы сцен. Game использует переиспользуемые модули движка и независимые модули sceneContent/sceneUI. Построители демонстраций лежат в examples/labs, с отдельными модулями интерфейса, симуляции и dayCycle.

SceneManager поддерживает switch, push, pop и отложенный requestSwitch. Обратные вызовы физических контактов ставят переходы в очередь, а не уничтожают World3D во время обновления решателя. Сцены владеют областями ресурсов, областями звука, интерфейсом, вводом и целями рендера. Выход сбрасывает захваты и масштаб времени. Освобождение уничтожает узлы мира и интерфейса и ресурсы рендерера.

update(dt, realDt) разделяет масштабированное время симуляции и реальное время интерфейса и ввода камеры. Пауза останавливает симуляцию и звук сцены. Потеря фокуса или видимости сбрасывает захваты; изменение размера обновляет подгонку под безопасную область, плотность интерфейса и цели рендера.

Ввод проверяет экранный интерфейс, зарезервированный джойстик, интерфейс в мире, затем области клика и камеры 3D. Каждый указатель сохраняет свой захват до отпускания или отмены. Перетаскивание в интерфейсе прокручивает, не нажимая кнопки; касания срабатывают при отпускании. WASD и Q/E управляют свободной камерой; раскладка касаний принадлежит сцене.

Файл .katsa — это ZIP с main.lua в корне. Все исходные модули, ресурсы, зависимости и документация поставляются внутри. Контейнеры исходного кода на C не нужны для запуска игры.

## Пример

```lua
-- A scene factory receives the manager and returns a table with optional hooks.
local function createPause(manager)
    return {
        update = function(self, dt, realDt) end,
        draw = function(self) end,
        exit = function(self) print('pause closed') end,
    }
end

manager:push(createPause)          -- stacked above the current scene (which is paused)
manager:pop()                      -- back to the scene below
manager:switch(createPause)        -- replaces the whole stack
manager:requestSwitch(createPause) -- the same, but safe inside physics callbacks
```
