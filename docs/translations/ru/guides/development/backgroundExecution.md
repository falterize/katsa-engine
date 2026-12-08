# Фоновое выполнение и масштаб времени

Сцена *в фокусе*, пока её окно спереди, и *не в фокусе*, когда окно свёрнуто или фокус у
другого приложения. Что выполняется во втором случае, решается для каждой сцены.

| Настройка / хук | Где | Эффект |
| --- | --- | --- |
| `runInBackground = true` | `conf.lua` сцены | полный `update` сцены продолжает работать вне фокуса |
| `updateInBackground(dt, realDt)` | состояние сцены / `Game` | вне фокуса выполняется *только* он (сеть, физика, ИИ) |
| пункт отладочного меню *Run in background* | Debug / F4 | переопределяет настройку для текущего запуска |

По умолчанию `false`: сцена вне фокуса замирает. **Сервер не должен замирать**: хостящий игрок,
свернувший окно через alt-tab, остановил бы бота, физику и всех подключённых клиентов, поэтому сетевые сцены
определяют `updateInBackground` (multiplayerCars делает это: шагает физика и сервер).

```lua
-- scenes/<name>/conf.lua
return { id = 'arena', runInBackground = false }

-- scenes/<name>/scripts/content.lua   (state returned from create)
function state:update(dt)              -- focused: everything
    self:updateNetwork(dt)
    self:updateInput(dt)
    self:updateCamera(dt)
end

function state:updateInBackground(dt, realDt)   -- unfocused: only the simulation
    self:updateNetwork(dt)                      -- physics step + server tick
end
```

## Какую дельту вы получаете

* `dt` — *масштабированная* дельта: реальное время, умноженное на масштаб времени сцены
  (`World3D.TimeScale` / `timeScale` мира, ползунок отладочного меню и пауза). Обновления в фокусе и вне фокуса получают одно и то же
  по смыслу значение, поэтому хост с TimeScale 5 видит, как бот двигается в 5 раз быстрее независимо от того,
  в фокусе ли окно.
* `realDt` — немасштабированное время по настенным часам для вещей, которые не должны ускоряться (сетевые таймауты,
  таймеры переподключения, захват голоса).
* `Game:updateInBackground` и `Interface:updateInBackground` применяют часы мира
  (`engine/world/clock.delta`), поэтому анимация узлов и физика тоже следуют TimeScale.

## Физика в фоне

Физика с фиксированным шагом (`fixedDelta`, `maxSteps`) догоняет прошедшее время не более чем за `maxSteps`
шагов на вызов, так что медленный фоновый такт поглощается, а не отбрасывается. С
`interpolate = true` рендерер читает `physics.interpolationAlpha` и
`node:getRenderWorldMatrix()` (или `StepValue:sampleFor(physics)`), чтобы движение оставалось плавным даже при
TimeScale 10.

## Контрольный список для сетевой сцены

1. `runInBackground = true` либо `updateInBackground`, шагающий физику и сервер.
2. Для таймеров соединения используйте `realDt`, для геймплея — `dt`.
3. Не полагайтесь на колбэки фокуса окна: спрашивайте `scene.manager.focused`.
