#!/usr/bin/env bash
# Off-camera: refresh deliverables + link/copy Studio uploads into ~/Downloads
# Usage: prepare-studio-upload.sh <take-number> [task-recorder-recording-id]
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TAKE="${1:-6}"
REC_ID="${2:-}"
DEST="$HOME/Downloads/yn5e21d0-take${TAKE}-STUDIO-UPLOAD"
TR_ROOT="$HOME/Library/Application Support/TaskRecorder/recordings"

cd "$ROOT"
if [[ "${AFTER_RECORDING:-}" == "1" ]]; then
  "$ROOT/scripts/copy-deliverable-finals.sh"
else
  echo "Tip: AFTER_RECORDING=1 $0 $TAKE <id> copies live repo into final output * after you record."
fi
(cd deliverables && zip -qr "$ROOT/Deliverables.zip" input\ 1.yml input\ 2.js input\ 3.js input\ 4.js \
  final\ output\ 1.yml final\ output\ 2.js final\ output\ 3.js final\ output\ 4.js final\ output\ 5.js)

mkdir -p "$DEST"
cp -f "$ROOT/Deliverables.zip" "$DEST/Deliverables-yn5e21d0-take${TAKE}.zip"
cp -f "$ROOT/Deliverables.zip" "$HOME/Downloads/Deliverables-yn5e21d0-take${TAKE}.zip"

if [[ -z "$REC_ID" ]]; then
  echo "Deliverables copied. Pass recording id to also stage MP4/TaskRecorder zip:"
  echo "  $0 $TAKE <recording_id>"
  echo "Ready: $DEST"
  ls -lah "$DEST"
  exit 0
fi

MP4="$TR_ROOT/recording_${REC_ID}/video.mp4"
ZIP="$TR_ROOT/recording_${REC_ID}.zip"
[[ -f "$MP4" ]] || { echo "Missing $MP4"; exit 1; }
[[ -f "$ZIP" ]] || { echo "Missing $ZIP — export from TaskRecorder first."; exit 1; }

echo "Copying MP4 to Downloads (may be large)..."
cp -f "$MP4" "$DEST/dawn-yn5e21d0-take${TAKE}-VIDEO.mp4"
cp -f "$MP4" "$HOME/Downloads/dawn-yn5e21d0-take${TAKE}.mp4"
ln -sfn "$ZIP" "$DEST/2-taskrecorder-recording_${REC_ID}.zip"

cat > "$DEST/00-READ-ME-FIRST.txt" <<EOF
yn5e21d0 — take ${TAKE} — upload these in Studio Step 8
================================================

1. Screen recording (MP4)
   File: dawn-yn5e21d0-take${TAKE}-VIDEO.mp4
   Also: ~/Downloads/dawn-yn5e21d0-take${TAKE}.mp4

2. TaskRecorder zip
   File: 2-taskrecorder-recording_${REC_ID}.zip

3. Deliverables.zip
   File: Deliverables-yn5e21d0-take${TAKE}.zip

4. Metadata.rtf
   Upload AFTER the TaskRecorder zip; check Request matches Goal.

Verify MP4 before upload:
  ffmpeg -i "<path>/video.mp4" -f null -

Re-run: $ROOT/scripts/prepare-studio-upload.sh ${TAKE} ${REC_ID}
EOF

echo "Ready: $DEST"
ls -lah "$DEST"