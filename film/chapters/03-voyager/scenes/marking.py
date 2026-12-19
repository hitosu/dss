"""Original cut-stencil lettering in hull UVs. Stable chips at every distance."""
from PIL import Image,ImageDraw
from scipy.ndimage import distance_transform_edt, gaussian_filter
import numpy as np
def marking():
 W,H=2400,480
 im=Image.new('L',(W,H))
 draw=ImageDraw.Draw(im)
 rng=np.random.default_rng(3179)
 for i,ch in enumerate('VOYAGER'):
  x0=49+i*335+int(rng.integers(-4,5))
  y0=82+int(rng.integers(-4,5))
  def cut(*p,val=255):
   draw.polygon([(x0+round(x*2.49+(100-y)*.31),y0+round(3*y)) for x,y in zip(p[::2],p[1::2])],val)
  if ch=='V':cut(0,0,24,0,50,76,76,0,100,0,63,100,37,100)
  if ch in 'OG':
   cut(19,0,81,0,100,16,100,84,81,100,19,100,0,84,0,16)
   cut(29,18,71,18,78,24,78,76,71,82,29,82,22,76,22,24,val=0)
   if ch=='O':cut(47,-1,53,-1,53,101,47,101,val=0)
   else:
    cut(63,30,103,30,103,48,63,48,val=0)
    cut(52,47,100,47,100,63,52,63)
  if ch=='Y':cut(0,0,25,0,50,42,75,0,100,0,61,63,61,100,39,100,39,63)
  if ch=='A':
   cut(0,100,37,0,63,0,100,100,76,100,68,77,32,77,24,100)
   cut(37,60,50,21,63,60,val=0)
   cut(47,56,53,56,53,80,47,80,val=0)
  if ch=='E':
   cut(5,0,97,0,97,18,27,18,27,41,84,41,84,58,27,58,27,82,97,82,97,100,5,100)
  if ch=='R':
   cut(2,0,80,0,98,15,98,49,78,65,101,100,74,100,52,66,24,66,24,100,2,100)
   cut(24,18,70,18,76,23,76,43,69,49,24,49,val=0)
   cut(43,-1,49,-1,49,21,43,21,val=0)
 mask=np.asarray(im)>0
 dist=distance_transform_edt(mask)
 def grain(x,y):
  a=rng.normal(size=(H//y+1,W//x+1)).astype('f')
  return np.asarray(Image.fromarray(a).resize((W,H),Image.Resampling.BICUBIC))
 tooth=grain(3,2); flake=grain(12,8); scuff=grain(65,4)
 wear=tooth*.49+flake*.60+scuff*.36+grain(27,20)*.45
 loss=np.clip((wear-1.96+1.22*np.exp(-dist/7))*3.7,0,1)
 pigment=np.clip(.955+.049*grain(58,28)+.054*scuff+.031*tooth,.65,1.)
 coat=Image.fromarray(np.uint8(mask*pigment*(1-loss)*255))
 d=ImageDraw.Draw(coat)
 for _ in range(75):
  x,y=rng.integers(-80,W),rng.integers(77,386)
  run=int(rng.uniform(23,218))
  d.line((x,y,x+run,y+int(rng.uniform(-.12,.05)*run)),fill=int(rng.uniform(0,138)),width=int(rng.choice([1,2,2,3,4])))
 return Image.fromarray(np.uint8(gaussian_filter(np.asarray(coat).astype('f')*mask,.58))).convert('RGB')
if __name__=='__main__':marking().resize((1100,220)).save('MarkProof.png')
