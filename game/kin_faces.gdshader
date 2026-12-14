shader_type canvas_item;
render_mode unshaded;

#include "res://game/kin_faces_palette.gdshaderinc"

uniform int actor;
uniform int mood;
uniform vec4 near_box;
uniform vec4 near_roof;
uniform vec4 near_base;
uniform vec4 far_box;
uniform vec4 far_roof;
uniform vec4 far_base;
uniform vec4 lips_box;
uniform vec4 lips_roof;
uniform vec4 lips_base;
uniform vec4 lid_color : source_color;
uniform vec4 jaw_color : source_color;
uniform vec4 lip_color : source_color;
// Left and right lid closure, spoken vowel, light in the eyes.
uniform vec4 expression;
// Integer translation, tear phase and cheek warmth.
uniform vec4 gesture;
varying vec4 view_color;

void vertex() {
	view_color = COLOR;
	VERTEX += gesture.xy;
}

vec3 family_color(vec3 s, int who) {
	if (who < 0 || who > 2) {
		return s;
	}
	return complexion(s,who);
}

vec3 portrait_color(vec2 p, vec3 s, int who) {
	if (who < 0 || who > 2 || !warm_pixel(s)) {
		return s;
	}
	float x = p.x;
	float y = p.y;
	bool hair = false;
	bool skin = false;
	bool beard = false;
	if (who == 0) {
		hair = y < 974.0 || (y < 1054.0 && (x < 119.0 || (y < 1010.0 && x < 169.0) || x > 218.0));
		float collar = max(0.0,y-1140.0);
		skin = within(p,vec4(75.0,965.0,238.0,1135.0)) ||
			within(p,vec4(102.0+collar*0.72,1112.0,210.0-collar*0.37,1196.0));
		beard = skin && y > 1060.0 && y < 1131.0 && x > 110.0 && s.r < 0.85 && s.g > 0.30;
	} else if (who == 1) {
		if (length(p-vec2(432.0,1114.0)) < 7.6) {
			return s;
		}
		bool ear = within(p,vec4(400.0,1078.0,440.0,1116.0));
		hair = y < 980.0 || (y < 1159.0 && !ear && (x < 442.0 || x > 550.0 ||
			(x < 479.0 && y < 1029.0)));
		skin = ear || within(p,vec4(439.0,974.0,559.0,1138.0)) || within(p,vec4(428.0,1136.0,532.0,1225.0));
	} else {
		bool bow = y < 1068.0 && (x < 706.0 || x > 855.0) && s.r > 0.70 && s.g - s.b > 0.15;
		if (bow) {
			return s;
		}
		bool ear = within(p,vec4(722.0,1097.0,754.0,1134.0));
		hair = y < 1010.0 || (y < 1183.0 && !ear && (x < 752.0 || x > 866.0 ||
			(y < 1043.0 && s.r < 0.75))) || (x < 700.0 && y < 1213.0);
		float neckline = 777.0+max(0.0,y-1184.0)*1.17;
		skin = ear || within(p,vec4(750.0,1010.0,874.0,1153.0)) || within(p,vec4(neckline,1144.0,841.0,1203.0));
	}
	if (hair && s.r < 0.89) {
		return locks(s,who);
	}
	if (beard) {
		return mix(complexion(s,who),locks(s*0.82,who),0.48);
	}
	// Deep ink, iris, lip colour and ribbon highlights retain their own hues.
	if (skin && s.r > 0.52 && s.g > 0.36*s.r && s.g - s.b > 0.046 && s.g - s.b < 0.31 && s.b > 0.158) {
		return complexion(s,who);
	}
	return s;
}

float contour(vec4 knots, float u) {
	float x = clamp(u*3.0,0.0,3.0);
	return x < 1.0 ? mix(knots.x,knots.y,x) : (x < 2.0 ? mix(knots.y,knots.z,x-1.0) : mix(knots.z,knots.w,x-2.0));
}

vec3 eyelid(vec3 src, vec2 p, vec4 bounds, vec4 roof, vec4 base, float closure, float side) {
	if (p.x < bounds.x || p.x > bounds.y || abs(p.y-bounds.w) > 24.0) {
		return src;
	}
	float u = (p.x - bounds.x) / (bounds.y - bounds.x);
	float top = contour(roof,u);
	float bottom = contour(base,u);
	if (p.y < top || p.y > bottom) {
		return src;
	}
	float arch = 4.0*u*(1.0-u);
	float inner = (u-0.5)*side;
	float crease = mix(base.x,base.w,u) - 3.0;
	crease += arch * ((mood == 1 || mood == 9 || mood == 11) ? -4.0 : 1.7);
	if (mood == 5) {
		crease += inner*7.0;
	} else if (mood == 2 || mood == 6) {
		crease -= inner*5.0;
	}
	crease = clamp(crease, top+1.0, max(top+1.0,bottom-1.0));
	float edge = mix(top,crease,closure);
	if (mood == 5) {
		edge += inner*4.0*(1.0-closure);
	}
	if (closure > 0.025 && (p.y <= edge+2.0 || closure > 0.83)) {
		vec3 tone = family_color(lid_color.rgb, actor-12);
		float height = (p.y-top)/max(1.0,bottom-top);
		vec3 skin = tone * (0.90 + 0.095*height);
		float line = abs(p.y-edge);
		if (line < 1.05 + arch*0.88) {
			return mix(vec3(0.095,0.032,0.058),skin,0.058);
		}
		if (line < 2.9) {
			return skin*vec3(0.81,0.66,0.62);
		}
		if (arch > 0.47 && abs(p.y-edge+5.5) < 0.74) {
			return skin*vec3(0.93,0.82,0.75);
		}
		return skin;
	}
	// Keep the original pupil. Catchlights only reach dark iris pixels.
	vec2 delta = abs(p-bounds.zw);
	if (closure < 0.22 && max(delta.x,delta.y) < 2.1 && value_of(src) < 0.53) {
		return mix(src,vec3(1.0,0.95,0.78),expression.w);
	}
	return src;
}

