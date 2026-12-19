// Two separable passes. Store coverage and premultiplied near colour.
uniform sampler2D sharpImage,sceneZ,horizontal;
uniform float focus;
uniform bool second;
out vec4 frag;
float nearWeight(ivec2 p){
    float inv=1.-texelFetch(sceneZ,p,0).x;
    if(focus>0.)return .94*smoothstep(.052,.29,focus*inv/.03-1.);
    return smoothstep(.012,.046,inv);
}
void main(){
    ivec2 p=ivec2(gl_FragCoord.xy),limit=textureSize(sceneZ,0)-1;
    float sigma=focus>0.?2.55:3.35;
    vec4 acc=vec4(0.);
    float norm=0.;
    for(int k=-10;k<=10;k++){
        ivec2 q=clamp(p+(second?ivec2(0,k):ivec2(k,0)),ivec2(0),limit);
        float w=exp(-.5*float(k*k)/(sigma*sigma));
        norm+=w;
        if(second)acc+=w*texelFetch(horizontal,q,0);
        else acc+=w*nearWeight(q)*vec4(texelFetch(sharpImage,q,0).rgb,1.);
    }
    acc/=norm;
    if(!second){frag=acc;return;}
    vec3 rgb=texelFetch(sharpImage,p,0).rgb;
    float a=nearWeight(p);
    // Feather outward without drawing sky colours into the foreground.
    float weight=max(a,.86*acc.w);
    if(acc.w>.0001)rgb=mix(rgb,acc.rgb/acc.w,weight);
    frag=vec4(rgb,1.);
}
