// Directional reflection at a crystal face. Keep the off-camera sky in
// world coordinates. The visible sky, moon and jets use this take's plate.
uniform sampler2D skyMirror;
vec3 silver(vec3 base,vec3 W,vec3 n,vec3 D,float fleck,float visibility){
    vec3 R=reflect(-D,n);
    vec3 cameraRay=view*R;
    vec3 P=view*(W-eye);
    float cosine=sat(dot(n,D));
    float weight=.115+.68*pow(1.-cosine,3.);
    // Smooth, periodic celestial panorama behind the observer.
    vec2 q=vec2(atan(R.x,R.z)/(2.*pi),asin(clamp(R.y,-1.,1.))/pi)+.5;
    vec3 sky=textureLod(veil,q,1.6).rgb;
    vec3 mist=textureLod(clouds,vec2(1.-q.x,q.y),1.4).rgb;
    vec3 nebula=vec3(.018,.03,.079)+.66*sky.bgr+.33*mist+cold*mist.r;
    float band=dot(R,normalize(vec3(.22,.91,-.47)))+.15*(mist.b-sky.r);
    nebula+=mix(ice,hot,.52)*(.24*ga(4.*band)+.54*ga(25.*band))*(.33+mist.r);
    vec2 skyUV=.5+1.47*cameraRay.xy/max(cameraRay.z,.1)/screen;
    vec2 border=min(skyUV,1.-skyUV);
    float valid=smoothstep(.015,.14,min(border.x,border.y))*step(.1,cameraRay.z);
    nebula=mix(nebula,textureLod(skyMirror,clamp(skyUV,.001,.999),1.45).rgb,valid);
    // A reflected ray may hit opaque foreground before reaching the sky.
    vec3 bounce=nebula;
    float prior=0.;
    for(int k=1;k<=14;k++){
        float s=float(k);
        vec3 hit=P+cameraRay*(.062*s*s+.045);
        if(hit.z<.12)break;
        vec2 uv=.5+1.47*hit.xy/hit.z/screen;
        vec2 rim=min(uv,1.-uv);
        float margin=min(rim.x,rim.y);
        if(margin<=0.)break;
        vec4 sample0=textureLod(plate,uv,0.);
        float delta=hit.z-sample0.a;
        if(delta>=0. && prior<=0. && sample0.a>.1){
            float conf=(1.-smoothstep(.12,.33+.084*s,delta))*smoothstep(.0,.08,margin);
            bounce=mix(nebula,sample0.rgb,conf);
            break;
        }
        prior=delta;
    }
    float star=pow(sat(dot(R,starDir)),820.)*visibility*transit;
    vec3 glint=vec3(.67,.88,1.)*(2.5+2.*pulse())*star;
    float silvering=weight*(.78+.22*fleck);
    return base*(1.-.68*silvering)+silvering*(1.42*bounce+glint);
}