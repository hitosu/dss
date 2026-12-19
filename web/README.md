# WebGPU delivery

The complete site lives in [docs](../docs/). Each chapter uses its own assets and AAC soundtrack. No video master, FLAC, Node installation or Blender installation is needed to serve it.

## Run or distribute

From the repository root, use Python 3.14 and current Chrome with hardware acceleration.

| Goal | Command or setting |
|---|---|
| Check filenames, byte counts and hashes against the manifest | `python web/manifest.py --check` |
| Test the hosted version locally | `python -m http.server 8000 --protocol HTTP/1.1 --bind 127.0.0.1 --directory docs` |
| Build a local folder for double-click playback | `python web/offline.py` |
| Build an optional portable ZIP | `python web/offline.py --zip` |
| Refresh the public guide | `python guide/build.py` |

Open [localhost](http://127.0.0.1:8000/) for the hosted build. The offline build starts at `build/Local/index.html` and uses local script chunks instead of network fetches. Copy the entire folder. The ZIP uses `Open.html`. Keep the guide folder beside it when extracting.

## Publish with GitHub Actions

1. In [Settings → Pages](https://github.com/hitosu/dss/settings/pages), set **Build and deployment → Source** to **GitHub Actions**. Enable Actions for the repository if needed.
2. Run `python check.py` from the repository root. Commit the workflow and any site changes, then push to `main`.
3. Follow [Deploy DSS to GitHub Pages](https://github.com/hitosu/dss/actions/workflows/pages.yml). After deployment, open [the player](https://hitosu.github.io/dss/) and [Film Guide](https://hitosu.github.io/dss/guide/). To redeploy the same revision, select **Run workflow** on `main`.

The workflow runs on changes to `docs/`, `web/manifest.py` or the workflow itself. It validates the checkout and uploads only `docs/`. The built-in token handles deployment. No FLACs, render tools or custom secrets are required. Keep asset URLs relative to the project site and keep the checked-in chapter manifest current.

Check [Pages size and bandwidth limits](https://docs.github.com/en/pages/getting-started-with-github-pages/github-pages-limits) before a large release. A full viewing transfers hundreds of megabytes. In a public repository, people can also read the production notes and source assets outside the published site.

## Edit and test

- [player.js](../docs/player.js) manages the audio clock, chapter handoff and controls. [gpu.js](../docs/gpu.js) manages graphics. [previews.js](../docs/previews.js) and [menu3d.js](../docs/menu3d.js) handle menu scenes.
- `docs/NN/signal.js` loads the chapter. The WGSL, textures, packed geometry, motion data and AAC in that directory are the editable web edition. Some loaders are shared. Changes to film shaders do not automatically change WGSL.
- After editing chapter data run `python web/manifest.py`. Commit the updated [chapters.js](../docs/chapters.js) alongside those changes. Keep compressed payloads named `*.gz.bin` on disk so servers preserve the bytes. The manifest exposes the shorter logical `.gz` name to the scene.
- For a browser check run `npm ci --prefix web/exporters` then `node web/check.cjs`. Chrome opens each chapter and verifies playback begins. To limit the check to selected chapters, use `node web/check.cjs 1 4 8`. Review transitions, audio alignment and mobile performance separately.
- [offline.py](offline.py) bundles the same manifest, styles, menu, modules and guide. Rebuild it after changing the site. Keep its import substitutions in sync with player code.

## Production extraction tools

[exporters](exporters/) preserves the original development tools. Use them in a staged workspace for individual changes. They produce intermediate data. The current web edition includes hand-edited WGSL, so keep those edits when re-exporting.

Run `python film.py stage` and copy `web/exporters` as `WebDemo` inside the printed `DSS Film` directory. From that WebDemo directory create `tmp` and run `npm ci`. Some tools also need generated cover plates or earlier intermediate files. Use a disposable copy of `docs` there named `Film` for experiments. Compare outputs before bringing selected assets back to `docs`.

| Chapter | Start reading here |
|---|---|
| 01 | firstdata.py, actors1.py, firstshader.py, firstconvert.mjs |
| 02 | pulsar_export.py, pulsar.mjs |
| 03 | voyager_export.py |
| 04 | relic_export.py, relic.mjs |
| 05 | surge_export.py |
| 06 | stars_export.py |
| 07 | synth_data.py, hall8.py |
| 08 | export.py, complete.py, aquatic.py, colony8.py, stages.py, pack8.py |
| Menu | cover_pass.py, cover_probe.py, cover_pack.py, gate_mesh.py |

