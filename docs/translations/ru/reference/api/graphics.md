# katsa.graphics

2D-рендерер на OpenGL 3.3 core / GLES 3.0. Координаты — логические единицы, y направлен вниз.

```lua
function katsa.draw()
    katsa.graphics.setColor(1, 1, 1)
    katsa.graphics.rectangle('fill', 20, 20, 100, 60)
    katsa.graphics.print('Hello', 30, 40)
end
```

## Функции

| Функция | Описание |
| --- | --- |
| `katsa.graphics.captureScreenshot(target)` | Планирует снимок следующего показанного кадра. target — имя файла для сохранения PNG или функция, получающая данные изображения. |
| `katsa.graphics.circle(mode, x, y, radius, segments)` | Рисует круг: режим 'fill' или 'line', центр x, y, радиус и число сегментов многоугольника (по умолчанию растёт с радиусом). |
| `katsa.graphics.clear(...)` | Очищает экран или активный канвас. Без аргументов использует цвет фона; иначе передайте r, g, b, a (0..1) или по таблице цвета на каждый канвас и false, чтобы оставить канвас нетронутым. |
| `katsa.graphics.draw(drawable, ...)` | Рисует изображение, канвас, меш, текст или пакет спрайтов в x, y с необязательными поворотом, масштабом, началом и сдвигом: draw(drawable, x, y, r, sx, sy, ox, oy, kx, ky). Перед изображением может стоять quad: draw(image, quad, x, y, ...). |
| `katsa.graphics.drawInstanced(mesh, count, ...)` | Рисует меш count раз одним вызовом. Экземпляры читают покадровые атрибуты из меша; аргументы трансформации следуют как в draw. |
| `katsa.graphics.drawToWindow(record, fn)` | Рендерит `fn` в окно и показывает. Главное окно и его графическое состояние потом восстанавливаются, так что это можно вызывать из update или draw. |
| `katsa.graphics.flushBatch()` | Сразу отправляет в GPU поставленные в очередь спрайты и фигуры. Рисование сбрасывает само; вызывайте только перед прямым обращением к состоянию GL. |
| `katsa.graphics.getBackgroundColor()` | Возвращает цвет, который использует clear, как r, g, b, a в 0..1. |
| `katsa.graphics.getBlendMode()` | Возвращает режим смешивания ('alpha', 'add', 'multiply' ...) и его режим альфы ('alphamultiply' или 'premultiplied'). |
| `katsa.graphics.getCanvas()` | Возвращает канвасы, в которые сейчас рисуется, или ничего, если рисуется на экран. |
| `katsa.graphics.getCanvasFormats(readable)` | Возвращает таблицу { formatName = supported } форматов канваса; readable спрашивает о форматах, которые шейдер может сэмплировать. |
| `katsa.graphics.getColor()` | Возвращает текущий цвет рисования как r, g, b, a в 0..1. |
| `katsa.graphics.getColorMask()` | Возвращает, какие цветовые каналы пишет рисование: булевы r, g, b, a. |
| `katsa.graphics.getDPIScale()` | Возвращает число рисуемых пикселей на логическую единицу окна (см. katsa.window.getDPIScale). |
| `katsa.graphics.getDefaultFilter()` | Возвращает фильтр, с которым начинают новые изображения: минификация, магнификация и анизотропия. |
| `katsa.graphics.getDepthMode()` | Возвращает сравнение глубины ('less', 'lequal' ...) и пишется ли глубина. |
| `katsa.graphics.getDimensions()` | Возвращает ширину, высоту активного канваса или окна в логических единицах. |
| `katsa.graphics.getFont()` | Возвращает шрифт, используемый print и printf (шрифт 12 пикселей по умолчанию, если ничего не задано). |
| `katsa.graphics.getFrontFaceWinding()` | Возвращает, какой порядок вершин считается лицевой стороной треугольника: 'cw' или 'ccw'. |
| `katsa.graphics.getHeight()` | Возвращает высоту активного канваса или окна в логических единицах. |
| `katsa.graphics.getLineJoin()` | Возвращает стиль соединения толстых линий: 'miter', 'bevel' или 'none'. |
| `katsa.graphics.getLineStyle()` | Возвращает стиль линий: 'smooth' или 'rough'. |
| `katsa.graphics.getLineWidth()` | Возвращает ширину линии в пикселях. |
| `katsa.graphics.getMeshCullMode()` | Возвращает отсечение треугольников мешей: 'none', 'back' или 'front'. |
| `katsa.graphics.getPixelDimensions()` | Возвращает ширину, высоту активного канваса или окна в пикселях. |
| `katsa.graphics.getPixelHeight()` | Возвращает высоту активного канваса или окна в пикселях. |
| `katsa.graphics.getPixelWidth()` | Возвращает ширину активного канваса или окна в пикселях. |
| `katsa.graphics.getPointSize()` | Возвращает размер точек, рисуемых через points, в пикселях. |
| `katsa.graphics.getRendererInfo()` | Возвращает строки графического драйвера: имя, версия, производитель, устройство. |
| `katsa.graphics.getRootCanvas()` | Viewport обычно применяется заново после показа, поэтому окно, изменившее размер между двумя кадрами (полный экран, разворот), нарисовало бы следующий кадр в старый прямоугольник, а сцена, переиспользующая прошлый кадр, сохранила бы эту обрезку. Вызывается, когда окно сообщает новый размер. Канвас, в который рисует целевое окно, пока его содержимое масштабируется (иначе nil). Полезен, чтобы считать картинку обратно или обработать её до показа. |
| `katsa.graphics.getScissor()` | Возвращает x, y, ширину и высоту прямоугольника scissor или ничего, если рисование не обрезается. |
| `katsa.graphics.getShader()` | Возвращает шейдер, который сейчас использует рисование, или nil для шейдера по умолчанию. |
| `katsa.graphics.getStats(into)` | Возвращает таблицу статистики кадра (drawcalls, drawcallsbatched, canvasswitches, shaderswitches, texturememory, gpumilliseconds ...); передайте таблицу, чтобы заполнить её вместо выделения новой. |
| `katsa.graphics.getStencilTest()` | Возвращает сравнение трафарета и опорное значение или 'always', 0, когда тест выключен. |
| `katsa.graphics.getSystemLimits()` | Возвращает таблицу с пределами GPU (texturesize, multicanvas, canvasmsaa ...). |
| `katsa.graphics.getWidth()` | Размер, который видит игра: размер содержимого, когда содержимое окна масштабируется. |
| `katsa.graphics.intersectScissor(x, y, w, h)` | Сужает прямоугольник scissor до пересечения с x, y, w, h (логические пиксели); без scissor просто задаёт этот прямоугольник. |
| `katsa.graphics.inverseTransformPoint(x, y)` | Переводит точку из экранного пространства в пространство текущей трансформации (обратное transformPoint). |
| `katsa.graphics.isActive()` | Возвращает true, пока графический модуль создан и окно видимо. |
| `katsa.graphics.isCreated()` | Возвращает true, когда графический модуль настроен с окном. |
| `katsa.graphics.isWireframe()` | Возвращает true, пока меши рисуются каркасом. |
| `katsa.graphics.line(...)` | Рисует связную линию через точки: line(x1, y1, x2, y2, ...) или line({ x1, y1, x2, y2, ... }). |
| `katsa.graphics.newCanvas(width, height, settings)` | Создаёт внеэкранный канвас шириной x высотой пикселей (по умолчанию размер окна). settings задаёт format, msaa, dpiscale, mipmaps и readable. |
| `katsa.graphics.newFont(...)` | Создаёт шрифт из пути к файлу или данных и размера либо шрифт по умолчанию заданного размера. |
| `katsa.graphics.newImage(source, settings)` | Загружает изображение из пути, данных файла или данных изображения. settings может задать linear, mipmaps и dpiscale. |
| `katsa.graphics.newMesh(...)` | Создаёт меш из вершин (и формата вершин, режима рисования и использования). См. Mesh. |
| `katsa.graphics.newQuad(x, y, w, h, sw, sh)` | Создаёт quad: область x, y, w, h текстуры размером sw, sh (или текстуры, переданной вместо sw). Всё в единицах текстуры, как их возвращает getDimensions (пиксели / DPI-масштаб). |
| `katsa.graphics.newShader(...)` | Компилирует шейдер из исходника GLSL (код пикселей, код вершин или оба) и возвращает его. Ошибки называют строку с проблемой. |
| `katsa.graphics.newSpriteBatch(texture, size, usage)` | Создаёт пакет спрайтов для текстуры: много quad за один вызов. size — ожидаемое число quad, usage — подсказка ('dynamic', 'static', 'stream'). |
| `katsa.graphics.newText(font, text)` | Создаёт текстовый объект, хранящий раскладку строки для шрифта, чтобы её можно было рисовать много раз дёшево. |
| `katsa.graphics.origin()` | Сбрасывает текущую трансформацию в единичную. |
| `katsa.graphics.points(...)` | Рисует точки текущего размера: points(x1, y1, x2, y2, ...) или points({ x, y, r, g, b, a, ... }) с цветом на каждую точку. |
| `katsa.graphics.polygon(mode, ...)` | Рисует многоугольник в режиме 'fill' (только выпуклый) или 'line': polygon(mode, x1, y1, x2, y2, x3, y3, ...) минимум с тремя вершинами. |
| `katsa.graphics.pop()` | Восстанавливает состояние, сохранённое парным push. Pop больше, чем push, — ошибка. |
| `katsa.graphics.present()` | Завершает кадр: сбрасывает рисование и меняет буферы. Вызывается главным циклом; игры это не вызывают. |
| `katsa.graphics.print(text, x, y, angle, sx, sy, ox, oy, kx, ky)` | Рисует текст в x, y с необязательными поворотом, масштабом, началом и сдвигом. text — строка или таблица цветов и строк. |
| `katsa.graphics.printf(text, x, y, limit, align, angle, sx, sy, ox, oy, kx, ky)` | Рисует текст с переносом на limit пикселей и выравниванием 'left', 'center', 'right' или 'justify'. |
| `katsa.graphics.push(kind)` | Сохраняет трансформацию (push() или push('transform')) или всё состояние рисования (push('all')); не глубже 128 уровней. |
| `katsa.graphics.rectangle(mode, x, y, w, h, rx, ry, segments)` | Рисует прямоугольник: режим 'fill' или 'line', x, y, ширина, высота и необязательные радиусы углов rx, ry. |
| `katsa.graphics.refreshViewport()` | Заново применяет viewport и scissor после изменения размера окна или канваса. |
| `katsa.graphics.reset()` | Сбрасывает состояние рисования к значениям по умолчанию: единичная трансформация, белый цвет, чёрный фон, альфа-смешивание, без scissor, без шейдера, без канваса. |
| `katsa.graphics.rotate(angle)` | Поворачивает текущую трансформацию на angle радиан. |
| `katsa.graphics.scale(sx, sy)` | Масштабирует текущую трансформацию на sx и sy (sy по умолчанию равен sx). |
| `katsa.graphics.segment(x1, y1, x2, y2)` | Один прямой отрезок текущей ширины линии без временных таблиц G.line (отладочные каркасы рисуют десятки тысяч таких за кадр). Без соединений: у одного отрезка их нет. |
| `katsa.graphics.setBackgroundColor(r, g, b, a)` | Задаёт цвет, который использует clear: r, g, b, a в 0..1 или таблицу из них (альфа по умолчанию 1). |
| `katsa.graphics.setBlendMode(mode, alphamode)` | Задаёт, как рисование смешивается с уже имеющимся: 'alpha', 'add', 'subtract', 'multiply', 'replace' и другие, с режимом альфы ('alphamultiply' по умолчанию или 'premultiplied'). |
| `katsa.graphics.setCanvas(...)` | Рисует в канвас (или несколько, setCanvas(a, b)) вместо экрана; setCanvas() возвращает на экран. Могут следовать параметры вроде { depth = true, stencil = true }. |
| `katsa.graphics.setCanvasInternal(canvases, options)` | Переключает цель рендера без разбора аргументов setCanvas. Используется рендерером движка. |
| `katsa.graphics.setColor(r, g, b, a)` | Задаёт цвет рисования: r, g, b, a в 0..1 или таблицу из них (альфа по умолчанию 1). Он умножается на всё, что рисуется дальше. |
| `katsa.graphics.setColorMask(r, g, b, a)` | Выбирает, какие каналы пишет рисование: setColorMask(r, g, b, a) с булевыми; без аргументов пишутся все каналы. |
| `katsa.graphics.setDefaultFilter(min, mag, anisotropy)` | Задаёт фильтр, с которым начинают новые изображения: минификация, магнификация (по умолчанию та же) и анизотропия (по умолчанию 1). |
| `katsa.graphics.setDepthMode(compare, write)` | Задаёт тест глубины: сравнение ('less', 'lequal', 'always' ...) и пишется ли глубина. Без аргументов тест выключается. |
| `katsa.graphics.setFont(font)` | Задаёт шрифт, используемый print и printf. |
| `katsa.graphics.setFrontFaceWinding(winding)` | Выбирает, какой порядок вершин считается лицевой стороной треугольника: 'cw' или 'ccw'. |
| `katsa.graphics.setLineJoin(join)` | Задаёт стиль соединения толстых линий: 'miter', 'bevel' или 'none'. |
| `katsa.graphics.setLineStyle(style)` | Задаёт стиль линий: 'smooth' или 'rough'. |
| `katsa.graphics.setLineWidth(width)` | Задаёт ширину линии в пикселях. |
| `katsa.graphics.setMeshCullMode(mode)` | Задаёт, какие треугольники меши пропускают: 'none', 'back' или 'front'. |
| `katsa.graphics.setPointSize(size)` | Задаёт размер точек, рисуемых через points, в пикселях. |
| `katsa.graphics.setScissor(x, y, w, h)` | Ограничивает рисование прямоугольником x, y, w, h (логические пиксели); setScissor() снимает ограничение. |
| `katsa.graphics.setShader(shader)` | Рисует шейдером до следующего вызова; setShader() возвращает шейдер по умолчанию. |
| `katsa.graphics.setStencilTest(compare, value)` | Задаёт тест трафарета для рисования: сравнение ('equal', 'greater' ...) и опорное значение; setStencilTest() выключает его. |
| `katsa.graphics.setWireframe(enabled)` | Включает или выключает каркасное рисование мешей. |
| `katsa.graphics.setup(platform)` | Создаёт контекст GL на платформенном окне. Хост вызывает один раз при старте; игры это не вызывают. |
| `katsa.graphics.shear(kx, ky)` | Сдвигает текущую трансформацию на kx по x и ky по y. |
| `katsa.graphics.stencil(fn, action, value, keepvalues)` | Рисует fn в буфер трафарета: stencil(fn, action, value, keepvalues), где action — 'replace', 'increment', 'decrement', 'invert' ... Используйте setStencilTest, чтобы рисовать только там, где трафарет совпадает. |
| `katsa.graphics.transformPoint(x, y)` | Переводит точку через текущую трансформацию: возвращает x, y в экранном пространстве. |
| `katsa.graphics.translate(x, y)` | Сдвигает текущую трансформацию на dx, dy. |
| `katsa.graphics.validateShader(gles, code, vertex)` | Проверяет исходник шейдера, не сохраняя его: validateShader(gles, pixelCode, vertexCode) возвращает true либо false и сообщение компилятора. gles проверяет мобильный диалект. |
| `katsa.graphics.withWindow(record, fn)` | Выполняет `fn`, взяв другое окно ОС (см. katsa.window.create) как цель рендера и окно, к которому относятся все платформенные вызовы, затем возвращается к главному окну и его графическому состоянию. Ничего не показывается; это же служит для загрузки и обновления сцены, живущей в этом окне. |

