from __future__ import annotations

import argparse
from pathlib import Path

from PIL import Image


def split_avatar_sheet(
    source: Path,
    output_dir: Path,
    rows: int = 4,
    cols: int = 4,
    trim: int = 6,
) -> None:
    image = Image.open(source).convert("RGBA")
    cell_width = image.width // cols
    cell_height = image.height // rows

    output_dir.mkdir(parents=True, exist_ok=True)

    index = 1
    for row in range(rows):
        for col in range(cols):
            left = col * cell_width
            top = row * cell_height
            right = left + cell_width
            bottom = top + cell_height
            avatar = image.crop(
                (
                    left + trim,
                    top + trim,
                    right - trim,
                    bottom - trim,
                )
            )
            avatar.save(output_dir / f"avatar_{index}.png")
            index += 1


def main() -> None:
    parser = argparse.ArgumentParser(description="Split a 4x4 avatar sheet into 16 PNG files.")
    parser.add_argument("source", type=Path, help="Source avatar sheet path")
    parser.add_argument(
        "--output-dir",
        type=Path,
        default=Path("assets/avatars"),
        help="Output directory for split avatars",
    )
    parser.add_argument(
        "--trim",
        type=int,
        default=6,
        help="Inset crop in pixels for each cell edge",
    )
    args = parser.parse_args()

    split_avatar_sheet(args.source, args.output_dir, trim=args.trim)


if __name__ == "__main__":
    main()
