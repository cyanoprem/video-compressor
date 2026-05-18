Great question — for your Supernova user base on 3G/4G in Tier 2-3 India, targeting **100-200KB per 1-second 720p clip** is a good sweet spot. Here's what works best:

## FFmpeg — The Gold Standard

FFmpeg is the go-to open-source tool for this. It's free, runs locally, and gives you fine-grained control.

**Best command for your use case:**

```bash
ffmpeg -i input.mp4 \
  -c:v libx264 -crf 28 -preset slow \
  -vf "scale=720:-2" \
  -c:a aac -b:a 64k \
  -movflags +faststart \
  output.mp4
```

Key flags explained:

- **`-crf 28`** — Constant Rate Factor. Range is 0–51; 23 is default. 28 gives you ~70-80% size reduction with barely perceptible quality loss on mobile screens. Start here, go up to 30 if you need more compression.
- **`-preset slow`** — Spends more time encoding for a better compression ratio. Since you're doing this offline, the extra time is worth it.
- **`-movflags +faststart`** — Moves the metadata to the front of the file so the video starts playing before the full download. Critical for slow connections.
- **`-b:a 64k`** — 64kbps audio is plenty for spoken English content.

**If you want even smaller files (H.265/HEVC):**

```bash
ffmpeg -i input.mp4 \
  -c:v libx265 -crf 32 -preset slow \
  -tag:v hvc1 \
  -vf "scale=720:-2" \
  -c:a aac -b:a 48k \
  -movflags +faststart \
  output.mp4
```

H.265 gives ~40-50% smaller files than H.264 at the same quality. The caveat is that older Android devices (pre-2016) may not support it — but most of your user base should be fine.

## Other Tools Worth Knowing

**HandBrake** — GUI wrapper around FFmpeg. Good if your team (non-engineers) needs to compress videos manually. Has presets for "Fast 720p" that work well.

**MP4Box (GPAC)** — Useful specifically for adding `faststart` and optimizing the MP4 container without re-encoding. Pairs well with FFmpeg.

## Practical Recommendation for Your Pipeline

For Supernova's video lessons at scale, I'd suggest:

1. **Encode with FFmpeg H.264, CRF 28, preset slow** — widest device compatibility
2. **Always use `-movflags +faststart`** — non-negotiable for 3G users
3. **Strip unnecessary metadata** with `-map_metadata -1`
4. **Consider generating two variants** — a 480p version (~50-80KB) as fallback for very slow connections, and 720p as default
5. **If audio-only sections exist** in your lesson videos, consider serving those as just audio (AAC at 48kbps) — dramatically smaller

**Expected results for a 1-sec 720p clip:**

| Setting | Approx Size | Quality |
|---|---|---|
| Original | ~1MB | Baseline |
| H.264 CRF 28 | 100-200KB | Nearly identical on mobile |
| H.264 CRF 32 | 60-120KB | Slight softness, fine for speech |
| H.265 CRF 32 | 40-80KB | Great quality, newer devices only |

For batch processing, you can wrap FFmpeg in a simple bash or Python script to process all your lesson videos in one go. Want me to write that script for you?