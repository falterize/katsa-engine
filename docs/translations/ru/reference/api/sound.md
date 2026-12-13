# katsa.sound

Декодированные звуковые данные.

SoundData и декодеры (Ogg Vorbis через stb_vorbis, MP3 через dr_mp3, FLAC через dr_flac, PCM/float WAV на Lua).

## Функции

| Функция | Описание |
| --- | --- |
| `katsa.sound.newSoundData(a, b, c, d)` | Создаёт звуковые данные: newSoundData(frames [, rate [, bits [, channels]]]) — тихий буфер (по умолчанию 44100 Гц, 16 бит, моно) или newSoundData(file) — декодированный из звукового файла. |

## SoundData

| Функция | Описание |
| --- | --- |
| `soundData:clone()` | Возвращает независимую копию. |
| `soundData:getBitDepth()` | Возвращает разрядность. |
| `soundData:getChannelCount()` | Возвращает число каналов. |
| `soundData:getDuration()` | Возвращает длительность. |
| `soundData:getFFIPointer()` | Возвращает ffipointer. |
| `soundData:getPointer()` | Возвращает указатель. |
| `soundData:getSample(i, channel)` | Возвращает сэмпл. |
| `soundData:getSampleCount()` | Возвращает число сэмплов. |
| `soundData:getSampleRate()` | Возвращает частоту дискретизации. |
| `soundData:getSize()` | Возвращает размер. |
| `soundData:getString()` | Возвращает строку. |
| `soundData:release()` | Освобождает нативные ресурсы объекта сейчас, не дожидаясь сборки мусора. |
| `soundData:setSample(i, a, b)` | Задаёт сэмпл. |
| `soundData:type()` | Возвращает имя типа объекта. |
| `soundData:typeOf(name)` | Возвращает `true`, когда объект имеет заданное имя типа или происходит от него. |
