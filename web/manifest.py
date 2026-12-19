"""Rebuild the shared chapter index using the bytes served by Pages."""
from pathlib import Path
import hashlib
import json
import sys

site = Path(__file__).resolve().parents[1] / 'docs'
timeline = [
    ('Deep Space Probe', 8304),
    ('Pulsar Beam', 6972),
    ('Voyager', 5833),
    ('Relic Radio Waves', 7752),
    ('Gravitational Surge', 6864),
    ('Dark Matter', 9765),
    ('Synthesis', 6385),
    ('Unidentified Signals', 5850),
]
clips = []
frame = 0
for number, (title, length) in enumerate(timeline, 1):
    cid = f'{number:02}'
    folder = site / cid
    files = {}
    for path in sorted(folder.iterdir(), key=lambda p: p.name.casefold()):
        if path.name == 'signal.js':
            continue
        if path.suffix not in ('.jpg','.png','.bin','.json','.m4a','.wgsl'):
            raise ValueError(f'Unexpected chapter file: {path}')
        key = path.stem if path.name.endswith('.gz.bin') else path.name
        raw = path.read_bytes()
        files[key] = [path.name, len(raw), hashlib.sha256(raw).hexdigest()[:12]]
    if not (folder / 'signal.js').exists() or cid+'.m4a' not in files:
        raise ValueError(f'Incomplete chapter {cid}')
    clips.append(dict(id=cid,title=title,frames=length,start=frame/24,files=files))
    print(cid, title, len(files), 'assets')
    frame += length

index = site / 'chapters.js'
text = 'export const clips=' + json.dumps(clips, indent=2) + '\n'
if '--check' in sys.argv:
    if index.read_bytes() != text.encode():
        sys.exit('Stale chapters.js. Run python web/manifest.py')
else:
    index.write_bytes(text.encode())

