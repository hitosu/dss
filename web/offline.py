"""Build the local player directly from the chapter manifest. No HTTP server."""
from pathlib import Path
import sys,contextlib
import base64,os,json,zipfile,re,gzip,hashlib
os.chdir(Path(__file__).resolve().parent)
root=Path('../docs')
local='--zip' not in sys.argv
target=Path('../build/Local')
target.parent.mkdir(exist_ok=True)
if local:(target/'Data').mkdir(parents=True,exist_ok=True)
def read(name):return (root/name).read_text(encoding='utf8')
def url(name):return 'data:image/'+('svg+xml' if name.endswith('.svg') else 'webp')+';base64,'+base64.b64encode((root/name).read_bytes()).decode()
def imports(s):return re.sub('^import .*$', '',s,flags=re.M).replace('export ','')
clips=json.loads(read('chapters.js').split('=',1)[1])
out=Path('../build/DSS_Local.zip')
css=read('style.css').replace('url(orbit.webp)','url('+url('orbit.webp')+')')
css+="""
#archive{margin:auto;background:#081d21f7;color:#fff4df;border:1px solid #deb97974;border-radius:16px;width:min(90vw,380px);padding:24px;font:16px Arial,sans-serif;text-align:center}
#archive::backdrop{background:#00101288;backdrop-filter:blur(5px)}
#pickHint{font-size:14px;line-height:1.45;margin:14px 0;color:#bed6d6}
#archive label{display:block;background:#ffe6b2;color:#10272b;font-weight:bold;cursor:pointer;padding:13px;border-radius:8px}
"""
page=read('index.html').split('<script type="module"')[0].replace('<link rel="stylesheet" href="./style.css">','<style>'+css+'</style>').replace('./wordmark.svg',url('wordmark.svg')).replace('./hitosu.webp',url('hitosu.webp'))
page=page.replace('./youtube.webp',url('youtube.webp'))
page+='''<dialog id="archive"><strong>HITOSU · [DSS]</strong><p id="pickHint">Choose the original ZIP so Chrome can read chapter data.</p><label>Choose ZIP<input hidden type="file" id="pick"></label></dialog>'''
player=imports(read('diagnostics.js'))+'\n'+imports(read('player.js')).replace("import(dir+'signal.js')","Promise.resolve(modules[clip.id])").replace("fetch(dir+path+'?v='+hash,{signal})","embedded(clip.id+'/'+path,signal)")
player=player.replace("WebGPU unavailable. Use HTTPS or localhost in Chrome.","WebGPU unavailable. Open the film in Chrome with WebGPU enabled.")
thumbs={p.stem:url('stills/'+p.name) for p in (root/'stills').glob('[cm]*.webp')}
js="'use strict';const thumbs="+json.dumps(thumbs)+';'
js+=imports(read('shards.js'))+imports(read('jet.js'))
js+=imports(read('menu3d.js'))+imports(read('previews.js')).replace("'./stills/'+name+'.webp'","thumbs[name]")
js=js.replace('./contact.webp',url('contact.webp')).replace('./orbit.webp',url('orbit.webp')).replace('./wordmark.svg',url('wordmark.svg')).replace('./hitosu.webp',url('hitosu.webp'))
js+=';const modules={};'
for clip in clips:
 cid=clip['id']
 if cid=='07':
  js+='modules["07"]=modules["06"];'
  continue
 if cid=='05':
  js+='modules["05"]=modules["04"];'
  continue
 js+='modules["'+cid+'"]=(()=>{'+imports(read(cid+'/signal.js'))+';return {signal}})();'
js+=imports(read('gpu.js'))+';const clips='+json.dumps(clips)+';'
offsets=[];entries={};seen={}
if local:page=page.split('<dialog id="archive">')[0]
with (contextlib.nullcontext() if local else zipfile.ZipFile(out,'w',zipfile.ZIP_DEFLATED,compresslevel=3)) as z:
 for part in (root/'guide').rglob('*'):
  if part.is_file():
   path=part.relative_to(root)
   if local:
    import shutil
    (target/path).parent.mkdir(exist_ok=True,parents=True)
    shutil.copyfile(part,target/path)
   else:z.write(part,path.as_posix())
 for clip in clips:
  for name,size,h in clip['files'].values():
   path=clip['id']+'/'+name
   if path in entries:continue
   raw=(root/path).read_bytes()
   assert len(raw)==size and hashlib.sha256(raw).hexdigest()[:12]==h,path
   digest=hashlib.sha256(raw).digest()
   if digest in seen:
    entries[path]=seen[digest];continue
   payload=gzip.compress(raw,1,mtime=0)
   first=len(offsets)
   for i in range(0,len(payload),1572864):
    file='Data/'+str(len(offsets))+'.js'
    chunk=b'document.currentScript.chunk="'+base64.b64encode(payload[i:i+1572864])+b'";'
    if local:
     (target/file).write_bytes(chunk)
     offsets.append(None)
     continue
    z.writestr(file,chunk)
    info=z.getinfo(file)
    offsets.append([info.header_offset+30+len(file),info.compress_size])
   entries[path]=seen[digest]=[first,len(offsets)-first]
 if local:
  reader=Path('phone-reader.js').read_text(encoding='utf8')
  reader=reader[reader.index('function localScript'):reader.index('  const [start,len]')]+"  return from64(await localScript('Data/'+id+'.js'))\n"+reader[reader.index(' }finally'):]
  js+='const entries='+json.dumps(entries)+';'+reader+';(()=>{'+player+'})();'
  assert not re.search(r'\bfetch\(|\bimport\(|</script>|\./stills/',js)
  (target/'index.html').write_text(page+'<script>'+js+'</script></body></html>',encoding='utf8')
  print((target/'index.html').resolve(),len(offsets))
  sys.exit(0)
 mark=hashlib.sha256((js+str(offsets)).encode()).hexdigest()
 z.writestr('Data/id',mark,compress_type=zipfile.ZIP_STORED)
 js+='const markerOffset='+str(z.getinfo('Data/id').header_offset+37)+',buildId="'+mark+'",entries='+json.dumps(entries)+',offsets='+json.dumps(offsets)+';'
 js+=Path('phone-reader.js').read_text(encoding='utf8')+';(()=>{'+player+'})();'
 assert not re.search(r'\bfetch\(|\bimport\(|</script>|\./stills/',js)
 z.writestr('Open.html',page+'<script>'+js+'</script></body></html>')

