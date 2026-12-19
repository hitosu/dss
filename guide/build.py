"""Build the offline guide. Supply --master to refresh its stills from a 4K film."""
from pathlib import Path
from html import escape
import shutil
import argparse
import subprocess
import json

base = Path(__file__).resolve().parent
parser = argparse.ArgumentParser()
parser.add_argument('--master', type=Path)
args = parser.parse_args()
chapters = json.loads((base.parent / 'docs/chapters.js').read_text().split('=',1)[1])
stories = (base / 'story.txt').read_text(encoding='utf-8-sig').strip().split('\n\n')
nav, body = [], []
for chapter, text in zip(chapters, stories, strict=True):
    title, headline, intro, ending, *shots = escape(text).splitlines()
    assert title == chapter['title']
    cid = chapter['id']
    preview = int(shots[0].split(' | ')[0])
    nav.append(f'<a href="#ch{cid}"><img src="frames/{cid}-{preview:03}.jpg" alt=""><b>{cid}</b> {title}</a>')
    def clock(seconds):
        value = int(chapter['start'] + seconds)
        return f'{value//60:02}:{value%60:02}'
    def still(row):
        sec, caption = row.split(' | ')
        # Optional +FF picks an exact frame within the second at 24 fps.
        whole, _, offset = sec.partition('+')
        frame = int(offset or 0)
        assert 0 <= frame < 24
        sec = int(whole) + frame / 24
        suffix = f'-f{frame:02}' if frame else ''
        assert 0 <= sec*24 < chapter['frames']
        src = f'frames/{cid}-{int(whole):03}{suffix}.jpg'
        if args.master:
            subprocess.run(['ffmpeg','-v','error','-y','-ss',str(chapter['start']+sec),
                            '-i',args.master,'-frames:v','1','-vf','scale=1600:900:flags=lanczos',
                            '-q:v','2',base/src],check=True)
        if not (base/src).is_file():
            raise FileNotFoundError(src)
        return f"""<figure><a href="{src}"><img width="1600" height="900" loading="lazy"
          src="{src}" alt="{caption}"></a><figcaption><time>{clock(sec)}</time>{caption}</figcaption></figure>"""
    hero = shots.pop(0)
    panels = ''.join(still(row) for row in shots)
    body.append(f"""<section id="ch{cid}">
    <header><span>{cid} &nbsp; / &nbsp; {clock(0)}</span><a href="#contents">Chapters ↑</a></header>
    <h2>{title}</h2><div class="lead">{still(hero)}<article><h3>{headline}</h3>
    <p>{intro}</p><p>{ending}</p></article></div><div class="grid">{panels}</div></section>""")

(base/'index.html').write_text(f"""<!doctype html>
<html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Deep Space Surveillance · A film guide by HITOSU</title>
<link rel="stylesheet" href="guide.css">
<div class="bar"><a href="#top"><img src="hitosu.webp" alt="HITOSU"></a>
<a href="#contents">Chapters ↓</a><i></i></div>
<main id="top"><div class="hero">
<h1><img src="wordmark.svg" alt="[DSS] Deep Space Surveillance"></h1>
<span>Film guide &nbsp; / &nbsp; 8 movements &nbsp; / &nbsp; 40:05</span></div>
<div id="contents"><h3>Before you press play</h3>
<p>A ship, a pair of stars, a shape under water.
Eight movements, twenty-four stills and a few things to listen for.</p>
<small>Times refer to the full film. Select a frame to see it at full size.</small>
<nav>{''.join(nav)}</nav></div>
{''.join(body)}<footer>HITOSU &nbsp; / &nbsp; [DSS] <a href="#top">Back to the beginning ↑</a></footer></main>
<dialog aria-label="Frame viewer"><button autofocus aria-label="Close">×</button><img alt="">
<div><button aria-label="Previous frame">←</button><p aria-live="polite"></p><button aria-label="Next frame">→</button></div></dialog>
<script>
const links=[...document.querySelectorAll('figure a')],viewer=document.querySelector('dialog')
links.sort((a,b)=>a.href.localeCompare(b.href))
let pos=0
function show(n){{
 pos=(n+links.length)%links.length
 const link=links[pos],pic=viewer.querySelector('img')
 pic.src=link.href
 pic.alt=link.firstChild.alt
 viewer.querySelector('p').textContent=link.nextElementSibling.firstChild.textContent+'   /   '+pic.alt
 if(!viewer.open)viewer.showModal()
}}
links.forEach((link,n)=>link.onclick=e=>{{e.preventDefault();show(n)}})
const [closeButton,prev,next]=viewer.querySelectorAll('button')
closeButton.onclick=()=>viewer.close()
prev.onclick=()=>show(pos-1)
next.onclick=viewer.querySelector('img').onclick=()=>show(pos+1)
viewer.onclick=e=>{{if(e.target===viewer)viewer.close()}}
viewer.onkeydown=e=>{{if(e.key==='ArrowLeft')show(pos-1);if(e.key==='ArrowRight')show(pos+1)}}
document.addEventListener('scroll',()=>{{
 document.querySelector('.bar i').style.transform='scaleX('+scrollY/Math.max(1,document.documentElement.scrollHeight-innerHeight)+')'
}},{{passive:true}})
</script></html>""",encoding='utf8')

site = base.parent/'docs/guide'
site.mkdir(exist_ok=True)
for name in ['index.html','guide.css','hitosu.webp','wordmark.svg']:
    shutil.copyfile(base/name, site/name)
(site/'frames').mkdir(exist_ok=True)
for frame in (base/'frames').glob('*.jpg'):
    if frame.name in ''.join(body):
        shutil.copyfile(frame, site/'frames'/frame.name)
