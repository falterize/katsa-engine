# Данные сохранений

Идентичность сохранений — `katsa-engine`. В Windows папка по умолчанию —
`%APPDATA%/Katsa/katsa-engine`. На других платформах используйте `katsa.filesystem.getSaveDirectory()`
для фактического расположения. CSV-файлы статистики лежат в `stats-logs/`;
проверенные нативные библиотеки — в адресуемых по содержимому каталогах `native-cache/`.
Исходники проекта, ресурсы и файлы vendor остаются внутри проекта или архива.

Идентичность — это строка `identity` в `project.lua` проекта. Сохранения, хранящиеся под старой идентичностью, не мигрируют.

## Пример

```lua
print(katsa.filesystem.getSaveDirectory())          -- where the files live on this machine

local data = scene.data:scope('shooter')
data:write('best.txt', '120')                       -- saves/shooter/best.txt
print(data:read('best.txt'))                        -- '120', also in the next run
```
## Прогресс игры и настройки

Используйте [API сохранения](persistence.md) для версионируемых слотов прогресса и настроек.
Миграция идентичности и миграция схемы игры — отдельные операции.
[Сгенерированная игра](newGame.md) получает собственную идентичность и не импортирует
сохранения коллекции примеров автоматически.
