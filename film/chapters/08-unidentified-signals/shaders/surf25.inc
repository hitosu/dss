// Sand spit, sheltered bay and a smaller series of distant inlets.
// Keep in sync with beach25 in life8.py.
float beach25(vec2 q){
 float z=q.y;
 float inlet=.81*sin(1.19*(z-3.59))+.32*sin(.64*z-.68)+.12*sin(2.47*z+.53)+.058*cos(4.11*z);
 return .185*(q.x-inlet*(1.-smoothstep(1.5,5.,abs(q.x)))*(1.-smoothstep(9.,17.,abs(z))));
}
// Mean beach slope 0.185. Positive x points inland. Slow the wave in
// shallow water and let a different part of the crest arrive first.
// Longer swash on the shallows avoids disconnected pools and popping foam.
vec2 swash25(vec2 q){
 float d=beach25(q)/.185;
 return q-vec2(.76*d*(1.-smoothstep(.55,2.65,abs(d))),0.);
}
float phaseAt26(vec2 q,float clock26){
 q=swash25(q);
 float x=q.x,z=q.y;
 return 3.38*x-3.03*(clock26-40.75)+.19*z+.48*sin(1.28*z+.25*x)+.69*sin(.67*z-.38*x+.35*clock26)
        +.19*sin(2.54*z-.53*clock26)+.68*exp(-sqrt((x+.12)*(x+.12)+.014)*1.8);
}
float swellPhase25(vec2 q){return phaseAt26(q,t);}
float swellAt26(vec2 q,float time26){
 float w=phaseAt26(q,time26);
 float shallow=1.-smoothstep(.43,1.48,abs(beach25(q)/.185));
 // A short push up the sand and a longer retreat, with alternating sets.
 w+=.39*shallow*(1.-cos(w));
 float shoal=exp(-abs(beach25(q)/.185+.48)*1.37);
 float range25=length(q);
 q=swash25(q);
 float crossWave=sin(4.67*q.x-.82*q.y-3.78*time26+.29*sin(q.y*1.9));
 float a=.024+.016*shoal+.008*sin(1.81*q.y-.92*time26)+.007*cos(1.16*q.x+.76*q.y-.81*time26);
 a+=shallow*(.011+.005*cos(.94*time26-.62*q.y));
 return (a*(cos(w)+(.22-.13*shallow)*cos(2.*w))+(.014-.007*shallow)*crossWave+
         .006*sin(6.3*q.x+2.4*q.y-4.15*time26))*(1.-smoothstep(9.,23.,range25));
}

float swell25(vec2 q){return swellAt26(q,t);}