## Font

| Функция | Описание |
| --- | --- |
| `font:getAscent()` | Возвращает ascent. |
| `font:getBaseline()` | Возвращает baseline. |
| `font:getDPIScale()` | Возвращает dpiscale. |
| `font:getDescent()` | Возвращает descent. |
| `font:getFilter()` | Возвращает фильтр. |
| `font:getHeight()` | Возвращает высоту. |
| `font:getKerning(a, b)` | Возвращает кернинг. |
| `font:getLineHeight()` | Возвращает высоту строки. |
| `font:getWidth(text)` | Возвращает ширину. |
| `font:getWrap(text, limit)` | Разбивает `text` на строки не шире `limit` (логические единицы). |
| `font:hasGlyphs(...)` | Возвращает boolean: есть ли глифы. |
| `font:release()` | Освобождает нативные ресурсы объекта сейчас, не дожидаясь сборки мусора. |
| `font:setFallbacks()` | Задаёт запасные шрифты. |
| `font:setFilter(min, mag, anisotropy)` | Задаёт фильтр. |
| `font:setLineHeight(value)` | Задаёт высоту строки. |
| `font:type()` | Возвращает имя типа объекта. |
| `font:typeOf(name)` | Возвращает `true`, когда объект имеет заданное имя типа или происходит от него. |

