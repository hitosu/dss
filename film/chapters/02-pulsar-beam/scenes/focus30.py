"""Far-field, coverage-aware lens in 4K. Inputs are linear camera z or the belt's encoded reciprocal z."""
from pathlib import Path
class Lens:
 def __init__(self,c,depth,mode):
  self.depth=depth
  self.enabled=True
  self.mode=mode
  vs="""#version 330
  out vec2 uv;
  void main(){uv=vec2((gl_VertexID<<1)&2,gl_VertexID&2);gl_Position=vec4(2.*uv-1.,0.,1.);}"""
  self.p=c.program(vertex_shader=vs,fragment_shader=Path('focus30.frag').read_text(encoding='utf-8-sig'))
  self.va=c.vertex_array(self.p,[])
  self.p['colour']=16;self.p['distanceMap']=17
  self.p['encoding']=mode
  self.src=c.texture(depth.size,4,dtype='f2')
  self.src.repeat_x=self.src.repeat_y=False
  self.capture=c.framebuffer([self.src])
 def apply(self,dest,shot,src=None):
  (self.src if src is None else src).use(16)
  self.depth.use(17)
  wide=shot in (0,2,4,6,9,10,11,12,15,18,19,23,24,25,27,28,30,31,32,33,36,37,39,40,41,42)
  self.p['settings']=((5.5,0.,26.,51.) if wide else (4.8,0.,31.,60.)) if not self.mode else (5.3,0.,26.,54.)
  self.p['strength']=float(self.enabled)*(.62 if self.mode==2 else 1. if wide else .94)
  dest.use();self.va.render(vertices=3)
