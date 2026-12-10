# 3D-бэкенды физики

Движок сцен использует `source.engine.physics`. Каждый мир выбирает `oimo`, `jolt` или `auto`; код сцены
продолжает использовать Body3D, Collider3D, Attachment3D и Constraint3D.

## Выбор бэкенда сцены

Фабрика игровых сцен принимает опции, не меняя глобальное значение по умолчанию:

```lua
local Application = require('game.runtime.application')
manager:switch(Application.new, 'animationPhysicsLab', {
    physicsBackend = 'jolt',
    physics = { workerThreads = 4, parallelThreshold = 64 },
})
```

`physicsBackend` принимает `jolt`, `oimo` или `auto`. Необязательная таблица `physics` переопределяет
значения примеров, такие как единицы или политика рабочих потоков; `physicsBackend` приоритетнее
`physics.backend`. Примеры используют `scene:createPhysics3D(settings)`, поэтому опции сцены доходят до
каждого физического примера. Решатель создают только сцены, создающие физику. Выбор бэкенда для
последовательных сцен независим. Значения по умолчанию из командной строки/окружения остаются в силе,
если сцена не задаёт бэкенд.

Для мира без сцены создайте физику до добавления узлов Body3D:

```lua
local World = require('source.engine.world.world')
local world = World.new(resources, nil, { physics = { backend = 'oimo' } })
-- Or: local world = World.new(resources); world:createPhysics({ backend = 'jolt' })
```

Существующие `World.new(resources, lighting)` и прямое `world.physics = Physics.new(...)` остаются
поддержанными. `createPhysics` (и `scene:createPhysics3D`) отклоняет замену уже настроенного мира; чтобы выбрать другой решатель,
уничтожьте и создайте мир заново. Stats показывает фактический бэкенд и статус автоматического отката;
см. [историю Stats](../development/statistics.md).

```text
source/engine/physics/
  init.lua                    public facade assembly
  valueTypes.lua              stable Lua values, separate from solver selection
  internal/                   body properties, motion, queues, steps and queries
    queryPolicy.lua           shared query eligibility and callback safeguards
  constraints/
    inputs.lua                reusable input snapshots and revisions
    conf.lua              scene properties to joint settings
    distance.lua              shared Rope/Spring impulse policy
  backends/
    registry.lua              adapter selection and observable fallback
    oimo/
      driver.lua              Oimo solver and adapter contract
      bodies.lua              Lua body setup and Oimo inverse inertia
      colliders.lua           Lua geometry and shape filters
      contacts.lua            shared scene contact-event policy
      constraints.lua         Oimo joint creation
      compatibility.lua      Lua representations without creating a solver
      types.lua              entry point to the vendored Oimo library
    jolt/
      driver.lua              native world, stepping and resource ownership
      bodies.lua              body insertion/removal and synchronization
      bodyBridge.lua          historical raw-method compatibility
      bodyState.lua           reusable native snapshots and invalidation
      colliders.lua           native shapes, replacement and materials
      contacts.lua            native callbacks and queued contact events
      constraints.lua         native joints, motors and breaking
      queries.lua             native raycasts and broadphase AABB queries
      filters.lua             collision layers and group revisions
      nativeMath.lua          shared native conversions and motion enums
      library.lua             loading the pinned native dependency
      native/                 project-owned C contact bridge, job policy and platform builds
```

Сторонние заголовки Jolt, сгенерированные FFI-объявления, бинарные файлы, лицензии и сведения о
происхождении лежат в `vendor/joltPhysics` рядом с `vendor/oimoPhysics`. Перечисленные выше файлы
адаптеров — код проекта. См. [структуру зависимостей](../../../vendor/README.md).

`nodes/physics/3d/constraints3D.lua` (ранее `constraints.lua`, сохранён как алиас) разрешает крепления,
наблюдает изменения входов и владеет временем жизни соединения. Конфигурация, специфичная для бэкенда,
остаётся в соответствующем адаптере. Старый путь `physics/constraintInputs.lua` остаётся однострочным
импортом для совместимости.

## Контракт адаптера

`registry.resolve(name)` возвращает выбранное имя, класс адаптера и необязательную причину отката. Класс
предоставляет `new(physics, settings)`. Его экземпляр — `physics.adapter`, а `adapter.world` также
доступен как `physics.world`.

