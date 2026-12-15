# Руководство по Katsa

Новое руководство по Katsa, написанное с нуля. Оно пишется по этапам и лежит рядом со старыми гайдами,
пока не будет готово; потом заменит их.

## Как оно устроено

1. **Введение**: что такое Katsa и что она умеет.
2. **Первые шаги**: установка, структура проекта, затем два урока: *Ваша первая 3D-игра* и
   *Ваша первая 2D-игра*. В конце урока у вас есть игра, которую вы сделали и запустили.
3. **Основные понятия**: сцены, узлы, миры, сигналы, сервисы, сохранения.
4. **Ввод, интерфейс, 2D, 3D, физика, звук, эффекты, сеть**: раздел на область, на странице одна идея
   с примером, который можно вставить.
5. **Плагины и инструменты, платформы и экспорт, устройство движка**.
6. **Справочник классов**: страница на каждый класс узла и модуль API, как справочник классов Godot.

## Что есть сейчас

Этапы 1–7 написаны: **Введение**, **Первые шаги**, уроки
[Ваша первая 3D-игра](tutorials/first-3d-game/01-create-the-project.md) (девять страниц) и
[Ваша первая 2D-игра](tutorials/first-2d-game/01-the-2d-world.md) (шесть страниц; тесты запускают каждый шаг),
а также четырнадцать страниц **Основных понятий**: от [Сцен](core-concepts/01-scenes.md) до
[Ошибок и отладки](core-concepts/14-errors-and-debugging.md). Разделы **Ввод** (4 страницы), **Пользовательский интерфейс** (12) и **2D** (6) тоже готовы ([Действия](input/01-actions.md), [Раскладка](user-interface/01-layout.md), [Camera2D](2d/01-camera-2d.md)). Разделы **3D** (15 страниц, начиная с [Camera3D](3d/01-camera-3d.md)), **Физика** (6, начиная с [Тел и коллайдеров](physics/01-bodies-and-colliders.md)), **Звук** (3) и **Эффекты** (3) тоже готовы. Затем **Сеть** (4, начиная с [Сервера и клиента](networking/01-server-and-client.md)), **Плагины и инструменты** (7, начиная с [Плагинов](plugins-and-tools/01-plugins.md)), **Платформы и экспорт** (4, начиная с [Запуска и упаковки](platforms/01-running-and-packaging.md)) и **Устройство движка** (3, начиная с [Архитектуры](internals/01-architecture.md)). **Справочник классов** — по странице на каждый класс узла ([Frame](classes/nodes/Frame.md), [Body3D](classes/nodes/Body3D.md)) и на каждый модуль API ([katsa.timer](classes/api/katsa.timer.md)).

Страницы справочника классов генерируются из движка, а описания пишутся вручную. Девять страниц
готовы: [Mesh3D](classes/nodes/Mesh3D.md), [Body3D](classes/nodes/Body3D.md),
[Camera3D](classes/nodes/Camera3D.md), [Body2D](classes/nodes/Body2D.md), [Collider2D](classes/nodes/Collider2D.md),
[Camera2D](classes/nodes/Camera2D.md), [ParticleEmitter2D](classes/nodes/ParticleEmitter2D.md),
[Label](classes/nodes/Label.md) и [Frame](classes/nodes/Frame.md). План и этапы лежат в
[docs/inventory/docsPlan.md](https://github.com/falterize/katsa-engine/blob/main/docs/inventory/docsPlan.md).

Пока новое руководство не закончено, пользуйтесь вкладками **Getting started** и **Engine guides**.
