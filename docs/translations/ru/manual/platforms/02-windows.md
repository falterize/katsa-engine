# Windows и окна

Запуск в Windows и управление окном игры.

**Вы узнаете**

- как запустить сборку в Windows,
- про API окна,
- про узел `Window`.

## В Windows

Запустите собранную игру из PowerShell командой `.\dist\katsa.exe` или дважды щёлкните склеенный исполняемый файл. Нативные библиотеки собираются через llvm-mingw (`python tools/native/build.py windows`). Папка сохранений — `%APPDATA%\Katsa\katsa-engine`. F11 или Alt+Enter переключает полноэкранный режим.

## API окна

```lua
-- fragment
katsa.window.setTitle('My game')
katsa.window.setSize(1280, 720)
katsa.window.setFullscreen(true)
katsa.window.setBorderless(true)
katsa.window.setAlwaysOnTop(true)
katsa.window.setTransparent(true)     -- нужно безрамочное окно, созданное прозрачным
katsa.window.setOpacity(0.9)
```

Прозрачные и безрамочные окна работают на настольных платформах и нужны оверлеям и виджетам. Диалоги сообщений и файлов тоже в `katsa.window` (`showMessageBox`, `openFileDialog`).

## Узел Window

Сцена может открывать дополнительные окна. У узла `Window` есть `title`, `size`, `position`, `resizable`, `borderless` и `visible`; его сигналы — `opened`, `closed`, `resized`, `focusChanged`, `visibilityChanged`, `closeRequested` и `draw`. Дети узла рисуются в это окно. У каждого окна своя консоль (F1) и Stats.

!!! info "Реальное железо"
    Поведение окон, DPI и полноэкранного режима различается по операционной системе и монитору, поэтому проверяйте на целевых машинах.

**Дальше:** [Android](03-android.md).