| Метод адаптера | Ответственность |
| --- | --- |
| `createBody(object, settings, scale)` | Создать совместимое Lua-представление тела |
| `wrapBody(body)` | Подключить методы тела до вставки |
| `createColliderCandidate()` | Создать временное тело для проверки замены |
| `addCollider(body, collider)` | Построить совместимую Lua-геометрию |
| `bindContact(body, shape)` | Привязать события сцены к живому владельцу |
| `refreshFilters(body)` | Обновить фильтры формы и решателя |
| `prepareCollider(candidate)` | Проверить нативное представление перед заменой |
| `rebuild(body, candidate)` | Принять подготовленную замену |
| `applySettings(body, values)` | Применить изменения к нативному представлению |
| `pointInverseMass(body, x, y, z)` | Вычислить поступательный и угловой отклик |
| `createJoint(kind, a, b, settings)` | Построить соединение в выбранном решателе |
| `release()` | Освободить ресурсы, принадлежащие адаптеру |

Миры предоставляют существующее подмножество: шаги, вставка/удаление тел и соединений, гравитация,
итерации решателя, лучи, запросы AABB и отладочная отрисовка. Oimo использует свой оригинальный World;
Jolt реализует подмножество, используемое этим движком. Это не обещает совместимости с произвольными
приватными методами любой из сторонних библиотек.

У Oimo намеренно пустые хуки `wrapBody`, `prepareCollider`, `rebuild` и `applySettings`: общий API тела
уже обновил его единственное Lua-представление. Jolt должен также синхронизировать нативное состояние.
Явные хуки удерживают проверки бэкенда вне общего кода сцены.

## Общие представления

Оба адаптера используют `oimo/bodyData.lua` для Lua-данных тела/формы, общих событий и геометрических
фильтров. Он не создаёт и не шагает решатель. Только `oimo/driver.lua` создаёт активный мир симуляции
Oimo. Jolt создаёт нативную PhysicsSystem и отдельное геометрическое зеркало Oimo для отладочной
отрисовки; это зеркало никогда не шагается.

`Physics.valueTypes` предоставляет совместимые значения Vec3/Mat3/config/limit-motor. `physics.backendName`
указывает активный решатель. Общий код реализации использует `adapter`.

Полное удаление представления Oimo потребовало бы заменяющих математических типов, отладочной геометрии и
точной узкой фазы датчиков. Текущая граница сохраняет существующий API сцен и позволяет независимые адаптеры
решателей.

## Время жизни и горячие пути

- Создание/удаление тел, настройки, позы и замены коллайдеров откладываются на время обхода контактов/запросов. Кандидаты проверяются до замены живых коллайдеров.
- Ревизии коллайдеров принадлежат Body3D. Замена инвалидирует локальный кадр ограничения; неизменные входы сохраняют существующее соединение.
- События контактов сцены выполняются после выхода из нативного решателя. Ошибки Lua-обратных вызовов сохраняются и выбрасываются после возврата из C.
- Таблица нативных процедур и обратные вызовы держатся сильными ссылками. При переносе функций между модулями это владение нужно сохранять.
- Код, обращённый к обратным вызовам, и точки входа решателя остаются вне JIT-трасс. На поддерживаемых платформах Jolt использует нативные рабочие потоки; нативные контакты копируются в Lua после возврата Update. Обратные вызовы LuaJIT никогда не выполняются на рабочих потоках. Остальные платформы сохраняют синхронную диспетчеризацию.
- Массивы и снимки горячих путей переиспользуются. Установка модулей происходит при загрузке, а не каждый кадр.
- `Physics:release()` идемпотентен и может откладываться до конца обхода. Неверные настройки шага отказывают до нативного выделения памяти.
- QueryPolicy повторно проверяет допустимость после пользовательских фильтров, потому что фильтр может уничтожить кандидата.

## Руководство по правкам

Политику контактов сцены меняйте в `oimo/contacts.lua`; поведение нативных слушателей — в
`jolt/contacts.lua`. Общие свойства тела добавляйте через наблюдаемые свойства/API тела, затем реализуйте
синхронизацию в адаптере, где нужно. Возможности конкретного решателя держите внутри каталога его адаптера.

Используйте [стиль кода на основе v101](../development/codeStyle.md). Vendor-код и исторические
сравнительные фикстуры сохраняют свой исходный/эталонный формат. См. [тестирование](../development/testing.md),
[текущие ограничения](../development/limitations.md) и [нативную упаковку](../../../vendor/joltPhysics/README.md).

Файлы бэкендов экспортируют именованные таблицы методов и импортируют собственные зависимости. Драйверы
собирают эти таблицы через `core.extensions.apply`; ни один файл бэкенда не экспортирует анонимный установщик.

## Параллельное выполнение

Windows x64 и Linux x64 включают собственный нативный мост контактов проекта в `backends/jolt/native`. Его
C-исходник и собранные артефакты принадлежат движку; upstream joltc/Jolt остаются закреплёнными в
`vendor/joltPhysics`. Конфигурацию, владение и пересборку см. в
[руководстве по параллельной физике](parallel.md).

2D использует отдельную интеграцию `source.engine.physics.2d`; см. [руководство по 2D-физике](physics2D.md).
