# Video Compressor

A simple bash script that batch-compresses `.mp4` videos using FFmpeg. Tuned for delivering 720p lesson videos to users on slow (3G/4G) mobile connections — small file size, fast start, broad device support.

The script reads videos from `original-videos/` and writes compressed copies to `compressed-videos/`. Files already present in the output folder are skipped, so it is safe to re-run.

## What the script does

For each `.mp4` in `original-videos/`, it runs:

```bash
ffmpeg -i input.mp4 \
  -c:v libx264 -crf 32 -preset slow \
  -vf "scale=720:-2" \
  -c:a aac -b:a 64k \
  -movflags +faststart \
  -map_metadata -1 \
  -y output.mp4
```

- **H.264 / CRF 32 / preset slow** — high compression with acceptable quality on mobile.
- **720p (width-locked, height auto)** — keeps aspect ratio, even-numbered height.
- **AAC audio @ 64 kbps** — fine for speech.
- **`+faststart`** — moves MP4 metadata to the front so playback starts before full download.
- **`-map_metadata -1`** — strips metadata to shave more bytes.

Typical reduction: **70–90%** vs. the original file.

## Requirements

- macOS or Linux with `bash`
- [FFmpeg](https://ffmpeg.org/) on your `PATH`
- `bc` (preinstalled on macOS and most Linux distros)

Install FFmpeg on macOS:

```bash
brew install ffmpeg
```

Install FFmpeg on Ubuntu/Debian:

```bash
sudo apt-get install ffmpeg
```

## Usage

1. Clone the repo:

   ```bash
   git clone https://github.com/<your-username>/video-compressor.git
   cd video-compressor
   ```

2. Create the input/output folders (they are gitignored, so they won't exist after a fresh clone):

   ```bash
   mkdir -p original-videos compressed-videos
   ```

3. Drop your `.mp4` files into `original-videos/`.

4. Make the script executable (only needed once):

   ```bash
   chmod +x compress.sh
   ```

5. Run it:

   ```bash
   ./compress.sh
   ```

You'll see per-file progress and a summary at the end:

```
=== Video Compressor ===
Input:  /path/to/original-videos
Output: /path/to/compressed-videos

[COMPRESSING] lesson-01.mp4
[DONE]    lesson-01.mp4
          Original:   12.4MB
          Compressed: 1.8MB
          Reduction:  85.5%

=== Summary ===
Processed: 1
Skipped:   0
Failed:    0
```

## Tweaking quality vs. size

Edit `compress.sh` and change the values in the `ffmpeg` block:

| Want…                            | Change                                                    |
| -------------------------------- | --------------------------------------------------------- |
| Higher quality, larger files     | Lower CRF (e.g. `-crf 28`)                                |
| Smaller files, lower quality     | Higher CRF (e.g. `-crf 34`)                               |
| 480p instead of 720p             | `-vf "scale=480:-2"`                                      |
| H.265 (smaller, newer devices)   | `-c:v libx265 -crf 32 -tag:v hvc1`                        |
| Faster encoding (worse ratio)    | `-preset medium` or `-preset fast`                        |

CRF range is 0–51; 23 is the FFmpeg default. For mobile delivery, 28–32 is the sweet spot.

## Repository layout

```
video-compressor/
├── compress.sh          # the script
├── README.md            # this file
├── .gitignore           # excludes video files and local working dirs
└── original-videos/      # (gitignored) put input .mp4s here
    compressed-videos/   # (gitignored) script writes here
```

Video files are **not** tracked in git — only the script and docs. See `.gitignore` for the full list of ignored patterns.

## Notes

- The script only processes `.mp4`. To handle other formats, change the glob on the `files=(...)` line in `compress.sh`.
