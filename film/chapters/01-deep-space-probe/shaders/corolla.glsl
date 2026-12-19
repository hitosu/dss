uniform float localTime,flowerTime;
vec4 hingeAt(float n,float arc){
    float ring=mod(n,2.);
    float angle=n*.52359878+.025*cos(1.7*n);
    float lag=.133*ring+.052*sin(5.*n)+.055*arc;
    float fold=smoothstep(291.60,294.08,flowerTime-lag)*(1.-smoothstep(295.89,297.36,flowerTime-lag));
    float hinge=.075+.138*cos(n*1.9)+.119*sin(localTime*1.27+1.7*n)+.142*ring;
    hinge=mix(hinge,1.54-.083*ring-.18*(1.-arc),fold);
    float span=1.-.095*ring+.036*cos(1.71*n)+.027*sin(localTime*1.3+n*.66);
    return vec4(angle,hinge,fold,span);
}
