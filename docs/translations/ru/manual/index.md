# Руководство по Katsa

Руководство по Katsa в стиле документации Godot: сначала уроки, затем по разделу на каждую область, затем
справочник классов. Каждая страница есть на английском и русском.

## Как оно устроено

1. **Введение**: что такое Katsa, что она умеет и чего пока не умеет ([ограничения](introduction/limitations.md)).
2. **Первые шаги**: установка, структура проекта, затем два урока:
   [Ваша первая 3D-игра](tutorials/first-3d-game/01-create-the-project.md) (девять страниц) и
   [Ваша первая 2D-игра](tutorials/first-2d-game/01-the-2d-world.md) (шесть страниц). В конце урока у вас есть
   игра, которую вы сделали и запустили.
3. **Основные понятия**: сцены, узлы, миры, сигналы, сервисы, сохранения, от
   [Сцен](core-concepts/01-scenes.md) до [Ошибок и отладки](core-concepts/14-errors-and-debugging.md).
4. **Раздел на область**: [Ввод](input/01-actions.md), [Пользовательский интерфейс](user-interface/01-layout.md),
   [2D](2d/01-camera-2d.md), [3D](3d/01-camera-3d.md), [Физика](physics/01-bodies-and-colliders.md),
   [Звук](audio/01-sounds.md), [Эффекты](effects/01-particles.md) и
   [Сеть](networking/01-server-and-client.md). На странице одна идея с примером, который можно вставить.
5. **Плагины и инструменты** ([Плагины](plugins-and-tools/01-plugins.md)), **Платформы и экспорт**
   ([Запуск и упаковка](platforms/01-running-and-packaging.md)) и **Устройство движка**
   ([Архитектура](internals/01-architecture.md)).
6. **Справочник классов**: страница на каждый класс узла ([Frame](classes/nodes/Frame.md),
   [Body3D](classes/nodes/Body3D.md)) и на каждый модуль API ([katsa.timer](classes/api/katsa.timer.md)).

## О примерах

Блок кода, начинающийся с `-- example`, запускается тестами. Блок, начинающийся с `-- fragment`, только
компилируется: ему нужны модели, звук, плагин, сеть или реальное железо. Всё, что может подтвердить только
реальное железо (GPU, звук, Windows, Android), отмечено на странице.

Страницы справочника классов генерируются из движка, а описания пишутся вручную. Правила написания страниц —
в [docs/inventory/styleGuide.md](https://github.com/falterize/katsa-engine/blob/main/docs/inventory/styleGuide.md).
