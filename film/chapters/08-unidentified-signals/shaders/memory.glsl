uniform float reveal[20];
uniform mat3 view;
uniform float scale,decode,lens,closeup;
uniform sampler2D reflected;
vec3 sea(vec3 d){return textureLod(world,clamp(vec2(.5)+d.xy*vec2(.49,.79),.001,.999),0.).rgb*.55;}
