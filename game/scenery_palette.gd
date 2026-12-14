extends RefCounted

# One sample from the supplied sprite. Neither the player nor the interface is
# rendered with this material. Coordinates below are in the 1280 × 720 stage.
const CODE = """
shader_type canvas_item;
render_mode unshaded;

uniform vec2 pixel_scale;
uniform int sheet;
uniform int place;
uniform int season;
uniform bool open_air;
uniform vec4 sky;     // night, sunrise, sunset, cloud
uniform vec4 ground;  // rain, mist, snow cover, spring bloom
uniform vec2 drift;   // cloud offset and the edge of the moving shadow
uniform vec4 sun; // ground direction, direct light, existing house veil, task light
uniform vec2 travel;
uniform vec2 origin;
uniform float reveal;
varying vec2 stage;

void vertex() {
	stage = VERTEX * pixel_scale;
}

bool box(vec2 p, float l, float t, float r, float b) {
	return p.x >= l && p.y >= t && p.x < r && p.y < b;
}

// Reserve roofs, masonry, sports turf, the fox banner and wooden furniture.
// Foliage is selected a second time by chroma, so silhouettes retain their ink.
bool canopy(vec2 p) {
	if (sheet == 0) {
		return (p.y < 88.0 && p.x < 179.0) ||
			(p.y < 167.0 && ((p.x > 337.0 && p.x < 389.0) || (p.x > 496.0 && p.x < 557.0))) ||
			(p.x < 178.0 && p.y > 156.0 && p.y < 260.0) ||
			(p.x < 279.0 && p.y > 270.0 && p.y < 570.0) ||
			(p.x < 188.0 && p.y > 663.0) ||
			(p.x > 473.0 && p.x < 565.0 && p.y > 165.0 && p.y < 257.0) ||
			(p.x > 738.0 && p.y < 48.0) ||
			(p.x > 782.0 && p.x < 874.0 && p.y < 248.0) ||
			(p.x > 1080.0 && p.y > 378.0 && p.y < 480.0) ||
			(p.x > 1214.0 && p.y > 585.0);
	}
	if (sheet == 1) {
		if (p.y > 446.0) { return p.x < 221.0 || p.x > 1055.0; }
		if (place == 24) { return p.y < 123.0 || p.x < 112.0 || p.x > 1188.0; }
		if (place == 31) { return p.y < 72.0 || p.x < 90.0 || p.x > 1146.0; }
		if (place == 25) { return p.x < 202.0 || p.x > 1184.0; }
		if (place == 2) { return p.y < 83.0 || p.x < 94.0 || p.x > 1172.0; }
		return (p.x < 365.0 || p.x > 934.0) && p.y < (place == 12 ? 274.0 : 169.0);
	}
	if (sheet == 2) {
		if (p.y > 491.0) { return (p.x < 233.0 || p.x > 1000.0) && place != 28; }
		if (place == 1 || place == 3 || place == 6 || place == 8) { return p.x < 308.0 || p.x > 566.0; }
		if (place == 7) { return p.x < 105.0 || p.x > 941.0; }
		if (place == 5 || place == 34) { return (p.x < 255.0 && p.y < 146.0) || p.x > 992.0; }
		if (place == 27 || place == 33 || place == 32) { return (p.x < 128.0 || p.x > 1030.0) && p.y < 300.0; }
		return (p.x < 192.0 || p.x > 949.0 || (p.x > 622.0 && p.y < 100.0)) && p.y < 396.0;
	}
	if (place == 5) { return p.y < 157.0 && (p.x < 328.0 || p.x > 965.0); }
	if (place == 6) { return p.x > 491.0 && p.y > 87.0 && p.y < 185.0; }
	if (place == 14) { return p.y < 207.0 && (p.x < 455.0 || p.x > 837.0); }
	return (p.x < 328.0 || p.x > 974.0) && p.y < 281.0;
}

bool lawn(vec2 p) {
	if (sheet == 0) {
		if (p.y > 438.0 && (p.x < 528.0 || p.x > 742.0)) {
			return !box(p,174.0,574.0,387.0,671.0) && !box(p,903.0,484.0,1217.0,649.0);
		}
		return (p.y < 273.0 && ((p.x < 178.0 && p.y > 157.0) ||
			(p.x > 359.0 && p.x < 565.0 && p.y > 211.0) || (p.x > 737.0 && p.x < 875.0))) ||
			(p.x > 875.0 && p.y < 103.0);
	}
	if (sheet == 1) {
		return (p.y > 461.0 && (p.x < 603.0 || p.x > 686.0)) ||
			(p.y < 398.0 && (p.x < 276.0 || p.x > 1025.0 || p.y > 342.0));
	}
	if (sheet == 2) {
		return p.y > 511.0 || (p.x > 916.0 || p.x < 146.0) ||
			(place != 9 && place != 10 && place != 11 && place != 33 && place != 32 && place != 27);
	}
	return place == 5 || (place != 6 && (p.x < 214.0 || p.x > 1063.0));
}

bool paving(vec2 p) {
	if (sheet == 0) {
		return ((p.x > 568.0 && p.x < 724.0) || (p.y > 283.0 && p.y < 430.0 && p.x > 243.0)
			|| (p.y > 167.0 && p.y < 283.0 && p.x > 196.0 && p.x < 345.0))
			&& !box(p,763.0,321.0,896.0,404.0);
	}
	if (sheet == 1) { return (p.y > 398.0 && p.y < 465.0) || (p.y > 351.0 && p.x > 607.0 && p.x < 688.0); }
	if (sheet == 2) {
		float road = place < 10 && place != 2 ? 466.0 : 542.0;
		return abs(p.y - road) < 36.0 || (p.x > 592.0 && p.x < 688.0 && p.y >= road);
	}
	return p.y > 373.0 && place != 5;
}

// The dormer and the classroom have different vanishing points. Light and
// weather inside their panes never extend across the rest of the room.
bool glass(vec2 p) {
	if (sheet == 4) { return box(p,360.0,46.0,635.0,217.0); }
	if (sheet == 5) { return box(p,391.0,42.0,505.0,152.0); }
	if (sheet == 6) {
		return (box(p,13.0,22.0,77.0,345.0) || box(p,109.0,0.0,162.0,289.0) || box(p,192.0,0.0,240.0,217.0))
			&& p.y < 353.0 - p.x * 0.51;
	}
	if (place == 0) { return box(p,509.0,10.0,772.0,194.0); }
	if (place == 1) { return box(p,576.0,28.0,723.0,213.0); }
	if (place == 2) { return box(p,470.0,49.0,815.0,218.0); }
	if (place == 4) { return box(p,377.0,0.0,900.0,145.0); }
	if (place == 9) { return box(p,318.0,55.0,430.0,209.0) || box(p,896.0,55.0,1008.0,209.0); }
	if (place == 10) { return box(p,1065.0,78.0,1200.0,209.0); }
	return false;
}

vec3 foliage(vec3 c, float l, float leaf, float grass, float snow) {
	// Dark red outlines stay below the threshold. The slightly lighter palette
	// on top of a crown catches snow before its undergrowth does.
	float tone = clamp(l * 1.12 + 0.12 * (c.r - c.b), 0.0, 1.0);
	if (season == 1 || snow > 0.01) {
		vec3 frost = mix(vec3(0.17,0.27,0.37),vec3(0.68,0.82,0.93),smoothstep(0.05,0.61,tone));
		frost = mix(frost,vec3(1.0,0.99,0.96),smoothstep(0.39,0.87,tone));
		float cover = smoothstep(0.43 - snow*0.32,0.72 - snow*0.25,tone);
		vec3 dormant = vec3(0.12,0.14,0.21) + l * vec3(0.61,0.64,0.62);
		vec3 winter = mix(dormant,frost,clamp(cover + snow*0.48,0.0,1.0));
		return mix(c,winter,max(leaf,grass) * (season == 1 ? 0.97 : snow));
	}
	if (season == 0) { return c; }
	vec3 green = mix(vec3(0.038,0.18,0.195),vec3(0.31,0.68,0.255),smoothstep(0.08,0.65,tone));
	green = mix(green,vec3(0.88,0.91,0.335),smoothstep(0.51,1.0,tone));
	vec3 meadow = vec3(c.r*0.67,c.g*0.98,c.b*0.58 + 0.116);
	if (season == 2) {
		vec3 petals = mix(vec3(0.46,0.13,0.235),vec3(1.0,0.646,0.704),smoothstep(0.07,0.66,tone));
		petals = mix(petals,vec3(1.0,0.95,0.85),smoothstep(0.54,0.93,tone));
		green = mix(green,petals,ground.w * smoothstep(0.12,0.46,c.r - c.g + 0.18));
		meadow += vec3(0.085,0.055,0.005);
	}
	return mix(mix(c,meadow,grass),green,leaf);
}

vec3 outside(vec3 c, vec2 p, bool pane) {
	float l = dot(c, vec3(0.32,0.53,0.15));
	float amber = smoothstep(0.17,0.37,c.r - c.b) * smoothstep(0.04,0.15,c.r - c.g);
	float turf = smoothstep(0.075,0.215,c.g - c.b) * (1.0 - smoothstep(0.0,0.134,c.r - c.g));
	float leaf = (pane || canopy(p)) ? amber : 0.0;
	float grass = (pane || lawn(p)) ? turf : 0.0;
	bool path = !pane && paving(p);
	if (sheet < 2 && !pane && (path || lawn(p))) {
		// The original stage includes scattered fallen maple leaves.
		leaf = max(leaf,amber*smoothstep(0.315,0.49,c.r-c.g));
	}
	vec3 paint = foliage(c,l,leaf,grass,ground.z);
	if (path && ground.z > 0.0) {
		// Ploughed paving retains its joints and the painted tree shadows.
		paint = mix(paint,vec3(0.13,0.25,0.39)+vec3(0.95,0.86,0.76)*l,ground.z*0.89);
	}
	if (path && ground.x > 0.0) {
		paint *= mix(vec3(1.0),vec3(0.68,0.76,0.88),ground.x);
	}
	float band = smoothstep(0.0,1.0,p.x/1280.0);
	float haze = ground.y * (0.11+0.32*(1.0-smoothstep(68.0,526.0,p.y)));
	paint = mix(paint,vec3(0.765,0.829,0.884),haze);
	// Broad cool shadows move in whole pixel steps. Only diffuse illumination
	// varies, never the UVs or the outlines of objects.
	float shade = smoothstep(0.0,185.0,drift.y-abs(p.x+p.y*0.39-drift.x));
	paint *= vec3(1.0,1.0,1.0)-vec3(0.22,0.15,0.066)*sky.w-vec3(0.11,0.085,0.047)*shade;
	// Morning light enters from the left. At sunset cool shadows stay
	// separate from the copper highlights on the far side of the street.
	float dawn = sky.y * (1.16 - band * 0.49);
	float dusk = sky.z * (0.72 + band * 0.53);
	paint *= vec3(1.0) - vec3(0.035,0.08,0.015)*dawn - vec3(0.04,0.21,0.24)*dusk;
	paint += vec3(0.155,0.084,0.027)*dawn*l + vec3(0.23,0.073,0.009)*dusk*l;
	paint += vec3(0.038,0.026,0.072)*(dawn+dusk)*(1.0-l);
	vec3 moon = paint * vec3(0.37,0.475,0.685) + vec3(0.043,0.061,0.125) + l*vec3(0.022,0.043,0.059);
	vec3 result = mix(paint,moon,sky.x);
	if (pane) {
		return mix(result,vec3(0.075,0.119,0.254)+vec3(0.28,0.42,0.6)*l,0.62*sky.x);
	}
	// Restrict emission to façades. Autumn leaves and reflected highlights
	// on the pavement should still go blue after sundown.
	if (!path && leaf < 0.1 && grass < 0.12 && p.y < 408.0) {
		float lamp = smoothstep(0.84,0.99,c.r)*smoothstep(0.50,0.77,c.g)*(1.0-smoothstep(0.49,0.81,c.b));
		if (sheet == 1 && place == 26 && box(p,458.0,207.0,821.0,281.0)) {
			lamp = max(lamp,0.85*smoothstep(0.7,0.94,l));
		}
		result = mix(result,c*vec3(1.05,1.0,0.86),lamp*sky.x*0.94);
	}
	return result;
}

vec3 interior(vec3 c, vec2 p, bool pane) {
	bool home = sheet == 4 || sheet == 5;
	bool classroom = sheet == 6;
	float night = sky.x;
	float morning = sky.y;
	float evening = sky.z;
	float l = dot(c,vec3(0.32,0.53,0.15));
	vec3 lit;
	if (pane) {
		lit = outside(c,p,true);
	} else {
		// Keep the darkest ink intact. Mask baked sunlight on wooden floors
		// more strongly than the midtones, especially in the classroom.
		float floor_light = smoothstep(260.0,455.0,p.y)*smoothstep(0.48,0.94,l);
		float shade = night*(classroom ? 1.0 : (home ? 0.43 : 0.68));
		lit = c*(vec3(1.0)-vec3(0.37,0.29,0.105)*shade-vec3(0.11,0.075,0.025)*sky.w);
		lit += vec3(0.024,0.035,0.095)*shade;
		lit = mix(lit,vec3(0.18,0.255,0.39)+l*vec3(0.32,0.33,0.36),floor_light*night*0.55);
		lit += (vec3(0.1,0.036,0.032)*morning+vec3(0.16,0.008,-0.058)*evening)*l;
		if (classroom || home || place == 0 || place == 2 || place == 4 || place == 9) {
			vec2 q = floor(p/3.0)*3.0;
			float depth = q.y-(classroom ? 292.0 : 371.0);
			float u = classroom ? q.x-depth*1.87 : q.x-640.0-depth*sun.x*0.49;
			float reach = 1.0-smoothstep(102.0,294.0,abs(u));
			float bars = step(7.0,mod(u+250.0,67.0))*step(5.0,mod(depth,52.0));
			float pool = reach*smoothstep(0.0,45.0,depth)*(1.0-smoothstep(120.0,353.0,depth));
			lit += vec3(1.0,0.79,0.43)*pool*bars*sun.y*(0.047+0.067*(morning+evening));
		}
	}
	// World.draw_house already composites a night veil over furniture.
	// Precompensate the backdrop so that layer cannot crush the shadows.
	if (home) {
		if (!pane) lit += vec3(0.068,0.042,0.013)*sun.w*night*l;
		lit += max(lit-vec3(0.12,0.08,0.26),vec3(0.0))*sun.z;
	}
	return lit;
}

void fragment() {
	vec2 p = stage;
	vec3 c = COLOR.rgb;
	if (open_air) {
		// The original station tile includes a parked bus. Extend the
		// roadside planting and road surface between its two clear ends
		// so the scheduled coach owns this lane, even at night.
		if (place==24 && box(p,157.0,153.0,659.0,367.0)) {
			float x = 660.0+abs(mod(p.x-659.0,123.0)-61.5);
			if (p.y>267.0) {
				x = 659.0+mod(p.x-659.0,57.0);
			} else {
				if (p.y<157.0) { x=p.x; }
			}
			vec2 tile = UV + vec2((x-p.x)/pixel_scale.x*TEXTURE_PIXEL_SIZE.x,0.0);
			c = texture(TEXTURE,tile).rgb;
		}
		c = outside(c,p,false);
		if (canopy(p) && max(c.r, c.g) > c.b * 1.15) {
			vec2 cluster = floor(p/vec2(5.0,4.0));
			float wind = sin(TIME*2.1 + p.x*.022 + p.y*.018);
			float flicker = sin(TIME*3.8+dot(cluster,vec2(.76,.413)));
			c *= 1.0 + (wind*.073 + flicker*.053)*(1.0-sky.x);
		}
	} else {
		c = interior(c,p,glass(p));
	}
	// Only the retiring sprite uses this mask. It sits below the HUD. The
	// diagonal pixels on the leading edge step at the same scale as the art.
	if (reveal > 0.0) {
		vec2 cell = floor(p/6.0);
		vec2 uv = cell*6.0 / vec2(1280.0,720.0);
		float d = 0.0;
		if (dot(travel,travel) > 0.5) {
			d = 0.5 - dot(uv-vec2(0.5),travel);
		} else {
			vec2 reach = abs(uv-origin) / max(origin,vec2(1.0)-origin);
			d = (max(reach.x,reach.y)+0.41*min(reach.x,reach.y))*0.71;
		}
		float stipple = fract((cell.x*3.0+cell.y*5.0)*0.125);
		float edge = d + 0.023*stipple - reveal*1.04;
		if (edge < 0.0) { discard; }
		c = mix(c,vec3(1.0,0.776,0.452),0.53*(1.0-smoothstep(0.0,0.011,edge)));
	}
	COLOR = vec4(c,1.0);
}
"""

