from pathlib import Path
import os,sys
h=Path(__file__).resolve().parent
os.chdir(h.parent/'Track04')
sys.path.insert(0,os.getcwd())
os.environ['RELIC_PREFIX']='Home'
test=len(sys.argv)>1
if test:os.environ['RELIC_CHECK']='1'
s=Path('render.py').read_text(encoding='utf-8-sig').split("if __name__")[0]
s=s.replace('lib=','# local release\nlib=',1)
s=s.replace("code('lake.frag')","code('lake.frag').replace('frag=vec4(c,1.);',echo+'frag=vec4(c,1.);').replace('float halo=answer','float halo=0.*answer').replace('mint*wake*.29','mint*wake*.0')")
s=s.replace("code('tower.frag')","code('tower.frag').replace('M==4)power=1.15','M==4)power=.08+3.4*beat').replace('1.88+.72*wear','.44+.31*wear')")
echo="""
 vec2 d8=screen-pixel(source);
 vec3 light8=reply.x*vec3(1.,.35,.074)+reply.y*mint+reply.z*vec3(1.,.58,.14);
 if(wet){
   d8=screen-pixel(source*vec3(1,-1,1))+(st-uv)*1.72;
   float last8=max(0.,T-166.925);
   float linger8=smoothstep(166.86,166.96,T)*exp(-1.56*last8);
   float ripple8=length(d8*vec2(1.,4.3));
   c+=vec3(.28,1.,.88)*linger8*(.59*g(d8.x*98.)*g(d8.y*11.)+.29*g((ripple8-.18*last8)*43.));
   c+=light8*(.68*g(d8.x*52.)*g(d8.y*8.)+.34*g(length(d8)*14.));
 }else if(obj.a<=0.||obj.a>delta.z-1.2){
   c+=light8*(2.7*g(length(d8)*95.)+.68*g(length(d8)*25.)+.27*g(d8.y*700.)*g(d8.x*9.));
 }
"""
s=s.replace(' j,e,V,off,f,el,tip=scene(i)',''' j=18
 u=min(1.,(i-3600)/415)
 u=1.-(1.-u)**1.45
 el=.53
 tip=11.5*Y+(Y*sin(el)+Z*cos(el))*12.32
 pull=max(0.,min(1.75,(i-3912)/24.))
 lift=np.exp(3.83*pull*pull/(.61+pull))-1.
 e=orbit(-.72+.14*u,43+17*u+20*lift,4.9+2.8*u+66*lift)
 forward=unit(A([1.,11.5-8.7*u,1.])-e);right=unit(np.cross(forward,Y))
 V=np.stack([right,np.cross(right,forward),forward])
 off=A([0.,0.]);f=1.45-.48*u*u
 ''').replace('night=(1-travel)*night+travel*(1-solarMix)','night=1.;travel=0.;winter=0.')
s=s.replace(' response=gate(t,110,148)*(1-gate(t,290,301))',' response=0.;online=0.')
s=s.replace('reply=calls[max(i-9,0)]*online','reply=calls[i]')
s=s.replace("code('lake.frag')","lake8").replace("code('tower.frag')","tower8")
lake8='uniform vec4 mag0,mag1,mag2;\n'+Path('lake.frag').read_text(encoding='utf-8-sig').replace('shot==32&&T>=274.36','shot==18&&T<163.2').replace('float hot=strum(i);','''
       float mid8=i<4?mag0[i]:mag1[i-4];
       float far8=i<2?mag1[i+2]:mag2[i-2];
       float hot=mix(mix(strum(i),mid8,smoothstep(0.,.18,h)),far8,smoothstep(.18,.47,h));''').replace('h*16.-T*3.', 'h*16.+T*17.').replace('.037+1.84*hot','(.075+2.21*hot)*(.84+.16*smoothstep(152.95,153.12,T))*(1.-smoothstep(162.,163.2,T))')
tower8=Path('tower.frag').read_text(encoding='utf-8-sig').replace('shot==32&&G>.5&&T>=274.36','shot==18&&G>.5&&T<163.2').replace('float handover=1.-smoothstep(277.4,279.8,T);','float handover=0.;')
s=s.replace(" if proof:return Image.frombytes('RGB',size,end.read", ''' target8=end
 resolved.use(10)
 if i>3912:
  fly8.use()
  flyProgram['sec']=float(i-3960)/24
  flyProgram['height8']=float(66*lift+4.9+2.8*u)
  flyQuad.render(vertices=3)
  flyColor.use(10)
  target8=fly8
 if proof:return Image.frombytes('RGB',size,target8.read''')