## Mesh

| Функция | Описание |
| --- | --- |
| `mesh:attachAttribute(name, other, step, attachName)` | Берёт атрибут вершин из другого меша. |
| `mesh:detachAttribute(name)` | Перестаёт брать атрибут вершин из другого меша. |
| `mesh:flush()` | Отправляет буферизованные данные сейчас. |
| `mesh:getDrawMode()` | Возвращает режим рисования. |
| `mesh:getDrawRange()` | Возвращает диапазон рисования. |
| `mesh:getTexture()` | Возвращает текстуру. |
| `mesh:getVertex(index)` | Возвращает вершину. |
| `mesh:getVertexCount()` | Возвращает число вершин. |
| `mesh:getVertexFormat()` | Возвращает формат вершин. |
| `mesh:getVertexMap()` | Возвращает карту вершин. |
| `mesh:isAttributeEnabled(name)` | Возвращает boolean: включён ли атрибут. |
| `mesh:release()` | Освобождает нативные ресурсы объекта сейчас, не дожидаясь сборки мусора. |
| `mesh:setAttributeEnabled(name, enabled)` | Включает или выключает атрибут. |
| `mesh:setDrawMode(mode)` | Задаёт режим рисования. |
| `mesh:setDrawRange(start, count)` | Задаёт диапазон рисования. |
| `mesh:setTexture(texture)` | Задаёт текстуру. |
| `mesh:setVertex(index, ...)` | Задаёт вершину. |
| `mesh:setVertexMap(...)` | Задаёт карту вершин. |
| `mesh:setVertices(vertices, startvertex, count)` | Задаёт вершины. |
| `mesh:type()` | Возвращает имя типа объекта. |
| `mesh:typeOf(name)` | Возвращает `true`, когда объект имеет заданное имя типа или происходит от него. |

