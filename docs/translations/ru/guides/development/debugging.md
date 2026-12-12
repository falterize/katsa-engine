# Настройки отладки и отчёты об ошибках

Каждый World2D и World3D автоматически владеет ровно одним обязательным Environment.
Его нельзя независимо удалить, дублировать или переместить в другой мир.
Workspace группирует настройки под ним:

- World2D -> Environment -> Debug -> Physics2D: enabled, shapes, joints,
  centers, velocities и contacts; сам Debug содержит оси ориентации 2D.
- World2D -> Environment -> Particles2D: ветер, бюджеты частиц и запросов и фиксированные шаги.
- World3D -> Environment -> Debug -> Physics3D / Gizmos: элементы управления визуализатором;
  сам Debug содержит wireframe, кости и оси ориентации 3D.
- World3D -> Environment -> Particles3D, Lighting, Shadows, Sky, Fog и Rendering.
  Окружающий свет, экспозиция и тональная компрессия находятся в самом Environment; яркость живёт в `Adjustments`.
  Environment World2D открывает ambient для освещаемых частиц и собственные `Adjustments` (яркость, контраст, насыщенность) для всей плоскости.

Это категоризированные строки Settings, опирающиеся на те же таблицы, что используются во время выполнения.
Отдельной строки Physics2D Solver Settings нет. Конфигурация решателя остаётся
в настройках физики сцены и API времени выполнения; F4 группирует команды паузы и шага
для обоих измерений. Gravity, gravityDirection, timeScale и currentCamera остаются
у владеющего мира, потому что управляют симуляцией и активным видом.

```lua
local environment = scene.root:find('World3D/World2D').environment
-- Settings exist even before physics or particle emitters are created.
environment.debug.physics.enabled = true
environment.particles.maxParticles = 2048
environment.particles.wind = { 20, 0 }
scene.root:find('World3D/World2D').currentCamera = scene.root:find('World3D/World2D'):create('Camera2D', { fov = 60 })
```

У Debug/F4 отдельные вкладки 2D Physics, 3D Physics, Rendering, Directions и
Diagnostics. Вкладка 2D-физики управляет основным World2D сцены; для другого World2D используйте
Workspace. У каждой вкладки свой компактный список и видимое активное состояние.

Ошибки Lua оставляют своё окно открытым; закройте его явно, чтобы выйти. Ctrl+C копирует
трассировку, а колесо прокручивает её. Отчёты сохраняются в каталоге сохранений,
crashes/crash-01.log … crash-10.log, новейшие первыми, каждый с последними 50 строками консоли;
`last-error.log` — копия новейшего отчёта. См. [руководство по консоли и логам](console.md). Автоматические тестовые и дымовые режимы по-прежнему
завершаются при сбое. Нативный сбой драйвера или процесса обработчик Lua удержать в живых не может.

## Отчёты об ошибках

Каждая ошибка несёт стек места, где она возникла, даже если менеджер сцен её перехватил и пробросил дальше (`engine/core/util/traceback.lua`: ловите через `xpcall(fn, Traceback.handler)`). Красный экран краха показывает этот стек один раз, с сообщением сверху, и сохраняет его в `crashes/crash-01.log` (хранятся последние десять).

- Сцена, которая не загрузилась или упала, заканчивается экраном краха, как любая другая ошибка.
- Дубликат имени объекта называет оба объекта: `Object name must be unique per World3D: "Ball" is already used by Mesh3D "Ball" (parent: ...); refused: ...`.
- `Body3D` под `Mesh3D` даёт предупреждение с подсказкой строить `Body3D > Mesh3D + Collider3D`. `Collider3D` вне `Body3D` называет своего настоящего родителя.
- `require('scene/scripts/x')` падает с подсказкой написать `require('scene.scripts.x')`: имена модулей пишутся через точки.
