in vec3 point,home,normal,grainUV;
uniform mat3 sunFrame;
uniform vec3 star;
out vec3 texP,sunPos;
in vec4 form;
uniform vec3 eye,center;
uniform mat3 rotation;
uniform float dt,radius;
out vec3 P,N,v;
flat out float seed,kind;
mat2 rot(float a){return mat2(cos(a),sin(a),-sin(a),cos(a));}
void main(){
 kind=max(form.w,0.); seed=form.z;
 N=normal; v=point;
 if(kind==0.){
    vec3 q=point;
    float a=form.x+dt*form.y;
    float b=.1*seed+dt*.14;
    q.yz=rot(b)*q.yz; N.yz=rot(b)*N.yz;
    q.xy=rot(a)*q.xy; N.xy=rot(a)*N.xy;
    P=q+home-eye+dt*.07*vec3(cos(seed),sin(seed),.45);
    P.z+=min(form.w,0.)*dt;
    v*=2.1;
 }else{
    P=center+rotation*point*radius-eye;
    N=rotation*normal;
 }
 texP=grainUV;
 sunPos=sunFrame*P;
#ifdef SHADOW_PASS
 gl_Position=vec4(sunPos.xy/68.,sunPos.z/156.,1.);
#else
 gl_Position=vec4(1.55*P.x,2.755556*P.y,P.z-.15,P.z);
#endif
}