## Quad

| Функция | Описание |
| --- | --- |
| `quad:getTextureDimensions()` | Возвращает размеры текстуры. |
| `quad:getViewport()` | Возвращает viewport. |
| `quad:release()` | Освобождает нативные ресурсы объекта сейчас, не дожидаясь сборки мусора. |
| `quad:setViewport(x, y, w, h, sw, sh)` | Задаёт viewport. |
| `quad:type()` | Возвращает имя типа объекта. |
| `quad:typeOf(name)` | Возвращает `true`, когда объект имеет заданное имя типа или происходит от него. |

## Shader

| Функция | Описание |
| --- | --- |
| `shader:getExternVariable(name)` | Возвращает внешнюю переменную. |
| `shader:getWarnings()` | Возвращает предупреждения. |
| `shader:hasUniform(name)` | Возвращает boolean: есть ли uniform. |
| `shader:release()` | Освобождает нативные ресурсы объекта сейчас, не дожидаясь сборки мусора. |
| `shader:send(name, ...)` | Отправляет значение. |
| `shader:sendColor(name, ...)` | Отправляет цветовой uniform, преобразуя при необходимости. |
| `shader:type()` | Возвращает имя типа объекта. |
| `shader:typeOf(name)` | Возвращает `true`, когда объект имеет заданное имя типа или происходит от него. |

