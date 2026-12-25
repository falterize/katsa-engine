# Поделитесь игрой

2D-игра упаковывается точно так же, как 3D: обе — проекты.

1. Создайте проект со встроенным движком: `python tools/project/createProject.py ../star-hop-bundle --name star-hop --bundle-engine`.
2. Скопируйте папку `scenes/start` из `star-hop` поверх той же папки в нём.
3. Внутри него: `python tools/build/packageProject.py --output dist`.
4. Запустите результат: `luajit tools/dev/katsa.lua dist/Katsa-<version>.katsa`.

Полные шаги, со склейкой с программой-хостом и заметками о платформах, — на странице [Поделитесь игрой](../first-3d-game/09-share-your-game.md).

## Что попробовать

- Добавьте платформы в `PLATFORMS` и звёзды в `POSITIONS` в `stars.lua`.
- Добавьте второй прыжок: запоминайте в игроке, использован ли двойной прыжок, и сбрасывайте это, когда `onGround()` истинно.
- Сделайте игрока картинкой: `ImageRect` с `image` вместо цветного `Frame`.
- Добавьте движущуюся платформу: `Body2D` с `bodyType = 'Kinematic'`, скорость которого вы задаёте.
- Играйте на телефоне: сенсорное управление 3D-стартового проекта (`touchControls.lua`) нажимает те же действия `moveLeft`, `moveRight` и `jump`; возьмите из него стик и кнопку.

## Куда дальше

- **Основные понятия** продолжают руководство: [сцены](../../core-concepts/01-scenes.md), узлы, сигналы, сервисы.
- В справочнике классов есть каждый 2D-класс: начните с [Body2D](../../classes/nodes/Body2D.md), [Collider2D](../../classes/nodes/Collider2D.md) и [Camera2D](../../classes/nodes/Camera2D.md).

Поздравляем: вы сделали вторую игру.
