"""Builds docs/images/showcase.gif (README, GitHub) and showcase.mp4 (the site: smooth, 20 fps) from the frames of the `showcase` example scene.

Capture the frames first (the scene advances exactly 1/20 s per frame, and its loop is 10 s):

    KATSA_CLEAN=1 KATSA_LOOP_FPS=20 KATSA_SHOT=tmp/showcase KATSA_SCENE=showcase KATSA_FRAMES=330 \
        xvfb-run -a luajit tools/dev/katsa.lua ../katsa-engine-examples --test-v108.4.shadow

Then run: python tools/docs/buildShowcaseGif.py <frames folder>. The first 120 frames are warm-up
(the particles reach a steady state); the next 200 are exactly one camera turn, so the GIF loops.
"""
import os
import shutil
import subprocess
import sys
import tempfile

WARMUP, LENGTH, FPS, WIDTH = 120, 200, 20, 640
GIF_FPS = 10
OUTPUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'docs', 'images', 'showcase.gif')


def main(argv):
    if not argv:
        print(__doc__)
        return 1
    frames = sorted(name for name in os.listdir(argv[0]) if name.endswith('.png'))
    if len(frames) < WARMUP + LENGTH:
        print('need %d frames, found %d' % (WARMUP + LENGTH, len(frames)))
        return 1
    with tempfile.TemporaryDirectory() as work:
        for index, name in enumerate(frames[WARMUP:WARMUP + LENGTH]):
            shutil.copy(os.path.join(argv[0], name), os.path.join(work, 'f%04d.png' % index))
        filters = 'fps=%d,scale=%d:-1:flags=lanczos' % (GIF_FPS, WIDTH)
        palette = os.path.join(work, 'palette.png')
        source = ['-framerate', str(FPS), '-i', os.path.join(work, 'f%04d.png')]
        subprocess.check_call(['ffmpeg', '-y', '-v', 'error'] + source
                              + ['-vf', filters + ',palettegen=max_colors=96:stats_mode=full', palette])
        subprocess.check_call(['ffmpeg', '-y', '-v', 'error'] + source + ['-i', palette, '-lavfi',
                              filters + '[x];[x][1:v]paletteuse=dither=none',
                              '-loop', '0', os.path.abspath(OUTPUT)])
        video = os.path.abspath(OUTPUT)[:-4] + '.mp4'
        subprocess.check_call(['ffmpeg', '-y', '-v', 'error'] + source + [
            '-c:v', 'libx264', '-crf', '24', '-preset', 'slow', '-pix_fmt', 'yuv420p',
            '-vf', 'scale=1280:720:flags=lanczos', '-movflags', '+faststart', video])
    for path in (OUTPUT, video):
        print('wrote %s (%d KB)' % (os.path.relpath(path), os.path.getsize(path) // 1024))
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
