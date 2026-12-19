// Post-render pass. Sparse anisotropic, four overlapping Kuwahara sectors.
// Gradient energy from the neighbouring samples estimates stroke orientation.
uniform sampler2D raw;
float value(vec3 rgb){return dot(rgb,vec3(.25,.63,.12));}
void main(){
 vec2 px=1./vec2(textureSize(raw,0));
 vec3 mid=textureLod(raw,uv,.78).rgb;
 vec3 G=vec3(0.);
 for(int i=-1;i<=1;i++)for(int j=-1;j<=1;j++){
  vec2 u=uv+vec2(i,j)*px*2.5;
  float a=value(texture(raw,u+vec2(px.x*1.6,0)).rgb)-value(texture(raw,u-vec2(px.x*1.6,0)).rgb);
  float b=value(texture(raw,u+vec2(0,px.y*1.6)).rgb)-value(texture(raw,u-vec2(0,px.y*1.6)).rgb);
  G+=vec3(a*a,a*b,b*b);
 }
 float theta=.5*atan(2.*G.y,G.x-G.z+.00006);
 float power=length(vec2(G.x-G.z,2.*G.y))/(G.x+G.z+.004);
 vec2 normal=vec2(cos(theta),sin(theta));
 vec2 tangent=vec2(-normal.y,normal.x);
 vec2 x=tangent*px*(7.4+power*9.6);
 vec2 y=normal*px*(7.4-power*4.85);
 vec3 paint=vec3(0.);
 float weight=0.;
 for(int side=0;side<4;side++){
  vec2 h=x*(side<2?1.:-1.);
  vec2 v=y*(side%2==0?1.:-1.);
  vec3 sum=mid*1.6;
  float l=value(mid),sq=1.6*l*l;
  for(int i=0;i<3;i++)for(int j=0;j<3;j++){
   if(i+j==0)continue;
   vec3 s=textureLod(raw,uv+(float(i)*h+float(j)*v)*.51,1.44).rgb;
   sum+=s;
   float z=value(s);sq+=z*z;
  }
  sum/=9.6;
  float m=value(sum);
  float variance=max(0.,sq/9.6-m*m);
  float w=1./(1.+pow(variance*630.,2.3));
  paint+=w*sum;weight+=w;
 }
 frag=vec4(paint/max(.0000001,weight),power);
}
