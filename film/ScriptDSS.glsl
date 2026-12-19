uniform sampler2D scriptDSS;
float ancient(vec2 p,float id,float lod){
 if(any(greaterThan(abs(p),vec2(.5))))return 0.;
 int k=int(mod(id,12.));
 vec2 o=vec2(186.+294.*float(k%4),k<4?719.:(k<8?912.:1123.));
 vec2 uv=(o+p*vec2(222.,-189.))/1254.;
 return textureLod(scriptDSS,uv,lod).r+.24*textureLod(scriptDSS,uv,lod+1.64).r;
}