static func daylight(month:int, day:int, minute:float, weather:int) -> Vector4:
	# Continuous through December and January, also for alumni years.
	var length := cos(TAU * ((month - 6) + (day - 21) / 30.44) / 12.0)
	var rises := 378.0 - 61.0 * length
	var sets := 1111.0 + 100.0 * length
	var morning := smoothstep(rises - 54.0, rises + 36.0, minute)
	var evening := smoothstep(sets - 39.0, sets + 62.0, minute)
	var dawn := 1.0 - smoothstep(18.0, 166.0, absf(minute - rises - 39.0))
	var dusk := 1.0 - smoothstep(11.0, 129.0, absf(minute - sets + 25.0))
	var cloud:float = [0.0,0.52,0.76,1.0,0.46,0.39][weather]
	return Vector4(1.0 - morning + evening, dawn*(1.0-0.79*cloud), dusk*(1.0-0.79*cloud), cloud)

static func surface(day:int, date:Dictionary) -> Vector4:
	# Recreate snow from the same calendar on every entry, including after
	# skipping days or restoring a save. No weather history needs saving.
	var snow := 0.0
	if date.season == 1 or (date.month == 3 and date.num < 5):
		snow = 0.48 if date.season == 1 else 0.0
		for ago in mini(5, day + 1):
			var weather:int = date.weather if ago == 0 else Book.calendar(day-ago).weather
			if weather == 5:
				snow = maxf(snow, 1.0 - ago*0.20)
				break
	var bloom := 0.0
	if date.season == 2:
		bloom = 1.0 - smoothstep(35.0, 89.0, (date.month - 3)*30 + date.num)
	return Vector4(1.0 if date.weather == 3 else 0.66 if date.weather == 2 else 0.0,
			1.0 if date.weather == 4 else 0.0, snow, bloom)

# Apply once to newly drawn connectors only. The atlas already applies this
# grade per pixel. A single multiplier approximates the midtone moonlight.
static func outdoor_modulate(sky:=Vector4(-1,0,0,0)) -> Color:
	if sky.x<0.0:
		var date:Dictionary = Book.today
		sky = daylight(date.month,date.num,Book.hero.time,date.weather)
	var paint := Color.WHITE - Color(0.22,0.15,0.066,0.0)*sky.w
	paint += Color(0.13,0.025,0.069,0.0)*sky.y + Color(0.19,-0.11,-0.17,0.0)*sky.z
	return paint.lerp(Color(0.49,0.64,0.97),sky.x)
