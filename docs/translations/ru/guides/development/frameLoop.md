# Цикл кадра и время кадра

Здесь описано, что происходит за один кадр, для чего нужны хуки сцены, какой `dt` получает каждая
часть и почему 2D и 3D миры устроены по-разному. Фокус окна вынесен на отдельную страницу:
[Фокус окна](focus.md).

## Что экспортирует сцена

`main.lua` экспортирует модуль с тремя обязательными хуками и двумя необязательными:

| Хук | Когда вызывается | Для чего |
| --- | --- | --- |
| `create(scene, context)` | один раз | построить содержимое, зарегистрировать системы, сохранить ссылки на миры |
| `update(state, dt)` | каждый кадр, **в том числе когда окно не в фокусе** | разослать вызовы в `scene.systems` и решить, что работает без фокуса |
| `destroy(state)` | один раз | освободить системы и состояние |
| `focus(state, focused)` | необязательный, при получении или потере фокуса | поставить на паузу или возобновить то, о чём движок не знает (звук сцены с этим хуком) |
| `draw(state)` | необязательный, каждый кадр, пока окно видно | собственная отрисовка между 3D-сценой и UI |

Отдельных хуков `update3D` и `update2D` больше нет: это *фазы систем*, которые рассылает `update`.
Модуль системы может определить `update(dt)`, `update3D(dt)` и `update2D(dt)`, а `scene.systems`
вызывает их в порядке регистрации.

## Один кадр по порядку

1. Менеджер сцен измеряет кадр (`dt` с ограничением 0.1 с и реальное время) и применяет часы
   приложения: паузу и `manager.time.scale`.
2. Заполняется `scene.time` (см. ниже).
3. Сцена в фокусе: движок обновляет то, что идёт в реальном времени (HUD, прокрутку и видео World2D и
   UI билбордов, который он ведёт сам), затем ввод. Физику, узлы и частицы сцены он не трогает.
4. Выполняется `update(state, dt)` сцены: она шагает оба мира (см. ниже).
5. Движок обновляет камеры обоих миров (`world2D:updateCameras()` и `world:updateCameras(dt)`,
   слежение за движущейся целью) и звук, затем рисует (хук `draw`, потом UI).

Сцена вне фокуса выполняет только шаг 4: остальное в движке стоит, пока фокус не вернётся.

## `scene.time`

| Поле | Смысл |
| --- | --- |
| `scene.time.delta` | дельта приложения этого кадра (пауза и общий масштаб времени учтены). Это `dt` хука `update` |
| `scene.time.unscaledDelta` | реальная дельта: для того, что не должно замедляться или останавливаться (таймауты сети, движение UI, захват голоса) |
| `scene.time.elapsed` | накопленная `delta` (растёт только в кадрах в фокусе) |
| `scene.time.unscaledElapsed` | накопленное реальное время |
| `scene.time:scaled(world)` | `delta * world.timeScale`: дельта этого кадра для одного World3D или World2D |

Раньше `scene.time` было числом; теперь это число лежит в `scene.time.elapsed`. Второй дельты у хуков
больше нет (`realDt` — это `scene.time.unscaledDelta`).

## 2D и 3D работают одинаково

У каждого World2D и World3D **свой независимый `timeScale`** (от 0 до 100); часы родителя и ребёнка
никогда не перемножаются. Измерения ведутся и называются параллельно (суффикс в общих контекстах, например
в сцене, и без суффикса внутри мира: `scene.physics3D` / `scene.physics2D`, `world.physics`,
`world:createPhysics(options)`, `world:updateNodes(dt)`, `world:updateCameras()`):

* `main.lua` ведёт оба измерения одинаково. `main.lua` спрашивает `scene.time:scaled(world3D)` и
  `scene.time:scaled(world2D)` и отдаёт каждый результат своей фазе, поэтому `update3D(dt)` и
  `update2D(dt)` получают дельту, уже учитывающую `TimeScale` своего мира.
* Движок ведёт только части World2D, идущие в реальном времени (HUD, прокрутка, видео). Физику и
  частицы шагает сцена, в обоих измерениях одинаково: `scene.physics3D:update(dt)` + `world3D:updateNodes(dt)`
  в 3D, `world2D.physics:update(dt)` + `world2D:updateNodes(dt)` в 2D. Автоматического шага нет. После этого
  движок вызывает `world:updateCameras(dt)` и `world2D:updateCameras()` для слежения камеры.

## Стандартный `main.lua`

```lua
function Scene.create(scene, context)
    local state = Content.new(scene)
    state.world3D = scene.root:find('World3D')            -- ищем один раз, а не каждый кадр
    state.world2D = state.world3D:find('World2D')
    ...
    return state
end

function Scene.update(state, dt)
    local scene = state.scene
    local dt3D = scene.time:scaled(state.world3D)
    local dt2D = scene.time:scaled(state.world2D)
    scene.systems:update(dt3D)                            -- всегда: сеть, хостящийся сервер, ...
    -- Всё ниже ждёт, пока окно не в фокусе.
    if scene.focused then
        scene.systems:update3D(dt3D)                      -- геймплей, физика, анимация
        scene.systems:update2D(dt2D)                      -- уже с TimeScale World2D
    end
end
```

Проверку фокуса пишет сама сцена: движок никогда не пропускает систему сам, а у систем нет флага
«работать без фокуса». Система, у которой `update(dt)` должен работать без фокуса, просто кладёт туда
свою работу; система, которой нужен фокус, определяет только `update3D`/`update2D`.

## Системы: `systems/simulation.lua`

`systems/simulation.lua` — дом покадровой работы сцены, чтобы `main.lua` оставался диспетчером:

```lua
function Simulation:update(dt)      -- каждый кадр, с фокусом и без
    self.state:serveNetwork(dt)
end

function Simulation:update3D(dt)    -- только кадры в фокусе (решает main.lua)
    local state = self.state
    state.scene.physics3D:update(dt)
    state.scene.world:updateNodes(dt)
end

function Simulation:update2D(dt)    -- уже с TimeScale World2D
    local ui = self.state.world2D
    ui.physics:update(dt)
    ui:updateNodes(dt)
end
```

Так `update` используют `replicationLab`, `windowsLab` и `multiplayerCars`; у остальных сцен нет
работы, которая должна идти без фокуса.

## `draw`

Сцену рисует сам движок (3D-мир, затем UI), поэтому у большинства сцен `draw` нет. Определите
`draw(state)` для собственной отрисовки: он выполняется после 3D-сцены и перед UI, только пока окно
видно. Не меняйте состояние игры внутри `draw`.
