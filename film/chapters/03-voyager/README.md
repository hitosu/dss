# 03 · Voyager

[Film map](../../../README.md) · [Illustrated story](../../../guide/index.html#ch03) · [WebGPU chapter](../../../docs/03/) · [Web entry](../../../docs/03/signal.js)

The next machine has a history we know. A dish, a long boom and the curve of Earth place us back in our own Solar System. The encounter with Mars belongs to the film’s imagined itinerary. The sequence takes liberties with the historical flight paths of the Voyager probes.

As the planets pass, the camera lingers on things that turn. Clouds spiral, rings sort debris into bands, a storm opens a dark eye. At the edge of the journey, the shape of the spacecraft’s antenna carries us to a much larger dish at home.

## Where to edit

- **Direction and rendering**  [scene.py](scenes/scene.py) · [route.py](scenes/route.py) · [vehicle.py](scenes/vehicle.py) · [render.py](scenes/render.py)
- **Surface and light**  [maps.glsl](shaders/maps.glsl) · [detail.glsl](shaders/detail.glsl) · [hull.glsl](shaders/hull.glsl)
- **Timing and cues**  [Voyage.tsv](data/Voyage.tsv) · [MarsPhrase.tsv](data/MarsPhrase.tsv) · [Responses.tsv](data/Responses.tsv)
- [Textures](textures/)
- [Blender](blender/)

## Shot finder

Times use minutes, seconds and a two-digit frame number at 24 fps. The local frame column starts at zero. The last frame is 5832. The names are editing cues. An effect may span several cuts.

| Film | Chapter | Local frame | Cue |
|---|---|---:|---|
| 10:36.12 | 00:00.00 | 0 | Voyager |
| 10:54.18 | 00:18.06 | 438 | Earthrise |
| 10:58.16 | 00:22.04 | 532 | Moon |
| 11:10.06 | 00:33.18 | 810 | Farewell |
| 11:20.17 | 00:44.05 | 1061 | Mars |
| 11:25.06 | 00:48.18 | 1170 | Valles Marineris |
| 11:35.07 | 00:58.19 | 1411 | Phobos and Deimos |
| 11:39.11 | 01:02.23 | 1511 | Jupiter |
| 11:47.19 | 01:11.07 | 1711 | Io transit |
| 11:56.04 | 01:19.16 | 1912 | Volcano |
| 12:00.08 | 01:23.20 | 2012 | Red Spot |
| 12:10.18 | 01:34.06 | 2262 | Europa |
| 12:19.02 | 01:42.14 | 2462 | Jovian night |
| 12:23.07 | 01:46.19 | 2563 | Saturn |
| 12:33.17 | 01:57.05 | 2813 | Rings |
| 12:37.21 | 02:01.09 | 2913 | Titan |
| 12:48.08 | 02:11.20 | 3164 | Haze |
| 12:52.12 | 02:16.00 | 3264 | Enceladus |
| 12:56.16 | 02:20.04 | 3364 | Exit |
| 13:08.15 | 02:32.03 | 3651 | Brass |
| 13:18.12 | 02:42.00 | 3888 | Brass - Uranus enters |
| 13:27.12 | 02:51.00 | 4104 | Brass - occultation |
| 13:38.10 | 03:01.22 | 4366 | Ariel |
| 13:42.14 | 03:06.02 | 4466 | Neptune |
| 13:50.22 | 03:14.10 | 4666 | Storm |
| 14:01.16 | 03:25.04 | 4924 | Triton |
| 14:05.13 | 03:29.01 | 5017 | Blue dusk |
| 14:09.17 | 03:33.05 | 5117 | Comet tail |
| 14:18.01 | 03:41.13 | 5317 | Comet nucleus |
| 14:24.08 | 03:47.20 | 5468 | Interstellar |
