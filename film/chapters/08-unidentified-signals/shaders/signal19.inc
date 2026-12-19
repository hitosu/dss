// A single emitter drives the filament, its moving crest and the reflected light.
vec3 signalRGB(vec4 info){
 float key=cos(info.w);
 if(info.z==1.||info.z==6.)return mix(vec3(.012,1.31,.57),vec3(.018,.52,1.58),.47+.42*key);
 if(info.z==2.||info.z==5.)return mix(vec3(1.37,.034,.31),vec3(.92,.038,1.33),.52+.41*key);
 if(info.z==3.||info.z==4.)return mix(vec3(.33,.087,1.32),vec3(1.31,.37,.065),.46+.45*key);
 vec3 c=info.x>1.?vec3(1.24,.087,.31):mix(vec3(1.34,.29,.053),vec3(.026,.68,1.37),clamp(info.x,0.,1.));
 return mix(c,mix(vec3(1.,.086,.38),vec3(.07,.79,1.3),.5+.5*key),.32+.28*key);
}
float power19(float opening,float note){return opening*(.093+4.23*note);}
float crest19(float y,float phase,float now){
 float s=(fract(3.1*y-1.15*now+phase)-.5)*10.;
 return .70+.30*exp(-s*s);
}
