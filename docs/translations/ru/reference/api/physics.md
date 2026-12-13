# katsa.physics

2D-физика на Box2D 2.3.1. Длины задаются в пикселях и делятся на масштаб метра.

2D-физика на Box2D 2.3.1 (katsa_box2d). Длины задаются в пикселях и делятся на масштаб метра; силы масштабируются с метром, моменты и инерция — с его квадратом.

```lua
local world = katsa.physics.newWorld(0, 9.81 * 64, true)
local body = katsa.physics.newBody(world, 100, 50, 'dynamic')
katsa.physics.newFixture(body, katsa.physics.newCircleShape(16), 1)
world:update(1 / 60)
```

## Функции

| Функция | Описание |
| --- | --- |
| `katsa.physics.getDistance(a, b)` | Возвращает наименьшее расстояние между формами двух фикстур в мировых единицах, затем позиции их тел: distance, ax, ay, bx, by. |
| `katsa.physics.getMeter()` | Возвращает, сколько мировых единиц составляют один метр симуляции Box2D (по умолчанию 30). |
| `katsa.physics.newBody(world, x, y, kind)` | Создаёт тело в мире в x, y (мировые единицы). kind — 'static' (по умолчанию), 'dynamic' или 'kinematic'. |
| `katsa.physics.newChainShape(loop, ...)` | Создаёт форму-цепь через не менее двух вершин x1, y1, x2, y2 ...; loop соединяет последнюю вершину с первой. |
| `katsa.physics.newCircleShape(a, b, c)` | Создаёт форму-круг: newCircleShape(radius) в начале тела или newCircleShape(x, y, radius) со смещением от него. |
| `katsa.physics.newDistanceJoint(b1, b2, x1, y1, x2, y2, collide)` | Создаёт сустав, удерживающий две точки крепления на их начальном расстоянии, как стержень или пружина, если задан frequency. Крепления x1, y1 и x2, y2 — мировые точки; collide позволяет телам по-прежнему сталкиваться. |
| `katsa.physics.newEdgeShape(x1, y1, x2, y2)` | Создаёт форму-ребро: один отрезок от x1, y1 до x2, y2. |
| `katsa.physics.newFixture(body, shape, density)` | Присоединяет форму к телу и возвращает фикстуру. density по умолчанию 1; она задаёт массу тела, если оно динамическое. |
| `katsa.physics.newFrictionJoint(b1, b2, x1, y1, x2, y2, collide)` | Создаёт сустав, замедляющий относительное движение двух тел в точке крепления (трение сверху вниз). Крепления — мировые точки; collide позволяет телам по-прежнему сталкиваться. |
| `katsa.physics.newGearJoint(j1, j2, ratio, collide)` | Создаёт сустав, связывающий два вращательных или призматических сустава: когда один поворачивается, другой следует с коэффициентом ratio (по умолчанию 1). |
| `katsa.physics.newMotorJoint(b1, b2, correction, collide)` | Создаёт сустав, ведущий тело 2 к позиции и углу относительно тела 1; correction (по умолчанию 0.3) — как быстро закрывается смещение. |
| `katsa.physics.newMouseJoint(body, x, y)` | Создаёт сустав, тянущий тело к точке x, y, для перетаскивания мышью. Сила масштабируется с массой тела. |
| `katsa.physics.newPolygonShape(...)` | Создаёт выпуклую форму-многоугольник из 3–8 вершин x1, y1, x2, y2 ... Неверная оболочка — ошибка. |
| `katsa.physics.newPrismaticJoint(b1, b2, x1, y1, x2, y2, ax, ay, collide, reference)` | Создаёт сустав, позволяющий телу 2 скользить вдоль оси ax, ay относительно тела 1 (поршень). Точки крепления — мировые; reference фиксирует начальный угол. |
| `katsa.physics.newPulleyJoint(b1, b2, gx1, gy1, gx2, gy2, x1, y1, x2, y2, ratio, collide)` | Создаёт блок: два тела висят на опорных точках g1 и g2 так, что длины с обеих сторон в сумме дают константу, умноженную на ratio. |
| `katsa.physics.newRectangleShape(a, b, c, d, e)` | Создаёт форму-прямоугольник: newRectangleShape(width, height) по центру тела или newRectangleShape(x, y, width, height, angle) со смещением и поворотом. |
| `katsa.physics.newRevoluteJoint(b1, b2, x1, y1, x2, y2, collide, reference)` | Создаёт сустав, позволяющий двум телам вращаться вокруг одной точки крепления (шарнир). Крепления — мировые точки; reference фиксирует начальный угол. |
| `katsa.physics.newRopeJoint(b1, b2, x1, y1, x2, y2, maxLength, collide)` | Создаёт сустав, ограничивающий расстояние двух креплений значением maxLength, как верёвка: ослаблена ниже него, жёсткая на нём. |
| `katsa.physics.newWeldJoint(b1, b2, x1, y1, x2, y2, collide, reference)` | Создаёт сустав, склеивающий два тела в точке крепления с сохранением их относительных позиции и угла. |
| `katsa.physics.newWheelJoint(b1, b2, x1, y1, x2, y2, ax, ay, collide)` | Создаёт колёсный сустав: тело 2 скользит по оси ax, ay с пружиной и может свободно вращаться, для подвески транспорта. |
| `katsa.physics.newWorld(gx, gy, sleep)` | Создаёт мир Box2D с гравитацией gx, gy в мировых единицах на секунду в квадрате и, при желании, могут ли тела засыпать (по умолчанию true). |
| `katsa.physics.setMeter(value)` | Задаёт, сколько мировых единиц составляют один метр симуляции (от 1 до 1000). Задайте до создания любого мира. |