# Full pitch resolution at the receiver. These substitutions are local to 08.
s=s.replace("code('common.inc')","code('common.inc').replace('return i<4?riff[i]:riffTail[i-4];','return i<4?vox0[i]:vox1[i-4];')")
s=s.replace('vox0=a[8:12],vox1=a[12:16]','vox0=melody[i,:4],vox1=melody[i,4:]')
lake8=lake8.replace('for(int i=0;i<6;i++){\n       float k=float(i)/5.;','for(int i=0;i<8;i++){\n       float k=float(i)/7.;')
lake8=lake8.replace('float far8=i<2?mag1[i+2]:mag2[i-2];','float far8=mid8;').replace('(.075+2.21*hot)','(2.91*hot)').replace('.26*sin(6.*h-.92*T+2.*k)', '.19*sin(6.*h-.31*T+2.*k)')
lake8=lake8.replace('c+=honey*g(length(a)*24.)*flare*visibility;', 'c+=honey*g(length(a)*24.)*max(flare,max(strum(6),strum(7)))*visibility*.76;')
tower8=tower8.replace('for(int i=0;i<6;i++){\n     float hit=strum(i);','for(int i=0;i<8;i++){\n     float hit=strum(i);').replace('mix(honey,mint,float(i)/5.)*hit','mix(honey,mint,float(i)/7.)*hit').replace('1.37*g((R-2.1-float(i)*1.015)*4.)','2.45*g((R-2.1-float(i)*.73)*5.)')
assert 'float k=float(i)/7.' in lake8 and 'float(i)*.73' in tower8
exec(s)
h=Path(__file__).resolve().parent
flyColor=c.texture(size,4)
fly8=c.framebuffer([flyColor])
flyProgram=c.program(vertex_shader=quad,fragment_shader=(h/'departure.frag').read_text().replace('// SOURCES',(h/'transmit.inc').read_text()))
flyQuad=c.vertex_array(flyProgram,[])
flyProgram['lake8']=10
flyAssets=[]
for idx,(name,path) in enumerate([('land8','Track03/8k_earth_daymap.jpg'),('cities8','Track03/8k_earth_nightmap.jpg'),('cloud8','Track03/8k_earth_clouds.jpg'),('arms8','Track06/Cosmos.png'),('neb8','Track04/Nebula.png')],20):
 with Image.open(h.parent/path) as src:
  im=src.convert('RGB')
  a=c.texture(im.size,3,im.tobytes())
  a.build_mipmaps()
  flyAssets.append(a)
  a.use(idx)
  flyProgram[name]=idx
h=Path(__file__).resolve().parent
score[:]=0;calls[:]=0;notes[:]=0
start8=220*24
strings[:]=0;magnetic[:]=0
melody=np.zeros((len(calls)+4,8),'f')
events=np.loadtxt(h/'Receiver15.tsv')
# The attack at 219.933 belongs to orbit. Never pre-light a new shot.
events=events[events[:,0]>=start8/24]
for k,(sec,midi,lane,amp) in enumerate(events):
 lane=int(lane)
 d=np.arange(len(melody))-3600+start8-round(sec*24)
 hold=min(5.,max(0.,24*(events[k+1,0]-sec)-3.3)) if k+1<len(events) else 1.
 hit=amp*(d>=0)*np.exp(-np.maximum(d-hold,0)/2.38)
 melody[:,lane]=np.maximum(melody[:,lane],hit)
 slot=0 if lane<3 else 1 if lane>5 else 2
 calls[:,slot]=np.maximum(calls[:,slot],.47*hit[:len(calls)])
strings[:]=melody[:len(calls),:6]
magnetic[:,:8]=melody[:len(calls)]
assert round(events[0,0]*24)-start8==2
for channel in (calls,strings,magnetic,melody):
 assert not channel[3600:3602].any() and channel[3602].max()>0
print('Receiver starts',events[0,0], 's, frame',start8+2, 'events',len(events))
for when,slot,w in [(233.917,0,1),(234.433,1,.89),(235.925,2,.95),(236.65,1,.58),(236.808,0,.51),(236.925,1,.42)]:
 d=np.arange(len(calls))-3600+start8-round(when*24)
 calls[:,slot]+=w*np.exp(-np.maximum(d,0)/5.2-2.1*np.minimum(d,0)**2)
if test:
 board([3600,3601,3602,3603,3605,3608,3609,3611,3614],h/'dish24.jpg',440)
else:
 block(18,19,(3600,3600+5850-start8))
 Path('HomeTake18.mp4').replace(h/'chorus24.mp4')


