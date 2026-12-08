#!/usr/bin/env python3
"""Render a Studio pixel graph to a browser-playable looping PNG."""
import argparse
import json
from pathlib import Path
import subprocess
import tempfile


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("studio", type=Path, help="Anormal VFX Pix checkout")
    parser.add_argument("effect", type=Path, help="Editable .vfx.json file")
    parser.add_argument("output", type=Path, help="Destination .png file")
    args = parser.parse_args()
    cli = args.studio / "vfx-studio/sdk/cli/vfx.mjs"
    if args.output.suffix.lower() != ".png":
        parser.error("output must end in .png")
    if json.loads(args.effect.read_text(encoding="utf-8")).get("pipeline") != "pixel":
        parser.error("this preview renderer requires a pixel graph")

    args.output.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=args.output.parent) as directory:
        work = Path(directory)
        subprocess.run(["node", str(cli), "render", str(args.effect), directory], check=True)
        meta_path, = work.glob("*_meta.json")
        meta = json.loads(meta_path.read_text(encoding="utf-8"))
        front, = work.glob("*_front.png")
        back, = work.glob("*_back.png")
        width, height = meta["frameWidth"], meta["frameHeight"]
        frames, fps = meta["frameCount"], meta["fps"]
        # The SDK writes one horizontal sheet per layer. Crop each successive
        # frame before compositing back, front, and the preview background.
        extract = (
            f"loop=loop={frames - 1}:size=1,trim=end_frame={frames},"
            f"setpts=N/({fps}*TB),crop={width}:{height}:x=n*{width}:y=0,format=rgba"
        )
        filters = (
            f"[0:v]{extract}[back];[1:v]{extract}[front];"
            "[2:v][back]overlay=format=rgb:shortest=1[stage];"
            "[stage][front]overlay=format=rgb:shortest=1,"
            "scale=iw*4:ih*4:flags=neighbor,format=rgb24"
        )
        preview = work / "preview.png"
        subprocess.run([
            "ffmpeg", "-hide_banner", "-loglevel", "error",
            "-framerate", str(fps), "-i", str(back),
            "-framerate", str(fps), "-i", str(front),
            "-f", "lavfi", "-i", f"color=c=0x11182a:s={width}x{height}:r={fps}",
            "-filter_complex", filters, "-frames:v", str(frames),
            "-f", "apng", "-plays", "0", str(preview),
        ], check=True)
        preview.replace(args.output)


if __name__ == "__main__":
    main()