## Body

| Функция | Описание |
| --- | --- |
| `body:applyAngularImpulse(i)` | Применяет мгновенный угловой импульс к телу. |
| `body:applyForce(fx, fy, px, py)` | Применяет силу к телу в его центре или в заданной точке. |
| `body:applyLinearImpulse(ix, iy, px, py)` | Применяет мгновенный линейный импульс к телу. |
| `body:applyTorque(t)` | Применяет момент к телу. |
| `body:destroy()` | Уничтожает его и освобождает ресурсы. |
| `body:getAngle()` | Возвращает угол. |
| `body:getAngularDamping()` | Возвращает угловое затухание. |
| `body:getAngularVelocity()` | Возвращает угловую скорость. |
| `body:getContacts()` | Возвращает контакты. |
| `body:getFixtureCount()` | Возвращает число фикстур. |
| `body:getFixtures()` | Возвращает фикстуры. |
| `body:getGravityScale()` | Возвращает масштаб гравитации. |
| `body:getInertia()` | Возвращает инерцию. |
| `body:getJoints()` | Возвращает суставы. |
| `body:getLinearDamping()` | Возвращает линейное затухание. |
| `body:getLinearVelocity()` | Возвращает линейную скорость. |
| `body:getLinearVelocityFromLocalPoint(x, y)` | Возвращает линейную скорость из локальной точки. |
| `body:getLinearVelocityFromWorldPoint(x, y)` | Возвращает линейную скорость из мировой точки. |
| `body:getLocalCenter()` | Возвращает локальный центр. |
| `body:getLocalPoint(x, y)` | Возвращает локальную точку. |
| `body:getLocalPoints(...)` | Возвращает локальные точки. |
| `body:getLocalVector(x, y)` | Возвращает локальный вектор. |
| `body:getMass()` | Возвращает массу. |
| `body:getMassData()` | Возвращает данные массы. |
| `body:getPosition()` | Возвращает позицию. |
| `body:getTransform()` | Возвращает трансформацию. |
| `body:getType()` | Возвращает тип. |
| `body:getUserData()` | Возвращает пользовательские данные. |
| `body:getWorld()` | Возвращает мир. |
| `body:getWorldCenter()` | Возвращает мировой центр. |
| `body:getWorldPoint(x, y)` | Возвращает мировую точку. |
| `body:getWorldPoints(...)` | Возвращает мировые точки. |
| `body:getWorldVector(x, y)` | Возвращает мировой вектор. |
| `body:getX()` | Возвращает x. |
| `body:getY()` | Возвращает y. |
| `body:isActive()` | Возвращает boolean: активно ли. |
| `body:isAwake()` | Возвращает boolean: бодрствует ли. |
| `body:isBullet()` | Возвращает boolean: является ли пулей. |
| `body:isDestroyed()` | Возвращает boolean: уничтожено ли. |
| `body:isFixedRotation()` | Возвращает boolean: зафиксировано ли вращение. |
| `body:isSleepingAllowed()` | Возвращает boolean: разрешён ли сон. |
| `body:isTouching(other)` | Возвращает boolean: касается ли. |
| `body:resetMassData()` | Пересчитывает массу тела по его фикстурам. |
| `body:setActive(v)` | Задаёт активность. |
| `body:setAngle(a)` | Задаёт угол. |
| `body:setAngularDamping(v)` | Задаёт угловое затухание. |
| `body:setAngularVelocity(v)` | Задаёт угловую скорость. |
| `body:setAwake(v)` | Задаёт бодрствование. |
| `body:setBullet(v)` | Задаёт признак пули. |
| `body:setFixedRotation(v)` | Задаёт фиксацию вращения. |
| `body:setGravityScale(v)` | Задаёт масштаб гравитации. |
| `body:setInertia(inertia)` | Задаёт инерцию. |
| `body:setLinearDamping(v)` | Задаёт линейное затухание. |
| `body:setLinearVelocity(x, y)` | Задаёт линейную скорость. |
| `body:setMass(mass)` | Задаёт массу. |
| `body:setMassData(x, y, mass, inertia)` | Задаёт данные массы. |
| `body:setPosition(x, y)` | Задаёт позицию. |
| `body:setSleepingAllowed(v)` | Задаёт разрешение сна. |
| `body:setTransform(x, y, a)` | Задаёт трансформацию. |
| `body:setType(kind)` | Задаёт тип. |
| `body:setUserData(data)` | Задаёт пользовательские данные. |
| `body:setX(x)` | Задаёт x. |
| `body:setY(y)` | Задаёт y. |

