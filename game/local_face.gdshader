shader_type canvas_item;
render_mode unshaded;

// Absolute sheet origin, then feature boundaries relative to it, in texels.
uniform vec2 origin;
uniform vec4 left_eye;
uniform vec4 right_eye;
uniform vec4 lips;
uniform vec4 skin : source_color;
uniform vec4 jaw : source_color;
uniform bool whiskers;
uniform int mood;
uniform vec4 eyes;     // left and right lid coverage, glint, blush
uniform vec4 gesture;  // glance x/y, speech, phase
varying vec4 tint;

void vertex() {
	tint = COLOR;
}

vec3 eyelid(vec3 src, vec3 glance, vec2 p, vec4 box, float shut, float side) {
	if (p.x < box.x || p.x > box.y || p.y < box.z || p.y > box.w) {
		return src;
	}
	float w = box.y - box.x;
	float h = box.w - box.z;
	float x = (p.x - box.x) * 2.0 / w - 1.0;
	float inner = x * side;
	float a = x*x;
	float top = box.z + h*.28*a*abs(x);
	// The light inner corner reaches farther down than the outside lashes.
	float bottom = box.w - h*(inner > 0.0 ? .065 : .17)*a*a;
	if (p.y < top-.5 || p.y > bottom+.5) {
		return src;
	}
	float center = (box.z+box.w)*.5;
	bool smile = mood == 1 || mood == 9 || mood == 11;
	float slant = mood == 5 ? 3.5 : ((mood == 2 || mood == 6) ? -2.35 : 0.0);
	float crease = center + (smile ? -1.4+3.1*a : 1.8-2.4*a);
	float edge = clamp(mix(top,crease,shut)+slant*inner,top,bottom-1.0);
	float lower = mix(bottom,edge,smoothstep(.66,.98,shut));
	if (smile) {
		lower = max(edge,lower-(1.0-a)*(mood == 1 ? 2.7 : 1.4));
	}
	float line = p.y-edge;
	if (shut > .01 && (line <= 1.25 || p.y > lower || shut >= .98)) {
		float depth = (p.y-box.z)/h;
		vec3 lid = skin.rgb*(.97+.065*depth);
		if (abs(line) < 1.14-.30*a) {
			return mix(vec3(.093,.036,.055),lid,.04);
		}
		if (abs(line) < 1.80-.36*a) {
			return lid*vec3(.69,.49,.48);
		}
		if (abs(line+3.5) < .55 && a < .57) {
			return lid*vec3(.94,.82,.8);
		}
		return lid;
	}
	if (smile && p.y > lower && line > 2.0) {
		return skin.rgb;
	}

	// Keep the original iris, lashes and highlights. Only shift the interior
	// of the open eye, so that a sideways glance cannot move a glasses rim.
	vec3 iris = src;
	if (a < .56 && p.y < bottom-1.0 && line > 1.7) {
		iris = glance;
	}
	if ((mood == 2 || mood == 6) && p.y > lower-1.35 && a < .69) {
		float glint = abs(x+.27*side+gesture.w*.16);
		vec3 tear = glint < .14 ? vec3(1.0,.99,.98) : vec3(.47,.78,.98);
		return mix(iris,tear,mood == 2 ? .92 : .48);
	}
	if (eyes.z > .01 && iris.g < .49 && a < .5) {
		vec2 delta = abs(vec2(x*w*.5+1.6,p.y-center+1.55)-gesture.xy);
		float star = max(delta.x,delta.y);
		if (mood == 11 && min(delta.x,delta.y) < .78) {
			star *= .43;
		}
		if (star <= 1.5) {
			return mix(iris,vec3(1.0,.97,.80),eyes.z);
		}
		if (mood == 3 && p.y > center+1.0) {
			return mix(iris,vec3(.98,.75,.54),.28);
		}
	}
	return iris;
}

vec3 cheeks(vec3 src, vec2 p, vec4 box, float side) {
	// Tint only warm skin pixels below the eye. Leave ink, frames and glass
	// reflections alone, even on the smallest faces.
	if (eyes.w < .01 || p.y <= box.w || src.r < skin.r*.79 || src.g < skin.g*.70 ||
			src.r-src.g < .105 || src.g-src.b < .049) {
		return src;
	}
	vec2 d = p-vec2((box.x+box.y)*.5-2.5*side,box.w+4.0);
	float falloff = 1.0-smoothstep(.37,1.0,length(d/vec2(9.0,4.2)));
	float stroke = mod(d.x+.48*d.y+22.0,4.0) < 1.35 ? 1.13 : .64;
	return mix(src,vec3(.99,.22,.25),falloff*eyes.w*stroke);
}

