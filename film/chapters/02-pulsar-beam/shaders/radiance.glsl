// Angle-dependent light in a mineral with a dark shell and internal inclusions.
vec3 mineralLight(float index){
    float phase=.5+.5*cos(2.14*index+1.31);
    float heat=.36+.51*beat.x+.27*beat.y+.19*beat.w;
    float wave=ga(1.5*sin(.78*index-t*2.7));
    return mix(vec3(1.46,.38,.097),vec3(.14,.91,1.35),smoothstep(.2,.83,phase))*(heat+.49*wave);
}
vec3 nucleus(vec3 P,vec3 D,vec3 centre,vec3 normal,float grain,float beam){
    float k=round((centre.z-3.05)/2.38);
    float a=k*pi*.49;
    vec3 axis=vec3(sin(a)*sin(1.37),-cos(a)*sin(1.37),cos(1.37));
    vec3 spin=vec3(.07,.1,.06);
    vec3 v=normalize(spin);
    float angle=dt*length(spin);
    axis=axis*cos(angle)+cross(v,axis)*sin(angle)+v*dot(v,axis)*(1.-cos(angle));
    vec3 origin=P-centre;
    vec3 ray=refract(-D,normal,.76);
    vec3 light=mineralLight(k);
    vec3 sum=vec3(0.);
    // Integrate the luminous vein along the refracted ray, in local length units.
    for(int i=0;i<15;i++){
        vec3 p=origin+ray*(.09+.235*float(i));
        float h=dot(p,axis);
        vec3 shift=cross(axis,v)*.104*sin(4.7*h+k);
        vec3 d=p-axis*h-shift;
        float r2=dot(d,d);
        float strength=(.29*exp(-3.95*r2)+1.72*exp(-42.*r2))*ga(h*.79);
        float vein=.5+.5*sin(12.4*h+2.2*sin(5.2*h+k)+k);
        strength*=.73+.44*vein+.26*ga((h-.54*sin(k))/.21);
        vec3 branch=d-cross(axis,v)*.26*cos(3.*h+k);
        strength+=.64*ga(h)*exp(-154.*dot(branch,branch));
        sum+=mix(light,vec3(1.46,1.19,.82),.51*exp(-19.*r2))*strength;
    }
    return sum*(.34+.37*grain+.12*beam);
}
vec3 refractedLight(vec3 p,vec3 n,float b,vec3 own){
    int k=int(round((p.z-3.05)/2.38));
    vec3 c=vec3(0);
    for(int index=k-2;index<=k+2;index++){
        if(index<0||index>=43)continue;
        float a=float(index)*pi*.49;
        vec3 centre=vec3(3.64*cos(a),3.64*sin(a),3.05+float(index)*2.38);
        if(distance(centre,own)<.1)continue;
        vec3 d=centre-p;
        c+=mineralLight(float(index))*(.04+.96*sat(dot(n,normalize(d))))/(.8+dot(d,d));
    }
    return c*(.68+1.94*b);
}
vec3 airLight(vec3 p,vec3 n,vec3 D,float b){
    vec3 c=vec3(0.);
    for(int k=0;k<(shot==12?4:6);k++){
        for(int h=-1;h<=1;h++){
            float s=(p.z+6.+float(h)*1.72)*346./126.;
            vec3 v=textureLod(curtains,vec2((s+.5)/347.,(float(k)+.5)/6.),0.).rgb;
            v.xy=turn(.026*dt*(k%2==0?1.:-1.))*v.xy;v.z+=22.;
            vec3 d=v-p;
            vec3 L=normalize(d);
            float k1=pow(sat(dot(n,normalize(D+L))),27.);
            c+=polarColor(v.z,float(k))*polarPhase(v.z,float(k))*(.061+sat(dot(n,L))*(.38+b)+k1)/(.93+dot(d,d));
        }
    }
    return c*1.56/(1.+c);
}

