# YouTube thumbnail — Deep Space Probe

Run these commands in PowerShell from the repository root with Chrome and Node.js installed.

```powershell
npm ci --prefix web/exporters
node film/Covers/YouTube/render.cjs
```

This produces one draft JPEG at 1280 × 720 using the checked-in probe still. This still may show an earlier revision of the film.

For release artwork, follow the [track cover instructions](../../README.md) to generate the source plates. Pass the staged DSS Film directory containing Covers/Tracks/Work to the renderer.

```powershell
node film/Covers/YouTube/render.cjs "build/render-YYYYMMDD-HHMMSS/DSS Film"
```

Upload `build/YouTube/HITOSU-DSS-YouTube.jpg` (3840 × 2160). The HTML uses local file URLs and can be regenerated on another machine.

Edit the layout coordinates in `render.cjs` in 1280 × 720 units. The full-size output uses three pixels per layout unit. The three editable SVG outlines use the album lettering from FirstContact. The artist credit uses the same transparent Orbit mark as the square covers. The layouts require no system fonts.
