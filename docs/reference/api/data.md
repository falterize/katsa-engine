# katsa.data

Binary data: byte buffers, encoding, hashing and packing.

hashing, encoding, compression and binary packing.

## Functions

| Function | Description |
| --- | --- |
| `katsa.data.decode(container, format_, text)` | Decodes data from the given format. |
| `katsa.data.decompress(container, format_, data)` | Decompresses data. |
| `katsa.data.encode(container, format_, data)` | container is accepted for API compatibility; only 'string' is produced. |
| `katsa.data.hash(algorithm, message)` | Returns the binary digest. sha384/sha512 are not provided. |
| `katsa.data.newByteData(source)` | Creates a new byte data. |
| `katsa.data.pack(container, fmt, ...)` | Packs values into binary data by a format string. |
| `katsa.data.unpack(fmt, data, position)` | Returns the values followed by the next position (katsa.data.unpack contract). |

## ByteData

| Function | Description |
| --- | --- |
| `byteData:clone()` | Returns an independent copy. |
| `byteData:getFFIPointer()` | Returns the ffipointer. |
| `byteData:getPointer()` | Returns the pointer. |
| `byteData:getSize()` | Returns the size. |
| `byteData:getString()` | Returns the string. |
| `byteData:release()` | Frees the native resources of the object now instead of waiting for garbage collection. |
| `byteData:type()` | Returns the type name of the object. |
| `byteData:typeOf(name)` | Returns `true` when the object is of the given type name or derives from it. |

<!-- book:nav -->
---
**Katsa book** · chapter 12, API reference · page 4 of 25

[← katsa.audio](audio.md) · [Contents](../../book/README.md) · [katsa.dialog →](dialog.md)
<!-- /book:nav -->
