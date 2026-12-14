shader_type canvas_item;
render_mode unshaded, blend_disabled;

// z is the shoulder half-width, w is the strength of the change.
uniform vec4 cuts[25];
uniform vec4 swatches[25];

void fragment() {
	vec4 src = texture(TEXTURE, UV);
	vec2 sheet = UV * 5.0;
	int id = int(min(floor(sheet.y),4.0) * 5.0 + min(floor(sheet.x),4.0));
	vec4 cut = cuts[id];
	vec2 offset = fract(sheet) - cut.xy;
	float side = abs(offset.x);
	vec4 swatch = swatches[id];
	// Exclude the head, long hair on either side, hands, trousers and dark outlines.
	float width = cut.z - max(0.0,0.05-offset.y)*0.96;
	float hem = (side>0.119 ? 0.171 : 0.221);
	float y = dot(src.rgb, vec3(.28,.56,.16));
	float light = smoothstep(.125,.28,y) * (1.0-smoothstep(.81,.98,y));
	if (src.a>.04 && side<width && offset.y>=0.0 && offset.y<hem) {
		float keep = src.r - src.b;
		if ((keep>.15 && src.g>src.b && side>.123) || (side<.047 && offset.y<.06)) {
			light = 0.0;
		}
		float base = dot(swatch.rgb, vec3(.28,.56,.16));
		vec3 dye = clamp(swatch.rgb * ((y+.09) / (base+.10)),vec3(.035),vec3(1.0));
		vec3 fabric = mix(dye,swatch.rgb,.10);
		src.rgb = mix(src.rgb,fabric,light*cut.w);
	}
	COLOR = src;
}
