"""Shadow atlas in the rotating cleft's local frame. Render once for a rigid shot."""
import numpy as np,moderngl as gl
from math import sin,cos,pi
def bake(c,rock,mesh):
    verts=mesh[mesh[:,12]>=1,:3]
    lamps=[]
    for sign in (1,-1):
        face=mesh[(mesh[:,12]==5)&(sign*mesh[:,1]>0),:3]
        for k in range(9):
            a=2*pi*(k+.17*sign)/8
            r=.57 if k!=8 else .0
            loc=np.array([cos(a),sin(a)])*r
            v=face[np.argmin(np.linalg.norm(face[:,[0,2]]-loc,axis=1))]
            lamps.append([v[0],v[1]-.017*sign,v[2],sign])
    lamps=np.array(lamps,'f')
    rock['vents'].write(lamps.tobytes())
    tile=640
    depth=c.depth_texture((6*tile,3*tile))
    depth.compare_func='<='
    depth.repeat_x=depth.repeat_y=False
    target=c.framebuffer(depth_attachment=depth)
    pr=c.program(vertex_shader="""#version 330
    in vec3 coord;
    uniform vec4 lamp;
    void main(){
      vec3 d=coord-lamp.xyz;
      float z=-lamp.w*d.y;
      gl_Position=vec4(.265*d.xz,z-.012,z);
    }""",fragment_shader="#version 330\nvoid main(){}")
    buf=c.buffer(np.ascontiguousarray(verts).tobytes())
    vao=c.vertex_array(pr,[(buf,'3f','coord')])
    target.use();target.clear(depth=1.)
    c.enable(gl.DEPTH_TEST)
    for k,lamp in enumerate(lamps):
        c.viewport=(k%6*tile,k//6*tile,tile,tile)
        pr['lamp']=tuple(lamp)
        vao.render()
    c.disable(gl.DEPTH_TEST)
    target.release();vao.release();buf.release();pr.release()
    depth.use(15)
    return depth

def make_rim(c,rock,mesh):
    # A fixed wide source on the sky. Reproject the complete rigid body to
    # the source on every frame, so changing ridges cast moving shadows.
    z=np.array([.74,.54,-.36])
    z/=np.linalg.norm(z)
    x=np.cross([0.,1.,0.],z)
    x/=np.linalg.norm(x)
    basis=np.stack([x,np.cross(z,x),z])
    rock['rimFrame'].write(basis.T.astype('f').tobytes())
    pr=c.program(vertex_shader="""#version 330
    in vec3 coord;
    uniform mat3 projection;
    void main(){
      vec3 q=projection*coord;
      gl_Position=vec4(q.xy*.86,-.86*q.z,1.);
    }""",fragment_shader="#version 330\nvoid main(){}")
    depth=c.depth_texture((2048,2048))
    depth.compare_func='<=';depth.repeat_x=depth.repeat_y=False
    target=c.framebuffer(depth_attachment=depth)
    verts=mesh[mesh[:,12]>=1,:3]
    vao=c.vertex_array(pr,[(c.buffer(np.ascontiguousarray(verts).tobytes()),'3f','coord')])
    depth.use(16)
    rock['rimDepth']=16
    def draw(rot):
        target.use();target.clear(depth=1.)
        pr['projection'].write((basis@rot).T.astype('f').tobytes())
        c.enable(gl.DEPTH_TEST);vao.render();c.disable(gl.DEPTH_TEST)
    return draw

def rounded_ridges(mesh):
    # Share normals across the shell, retaining sharp breaks in the rock.
    idx=np.flatnonzero(mesh[:,12]==1)
    x=mesh[idx,:3]
    n=mesh[idx,3:6]
    _,lookup=np.unique(x.round(6),axis=0,return_inverse=True)
    lookup=lookup.ravel()
    average=np.zeros((int(lookup.max())+1,3))
    np.add.at(average,lookup,n)
    average/=np.maximum(1e-8,np.linalg.norm(average,axis=1)[:,None])
    smooth=average[lookup]
    mix=np.where((n*smooth).sum(1)>.73,.84,.27)
    blend=smooth*mix[:,None]+n*(1.-mix[:,None])
    mesh[idx,3:6]=blend/np.maximum(1e-8,np.linalg.norm(blend,axis=1)[:,None])


