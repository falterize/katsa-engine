# Фокус окна и масштаб времени

Сцена *в фокусе*, пока её окно спереди, и *не в фокусе*, когда окно свёрнуто или фокус у
другого приложения. Движок сам никогда не замораживает сцену: `update`, `update3D` и `update2D`
из `main.lua` вызываются каждый кадр, а что выполнять, сцена решает, читая `scene.focused`.

| API | Где | Эффект |
| --- | --- | --- |
| `scene.focused` | объект Host / Game / Interface (`state.scene`) | `true`, пока у окна есть фокус; выставляет менеджер сцен, по умолчанию `true` |
| `Scene.focus(state, focused)` | необязательный хук в `main.lua` | вызывается при смене фокуса для каждой сцены стека |
| `systems:update('name', dt)` | `scene.systems` | запускает одну систему (также `update3D` / `update2D`), например хостящийся сервер |

Host или Game вне фокуса выполняют только хуки жизненного цикла (`update2D`, `update`,
`update3D` с масштабированным `dt`). Ввод, камера и звук движка ждут возврата фокуса. Если хука
`focus` нет, звук верхней сцены ставится на паузу и снимается с неё автоматически; сцена с этим
хуком берёт это на себя (и сама ставит звук на паузу или снимает). Состояние ввода сбрасывается
при каждой смене, поэтому после alt-tab ни одна клавиша не остаётся «зажатой».

```lua
-- scenes/<name>/main.lua
function Scene.update(state, dt)
    if state.scene.focused then
        state.scene.systems:update(dt)
    end
end

function Scene.update3D(state, dt)
    if state.scene.focused then
        state.scene.systems:update3D(dt)
    end
end

function Scene.update2D(state, dt, realDt)
    if state.scene.focused then
        state.scene.systems:update2D(dt, realDt)
    end
end
```

**Сервер не должен замирать**: хостящий игрок, свернувший окно, остановил бы ботов, физику и
всех подключённых клиентов. Сетевую часть держите вне проверки фокуса:

```lua
function Scene.update(state, dt)
    if state.scene.focused then
        state.scene.systems:update(dt)
    else
        state.scene.systems:update('network', dt)   -- или state:updateNetwork(dt)
    end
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
  от фокуса.
* `realDt` — немасштабированное реальное время, для того, что не должно ускоряться (таймауты
  сети, таймеры переподключения, захват голоса).

## Физика вне фокуса

Физика с фиксированным шагом (`fixedDelta`, `maxSteps`) догоняет прошедшее время до `maxSteps`
шагов за вызов, поэтому медленный тик поглощается, а не теряется. При `interpolate = true`
рендерер читает `physics.interpolationAlpha` и `node:getRenderWorldMatrix()` (или
`StepValue:sampleFor(physics)`), и движение остаётся плавным даже при TimeScale 10.

## Чек-лист для сетевой сцены

1. Держите тик сервера и нужный ему шаг физики вне проверки `scene.focused`.
2. Для таймеров соединения используйте `realDt`, для геймплея — `dt`.
3. Читайте `scene.focused` (или реализуйте `Scene.focus`), а не опрашивайте состояние окна.
