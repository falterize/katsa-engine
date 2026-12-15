# Device benchmark

A small game that times what a phone is suspected to be slow at.

**You will learn**

- what the rows tell you,
- how to build and run it.

## What it measures

`tools/diagnostics/androidBench` is a standalone game (its own `main.lua`, no scenes). It prints a table on screen and in the log:

| Row | What it tells |
| --- | --- |
| Lua math cold and warm, Lua strings | CPU speed and JIT warm-up |
| shader compile, 4 programs | the driver's shader compiler cost, total and worst |
| window size x20000 and x2000 | the cost of the SDL call that the platform caches per frame |
| idle, 200 rects, 20 overdraws, 2000 rects, 120 text lines | FPS and CPU draw milliseconds with one load at a time: fill rate (overdraw) against draw submission against text |
| drag test | touch moves delivered per frame while a finger drags |

Tap the finished screen to run it again: the second run shows the warm numbers.

## Build

Run the **native** workflow with *bench* ticked and install `katsa-bench-apk` ("Katsa Bench", `org.katsa.bench`, which installs beside your game). Locally:

```text
python3 android/prepare.py --abis arm64-v8a --project tools/diagnostics/androidBench
```

then the Gradle build as in [Android](03-android.md). On a PC:

```text
python3 tools/build/packageKatsa.py --source . --project tools/diagnostics/androidBench --with-runtime --output bench.katsa
luajit tools/dev/katsa.lua bench.katsa
```

A PC run uses software GL: only the CPU rows mean anything there.

**Next:** [Performance](04-performance.md).