vec3 cheeks(vec3 src, vec2 p) {
	vec2 d = (p-vec2(near_box.z-6.0, near_base.y+10.0))/vec2(17.0,8.0);
	vec2 e = (p-vec2(far_box.z-2.0, far_base.y+8.0))/vec2(10.0,6.0);
	float radius = min(dot(d,d),dot(e,e));
	if (gesture.w > 0.0 && radius < 1.0 && value_of(src) > 0.18) {
		float amount = (1.0-smoothstep(0.29,1.0,radius))*gesture.w;
		if (mod(p.x+floor(p.y*0.48),6.0)<1.8) {
			amount *= 1.31;
		}
		return mix(src,vec3(0.92,0.21,0.20),amount);
	}
	if (mood == 2 || mood == 10) {
		vec2 drop = vec2(near_box.x+7.0,near_base.y+2.0+gesture.z*20.0);
		if (mood == 10) {
			drop = vec2(near_box.x-7.0,near_roof.x-17.0+gesture.z*11.0);
		}
		vec2 off = p-drop;
		float width = abs(off.y)<3.5 ? 3.4 : 1.7;
		if (abs(off.x)<width && off.y>-6.0 && off.y<4.5) {
			vec3 water = (off.x < -0.7 && off.y < 1.5) ? vec3(1.0) : vec3(0.40,0.76,0.92);
			return mix(src,water,0.81*(1.0-smoothstep(0.70,1.0,gesture.z)));
		}
	}
	return src;
}

vec3 mouth(vec3 src, vec2 p) {
	float u = (p.x-lips_box.x)/(lips_box.y-lips_box.x);
	if (u<0.0 || u>1.0 || abs(p.y-lips_box.z)>24.0) {
		return src;
	}
	float x = 2.0*u-1.0;
	float y = p.y-lips_box.z-lips_box.w*(u-0.5);
	float speech = expression.z;
	bool smile = mood == 0 || mood == 1 || mood == 4 || mood == 9 || mood == 11;
	bool wide = actor == 4 || actor == 6 || actor == 8 || actor == 9 || actor == 10 || actor == 14;
	vec3 shade = lip_color.rgb;
	vec3 ink = shade*vec3(0.50,0.38,0.50);
	// Preserve the original smile and teeth. Animate only the inner lip
	// during speech, keeping a painted moustache intact.
	if (smile) {
		if (wide) {
			if (abs(x)<0.72 && y>1.0 && y<1.0+speech*4.0*(1.0-x*x) && src.g<0.69) {
				return mix(src,ink,0.66);
			}
		} else if (speech > 0.09) {
			float depth = speech*4.6*(1.0-x*x*1.6);
			float lip = 2.3-3.5*x*x;
			if (depth>0.0 && y>lip-0.8 && y<lip+depth) {
				return y>lip+depth*0.68 ? shade : ink;
			}
		}
		return src;
	}
	float roof = contour(lips_roof,u);
	float base = contour(lips_base,u);
	float bow = 1.0-x*x;
	float curve = mood == 2 ? -4.2 : (mood == 6 ? -2.7 : -1.25);
	float size = mood == 3 ? 0.46 : (mood == 8 ? 0.54 : (mood == 7 ? 0.58 : 0.79));
	float aperture = (mood == 3 ? 6.3 : (mood == 8 ? 4.5 : 0.0)) + speech*2.8;
	float centre = curve*bow + 1.6;
	if (mood == 6 || mood == 10) {
		centre += sin(8.0*x)*1.2;
	}
	if (mood == 7) {
		centre += 2.4*x;
	}
	float radius = abs(x)/size;
	float height = 1.65+aperture*max(0.0,1.0-radius*radius);
	float offset = y-centre;
	if (radius <= 1.0 && abs(offset)<height) {
		if (offset>height-2.8 && height>4.0) {
			return shade*1.17;
		}
		return ink;
	}
	if (radius<0.76 && offset>=height && offset<height+1.7) {
		return shade;
	}
	if (p.y>=roof && p.y<=base) {
		vec3 skin = family_color(jaw_color.rgb,actor-12);
		// Follow the local shadow under the chin instead of a flat cover.
		float light = 0.98+0.032*x-0.035*clamp(y/14.0,-1.0,1.0);
		if (actor == 3 || actor == 6 || actor == 10) {
			light -= 0.22 * pow(abs(x),3.0);
		}
		return skin*light;
	}
	return src;
}

void fragment() {
	vec4 src = texture(TEXTURE,UV);
	vec2 p = floor(UV / TEXTURE_PIXEL_SIZE);
	vec3 rgb = portrait_color(p,src.rgb,actor-12);
	rgb = cheeks(rgb,p);
	rgb = eyelid(rgb,p,near_box,near_roof,near_base,expression.x,1.0);
	rgb = eyelid(rgb,p,far_box,far_roof,far_base,expression.y,-1.0);
	rgb = mouth(rgb,p);
	COLOR = vec4(rgb,src.a) * view_color;
}
