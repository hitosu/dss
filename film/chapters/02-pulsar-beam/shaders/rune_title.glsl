uniform vec4 runePlanes[56];
uniform vec3 centerQ;
uniform mat3 turnQ;
vec3 engrave(vec3 col,vec2 p){
 vec3 o=-turnQ*centerQ;
 vec3 d=turnQ*vec3(p,1.46);
 vec2 span=vec2(0.,20.),gaps=span;
 vec3 n=vec3(0.),b=n;
 for(int k=0;k<56;k++){
    vec4 h=runePlanes[k];
    planeQ(h.zxy,-h.w/4.1,o,d,span,n,b,gaps);
    if(span.y<=span.x)return col;
 }
 vec3 front=o+d*span.x,back=o+d*span.y;
 float thick=length(back-front);
 float edge=ga(thick*68.);
 float ridge=ga((span.x-gaps.x)*380.)+.55*ga((gaps.y-span.y)*440.);
 vec3 ray=normalize(d);
 float fres=pow(1.-abs(dot(ray,n)),2.);
 // The inscription lies on one cleavage plane. Keep refraction in the surrounding ice.
 vec3 inside=refract(ray,n,.79);
 float along=(-.142-o.z)/(abs(d.z)<.00001?.00001:d.z);
 vec3 q=o+d*along;
 float inStone=smoothstep(span.x,span.x+.008,along)*(1.-smoothstep(span.y-.008,span.y,along));
 vec2 coord=vec2(.5+q.x/1.16,.5-q.y/.145);
 vec3 letter=texture(letters,clamp(coord,.001,.999)).rgb*inStone;
 vec2 slide=(n.xy*.077+b.xy*.049+inside.xy*.021)*thick;
 vec2 rayUV=clamp(uv+slide,.001,.999);
 vec3 sky=texture(film,rayUV).rgb;
 sky.r=texture(film,clamp(rayUV+.064*slide,.001,.999)).r;
 sky.b=texture(film,clamp(rayUV-.064*slide,.001,.999)).b;
 vec3 mineral=texture(inclusions,front.xy*vec2(.54,1.57)+front.z*.39+.5).rgb;
 float vein=smoothstep(.44,.88,mineral.r);
 float power=beamPower+.35*retained+.1*titleCharge;
 vec3 tint=mix(vec3(.12,.53,1.29),vec3(1.37,.016,.41),smoothstep(-.32,.29,front.y+.46*front.x));
 float spec=ga((front.x+.81*front.y-.72*sin(.39*t))*8.);
 float facet=abs(n.y)+.74*abs(n.x);
 vec3 body=mix(col,sky,.42)*mix(vec3(.97),vec3(.28,.22,.51),.22*facet+.31*thick+.26*power);
 body+=tint*((.019+.12*power)*(.2+vein)+(.08+.31*power)*(.26+spec+.51*vein)*facet+.18*fres);
 body+=mix(tint,vec3(.87,.94,1.),.45)*(.16+.87*power)*(.48+spec+.45*vein)*(edge+.5*ridge);
 float bands=inStone*runeBand(vec2(q.x,abs(q.y)-.099))*(1.-smoothstep(.011,.013,abs(abs(q.y)-.111)))*(1.-smoothstep(.39,.57,abs(q.x)));
 float charge=titleCharge;
 vec3 cut=mix(tint,vec3(.58,.84,1.),.58);
 float edgeInk=texture(letters,clamp(coord+vec2(.0014,.011),.001,.999)).r;
 float carved=letter.r+.86*bands;
 body*=1.-.48*edgeInk;
 body+=cut*bands*charge*.71;
 float heart=ga((front.x-.51*sin(t*1.8))*3.)*ga(front.y*7.);
 body+=tint*power*(.17*heart+.34*ga((abs(front.x)-.64)*16.)*vein);
 float field=(1.-smoothstep(.033,.163,abs(q.y)))*(1.-smoothstep(.51,.73,abs(q.x)));
 body*=1.-charge*(.035+.69*letter.b);
 body=mix(body,body/(1.+1.78*body),field*charge*.95);
 body+=cut*(.188+.092*vein+.065*spec)*carved;
 body+=charge*(mix(cut,vec3(1.61,1.77,1.85),.78)*letter.r+.84*cut*letter.g+tint*.61*letter.b);
 // The narrow blur encodes distance immediately outside the cut.
 // Both masks are in engraving UVs, including on the inner edges of letters.
 float rim=smoothstep(.045,.27,letter.g)*(1.-letter.r);
 float halo=max(0.,letter.b-.14*letter.r);
 float excitation=charge*1.18;
 vec3 corona=mix(vec3(.014,.64,1.48),vec3(.94,.08,1.24),smoothstep(-.42,.55,q.x));
 body+=excitation*corona*(.85*rim+1.02*halo);
 return mix(col,body,smoothstep(0.,.005,thick));
}