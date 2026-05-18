#!/bin/bash

human_size() {
  local bytes=$1
  if [ "$bytes" -ge 1048576 ]; then
    echo "$(echo "scale=1; $bytes / 1048576" | bc)MB"
  elif [ "$bytes" -ge 1024 ]; then
    echo "$(echo "scale=1; $bytes / 1024" | bc)KB"
  else
    echo "${bytes}B"
  fi
}

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
INPUT_DIR="$SCRIPT_DIR/original-videos"
OUTPUT_DIR="$SCRIPT_DIR/compressed-videos"

echo "=== Video Compressor ==="
echo "Input:  $INPUT_DIR"
echo "Output: $OUTPUT_DIR"
echo ""

shopt -s nullglob
files=("$INPUT_DIR"/*.mp4)

if [ ${#files[@]} -eq 0 ]; then
  echo "No .mp4 files found in $INPUT_DIR"
  exit 0
fi

total=0
skipped=0
processed=0
failed=0

for input_file in "${files[@]}"; do
  filename="$(basename "$input_file")"
  output_file="$OUTPUT_DIR/$filename"

  if [ -f "$output_file" ]; then
    echo "[SKIP] $filename (already exists in compressed-videos/)"
    ((skipped++))
    continue
  fi

  echo "[COMPRESSING] $filename"

  original_size=$(stat -f%z "$input_file")

  ffmpeg -i "$input_file" \
    -c:v libx264 -crf 32 -preset slow \
    -vf "scale=720:-2" \
    -c:a aac -b:a 64k \
    -movflags +faststart \
    -map_metadata -1 \
    -y "$output_file" \
    -loglevel error

  if [ $? -ne 0 ]; then
    echo "[FAILED]  $filename"
    ((failed++))
    continue
  fi

  compressed_size=$(stat -f%z "$output_file")
  reduction=$(echo "scale=4; r = (1 - $compressed_size / $original_size) * 100; scale=1; r/1" | bc)

  echo "[DONE]    $filename"
  echo "          Original:   $(human_size $original_size)"
  echo "          Compressed: $(human_size $compressed_size)"
  echo "          Reduction:  ${reduction}%"
  echo ""

  ((processed++))
  ((total++))
done

echo "=== Summary ==="
echo "Processed: $processed"
echo "Skipped:   $skipped"
echo "Failed:    $failed"