## Contact

| Функция | Описание |
| --- | --- |
| `contact:getChildren()` | Возвращает детей. |
| `contact:getFixtures()` | Возвращает фикстуры. |
| `contact:getFriction()` | Возвращает трение. |
| `contact:getNormal()` | Возвращает нормаль. |
| `contact:getPositions()` | Возвращает позиции. |
| `contact:getRestitution()` | Возвращает упругость. |
| `contact:getTangentSpeed()` | Возвращает тангенциальную скорость. |
| `contact:isDestroyed()` | Возвращает boolean: уничтожено ли. |
| `contact:isEnabled()` | Возвращает boolean: включён ли. |
| `contact:isTouching()` | Возвращает boolean: касается ли. |
| `contact:resetFriction()` | Сбрасывает трение к смеси двух фикстур. |
| `contact:resetRestitution()` | Сбрасывает упругость к смеси двух фикстур. |
| `contact:setEnabled(v)` | Задаёт включённость. |
| `contact:setFriction(v)` | Задаёт трение. |
| `contact:setRestitution(v)` | Задаёт упругость. |
| `contact:setTangentSpeed(v)` | Задаёт тангенциальную скорость. |

## Fixture

| Функция | Описание |
| --- | --- |
| `fixture:destroy()` | Уничтожает его и освобождает ресурсы. |
| `fixture:getBody()` | Возвращает тело. |
| `fixture:getBoundingBox(child)` | Возвращает ограничивающий бокс. |
| `fixture:getCategory()` | Возвращает категорию. |
| `fixture:getDensity()` | Возвращает плотность. |
| `fixture:getFilterData()` | Возвращает данные фильтра. |
| `fixture:getFriction()` | Возвращает трение. |
| `fixture:getGroupIndex()` | Возвращает индекс группы. |
| `fixture:getMassData()` | Возвращает данные массы. |
| `fixture:getRestitution()` | Возвращает упругость. |
| `fixture:getShape()` | Возвращает форму. |
| `fixture:getType()` | Возвращает тип. |
| `fixture:getUserData()` | Возвращает пользовательские данные. |
| `fixture:isDestroyed()` | Возвращает boolean: уничтожено ли. |
| `fixture:isSensor()` | Возвращает boolean: сенсор ли. |
| `fixture:rayCast(x1, y1, x2, y2, maxFraction, child)` | Пускает луч и сообщает через колбэк о фикстурах, в которые он попал. |
| `fixture:setDensity(v)` | Задаёт плотность. |
| `fixture:setFilterData(category, mask, group)` | Задаёт данные фильтра. |
| `fixture:setFriction(v)` | Задаёт трение. |
| `fixture:setGroupIndex(g)` | Задаёт индекс группы. |
| `fixture:setRestitution(v)` | Задаёт упругость. |
| `fixture:setSensor(v)` | Задаёт признак сенсора. |
| `fixture:setUserData(data)` | Задаёт пользовательские данные. |
| `fixture:testPoint(x, y)` | Возвращает `true`, когда точка лежит внутри формы или фикстуры. |

