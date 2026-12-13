# katsa.image

Данные изображений: загрузка, правка пикселей, кодирование.

ImageData на основе обычного FFI-байтового буфера.

## Функции

| Функция | Описание |
| --- | --- |
| `katsa.image.newImageData(a, b, c, d)` | Создаёт данные изображения: newImageData(width, height [, format [, bytes]]) — пустой или заполненный буфер пикселей (формат по умолчанию 'rgba8') или newImageData(file) — декодированный из файла или данных файла. |

## ImageData

| Функция | Описание |
| --- | --- |
| `imageData:clone()` | Возвращает независимую копию. |
| `imageData:encode(format, filename)` | encode(format[, filename]) -> объект, похожий на FileData (getString); поддерживается только PNG. |
| `imageData:getDimensions()` | Возвращает размеры. |
| `imageData:getFFIPointer()` | Возвращает ffipointer. |
| `imageData:getFormat()` | Возвращает формат. |
| `imageData:getHeight()` | Возвращает высоту. |
| `imageData:getPixel(x, y)` | Возвращает пиксель. |
| `imageData:getPointer()` | Возвращает указатель. |
| `imageData:getSize()` | Возвращает размер. |
| `imageData:getString()` | Возвращает строку. |
| `imageData:getWidth()` | Возвращает ширину. |
| `imageData:mapPixel(fn, x, y, w, h)` | Заменяет каждый пиксель области результатом функции. |
| `imageData:paste(source, dx, dy, sx, sy, sw, sh)` | Копирует область другого изображения в это. |
| `imageData:release()` | Освобождает нативные ресурсы объекта сейчас, не дожидаясь сборки мусора. |
| `imageData:setPixel(x, y, r, g, b, a)` | Задаёт пиксель. |
| `imageData:type()` | Возвращает имя типа объекта. |
| `imageData:typeOf(name)` | Возвращает `true`, когда объект имеет заданное имя типа или происходит от него. |
