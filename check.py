"""Check repository contents, references, and offline guide without the audio masters."""
from pathlib import Path
import json
import re
import subprocess
import sys

root = Path(__file__).resolve().parent
tracked = set(subprocess.check_output(['git','ls-files','-z'],cwd=root).decode('utf8').split('\0'))
tracked.discard('')
errors = []
for name in sorted(tracked):
    path = root / name
    if path.suffix.lower() in {'.flac','.mp4'} or name.startswith(('build/','.venv/')):
        errors.append('Unexpected production file ' + name)
    if not path.is_file():
        errors.append('Missing ' + name)
        continue
    if path.stat().st_size >= 100 * 1024**2:
        errors.append('Oversize file ' + name)
    with path.open('rb') as f:
        if f.read(4) == b'fLaC':
            errors.append('FLAC data in ' + name)
    if path.suffix == '.md':
        for ref in re.findall(r'\]\(([^)]+)\)',path.read_text(encoding='utf-8-sig')):
            if '://' in ref:
                continue
            item = (path.parent / ref.split('#')[0]).resolve()
            if not item.exists() or (item.is_file() and item.relative_to(root).as_posix() not in tracked):
                errors.append(f'{name} links to missing {ref}')
    if name.startswith('docs/guide/'):
        other = name.removeprefix('docs/')
        if other not in tracked or path.read_bytes() != (root/other).read_bytes():
            errors.append('Stale public guide file ' + name)

clips = json.loads((root/'docs/chapters.js').read_text().split('=',1)[1])
if len(clips)!=8 or sum(c['frames'] for c in clips)!=57725:
    errors.append('Unexpected film length')
for clip in clips:
    for filename, size, digest in clip['files'].values():
        name = f"docs/{clip['id']}/{filename}"
        if name not in tracked:
            errors.append('Untracked chapter asset ' + name)
for src in re.findall(r'<img[^>]+src="([^"]+)"',(root/'guide/index.html').read_text(encoding='utf8')):
    if 'docs/guide/'+src not in tracked:
        errors.append('Untracked guide image ' + src)
if errors:
    sys.exit('\n'.join(errors))
subprocess.run([sys.executable,root/'web/manifest.py','--check'],check=True)
print(f'OK / {len(tracked)} files / 57,725 frames / no FLAC masters tracked')

