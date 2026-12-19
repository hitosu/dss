// Physical radius times focal length, shared between the particle and galaxy passes.
const float nodeScale12=.015;
float span12(float age){
 float original=.009*exp(6.7*smoothstep(0.,13.,min(9.,age))+.659*max(0.,age-9.));
 float approach=.0086*exp(.065*age);
 if(age>=6.13)return original;
 return exp(mix(log(approach),log(original),smoothstep(4.48,6.13,age)));
}
