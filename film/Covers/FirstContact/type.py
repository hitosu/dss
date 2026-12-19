title=b.data.collections.new('Lettering');s.collection.children.link(title)
ma=mat('Champagne',(0,0,0),e=1);bs.inputs['Emission Color'].default_value=(1,.84,.52,1);bs.inputs['Specular IOR Level'].default_value=0
atlas=tex('Atlas.png').image
arr=np.array(atlas.pixels[:]).reshape(atlas.size[1],atlas.size[0],4)[::-1,:,0]
def glyph(ch):
 k='DSEP ACUR VILN HTO['.replace(' ','').index(ch.replace(']','['))
 p=np.array_split(np.array_split(arr,4)[k//4],4,axis=1)[k%4]
 yy,xx=np.where(p>.5);x0,x1=xx.min(),xx.max();y0,y1=yy.min(),yy.max()
 f=(p>.5);edges={}
 for a1,b1 in [(1,0),(0,1),(-1,0),(0,-1)]:
  for y,x in zip(*np.where(f & ~np.roll(f,(a1,b1),(0,1)))):
   edges[(x*2-b1-a1,y*2-a1+b1)]=(x*2-b1+a1,y*2-a1-b1)
 loops=[]
 while edges:
  t=next(iter(edges));v=[]
  while t in edges:v.append(t);t=edges.pop(t)
  if len(v)<40:continue
  v=np.array(v)/2
  for _ in range(4):v=(np.roll(v,1,0)+2*v+np.roll(v,-1,0))/4
  v=(v-[x0,y0])/[x1-x0,y1-y0]
  if ch=='L':v[:,0]+=np.maximum(0,v[:,0]-.77)*(.9-v[:,1])*.85
  if ch==']':v[:,0]=1-v[:,0]
  loops.append(v)
 return loops
from functools import lru_cache
glyph=lru_cache(None)(glyph)
for line,width,cy,ht,space in [('[DSS]',.45,.109,.084,.09),('DEEP SPACE',.605,.207,.041,.1),('SURVEILLANCE',.753,.262,.041,.1),('HITOSU',.355,.927,.028,1.28)]:
 x=0;items=[]
 for i,ch in enumerate(line):
  if ch==' ':x+=.45;continue
  x+={'LA':-.11,'RV':-.26,'PA':-.22,'AC':-.09,'VA':-.36,'VE':-.04,'SS':-.03}.get(line[i-1:i+1],0)
  w={'I':.44,'[':.38,']':.38,'L':1.16,'R':1.41,'A':1.39,'V':1.36}.get(ch,1.25)
  items.append((ch,x,w));x+=w+space
 for ch,off,w in items:
  g=b.data.curves.new(ch,'CURVE');g.dimensions='2D';g.fill_mode='BOTH';g.materials.append(ma)
  for loop in glyph(ch):
   spline=g.splines.new('POLY');spline.use_cyclic_u=True;spline.points.add(len(loop)-1)
   h=ht*({'[':1.21,']':1.21,'R':1.15,'V':1.06}.get(ch,1));delta=(h-ht)/2 if ch in 'RV' else 0
   for pt,(u,v) in zip(spline.points,loop):pt.co=(*pos(.5+((off+u*w)/(x-space)-.5)*width,cy+delta+(v-.5)*h,5),1)
  ob=b.data.objects.new(ch,g);title.objects.link(ob);ob.visible_shadow=False;ob.visible_diffuse=False;ob.visible_glossy=False
