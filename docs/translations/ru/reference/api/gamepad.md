# katsa.gamepad

Геймпады и джойстики.

игровые контроллеры.  for _, pad in ipairs(katsa.gamepad.getGamepads()) do print(pad:getName()) end pad:isDown('a'), pad:getAxis('leftx')            -- стики -1..1 (вверх/влево отрицательные), триггеры 0..1 pad:setVibration(0.5, 1, 0.3)                    -- низкий мотор, высокий мотор, секунды pad:setSensorEnabled('gyro', true); pad:getSensor('gyro')   -- рад/с вокруг x, y, z  Кнопки: a b x y back guide start leftstick rightstick leftshoulder rightshoulder dpup dpdown dpleft dpright misc1 paddle1..paddle4 touchpad. Оси: leftx lefty rightx righty triggerleft triggerright. События (katsa.gamepadadded/removed/pressed/released/axis) передают объект Gamepad.

## Функции

| Функция | Описание |
| --- | --- |
| `katsa.gamepad.byIndex(number)` | N-й подключённый геймпад (с 1, в порядке подключения) или nil. Без выделения памяти, для покадрового использования. |
| `katsa.gamepad.first()` | Геймпад, подключённый первым и всё ещё подключённый, или nil. Без выделения памяти, для покадрового использования. |
| `katsa.gamepad.forget(id)` | Забывает отключённый геймпад; объект остаётся валидным, но isConnected() возвращает false. |
| `katsa.gamepad.get(id)` | Объект Pad по id экземпляра (создаётся при первом использовании). Используется мостом событий. |
| `katsa.gamepad.getCount()` | Возвращает, сколько геймпадов подключено. |
| `katsa.gamepad.getGamepads()` | Возвращает список всех подключённых объектов геймпадов. |
| `katsa.gamepad.setPlatform(p)` | Подключает оконный слой, читающий геймпады. Хост вызывает один раз при старте; игры это не вызывают. |

## Gamepad

| Функция | Описание |
| --- | --- |
| `gamepad:getAxis(axis)` | Возвращает ось. |
| `gamepad:getID()` | Возвращает id. |
| `gamepad:getIndex()` | Позиция среди подключённых геймпадов с 1: число, которое используют `pad:a@2` и `axis:leftx.left@2`. |
| `gamepad:getName()` | Возвращает имя. |
| `gamepad:getPlayerIndex()` | Слот игрока с 1 (горящий светодиод на многих геймпадах) или nil, если система его не даёт. |
| `gamepad:getSensor(kind)` | x, y, z последнего считывания или nil, пока датчик выключен или отсутствует. |
| `gamepad:hasSensor(kind)` | kind: 'gyro' или 'accel'. |
| `gamepad:isConnected()` | Возвращает boolean: подключён ли. |
| `gamepad:isDown(...)` | Возвращает boolean: нажата ли. |
| `gamepad:setSensorEnabled(kind, enabled)` | Включает или выключает датчик. |
| `gamepad:setTriggerVibration(left, right, duration)` | Импульсные триггеры (Xbox One / Series). Те же аргументы, что у setVibration. |
| `gamepad:setVibration(low, high, duration)` | Оба мотора работают `duration` секунд (по умолчанию 0.5); силы 0..1. Возвращает false, если этот геймпад не умеет вибрировать. Новый вызов заменяет идущий; setVibration(0, 0) останавливает. |
