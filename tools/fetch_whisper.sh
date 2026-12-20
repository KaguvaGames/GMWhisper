#!/bin/bash
# Downloads the pinned whisper.cpp (with its ggml) into the extension's third_party folder and keeps only what GMWhisper builds.
#     bash tools/fetch_whisper.sh            (Git Bash, macOS, Linux; needs curl, tar, sed)
# Nothing it downloads is committed: third_party/CMakeLists.txt says so when it is missing.
set -euf
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TP="$ROOT/source/GMWhisper_gml/extensions/GMWhisper/source/third_party"
VERSION=1.9.6
SHA=7ab15dc88022d2425ad94dcffd8abbf1b6d7018089b4e48d6b40780738e0b445
W="$TP/whisper"
[ -f "$W/.ref" ] && [ "$(cat "$W/.ref")" = "$VERSION+3" ] && { echo "whisper.cpp $VERSION: already there"; exit 0; }
rm -rf "$W" "$TP/dl"; mkdir -p "$W" "$TP/dl"
T="${WHISPER_TGZ:-}"     # a copy that was downloaded before
[ -n "$T" ] || { T="$TP/dl/whisper.tgz"; curl -sSfL --retry 3 -o "$T" "https://codeload.github.com/ggml-org/whisper.cpp/tar.gz/refs/tags/v$VERSION"; }
if command -v sha256sum > /dev/null; then S=$(sha256sum < "$T"); else S=$(shasum -a 256 < "$T"); fi
[ "${S%% *}" = $SHA ] || { echo "the download is not the expected file: ${S%% *}"; exit 1; }
# the other backends are most of the files: not unpacked at all
NO=""; for b in blas cann cuda et hexagon hip musa opencl openvino rpc sycl virtgpu vulkan webgpu zdnn zendnn; do NO="$NO --exclude=*/ggml/src/ggml-$b/*"; done
tar xzf "$T" -C "$TP/dl" $NO "whisper.cpp-$VERSION/LICENSE" "whisper.cpp-$VERSION/include" "whisper.cpp-$VERSION/src" "whisper.cpp-$VERSION/ggml"
set +f; mv "$TP/dl/whisper.cpp-$VERSION"/* "$W/"; rm -rf "$TP/dl"
cd "$W"
find src -mindepth 1 -maxdepth 1 ! -name "whisper*" -exec rm -rf {} +
( cd ggml/src && for d in */; do case "$d" in ggml-cpu/|ggml-metal/) ;; *) rm -rf "$d";; esac; done )
echo "$VERSION+3" > .ref
echo "whisper.cpp $VERSION: $(du -sh . | cut -f1)"
