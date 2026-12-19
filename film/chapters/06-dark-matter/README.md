# 06 · Dark Matter

[Film map](../../../README.md) · [Illustrated story](../../../guide/index.html#ch06) · [WebGPU chapter](../../../docs/06/) · [Web entry](../../../docs/06/signal.js)

Two stars keep a thread of light between them. One passes behind the other, and for a moment a narrow corona is the only evidence of the hidden companion. Then both fall into a spiral and become two lights among billions.

The motion of the galaxy hints at mass that we cannot see directly. The film gives that invisible structure a visible web. On a planet below the pair, their tightening orbit paints the sky in two colors. The stars keep their identities even at their closest approach. That image of togetherness returns inside a living creature.

## Where to edit

- **Direction and rendering**  [cut6.py](scenes/cut6.py) · [intro3.py](scenes/intro3.py) · [render6.py](scenes/render6.py) · [network.py](scenes/network.py)
- **Surface and light**  [near.frag](shaders/near.frag) · [deep.frag](shaders/deep.frag) · [orbit6.inc](shaders/orbit6.inc)
- **Timing and cues**  [Light.tsv](data/Light.tsv)
- [Textures](textures/)

## Shot finder

Times use minutes, seconds and a two-digit frame number at 24 fps. The local frame column starts at zero. The last frame is 9764. The names are editing cues. An effect may span several cuts.

| Film | Chapter | Local frame | Cue |
|---|---|---:|---|
| 24:48.13 | 00:00.00 | 0 | Opening |
| 25:18.13 | 00:30.00 | 720 | Above the sleeping moon |
| 25:37.12 | 00:48.23 | 1175 | Amber tides |
| 25:55.19 | 01:07.06 | 1614 | Two reflections |
| 26:14.15 | 01:26.02 | 2066 | The blue winter |
| 26:34.15 | 01:46.02 | 2546 | First eclipse |
| 26:54.02 | 02:05.13 | 3013 | The long arm |
| 27:17.12 | 02:28.23 | 3575 | Outer orbits |
| 27:38.23 | 02:50.10 | 4090 | Alignment |
| 27:57.06 | 03:08.17 | 4529 | Einstein arc |
| 28:20.03 | 03:31.14 | 5078 | Passing through |
| 28:44.03 | 03:55.14 | 5654 | Wake in the gas |
| 29:02.10 | 04:13.21 | 6093 | A thread between |
| 29:24.03 | 04:35.14 | 6614 | Apart |
| 29:47.20 | 04:59.07 | 7183 | Periastron |
| 30:06.02 | 05:17.13 | 7621 | Tidal mirror |
| 30:27.13 | 05:39.00 | 8136 | Across the group |
| 30:42.16 | 05:54.03 | 8499 | The web |
| 31:05.13 | 06:17.00 | 9048 | Inside the star |
