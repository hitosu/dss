#version 330
uniform sampler2D sceneDepth;
in vec2 uv;
flat in vec4 shape;
flat in vec3 color;
out vec4 frag;
void main(){
 vec2 coord=gl_FragCoord.xy/vec2(textureSize(sceneDepth,0));
 float surface=.1/max(.00001,1.-texture(sceneDepth,coord).r);
 if(surface<shape.w)discard;
 // A short tapered stroke, with a softer corona on defocused neighbours.
 float u=clamp(uv.x/(shape.x+shape.y),-1.,1.);
 float radius=shape.y*(.83+.2*u);
 vec2 st=vec2(max(0.,abs(uv.x)-shape.x),uv.y)/radius;
 float r2=dot(st,st);
 float line=.89*exp(-1.4*r2)+.18*exp(-.25*r2);
 float alpha=line*shape.z*(.81+.26*u-.26*u*u);
 if(surface<200.)alpha*=.22;
 frag=vec4(color*alpha,0.);
}
