from pathlib import Path
import sys,os,numpy as np,json,gzip,subprocess as sp
from PIL import Image
base=Path('Film').resolve();six=base/'06';seven=base/'07';six.mkdir(exist_ok=True)
os.chdir(base.parents[1]/'Track06');sys.path.insert(0,str(Path.cwd()))
code=lambda p:Path(p).read_text(encoding='utf-8-sig')
film=code('../Track05/film.py')
exec(film[film.index('quad='):film.index('post=c.program')])
w=code('../Track05/worlds.glsl')
head=lib+code('../Track05/base.glsl')+'const float TAU=6.2831853;\n'+w[:w.index('vec3 giant')]+code('space.inc')+code('dive12.inc')
intro=code('intro3.py');exec(intro[intro.index('raw=code'):intro.index('p=c.program')])
from cut6 import cuts
post=[quad,lib+code('../Track04/post.frag')]
sixsh={'post':post,'opening':[quad,src],'continuation':[quad,src.replace(code('orbit.inc')+code('sky3.frag'),code('orbit6.inc')+code('continuation.frag'))]}
for k in ['near','deep']:sixsh[k]=[quad,head+code(k+'.frag')]
def points(name,v,f):
 v=v.replace('gl_VertexID','int(gl_InstanceIndex)').replace('gl_PointSize','extent6').replace('void main()', 'out vec2 point6;float extent6;void star6main()')
 v+='\nvoid main(){star6main();point6=vec2(gl_VertexID&1,gl_VertexID>>1);gl_Position.xy+=(point6-.5)*extent6*2.*dimsPB.xy/vec2(3840.,2160.);}'
 sixsh[name]=[v,'in vec2 point6;\n'+f.replace('gl_PointCoord','point6')]
for j in [0,1]:
 points('dust'+str(j),'uniform float clock;uniform vec4 drums;\n'+code(['orbit.inc','orbit6.inc'][j])+code(['weave3.vert','dust6.vert'][j]),intro.split("fragment_shader='")[-1].split("')")[0].replace('\\n','\n'))
r=code('render6.py')
points('web',code('web.vert').replace('void main()',code('dive12.inc')+'void main()'),r.split("fragment_shader='")[1].split("')")[0].replace('\\n','\n'))
points('arm',code('arm11.vert').replace('void main()',code('dive12.inc')+'void main()'),code('arm11.frag'))
(six/'programs.json').write_text(json.dumps(dict(shaders=sixsh,bounds=cuts)))
root7=Path('../Track07')
title=code(root7/'title7.py');orig=code
exec(title[title.index('def code('):title.index("p,draw=shader")])
exec(title[title.index('def interaction7'):title.index('obj=c.program')])
sh={'post':post,'start':[quad,head+code('deep.frag')]}
for n in ['furnace','carbon','tide','vault']:
 f=head+code(root7/(n+'.frag'))
 f=f.replace('uniform float power7[10];','uniform vec4 pow7[10];')
 import re
 f=re.sub(r'power7\[(\w+)\]',r'pow7[\1].x',f)
 sh[n]=[quad,f]
for name,vs,fs in [('field','field7','field'),('strip','near7','field'),('hall','hall','hall')]:
 sh[name]=[code(root7/(vs+'.vert')),code(root7/(fs+'.frag'))]
for k,n in [('atoms','flow'),('dna','recede')]:
 source=title
 for l in code(root7/(n+'.py')).splitlines():
  if l.startswith('source=source.replace("code(root7/'):exec(l)
 v,f=eval('('+source.split('obj=c.program(vertex_shader=')[1].split("\nobj['paint']")[0][:-1].replace(',fragment_shader=',',')+')')
 v=v.replace('binding=3','binding=21').replace('flat out mat3 illumination;', 'flat out vec3 il0,il1,il2;mat3 illumination;').replace('void main()', 'void atomsMain()').replace('outerProduct(power,dir)','mat3(power*dir.x,power*dir.y,power*dir.z)')+'\nvoid main(){atomsMain();il0=illumination[0];il1=illumination[1];il2=illumination[2];}'
 f=f.replace('flat in mat3 illumination;', 'flat in vec3 il0,il1,il2;').replace('illumination*','mat3(il0,il1,il2)*')
 sh[k]=[v,f]
(seven/'programs.json').write_text(json.dumps(dict(shaders=sh,bounds=[0,540,2220,3061,5108,6385])))
if 'shaders' in sys.argv:quit()
def dump(n,a):(six/(n+'.bin')).write_bytes(gzip.compress(a.tobytes(),3,mtime=0))
from network import fibres
from currents import path
dump('fibres',fibres());dump('pen',path().astype('f2'))
exec(r[r.index('def arm11'):r.index(' prog=c.program',r.index('def arm11'))]+' return data')
dump('arm',arm11())
score=np.load('Cues.npy').astype('f4')
a=np.loadtxt('Light.tsv');score[:720,:4]=a[:720]
for i in range(720,cuts[2]):
 m=min(1.,(i-720)/22);score[i,:4]=(1-m)*a[min(i,len(a)-1)]+m*score[i,[2,3,2,1]]
dump('score',score[:,:16])
(seven/'last.json').write_text(json.dumps(score[-1,:16].tolist()))
for dst in (six,seven):
 for n,f in zip(['gas','art','world','moon','milky','stone','cosmos','saturn','curtains'],['../Track04/Nebula.png','../Track05/Flow.png','../Track03/8k_jupiter.jpg','../Track03/8k_moon.jpg','../Track04/SkyBelt.png','../Track02/Belt_Minerals.png','Cosmos.png','../Track03/8k_saturn.jpg','Aurora7.png']):
  if dst==seven and n not in ['cosmos','gas','art','milky','stone']:continue
  im=Image.open(f).convert('RGB')
  if n!='curtains':im=im.transpose(Image.Transpose.FLIP_TOP_BOTTOM)
  else:im=im.convert('L')
  im.thumbnail((3072,3072));im.save(dst/(n+'.jpg'),quality=96,subsampling=0)
 i=dst.name;audio=next(Path('../..').glob('*Remastered/*'+i+' *.flac'))
 sp.run(['ffmpeg','-v','error','-y','-i',audio,'-vn','-c:a','aac','-b:a','320k',dst/(i+'.m4a')],check=True)

