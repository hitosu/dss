"""Run from DSS Film. Join eight masters on closed GOPs."""
from pathlib import Path
import subprocess as sp,json,tempfile
A=Path('Track01_R5/Deep_Space_Probe_R5_14_4K.mp4')
B=Path('Track02/Pulsar_Beam_R36_4K.mp4')
jump=Path('Track02/Probe_to_Pulsar_Jump_4K.mp4')
music=next(Path('..').glob('*Remastered'))
C=Path('Track03/Voyager_R30_4K.mp4')
D=Path('Track04/Relic_Radio_Waves_R30_4K.mp4')
E=Path('Track05/Gravitational_Surge_R9_4K.mp4')
F=Path('Track06/Dark_Matter_R16_4K.mp4')
G=Path('Track07/Synthesis_R8_4K.mp4')
H=Path('Track08/Unidentified_Signals_R38_4K.mp4')
bridge=Path('Track08/Signals_07-08_R15_3840.mp4')
tail=Path('Track08/Signals_End_R19.flac')
prev=Path('FullFrame/HITOSU_DSS_01-07_4K.mp4')
dest=Path('FullFrame/HITOSU_DSS_01-08_4K.mp4')
def ff(*args):
 for i,arg in enumerate(args):
  if str(arg).lower().endswith('.flac') and args[i-1]!='-i':raise ValueError('Invalid FLAC input')
 sp.run(['ffmpeg','-v','error','-xerror','-n',*args],check=True)
def probe(p):
 return json.loads(sp.check_output(['ffprobe','-v','error','-show_streams','-of','json',p]))['streams']
