# Запуск и упаковка

Три способа запустить игру и как её выпустить.

**Вы узнаете**

- про запуск из исходников, общей средой выполнения и исполняемым файлом,
- про упаковку скриптами,
- про имя и значок.

## Как работает Katsa

Katsa — это LuaJIT плюс небольшая программа-хост (`katsa`, `katsa.exe`) с SDL2, OpenGL и нативными библиотеками. Игра — папка или ZIP, приписанный к хосту. Запустить её можно тремя способами:

| Способ | Команда |
| --- | --- |
| Из исходников (разработка) | `luajit tools/dev/katsa.lua <сцена или папка проекта>` |
| Общая среда выполнения | `katsa <папка или файл .katsa>` |
| Склеенный исполняемый файл | `mygame.exe`: хост с приписанной игрой |

Полезные флаги хоста разработки: `--scene <id>` выбирает сцену коллекции, `--shared <folder>` добавляет общие ресурсы, `--physics-jolt` или `--physics-oimo` выбирает 3D-бэкенд, `--test-<name>` запускает набор тестов.

## Упаковка

```text
python tools/build/packageProject.py --output dist --platform windows
python tools/build/packageProject.py --project ../my-game --host katsa.exe --platform windows --output dist
python tools/build/packageKatsa.py --source <game> --output dist/mygame --host <host binary>
```

`packageProject.py` упаковывает проект и пропускает `validation/`, если не задан `--with-validation`; `--platform` — `windows`, `linux` или `macos`. `--project <папка>` накладывает проект игры поверх движка (его файлы заменяют одноимённые) и берёт имя программы, иконку и версию из `conf.lua` этого проекта: с `--platform windows` они записываются в `.exe`. `packageKatsa.py` делает архив из любой папки: `--runtime-only` кладёт только среду выполнения, `--convert-blend` сначала конвертирует модели `.blend`. Пустые каталоги восстанавливаются из `tools/project/emptyDirectories.txt` (git их не хранит), а `restoreEmptyDirs.py` делает это после клонирования.

Нативные библиотеки ищутся для платформы и архитектуры в `KATSA_LIB_DIR`, затем в папке исполняемого файла, затем в `lib/`. Собрать их: `python tools/native/build.py <target> [lib]`.

## Имя и значок

Блок `app` в `conf.lua` проекта:

```lua
-- fragment
return {
    app = { assemblyName = 'MyGame', icon = 'assets/icon.png' },
    window = { title = 'My game', width = 1280, height = 720 },
}
```

Во время работы `katsa.app.setIcon(path)` и `katsa.app.setTitle(text)` меняют их.

!!! info "Реальное железо"
    Песочница собирает на Linux с программным OpenGL. Исполняемый файл Windows, сборки macOS и пакеты Android нужно проверять на реальных машинах.

**Дальше:** [Windows и окна](02-windows.md).
