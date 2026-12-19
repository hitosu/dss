uniform sampler2D raw,water;
uniform float treatment;
float lum(vec3 rgb){return dot(rgb,vec3(.27,.61,.12));}
void main(){
 vec2 px=1./vec2(textureSize(raw,0));
 vec4 source=textureLod(raw,uv,0.);
 vec3 orig=source.rgb;
 vec3 brush=texture(water,uv).rgb;
 float L=lum(orig);
 vec3 fine=textureLod(raw,uv,1.35).rgb;
 vec3 medium=textureLod(raw,uv,2.98).rgb;
 vec3 diffuse=textureLod(raw,uv,4.39).rgb;
 float dog=lum(mix(orig,fine,.49))-lum(medium);
 float broad=lum(medium-diffuse);
 float pen=smoothstep(.017,.088,-dog);
 float speck=smoothstep(.06,.23,L-lum(medium));
 float mask=clamp(.96-.19*smoothstep(.13,.33,abs(dog))-.49*speck,.14,.97);
 vec3 col=mix(orig,brush,mask);
 // Compress smooth gradients into groups of gouache values.
 float l=lum(col);
 float tone=l*9.;
 float level=(floor(tone)+smoothstep(.32,.68,fract(tone)))/9.;
 col+=.46*(level-l);
 // Opaque touches of warm light, lavender underpainting, dry brush on paper.
 col+=vec3(.051,.026,.008)*(smoothstep(.15,.78,l)-.46);
 col+=vec3(.018,.014,.036)*(1.-smoothstep(.11,.55,l));
 col+=vec3(.112,.078,.031)*smoothstep(.07,.19,dog);
 col+=vec3(.054,.032,.017)*smoothstep(.043,.13,broad);
 col+=.34*max(diffuse-.72,vec3(0.));

 float deposit=.85*pen;
 deposit=max(deposit,.43*smoothstep(.057,.17,-broad)*(1.-speck));
 // Line coverage is carried separately from this point until the final pen pass.
 frag=vec4(mix(orig,col,treatment),deposit);
}