if not prev.exists() and (not jump.exists() or jump.stat().st_mtime < max(p.stat().st_mtime for p in (A,B,Path('Track02/bridge27.py')))):sp.run(['python','bridge27.py'],cwd='Track02',check=True)
with tempfile.TemporaryDirectory(dir='FullFrame') as tmp:
 d=Path(tmp)
 if prev.exists():
  ff('-i',prev,'-map','0:v','-frames:v','51778','-c:v','copy',d/'prefix.mp4')
  takes=[('prefix',51778)]
 else:
  ff('-i',A,'-frames:v','8234','-map','0:v','-c','copy',d/'a.mp4')
  ff('-ss','3.083333333','-i',jump,'-frames:v','70','-an','-c:v','h264_nvenc','-preset','p6','-b:v','48M','-bf','2','-g','48','-color_primaries','bt709','-color_trc','bt709','-colorspace','bt709',d/'jump.mp4')
  ff('-i',B,'-map','0:v','-c','copy',d/'b.mp4')
  ff('-i',C,'-map','0:v','-c','copy',d/'c.mp4')
  takes=[('a',8234),('jump',70),('b',6972),('c',5833)]
  ff('-i',D,'-map','0:v','-c','copy',d/'d.mp4')
  takes.append(('d',7752))
  ff('-i',E,'-map','0:v','-c','copy',d/'e.mp4')
  takes.append(('e',6864))
 listing=''
 if not prev.exists():takes.append((F.resolve().as_posix()[:-4],9765))
 if not prev.exists():
  ff('-i',G,'-map','0:v','-frames:v','6288','-c:v','copy',d/'g.mp4')
  takes.append(('g',6288))
 # The closed GOP starts one frame before the four-second transition.
 ff('-ss','262','-i',G,'-i',bridge,'-filter_complex',
    '[0:v]trim=end_frame=1,setpts=PTS-STARTPTS[x];[1:v]trim=end_frame=96,setpts=PTS-STARTPTS[y];[x][y]concat=n=2:v=1:a=0[v]',
    '-map','[v]','-r','24','-c:v','h264_nvenc','-preset','p6','-b:v','60M','-bf','2','-g','48','-color_primaries','bt709','-color_trc','bt709','-colorspace','bt709',d/'cell.mp4')
 ff('-i',H,'-map','0:v','-c:v','copy',d/'h.mp4')
 takes.extend([('cell',97),('h',5850)])
 assert sum(n for _,n in takes)==57725
 for name,n in takes:
  v=probe(d/(name+'.mp4'))[0]
  assert int(v['nb_frames'])==n
  listing+=f"file '{name}.mp4'\nduration {n/24:.9f}\n"
 (d/'list.txt').write_text(listing)
 p=d/'film.mp4'
 ff('-f','concat','-safe','0','-i',d/'list.txt','-i',next(music.glob('*01 Deep*.flac')),'-i',next(music.glob('*02 Pulsar*.flac')),'-i',next(music.glob('*03 Voyager.flac')),'-i',next(music.glob('*04 Relic*.flac')),'-i',next(music.glob('*05 Grav*.flac')),'-i',next(music.glob('*06 Dark*.flac')),'-i',next(music.glob('*07 Synth*.flac')),'-i',tail,'-filter_complex','[1:a][2:a][3:a][4:a][5:a][6:a][7:a][8:a]concat=n=8:v=0:a=1,apad=whole_dur=2405.208333[a]','-map','0:v','-map','[a]','-map_metadata','-1','-metadata','artist=HITOSU','-metadata','title=[DSS] DEEP SPACE SURVEILLANCE','-c:v','copy','-c:a','aac','-b:a','384k','-movflags','+faststart',p)
 v,a=probe(p)
 print(v['nb_frames'],v['duration'],a['duration'],flush=True)
 assert int(v['nb_frames'])==57725 and v['width']==3840 and v['height']==2160 and abs(float(v['duration'])-57725/24)<.00001 and abs(float(a['duration'])-2405.208333)<.001
 pts=sorted(int(x) for x in sp.check_output(['ffprobe','-v','error','-select_streams','v','-show_entries','packet=pts','-of','csv=p=0',p]).split())
 # AAC priming can move video by a constant offset in mixed-stream concat.
 if pts[0]!=0:
  offset=pts[0]
  assert pts==[offset+i*512 for i in range(57725)] and 0<offset<=512
  aligned=d/'aligned.mp4'
  ff('-i',p,'-map','0:v','-map','0:a','-c','copy','-bsf:v',f'setts=pts=PTS-{offset}:dts=DTS-{offset}','-movflags','+faststart',aligned)
  aligned.replace(p)
  v,a=probe(p)
  print('Aligned',v['start_time'],a['start_time'],v['duration'],a['duration'],flush=True)
  assert float(v['start_time'])==float(a['start_time'])==0 and abs(float(a['duration'])-2405.208333)<.001
  pts=sorted(int(x) for x in sp.check_output(['ffprobe','-v','error','-select_streams','v','-show_entries','packet=pts','-of','csv=p=0',p]).split())
 assert pts==[i*512 for i in range(57725)]
 def video_hash(path,start=0,count=None):
  args=['ffmpeg','-v','error','-ss',str(start),'-i',path,'-map','0:v']
  if count:args+=['-frames:v',str(count)]
  return sp.check_output(args+['-c','copy','-bsf:v','h264_mp4toannexb','-f','hash','-hash','sha256','-'])
 checks=[(B,346,6972),(C,636.5,5833),(D,21109/24,7752),(E,28861/24,6864)]
 if prev.exists():checks=[(prev,0,51778)]
 else:checks.append((F,35725/24,9765))
 if not prev.exists():checks.append((G,45490/24,6288))
 checks.extend([(d/'cell.mp4',51778/24,97),(H,51875/24,5850)])
 from concurrent.futures import ThreadPoolExecutor
 pool=ThreadPoolExecutor(1)
 decode=pool.submit(ff,'-hwaccel','cuda','-hwaccel_output_format','cuda','-i',p,'-f','null','-')
 for src,start,n in checks:
  assert video_hash(src,0,n)==video_hash(p,start,n),src
  print('Verified video',src,flush=True)

 decode.result()
 pool.shutdown()
 p.replace(dest)

