// Both lobes are sections of the same spinning cone. Work in the view
// frame sheared to the height of the pulsar. These lobes affect the sky only.
// A point s along the axis projects to (src.x + f*s*sin(a))/(1-s*cos(a)).
// Never draw a clipped segment with a hard endpoint on the near plane.
vec3 jets(vec2 p,vec2 src,float f,float a,float atCamera,float strength,float time){
 vec2 q=p-src;
 float sn=sin(a),cs=cos(a);
 float lateral=sn+src.x*cs/f;
 float dx=abs(q.x);
 float denom=f*sn+p.x*cs;
 float front=smoothstep(-.012,.043,denom*sign(lateral));
 float stretch=abs(lateral);
 float side=q.x*sign(lateral)*cs;
 float range=dx/max(.012,abs(denom));
 float reach=exp(-range*.71)*front;
 float width=.009+.251*dx/max(.155,stretch);
 float h=q.y/width;
 float fade=(1.-smoothstep(.03,.91,atCamera))*smoothstep(.035,.255,stretch);
 // The distant jets remain visible broadside. Near opposition they disappear
 // into the stellar corona before there is a resolvable edge in the field.
 if(time>=16.)fade*=smoothstep(.105,.33,stretch);
 // A fainter counterjet recedes. Broad, feathered gas and a folded core
 // have the same origin; luminous knots stream outwards along each pole.
 float r=range*19.-time*3.84;
 float fil=.76+.15*cos(r+sin(9.*h))+.095*cos(1.82*r-17.*h);
 float envelope=exp(-h*h*1.9);
 float inner=exp(-h*h*14.);
 float ripple=.55+.45*cos(28.*h+.46*sin(r)+2.2*range);
 float nearSide=smoothstep(-.18,.22,side);
 vec3 mist=vec3(.12,.46,.96)*envelope*(.31+.23*fil+.12*ripple);
 vec3 hotJet=vec3(.38,.87,1.)*inner*(.29+.42*fil+.14*ripple);
 vec3 folds=vec3(.32,.58,1.)*exp(-pow(abs(abs(h)-.59)*7.6,2.))*.12;
 return (mist+hotJet+folds)*reach*fade*strength*(.73+.34*nearSide);
}
