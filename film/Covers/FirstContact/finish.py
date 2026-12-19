# Heat shielding, concentric injector baffles and the light of the plasma.
shipframe=Matrix.Translation(P)@Matrix(Q).to_4x4()
metal=mat('Blackened titanium',(.115,.060,.035),.85,.3)
bright=mat('Incandescent copper',(.89,.19,.022),.64,.33,.83)
for j,r in enumerate([.124,.185,.32,.39,.508,.58,.615,.736,.824,.95]):
 b.ops.mesh.primitive_torus_add(major_radius=r,minor_radius=.009 if j<5 else .014,major_segments=160,minor_segments=10)
 o=b.context.object;o.name='Injector %02d'%j;o.data.materials.append(metal if j%3 else bright)
 o.matrix_world=shipframe@Matrix.Translation((0,-3.971,0))@Matrix.Rotation(pi/2,4,'X')
for j in range(60):
 t=j*2*pi/60
 b.ops.mesh.primitive_cube_add(size=1)
 o=b.context.object;o.name='Nozzle vane';o.data.materials.append(metal if j%5 else bright)
 o.matrix_world=shipframe@Matrix.Rotation(t,4,'Y')@Matrix.Translation((.486 if j%5 else .422,-3.97,0))@Matrix.Diagonal((.17 if j%5 else .30,.024,.013,1))
 m=o.modifiers.new('Soft cut','BEVEL');m.width=.09;m.segments=3
for k in (4,5):
 ma=b.data.materials['Probe '+str(k)];tree=ma.node_tree;bs=tree.nodes.get('Principled BSDF')
 t=node('TexNoise');t.inputs['Scale'].default_value=6;t.inputs['Detail'].default_value=7
 ramp=node('ValToRGB');ramp.color_ramp.elements[0].position=.33;ramp.color_ramp.elements[0].color=(.34,.022,.0005,1);ramp.color_ramp.elements[1].position=.70;ramp.color_ramp.elements[1].color=(1,.42,.04,1)
 link(t.outputs[0],ramp.inputs[0]);link(ramp.outputs[0],bs.inputs['Emission Color']);bs.inputs['Emission Strength'].default_value=1.7 if k==5 else 1.15
 bs.inputs['Metallic'].default_value=.05;bs.inputs[0].default_value=(.065,.012,.001,1)
def corona(name,centre,size,col,power):
 a=mat(name,(0,0,0));tr=node('BsdfTransparent');em=node('Emission');em.inputs[0].default_value=(*col,1)
 mix=node('AddShader');link(tr.outputs[0],mix.inputs[0]);link(em.outputs[0],mix.inputs[1]);link(mix.outputs[0],tree.nodes.get('Material Output').inputs[0])
 v=node('VectorMath');v.operation='DISTANCE';link(node('TexCoord').outputs['UV'],v.inputs[0]);v.inputs[1].default_value=(.5,.5,0)
 link(mul(power,fn('POWER',fn('MAXIMUM',0,add(1,mul(-2,v.outputs['Value']))),4)),em.inputs[1])
 uv=[(0,0),(1,0),(1,1),(0,1)]
 z=centre.z+1.25
 o=mesh(name,[(centre*(z/centre.z))+Vector(((x-.5)*size,(y-.5)*size,0)) for x,y in uv],[(0,1,2,3)],a,uv)
 o.visible_shadow=o.visible_diffuse=o.visible_glossy=o.visible_transmission=False
centre=shipframe@Vector((0,-3.986,0))
corona('Amber wash',centre,5.7,(1,.138,.009),.51)
corona('Ignition',centre,1.08,(1,.61,.125),3.2)
for k in (0,1,2,3,7):
 ma=b.data.materials['Probe '+str(k)];tree=ma.node_tree;bs=tree.nodes.get('Principled BSDF')
 n=node('TexNoise');n.inputs['Scale'].default_value=14;n.inputs['Detail'].default_value=7
 link(node('TexCoord').outputs['Object'],n.inputs['Vector'])
 link(add(.17,mul(n.outputs[0],.46)),bs.inputs['Roughness'])
 b1=node('Bump');b1.inputs['Distance'].default_value=.008;link(n.outputs[0],b1.inputs['Height'])
 if k in (0,1,7):
  br=next(t for t in tree.nodes if t.type=='TEX_BRICK')
  link(next(t for t in tree.nodes if t.type=='BUMP').outputs[0],b1.inputs['Normal'])
  basecolor=br.outputs[0]
  if k in (0,1):
   o=b.data.objects['Probe '+str(k)]
   g=o.data;coords=np.array([v.co[:] for v in g.vertices]);x,y,z=coords.T
   side=abs(x);u=np.maximum(0,(side-.16)/6.2)
   da=3.75-5.51*u**.47-.85*u-y;db=y+3.37-.76*u-.4*np.sin(pi*u)
   band=np.minimum(np.minimum(da-.31+.16*u,db-.25),side-1.23) if k==1 else 1.09-abs(z)
   attr=g.attributes.new('Inlay','FLOAT','POINT');attr.data.foreach_set('value',band.astype('f'))
   t=node('Attribute');t.attribute_name='Inlay'
   mask=fn('LESS_THAN',t.outputs['Fac'],0)
   basecolor=color('MIX',basecolor,(.89,.60,.26,1) if k==1 else (.035,.102,.14,1),mask)
  grain=fn('POWER',mul(n.outputs[0],1.45),2)
  link(color('MULTIPLY',basecolor,(.27,.19,.115,1),mul(grain,.63)),bs.inputs[0])
 link(b1.outputs[0],bs.inputs['Normal'])

