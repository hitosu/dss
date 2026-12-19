# Discrete integration in nozzle space, following the rear view in Track01_R5/print.glsl.
s.cycles.transparent_max_bounces=120

ma=mat('First burn | integrated plasma',(0,0,0))
tr=node('BsdfTransparent');em=node('Emission')
mix=node('AddShader');link(tr.outputs[0],mix.inputs[0]);link(em.outputs[0],mix.inputs[1]);link(mix.outputs[0],tree.nodes.get('Material Output').inputs[0])
coords=node('TexCoord')
uv=coords.outputs['UV']
r=node('VectorMath');r.operation='DISTANCE';link(uv,r.inputs[0]);r.inputs[1].default_value=(.5,.5,0)
rad=mul(r.outputs['Value'],6.)
def gauss(x):return fn('POWER',2.71828,mul(mul(x,x),-1))
def attribute(n):
 a=node('Attribute');a.attribute_name=n;return a.outputs['Fac']
h=attribute('travel')
mass=attribute('density')
sep=node('SeparateXYZ');link(uv,sep.inputs[0])
ang=fn('ARCTAN2',add(sep.outputs[0],-.5),add(sep.outputs[1],-.5))
streak=add(.8,mul(.2,fn('SINE',add(mul(ang,11.),mul(h,.56)),0)))
outer=mul(mass,add(mul(gauss(rad),streak),mul(.076,gauss(mul(rad,.60)))))
inner=mul(mass,gauss(mul(1.64,rad)))
link(color('ADD',color('MIX',(0,0,0,1),(1,.37,.037,1),outer), (1,.84,.42,1),inner),em.inputs[0])
verts=[];uvs=[];faces=[];travel=[];density=[]
for i in range(88):
 h=.04+.00128*(i+.5)**2
 width=(.332+.028*h)*1.52
 mass=(.044+.00295*i)*exp(-h/5.9)*max(0,1-(h/9.85)**2)**2.8
 for u,v in [(0,0),(1,0),(1,1),(0,1)]:
  verts.append(shipframe@Vector(((u-.5)*width*6,-3.985-h,(v-.5)*width*6)));uvs.append((u,v));travel.append(h);density.append(mass)
 faces.append(tuple(range(i*4,i*4+4)))
o=mesh('Thrust | 88 plasma layers',verts,faces,ma,uvs)
for name,vals in [('travel',travel),('density',density)]:
 a=o.data.attributes.new(name,'FLOAT','POINT');a.data.foreach_set('value',np.array(vals,'f'))
o.visible_shadow=o.visible_diffuse=o.visible_glossy=o.visible_transmission=False
rng=np.random.default_rng(7)
vs=[];fs=[];uvs=[]
across=Vector(Q@np.array([0,-1,0])).cross(centre).normalized()
for i in range(42):
 angle=rng.uniform(0,2*pi);r=rng.uniform(.16,.54);length=rng.uniform(3,10.3);wid=rng.uniform(.009,.035)
 for j in range(31):
  t=j/30;rr=r*(1+t*.63)+.019*sin(t*10+angle*4)
  point=shipframe@Vector((rr*cos(angle),-4-length*t,rr*sin(angle)))
  for side in [-1,1]:
   vs.append(point+side*wid*across);uvs.append(((side+1)/2,t))
  k=len(vs)
  if j:fs.append((k-4,k-3,k-1,k-2))
ma=mat('Gold filaments',(0,0,0));tr=node('BsdfTransparent');em=node('Emission');em.inputs[0].default_value=(1,.51,.13,1)
mix=node('AddShader');link(tr.outputs[0],mix.inputs[0]);link(em.outputs[0],mix.inputs[1]);link(mix.outputs[0],tree.nodes.get('Material Output').inputs[0])
sep=node('SeparateXYZ');link(node('TexCoord').outputs['UV'],sep.inputs[0])
link(mul(.85,mul(gauss(mul(add(sep.outputs[0],-.5),4.)),fn('POWER',add(1,mul(-1,sep.outputs[1])),2.25))),em.inputs[1])
o=mesh('Plasma strands',vs,fs,ma,uvs);o.visible_shadow=o.visible_diffuse=o.visible_glossy=o.visible_transmission=False

