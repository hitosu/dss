uniform sampler2D full,matter;
in vec2 uv;out vec4 frag;
void main(){
 vec3 c=textureLod(full,uv,0.).rgb;
 vec3 halo=vec3(0.);
 for(int j=2;j<=6;j++){
  vec3 l=textureLod(full,uv,float(j)).rgb;
  halo+=max(l-.71,vec3(0.))*.16;
 }
 float depth=abs(textureLod(matter,uv,0.).a);
 if(depth>44.&&shot!=0){
  float a=smoothstep(44.,110.,depth);
  c=mix(c,textureLod(full,uv,1.65).rgb,.73*a);
 }
 c+=halo;
 c=min(c,.76)+.24*(1.-exp(-max(c-.76,vec3(0.))/.24));
 c*=1.-.13*dot(uv-.5,uv-.5);
 frag=vec4(mix(textureLod(old,uv,0.).rgb,c,smoothstep(0.,.39,T)),1.);
}
