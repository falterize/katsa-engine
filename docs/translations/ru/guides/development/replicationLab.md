# Лаборатория репликации

Пример репликации узлов: раунды, телепортация, никнеймы и чат на размещённом сервере.

- Сервер (`server/scripts`): `rounds.lua` ведёт Intermission, Playing и Results; узел `Round`
  несёт атрибуты `State`/`Timer`, монеты `Coin<N>` и движущаяся `Platform` — реплицируемые
  узлы. Игроки телепортируются в лобби или на арену через remote `Teleport`. `roster.lua`
  ведёт узлы `Players` с `Nickname`/`Score`; `bots.lua` добавляет ботов; `chat.lua` проверяет сообщения.
- Клиент (`scripts`): `scripts/game/session.lua` присоединяется и вызывает `client:replicate`, `avatarView.lua`
  строит модель, AnimationTree и никнейм для каждого аватара, `ui/` содержит HUD и чат
  (Enter открывает чат). Контроллер общий со stareShooter
  (`game/characters`).
- Карты: `maps.lua` строит шаблоны в `ServerStorage/Maps`; каждый раунд клонирует случайный
  в мир (реплицируемо) и уничтожает его потом. Блоки несут атрибут `Solid`
  (и `Moving` для платформы): клиентский `scripts/game/solids.lua` даёт им физические тела, а
  персонажа несут движущиеся через `Player.carrier`. Боты стоят на карте через
  `Maps:heightAt`, потому что у сервера нет физики.

<details><summary>Что несёт `replicated = true`</summary><br>

В мире сервера узлы, достигающие каждого клиента, — ровно эти (копия на клиенте тоже показывает
`replicated = true`, только для чтения, со списком свойств, который присылает сервер):

| Узел | Где создаётся | Реплицируемые свойства |
| --- | --- | --- |
| `Players` и по одной папке на игрока или бота | `roster.lua` | нет (атрибуты `Nickname`, `Score`) |
| `Round` | `rounds.lua` | нет (атрибуты `State`, `Timer`, `Message`, `Map`) |
| `Coins` и каждая `Coin<N>` | `rounds.lua` | монеты: `kind`, `position`, `size`, `color` |
| `Platform` | `gameServer.lua` | `position`, `size`, `color` |
| `Map` и её блоки `<Map>Part<N>` | `maps.lua` (клон шаблона из `ServerStorage/Maps`) | блоки: `kind`, `position`, `size`, `color` |

Всё внутри `ReplicatedStorage` реплицируется без флага. `ServerStorage` — никогда.
Аватары — сетевые сущности, а не узлы, поэтому в дереве не появляются (их узлы модели
локальны для каждого клиента).

</details>

<details><summary>Добавление карты</summary><br>

Добавьте спецификацию (блоки `{ x, y, z, width, height, depth, color }` вокруг центра арены и монеты
`{ x, z, surface }`) в `SPECS` в `maps.lua`. Держите блоки выровненными по осям (тела клиента не
вращаются) и имена мешей уникальными.

</details>

- Тест: `validation/tests/versions/v108_8/replicationLab.lua`.
