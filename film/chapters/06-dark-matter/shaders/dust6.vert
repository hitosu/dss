out vec3 tint;
uniform float pixels;
uniform sampler2D pen;
float rand6(float x){uint v=uint(x)*747796405u+2891336453u;v=((v>>((v>>28u)+4u))^v)*277803737u;return float((v>>22u)^v)/4294967295.;}
void main(){
 float n=float(gl_VertexID)*12.;
 float k=floor(rand6(n)*9.),side=rand6(n+1.)>.5?1.:-1.;
 float speed=.019+.017*rand6(n+3.);

 float drift=clock-.62*(smoothstep(11.,15.,clock)*(clock-13.)-smoothstep(22.,26.,clock)*(clock-24.));
 float q=fract(rand6(n+2.)+drift*speed);
 float x=side*(.57-1.14*q);
 float w=rand6(n+4.)+rand6(n+5.)-1.;
 float z=(rand6(n+6.)-.5)*.32+.17*sin(k*.64+x*5.3+clock*.255);
 float y=ribbon(x,k,clock)+w*(.016+.1*rand6(n+7.));
 vec2 a=axis6();
 vec2 pos=rot6(atan(a.y,a.x)-bearing())*vec2(x*length(a),y)*scaleCam()/(1.-z*.59);
 float v=rand6(n+8.);
 float s=side>0.?q:1.-q;
 float d=abs(s-.5)*2.;

 float start=11.65-1.48*d+.64*rand6(n+9.);
 float stop=21.3+1.2*d+.55*rand6(n+10.);
 float locked=gate(start,start+3.9)*(1.-gate(stop,stop+4.5));
 float f=locked*(1.-smoothstep(.76,.98,rand6(n+11.)));
 float row=k<4.?0.:k<8.?1.:2.;
 vec4 line=textureLod(pen,vec2(s,(row+.5)/3.),0.);
 float arc=line.w;
 float spread=.007+.014*(1.-min(1.,line.z));
 vec2 body=line.xy;
 body.x+=.008*sin(body.x*10.+.39*clock)*body.y*6.;
 body.y+=.042*sin(9.7*body.x+.36*clock)+.022*sin(5.*body.x-.46*clock)+.062*body.x*sin(.47*clock);
 body.y*=1.+.13*cos(body.x*15.-clock*.33);
 body+=vec2(w,rand6(n+7.)+rand6(n+10.)-1.)*spread*(.8+1.6*v);
 body+=vec2(cos(arc*15.+k+.63*clock),sin(arc*13.+k-.6*clock))*.0031;
 body*=.97+.006*(clock-17.)+z*.04;
 vec2 source=rot6(-bearing())*a*scaleCam()*(line.x<0.?.58:-.54);
 body=mix(body,source,smoothstep(.608,.794,abs(line.x)));
 pos=mix(pos,body,f)+vec2(.011*cos(k+.22*clock),.035*sin(k+.44*clock+5.*s))*4.*f*(1.-f);
 gl_PointSize=max(1.,pixels*mix((1.55+4.5*v*v+8.*pow(v,36.))*(1.+z)*scaleCam(),3.+5.*v*v+6.*pow(v,30.),f));
 gl_Position=vec4(pos/vec2(1.,.5625),0.,1.);
 vec3 blue6=vec3(.26,.70,1.),gold6=vec3(1.,.54,.14);
 vec3 hue=mix(blue6,gold6,step(0.,side));
 tint=hue*gate(1.,9.)*sin(3.14159*q)*(.19+.54*v)*(.51+.45*drums.z+.48*drums.w);
 float run=exp(-pow(abs(abs(s-.5)*9.-abs(clock-15.75)*1.32),2.));
 vec3 dye=mix(hue,mix(gold6,blue6,smoothstep(-.15,.15,line.x)),.87);

 float power=.95+.25*drums.z+.42*run+.23*drums.w;
 float flow=.94+.18*cos(arc*15.-side*clock*2.3);
 tint=mix(tint,dye*power*(.19+v)*smoothstep(0.,.015,min(s,1.-s))*line.z*flow,f);
 tint*=smoothstep(1.10,1.106,length(pos-horizon6()));
}