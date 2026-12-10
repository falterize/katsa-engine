#!/usr/bin/env bash
# Builds ffmpeg_merged.dll for Windows x64: FFmpeg + dav1d statically merged into ONE DLL that
# exports only the functions source/plugins/media/ffmpeg/binding/libav.lua declares (exports.py).
#
# Needs a Linux (or WSL) shell with: mingw-w64, nasm, meson, ninja, make, curl, xz, python3.
#   source/plugins/media/ffmpeg/build/build.sh <output-dir> [patented]
#
# By default only royalty-free decoders are built (VP8, VP9, AV1 via dav1d, Theora; Vorbis, Opus,
# FLAC, MP3). `patented` adds H.264, H.265, MPEG-4, MPEG-2 and AAC. The result is LGPL: keep
# COPYING.LGPLv2.1 next to the DLL and point users at the FFmpeg and dav1d sources below.
set -euo pipefail

FFMPEG_VERSION="${FFMPEG_VERSION:-8.0}"
DAV1D_VERSION="${DAV1D_VERSION:-1.5.1}"
HERE="$(cd "$(dirname "$0")" && pwd)"
OUT="$(mkdir -p "${1:?output directory}" && cd "$1" && pwd)"
PATENTED="${2:-}"
CROSS=x86_64-w64-mingw32
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
cd "$WORK"

echo "== sources: FFmpeg $FFMPEG_VERSION, dav1d $DAV1D_VERSION"
curl -fsSL "https://ffmpeg.org/releases/ffmpeg-$FFMPEG_VERSION.tar.xz" | tar xJ
mv "ffmpeg-$FFMPEG_VERSION" ffmpeg
curl -fsSL "https://code.videolan.org/videolan/dav1d/-/archive/$DAV1D_VERSION/dav1d-$DAV1D_VERSION.tar.gz" | tar xz
mv "dav1d-$DAV1D_VERSION" dav1d

echo "== dav1d (BSD, the AV1 decoder)"
cat > cross.txt <<EOF
[binaries]
c = '$CROSS-gcc'
cpp = '$CROSS-g++'
ar = '$CROSS-ar'
strip = '$CROSS-strip'
windres = '$CROSS-windres'
pkg-config = 'pkg-config'
[host_machine]
system = 'windows'
cpu_family = 'x86_64'
cpu = 'x86_64'
endian = 'little'
EOF
meson setup dav1d/build dav1d --cross-file cross.txt --default-library=static \
    --buildtype=release -Denable_tools=false -Denable_tests=false \
    --prefix="$WORK/deps" --libdir=lib
ninja -C dav1d/build install

echo "== FFmpeg"
decoders=vp8,vp9,theora,libdav1d,mp3,mp3float,vorbis,opus,flac,pcm_s16le,pcm_s24le,pcm_f32le
parsers=vp8,vp9,av1,mpegaudio,vorbis,opus,flac
if [ -n "$PATENTED" ]; then
    decoders="$decoders,h264,hevc,mpeg4,mpeg2video,aac"
    parsers="$parsers,h264,hevc,aac,mpeg4video"
fi
(
    cd ffmpeg
    PKG_CONFIG_PATH="$WORK/deps/lib/pkgconfig" ./configure --arch=x86_64 --target-os=mingw32 \
        --cross-prefix="$CROSS-" --pkg-config=pkg-config --pkg-config-flags=--static \
        --prefix="$WORK/ffout" --enable-static --disable-shared \
        --disable-programs --disable-doc --disable-network --disable-everything \
        --disable-avfilter --disable-avdevice \
        --disable-iconv --disable-zlib --disable-bzlib --disable-lzma --disable-schannel \
        --enable-libdav1d --enable-protocol=file \
        --enable-demuxer=mov,matroska,avi,ogg,mp3,wav,flac,aac,mpegts,flv \
        --enable-parser="$parsers" --enable-decoder="$decoders" \
        --extra-ldflags=-static-libgcc
    make -j"$(nproc)"
    make install
)

echo "== ffmpeg_merged.dll"
python3 "$HERE/exports.py" > ffmpeg_merged.def
"$CROSS-gcc" -shared -o "$OUT/ffmpeg_merged.dll" ffmpeg_merged.def \
    ffout/lib/libavformat.a ffout/lib/libavcodec.a ffout/lib/libswscale.a \
    ffout/lib/libswresample.a ffout/lib/libavutil.a deps/lib/libdav1d.a \
    -Wl,--gc-sections -static-libgcc -lbcrypt -lole32 -luser32 -lws2_32 -lm
"$CROSS-strip" --strip-unneeded "$OUT/ffmpeg_merged.dll"
cp ffmpeg/COPYING.LGPLv2.1 "$OUT/"

echo "== verify"
"$CROSS-objdump" -p "$OUT/ffmpeg_merged.dll" > dump.txt
for symbol in $(sed -n 's/^    //p' ffmpeg_merged.def); do
    grep -qw "$symbol" dump.txt || { echo "missing export $symbol"; exit 1; }
done
# Components are listed in tables, so check the static libraries they were linked from: the free
# ones must be there, the patent-encumbered ones only when asked for.
for object in ff_vp8_decoder ff_vp9_decoder ff_theora_decoder ff_libdav1d_decoder \
    ff_vorbis_decoder ff_opus_decoder ff_matroska_demuxer ff_mov_demuxer; do
    nm ffout/lib/libavcodec.a ffout/lib/libavformat.a | grep -q " [DR] $object$" \
        || { echo "component missing: $object"; exit 1; }
done
if nm ffout/lib/libavcodec.a | grep -q ' [DR] ff_h264_decoder$'; then
    [ -n "$PATENTED" ] || { echo 'H.264 present in the free build'; exit 1; }
elif [ -n "$PATENTED" ]; then
    echo 'H.264 missing in the patented build'; exit 1
fi
if grep 'DLL Name' dump.txt | grep -viE 'KERNEL32|msvcrt|USER32|bcrypt|ole32|WS2_32|api-ms-win'; then
    echo 'unexpected dependency'; exit 1
fi
ls -l "$OUT/ffmpeg_merged.dll"
