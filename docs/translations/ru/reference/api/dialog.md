# katsa.dialog

Нативные диалоги сообщений и файлов.

нативные файловые диалоги, текстовые запросы и уведомления. Названы по вызовам DisplayServer в Godot (file_dialog_show, dialog_input_text); оконные обёртки находятся в katsa.window (`fileDialogShow`, `dialogInputText`) и katsa.notification.  Каждый вызов блокируется, пока игрок не ответит. Результаты: список путей или введённый текст, пустой список или nil, если игрок отменил, и nil плюс причина, если в системе нет такого диалога (телефон, Linux-десктоп без zenity или kdialog).

## Функции

| Функция | Описание |
| --- | --- |
| `katsa.dialog.inputText(options)` | options: title, description, text (начальное значение), password. Возвращает введённый текст, nil при отмене или nil плюс причину, если диалога нет. |
| `katsa.dialog.normalize(options)` | Нормализует таблицу options; `title` и тексты всегда строки. |
| `katsa.dialog.pickFiles(options)` | options: mode ('openFile', 'openFiles', 'openDir', 'openAny' или 'saveFile'), title, directory, filename, showHidden, filters (строки Godot вида '*.png, *.jpg ; Images'). Возвращает пути (список, пустой при отмене) и индекс выбранного фильтра, начиная с 0. |
