shader_type canvas_item;
render_mode unshaded;

#include "res://game/kin_faces_palette.gdshaderinc"

uniform ivec3 faces = ivec3(0);
varying vec4 sprite_color;

void vertex() {
	sprite_color = COLOR;
}

// Pixel coordinates on family.png. Separate the exposed skin from the red
// flannel, orange sweatshirt, warm apron, ribbon and paper boat.
vec3 body_color(vec2 p, vec3 s, int who) {
	if (!warm_pixel(s)) {
		return s;
	}
	float x = p.x;
	float y = p.y;
	bool hair = false;
	bool face = false;
	bool hands = false;
	bool beard = false;
	if (who == 0) {
		hair = y < 88.0 || (y < 114.0 && x < 274.0 - (y-88.0)*1.05)
			|| (y < 169.0 && (x < 221.0 || x > 350.0));
		face = within(p,vec4(184.0,88.0,389.0,249.0)) || within(p,vec4(246.0,243.0,338.0,311.0));
		beard = within(p,vec4(226.0,195.0,353.0,258.0)) && s.r < 0.88 && s.g > 0.30;
		hands = within(p,vec4(104.0,410.0,239.0,509.0)) || within(p,vec4(383.0,480.0,470.0,599.0));
	} else if (who == 1) {
		bool ear = within(p,vec4(687.0,216.0,712.0,251.0)) || within(p,vec4(838.0,205.0,865.0,245.0));
		hair = y < 131.0 || (y < 366.0 && !ear && (x < 712.0 || x > 838.0 ||
			(y < 206.0 && x < 762.0-(y-131.0)*0.53)));
		face = ear || within(p,vec4(708.0,128.0,840.0,288.0)) || within(p,vec4(750.0,282.0,805.0,366.0));
		float dx = abs(x-775.0);
		hands = y >= 474.0 && y < 621.0 && dx < min(99.0,110.0-(y-474.0)*0.49) && dx > max(0.0,62.0-(y-475.0)*0.73);
		hands = hands || within(p,vec4(714.0,923.0,747.0,941.0)) || within(p,vec4(787.0,923.0,824.0,941.0));
	} else {
		bool ear = within(p,vec4(1181.0,409.0,1209.0,448.0)) || within(p,vec4(1336.0,408.0,1365.0,449.0));
		bool bow = (x < 1207.0 || x > 1343.0) && y < 390.0 && s.g > s.b + 0.225;
		if (bow) {
			return s;
		}
		hair = y < 327.0 || (y < 484.0 && !ear && (x < 1207.0 || x > 1338.0 ||
			(y < 380.0 && s.r < 0.72)));
		float collar = max(0.0,y-492.0)*0.84;
		face = ear || within(p,vec4(1206.0,325.0,1341.0,476.0)) || within(p,vec4(1255.0+collar,472.0,1294.0-collar,514.0));
		hands = within(p,vec4(1207.0,627.0,1259.0,670.0)) || within(p,vec4(1285.0,627.0,1337.0,670.0));
	}
	if (hair) {
		return locks(s,who);
	}
	if (beard) {
		return mix(complexion(s,who),locks(s*0.82,who),0.62);
	}
	// Shades of the skin have a smaller gap between green and blue than gold.
	if ((face || hands) && s.r > 0.49 && s.g > s.b + 0.052 && s.g < s.b + 0.313 && s.b > 0.122 && s.g > 0.355*s.r) {
		return complexion(s,who);
	}
	return s;
}

// These landmarks belong to the front-facing sprites, not the portrait sheet.
// Work in source pixels, so mirroring and the walking crop use the same face.
vec3 actor_face(vec3 rgb, vec2 p, int who, int state) {
	int mood = state % 12;
	vec2 first = who == 0 ? vec2(252.0,161.0) : (who == 1 ? vec2(734.0,207.0) : vec2(1233.0,402.0));
	vec2 second = who == 0 ? vec2(325.0,157.0) : (who == 1 ? vec2(812.0,203.0) : vec2(1313.0,399.0));
	vec2 mid = (first+second)*0.5;
	vec2 eye = p.x < mid.x ? first : second;
	vec2 offset = p-eye;
	vec2 lid = abs(offset);
	vec3 ink = vec3(0.16,0.044,0.06);
	vec3 tone = complexion(vec3(0.996,0.65,0.41),who);
	if (state >= 12 || mood == 8) {
		if (lid.x < 24.0 && lid.y < 19.0 && lid.x+lid.y < 37.0) {
			float line = 6.0 - floor(lid.x*0.29);
			return abs(offset.y-line)<4.1 ? ink : tone;
		}
	}
	if ((mood == 1 || mood == 4 || mood == 10 || mood == 11) && lid.x<17.0 && abs(offset.y-26.0)<7.0) {
		return mix(rgb,vec3(0.94,0.24,0.23),mood == 4 ? 0.36 : 0.18);
	}
	if (mood == 2 && abs(offset.x+6.0)<4.5 && abs(offset.y-24.0)<7.0) {
		return vec3(0.63,0.85,0.95);
	}
	if (mood == 2 || mood == 3 || mood == 5 || mood == 6 || mood == 8) {
		vec2 lip = abs(p - (mid + vec2(0.0,who == 0 ? 52.0 : 44.0)));
		float width = who == 0 ? 36.0 : 24.0;
		if (lip.x <= width && lip.y <= 9.0) {
			if (mood == 3 || mood == 8) {
				return lip.x < 9.0 && lip.y < 7.0 ? ink : tone;
			}
			float curve = mood == 5 ? 0.0 : floor(lip.x*0.29)-3.0;
			return abs(p.y-mid.y-(who == 0 ? 52.0 : 44.0)-curve)<3.1 && lip.x<width*0.72 ? ink : tone;
		}
	}
	return rgb;
}

void fragment() {
	vec4 color = texture(TEXTURE,UV);
	vec2 p = floor(UV / TEXTURE_PIXEL_SIZE);
	int who = int(floor(p.x / 512.0));
	if (color.a > 0.12 && p.y < 944.0) {
		color.rgb = body_color(p,color.rgb,who);
		int state = who == 0 ? faces.x : (who == 1 ? faces.y : faces.z);
		if (state > 0 && p.y < 465.0) {
			color.rgb = actor_face(color.rgb,p,who,state);
		}
	}
	COLOR = color * sprite_color;
}
