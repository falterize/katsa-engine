# Видео

`VideoFrame` проигрывает видео внутри интерфейса.

**Вы узнаете**

- как проиграть файл,
- про управление и сигналы,
- какие форматы работают.

## Воспроизведение

```lua
-- example
local video = ui:create('VideoFrame', {
    source = 'scene://video/intro.ogv',
    size = { 1, 0, 1, 0 },
    looped = false,
    volume = 0.8,
    fitMode = 'Fit',
}, ui.content)
video.finished:connect(function() print('the intro is over') end)
```

`VideoFrame` — обычный виджет: слои, `clip`, `UICorner`, прозрачность и стили на нём работают, и он может лежать в экранном интерфейсе, `BillboardUI` и `SurfaceUI` (телевизор в комнате).

| Свойство | Значение |
| --- | --- |
| `source` | путь к файлу; смена загружает другой |
| `playing` | играет, пока истина, на паузе, пока ложь |
| `looped` | перезапускается в конце и шлёт `restarted` вместо `finished` |
| `volume` | от 0 до 1 |
| `playbackSpeed` | от 0.1 до 4; тон следует за ним |
| `time` | позиция в секундах; запись перематывает |
| `duration`, `status` | только чтение; `status` — `Empty`, `ready`, `playing`, `finished` или `error` |
| `fitMode` | `Fit`, `Crop` или `Stretch` |
| `maxResolution` | предел высоты декодированного кадра для экономии памяти (0 — без предела) |

Видео, которое не открылось, рисует шахматку и пишет причину в журнал; из отрисовки оно никогда не бросает ошибку. Видео вне экрана само встаёт на паузу.

## Форматы

- **Ogg Theora с Vorbis (`.ogv`)** играет везде без установки: Windows, Linux, macOS, Android.
- **WebM, MKV, MP4, AVI** требуют необязательный плагин `ffmpeg` (`plugins = { ffmpeg = true }`) и библиотеки FFmpeg. Плагин описан в разделе «Плагины и инструменты». С ним `scene:record` пишет также `.webm`, `.mp4`, `.mkv` и `.mov` ([скриншоты и запись](../core-concepts/15-screenshots-and-recording.md)).

Преобразовать ролик во встроенный формат: `ffmpeg -i clip.mp4 -c:v libtheora -q:v 6 -c:a libvorbis clip.ogv`.

!!! note
    В песочнице нет ни звукового устройства, ни GPU. Тайминг кадров и синхронизацию звука видео проверяют на настоящем компьютере.

**Дальше:** [Экран меню](12-a-menu-screen.md).
