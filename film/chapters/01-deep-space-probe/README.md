# 01 · Deep Space Probe

[Film map](../../../README.md) · [Illustrated story](../../../guide/index.html#ch01) · [WebGPU chapter](../../../docs/01/) · [Web entry](../../../docs/01/signal.js)

A record turns in space. Look closely and the object on its sleeve is already moving. We follow a small probe out of the illustration and into a sea without water. Animals swim through it. The probe has a name painted on its hull, but we never see a pilot.

A line of crystals flashes back. These crystals are The Builders. They exist at every moment in time at once. Wherever we encounter them, even in open space, they help biological life take hold. For now we see only their timing. It will take the length of the film to read a single line of their writing.

## Where to edit

- **Direction and rendering**  [shots.py](scenes/shots.py) · [render.py](scenes/render.py) · [visitors.py](scenes/visitors.py) · [encounters.py](scenes/encounters.py) · [fauna.py](scenes/fauna.py)
- **Surface and light**  [universe.glsl](shaders/universe.glsl) · [hull.glsl](shaders/hull.glsl) · [visitor.frag](shaders/visitor.frag)
- **Timing and cues**  [cuts.txt](data/cuts.txt) · [rings.tsv](data/rings.tsv) · [dragon_notes.tsv](data/dragon_notes.tsv)
- [Textures](textures/)
- [Blender](blender/)

## Shot finder

Times use minutes, seconds and a two-digit frame number at 24 fps. The local frame column starts at zero. The last frame is 8303. The names are editing cues. An effect may span several cuts.

| Film | Chapter | Local frame | Cue |
|---|---|---:|---|
| 00:00.00 | 00:00.00 | 0 | The found record |
| 00:05.06 | 00:05.06 | 126 | Brush with the needle |
| 00:07.23 | 00:07.23 | 191 | Name in enamel |
| 00:16.07 | 00:16.07 | 391 | First burn |
| 00:22.23 | 00:22.23 | 551 | Blue terminator |
| 00:33.02 | 00:33.02 | 794 | Wingtip transit |
| 00:40.00 | 00:40.00 | 960 | Tidal lock |
| 00:48.07 | 00:48.07 | 1159 | Occultation |
| 00:55.17 | 00:55.17 | 1337 | Umbra on the sails |
| 01:03.13 | 01:03.13 | 1525 | Ice belt |
| 01:11.01 | 01:11.01 | 1705 | Near miss |
| 01:18.16 | 01:18.16 | 1888 | The second orbit |
| 01:26.06 | 01:26.06 | 2070 | Raking light |
| 01:33.21 | 01:33.21 | 2253 | Arc of dust |
| 01:45.07 | 01:45.07 | 2527 | Crescent rises |
| 01:52.19 | 01:52.19 | 2707 | Reflected arc |
| 02:00.12 | 02:00.12 | 2892 | Last thrust |
| 02:07.16 | 02:07.16 | 3064 | Radio silence |
| 02:15.15 | 02:15.15 | 3255 | Three pulses |
| 02:25.01 | 02:25.01 | 3481 | Return in the copper |
| 02:35.06 | 02:35.06 | 3726 | Bearing acquired |
| 02:46.13 | 02:46.13 | 3997 | Reignition |
| 02:51.13 | 02:51.13 | 4117 | Departure |
| 03:01.13 | 03:01.13 | 4357 | Magnetopause |
| 03:10.22 | 03:10.22 | 4582 | The green curtain |
| 03:18.07 | 03:18.07 | 4759 | Chasing dawn |
| 03:25.22 | 03:25.22 | 4942 | Solar wind |
| 03:35.11 | 03:35.11 | 5171 | Pink shadow |
| 03:45.05 | 03:45.05 | 5405 | Approaching eclipse |
| 03:52.22 | 03:52.22 | 5590 | Totality |
| 04:04.11 | 04:04.11 | 5867 | Shadow of a world |
| 04:13.19 | 04:13.19 | 6091 | Diamond ring |
| 04:22.07 | 04:22.07 | 6295 | Solar release |
| 04:29.22 | 04:29.22 | 6478 | Tidal fracture |
| 04:37.13 | 04:37.13 | 6661 | Slingshot |
| 04:47.01 | 04:47.01 | 6889 | Broken moon |
| 04:54.16 | 04:54.16 | 7072 | Turning debris |
| 05:02.07 | 05:02.07 | 7255 | Signal among stones |
| 05:09.21 | 05:09.21 | 7437 | Probe reply |
| 05:17.12 | 05:17.12 | 7620 | Across the beam |
| 05:27.00 | 05:27.00 | 7848 | Final bank |
| 05:35.02 | 05:35.02 | 8042 | Pulsar Beam |
