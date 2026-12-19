"""Deterministic ice and rubble moving past the lens. Depth is shared with Voyager."""
import numpy as np
from scipy.spatial import ConvexHull
def init(c,program):
 p=program("""in vec3 P,N,centre;in float rad,seed;uniform float u,bank,stage;uniform vec3 planet;out vec3 v,n;out float key;
 void main(){
 float a=seed+u*(seed*2.-1.);mat2 R=mat2(cos(a),sin(a),-sin(a),cos(a));
 vec3 q=P;n=N;q.yz=R*q.yz;n.yz=R*n.yz;
 v=P;
 float tilt=stage==18.?.11:.32+.048*sin(stage);
 float dist=1.82/planet.z;
 float orbit=centre.x;
 float phi=centre.y+(.12+.14*step(17.,stage))*u*pow(1.65/orbit,1.5);
 float zz=orbit*sin(phi)/sqrt(1.+tilt*tilt);
 vec3 mid=vec3(orbit*cos(phi),-tilt*zz+centre.z,zz);
 float sz=rad*smoothstep(.0,.39,zz);
 mat2 B=mat2(cos(bank),sin(bank),-sin(bank),cos(bank));
 mid.xy=B*mid.xy;mid.xy+=planet.xy/planet.z;
 mid.z-=dist;
 // Do not let a close fragment clip the camera. Back half is painted by the ring shader.
 q=mid+q*sz;
 key=seed;
 gl_Position=vec4(q.xy*vec2(1.82,3.2355556),-q.z-.025,-q.z);
 if(zz<0.)gl_Position=vec4(2.,2.,2.,1.);
 }""","""in vec3 v,n;in float key;uniform vec3 L;uniform float hit;uniform bool ice;uniform float stage,u;
 uniform sampler2D atlas;out vec4 frag;
 void main(){
 vec3 normal=normalize(n);
 float d=dot(normal,L);
 float h=texture(atlas,.22*v.xy+.18*v.z+key).r;
 vec3 color=ice?vec3(.58,.83,1.):vec3(.71,.49,.37);
 float vein=texture(atlas,.48*v.yz+.35*v.x+key).g;
 color*=.39+.51*h+.79*vein;
 float frost=pow(1.-clamp(normal.z,0.,1.),3.)*(.4+h);
 d+=.34*(vein-.44)+.19*(h-.38);
 vec3 c=color*(.08+.4*smoothstep(-.02,.05,d)+.65*max(0.,d))+.012+vec3(.16,.31,.49)*frost*(.35+max(0.,d));
 c+=vec3(.31,.66,1.)*pow(max(0.,dot(n,normalize(L+vec3(0,0,1)))),14.)*(.75+hit);
 if(stage>17.)c*=1.-.85*smoothstep(.51,1.,u);frag=vec4(c,1.);
 }""")
 p['atlas']=6
 rng=np.random.default_rng(724);vs=[]
 for k in range(1800):
  v=rng.normal(size=(28,3))
  v/=np.linalg.norm(v,axis=1)[:,None]
  v*=rng.uniform(.5,1.25,3)
  h=ConvexHull(v)
  orbit=rng.uniform(1.33,2.25)
  if abs(orbit-1.91)<.045:continue
  pos=orbit,rng.uniform(-.26,3.15),rng.normal(0,.062)
  r=.002+.017*rng.random()**3
  seed=rng.uniform()
  # Bound closest approaches along the sloping orbit plane during the fast pass.
  orbitFrames=np.linspace(0.,1.,288)
  q=orbitFrames*orbitFrames*(3.-2.*orbitFrames)
  tilt=.11
  phi=pos[1]+.26*orbitFrames*(1.65/orbit)**1.5
  R=.69+.47*np.sin(np.pi*orbitFrames)-.18*q
  z=orbit*np.sin(phi)/np.sqrt(1+tilt**2)
  distance=(orbit*np.cos(phi)-.38+2.28*q)**2+((1.82*tilt-.41+.80*orbitFrames)/R-tilt*z+pos[2])**2+(1.82/R-z)**2
  if distance.min()<(.085+2*r)**2:continue
  for face,normal in zip(h.simplices,h.equations):
   for x in face:vs.append([*v[x],*normal[:3],*pos,r,seed])
 buf=c.buffer(np.array(vs,'f').tobytes())
 return p,c.vertex_array(p,[(buf,'3f 3f 3f 1f 1f','P','N','centre','rad','seed')])
