// Local depth is positive towards the centre of the gap. Each half holds one bank.
uniform sampler2D canyon;
vec2 bankUV(vec2 yz,float side){
 return (vec2((yz.y+10.)*880./125.,(yz.x+18.)*240./36.)+.5+vec2(0.,side<0.?241.:0.))/vec2(881.,482.);
}
vec2 strataAt(vec2 yz,float side){return textureLod(canyon,bankUV(yz,side),0.).rg;}
float rockShadow(vec3 P,vec3 delta){
 float s=sign(P.x);
 float v=1.;
 for(int k=1;k<=8;k++){
    vec3 r=P+delta*(float(k)/9.);
    float sep=-s*r.x-strataAt(r.yz,s).r;
    v=min(v,smoothstep(-.093,.024,sep));
 }
 return v;
}
vec3 faultLight(vec3 P,vec3 n,vec3 D,float seam,float beam,float shadow,float tex){
 float side=sign(P.x);
 vec2 yz=P.yz;
 // Scaled, nested local strata, continuous over all crests.
 vec2 st=yz*vec2(.117,.057)+vec2(.13*P.x,.016*P.y);
 vec3 stone=texture(atlas,.25+.227*sin(st*4.4+side)).rgb;
 float tooth=texture(sea,st*1.19).g;
 float flakes=texture(atlas,.25+.221*sin(19.*st+2.*stone.r)).g;
 float rough=sat(.23*tex+.62*stone.g+.15*tooth);
 float split=abs(seam+.048*(flakes-.4)+.031*(tooth-.48));
 float thick=clamp(fwidth(seam)*.68,.002,.045);
 float heart=1.-smoothstep(.011,.035+thick,split);
 float groove=ga(8.*split);
 float charge=.60+.32*beat.x+.12*beat.w;
 float irr=0.,ao=0.;
 // Gather secondary light from the hot walls of the fissure. Test the path to each emitter.
 for(int k=0;k<26;k++){
    float a=2.399963*float(k);
    float dist=.185+.057*float(k);
    vec2 offset=vec2(cos(a),sin(a))*dist;
    vec2 ht=strataAt(yz+offset,side);
    float rise=ht.r+abs(P.x);
    ao+=sat(rise/dist);
    float energy=ga(10.5*ht.g);
    if(energy<.008)continue;
    vec3 ray=vec3(-side*(rise+.126),offset);
    float lit=sat(dot(n,normalize(ray)));
    if(lit<=0.)continue;
    float clear=1.;
    for(int j=1;j<=3;j++){
        float f=float(j)*.25;
        float gap=(rise+.126)*f-abs(P.x)-strataAt(yz+offset*f,side).r;
        clear=min(clear,smoothstep(-.065,.049,gap));
    }
    irr+=energy*clear*lit/(.14+dot(ray,ray));
 }
 float cavity=clamp(1.-ao*.071,.22,1.);
 vec3 S=starDir;
 vec3 grazing=normalize(vec3(-.36*side,.66*side,.91));
 float key=rockShadow(P,3.6*grazing)*sat(dot(n,grazing));
 float sheen=pow(sat(dot(n,normalize(grazing+D))),16.);
 vec3 basalt=mix(vec3(.063,.037,.11),vec3(.43,.32,.42),smoothstep(.12,.66,rough));
 vec3 C=basalt*(vec3(.19,.14,.26)*cavity+vec3(.89,.82,1.17)*key*(.6+.42*smoothstep(.27,.37,key)));
 C+=(.31+.78*beam)*ice*shadow*sat(dot(n,S))*(.18+rough);
 C+=vec3(.32,.26,.42)*sheen*key;
 float coal=(.43+.68*rough+.58*flakes)*(.60+.56*smoothstep(.21,.61,tooth));
 // Reflections on cool rock, luminous lips, then white-hot channels.
 C+=vec3(1.,.232,.068)*charge*(.11*sat(-side*n.x)*cavity+.43*irr/(1.+.43*irr)*(.45+.78*rough));
 C+=vec3(1.,.13,.021)*charge*groove*coal*.46;
 C+=vec3(1.42,.45,.093)*charge*heart*coal;
 C+=vec3(.94,.69,.32)*ga(split*58.)*charge*coal;
 return C;
}

