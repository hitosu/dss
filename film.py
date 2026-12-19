"""Stage a disposable production tree and build from sources on Windows."""
from pathlib import Path
import argparse
import hashlib
import json
import shutil
import subprocess
import sys
import time

ROOT = Path(__file__).resolve().parent
FILM = ROOT / 'film'
AUDIO = ROOT / 'audio'
BLENDER = Path('C:/Program Files/Blender Foundation/Blender 5.3/blender.exe')


def verify(path, spec):
    import soundfile as sf
    digest = hashlib.sha256()
    with sf.SoundFile(path) as f:
        if (len(f), f.samplerate, f.channels) != (spec['frames'], spec['rate'], spec['channels']):
            raise ValueError(f'Wrong length or format: {path}')
        for block in f.blocks(blocksize=262144, dtype='int32'):
            digest.update(block.astype('<i4', copy=False).tobytes())
    if digest.hexdigest() != spec['sha256_pcm']:
        raise ValueError(f'PCM checksum mismatch: {path}')


def stage(root):
    for chapter in sorted((FILM / 'chapters').glob('??-*')):
        number = chapter.name[:2]
        target = root / ('Track01_R5' if number == '01' else 'Track' + number)
        for group in ('scenes', 'textures', 'data', 'shaders', 'blender'):
            for src in (chapter / group).rglob('*'):
                if not src.is_file() or '__pycache__' in src.parts or src.suffix.lower() in {'.blend1','.flac'}:
                    continue
                dest = target / src.relative_to(chapter / group)
                dest.parent.mkdir(parents=True, exist_ok=True)
                if dest.exists():
                    raise FileExistsError(dest)
                shutil.copyfile(src, dest)
    for folder in ('Rhythm', 'Covers'):
        shutil.copytree(FILM / folder, root / folder, ignore=shutil.ignore_patterns('__pycache__','*.blend1'))
    shutil.copyfile(FILM / 'ScriptDSS.glsl', root / 'ScriptDSS.glsl')
    for src in (FILM / 'pipeline').glob('*.py'):
        out = root / 'Restore' if src.stem in ('rebuild', 'build_all', 'covers') else root
        out.mkdir(exist_ok=True)
        shutil.copyfile(src, out / src.name)


def soundtrack(root, source):
    tracks = json.loads((AUDIO / 'pcm.json').read_text())
    tail = 'Signals_End_R19.flac'
    expected = tracks.pop(tail)
    music = root.parent / 'Hitosu - DSS- DEEP SPACE SURVEILLANCE - Remastered'
    music.mkdir()
    for name, info in tracks.items():
        if not (source / name).is_file():
            raise FileNotFoundError(source / name)
        verify(source / name, info)
        shutil.copyfile(source / name, music / name)
    last = next(music.glob('* 08 *.flac'))
    subprocess.run([sys.executable, '-c', 'import tail19,sys;tail19.make(sys.argv[1])', last],
                   cwd=root / 'Track08', check=True)
    verify(root / 'Track08' / tail, expected)


def cover(root, blender, test):
    out = root / 'Covers/Orbit/PNG_6000'
    out.mkdir()
    subprocess.run([blender, '-b', 'Covers/FirstContact/FirstContact.blend', '-Y',
                    '--python-exit-code','1','-P','art.py','--','preview' if test else 'full'],
                   cwd=root, check=True)
    subprocess.run(['ffmpeg','-v','error','-n','-i','Covers/FirstContact/art.png',
                    '-i','Covers/Orbit/mark.png','-filter_complex',
                    '[0:v]scale=6000:6000[base];[1:v]scale=2400:500:flags=lanczos[mark];'
                    '[base][mark]overlay=1800:5312:format=rgb,format=rgb24',
                    '-frames:v','1',out / '00 HITOSU - Deep Space Surveillance.png'],
                   cwd=root, check=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('action', choices=('stage','smoke','render'))
    parser.add_argument('--audio-dir', type=Path, default=AUDIO)
    parser.add_argument('--blender', type=Path, default=BLENDER)
    args = parser.parse_args()
    if sys.flags.optimize:
        parser.error('Remove -O to enable build checks')
    if args.action == 'render' and shutil.disk_usage(ROOT).free < 75 * 2**30:
        parser.error('Reserve 75 GiB for segments, chapters, assembly and verification')
    start = time.monotonic()
    root = ROOT / 'build' / time.strftime(args.action+'-%Y%m%d-%H%M%S') / 'DSS Film'
    root.mkdir(parents=True, exist_ok=False)
    print(root, flush=True)
    stage(root)
    soundtrack(root, args.audio_dir.resolve())
    if args.action != 'stage':
        test = args.action == 'smoke'
        cover(root, args.blender.resolve(), test)
        subprocess.run([sys.executable,'Restore/build_all.py', *(['--smoke'] if test else [])],
                       cwd=root, check=True)
        if not test:
            print(root / 'FullFrame/HITOSU_DSS_01-08_4K.mp4')
    print(f'{args.action} OK in {time.monotonic()-start:.1f}s')


if __name__ == '__main__':
    main()

