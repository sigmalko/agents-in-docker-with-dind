#!/usr/bin/env bash
# Run inside the image as agent; checks code exploration and media tools.
# The smoke test pipes this script to bash, so tools that may read stdin get
# </dev/null to keep them from consuming the rest of the script.
set -Eeuo pipefail
test_dir=$(mktemp -d)
trap 'rm -rf "$test_dir"' EXIT
cd "$test_dir"
test "$(id -un)" = agent

# Universal Ctags indexes a definition by name.
printf 'public class OrderService {\n    void place() {}\n}\n' > OrderService.java
ctags --version | grep -F 'Universal Ctags'
ctags -R --languages=Java --fields=+n -f tags .
grep -P '^OrderService\tOrderService\.java\t' tags

# mikefarah/yq (Go) rather than the Python jq wrapper.
yq --version </dev/null | grep -F 'mikefarah'
printf 'services:\n  redis:\n    image: redis\n  web:\n    image: nginx\n' > compose.yaml
[ "$(yq '.services | keys | join(",")' compose.yaml </dev/null)" = redis,web ]

# PyYAML is importable by the default interpreter without installation.
python3 -I -c 'import yaml; assert yaml.safe_load("a: [1, 2]") == {"a": [1, 2]}'

# FFmpeg encodes and probes a short generated audio clip.
ffmpeg -nostdin -hide_banner -loglevel error -f lavfi -i sine=frequency=440:duration=1 -c:a libmp3lame tone.mp3
[ "$(ffprobe -v error -show_entries stream=codec_name -of default=nw=1:nk=1 tone.mp3 </dev/null)" = mp3 ]
