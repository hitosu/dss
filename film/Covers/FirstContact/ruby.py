bs.inputs['Metallic'].default_value=.09
bs.inputs['IOR'].default_value=1.49
bs.inputs['Transmission Weight'].default_value=.91
bs.inputs['Roughness'].default_value=.133
bs.inputs['Coat Weight'].default_value=.46
bs.inputs['Coat Roughness'].default_value=.055
bs.inputs['Emission Strength'].default_value=.9
def fn(op,a,b):
 m=node('Math');m.operation=op
 for ix,v in enumerate((a,b)):
  if isinstance(v,(float,int)):m.inputs[ix].default_value=v
  else:link(v,m.inputs[ix])
 return m.outputs[0]
def color(op,a,b,f):
 m=node('MixRGB');m.blend_type=op
 for ix,v in enumerate((f,a,b)):
  if isinstance(v,(float,int,tuple)):m.inputs[ix].default_value=v
  else:link(v,m.inputs[ix])
 return m.outputs[0]
xyz=node('TexCoord').outputs['Generated']
sep=node('SeparateXYZ');link(xyz,sep.inputs[0]);xx,yy,zz=sep.outputs
def vec(x,y):
 t=node('CombineXYZ');link(x,t.inputs[0]);link(y,t.inputs[1]);return t.outputs[0]
def add(a,b):return fn('ADD',a,b)
def mul(a,b):return fn('MULTIPLY',a,b)
def absolute(x):return fn('ABSOLUTE',x,0)
hot=fn('LESS_THAN',absolute(add(xx,-.5)),.295)
runes=tex('../../Track08/Glyphs.png')
row=fn('FLOOR',mul(yy,7),0)
idx=fn('MODULO',add(row,i*5),12)
gx=add(add(186,mul(fn('MODULO',idx,4),294)),mul(add(xx,-.50),490))
gy=add(add(535,mul(fn('FLOOR',mul(idx,.25),0),-202)),mul(add(fn('FRACT',mul(yy,7),0),-.5),192))
link(vec(mul(gx,1/1254),mul(gy,1/1254)),runes.inputs[0])
glyph=mul(mul(hot,fn('LESS_THAN',absolute(add(yy,-.5)),.355)),runes.outputs[0])
rock=tex('../../Track02/Belt_Minerals.png');link(vec(add(.57+.027*(i%5),mul(xx,.205)),add(.51,mul(yy,.48))),rock.inputs[0])
line=fn('POWER',rock.outputs[0],1.55)
vein=color('ADD',(.009,0,.001,1),(.42,.006,.09,1),line)
col=color('ADD',vein,(1,.26,.075,1),mul(glyph,.57 if i!=7 else 1.1))
link(col,bs.inputs['Emission Color'])
link(color('ADD',(.62,.012,.076,1),(.35,.045,.122,1),line),bs.inputs[0])
bs.inputs['Emission Strength'].default_value=.68 if i!=7 else 1.27

