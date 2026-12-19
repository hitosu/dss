in vec3 original,normal,home;
uniform mat3 lightFrame;
uniform float pull;
uniform vec3 lightPos;
in vec4 shape;
out vec3 N,rockUV,pos;
flat out float seed;
mat2 spin(float a){return mat2(cos(a),sin(a),-sin(a),cos(a));}
void main(){
 seed=shape.w;
 float seconds=t-8.;
 float a=shape.y+.019*seconds*cos(1.73*seed);
 float b=shape.z+.071*seconds*sin(1.45*seed);
 vec3 p=original;
 N=normal;
 p.yz=spin(b)*p.yz;N.yz=spin(b)*N.yz;
 p.xy=spin(a)*p.xy;N.xy=spin(a)*N.xy;
 pos=home+p*shape.x;
 pos+=seconds*vec3(-.127+.026*sin(seed),-.032+.023*cos(seed),-.165);
 pos.z+=pull;
 rockUV=original;
#ifdef LIGHT_PASS
 vec3 rel=lightFrame*pos;
 gl_Position=vec4(rel.xy/68.,rel.z/156.,1.);
#else
 gl_Position=vec4(1.46*pos.x,2.59556*pos.y,pos.z-.34,pos.z);
#endif
}
