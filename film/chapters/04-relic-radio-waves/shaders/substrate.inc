// Frequencies expressed in lake coordinates. No screen-space grain.
// Four scales of the same painted mineral, perturbed by fine salt.
uniform sampler2D strata;
vec3 sampleShelf(vec2 uv,float bias){
 vec2 d=abs(fract(uv)-.5);
 vec2 s=smoothstep(.30,.49,d);
 vec3 a=textureLod(strata,uv,bias).rgb;
 vec3 b=textureLod(strata,uv+vec2(.5,0),bias).rgb;
 vec3 c=textureLod(strata,uv+vec2(0,.5),bias).rgb;
 vec3 e=textureLod(strata,uv+.5,bias).rgb;
 return mix(mix(a,b,s.x),mix(c,e,s.x),s.y);
}
float strataHeight(vec3 material){
 return dot(material,vec3(.69,.24,.07));
}
vec3 paintedBed(vec2 b,vec2 pos,float lod,float f){
 float aa=clamp(lod,0.,4.);
 vec2 shift=textureLod(noiseMap,b*.0017,0.).rg-.5;
 vec2 uv=b+.39*shift;
 vec3 mid=sampleShelf(uv*vec2(.026,-.039),aa);
 vec3 mineral=textureLod(saltMap,b*.108,aa+1.).rgb;
 vec2 fineUV=turn(.63)*(b+.13*mid.rg+.107*mineral.gb);
 vec3 fine=sampleShelf(fineUV*vec2(.087,.1305),aa+.2);
 vec3 granular=textureLod(saltMap,b*.49,aa+.89).rgb;
 vec3 paint=textureLod(basin,pos+.00043*(mid.rg-.4)+.00011*(fine.gb-.4),0.).rgb;
 float broad=strataHeight(paint);
 float r=broad*.64+.176*strataHeight(mid)+.166*strataHeight(fine)+.10*mineral.r+.042*(granular.r-.6)+.07*f;
 float layer=r*15.5;
 float stepHeight=fract(layer);
 float tide=smoothstep(.12,.84,r);
 vec3 sea=mix(vec3(.009,.037,.131),vec3(.025,.45,.49),smoothstep(.085,.42,r));
 vec3 rock=mix(vec3(.24,.22,.14),vec3(.99,.813,.487),smoothstep(.32,.78,r));
 vec3 color=mix(sea,rock,smoothstep(.366,.393,r));
 float seam=1.-smoothstep(.0,.17,abs(stepHeight-.21));
 float lip=g((stepHeight-.42)*6.);
 color=mix(color,paint,.14)+.21*(fine-.41)+.13*(mineral-.48)+.14*(granular-.5);
 color*=.95+.21*mid.r+.19*fine.g+(.17*lip-.32*seam)*(.21+.79*tide)*(1.-smoothstep(1.55,3.4,aa));
 return max(vec3(.002),color);
}
