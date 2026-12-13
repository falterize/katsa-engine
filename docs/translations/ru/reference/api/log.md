# katsa.log

Лог в памяти с уровнями и окнами.

лог с уровнями, ограниченной историей в памяти, живыми слушателями и необязательным файлом `.log` в каталоге сохранений. Уровни: 'log', 'warn', 'error'. Вывод хоста идёт в stdout (log) и stderr (warn/error), чтобы лаунчер мог его перенаправить.

## Функции

| Функция | Описание |
| --- | --- |
| `katsa.log.error(message, source, silent)` | Log.log, Log.warn и Log.error(message, source, silent) пишут сообщение этого уровня (см. write). `source` называет, откуда оно; `silent` пропускает вывод в консоль. |
| `katsa.log.capturePrint()` | Направляет глобальный print в лог (уровень 'log'), продолжая печатать. |
| `katsa.log.clear()` | Удаляет все сохранённые записи. Файл лога сохраняет то, что уже записал. |
| `katsa.log.count(level, window)` | Считает сохранённые записи, при желании только одного уровня ('log', 'warn' или 'error') или одного ключа окна. |
| `katsa.log.entries(minimum, text, window)` | Записи уровня `minimum` и выше (по умолчанию все), при желании содержащие `text` (простое совпадение) и записанные окном с этим ключом. |
| `katsa.log.getFile()` | Возвращает путь к файлу лога, в который пишутся записи, или nil, если запись в файл выключена. |
| `katsa.log.log(message, source, silent)` | Log.log, Log.warn и Log.error(message, source, silent) пишут сообщение этого уровня (см. write). `source` называет, откуда оно; `silent` пропускает вывод в консоль. |
| `katsa.log.releasePrint()` | Отменяет capturePrint: глобальный print возвращается к исходной функции. |
| `katsa.log.setContext(fn)` | Каждая запись помнит окно, которое было текущим при её записи (`entry.window`, ключ katsa.window.get(...):getKey()); `fn` возвращает этот ключ. Задаётся katsa.window. |
| `katsa.log.setFile(path)` | Дописывает каждую запись в `path` в каталоге сохранений; nil останавливает запись в файл. |
| `katsa.log.setLimit(value)` | Задаёт, сколько записей хранится в памяти (не меньше 1, с округлением вниз); самые старые отбрасываются, когда лог длиннее. |
| `katsa.log.subscribe(listener)` | Возвращает функцию, удаляющую слушателя. |
| `katsa.log.tail(count)` | Новейшие `count` записей, самые старые первыми. |
| `katsa.log.warn(message, source, silent)` | Log.log, Log.warn и Log.error(message, source, silent) пишут сообщение этого уровня (см. write). `source` называет, откуда оно; `silent` пропускает вывод в консоль. |
| `katsa.log.write(level, message, source, silent)` | `silent` пропускает вывод в stdout/stderr (вызывающий уже напечатал текст). |
