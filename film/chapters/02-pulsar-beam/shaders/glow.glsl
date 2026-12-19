in vec2 uv;
out vec3 result;
uniform sampler2D material;
void main(){
 vec3 sum=vec3(0.);
 for(int i=0;i<16;i++){
   float a=2.39996*float(i);
   vec2 offset=vec2(cos(a),sin(a))*vec2(.00032,.00057)*(float(i)+.5);
   vec4 s=textureLod(material,uv+offset,0.);
   vec3 rgb=min(s.rgb,vec3(1.))+max(s.rgb-vec3(1.),vec3(0.))*.61;
   float peak=max(rgb.r,max(rgb.g,rgb.b));
   sum+=rgb*smoothstep(.51,.99,peak)*step(.0002,abs(s.a));
 }
 result=sum*(1./16.);
}
