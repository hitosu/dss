// View from within, then through two surfaces of the same moving cell.
void envelope(vec2 uv,vec3 a,vec4 background){
 vec3 ray=normalize(vec3((uv-.5)*vec2(1.777778,1.),-1.28));
 float along=dot(ray,a);
 vec3 off=(ray*along-a)/.37;
 float D=dot(off,off);
 D*=1.+.065*sin(5.*off.x+t)*cos(4.*off.y-.73*t)+.03*sin(9.*off.y+off.x*3.+t*.71);
 if(D>1.012||along<0.)discard;
 float chord=sqrt(max(.0,1.-D));
 float travel=along-.37*chord;
 if(travel>background.w)discard;
 vec3 n=(ray*travel-a)/.37;
 vec3 back=(ray*(along+.37*chord)-a)/.37;
 float front=smoothstep(-.045,.055,travel);
 float grazing=pow(1.-chord,1.6);
 float lens=smoothstep(.0,.135,travel);
 vec2 field=uv-vec2(.5)+a.xy/(-a.z)*vec2(-.72,-1.28);
 vec2 optical=.5+.76*field*(1.-(.11+.075*D)*lens);
 vec4 strands=textureLod(insideTex,optical,0.);
 vec3 keyLight=normalize(vec3(.31,.91,.32));
 float spec=pow(max(0.,dot(n,normalize(keyLight-ray))),33.);
 vec3 rim=mix(vec3(.05,.84,.94),vec3(1.,.08,.065),smoothstep(.0,.83,n.x-n.y*.37));
 vec3 colour=vec3(.002,.022,.039);
 vec3 q=ray*along-a;
 vec2 st=back.xy*.28+.5;
 vec3 web=textureLod(fiber,st,1.).rgb;
 float head=.52*ga((back.x-.24)*2.4)*exp(2.9*(back.y-.65));
 colour+=vec3(.016,.52,.56)*head*(.39+web.g);
 colour+=web*web*vec3(.1,.29,.34)*(.28+.72*front);
 float light=ga((back.x-.16)*4.)*smoothstep(-.25,.65,back.y);
 colour+=vec3(.024,.82,.86)*light*(1.-front)*(.62+.63*tex(back.xy*.14).r);
 colour+=vec3(.005,.07,.084)*chord;
 vec2 bgUV=uv-field*lens*(.22+.18*D);
 vec3 transmitted=textureLod(world,clamp(bgUV,.002,.998),0.).rgb;
 colour+=transmitted*front*(.19+.34*D);
 colour=colour*(1.-.89*strands.a)+strands.rgb*vec3(.88,.81,.8);
 // Suspended reticulum at different depths with a narrow moving focal plane.
 for(int j=0;j<3;j++){
  float k=float(j);
  float z=mix(max(.0,travel),along+.37*chord,.18+.238*k);
  vec3 v=(z*ray-a)/.37;
  vec2 xy=v.xy*(.29+.038*k)+.5+.058*cos(vec2(3.,5.)*k+t*.3);
  vec3 threads=textureLod(fiber,xy,clamp(2.5-3.*z+.41*k,0.,3.)).rgb;
  colour+=threads*threads*chord*(.05+.18*front);
 }
 vec2 film=.5+.34*n.xy+vec2(.009*t,.0);
 float crossing=ga((travel+.05*(ray.x-.3*ray.y))/.049);
 vec3 skin=textureLod(fiber,film,1.+3.7*crossing).rgb;
 vec3 skin2=textureLod(fiber,film+.035*n.xy+.007,1.4+3.6*crossing).rgb;
 vec3 glint=vec3(.57,1.,1.)*spec;
 float lit=max(0.,dot(n,keyLight));
 colour+=front*((.095+.37*lit)*skin*skin+glint*.54+rim*(.74*grazing+.15*ga((D-.92)*54.))*(.54+skin2.g));
 vec3 glossN=normalize(n+.08*(skin2-.5));
 vec3 glossR=reflect(ray,glossN);
 colour+=front*vec3(.72,.97,1.)*(1.13*pow(sat(dot(glossR,keyLight)),105.)+.55*ga((glossR.y-.64+.18*glossR.x)*23.)*ga(glossR.x*1.84));
 colour+=front*rim*(.1+.47*skin.r)*max(0.,n.x-.26*n.y);
 colour=mix(colour,vec3(.026,.56,.65)*(.46+skin.g)+skin2*skin2*.44,crossing*.57);
 float alpha=1.-smoothstep(.978,1.012,D);
 frag=vec4(mix(background.rgb,colour,distFog(length(a))),alpha);
}
