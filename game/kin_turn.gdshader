shader_type canvas_item;
render_mode unshaded;

#include "res://game/kin_faces_palette.gdshaderinc"

uniform bool back_view = false;

// The gold apron and orange sleeves share the warm outline of the skin.
// Constrain the exposed areas by both their location and their painted hues.
bool skin_tone(vec3 s) {
	return s.r > 0.49 && s.g > 0.355*s.r && s.b > 0.122 && s.b < 0.59 &&
		s.g > s.b + 0.052 && s.g < s.b + 0.313;
}

bool gold(vec3 s) {
	return s.g > s.b + 0.255 || (s.b < 0.125 && s.g > 0.50*s.r);
}

// Landmarks on the right-facing sheet. The caller mirrors the finished
// texture for leftward steps. Preserve the single painted eye and mouth.
vec3 profile_color(vec2 p, vec3 s, int who) {
	float x = p.x;
	float y = p.y;
	bool hair = false;
	bool skin = false;
	if (who == 0) {
		bool ear = within(p,vec4(232.0,161.0,274.0,216.0));
		float temple = 296.0 + max(0.0,119.0-y)*1.95 - clamp((y-119.0)*0.35,0.0,11.0);
		hair = !ear && (y < 97.0 || (y < 190.0 && x < temple) ||
			(y < 121.0 && x > 337.0+(y-97.0)*0.56) || (y < 245.0 && x < 239.0));
		bool beard = within(p,vec4(274.0,187.0,359.0,257.0)) &&
			s.r < 0.88 && s.g > 0.30 && s.g > 0.54*s.r;
		if (beard) {
			return mix(complexion(s,who),locks(s*0.82,who),0.62);
		}
		skin = ear || within(p,vec4(282.0,96.0,375.0,252.0)) ||
			within(p,vec4(237.0,213.0,304.0,283.0)) ||
			within(p,vec4(231.0,425.0,362.0,506.0)) && (x < 344.0 || y > 440.0);
	} else if (who == 1) {
		bool ear = within(p,vec4(737.0,211.0,785.0,263.0));
		if (within(p,vec4(744.0,236.0,773.0,267.0)) && gold(s)) {
			return s;
		}
		float temple = 824.0 - clamp((y-144.0)*0.80,0.0,38.0);
		bool curl = within(p,vec4(767.0,211.0,803.0,301.0)) && s.r < 0.74 && s.g < 0.35;
		hair = curl || (!ear && (y < 122.0 || (y < 211.0 && x < temple) ||
			(y < 174.0 && x > 837.0+(y-122.0)*0.34) || (y < 370.0 && x < 749.0)));
		skin = ear || within(p,vec4(785.0,121.0,871.0,283.0)) ||
			within(p,vec4(748.0,252.0,798.0,316.0)) ||
			(within(p,vec4(734.0,492.0,800.0,656.0)) && (y > 589.0 || x < 781.0+(y-492.0)*0.09)) ||
			within(p,vec4(722.0,926.0,765.0,954.0));
	} else {
		if (within(p,vec4(1153.0,271.0,1227.0,391.0)) && gold(s)) {
			return s;
		}
		bool ear = within(p,vec4(1218.0,403.0,1268.0,453.0));
		float temple = 1323.0 - clamp((y-349.0)*1.10,0.0,53.0);
		bool curl = within(p,vec4(1253.0,391.0,1285.0,468.0)) && s.r < 0.74 && s.g < 0.35;
		hair = curl || (!ear && (y < 335.0 || (y < 404.0 && x < temple) ||
			(y < 385.0 && x > 1335.0) || (y < 481.0 && x < 1240.0) ||
			(y < 509.0 && x < 1153.0)));
		skin = ear || within(p,vec4(1267.0,333.0,1352.0,479.0)) ||
			within(p,vec4(1234.0,447.0,1283.0,502.0)) ||
			within(p,vec4(1291.0,623.0,1331.0,671.0)) || within(p,vec4(1331.0,636.0,1366.0,665.0)) ||
			within(p,vec4(1218.0,930.0,1261.0,956.0));
	}
	if (hair) {
		return locks(s,who);
	}
	return skin && skin_tone(s) ? complexion(s,who) : s;
}

// The ear tips sit in the hair silhouette on the rear sheet. The three
// necklines and the ends of the curls do not follow a shared horizontal cut.
vec3 rear_color(vec2 p, vec3 s, int who) {
	float x = p.x;
	float y = p.y;
	bool hair = false;
	bool skin = false;
	if (who == 0) {
		float dx = abs(x-277.0);
		bool ear = y >= 168.0 && y < 215.0 && dx > 77.0-max(y-177.0,0.0)*0.57;
		bool neck = dx < 38.0 && y >= 242.0-dx*0.26 && y < 257.0;
		hair = y < 245.0 && !ear && !neck;
		// The mug hides the fingers on the inside edge of the right hand.
		skin = ear || neck || within(p,vec4(117.0,484.0,173.0,553.0)) ||
			within(p,vec4(126.0,566.0,178.0,645.0)) ||
			within(p,vec4(381.0,475.0,445.0,579.0)) || within(p,vec4(428.0,579.0,450.0,630.0));
	} else if (who == 1) {
		float dx = abs(x-766.0);
		if (y >= 233.0 && y <= 258.0 && dx > 50.0 && dx < 78.0) {
			return s;
		}
		bool ear = dx < 80.0 && dx > 76.0-(y-211.0)*0.93 && y >= 210.0 && y < 235.0;
		bool neck = dx < 25.0 && y >= 274.0-dx*0.38 && y < 294.0;
		bool curl = within(p,vec4(755.0,260.0,781.0,286.0)) && s.r < 0.68;
		hair = curl || (!ear && !neck && (y < 277.0 || (y < 329.0 && dx > 58.0)));
		// Follow the diagonal inner edge of each forearm past the apron bow.
		skin = ear || neck ||
			(y >= 487.0 && y < 644.0 && dx > min(116.0,74.0+(y-487.0)*0.39)) ||
			within(p,vec4(702.0,925.0,736.0,949.0)) || within(p,vec4(796.0,925.0,830.0,949.0));
	} else {
		float dx = abs(x-1263.0);
		if (y < 386.0 && dx > 53.0 && dx < 122.0 && gold(s)) {
			return s;
		}
		bool ear = y >= 403.0 && y < 442.0 && dx < 89.0 && dx > 83.0-(y-409.0)*0.70;
		bool neck = dx < 22.0 && y >= 459.0 && y < 488.0 && s.r > 0.68;
		hair = !ear && !neck && (y < 475.0 || (y < 505.0 && dx > 86.0));
		skin = ear || neck || (dx < 55.0 && dx > 4.0 && y >= 651.0 && y < 689.0) ||
			within(p,vec4(1201.0,933.0,1236.0,952.0)) || within(p,vec4(1290.0,933.0,1326.0,952.0));
	}
	if (hair) {
		return locks(s,who);
	}
	return skin && skin_tone(s) ? complexion(s,who) : s;
}

void fragment() {
	vec4 pixel = texture(TEXTURE,UV);
	if (pixel.a > 0.12 && warm_pixel(pixel.rgb)) {
		vec2 p = floor(UV * vec2(1536.0,1024.0));
		int who = int(floor(p.x / 512.0));
		pixel.rgb = back_view ? rear_color(p,pixel.rgb,who) : profile_color(p,pixel.rgb,who);
	}
	COLOR = pixel;
}
