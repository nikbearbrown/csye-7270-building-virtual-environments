#!/usr/bin/env bash
# A10 film captures (agent). Records the takes of capture_driver.gd with Godot's Movie Maker, windowed, on an ISOLATED
# copy of walker-magic-zhefan made with `git archive HEAD walker-magic-zhefan`, with APPDATA pointed at the scratch
# folder (so user:// is never Zhefan's real save folder), then encodes each take to a 3840x2160 MP4 in the reel's
# capture/ folder.
#   capture-src/capture.sh <isolated project dir> <work dir> [take ...]
# Movie Maker writes the root viewport, the game's logical 640x360 canvas (stretch mode "viewport", integer scale);
# the 4K file is that canvas scaled x6 with nearest-neighbour. The game's own audio (f.wav) is kept beside the frames.
set -euo pipefail
GODOT="/e/7270/godot/Godot_v4.7.2/Godot_v4.7.2-stable_win64_console.exe"
export APPDATA="E:/7270/scratch-appdata"
project="$1"; work="$2"; shift 2
takes=("$@"); [ ${#takes[@]} -eq 0 ] && takes=(session relaunch)
reel="$(cd "$(dirname "$0")/.." && pwd)"
mkdir -p "$reel/capture"
cp "$reel/capture-src/capture_driver.gd" "$project/capture_driver.gd"
"$GODOT" --headless --path "$project" --import > "$work/import.log" 2>&1
for t in "${takes[@]}"; do
	d="$work/$t"; rm -rf "$d"; mkdir -p "$d"
	win_d="$(cygpath -m "$d")"
	set +e
	"$GODOT" --path "$project" --script res://capture_driver.gd --write-movie "$win_d/f.png" --fixed-fps 60 \
		--resolution 3840x2160 --quit-after 20000 -- "$t" "$win_d" > "$d/godot.log" 2>&1
	code=$?
	set -e
	grep "^TAKE" "$d/godot.log" || true
	if [ $code -ne 0 ]; then echo "take $t failed (exit $code)"; exit 1; fi
	ffmpeg -v error -y -framerate 60 -i "$d/f%08d.png" -vf "scale=3840:2160:flags=neighbor" \
		-c:v libx264 -preset slow -crf 10 -pix_fmt yuv420p -r 60 "$reel/capture/$t.mp4"
	cp "$d/$t-inputs.jsonl" "$d/$t-ticks.jsonl" "$d/$t-marks.jsonl" "$reel/capture-src/"
	grep -E "^TAKE|^MARK" "$d/godot.log" > "$reel/capture-src/$t-result.txt"
	echo "$t: $(ls "$d"/f*.png | wc -l) frames -> capture/$t.mp4"
done