## Joint

| Функция | Описание |
| --- | --- |
| `joint:destroy()` | Уничтожает его и освобождает ресурсы. |
| `joint:getAnchors()` | Возвращает крепления. |
| `joint:getBodies()` | Возвращает тела. |
| `joint:getCollideConnected()` | Возвращает collide connected. |
| `joint:getJoints()` | Возвращает суставы. |
| `joint:getReactionForce(dt)` | Возвращает силу реакции. |
| `joint:getReactionTorque(dt)` | Возвращает момент реакции. |
| `joint:getType()` | Возвращает тип. |
| `joint:getUserData()` | Возвращает пользовательские данные. |
| `joint:isDestroyed()` | Возвращает boolean: уничтожено ли. |
| `joint:setUserData(data)` | Задаёт пользовательские данные. |

## Shape

| Функция | Описание |
| --- | --- |
| `shape:computeAABB(x, y, angle, child)` | Возвращает ограничивающий бокс формы для заданных позиции и угла. |
| `shape:computeMass(density)` | Возвращает массу, центр и инерцию формы для плотности. |
| `shape:getChildCount()` | Возвращает число дочерних форм. |
| `shape:getPoint()` | Возвращает точку. |
| `shape:getPoints()` | Возвращает точки. |
| `shape:getPoints2()` | Возвращает points2. |
| `shape:getRadius()` | Возвращает радиус. |
| `shape:getType()` | Возвращает тип. |
| `shape:getVertexCount()` | Возвращает число вершин. |
| `shape:rayCast(x1, y1, x2, y2, maxFraction, tx, ty, angle, child)` | Пускает луч и сообщает через колбэк о фикстурах, в которые он попал. |
| `shape:setRadius(r)` | Задаёт радиус. |
| `shape:testPoint(x, y, angle, px, py)` | Возвращает `true`, когда точка лежит внутри формы или фикстуры. |
| `shape:validate()` | Многоугольники проверяются при создании, поэтому существующая форма всегда валидна. |

## World

| Функция | Описание |
| --- | --- |
| `world:destroy()` | Уничтожает его и освобождает ресурсы. |
| `world:getBodies()` | Возвращает тела. |
| `world:getBodyCount()` | Возвращает число тел. |
| `world:getCallbacks()` | Возвращает колбэки. |
| `world:getContactCount()` | Возвращает число контактов. |
| `world:getContactFilter()` | Возвращает фильтр контактов. |
| `world:getContacts()` | Возвращает контакты. |
| `world:getGravity()` | Возвращает гравитацию. |
| `world:getJointCount()` | Возвращает число суставов. |
| `world:getJoints()` | Возвращает суставы. |
| `world:isDestroyed()` | Возвращает boolean: уничтожено ли. |
| `world:isLocked()` | Возвращает boolean: заблокирован ли. |
| `world:isSleepingAllowed()` | Возвращает boolean: разрешён ли сон. |
| `world:queryBoundingBox(x1, y1, x2, y2, callback)` | Вызывает функцию для каждой фикстуры, чей ограничивающий бокс пересекает прямоугольник. |
| `world:rayCast(x1, y1, x2, y2, callback)` | Пускает луч и сообщает через колбэк о фикстурах, в которые он попал. |
| `world:setCallbacks(begin, finish, pre, post)` | Задаёт колбэки. |
| `world:setContactFilter(fn)` | Задаёт фильтр контактов. |
| `world:setGravity(x, y)` | Задаёт гравитацию. |
| `world:setSleepingAllowed(v)` | Задаёт разрешение сна. |
| `world:translateOrigin(x, y)` | Сдвигает начало координат мира. |
| `world:typeOf(name)` | Возвращает `true`, когда объект имеет заданное имя типа или происходит от него. |
| `world:update(dt, velocityIterations, positionIterations)` | Продвигает его на один шаг. |
