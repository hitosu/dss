#version 430
uniform float drum,t,beat,ping,hit;
uniform vec3 eye;
uniform mat3 basis;
uniform sampler2D fog,insideTex,world;
uniform vec2 res;
out vec4 frag;
float sat(float a){return clamp(a,0.,1.);}
float ga(float a){return exp(-a*a);}
vec3 tex(vec2 a){return textureLod(fog,a,0.).rgb;}
float h(vec2 a){return fract(sin(dot(a,vec2(99.8,3.1)))*342.8);}
float distFog(float z){return exp(-.062*max(0.,z-4.));}
vec3 sun=normalize(vec3(-.35,.91,.26));
vec3 sea(vec3 d){
 vec3 a=eye+d*16.;
 vec2 u=a.xy/(24.+a.y);
 float F=dot(vec2(.42,1.),u);
 vec2 uv=vec2((u.x+.41)/(1.21-u.y),u.y);
 vec3 cloud=tex(u*.63+vec2(.004*t,.013*t));
 vec3 shaft=tex(vec2(uv.x*.62,t*.006+uv.y*.039)+.013*cloud.xy);
 vec3 l=tex(vec2(uv.x*2.3,.007*t+uv.y*.054));
 float light=pow(shaft.x*.68+l.y*.32,3.)*3.;
 vec3 c=mix(vec3(.001,.006,.021),vec3(.006,.116,.16),sat(.58+F+.38*(cloud.x-.5)));
 c+=vec3(.017,.48,.52)*(.08+light)*exp(min(1.8,3.65*u.y-1.3*abs(uv.x-.21)))*(.3+.7*cloud.x);
 if(d.y>.13){
 vec2 p=(eye.xz+d.xz*(10.-eye.y)/d.y)*.042;
 vec3 q=tex(p+vec2(.012*t,0));
 float ripple=ga(14.*(tex(p*.64+q.xy*.12-vec2(.008*t,.0)).x-.5));
 c+=vec3(.16,.62,.6)*ripple*q.y*smoothstep(.13,.64,d.y)*.68;
 }
 c+=vec3(.06,.65,.79)*drum*(.12+1.36*light)*(.27+.73*cloud.x)*smoothstep(-.32,.36,d.y);
 return c;
}