## SpriteBatch

| Функция | Описание |
| --- | --- |
| `spriteBatch:add(...)` | Добавляет запись. |
| `spriteBatch:clear()` | Удаляет всё содержимое. |
| `spriteBatch:flush()` | Отправляет буферизованные данные сейчас. |
| `spriteBatch:getCount()` | Возвращает количество. |
| `spriteBatch:getTexture()` | Возвращает текстуру. |
| `spriteBatch:release()` | Освобождает нативные ресурсы объекта сейчас, не дожидаясь сборки мусора. |
| `spriteBatch:set(id, ...)` | Задаёт значение. |
| `spriteBatch:setColor(r, g, b, a)` | Задаёт цвет. |
| `spriteBatch:setTexture(texture)` | Задаёт текстуру. |
| `spriteBatch:type()` | Возвращает имя типа объекта. |
| `spriteBatch:typeOf(name)` | Возвращает `true`, когда объект имеет заданное имя типа или происходит от него. |

## Text

| Функция | Описание |
| --- | --- |
| `text:add(text, x, y, angle, sx, sy, ox, oy, kx, ky)` | Добавляет запись. |
| `text:addf(text, limit, align, x, y, angle, sx, sy, ox, oy, kx, ky)` | Добавляет форматированный текст: с переносом по `limit` и выравниванием `align`. |
| `text:clear()` | Удаляет всё содержимое. |
| `text:getDimensions()` | Возвращает размеры. |
| `text:getFont()` | Возвращает шрифт. |
| `text:getHeight()` | Возвращает высоту. |
| `text:getWidth()` | Возвращает ширину. |
| `text:release()` | Освобождает нативные ресурсы объекта сейчас, не дожидаясь сборки мусора. |
| `text:set(text)` | Задаёт значение. |
| `text:setFont(font)` | Задаёт шрифт. |
| `text:setf(text, limit, align)` | Заменяет текст форматированным: с переносом по `limit` и выравниванием `align`. |
| `text:type()` | Возвращает имя типа объекта. |
| `text:typeOf(name)` | Возвращает `true`, когда объект имеет заданное имя типа или происходит от него. |

