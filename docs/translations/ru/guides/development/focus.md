# Фокус окна и масштаб времени

Сцена *в фокусе*, пока её окно спереди, и *не в фокусе*, когда окно свёрнуто или фокус у
другого приложения. Движок сам никогда не замораживает сцену: `update`, `update3D` и `update2D`
из `main.lua` вызываются каждый кадр. `main.lua` лишь рассылает вызовы в `scene.systems`, а что
выполнять без фокуса, решают системы.

| API | Где | Эффект |
| --- | --- | --- |
| `scene.focused` | объект Host / Game / Interface (`state.scene`) | `true`, пока у окна есть фокус; выставляет менеджер сцен, по умолчанию `true` |
| `system.unfocused = true` | экземпляр модуля системы | систему вызывают и без фокуса (проверку `scene.focused` она делает сама) |
| `Scene.focus(state, focused)` | необязательный хук в `main.lua` | вызывается при смене фокуса для каждой сцены стека |
| `systems:update('name', dt)` | `scene.systems` | запускает одну систему независимо от фокуса (также `update3D` / `update2D`) |

Host или Game вне фокуса выполняют только хуки жизненного цикла (`update2D`, `update`,
`update3D` с масштабированным `dt`); HUD, ввод, камера и звук движка ждут возврата фокуса.
Внутри хуков `systems:update(dt)` пропускает все системы, кроме помеченных `unfocused = true`,
поэтому обычной сцене фокус-код не нужен вовсе, а `main.lua` остаётся чистым диспетчером:

```lua
-- scenes/<name>/main.lua
function Scene.update(state, dt)
    state.scene.systems:update(dt)
end

function Scene.update3D(state, dt)
    state.scene.systems:update3D(dt)
end

function Scene.update2D(state, dt)
    state.scene.systems:update2D(dt)
end
```

Если хука `focus` нет, звук верхней сцены ставится на паузу и снимается с неё автоматически; сцена
с этим хуком берёт это на себя. Состояние ввода сбрасывается при каждой смене, поэтому после
alt-tab ни одна клавиша не остаётся «зажатой».

**Сервер не должен замирать**: хостящий игрок, свернувший окно, остановил бы ботов, физику и
всех подключённых клиентов. Положите сетевую часть в систему с `unfocused = true`
(`systems/simulation.lua` сцены) и пусть она сама проверяет фокус:

```lua
-- scenes/<name>/systems/simulation.lua
Simulation.unfocused = true

function Simulation:update(dt)
    if not self.state.scene.focused then
        self.state:updateNetwork(dt)      -- без фокуса: только сетевая часть
    end
end

function Simulation:update3D(dt)
    if not self.state.scene.focused then
        return
    end
    self.state.scene.world:updateNodes(dt)
end
```

Так работают `multiplayerCars`, `replicationLab` (сервер и соединение клиента) и `windowsLab`
(вращающиеся окна-панели). Старый ключ `conf.lua` `runInBackground`, хук `updateInBackground` и
переключатель в отладочном меню удалены; `runInBackground` в `conf.lua` теперь вызывает ошибку
со ссылкой на эту страницу.

## Какую дельту вы получаете

* `dt` — *масштабированная* дельта: реальное время, умноженное на масштаб времени сцены
  (`World3D.TimeScale` / `timeScale` мира, ползунок отладочного меню и пауза). В фокусе и вне
  фокуса приходит значение одного рода, поэтому хост с TimeScale 5 видит бота на 5x независимо
  от фокуса. Это же значение лежит в `scene.time.delta`.
* `scene.time.unscaledDelta` — реальное время, для того, что не должно ускоряться (таймауты
  сети, таймеры переподключения, захват голоса). Второй дельты у хуков нет; см.
  [Время кадра](scenes.md) в руководстве по сценам.

## Физика вне фокуса

Физика с фиксированным шагом (`fixedDelta`, `maxSteps`) догоняет прошедшее время до `maxSteps`
шагов за вызов, поэтому медленный тик поглощается, а не теряется. При `interpolate = true`
рендерер читает `physics.interpolationAlpha` и `node:getRenderWorldMatrix()` (или
`StepValue:sampleFor(physics)`), и движение остаётся плавным даже при TimeScale 10.

## Чек-лист для сетевой сцены

1. Держите тик сервера и нужный ему шаг физики в системе с `unfocused = true`.
2. Для таймеров соединения используйте `scene.time.unscaledDelta`, для геймплея — `dt`.
3. Читайте `scene.focused` (или реализуйте `Scene.focus`), а не опрашивайте состояние окна.
