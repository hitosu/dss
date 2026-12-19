in vec2 uv;
out vec4 frag;
uniform sampler2D veil;
void main(){
 vec2 p=sheet();
 vec2 delta=p-beacon();
 vec2 loc=p;
 vec3 pigment=texture(veil,vec2(.486,.53)+.454*vec2(loc.x,.96*loc.y-.35*loc.x)).rgb;
 float weight=smoothstep(-.22,.32,loc.y-.4*loc.x);
 vec3 sky=vec3(.008,.017,.054)+pigment.bgr*vec3(.38,.54,.83);
 sky=mix(sky,vec3(.032,.012,.056)+pigment.rbg*vec3(1.47,.29,.47),weight*.85);
 for(int j=0;j<2;j++){
    vec2 grid=loc*(j==0?49.:15.);
    vec2 tile=floor(grid);
    vec2 u=fract(grid)-.5+.63*(vec2(hash(tile),hash(tile+53.))-.5);
    float bi=hash(tile+18.);
    float l=length(u);
    vec3 hue=mix(vec3(.26,.6,.98),vec3(.99,.72,.41),hash(tile+6.));
    sky+=hue*(.78*ga(l*(j==0?32.:80.))+.25*ga(19.*l))*smoothstep(.85,1.,bi)*(.83+.41*treble);
 }
 float d=length(delta);
 vec3 blue=vec3(.32,.78,1.);
 float luminous=.61+.52*hit+.32*treble;
#ifndef BELT
 sky+=jets(p,beacon(),D,azimuth(),beamPower,.85+.23*hit,t);
#else
 sky+=jets(p,beacon(),1.55,azimuth(),beamPower,.89+.18*hit,t);
#endif
 float orbit=d+.036*sin(8.*atan(delta.y,delta.x)-t*1.47)*smoothstep(.0,.22,d);
 sky+=blue*(.38*ga(d*6.)+.41*ga(d*18.)+.087*ga((orbit-.155)*32.))*luminous;
 sky+=vec3(.61,.88,1.)*(ga(161.*d)+ga(442.*delta.x)*ga(delta.y*15.)+ga(638.*delta.y)*ga(delta.x*6.));
 frag=vec4(sky,0.);
}
