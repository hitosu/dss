# 07 · Synthesis

[Film map](../../../README.md) · [Illustrated story](../../../guide/index.html#ch07) · [WebGPU chapter](../../../docs/07/) · [Web entry](../../../docs/07/signal.js)

The points that made a galaxy now look like sparks inside a star. Each click advances a little assembly line. The pieces move, pause and bind. Even the title is a temporary molecule that comes apart to supply the next shot.

Nuclear fusion supplies the first part of the story. As the environment cools and the background turns to water, the film crosses into chemistry. The jump compresses many environments and immense spans of time. The camera pulls away from a double helix until the space inside one cell feels as large as a cathedral.

## Where to edit

- **Direction and rendering**  [title7.py](scenes/title7.py) · [minute.py](scenes/minute.py) · [forge4.py](scenes/forge4.py) · [flow.py](scenes/flow.py) · [carbon4.py](scenes/carbon4.py) · [organic4.py](scenes/organic4.py) · [early.py](scenes/early.py) · [recede.py](scenes/recede.py)
- **Surface and light**  [furnace.frag](shaders/furnace.frag) · [molecule.frag](shaders/molecule.frag) · [vault.frag](shaders/vault.frag)
- **Timing and cues**  [Steps.tsv](data/Steps.tsv)

## Shot finder

Times use minutes, seconds and a two-digit frame number at 24 fps. The local frame column starts at zero. The last frame is 6384. The names are editing cues. An effect may span several cuts.

| Film | Chapter | Local frame | Cue |
|---|---|---:|---|
| 31:35.10 | 00:00.00 | 0 | Title and fusion |
| 32:17.22 | 00:42.12 | 1020 | Nuclei and small molecules |
| 33:07.22 | 01:32.12 | 2220 | Carbon chemistry |
| 33:42.23 | 02:07.13 | 3061 | Organic structures |
| 35:08.06 | 03:32.20 | 5108 | Helix assembly and pullback |
| 35:40.19 | 04:05.09 | 5889 | Inside the cell |
