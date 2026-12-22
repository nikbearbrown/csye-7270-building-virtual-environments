#!/usr/bin/env bash
# encode_take.sh <take>: the PNG sequence + Movie Maker WAV -> reel/capture/<take>.mp4 (libx264 CRF 16, yuv420p, AAC 160k),
# and copies the take's logs into reel/capture/.
W=<film-work>/a10
R=$W/reel/claude-liam-walker-survival-shooting-a10-walkthrough
t=$1
ffmpeg -v error -y -framerate 30 -i $W/captures/$t/frame%08d.png -i $W/captures/$t/frame.wav -map 0:v -map 1:a \
  -c:v libx264 -preset slow -crf 16 -pix_fmt yuv420p -threads ${THREADS:-6} -c:a aac -b:a 160k -shortest $R/capture/$t.mp4
cp $W/logs/$t/capture-$t-inputs.jsonl $R/capture/$t-inputs.jsonl
cp $W/logs/$t/capture-$t.tsv $R/capture/$t.tsv
cp $W/logs/$t/godot.txt $R/capture/$t-godot.txt
echo "$t encoded $(ls -l $R/capture/$t.mp4 | awk '{print $5}')"
