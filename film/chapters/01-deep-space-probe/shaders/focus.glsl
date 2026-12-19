// Optical pass in the camera gate. Reverse perspective before evaluating defocus.
// The true sky has no mesh depth. Keep its wash gentle and exclude the foreground
// when normalizing the sky, so the ship's ink never bleeds into sharp stars.
uniform sampler2D beforeLens,sceneZ;
uniform ivec2 direction;
uniform float focus,aperture;
float inverseZ(ivec2 p){
 return 10.*(1.-texelFetch(sceneZ,p,0).r);
}
float amount(float diopter){
 if(diopter<.000005)return .23;
 float error=focus*diopter-1.;
 return smoothstep(.115,error>0.?.76:.61,abs(error));
}
void main(){
 ivec2 p=ivec2(gl_FragCoord.xy),limit=textureSize(beforeLens,0)-1;
 float z=inverseZ(p);
 float blur=amount(z)*aperture;
 vec3 base=texelFetch(beforeLens,p,0).rgb;
 vec3 sum=base,front=vec3(0.);
 float w=1.,coverage=0.;
 // Constant aperture samples in pixels at the master resolution. No temporal jitter.
 for(int i=-6;i<=6;++i){
  if(i==0)continue;
  ivec2 q=clamp(p+direction*i,ivec2(0),limit);
  float dz=inverseZ(q);
  float slope=(dz-z)*focus;
  float r2=float(i*i);
  vec3 rgb=texelFetch(beforeLens,q,0).rgb;
  if(slope>.105){
   // A closer silhouette covers only its own defocused footprint.
   float nb=amount(dz)*aperture;
   float sigma=.23+2.29*nb;
   float k=exp(-.5*r2/(sigma*sigma))/(2.5066*sigma);
   front+=k*rgb;
   coverage+=k;
  }else{
   float sigma=.23+2.29*blur;
   float k=exp(-.5*r2/(sigma*sigma));
   // A receding surface can contribute only through a soft foreground edge.
   if(slope<-.105)k*=blur;
   sum+=rgb*k;
   w+=k;
  }
 }
 frag=vec4(sum/w*(1.-min(.96,coverage))+front,1.);
}
