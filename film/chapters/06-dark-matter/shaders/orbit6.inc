float gate(float a,float b){return smoothstep(a,b,clock);}
float bearing(){return -.18-.02334*clock*exp(-.46*clock)+.19*gate(1.,16.)-.18*gate(22.,34.)+.68*gate(30.,49.);}
float scaleCam(){return .83+.36*sin(3.45)+(-.060*clock*exp(-.65*clock))+.645*gate(0.,17.)+.43*gate(22.,33.)-.47*gate(30.,43.);}
float orbitAngle(){return 2.16+.036*clock+.448*(1.-exp(-.221*clock))+.34*gate(22.,32.);}
vec2 axis6(){float a=orbitAngle();return vec2(cos(a),.46*sin(a));}
mat2 rot6(float a){return mat2(cos(a),sin(a),-sin(a),cos(a));}
float ribbon(float x,float k,float h){
 float f=sin(x*5.3+h*.255+k*.64);
 return (.19+.081*sin(k*2.1))*f*(1.-smoothstep(.02,.57,abs(x)))+.027*sin(x*11.-h*.33+k)+.012*(k-4.);
}

vec2 horizon6(){return vec2(.46-.74*gate(30.,53.),-1.86+.55*gate(30.,52.));}
