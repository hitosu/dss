from pathlib import Path
import os,sys,re,subprocess as sp,json,shutil
import numpy as np
base=Path(__file__).resolve().parent
root=base.parent
assets=base/'site/assets'
def read(n):return Path(n).read_text(encoding='utf-8-sig')
def cut(s,a,b):return s[s.index(a):s.index(b,s.index(a)+len(a))]
def save(n,s):(base/'tmp'/(n+'.glsl')).write_text(s,encoding='utf8')
def img(name,path,limit=2048,gray=False):
 dest=assets/(name+'.jpg')
 if not dest.exists():
  from PIL import Image
  im=Image.open(path).convert('L' if gray else 'RGB')
  im.thumbnail((limit,limit),Image.Resampling.LANCZOS)
  im.save(dest,quality=96,subsampling=0,optimize=True)
def audio(k,start,count):
 dst=assets/(k+'.m4a')
 if dst.exists() and dst.stat().st_size:return
 src,=root.parent.glob('*Remastered/*'+k+' *.flac')
 sp.run(['ffmpeg','-loglevel','error','-y','-ss',str(start/24),'-i',src,'-t',str(count/24),'-vn','-c:a','aac','-b:a','320k','-movflags','+faststart',dst],check=True)
def wrap(s,textures):
 s=re.sub(r'uniform\s+\w+\s+[^;]+;','',s)
 s=s.replace('in vec2 uv;','layout(location=0) in vec2 uv;').replace('out vec4 frag;','layout(location=0) out vec4 frag;')
 pre="""#version 450
layout(binding=0) uniform U{vec4 data[10];};
layout(binding=1) uniform sampler linearS;
float T,phase,clock;
int shot;
vec4 drums,s0,s1,s2,mag0,mag1,mag2;
vec2 note;
"""
 for i,n in enumerate(textures):
  pre+=f'layout(binding={i+2}) uniform texture2D tex{i};\n'
  s=re.sub(r'(texture(?:Lod)?\s*\(\s*)'+n+r'\s*,',rf'\1sampler2D(tex{i},linearS),',s)
 return pre+s.replace('void main(){','''void main(){
 T=data[0].x;phase=data[0].y;shot=int(data[0].z);clock=T;
 drums=data[1];s0=data[2];s1=data[3];s2=data[4];note=data[5].xy;
 mag0=data[6];mag1=data[7];mag2=data[8];''')
os.chdir(root/'Track04')
common=read('common.inc')
common=cut(common,'float key(','vec3 relicResponse')+cut(common,'float sat(','float noiseAt')+cut(common,'mat2 turn(','float keys(')+cut(common,'vec3 bulb=','uniform sampler2D allSky')
if '04' in sys.argv:
 f=read('space.frag')
 src=common+read('binary.inc').split('vec3 plasma')[0].split('float cloud(')[0]+'float cloud(vec2 p){return dot(fogAt(p),vec3(.42,.38,.2));}\n'
 src+=f[:f.index('vec3 shell(')]+cut(f,'vec3 jet(','// Disc overlap')+cut(f,'void main(){','// Thin refracting')
 src+=cut(f,'vec3 c=skyField','vec3 hue=').replace('skyRay-bend','skyRay')
 src+='if(shot==12)c+=galaxy(p,1.38-.16*u,.37,.95+.19*u,rose,-1.);else{vec2 q=turn(.56)*p/(.77+.48*u);c+=jet(q,ice,u);'
 src+=cut(f,'c+=galaxy(q,1.36','}else if(shot==14')+'}\n'+f[f.rindex('for(int k=0;k<12;k++){'):]
 save('relic',wrap(src,['gas']))
 notes=np.load('Notes.npy');score=np.load('Score.npy')
 exec(cut(read('render.py'),'magnetic=np','kicks=['))
 start,end=2124,2534
 i=np.arange(start,end);mask=i<2408
 a=np.zeros((len(i),40),'<f4')
 a[:,0]=i/24;a[:,1]=np.where(mask,(i-start)/284,(i-2408)/126);a[:,2]=np.where(mask,11,12)
 a[:,4:8]=score[i,:4];a[:,8:22]=notes[i,:14];a[:,24:36]=magnetic[i]
 a.tofile(assets/'04.bin')
 img('nebula','Nebula.png')
 audio('04',start,len(i))
if '06' in sys.argv:
 os.chdir(root/'Track06')
 f=read('near.frag')
 w=read('../Track05/worlds.glsl')
 src=common+read('../Track05/base.glsl')+'const float TAU=6.2831853;\n'+w[:w.index('float atlas')]+read('space.inc')
 src+=f[:f.index('float ringTransmission')]+cut(f,'float advance8','void main()')+cut(f,'void main(){','if(shot==2')+f[f.index('if(shot==5||shot==12'):]
 save('duet',wrap(src,['gas','milky','cosmos','moon','curtains','art','world','saturn']))
 exec(read('cut6.py').split("if __name__")[0])
 i=np.arange(304*24,339*24)
 a=np.zeros((len(i),40),'<f4')
 a[:,0]=i/24;a[:,2]=np.where(i<cuts[15],14,15)
 a[:,1]=np.where(i<cuts[15],(i-cuts[14])/(cuts[15]-cuts[14]),(i-cuts[15])/(cuts[16]-cuts[15]))
 a[:,4:20]=np.load('Cues.npy')[i,:16]
 a.tofile(assets/'06.bin')
 img('sky','../Track04/SkyBelt.png');img('cosmos','Cosmos.png');img('curtains','Aurora7.png',2048,True);img('moon','../Track03/8k_moon.jpg')
 audio('06',i[0],len(i))

