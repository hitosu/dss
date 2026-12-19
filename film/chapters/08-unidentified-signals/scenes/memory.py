# Share geometry & material with the original opening rather than restaging the engraving.
from scipy.spatial.transform import Rotation
def create(c,quad,code,here,size):
 src=code('intro.py')
 env={'__file__':str(here/'intro.py'),'c':c,'quad':quad}
 exec(src[:src.index('c=gl.create')]+src[src.index("lib=code('sea.glsl')"):src.index('prog=c.program')],env)
 lib=env['lib'].split('vec3 sea(')[0]
 lib+=code('memory.glsl')
 shader=code('ocean.frag').replace('// MATERIAL',env['ruby'])
 shader=shader.replace('normalize(vec3((uv-.5)*vec2(1.77778,1.),-1.28))','transpose(view)*normalize(vec3((uv-.5)*vec2(1.77778,1.),lens))')
 shader=shader.replace('vec3 c=sea(D);','vec4 pixel=textureLod(world,uv,0.); vec3 c=pixel.rgb;').replace('float depth=100.;','float depth=pixel.a;')
 shader=shader.replace('near<far&&near>0.','near<far&&near>0.&&near*scale<depth')
 shader=shader.replace('depth=near;','depth=near*scale;')
 shader=shader.replace('float ink=rune(v);','''vec2 mirrorUV=vec2(.5-p.x*.118,.5+p.y*.49);
 vec4 memory=textureLod(reflected,clamp(mirrorUV,.001,.999),0.);
 b=mix(b,memory.rgb*vec3(1.34,.53,.66),.71*(1.-.76*decode)*step(.01,memory.a)*closeup);
 float delay=t-reveal[clamp(int(floor(v.x)),0,19)];
 float fire=delay<0.?0.:exp(-delay*12.);
 float ink=mix(rune(v),carve(v,0),step(-.0001,delay));
 b+=vec3(.51,1.02,1.35)*fire*(2.7*ink+.61*ga(1.74*v.y)*ga((fract(v.x)-.5)*3.));
 b+=vec3(.82,.21,.047)*fire*ga(v.y*14.)*ga((fract(v.x)-.5)*2.1);''')
 shader=shader.replace('c=mix(c*.52,b,distFog(near));','''float salt=smoothstep(.42,.83,q.g+.31*grain)*smoothstep(.34,1.,abs(p.x)*.32+max(0.,-p.y)*.23);
 b=mix(b,vec3(.68,.37,.28)*(.58+.5*grain),salt*.73);
 c=mix(c*.52,b,distFog(depth));''')
 shader=shader.replace('c+=vec3(.115','c+=step(near*scale,depth+.3)*vec3(.115')
 shader=shader.replace('vec3 b=ruby','vec3 b=.64*ruby').replace('b+=sea(R)*','b+=.45*sea(R)*').replace('vec3 through=sea','vec3 through=.27*sea').replace('vec3(2.28,.42,.52)','vec3(2.38,.71,.72)').replace('vec3(.115,.001,.025)','vec3(.068,.001,.015)').replace('mirrorUV=vec2(.5-p.x*.118,.5+p.y*.49)','mirrorUV=vec2(.5-p.x*.183,.5+p.y*.89)')
 env['shader']=shader;env['lib']=lib
 exec("prog=c.program(vertex_shader=quad,fragment_shader=lib+shader)\n"+src[src.index("prog['panel']"):src.index("cell=c.program")],env)
 pr=env['prog']
 np=env['np']
 order=[6,15,2,10,19,4,14,8,0,17,3,11,5,18,13,7,16,9,1]
 assert sorted(order)==[k for k in range(20) if k!=12]
 reveal=np.full(20,999.,dtype='f')
 log=[]
 for n,k in enumerate(order):
  frame8=3210+n*2
  event=frame8/24
  reveal[k]=frame8/24
  log.append(f"{event:.5f} {frame8} {k} "+'UNIDENTIFIED SIGNALS'[k])
 assert all(int(b.split()[1])>int(a.split()[1]) for a,b in zip(log,log[1:]))
 (here/'Reading.tsv').write_text('\n'.join(log)+'\n')
 pr['reveal'].write(reveal.tobytes())
 pr['world']=12;pr['fog']=2;pr['reflected']=13
 return pr,env['sea'],env['scriptTex']
