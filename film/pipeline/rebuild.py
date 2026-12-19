"""Clean picture build. One isolated GL context per segment. 24 fps, [a,b)."""
import os,sys,subprocess as sp,json,bisect
from pathlib import Path
here=Path(__file__).resolve().parent
root=here.parent
cache=root/'Rebuild'
spec=[(1,0,8304,'render'),(2,0,1005,'passage'),(2,1005,6972,'voyage'),(3,0,5833,'render'),(4,0,7752,'render'),(5,0,552,'open5'),(5,552,6864,'film'),(6,0,720,'intro3'),(6,720,9765,'render6'),(7,0,1020,'minute'),(7,1020,5108,'flow'),(7,5108,5889,'early'),(7,5889,6385,'recede'),(8,0,528,'intro'),(8,528,5280,'chapter'),(8,5280,5850,'home')]
def path(k):
 n,a,b,name=spec[k]
 return cache/f'{n:02}_{a:04}_{name}.mp4'
def ff(*args):sp.run(['ffmpeg','-v','error','-xerror','-n',*args],check=True)
def check(p,n):
 v=json.loads(sp.check_output(['ffprobe','-v','error','-select_streams','v:0','-show_streams','-of','json',p]))['streams'][0]
 assert (int(v['nb_frames']),v['width'],v['height'],v['r_frame_rate'])==(n,3840,2160,'24/1'),p
 if (v['has_b_frames'],v['time_base'])!=(2,'1/12288'):
  raise ValueError(f'{p}: expected reorder delay 2 and time base 1/12288 for seamless stream copy')
 # Packet-copy splices require closed boundaries even with adaptive B frames.
 boundary={8304:8234,6385:6288,496:399}.get(n)
 if boundary is not None:
  packets=json.loads(sp.check_output(['ffprobe','-v','error','-select_streams','v:0','-show_entries','packet=pts,flags','-of','json',p]))['packets']
  if 'K' not in packets[boundary]['flags'] or sorted(x['pts'] for x in packets[:boundary])!=list(range(0,boundary*512,512)):
   raise ValueError(f'{p}: missing clean splice at frame {boundary}. Re-encode with forced IDR.')
def part(k,test):
 n,a,b,name=spec[k]
 folder=root/('Track01_R5' if n==1 else f'Track{n:02}')
 os.chdir(folder);sys.path.insert(0,str(folder))
 src=folder/(name+'.py')
 sys.argv=[str(src),'run']
 if n==1:
  os.environ['DSS_TEST_NOZZLE']='1';sys.argv=[str(src),'3840','nozzle-preview']
 if name=='intro':sys.argv=[str(src),'3840']
 if name=='home':sys.argv=[str(src)]
 ns=dict(__file__=str(src),__name__='restore_segment')
 text=src.read_text(encoding='utf-8-sig')
 marker={'intro3':'if proof:', 'home':'if test:', 'intro':"old='../Track07", 'chapter':"if sys.argv[1]=='windtest':"}.get(name)
 if n==7:marker='if proof:'
 if marker:text=text[:text.rindex('\n'+marker)]
 exec(compile(text,str(src),'exec'),ns)
 if n==1:ns['bassEvents'].clear()
 last=-1
 def frame(i):
  nonlocal last
  if n==7:return ns['frame7'](i/24)
  if name=='intro':return ns['draw'](i/24)
  if name=='home':return ns['frame'](3600+i-5280)
  if name=='chapter':return ns['render'](i)
  if name=='open5':return ns['draw'](i)
  if name=='passage':return ns['take'](i)
  if name in ('voyage','film','render6'):
   j=bisect.bisect_right(ns['edit_bounds' if name=='voyage' else 'cuts'],i)-1
   if j!=last:
    if name=='voyage':ns['objects']=ns['prepare'](j)
    elif name=='film':
     kind=ns['plans'][j][1];key='array' if kind==11 else 'pair' if kind in (1,7,8,9) else 'worlds'
     if key not in ns['cache']:ns['cache'][key]=ns['shader'](key)
     ns['p'],ns['draw']=ns['cache'][key]
    else:
     key='near' if j<=5 or j in (12,13,14,15) else 'deep'
     if key not in ns['cache']:ns['cache'][key]=ns['shader'](key)
     ns['p'],ns['draw']=ns['opening'] if j==1 else ns['cache'][key]
    last=j
   if name=='voyage':return ns['frame'](j,i,ns['objects'])
   return ns['frame'](j,i)
  return ns['frame'](i)
 rgb=n==3 or name in ('passage','intro')
 if test:
  for i in (a,(a+b)//2,b-1):
   data=frame(i)
   assert len(data)==3840*2160*(3 if rgb else 1.5),(i,len(data))
  print('OK',k,name,a,b);return
 dest=path(k);tmp=dest.with_suffix('.partial.mp4')
 vf=['-vf','vflip,scale=out_color_matrix=bt709:out_range=tv,format=yuv420p'] if rgb else []
 cmd=['ffmpeg','-v','error','-n','-f','rawvideo','-pix_fmt','rgb24' if rgb else 'nv12','-s','3840x2160','-r','24','-i','-',*vf,*'-an -color_primaries bt709 -color_trc bt709 -colorspace bt709 -c:v h264_nvenc -preset p6 -profile:v high -b:v 46M -maxrate 58M -bufsize 92M -g 48 -bf 2'.split(),*(['-forced-idr','1','-force_key_frames',str((6288-a)/24)] if name=='recede' else ['-forced-idr','1','-force_key_frames',str(8234/24)] if n==1 else []),tmp]
 with sp.Popen(cmd,stdin=sp.PIPE) as enc:
  with enc.stdin:
   for i in range(a,b):
    enc.stdin.write(frame(i))
    if i%240==0:print(n,i,flush=True)
  assert enc.wait()==0
 check(tmp,b-a);tmp.rename(dest)
if __name__=='__main__' and sys.argv[1] in ('smoke','run'):
 cache.mkdir(exist_ok=True)
 part(int(sys.argv[2]),sys.argv[1]=='smoke')
