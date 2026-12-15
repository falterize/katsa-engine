# Ваша первая 2D-игра: поделитесь игрой

Упаковка 2D-игры ничем не отличается от упаковки 3D-игры: обе — проект.

1. Создайте проект с движком: `python tools/project/createProject.py ../star-hop-bundle --name star-hop --bundle-engine`.
2. Скопируйте в него свои файлы (`conf.lua` и `scripts/` из `game/scenes/start`).
3. Внутри него: `python tools/build/packageProject.py --output dist`.
4. Запустите результат: `luajit tools/dev/katsa.lua dist/Katsa-<версия>.katsa`.

Полные шаги, с приклейкой хоста и заметками по платформам, — на странице [Поделитесь игрой](../first-3d-game/09-share-your-game.md).

## Что попробовать

- Добавьте платформы в `PLATFORMS` и звёзды в `STARS`.
- Добавьте второй прыжок: запоминайте в игроке, использован ли двойной прыжок, и сбрасывайте при `onGround()`.
- Сделайте игрока картинкой: `ImageRect` с `image` заменит цветной `Frame`.
- Добавьте движущуюся платформу: `Body2D` с `bodyType = 'Kinematic'`, скорость которого вы задаёте.

## Куда дальше

- **Основные понятия** продолжают руководство: сцены, узлы, сигналы, сервисы.
- В справочнике классов есть все 2D-классы: начните с [Body2D](../../classes/nodes/Body2D.md), [Collider2D](../../classes/nodes/Collider2D.md) и [Camera2D](../../classes/nodes/Camera2D.md).

Поздравляем: вы сделали вторую игру.
