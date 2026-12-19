import os,sys
from pathlib import Path
out=Path.cwd()
os.chdir('../../Track01_R5');sys.path.insert(0,os.getcwd())
src=Path('render.py').read_text(encoding='utf-8-sig')
exec(src[:src.index("sky,sv=screen")].replace("H=W*9//16","H=W"))
shader=Path('universe.glsl').read_text().replace('.5625*U','1.*U')
shader=shader.replace('sky+=.82','sky=mix(vec3(.014,.061,.043)+texture(nebula,vec2(.36,.49)+uv*.18).gbr*.13,sky,smoothstep(.64,.81,1.55-uv.y-.12*uv.x)); sky*=1.28-.65*exp(-pow(abs(uv.y-.805)*13.,2.)-pow(abs(uv.x-.48)*3.,2.));sky+=texture(nebula,vec2(.19+.56*uv.x-.09*(1.-uv.y),.18+.10*uv.x+.97*(1.-uv.y))).brg*vec3(.81,.72,.79)*smoothstep(.73,1.,uv.y)*(1.-smoothstep(.02,.5,uv.x));sky+=.82').replace('1.21);','1.19);').replace('vec2 ds=coord-star','vec2 ds=coord-star+vec2(.04,.022)')
shader=shader.replace('if(ring)map.y','w*=.76+.29*texture(clouds,map*5.31).b+.19*texture(clouds,map*19.2).g; if(ring)map.y')
shader=shader.replace('frag=vec4(rgb,0.);','rgb*=1.-.61*exp(-pow(abs(uv.y-.756)*15.,2.)-pow(abs(uv.x-.45)*2.7,4.));rgb*=1.-.89*exp(-pow(abs(uv.y-.055)*7.,2.)-pow(abs(uv.x-.57)*4.6,4.));frag=vec4(rgb,0.);')
shader=shader[:shader.index(' vec2 st=vec2(.5')]+''' p=(uv-.5)*1.13;
 vec2 st=vec2(.079+.68*uv.x,.15+1.31*(.675-uv.y)+.12*(uv.x-.25));
 st.y=clamp(st.y,.001,.999);
 '''+shader[shader.index(' vec3 sky=texture(nebula'):]
shader=shader.replace('smoothstep(.64,.81,1.55-uv.y-.12*uv.x)','smoothstep(.012,.105,st.y)*(1.-smoothstep(.85,.99,st.y))').replace('.19+.56*uv.x-.09*(1.-uv.y),.18+.10*uv.x+.97*(1.-uv.y))).brg','.31-.47*uv.x+.16*(1.-uv.y),.08-.08*uv.x+.93*(1.-uv.y))).rgb').replace('sky+=texture(nebula','sky+=mix(texture(nebula').replace('))).rgb*vec3(.81,.72,.79)', '))).rgb,texture(nebula,vec2(.31-.47*uv.x+.16*(1.-uv.y),.08-.08*uv.x+.93*(1.-uv.y))).gbr,.45)*vec3(.81,.72,.79)')
sky=c.program(vertex_shader=quad,fragment_shader=b+'in vec2 uv;out vec4 frag;\n'+shader)
sv=c.vertex_array(sky,[])
exec(src[src.index("def load(path)"):src.index('rng=np.random.default_rng(65)')])
veil=load('Veil.png')
for k,(texture,key) in enumerate(zip([clouds,neb,veil],['clouds','nebula','veil'])):
 texture.use(k);sky[key]=k
last=-1
exec(src[src.index('def frame(i):'):src.index(" for l,key in enumerate(('cd'")].replace("if j!=last:","if False:").replace("visitors.p['starPos'].value","unused")+src[src.index(' tick=score[i]'):src.index(' # Follow plasma')]+src[src.index(' for p in [sky,ship,post,cast]:'):src.index(' if plume is not thrust:')].replace('[sky,ship,post,cast]','[sky]'))
frame(3394)
sky['world'].value=(1.03/1.65,-1.06/1.65,.90/(1.65**2+1.03**2+1.06**2)**.5)
fb=c.simple_framebuffer((W,W));fb.use();sv.render(vertices=3)
sp.run(['ffmpeg','-v','error','-y','-f','rawvideo','-pixel_format','rgb24','-video_size',f'{W}x{W}','-i','-','-vf','vflip','-frames:v','1',str(out/f'sky{W}.png')],input=fb.read(components=3),check=True)
