import subprocess as sp,json,os,sys
from pathlib import Path
import numpy as np
from life8 import bounds
here=Path(__file__).resolve().parent;os.chdir(here)
track=next(Path('../..').glob('*Remastered/* 08 *.flac'))
f='Unidentified_Signals_R36_4K.mp4'
# Include the colony dissolve and the exit through the eye.
mantle36={*range(5),*range(7,15)}
parts=['entry15.mp4']+[('r36_' if j in mantle36 else '')+f'shot{j:02}.mp4' for j in range(17)]+['chorus24.mp4']
def probe(n):
 return json.loads(sp.check_output(['ffprobe','-v','error','-show_streams','-of','json',str(n)]))['streams']
def assemble():
 from tail19 import make
 soundtrack=make(track)
 if not Path('entry15.mp4').exists() or Path('Signals_07-08_R15_3840.mp4').stat().st_mtime > Path('entry15.mp4').stat().st_mtime:
  sp.run('ffmpeg -y -v error -ss 4 -i Signals_07-08_R15_3840.mp4 -an -map 0:v:0 -frames:v 528 -c:v h264_nvenc -preset p5 -profile:v high -b:v 48M -maxrate 58M -bufsize 96M -g 48 -bf 2 -color_primaries bt709 -color_trc bt709 -colorspace bt709 entry15.mp4'.split(),check=True)
 for n,l in zip(parts,np.diff([0,*bounds,5850])):
  v=probe(n)[0]
  assert int(v['nb_frames'])==l and v['width']==3840 and v['r_frame_rate']=='24/1',(n,l,v['nb_frames'])
 Path('assembly.txt').write_text(''.join(f"file '{n}'\n" for n in parts))
 sp.run(['ffmpeg','-v','error','-y','-f','concat','-safe','0','-i','assembly.txt','-i',str(soundtrack),'-map','0:v:0','-map','1:a:0','-af','apad=whole_dur=243.75','-c:v','copy','-c:a','aac','-b:a','320k','-movflags','+faststart','working.mp4'],check=True)
 v,a=probe('working.mp4')
 assert int(v['nb_frames'])==5850 and a['channels']==2 and abs(float(v['duration'])-float(a['duration']))<.002
 print(v['duration'],a['duration'])
 Path('working.mp4').replace(f)
if __name__=='__main__':assemble()
