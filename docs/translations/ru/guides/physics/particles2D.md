# 2D-частицы и общие настройки

ParticleEmitter2D — это Node2D под экранным World2D, пространственной группой, Body2D или Collider2D. Он
использует мировые координаты с Y вверх. Его необязательный adornee должен быть Node2D в том же World2D;
владение и уничтожение по-прежнему следуют Parent.

```lua
local emitter = scene.root:find('World3D/World2D'):create('ParticleEmitter2D', {
    name = 'Sparks', position = { 200, -300 },
    shape = 'Disc', shapeSize = { 30, 12 }, surfaceOnly = false,
    rate = 40, lifetime = { 1, 3 }, speed = { 80, 160 },
    direction = { 0, 1 }, spread = 35,
    startSize = { 6, 12 }, gravityScale = 0.4,
    collisionEnabled = true, collisionResponse = 'Bounce',
    restitution = 0.5, collisionFriction = 0.1,
    offscreenBehavior = 'Simulate',
}, scene.root:find('World3D/World2D'))
emitter:emit(20)
-- emitter:clear(); emitter:setSeed(123)
```

2D и 3D разделяют бюджеты эмиссии, пулы частиц, детерминированные сиды, фиксированные шаги, распределения
времени жизни, интегрирование скорости, сопротивление/ветер, мировую или пользовательскую гравитацию,
притяжение, пространства Local/World, вращение/угловую скорость, поведение Drain/Clear у отключённых
эмиттеров, Pause/Simulate вне экрана, привязки Ramp времени жизни и ограниченные физические sweep-проверки
с откликами Bounce/Kill. Для столкновений частицы — точки; ни одна из размерностей не создаёт по твёрдому
телу на частицу. LifetimeRamp открывает размер, прозрачность, цвет и вращение через существующий
редактор последовательностей.

2D-формы — Point, Box, Disc и Line; 3D сохраняет Point, Box, Sphere, Disc и Cylinder. Direction,
shapeSize, acceleration, gravity, attractionPoint и оси — Vector2 в 2D и Vector3 в 3D. Поддерживаются
ориентации Camera/Velocity/Axes. 2D использует пакеты Alpha/Add/Multiply, именованные группы слоёв и
отсечение по камере/расстоянию. Unlit/brightness поддерживаются; освещённые 2D-спрайты используют ambient-свет
Environment их World2D. Brightness — настройка `Adjustments` в Environment World2D. 3D-источники света,
отбрасывание и приём теней остаются возможностями 3D-рендерера; World2D не содержит отдельного графа сцены
2D-освещения/теней.

У каждого мира есть постоянные настройки частиц в `world.environment.particles`, в том числе до первого
эмиттера. Настраивайте там wind, maxParticles, collisionBudget, fixedDelta и maxSteps. Система частиц
использует ту же таблицу. Рантайм-статистика World2D
остаётся в `world2D.particles.stats`: live, dropped, steps, collisionQueries, rendered и drawCalls. Workspace
показывает Environment -> Particles2D/Particles3D.

## Обновление

Движок сам никогда не шагает частицы World2D. Сцена вызывает `world2D:updateNodes(dt)` ровно один раз
из `systems/simulation.lua:update2D` после `physics:update(dt)` с дельтой, которую получает `update2D`
(уже с timeScale этого World2D). Существующие 3D-частицы продолжают
идти через `World3D:updateNodes(dt)`. Не продвигайте вручную и систему, и её мир-владельца в одном кадре.

Пример Physics2D содержит фонтан, сталкивающийся с геометрией сцены. Редактируйте его эмиттер и
LifetimeRamp в Workspace, а отрисовку решателя — в Debug/F4.

## Общая реализация

`engine/particles/system.lua`, `simulation.lua`, `lifetime.lua`, `emitterDefinition.lua` и `image.lua` —
общие политики. `particles/2d` и `particles/3d` владеют рендерингом, выборкой форм и деталями видимости.
Общие силы/бюджеты/время жизни/поведение
изображений меняйте один раз; проекцию, пространственную выборку и освещение, относящееся только к
рендереру, держите раздельно по размерностям.

## Изображения

Оба эмиттера используют общий imageMode: Decal, Texture, Tiles, Atlas или XML. Размеры повторения Texture
используют мировые единицы частиц; Tiles `tileSize` сочетает долю размера частицы и смещения в мировых
единицах. Отсутствующие изображения показывают общую шахматную заглушку.

Для XML задайте `xml`, очистите `texture`, чтобы автоматически заполнить изображение из манифеста, либо
назначьте в texture другой атлас. `atlasAnimation` выбирает именованный клип; пустое имя использует
начальный клип манифеста. Каждая частица проигрывает XML-клип по собственному возрасту, не выделяя Flipbook
на частицу. Режим Atlas допускает ручной atlasFrame; `atlasEnabled`, `atlasFPS` и `atlasLoop`
дают анимацию сетки по возрасту.

## Эффекты Ability Runner 2D

Сцена владеет `scripts/effects/particles.lua`. Он адаптирует DashTrail и AbilityBurst 3D Ability Runner к
ParticleEmitter2D: рывок испускает 100 частиц/с, подкат — 45/с, а каждая вновь достигнутая контрольная точка
выбрасывает 40 частиц. Времена жизни и лимиты совпадают с 3D-сценой; размер/скорость используют пиксельные
единицы 2D-камеры. Следы в мировом пространстве остаются позади движущегося игрока и естественно гаснут.
Возрождение останавливает новую эмиссию следа. Оба эффекта следуют группе слоёв визуала Player.

## Вращающаяся платформа и привязанные частицы

У MotorArm2D из Physics2D два потомка Attachment2D на противоположных концах. LockedPlatformParticles
(голубой/синий) использует `simulationSpace = 'Local'`: все существующие частицы сохраняют локальные позиции
эмиттера, поэтому перенос, поворот и масштаб платформы несут их вместе с креплением. Это поведение
LockedOnPart. FreePlatformParticles (оранжевый/красный) использует 'World': новые частицы рождаются у
движущегося крепления, а существующие остаются в мировых координатах.

ParticleEmitter3D предоставляет ту же настройку simulationSpace с той же семантикой. Смена пространства
влияет на новые рождения; существующие частицы сохраняют пространство, выбранное при рождении.
