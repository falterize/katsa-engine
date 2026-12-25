# Share your game

A project is a folder. To give it to someone you pack it into one file.

**You will learn**

- how to bundle the engine into the project,
- how to pack it into a `.katsa` archive and run that,
- what a program for Windows or Android needs besides.

## Bundle the engine

The project you made opens with the engine checkout next to it. To pack a game that runs without the checkout, create a *bundled* project, which carries the engine, and copy your scene over it:

```text
python tools/project/createProject.py ../coin-run-bundle --name coin-run --bundle-engine
```

Copy the folder `scenes/start` of `coin-run` over `scenes/start` of `coin-run-bundle`. From now on you can work in the bundled folder; it opens with the engine checkout like before (`luajit tools/dev/katsa.lua ../coin-run-bundle`).

## Pack

Inside the bundled project:

```text
python tools/build/packageProject.py --output dist
```

The result is `dist/Katsa-<version>.katsa`, a ZIP archive with the engine, the project and its assets. Run it with the engine:

```text
luajit tools/dev/katsa.lua dist/Katsa-v109.4.katsa
```

or with a `katsa` runtime program: `katsa dist/Katsa-v109.4.katsa`.

## One program

`--host` fuses the archive to a host executable, giving one program that starts by double-click, and `--platform windows` also writes the platform files (for Windows an `.ico`). The program's name, company, version and icon come from the `app` table of your `conf.lua`. The host itself is built per platform; the steps for Windows, Linux, macOS and Android are in [Running and building Katsa](../../platforms/01-running-and-packaging.md).

!!! info "Real hardware"
    The `.katsa` archive was packed and started here. The Windows `.exe`, macOS app and Android package depend on their own toolchains and were not run in this tutorial's check; try them on the target system. On a phone the starter shows its touch controls by itself.

## Where to go next

- The **manual** explains each part in depth: [Scenes](../../core-concepts/01-scenes.md), [Input actions](../../input/01-actions.md), [Characters](../../physics/05-characters.md).
- The **class reference** lists every property: start with [Mesh3D](../../classes/nodes/Mesh3D.md), [Body3D](../../classes/nodes/Body3D.md) and [Camera3D](../../classes/nodes/Camera3D.md).
- Look at the example collection (`katsa-engine-examples`): each scene is a small lab for one area.

Congratulations: you made a game.
