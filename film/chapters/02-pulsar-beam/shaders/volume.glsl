// Only integrate illuminated dust between the observer and the surface.
vec3 volume(vec2 p,float stopZ){return .53*dustLight(p,stopZ);}
