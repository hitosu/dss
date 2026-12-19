uniform sampler2DArray atlas28;
uniform sampler2D depth28;
uniform bool grains28;
in vec3 point28;
in vec2 uv;
flat in vec4 card;
out vec4 frag;
void main(){
 if(card.x<.001||point28.y<-.03)discard;
 vec3 delta=point28-eye;
 float z=length(delta);
 vec3 ray=delta/max(z,.001);
 float gap=texelFetch(depth28,ivec2(gl_FragCoord.xy),0).a-z;
 float alpha=card.x, detail=1.;
 vec3 tint=vec3(1.,.73,.54);
 if(grains28){
  vec2 w=2.*uv-1.;
  alpha*=.91*g(w.x*1.38)*g(w.y*1.71);
 }else{
  vec2 p=uv;
  bool wind=card.z>1.5;
  if(!wind&&card.z<0.)p.x=1.-p.x;
  float seed=card.y*3.1+card.z;
  float h=max(.0,p.y-card.w);
  float time=t*.91+seed;
  p.x+=.082*h*sin(p.y*7.+time)+.018*sin(10.*p.y+1.8*time);
  p.y+=.14*h*sin(p.x*8.2-time*1.6)+.017*sin(16.*p.x-time);
  vec2 edge=smoothstep(vec2(.0),vec2(.105,.084),min(p,1.-p));
  float idx=mod(card.y,4.);
  vec2 coord=(vec2(mod(idx,2.),floor(idx*.5))+vec2(p.x,1.-p.y))*.5;
  vec4 sprite=texture(atlas28,vec3(coord,floor(card.y*.25)));
  float turbulence=textureLod(fiber,tile(uv*vec2(1.07,.96)+vec2(-.13,.074)*t+seed),1.8).g;
  alpha*=sprite.a*edge.x*edge.y*(.63+.83*turbulence);
  alpha*=smoothstep(-.009,.029,point28.y)*smoothstep(0.,.15,gap);
  if(card.y>=8.)alpha*=wind?.65:.59;
  if(card.y>=4.&&card.y<8.)alpha*=1.3;
  tint=mix(vec3(.76,.55,.41),sprite.rgb*sprite.rgb,smoothstep(.06,.51,sprite.a));
  if(wind)tint*=mix(vec3(.96,1.,1.),vec3(1.25,1.36,1.31),night);
  detail=.91+.20*turbulence;
 }
 if(alpha<.002)discard;
 // R26 dust takes colour from the material, sky and signals. A billboard
 // has no physical thickness on which to project the feet's silhouettes.
 vec3 dye=mix(card.z>1.5?vec3(1.12,.71,.43):vec3(.94,.57,.35),vec3(.19,.21,.49),night);
 dye*=tint;
 if(grains28)dye*=1.22;
 if(active17!=0){
  vec3 spill=light17(point28,vec3(0,1,0),-ray,.09);
  dye+=1.16*spill/(1.+.63*spill);
 }
 // Limit each puff before scaling: overlapping plumes must stay translucent.
 bool kick=card.z< -1.5;
 if(kick)dye*=grains28?vec3(.68,.59,.48):vec3(1.11,1.13,1.09);
 float transmissionScale=kick?.89:grains28?.72:(card.z>1.5?.81:.39);
 alpha=min(.86,alpha)*transmissionScale*(1.-smoothstep(26.,52.,z));
 frag=vec4(dye*detail*alpha,alpha);
}
