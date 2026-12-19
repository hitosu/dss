from pathlib import Path
import subprocess as sp, sys,os,ast
from rebuild import root,here,cache,spec,path,check,ff
def py(*args,cwd=root):
 sp.run([sys.executable,*args],cwd=cwd,check=True)
def names():
 t=ast.parse((root/'assemble_film.py').read_text(encoding='utf-8-sig'))
 return [root/x.value.args[0].value for key in 'ABCDEFGH' for x in t.body if isinstance(x,ast.Assign) and getattr(x.targets[0],'id',None)==key]
def main():
 os.chdir(root)
 if not sys.flags.optimize==0:raise RuntimeError('Run Python without -O')
 assert (root/'Track08/Signals_End_R19.flac').exists()
 assert (root/'Covers/Orbit/PNG_6000/00 HITOSU - Deep Space Surveillance.png').exists()
 cache.mkdir(exist_ok=True)
 test='--smoke' in sys.argv
 for k,(n,a,b,name) in enumerate(spec):
  if test:py(here/'rebuild.py','smoke',str(k));continue
  if not path(k).exists():py(here/'rebuild.py','run',str(k))
  check(path(k),b-a)
 if test:return
 targets=names()
 assert len(targets)==8
 for i,dest in enumerate(targets,1):
  rows=[(path(k),b-a) for k,(n,a,b,name) in enumerate(spec) if n==i]
  listing=cache/f'{i}.ffconcat'
  listing.write_text(''.join(f"file '{p.name}'\nduration {count/24:.9f}\n" for p,count in rows))
  if not dest.exists():
   tmp=cache/f'chapter{i}.working.mp4'
   ff('-f','concat','-safe','0','-i',listing,'-map','0:v','-c','copy',tmp)
   check(tmp,sum(c for p,c in rows));tmp.rename(dest)
  check(dest,sum(c for p,c in rows))
 # Intro renderer reads the prior chapter's final 96 frames. The current 07 has the same ending.
 intro=root/'Track08/intro.py'
 bridge=intro.parent/'Signals_07-08_R15_3840.mp4'
 if not bridge.exists():
  code=intro.read_text(encoding='utf-8-sig').replace('Synthesis_R7_4K.mp4',targets[6].name)
  tmp=intro.with_name('_rebuild_bridge.py')
  tmp.write_text(code,encoding='utf8')
  py(tmp,'3840',cwd=intro.parent)
 check(bridge,624)
 (root/'FullFrame').mkdir(exist_ok=True)
 for name in ['01-07','01-08']:
  if (root/f'FullFrame/HITOSU_DSS_{name}_4K.mp4').exists():raise FileExistsError('Use an empty FullFrame in a fresh extraction')
 py(root/'assemble_film.py')
 check(root/'FullFrame/HITOSU_DSS_01-08_4K.mp4',57725)
if __name__=='__main__':main()
