#!/bin/bash
# Resize all images in the current directory to 256x256 and 512x512

set -e

SIZES=(256 512)

for img in *.png *.jpg *.jpeg *.webp; do
  [ -e "$img" ] || continue

  basename="${img%.*}"
  ext="${img##*.}"

  for size in "${SIZES[@]}"; do
    output="${basename}-${size}x${size}.${ext}"
    echo "Resizing $img -> $output (${size}x${size})"
    sips -z "$size" "$size" "$img" --out "$output"
  done
done

echo "Done!"