// Shape the visible smile around its own center. A wide toothy grin and
// a small closed smile do not share a fixed mouth width or baseline.
vec3 mouth(vec3 src, vec2 p) {
	float width = (lips.y-lips.x)*.5;
	float mid = (lips.w+lips.z)*.5;
	float x = (p.x-lips.x-width)/width;
	float curve = -2.25;
	float radius = .88;
	float gap = 1.65;
	float bias = 0.0;
	float slope = 0.0;
	float talk = gesture.z;
	bool teeth = false;
	if (mood == 1) {
		teeth = true;
		gap = 2.1;
	} else if (mood == 2) {
		curve = 2.1;
		radius = .60;
		gap = 0.0;
		bias = -.6;
	} else if (mood == 3) {
		radius = 3.55/width;
		curve = 0.0;
		gap = 2.7;
	} else if (mood == 4) {
		radius = .52;
		curve = -1.25;
		gap = 0.0;
	} else if (mood == 5) {
		curve = .96;
		radius = .74;
		gap = 1.08;
		teeth = true;
	} else if (mood == 6) {
		curve = 1.28;
		radius = .53;
		gap = .8;
		slope = .85;
	} else if (mood == 7) {
		x += .20;
		radius = .44;
		curve = .5;
		gap = 0.0;
		slope = -.9;
	} else if (mood == 8) {
		radius = .39;
		curve = 0.0;
		gap = .20+2.6*smoothstep(.78,.98,sin(gesture.w*6.283185));
	} else if (mood == 9) {
		radius = .75;
		curve = -1.5;
		gap = .50;
		slope = -1.4;
	} else if (mood == 10) {
		curve = -.60;
		radius = .66;
		gap = .42;
		bias = .75*sin(x*7.0);
		slope = 1.15;
	} else if (mood == 11) {
		curve = -1.32;
		radius = .72;
		gap = 2.52;
		teeth = true;
	}
	float u = x/radius;
	float arc = max(0.0,1.0-u*u);
	float y = mid+curve*(u*u-.33)+slope*u+bias;
	float height = (gap+talk*1.35)*sqrt(arc);
	float dy = p.y-y-talk*.35;
	vec3 ink = jaw.rgb*vec3(.40,.15,.25);
	if (abs(u) <= 1.0 && abs(dy) <= height+1.0) {
		if (abs(dy) > height-.16) {
			return ink;
		}
		if (teeth && dy < (.5-talk*.47) && abs(u) < .83) {
			return vec3(1.0,.946,.84);
		}
		if (dy >= height*.24 && abs(u) < .7) {
			return vec3(.94,.38,.38);
		}
		return vec3(.28,.069,.113);
	}
	if (abs(u) < .49 && abs(dy-height-1.7) < .50) {
		return jaw.rgb*vec3(.96,.81,.78);
	}
	if (p.y >= lips.z && p.y <= lips.w) {
		// Preserve local gradients where the source is already skin.
		return mix(src,jaw.rgb,smoothstep(.045,.22,length(src-jaw.rgb)));
	}
	return src;
}

float whisker_shift(vec2 p) {
	float u = (2.0*p.x-lips.x-lips.y)/(lips.y-lips.x);
	float v = (2.0*p.y-lips.z-lips.w)/(lips.w-lips.z);
	float wave = gesture.z*1.9;
	if (mood == 2 || mood == 5 || mood == 6) {
		wave += 3.4*u*u-1.4;
	} else if (mood == 3 || mood == 8) {
		wave += 1.8;
	} else if (mood == 7 || mood == 9 || mood == 10) {
		wave += (mood == 10 ? 2.6 : -2.6)*u;
	} else if (mood != 0) {
		wave += 1.0-3.4*u*u;
	}
	return round(wave*(1.0-u*u)*max(0.0,1.0-v*v));
}

void fragment() {
	// Face also draws text and status marks. Their font textures must pass
	// straight through. UV addresses the full source atlas, not the crop.
	highp vec2 size_px = 1.0/TEXTURE_PIXEL_SIZE;
	highp vec2 p = floor(UV*size_px)-origin;
	if (abs(size_px.x-1374.0) < .5 && abs(size_px.y-1145.0) < .5 &&
			abs(p.x) <= 32.0 && p.y >= -10.0 && p.y <= 28.0 &&
			(mood != 0 || eyes.x > .01 || gesture.z > .05)) {
		vec4 texel = texture(TEXTURE,UV);
		vec3 rgb = texel.rgb;
		bool at_lips = p.x >= lips.x && p.x <= lips.y && p.y >= lips.z-1.0 && p.y <= lips.w+2.0;
		if (at_lips && (mood != 0 || gesture.z > .05)) {
			if (whiskers || mood == 0) {
				float shift = whisker_shift(p);
				rgb = texture(TEXTURE,UV-vec2(0.0,shift)*TEXTURE_PIXEL_SIZE).rgb;
			} else {
				rgb = mouth(rgb,p);
			}
		} else if (abs(p.x) >= 5.0) {
			bool left = p.x < 0.0;
			vec4 box = left ? left_eye : right_eye;
			float side = left ? 1.0 : -1.0;
			if (p.y > box.w) {
				rgb = cheeks(rgb,p,box,side);
			} else {
				vec3 glance = rgb;
				if (gesture.x != 0.0) {
					glance = texture(TEXTURE,UV-gesture.xy*TEXTURE_PIXEL_SIZE).rgb;
				}
				rgb = eyelid(rgb,glance,p,box,left ? eyes.x : eyes.y,side);
			}
		}
		COLOR = vec4(rgb,texel.a)*tint;
	}
}
