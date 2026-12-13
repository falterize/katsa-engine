# katsa.image

Image data: load, edit pixels, encode.

ImageData backed by a plain FFI byte buffer.

## Functions

| Function | Description |
| --- | --- |
| `katsa.image.newImageData(a, b, c, d)` | Creates image data: newImageData(width, height [, format [, bytes]]) a blank or filled pixel buffer (format 'rgba8' by default), or newImageData(file) decoded from a file or file data. |

## ImageData

| Function | Description |
| --- | --- |
| `imageData:clone()` | Returns an independent copy. |
| `imageData:encode(format, filename)` | encode(format[, filename]) -> FileData-like (getString) ; only PNG is supported. |
| `imageData:getDimensions()` | Returns the dimensions. |
| `imageData:getFFIPointer()` | Returns the ffipointer. |
| `imageData:getFormat()` | Returns the format. |
| `imageData:getHeight()` | Returns the height. |
| `imageData:getPixel(x, y)` | Returns the pixel. |
| `imageData:getPointer()` | Returns the pointer. |
| `imageData:getSize()` | Returns the size. |
| `imageData:getString()` | Returns the string. |
| `imageData:getWidth()` | Returns the width. |
| `imageData:mapPixel(fn, x, y, w, h)` | Replaces every pixel of a region with the result of a function. |
| `imageData:paste(source, dx, dy, sx, sy, sw, sh)` | Copies a region of another image into this one. |
| `imageData:release()` | Frees the native resources of the object now instead of waiting for garbage collection. |
| `imageData:setPixel(x, y, r, g, b, a)` | Sets the pixel. |
| `imageData:type()` | Returns the type name of the object. |
| `imageData:typeOf(name)` | Returns `true` when the object is of the given type name or derives from it. |

<!-- book:nav -->
---
**Katsa book** · chapter 12, API reference · page 10 of 25

[← katsa.graphics](graphics.md) · [Contents](../../book/README.md) · [katsa (root) →](katsa.md)
<!-- /book:nav -->
