# katsa.data

Двоичные данные: байтовые буферы, кодирование, хеширование и упаковка.

хеширование, кодирование, сжатие и двоичная упаковка.

## Функции

| Функция | Описание |
| --- | --- |
| `katsa.data.decode(format_, text)` | Декодирует текст: decode(format, text), где format — 'base64' или 'hex'. Возвращает строку. |
| `katsa.data.decompress(format_, data)` | Распаковывает данные: decompress(format, data) с форматом вроде 'zlib' или 'gzip'. Возвращает строку. |
| `katsa.data.encode(format_, data)` | Кодирует данные (hex или base64) в строку. |
| `katsa.data.hash(algorithm, message)` | Возвращает двоичный дайджест. sha384/sha512 не поддерживаются. |
| `katsa.data.newByteData(source)` | Создаёт байтовый буфер из строки или из размера в байтах (заполняется нулями). |
| `katsa.data.pack(fmt, ...)` | Упаковывает значения в двоичную строку по строке формата, как string.pack: pack(format, ...). |
| `katsa.data.unpack(fmt, data, position)` | Возвращает значения и следующую позицию (контракт katsa.data.unpack). |

## ByteData

| Функция | Описание |
| --- | --- |
| `byteData:clone()` | Возвращает независимую копию. |
| `byteData:getFFIPointer()` | Возвращает ffipointer. |
| `byteData:getPointer()` | Возвращает указатель. |
| `byteData:getSize()` | Возвращает размер. |
| `byteData:getString()` | Возвращает строку. |
| `byteData:release()` | Освобождает нативные ресурсы объекта сейчас, не дожидаясь сборки мусора. |
| `byteData:type()` | Возвращает имя типа объекта. |
| `byteData:typeOf(name)` | Возвращает `true`, когда объект имеет заданное имя типа или происходит от него. |
