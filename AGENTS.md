# Working on HITOSU · Deep Space Surveillance

Use English for repository content, including comments, guides and commit messages. Reply to the user in their language. Run commands from the checkout root in PowerShell.

## Locate the shot

- Start with [the timeline](README.md#find-a-scene) and the relevant chapter README under `film/chapters/`. Distinguish full-film, chapter and preview timestamps. At 24 fps the suffix in `mm:ss.ff` is a frame number from 00 to 23. Use exact frame offsets from `web/manifest.py` for conversions.
- Read [continuity notes](film/continuity.txt) for story context. The early illustrated look and gradual shift toward realism are intentional. Preserve approved timing, camera moves and musical cues outside the requested change.
- For a proposed visual change, use a short preview with enough lead-in and follow-through to judge the motion. Keep experiments under `build/`. When approval is pending, leave the released versions unchanged.

## Change the right files

- **Movie** — edit the scene, shader or asset under `film/`. The working tree created by `film.py` is disposable. A fix made only in a staged copy will disappear on the next clean build.
- **WebGPU** — the served edition is under `docs/`. Chapter assets and WGSL live in `docs/NN/`. A GLSL edit does not update WGSL. For changes shared by both editions, compare matching frames in both, including the surrounding motion. Keep playback real time. See [web delivery](web/README.md) for exporters and shared player code.
- **Public guide** — edit `guide/story.txt` and run `python guide/build.py` to update both HTML copies. Use `--master "path/to/movie.mp4"` only when refreshing stills. Keep the prose brief and leave room for interpretation. Keep production spoilers out of the guide.

## Protect the masters

The eight FLACs are external, read-only inputs. See [audio setup](audio/README.md). Verify decoded PCM against `audio/pcm.json`. Investigate mismatches before changing reference values. Never use an input path as an FFmpeg destination. Keep the web AAC tracks in Git. Keep FLACs, MP4s, archives, environments and temporary renders out of Git.

## Verify the result

1. Review `git status --short` before and after the work. Preserve unrelated edits. Run `python check.py` for repository consistency.
2. For web asset changes, run `python web/manifest.py`, then `python web/manifest.py --check`. Rebuild the local player with `python web/offline.py`. Open `build/Local/index.html` with its adjacent Data folder. Use `node web/check.cjs 8` for a chapter-eight startup check, substituting the relevant chapter numbers. Seek to the changed shot separately and check for GPU errors.
3. For movie builds, follow [the production setup](film/README.md). Use the dedicated GPU, keep Python assertions enabled and check free space before rendering. Allow at least 75 GiB for a clean run. Run `python film.py smoke` to sample all 16 segments. Use `python film.py render` for a clean master. Report whether a build was clean or reused segments.
4. For a final MP4, check the assembly log, frame timestamps, audio sync and decode result. Expect 57,725 frames at 3840 × 2160, 24 fps. Preserve the previous usable master until validation succeeds. Report output paths and any checks that could not run.
