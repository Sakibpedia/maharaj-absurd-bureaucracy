#!/usr/bin/env python3
"""Create short MP4 preview slideshows from rendered gameplay frames."""
import subprocess
from pathlib import Path
import imageio_ffmpeg

ROOT = Path(__file__).resolve().parents[1]
IMG = ROOT / "docs" / "images"
OUT = IMG / "covers"
ffmpeg = imageio_ffmpeg.get_ffmpeg_exe()
frames = [IMG / "gameplay-kingdom.png", IMG / "gameplay-menu.png", IMG / "gameplay-summary.png"]


def make(size, name):
    w, h = size
    cmd = [ffmpeg, "-y"]
    for f in frames:
        cmd += ["-loop", "1", "-t", "3.5", "-i", str(f)]
    filters = []
    for i in range(3):
        filters.append(f"[{i}:v]scale={w}:{h}:force_original_aspect_ratio=decrease,pad={w}:{h}:(ow-iw)/2:(oh-ih)/2,setsar=1[v{i}]")
    filters.append("[v0][v1][v2]concat=n=3:v=1:a=0[out]")
    cmd += ["-filter_complex", ";".join(filters), "-map", "[out]",
            "-r", "24", "-c:v", "libx264", "-pix_fmt", "yuv420p",
            "-movflags", "+faststart", str(OUT / name)]
    subprocess.run(cmd, check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    print(name, (OUT / name).stat().st_size // 1024, "KB")


if __name__ == "__main__":
    make((1280, 720), "preview-landscape.mp4")
    make((1080, 1620), "preview-portrait.mp4")