## Texture

| Функция | Описание |
| --- | --- |
| `texture:generateMipmaps()` | Строит цепочку mip-уровней текстуры. |
| `texture:getDPIScale()` | Возвращает dpiscale. |
| `texture:getDepthSampleMode()` | Возвращает режим сэмплирования глубины. |
| `texture:getDimensions()` | Возвращает размеры. |
| `texture:getFilter()` | Возвращает фильтр. |
| `texture:getFormat()` | Возвращает формат. |
| `texture:getHeight()` | Возвращает высоту. |
| `texture:getMSAA()` | Возвращает msaa. |
| `texture:getMipmapCount()` | Возвращает число mip-уровней. |
| `texture:getMipmapFilter()` | Возвращает фильтр mip-уровней. |
| `texture:getPixelDimensions()` | Возвращает размеры в пикселях. |
| `texture:getPixelHeight()` | Возвращает высоту в пикселях. |
| `texture:getPixelWidth()` | Возвращает ширину в пикселях. |
| `texture:getTextureType()` | Возвращает тип текстуры. |
| `texture:getWidth()` | Возвращает ширину. |
| `texture:getWrap()` | Возвращает wrap. |
| `texture:isCanvasType()` | Возвращает boolean: канвас ли. |
| `texture:isReadable()` | Возвращает boolean: читаема ли. |
| `texture:newImageData(slice, mip, x, y, w, h)` | Читает канвас в ImageData (без переворота строк: строки канваса уже идут сверху вниз). |
| `texture:release()` | Освобождает нативные ресурсы объекта сейчас, не дожидаясь сборки мусора. |
| `texture:replacePixels(data, slice, mip, x, y)` | Заменяет пиксели текстуры данными изображения. |
| `texture:replaceRaw(pointer, width, height, x, y)` | Загружает плотно упакованные пиксели собственного формата Image прямо из памяти (указатель), например декодированные кадры видео; `replacePixels` — версия для ImageData. |
| `texture:setDepthSampleMode(mode)` | Задаёт режим сэмплирования глубины. |
| `texture:setFilter(min, mag, anisotropy)` | Задаёт фильтр. |
| `texture:setMipmapFilter(mode)` | Задаёт фильтр mip-уровней. |
| `texture:setWrap(s, t)` | Задаёт wrap. |
| `texture:type()` | Возвращает имя типа объекта. |
| `texture:typeOf(name)` | Возвращает `true`, когда объект имеет заданное имя типа или происходит от него. |
