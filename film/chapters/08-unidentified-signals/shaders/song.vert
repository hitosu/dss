#version 430
uniform mat3 view;
uniform vec3 eye;
uniform float t,lens;
in vec2 q;
in vec4 source,flow,info;
out vec3 C;
out vec2 coords;
out float strength;
out float phase8;
void main(){
 float y=q.x;float a=info.w;float k=info.z;
 vec3 normal=vec3(cos(a),0,sin(a)),side=vec3(-sin(a),0,cos(a));
 float swell=sin(y*3.14159)*smoothstep(.0,.93,(t-177.56)*6.8+.16);
 float pulse=sin(12.*y-t*4.+a*2.);
 vec3 p=source.xyz+flow.xyz*y;
 p+=normal*swell*(.46+.21*pulse)+side*(swell*(.66*sin(y*6.+a-t*.81)));
 vec3 v=view*(p-eye);
 float spread=(.144+.28*swell+.26*y)*source.w;
 if(k==1.||k==6.)spread*=1.01+.09*info.y;
 float ray=q.y;
 v.xy+=ray*spread*normalize(vec2(1.,.07*pulse));
 gl_Position=vec4(v.xy*lens*vec2(1.125,2.),v.z*1.0001-.042,v.z);
 coords=vec2(y,ray);
 strength=power19(source.w,info.y);
 if(k==1.||k==6.)strength*=1.-.24*smoothstep(.22,.71,y);
 phase8=a+t*.6;
 C=signalRGB(info);
}
