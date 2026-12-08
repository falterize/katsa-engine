# TextBox

TextBox — переиспользуемый узел ввода, производный от Label. Среда выполнения коллекции и
автономный хост сцены направляют события клавиатуры и текста в его сфокусированный экземпляр и
приостанавливают игровое движение во время набора. Поля Workspace и всплывающих окон используют этот узел.

```lua
local ui = scene.root:find('World3D/World2D')
local input = ui:create('TextBox', {
    name = 'PlayerNameInput',
    text = '',
    placeholderText = 'Player name',
    position = { 0, 20, 0, 100 },
    size = { 0, 300, 0, 36 },
    fontSize = 16,
    font = 'shared://fonts/engine/DejaVuSans', -- optional; same path rules as images, extension optional
    backgroundColor = { 0.08, 0.13, 0.19 },
    backgroundTransparency = 0,
    maxLength = 40,
    onTextChanged = function(node, text)
        print('Current value:', text)
    end,
    onSubmit = function(node, text)
        print('Submitted:', text)
    end,
}, ui.content)

input:focus(true) -- Focus and select all; false/nil retains selection.
-- input.text holds the current value, including programmatic assignments.
-- input:blur() releases keyboard focus.
```

Используйте `multiline = true` для явных переносов строк: Enter вставляет строку, а
Ctrl+Enter подтверждает ввод. Строки прокручиваются по горизонтали и вертикали, чтобы показать курсор;
эта версия не переносит длинные строки автоматически. В однострочном поле Enter подтверждает ввод.
`readOnly = true` разрешает выделение и копирование, но запрещает правку. `maxLength = 0`
означает без ограничения; положительные значения считают символы UTF-8, а не байты.

Щелчок ставит курсор; перетаскивание или Shift+щелчок выделяют; двойной щелчок выделяет
слово. Стрелки двигают курсор; Shift расширяет выделение. Ctrl+Влево/Вправо двигает
по словам; Home/End — к границам строки, а Ctrl+Home/End — к границам текста.
Backspace/Delete удаляют назад/вперёд. Ctrl+A/C/X/V выделяет, копирует, вырезает и вставляет;
Ctrl+Z отменяет, Ctrl+Y или Ctrl+Shift+Z повторяет. Стандартный автоповтор клавиш включён только
в фокусе. Escape снимает фокус с поля. Щелчок в другом месте тоже снимает фокус.
Фокус уникален во всём приложении и снимается при уничтожении узла.

Сигналы: `textChanged(node, text)`, `submitted(node, text)`, `focused(node)` и
`focusLost(node)`. Доступны свойства обратных вызовов `onTextChanged`, `onSubmit`, `onFocusLost`.
Workspace сохраняет схему Apply/Cancel; правка не
записывает проверяемое свойство, пока не нажаты Apply или Enter.

Пользовательские хосты приложения могут направлять `input:keypressed(key)` и
`input:textinput(text)` в общий сервис Input; возврат true означает, что событие поглощено.
Не передавайте поглощённые клавиши игровым сочетаниям.

## Отчёты об ошибках выполнения

Обычные ошибки Lua останавливают выполнение сцены и оставляют отдельное окно ошибки.
Escape его не закрывает; чтобы выйти, закройте окно явно. Ctrl+C копирует
трассировку, а колесо мыши прокручивает длинные отчёты. Копия сохраняется как
`crashes/crash-01.log` в папке сохранений. Слоты с 01 по 10 хранят
последние десять отчётов, новейший первым; `last-error.log` повторяет новейший отчёт. Обработчик освобождает захваченный
ввод мыши и сбрасывает состояние графики перед показом отчёта.
Автоматические команды тестов и дымовых проверок по-прежнему завершаются при сбое, чтобы проверка не зависала.

UI Gallery включает однострочные и многострочные поля ввода и кнопку Test world TextBoxes.
Она открывает редактируемые примеры BillboardUI и SurfaceUI. Оба используют тот же узел ввода
и общую маршрутизацию фокуса и буфера обмена, что и поля в экранном пространстве.
