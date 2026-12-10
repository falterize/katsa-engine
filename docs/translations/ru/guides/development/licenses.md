# Зависимости и лицензии

| Компонент | Лицензия/статус |
| --- | --- |
| Исходный код проекта, инструменты и шейдеры | MIT; см. LICENSE |
| rxi/json.lua | MIT; vendor/json/LICENSE, авторские права rxi 2020 |
| OimoPhysics 1.2.5, скомпилированный Lua и исходный код Haxe | MIT; vendor/oimoPhysics/LICENSE; зафиксированный коммит в UPSTREAM.md |
| Помощники стандартной библиотеки Haxe в сгенерированном Lua | MIT; vendor/oimoPhysics/Haxe-Standard-Library-LICENSE |
| Box2D 2.3.1, вендорен в vendor/box2d и встроен в katsa_box2d | лицензия zlib в vendor/box2d/LICENSE.txt; один локальный патч: сварка полигонов сравнивает квадраты расстояний (как Box2D 2.4), чтобы тонкие полигоны оставались корректными |
| ENet 1.3.18, вендорен в vendor/enet и встроен в katsa_net | MIT; vendor/enet/LICENSE.txt |
| Dear ImGui 1.93.0 и cimgui (docking), вендорены в source/plugins/tools/imgui/vendor/cimgui, скомпилированы в native/<os>-<arch>/ | MIT; LICENSE и imgui/LICENSE.txt там же; закрепления в UPSTREAM.md; локальных изменений нет |
| Blender, внешний инструмент конвертации | GPL; исполняемый файл не включён |
| Godot 4.7.1, внешний инструмент экспорта и справки по ассетам | MIT; исполняемый файл и проект Godot в движок не включены |

Парсер JSON — чистый Lua. OimoPhysics компилируется из Haxe 4.3.7 с оптимизацией анализатора, подстраивает свои часы под katsa.timer.getTime (локальный патч в vendor/oimoPhysics/init.lua) и экспортирует 87 классов бэкенда. Самому Oimo нативная библиотека не нужна; необязательный бэкенд Jolt использует поставляемые платформенные артефакты .so/.dll. Исполняемые файлы Haxe и Blender — внешние инструменты и в этом архиве не распространяются.

g3d использовался как концептуальный 3D-ориентир; он не включён и не требуется, его исходный код не копировался. Хеши аудита исходников и изображений из первоначальной миграции остаются в docs/sourceAudit.json.

Ресурсы примеров сцен (предоставленные изображения, содержимое Stare Shooter, сгенерированные коллайдеры, файлы WAV, OBJ и GLB) и их лицензии описаны в README [репозитория примеров](https://github.com/falterize/katsa-engine-examples#asset-notices). Здесь остаются только собственные фикстуры движка и шрифты, шейдеры и текстуры по умолчанию.

Апстримы: https://github.com/rxi/json.lua, https://github.com/saharan/OimoPhysics, https://haxe.org/foundation/open-source.html, https://www.blender.org/about/license/, https://creativecommons.org/publicdomain/zero/1.0/.
