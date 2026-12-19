uniform vec4 wavelet[3];
// A burst is attached to the silhouette. The source is occulted in this
// sequence. Ejecta are lit outside the limb, faint spill washes over the rim.
vec3 spray(vec2 p){
 if(shot<41)return vec3(0.);
 vec2 q=p-moon.xy;
 float outside=length(q)-moon.z;
 vec3 light=vec3(0.);
 for(int m=0;m<3;m++){
   vec4 note=wavelet[m];
   if(note.z<=0.)continue;
   float age=note.x;
   float since=max(age,0.);
   float strike=ga(age*(age<0.?31.:12.8));
   float tail=smoothstep(-.053,.045,age)*exp(-2.92*since);
   float seed=note.y*11.;
   vec2 pole=vec2(cos(note.y),sin(note.y));
   vec2 tangent=vec2(-pole.y,pole.x);
   vec2 at=pole*moon.z;
   vec2 local=q-at;
   float x=dot(local,tangent);
   float z=dot(local,pole);
   float arc=atan(dot(q,tangent),dot(q,pole))*moon.z;
   float radius=length(local);
   vec3 colour=mix(vec3(.19,.85,1.),vec3(1.,.27,.46),note.w);
   vec3 fire=mix(vec3(.64,.86,1.),vec3(1.,.83,.46),note.w);
   float roll=ga(arc/(.126+.32*since));
   float skirt=ga(outside*23.)*roll;
   float impact=1.38*ga(radius*33.)+.55*ga(radius*7.1)
                +ga(local.y*252.)*ga(local.x*4.1)+.47*ga(local.x*323.)*ga(local.y*8.);
   float arcPair=ga((abs(arc)-.49*since)*25.);
   float travelling=exp(-2.6*since)*smoothstep(-.038,.056,age);
   float wrinkle=textureLod(moonMap,vec2(arc*1.36+seed,outside*.95-.38*since),2.).r;
   float skin=ga((outside-.006*wrinkle)*123.);
   float theta=atan(x+.23*z*sin(seed),max(z,.00001));
   float rays=.5+.5*cos(39.*theta+3.*sin(9.*theta+seed)+seed);
   float tuft=pow(rays,6.)*(.48+.52*sin(16.*theta+seed));
   float height=.095+.83*since;
   float extend=ga(radius/height)*smoothstep(-.01,.016,z);
   float veil=ga(theta*1.12)*extend*(.11+.88*tuft+.23*wrinkle);
   float bend=.112+.67*since+.021*sin(4.*theta+seed);
   float shell=ga((radius-bend)*32.)*ga(theta*1.32)*smoothstep(.0,.12,z);
   vec3 outburst=colour*(skirt*(.83*strike+.4*tail)+veil*(1.32*strike+1.17*tail)+.48*tail*shell);
   outburst+=fire*(impact*strike+skin*(1.3*strike*roll+1.22*arcPair*travelling));
   light+=note.z*outburst;
 }
 return light;
}
