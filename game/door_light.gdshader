shader_type canvas_item;
render_mode unshaded;
uniform float opening : hint_range(0.0,1.0);
uniform vec2 foot;

void fragment() {
	// Reveal the door and the arriving character first, then the rest of
	// the new room. The old room and new actors never share a frame.
	vec2 d = (UV - foot) * vec2(1.0, 0.5625);
	float radius = mix(-0.12, 1.42, opening);
	float edge = smoothstep(radius - 0.52, radius + 0.29, length(d));
	COLOR = vec4(0.145, 0.078, 0.129, edge * 0.93 * (1.0-opening*0.46));
}
