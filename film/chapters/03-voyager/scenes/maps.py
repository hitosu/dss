from PIL import Image
from pathlib import Path
import numpy as np
def setup(c,sky):
 from functools import lru_cache
 names=['8k_earth_daymap','8k_jupiter','Mars8','jup2vss2','8k_moon','8k_saturn','2k_uranus','2k_neptune','jup1vss2','sat6fss1','mar1kuu2','mar2kuu2','Hartley','nep1vuu2','ura1vuu2','sat2vss2']
 def make(f,mode='RGB'):
  im=Image.open(f).convert(mode)
  t=c.texture(im.size,len(mode),im.tobytes(),alignment=1)
  t.build_mipmaps();t.repeat_y=False
  return t
 fixed=[]
 for unit,(name,f,mode) in enumerate([('p0','Paint0.png','RGB'),('p1','Paint1.png','RGB'),('p2','Paint2.png','RGB'),('p3','Paint3.png','RGB'),('weatherInk','Paint4.png','L'),('valles','Valles.png','RGB'),('earthCloud','8k_earth_clouds.jpg','L'),('nightMap','8k_earth_nightmap.jpg','RGB'),('ringMap','8k_saturn_ring_alpha.png','RGBA'),('jove','Jove.png','RGB')],11):
  t=make(f,mode);fixed.append(t);t.use(unit);sky[name]=unit
 @lru_cache(3)
 def load(k):return make(names[k]+'.jpg')
 sky['marsPolar']=27
 def bind(a,b,keep=fixed):
  if a==10 and b==11:load(2).use(27)
  for k,unit,name in [(a,21,'atlasA'),(b,22,'atlasB')]:
   if k>=0:load(int(k)).use(unit)
   sky[name]=unit
 return bind
