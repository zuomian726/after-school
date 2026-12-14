// Both original sheets use warm brown highlights. Keep some of that warmth
// in the shadows and give the three relatives slightly different midtones.
uniform vec4 tint_skin : source_color;
uniform vec4 tint_hair : source_color;

float value_of(vec3 rgb) {
	return dot(rgb, vec3(0.36, 0.51, 0.13));
}

vec3 complexion(vec3 original, int who) {
	vec3 base = tint_skin.rgb;
	vec3 ref = vec3(0.99,0.66,0.41);
	float lift = who == 0 ? 0.96 : (who == 1 ? 1.01 : 1.045);
	float light = value_of(original) / value_of(ref);
	vec3 warmth = original - ref * light;
	vec3 dyed = base * (light * lift) + warmth * (0.24 + 0.30 * base.r);
	dyed += vec3(0.17,0.10,0.07) * max(0.0,light - 1.0);
	return clamp(dyed, vec3(0.035,0.016,0.025), vec3(1.0));
}

vec3 locks(vec3 original, int who) {
	float light = value_of(original);
	float depth = who == 0 ? 0.89 : (who == 1 ? 0.97 : 1.06);
	vec3 base = tint_hair.rgb * depth;
	vec3 shadow = vec3(0.083,0.031,0.067);
	vec3 highlight = mix(base,vec3(1.0,0.78,0.54),0.60);
	vec3 dyed = mix(shadow,base,clamp((light-0.10)*4.0,0.0,1.0));
	dyed = mix(dyed,highlight,clamp((light-0.35)*2.9,0.0,1.0));
	return mix(original,dyed,0.93*smoothstep(0.093,0.215,light));
}

bool within(vec2 p, vec4 box) {
	return p.x >= box.x && p.y >= box.y && p.x <= box.z && p.y <= box.w;
}

// Exclude the paper ground, linen, painted whites, lashes and deep outlines.
bool warm_pixel(vec3 s) {
	return s.r > 0.23 && s.r - s.g > 0.074 && s.r - s.b > 0.116 && s.g >= s.b * 0.82;
}
