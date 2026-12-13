# katsa.notification

Системные уведомления.

сообщение от программы человеку, остающееся за пределами окна.  if katsa.notification.requestPermission() then katsa.notification.show('Download finished', 'level3.zip is ready', { type = 'info', id = 7 }) end  Windows показывает всплывающую подсказку в области уведомлений, Linux использует notify-send, macOS — центр уведомлений (osascript), Android — уведомление в строке состояния (канал "Katsa"). В ядре Godot их нет; плагины уведомлений Godot предлагают тот же набор permission / show / cancel, что и здесь. Уведомления появляются сразу: планирование на позднее время при закрытой программе в этот модуль не входит.

## Функции

| Функция | Описание |
| --- | --- |
| `katsa.notification.cancel(id)` | Убирает показанное уведомление (id, переданный в `show`; в Windows и на десктопах оно одно). |
| `katsa.notification.hasPermission()` | Android 13 и новее спрашивают игрока один раз; везде в остальных местах возвращается true. |
| `katsa.notification.isSupported()` | Возвращает true, когда платформа может показывать уведомления (Android). |
| `katsa.notification.requestPermission()` | Запрашивает разрешение, когда его нет (система показывает собственный диалог). Возвращает текущее состояние; на Android ответ приходит позже, так что спросите один раз, затем проверьте `hasPermission`. |
| `katsa.notification.show(title, message, options)` | options: type ('info', 'warning' или 'error'), id (небольшое целое; новое уведомление с тем же id заменяет старое на Android). Возвращает, передано ли оно системе. |
