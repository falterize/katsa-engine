#!/usr/bin/env bash
# Builds ffmpeg_merged.dll for Windows x64: FFmpeg + dav1d + libvpx + Opus statically merged into
# ONE DLL that exports only the functions source/plugins/media/ffmpeg/binding/libav.lua declares
# (exports.py).
#
# Needs a Linux (or WSL) shell with: mingw-w64, nasm, meson, ninja, make, curl, xz, python3.
#   source/plugins/media/ffmpeg/build/build.sh <output-dir> [patented]
#
# By default only royalty-free codecs are built: decoders for VP8, VP9, AV1 via dav1d, Theora;
# Vorbis, Opus, FLAC, MP3, and for recording (scene:record) the VP9 encoder (libvpx) and the Opus
# encoder (libopus) with the WebM, Matroska and MP4 muxers. `patented` adds the H.264, H.265,
# MPEG-4, MPEG-2 and AAC decoders and FFmpeg's own AAC encoder. The result is LGPL: keep
# COPYING.LGPLv2.1 next to the DLL and point users at the sources below (libvpx, Opus and dav1d
# are BSD).
set -euo pipefail

FFMPEG_VERSION="${FFMPEG_VERSION:-8.0}"
DAV1D_VERSION="${DAV1D_VERSION:-1.5.1}"
VPX_VERSION="${VPX_VERSION:-1.15.0}"
OPUS_VERSION="${OPUS_VERSION:-1.5.2}"
HERE="$(cd "$(dirname "$0")" && pwd)"
OUT="$(mkdir -p "${1:?output directory}" && cd "$1" && pwd)"
PATENTED="${2:-}"
CROSS=x86_64-w64-mingw32
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
cd "$WORK"

echo "== sources: FFmpeg $FFMPEG_VERSION, dav1d $DAV1D_VERSION, libvpx $VPX_VERSION, Opus $OPUS_VERSION"
curl -fsSL "https://ffmpeg.org/releases/ffmpeg-$FFMPEG_VERSION.tar.xz" | tar xJ
mv "ffmpeg-$FFMPEG_VERSION" ffmpeg
curl -fsSL "https://code.videolan.org/videolan/dav1d/-/archive/$DAV1D_VERSION/dav1d-$DAV1D_VERSION.tar.gz" | tar xz
mv "dav1d-$DAV1D_VERSION" dav1d
curl -fsSL "https://github.com/webmproject/libvpx/archive/refs/tags/v$VPX_VERSION.tar.gz" | tar xz
mv "libvpx-$VPX_VERSION" libvpx
curl -fsSL "https://github.com/xiph/opus/releases/download/v$OPUS_VERSION/opus-$OPUS_VERSION.tar.gz" | tar xz
mv "opus-$OPUS_VERSION" opus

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

echo "== libvpx (BSD, the VP9 encoder; FFmpeg decodes VP8/VP9 itself)"
(
    cd libvpx
    CROSS="$CROSS-" ./configure --target=x86_64-win64-gcc --prefix="$WORK/deps" \
        --enable-static --disable-shared --disable-examples --disable-tools --disable-docs \
        --disable-unit-tests --disable-vp8 --disable-vp9-decoder --enable-vp9-encoder \
        --enable-runtime-cpu-detect --enable-pic
    make -j"$(nproc)"
    make install
)

echo "== Opus (BSD, the Opus encoder)"
meson setup opus/build opus --cross-file cross.txt --default-library=static \
    --buildtype=release -Dtests=disabled -Ddocs=disabled -Dextra-programs=disabled \
    --prefix="$WORK/deps" --libdir=lib
ninja -C opus/build install

echo "== FFmpeg"
decoders=vp8,vp9,theora,libdav1d,mp3,mp3float,vorbis,opus,flac,pcm_s16le,pcm_s24le,pcm_f32le
parsers=vp8,vp9,av1,mpegaudio,vorbis,opus,flac
encoders=libvpx_vp9,libopus
if [ -n "$PATENTED" ]; then
    decoders="$decoders,h264,hevc,mpeg4,mpeg2video,aac"
    parsers="$parsers,h264,hevc,aac,mpeg4video"
    encoders="$encoders,aac"
fi
(
    cd ffmpeg
    PKG_CONFIG_PATH="$WORK/deps/lib/pkgconfig" ./configure --arch=x86_64 --target-os=mingw32 \
        --cross-prefix="$CROSS-" --pkg-config=pkg-config --pkg-config-flags=--static \
        --prefix="$WORK/ffout" --enable-static --disable-shared \
        --disable-programs --disable-doc --disable-network --disable-everything \
        --disable-avfilter --disable-avdevice \
        --disable-iconv --disable-zlib --disable-bzlib --disable-lzma --disable-schannel \
        --enable-libdav1d --enable-libvpx --enable-libopus --enable-protocol=file \
        --enable-demuxer=mov,matroska,avi,ogg,mp3,wav,flac,aac,mpegts,flv \
        --enable-parser="$parsers" --enable-decoder="$decoders" --enable-encoder="$encoders" \
        --enable-muxer=webm,matroska,mp4,mov \
        --extra-ldflags=-static-libgcc
    make -j"$(nproc)"
    make install
)

echo "== ffmpeg_merged.dll"
python3 "$HERE/exports.py" > ffmpeg_merged.def
"$CROSS-gcc" -shared -o "$OUT/ffmpeg_merged.dll" ffmpeg_merged.def \
    ffout/lib/libavformat.a ffout/lib/libavcodec.a ffout/lib/libswscale.a \
    ffout/lib/libswresample.a ffout/lib/libavutil.a deps/lib/libdav1d.a deps/lib/libvpx.a \
    deps/lib/libopus.a \
    -Wl,--gc-sections -static-libgcc -l:libwinpthread.a -lbcrypt -lole32 -luser32 -lws2_32 -lm
"$CROSS-strip" --strip-unneeded "$OUT/ffmpeg_merged.dll"
cp ffmpeg/COPYING.LGPLv2.1 "$OUT/"

echo "== verify"
"$CROSS-objdump" -p "$OUT/ffmpeg_merged.dll" > dump.txt
for symbol in $(sed -n 's/^    //p' ffmpeg_merged.def); do
    grep -qw "$symbol" dump.txt || { echo "missing export $symbol"; exit 1; }
done
# Components are listed in tables, so check the static libraries they were linked from: the free
# ones must be there, the patent-encumbered ones only when asked for. The symbols go through a file:
# `nm | grep -q` fails under pipefail when grep stops reading early.
nm ffout/lib/libavcodec.a ffout/lib/libavformat.a > symbols.txt
for object in ff_vp8_decoder ff_vp9_decoder ff_theora_decoder ff_libdav1d_decoder \
    ff_vorbis_decoder ff_opus_decoder ff_matroska_demuxer ff_mov_demuxer \
    ff_libvpx_vp9_encoder ff_libopus_encoder ff_webm_muxer ff_matroska_muxer ff_mp4_muxer; do
    grep -q " [DR] $object$" symbols.txt \
        || { echo "component missing: $object"; exit 1; }
done
if grep -q ' [DR] ff_h264_decoder$' symbols.txt; then
    [ -n "$PATENTED" ] || { echo 'H.264 present in the free build'; exit 1; }
elif [ -n "$PATENTED" ]; then
    echo 'H.264 missing in the patented build'; exit 1
fi
if grep 'DLL Name' dump.txt | grep -viE 'KERNEL32|msvcrt|USER32|bcrypt|ole32|WS2_32|api-ms-win'; then
    echo 'unexpected dependency'; exit 1
fi
ls -l "$OUT/ffmpeg_merged.dll"
