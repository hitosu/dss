"""Bake visible surfaces from cover_pass and cover_probe for the small camera baseline."""
from pathlib import Path
import os,json
import numpy as np
from PIL import Image
from scipy.ndimage import maximum_filter,gaussian_filter,distance_transform_edt
base=Path(__file__).resolve().parent
os.chdir(base/'tmp/covers')
out=base/'Film/stills'
def probe_depth():
 import moderngl as gl
 c=gl.create_standalone_context(require=330)
 v=np.load('probe.npy').reshape(-1,3).astype('f')
 p=c.program(vertex_shader='#version 330\nin vec3 v;void main(){gl_Position=vec4(v.xy*2.-1.,1.-32./v.z,1.);}',fragment_shader='#version 330\nout vec4 C;void main(){C=vec4(1.);}')
 buf=c.buffer(v);vao=c.simple_vertex_array(p,buf,'v')
 fb=c.simple_framebuffer((1600,1600));fb.use();fb.clear(depth=1);c.enable(gl.DEPTH_TEST);vao.render()
 z=1-np.frombuffer(fb.read(attachment=-1,dtype='f4',components=1),np.float32).reshape(1600,1600)[::-1]
 np.save('1z.npy',z)
 j=np.load('jet.npy').reshape(88,4,3)[::4]
 (out.parent/'jet.js').write_text('export const nozzle='+json.dumps(j.round(6).tolist(),separators=(',',':'))+';')
import sys
chapters=list(map(int,sys.argv[1:])) or range(1,9)
if 1 in chapters:probe_depth()
def save(im,name,q=88):
 im.save(out/(name+'.webp'),quality=q,method=4,lossless=q==100)
def rgb(n):return Image.open(f'{k}{n}.png').convert('RGB')
for k in chapters:
 prefix='m'+str(k)
 a=rgb('full');b=rgb('back')
 z=np.load(f'{k}z.npy')
 variants=[rgb('light'+str(j)) for j in range(len(list(Path('.').glob(f'{k}light*.png'))))]
 if k==1:
  # The disk at the throat is a separate object in the blend.
  z[905:985,534:626]=np.maximum(z[905:985,534:626],.81)
 if k==2:
  a=Image.fromarray(np.minimum.reduce([np.array(im) for im in variants]))
 if k in (4,8):variants.insert(1,a)
 if k==8:
  # The original stage lighting belongs to the terrain even behind the actor.
  zb=gaussian_filter(z,3)
  z=np.where(z>.0015,z,0.)
 small=(400,400 if k==1 else 225)
 def smallRGB(im):return np.asarray(im.resize(small),dtype='i2')
 diff=np.abs(smallRGB(a)-smallRGB(b)).max(2)
 for im in variants:diff=np.maximum(diff,np.abs(smallRGB(im)-smallRGB(b)).max(2))
 if k==1:diff[:,250:]=0
 mask=np.clip(maximum_filter(diff,5)/5,0,1)
 depth=maximum_filter(z,5)[2::4,2::4]
 if k in [5,6]:
  depth=np.clip((depth-.14)/.86,0,1)**.67
 else:
  good=depth>0
  ix=distance_transform_edt(~good,return_distances=False,return_indices=True)
  if k!=8:depth=depth[tuple(ix)]
  depth=np.clip(depth/np.percentile(depth[good],99),0,1)
  if k==7:depth=np.clip((depth-.64)*2.8,0,1)
  if k==4:
   # The sky is a single distant plane. Only the dish, terrain and
   # receiver light have parallax. Extend the feed depth along its rays.
   yy=np.arange(len(depth))[:,None]
   feed=np.clip((106-yy)/24.,0,1)*np.clip(distance_transform_edt(~good)/5.,0,1)
   depth=depth*(1-feed)+.90*feed
   depth*=np.clip(maximum_filter(mask,9),0,1)
   assert mask[56:125,80:150].max()==0, 'Moon leaked into foreground'

  if k==8:depth[:67,118:282]=np.maximum(depth[:67,118:282],.53)
 depth=gaussian_filter(depth,1.4)
 mask=gaussian_filter(mask,.9)
 if k==1:mask*=np.clip((249-np.arange(400))/5,0,1)
 save(Image.fromarray(np.uint8(np.stack((depth,mask,np.zeros_like(mask)),2)*255)),prefix+'z',100)
 save(b if k==4 else b.resize((1024,1024 if k==1 else 576)),prefix+'b',90 if k==4 else 82)
 # Keep a few extra texels for minification of the original edge.
 A=np.array(a)
 opaque=np.asarray(Image.fromarray(np.uint8(maximum_filter(mask,5)*255)).resize(a.size))
 A[opaque==0]=0
 save(Image.fromarray(A),prefix+'a',91)
 if variants:
  w=480 if k==2 else 800 if k in (3,4,8) else 608
  h=w*9//16
  nx=min(4,len(variants));ny=(len(variants)+nx-1)//nx
  atlas=Image.new('RGB',(w*nx,h*ny),(128,128,128))
  for j,im in enumerate(variants):
   delta=np.array(im,dtype='i2')-np.array(a,dtype='i2')
   frame=Image.fromarray(np.uint8(np.clip(delta if k==2 else delta*.5+128,0,255))).resize((w,h))
   atlas.paste(frame,((j%nx)*w,(j//nx)*h))
  save(atlas,prefix+'f',94 if k!=2 else 84)
 print(k,sum(p.stat().st_size for p in out.glob(prefix+'*.webp')),len(variants))
