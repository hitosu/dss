uniform vec3 center;
uniform mat3 turn;
uniform float radius;
uniform int species;
in vec3 P;
in vec2 tex;
in float kind;
out vec3 V,local,rest;
out vec2 coordV;
flat out int tag;
out vec3 folds;
out vec3 hideNormal;
// Height, occlusion and rolled edge on the same continuous cheek surface.
vec3 gills(vec2 xy){
    vec3 section=vec3(0.);
    for(int j=0;j<4;j++){
       float i=float(j);
       float low=-.076+.023*i,high=.137-.010*i;
       float h=clamp((xy.y-low)/(high-low),0.,1.);
       float shape=4.*h*(1.-h);
       float cycle=.5+.5*sin(1.91*t+.22*localTime-.27*i);
       float open=cycle*cycle*(3.-2.*cycle);
       float arc=.633-.066*i-(.029-.003*i)*shape+.016*(h-.5);
       float x=xy.x-arc;
       float width=.0035+shape*(.0025+.005*open);
       float slit=ga(x/width);
       float lip=ga((x-width-.011)/.007);
       float swell=ga((x-width-.011)/.018);
       section+=vec3((.009+.008*open)*swell-(.005+.004*open)*slit,
                     slit,lip)*shape*shape;
    }
    return section;
}
void main(){
 tag=int(kind);
 folds=vec3(0.);
 hideNormal=vec3(0.);
 vec3 p=P;
 if(tag==0){
    // Integrate the bending angle over the span so a high stroke doesn't
    // stretch the membrane. The leading edge drives the trailing edge.
    float span=max(0.,abs(P.z)-.143);
    float phase0=localTime-.88*(.53-P.x);
    vec2 arc=vec2(0.);
    for(int j=0;j<10;j++){
       float r=span*(float(j)+.5)*.1;
       float theta=(.54+.43*r)*smoothstep(0.,.235,r)*sin(phase0-2.35*r);
       arc+=vec2(cos(theta)-1.,sin(theta));
    }
    p.zy+=vec2(sign(P.z),1.)*arc*(span*.1);
 }
 if(tag==4){
    p.y+=.18*tex.x*sin(localTime-tex.x*5.);
    p.z+=.098*tex.x*sin(localTime*.84-tex.x*4.);
 }
 if(tag==9){
    float n=floor(tex.x*.5);
    vec4 state=hingeAt(n,tex.y);
    float angle=state.x,hinge=state.y,fold=state.z,span=state.w,ring=mod(n,2.);
    float s=(P.y-.104)*span;
    float radial=.104+cos(hinge)*s-P.z*sin(hinge);
    float sideways=P.x*(1.-.4*fold);
    p=vec3(radial*cos(angle)-sideways*sin(angle),radial*sin(angle)+sideways*cos(angle),s*sin(hinge)+P.z*cos(hinge)+.023*ring);
 }
 if(species==7){
    if(tag==10 && P.x>.34 && P.x<.71 && P.y>-.10 && P.y<.16){
       folds=gills(P.xy);
       p.z+=sign(P.z)*folds.x;
    }
    float k=clamp(.73-P.x,0.,2.7);
    p.y+=.092*k*k*sin(localTime-1.69*k);
    p.x+=.028*k*cos(localTime-1.69*k);
    if(tag==11 && P.x>-.7){
       float span=max(0.,tex.x-.065);
       float pitch=.182*sin(localTime*1.27-.72*span)*smoothstep(0.,.26,span);
       vec2 arm=vec2(.659*span,-.328*(sin(tex.x*1.89)-sin(.065*1.89)));
       vec2 delta=mat2(cos(pitch),sin(pitch),-sin(pitch),cos(pitch))*arm-arm;
       p.y+=delta.y;
       p.z+=sign(P.z)*delta.x;
    }else if(tag==11)p.y+=.12*abs(p.z)*sin(localTime*1.27);
 }
 if(species==8){
    float k=max(0.,.17-p.y);
    float freeSpan=tag==16?max(0.,tex.x-.11):0.;
    float pulseTime=localTime-2.7*freeSpan*smoothstep(0.,.26,freeSpan);
    p.xz*=.925+.116*cos(pulseTime)+.045*sin(pulseTime*2.);
    p.y+=max(0.,p.y-.12)*.16*sin(localTime);
    p.x+=k*(.24*sin(localTime-4.8*k)+.08*sin(12.*k+p.z*15.+localTime));
    p.z+=k*.11*cos(localTime-4.*k+p.x*2.);
 }
 if(species==11){
    // Transport the cross section along the spine. The head has a common basis.
    float anchor=P.x;
    vec3 offset=P;
    if(tag==20){
       float n=2.*floor(tex.x*.5);
       float u=tex.x-n;
       anchor=.819-.101*n;
       float lever=max(0.,u-.19);
       float pitch=.30*sin(localTime*2.35-7.*(1.25-anchor)-1.1*lever)*smoothstep(0.,.35,lever);
       float arm=abs(P.z)*1.76*lever/(.68+1.76*u);
       offset.y+=arm*sin(pitch);
       offset.z+=sign(P.z)*arm*(cos(pitch)-1.);
       anchor=mix(anchor,P.x,.39*smoothstep(.12,.94,u));
    }
    float x=mix(anchor,.975,smoothstep(.64,.92,anchor));
    if(tag==12)x=.975;
    float k=1.25-x;
    float rise=localTime-3.86*k, yaw=localTime*.79-3.3*k;
    vec3 tangent=normalize(vec3(1.,.865*cos(rise),-.505*sin(yaw)));
    vec3 side=normalize(cross(tangent,vec3(0.,1.,0.)));
    vec3 dorsal=cross(side,tangent);
    if(tag==19){
       float a=6.2831853*tex.y;
       vec3 radial=dorsal*cos(a)+side*sin(a)/.93;
       vec3 skull=vec3(max(P.x-.975,0.)/.048841,(P.y-.02)/.024336,P.z/.020736);
       vec3 face=mat3(tangent,dorsal,side)*normalize(skull);
       hideNormal=turn*normalize(mix(radial,face,smoothstep(.8,.975,P.x)));
    }
    p=vec3(x,.224*sin(rise),.153*cos(yaw))+mat3(tangent,dorsal,side)*vec3(offset.x-x,offset.yz);
 }
 if(tag==22||tag==23){
    float span=abs(P.x)-.112;
    float theta=.79*sin(localTime-.24*float(tag-22)-.37*span)+.39;
    p.z=.022+span*sin(theta)+(P.z-.022)*cos(theta);
    p.x=sign(P.x)*(.112+span*cos(theta)-(P.z-.022)*sin(theta));
 }
 if(tag==26){
    // Keep the entire intersection with the scapula rigid. The first six
    // rows clear its outermost point (.161) before any rotation is applied.
    float span=max(tex.x-.1,0.);
    if(span>0.){
       vec2 arm=vec2(0.);
       for(int k=0;k<16;k++){
          float h=span*(float(k)+.5)/16.;
          float bend=.84*cos(localTime-1.34*h)+.39*cos(3.141593*(h+.1))+.055;
          float theta=bend*smoothstep(0.,.105,h);
          arm+=vec2(sin(theta),cos(theta));
       }
       p.yz=(vec2(P.y,.186)+arm*(.83*span/16.))*vec2(1.,sign(P.z));
    }
 }
 if(tag==34){
    float delay=localTime-4.27*tex.x+.29*sign(P.z);
    p.y+=tex.x*.126*sin(delay);
    p.z+=tex.x*.045*cos(.78*delay);
 }
 V=center+radius*(turn*p);
 local=p;rest=P;
 coordV=tex;
 if(tag==20)coordV=vec2(mod(tex.x,2.),.5+.5*cos(6.283185*tex.y));
 float d=-V.z;
 gl_Position=vec4(V.x*lens,V.y*lens*1.777778,d-.2,d);
}
