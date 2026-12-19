# HITOSU · [DSS] Deep Space Surveillance

A 40-minute music film in eight movements. One timeline drives a 4K production master and a real-time WebGPU performance. The film runs at 24 fps for 57,725 frames.

[![The probe approaches The Builders](guide/frames/01-132.jpg)](guide/index.html)

## Start here

- **Read the story.** Double-click [guide/index.html](guide/index.html). The illustrated guide opens offline. Select a still to enlarge it, use the arrow keys to browse, and press Escape to return. Keep the whole `guide` folder together.
- **Watch the demo.** From the repository root run `python -m http.server 8000 --bind 127.0.0.1 --directory docs` and open [localhost](http://127.0.0.1:8000/) in Chrome with WebGPU. All eight AAC tracks are included.
- **Watch offline.** Run `python web/offline.py` and open `build/Local/index.html`. Keep its Data folder beside it. See [Web delivery](web/README.md) for GitHub Pages and testing.
- **Render the movie.** Follow [the Windows setup](film/README.md), supply the [eight external masters](audio/README.md), then run `python film.py smoke` before `python film.py render`. Blender renders the album artwork, Python and OpenGL draw the moving scenes, and FFmpeg encodes and joins them.

Run `python check.py` in a Git checkout to check file references, guide images, web assets and the audio exclusion rule. This check needs only Python and Git.

## Find a scene

The last two digits after the dot are frames, from 00 to 23. Chapter links lead to local and full-film timecodes, editing cues and source files. The guide rounds displayed times down to seconds.

| Start | Chapter and shot list | Follow this thread | WebGPU |
|---|---|---|---|
| 00:00.00 | [01 Deep Space Probe](film/chapters/01-deep-space-probe/) | A probe meets the crystals and the life they foster. | [01](docs/01/) |
| 05:46.00 | [02 Pulsar Beam](film/chapters/02-pulsar-beam/) | A rotating beacon and a recurring inscription. | [02](docs/02/) |
| 10:36.12 | [03 Voyager](film/chapters/03-voyager/) | A passage through the Solar System. | [03](docs/03/) |
| 14:39.13 | [04 Relic Radio Waves](film/chapters/04-relic-radio-waves/) | A lake observatory listens to the early universe. | [04](docs/04/) |
| 20:02.13 | [05 Gravitational Surge](film/chapters/05-gravitational-surge/) | Gravitational waves amplify a familiar signal from The Builders. | [05](docs/05/) |
| 24:48.13 | [06 Dark Matter](film/chapters/06-dark-matter/) | Two stars trace the mass we cannot see. | [06](docs/06/) |
| 31:35.10 | [07 Synthesis](film/chapters/07-synthesis/) | The journey from stellar fusion to a living cell. | [07](docs/07/) |
| 36:01.11 | [08 Unidentified Signals](film/chapters/08-unidentified-signals/) | Many minds share one body and send a signal home. | [08](docs/08/) |

## Continuity

**The Builders** are the crystals. They exist at every point in time simultaneously. A message can predate its readers by geological ages in the readers’ history. For The Builders, inscription and comprehension are both present.

**The Chorals** are the giants of chapter eight. A Choral has always been a community of minds. A silicon intelligence enters an existing conversation. The body itself becomes the transmitter.

The visual language gradually moves from illustration to tangible materials. Preserve the graphic silhouettes of the opening. Watch how the rings, the two voices of the stars, the molecular bonds and the network inside a Choral echo one another.

The public guide leaves the ending open. The [production notes](film/continuity.txt) contain spoilers. The guide text lives in [story.txt](guide/story.txt). Run `python guide/build.py` after edits. To refresh the 24 images as well, supply `--master "path/to/movie.mp4"`. The generator uses FFmpeg and chapter offsets from the web manifest. The HTML is checked in so readers need no tools.



