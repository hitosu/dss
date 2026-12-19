in vec2 uv;
uniform sampler2D film,letters;
uniform float titleCharge;
out vec4 frag;
// INSCRIPTION
void main(){
 vec2 p=sheet();
 vec4 plate=texture(film,uv);
 vec3 col=plate.rgb;
 float outline=0.;
 vec2 px=1./vec2(3840.,2160.);
 for(int i=0;i<8;i++){
    float a=.785398*float(i);
    vec4 spot=texture(film,uv+px*1.76*vec2(cos(a),sin(a)));
    outline=max(outline,smoothstep(.012,.046,plate.a-spot.a));
 }
 col=mix(col,vec3(.009,.004,.021),outline);
 vec3 cyan=vec3(.23,.84,1.);
 vec3 white=vec3(.86,.995,1.);
 // A common charge for every stroke. The first pulse establishes the sky.
 col+=mineralHalo(uv)+dustLight(p,7./max(.001,plate.a));
 col=min(col,.68)+.29*(1.-exp(-max(vec3(0.),col-.68)/.29));
 col=cutStyle==6?engrave(col,p):quartz(col,p);
 frag=vec4(col,1.);
}
