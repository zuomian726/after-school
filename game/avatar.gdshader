shader_type canvas_item;
render_mode unshaded;

uniform vec4 tint_hair : source_color;
uniform vec4 tint_skin : source_color;
uniform vec4 tint_coat : source_color;
uniform vec4 tint_iris : source_color;
uniform int brows = 0;
uniform int mouth = 0;
uniform bool is_long;
uniform int cut = 2;
uniform sampler2D salon : source_color, filter_nearest, repeat_disable;
uniform int style_id = 0;
uniform vec3 axes;
uniform vec4 front_eyes = vec4(-24.0,112.0,24.0,112.0);
uniform vec2 right_eye = vec2(38.0,100.0);
uniform bool cap = false;
uniform int garment = 0;
uniform vec4 lining : source_color;
uniform vec4 bottom : source_color;
uniform vec4 thread_color : source_color;
uniform int shoes = 0;
varying float shut;
varying float pass_id;

void vertex() {
	// Only the fourth cell carries this vertex colour. A portrait on an
	// enrollment button has the ordinary white modulate and stays open.
	shut = COLOR.r - COLOR.g;
	pass_id = COLOR.r - COLOR.b;
}

// Follow the jacket's painted folds. Only the teal fabric is patterned,
// so neck, loose hair, white piping and hands stay in front of the trim.
vec3 varsity(vec3 fabric, vec2 p, bool profile, float light) {
	vec3 cream = vec3(1.0, 0.95, 0.78) * min(1.0, 0.22 + 2.4 * light);
	float across = profile ? 58.0 - abs(p.x) * 0.4 : abs(p.x);
	if (cut == 0) {
		float seam = p.y + floor(across * 0.43) - 212.0;
		if (seam < 0.0) { fabric *= 0.80; }
		if (seam >= 0.0 && seam < 6.0) { fabric = mix(fabric, cream, 0.88); }
		if (seam >= 9.0 && seam < 12.0) { fabric = mix(fabric, cream, 0.62); }
	} else if (cut == 1) {
		float shoulder = profile ? 1.0 : across - 39.0 - floor((p.y - 168.0) * 0.24);
		if (shoulder > 0.0 && p.y < 239.0) {
			fabric = mix(fabric, cream, 0.32);
			if (p.y > 207.0 && p.y < 229.0) { fabric *= 0.52; }
			if (p.y > 214.0 && p.y < 221.0) { fabric = cream; }
		}
	}
	return fabric;
}

// Salon columns are different hairstyles, not walk frames. Sample just the
// head and hanging locks, in the original jacket's coordinate system.
vec4 dressed_head(vec4 body, vec2 p, int row) {
	float axis = row == 0 ? axes.x : (row == 1 ? axes.y : axes.z);
	vec2 uv = (p + vec2(axis,512.0*float(row))) / vec2(1024.0,1536.0);
	vec4 art = texture(salon,uv);
	if (p.y < (row == 0 ? 160.0 : (row == 1 ? 148.0 : 151.0))) {
		return art;
	}
	if (!is_long) { return body; }
	// Preserve both standing and swinging arms underneath the hair. Exclude
	// the neck, white shirt and blue-green sleeve shadows from the overlay.
	bool trailing = row == 1 || (row == 0 ? abs(p.x) > 23.0 : p.x < -9.0);
	if (row == 2 && style_id == 2 && p.x < 15.0 && p.y < 161.0) {
		trailing = true;
	}
	bool lock = art.r > art.g*1.18 && art.r > art.b*1.04 && art.r > 0.05;
	if (trailing && art.a > 0.25 && lock) {
		return art;
	}
	return body;
}

vec3 hair_dye(vec3 src, float light) {
	// Keep drawn contour ink, broad chestnut midtones and the thin glints.
	vec3 shade = mix(vec3(0.075,0.025,0.055),tint_hair.rgb*0.45,0.48);
	vec3 mid = mix(shade,tint_hair.rgb,clamp((light-0.11)*4.05,0.0,1.0));
	vec3 sheen = mix(tint_hair.rgb,vec3(1.0,0.84,0.64),0.73);
	vec3 dyed = mix(mid,sheen,clamp((light-0.36)*2.45,0.0,1.0));
	return mix(src,dyed,0.94*smoothstep(0.06,0.21,light));
}

// Work in the original painted atlas, before any dye is applied. Hair
// glints and cheek shadows share source colours. Locate the parting, ears,
// neck and fists first, then map the warm pigment within those regions.
bool face_area(vec2 p, int row, vec3 src) {
	float x=p.x;
	float y=p.y;
	float ax=abs(x);
	if (row==1) {
		// Rear ears peek out below the sideburns. Even a bright highlight
		// on the crown or ponytail must not pick up the skin swatch.
		return (!is_long || style_id==2) && style_id!=3 && ax>44.0 && ax<69.0 && y>100.0 && y<135.0 && src.r>0.50;
	}
	if (row==0) {
		if (y>161.0) { return ax<16.5 && y<185.0; }
		if (y>137.0) { return ax < 46.0-(y-137.0)*0.92; }
		if (ax>45.0) {
			return ax<67.0 && y>103.0 && y<138.0 && src.r>0.50;
		}
		float hairline = 96.0;
		if (style_id==3) {
			hairline = is_long ? 97.0 : 95.0;
		} else if (style_id==2) {
			hairline = (is_long ? 70.0 : 65.0)+max(0.0,ax-19.0)*1.42;
			if (is_long && x<0.0) { hairline+=max(0.0,-x-7.0)*1.12; }
		} else {
			float split = style_id==1 && !is_long ? 6.0 : 0.0;
			float edge = 63.0 + max(0.0,split+7.0-x)*2.94 + max(0.0,x-31.0)*1.85;
			hairline = min(98.0,edge);
		}
		// The outer curls cross both temples, but not the cheeks.
		if (ax>38.0 && y<119.0 && src.r<0.58) { return false; }
		if (style_id==3) { return y>=hairline-3.0; }
		return y>=hairline-4.0 && (y>99.0 || src.r>0.50);
	}
	// Profile. The near ear is visible even with the long ponytail. Its
	// trailing strand crosses the outer edge of the cheek and the collar.
	if (y>149.0) { return x> -12.0 && x<20.0 && y<163.0 && src.r>0.34; }
	if (y>135.0 && x>0.0 && x<54.0) { return true; }
	if (x< -29.0 || x>67.0) { return false; }
	if (x<11.0) {
		if (y>113.0 && x> -10.0 && src.r>0.55) { return true; }
		return y>95.0 && y<131.0 && x<0.0 && src.r>0.39;
	}
	float hairline = style_id==3 ? 85.0 : clamp(120.0-x*1.43,49.0,98.0);
	if (x<18.0 && y<112.0 && src.r<0.59) { return false; }
	return y>=hairline-5.0 && (y>=93.0 || src.r>0.47);
}

// A dark root bordering the face is contour ink. It must never become a
// bright speck, even with silver hair. Keep the painted eyebrow and lash.
bool contour(vec2 p,int row) {
	if (row==0) {
		return (abs(p.x)<46.0 && p.y>64.0 && p.y<166.0) ||
			(abs(p.x)<69.0 && p.y>104.0 && p.y<139.0);
	}
	if (row==1) { return abs(p.x)>43.0 && abs(p.x)<71.0 && p.y>97.0 && p.y<140.0; }
	return (p.x> -28.0 && p.y>95.0 && p.y<161.0) ||
		(p.x>16.0 && p.y>52.0 && p.y<124.0);
}

// Resolve only ambiguous edges against nearby warm midtones on the same
// original sheet. A position-only test can cut rectangles out of long hair.
bool flesh(vec4 c) {
	return c.a>0.7 && c.r>0.865 && c.r-c.g>0.105 && c.r-c.b>0.185 && c.g-c.b>0.061;
}

vec3 skin_dye(vec3 src, float light) {
	// The swatch is the midtone of the cheek, not a translucent overlay.
	// Preserve the source's relief, warm blush and tiny specular glints.
	vec3 base=tint_skin.rgb;
	float shade=clamp(light/0.803,0.0,1.09);
	vec3 result=base*shade;
	result+=vec3(0.115,0.086,0.062)*(shade-1.0)*smoothstep(0.24,0.65,light);
	float blush=clamp(src.r-src.g-0.235*shade,0.0,0.31);
	result+=vec3(0.37,-0.105,-0.038)*blush;
	result+=vec3(0.16,0.115,0.085)*smoothstep(0.807,0.943,light);
	// Roll off highlights per channel. Otherwise the two lightest swatches
	// both clip to red=1 on the lit sides of the cheeks and fingers.
	vec3 ceiling=base+(vec3(1.0)-base)*(0.04+0.46*smoothstep(0.825,0.965,light));
	return clamp(result,vec3(0.0),ceiling);
}

// Closed lids use the same warm skin ramp as the cheeks. An asymmetric
// lash and a short lit crease replace the iris before the glasses are drawn.
vec3 eyelid(vec2 eye, bool profile) {
	float span = profile ? 10.0 : 13.5;
	float edge = abs(eye.x)/span;
	float arc = 4.0-floor(edge*edge*5.0);
	float d = eye.y-arc;
	vec3 skin = skin_dye(vec3(0.989,0.757,0.598),0.805);
	vec3 ink = vec3(0.175,0.063,0.076);
	if (edge < 1.0 && d >= -2.0 && d < 1.8) { return ink; }
	if (edge < 0.90 && d >= -4.0 && d < -2.0) { return mix(skin,ink,0.32); }
	if (edge < 0.74 && d > 1.8 && d < 3.4) { return skin*1.06; }
	float shadow = 0.08*smoothstep(4.0,14.0,-eye.y)+0.04*smoothstep(6.0,14.0,eye.y);
	return skin*(1.0-shadow);
}

#include "res://game/wardrobe.gdshaderinc"

// The original long trench is still available from the basic rack.
vec3 trench(vec3 src, vec2 q, int row, float light, bool teal) {
	float x=abs(q.x);
	float y=q.y;
	bool front=row==0;
	bool bib=front && x<6.0+(y-92.0)*0.059 && y>91.0 && y<140.0;
	if (!teal && !bib) { return src; }
	float value=bib ? 0.38 : light;
	float shade=clamp(0.19+value*1.94,0.28,1.28);
	vec3 cloth=mix(tint_coat.rgb,vec3(0.86,0.60,0.31),0.42)*shade;
	if (y>123.0 && y<131.0) { cloth*=0.52; }
	if (front && x<2.0) { cloth*=0.64; }
	if (!front && y<108.0-floor(x*0.13)) { cloth*=1.19; }
	return cloth;
}

// Paint the shoes on the same stride cells as the legs. The side view is
// subsequently rotated at the ankle by WalkArt, including its outsole.
vec3 footwear(vec3 src, vec2 q, int row, int pose, float l) {
	bool side = row == 2;
	float x = q.x;
	float floor_y = row == 0 ? 246.0 : (side ? 246.0 : 242.0);
	if (pose!=0 && !side) {
		bool raised = (x<0.0)==(pose==1);
		floor_y -= raised ? 17.0 : -2.0;
	}
	float h = floor_y-q.y;
	float across = side ? x+6.0 : abs(x)-13.0;
	// The two painted cycling strides have an upturned toe and lifted
	// trailing heel. Work in each shoe's frame, not the standing ankle.
	if (side && pose!=0) {
		across = x-(x>0.0 ? (pose==1 ? 28.0 : 26.0) : -45.0);
		h -= x>0.0 ? 0.47*across : max(0.0,-across*0.65);
	} else if (row==1 && pose!=0 && ((x<0.0)!=(pose==1))) {
		h -= 7.0;
	}
	bool upper = l>0.36 && h<31.0;
	float shaft = shoes==3 ? 34.0 : (shoes==1 ? 28.0 : 20.0);
	if (h>shaft || (!upper && (h<14.0 || l<0.125)) || l<0.10) { return src; }
	float value = upper ? clamp(l*1.20,0.45,1.08) : clamp(0.31+l*1.9,0.42,1.0);
	vec3 white = vec3(1.0,0.96,0.855)*value;
	vec3 dye = shoes==1 ? vec3(0.86,0.142,0.203) : (shoes==2 ? vec3(0.126,0.42,0.84) : vec3(0.63,0.314,0.152));
	if (shoes==3) {
		if (h<5.0 || abs(h-29.0)<2.4 || h>32.0) { return vec3(0.235,0.124,0.133)*value; }
		if (abs(h-23.0)<2.0 && abs(across-5.0)<3.0) { return vec3(1.0,0.72,0.27); }
		if (h>21.0 && h<26.0) { dye*=0.65; }
	} else {
		if (h<5.0) { return white; }
		if (h<7.0) { return dye*0.54; }
		if (shoes==1 && ((row==0 && h<12.0) || (side && across>20.0) || abs(h-25.0)<1.5)) { return white; }
		if (shoes==2 && (abs(h-11.0-0.29*across)<2.4 || h>17.0)) { return white; }
		if (side && shoes==1 && abs(across)<3.5 && abs(h-16.0)<3.5) { return white; }
		if (row==0 && abs(across)<5.0 && h>13.0 && mod(h,5.0)<2.0) { return white; }
	}
	return dye*value;
}

void fragment() {
	// The profile ponytail starts at y=1022, just above the nominal boundary.
	vec2 raw = UV / TEXTURE_PIXEL_SIZE;
	int row = raw.y < 508.0 ? 0 : (raw.y < 1015.0 ? 1 : 2);
	bool profile = row == 2;
	vec3 centers = row == 0 ? vec3(181.0,510.0,838.0) :
		(profile ? vec3(180.0,503.0,834.0) : vec3(180.0,505.0,834.0));
	float axis = raw.x < 340.0 ? centers.x : (raw.x < 680.0 ? centers.y : centers.z);
	vec2 p = raw-vec2(axis,float(row)*512.0);
	vec4 pixel = texture(TEXTURE,UV);
	if (style_id != 0 && p.y < 270.0) {
		pixel = dressed_head(pixel,p,row);
	}
	vec2 q = floor(p*0.5 + vec2(0.0,profile ? 5.0 : (row==0 ? 1.0 : 0.0)));
	bool coat_tail=false;
	int design=(garment-7)/10;
	if (garment<7) {
		design=garment==1 ? 8 : (garment==2 ? 19 : (garment==3 ? 2 : (garment==4 ? 13 : 15)));
	}
	// Stockings have their own calf and ankle contour. Only the standing
	// cells feed the animated rig. Don't resize the shoe or sample the
	// neighbouring leg in the walking cells.
	bool tights=hem>0.0;
	if (tights && q.y>164.0 && q.y<224.0 && raw.x<340.0) {
		float axis_x=profile ? -7.0 : (q.x>=0.0 ? 12.0 : -12.0);
		float local=q.x-axis_x;
		float amount=0.32+smoothstep(192.0,218.0,q.y)*0.29;
		float leg=local*(1.0+amount);
		if (abs(leg)>(profile ? 15.0 : 11.5)) {
			pixel=vec4(0.0);
		} else {
			pixel=texture(TEXTURE,UV+vec2((leg-local)*2.0,0.0)*TEXTURE_PIXEL_SIZE);
		}
	}
	if (pass_id>0.5 && q.y>=148.0 && q.y<169.0) {
		// Keep the hand, never the leg pixels behind it.
		if (q.y>=165.0 || pixel.b>pixel.r*1.13 || q.x< -20.0 || q.x>1.0) { discard; }
	}
	if (pass_id< -0.5 && hem>0.0) {
		vec4 skirt_only=fall(q,row,design);
		if (skirt_only.a==0.0) { discard; }
		pixel=skirt_only;
		coat_tail=true;
	} else if (pass_id<0.5 && hem>0.0 && q.y>=127.0 && q.y<hem) {
		vec4 drape=fall(q,row,design);
		bool sleeve=profile ? (q.x>=-21.0 && q.x<4.0) : abs(q.x+0.5)>22.0;
		bool hand=pixel.a>0.25 && sleeve && q.y<165.0 && (q.y<147.0 || pixel.r>pixel.b*1.08 || (q.y<162.0 && pixel.r>=pixel.g*0.99 && (profile || abs(q.x)>24.0)));
		if (drape.a>0.0 && !hand) {
			pixel=drape;
			coat_tail=true;
		}
	}
	if ((garment>=7 || garment==1 || garment==3) && !tights && raw.x<340.0 && q.y>=147.0 && q.y<224.0) {
		bool loose=design!=11 && design!=15 && design!=19;
		bool hand=pass_id>=0.0 && q.y<165.0 && (profile ? q.x<4.0 && q.x>=-21.0 : abs(q.x+0.5)>22.0)
			&& (pass_id>0.0 || q.y<149.0 || (pixel.a>0.25 && pixel.r>pixel.b*0.94));
		if (loose && !hand) {
			if (!profile && abs(q.x+0.5)<1.0 && q.y>176.0 && q.y<219.0) { discard; }
			vec4 denims=loose_fit(q,row,design);
			if (denims.a>0.0) {
				pixel=denims;
				coat_tail=true;
			}
		}
	}
	if (garment==6 && q.y>=142.0 && q.y<(profile ? 162.0 : 173.0)) {
		float edge = (profile ? 18.0 : 23.0) + floor((q.y-141.0)*0.18);
		float d = abs(q.x+(profile ? 5.0 : 0.0));
		float slit = row==0 ? max(0.0,(q.y-144.0)*0.34) : max(0.0,(q.y-159.0)*0.25);
		bool hand = pixel.a>0.2 && pixel.r>pixel.b*1.22 && q.y<163.0;
		if (d<edge && d>=slit && !hand && !(profile && q.x>=-20.0 && q.x<3.0)) {
			vec3 tail = mix(tint_coat.rgb,vec3(0.86,0.60,0.31),0.42);
			float fold = d>edge-2.0 || d<slit+2.0 || q.y>(profile ? 159.0 : 170.0) ? 0.39 : (d>edge-6.0 ? 0.63 : 0.93);
			if (abs(d-15.0)<1.3 && fold>0.5) { fold*=0.76; }
			pixel=vec4(tail*fold,1.0);
			coat_tail=true;
		}
	}
	if (pixel.a < 0.25) { discard; }
	// Tuck flyaways under the crown. Leave the length of the ponytail free
	// behind the side panel, clear of the brim.
	if (cap && p.y < 43.0 && !(style_id == 2 && profile && p.x < -53.0)) {
		discard;
	}
	vec3 source = pixel.rgb;
	float bright = dot(source,vec3(0.33,0.52,0.15));
	vec2 eye = p - (profile ? right_eye : (p.x < 0.0 ? front_eyes.xy : front_eyes.zw));
	vec2 lid = abs(eye);
	bool on_eye = row != 1 && lid.x < (profile ? 12.8 : 17.0) && lid.y < 13.8;
	bool iris = on_eye && length(eye) < (profile ? 10.5 : 12.5) &&
		source.r > source.g*1.14 && source.r < 0.84 && source.g<0.43;
	// The two ribbons differ in colour and the short pony sits off-centre.
	vec2 knot = row == 0 ? vec2(28.0,36.0) : (profile ? vec2(-48.0,43.0) : vec2(0.0,51.0));
	bool ribbon = is_long ? (source.b > source.g*1.4) :
		(length(p-knot)<18.0 && source.r > source.g*2.55 && source.b > source.g*0.63);
	bool tie = style_id == 2 && ribbon && source.r > 0.29 && p.y < 70.0;
	if (shut > 0.8 && on_eye && lid.x+lid.y < (profile ? 22.5 : 26.5)) {
		pixel.rgb = eyelid(eye,profile);
	} else if (!coat_tail && source.g > source.r * 1.38 && source.g > source.b * 0.82 && p.y > 143.0 && p.y < 304.0) {
		vec3 fabric = mix(tint_coat.rgb*(0.25+bright*1.85),vec3(1.0),max(0.0,bright-0.48));
		pixel.rgb = varsity(fabric,p,profile,bright);
	} else if (iris) {
		pixel.rgb = tint_iris.rgb*(0.12+bright*2.0);
	} else if (!coat_tail && !tie && source.r-source.b > 0.052 && source.r > source.g && bright > 0.08) {
		bool hand = p.y>=249.0 && p.y<340.0 && (profile || abs(p.x)>35.0);
		bool skin = hand || face_area(p,row,source);
		bool edge_skin=false;
		bool upper_lock=style_id==3 && (row==0 ? p.y<92.0 : profile && p.y<78.0);
		if (!hand && !upper_lock && contour(p,row) && source.r<0.87 && !(row==1 && is_long && style_id!=2)) {
			// Keep built-in TEXTURE and the salon uniform at their own
			// lookup sites. The headless compiler cannot forward samplers.
			vec2 dx=vec2(4.0/1024.0,0.0);
			vec2 dy=vec2(0.0,4.0/1536.0);
			if (style_id==0) {
				edge_skin=flesh(texture(TEXTURE,UV+dx)) || flesh(texture(TEXTURE,UV-dx)) ||
					flesh(texture(TEXTURE,UV+dy)) || flesh(texture(TEXTURE,UV-dy));
			} else {
				float center=row==0 ? axes.x : (profile ? axes.z : axes.y);
				vec2 u=(p+vec2(center,512.0*float(row)))/vec2(1024.0,1536.0);
				edge_skin=flesh(texture(salon,u+dx)) || flesh(texture(salon,u-dx)) ||
					flesh(texture(salon,u+dy)) || flesh(texture(salon,u-dy));
			}
			// Dark curls are not ears. Retain solid cheek and neck shadows.
			if (row==1 || (row==0 && (abs(p.x)>38.0 || p.y<98.0)) ||
				(profile && (p.x<9.0 || p.y<92.0))) {
				if (!skin && (p.y<93.0 || row==1)) { edge_skin=false; }
				skin=edge_skin && source.r>0.34;
			}
		}
		bool pigment = source.r-source.g>0.048 && source.r-source.b>0.085;
		if (skin && pigment) {
			// Protect deep contour ink, eyelash edges and the dark nostril.
			float coverage=smoothstep(0.18,0.40,source.r);
			pixel.rgb=mix(source,skin_dye(source,bright),coverage);
		} else if (!skin && p.y<249.0) {
			float edge = edge_skin ? smoothstep(0.20,0.46,bright) : 1.0;
			pixel.rgb=mix(source,hair_dye(source,bright),edge);
		}
	}
	if (garment>=7 && !coat_tail && q.y>=141.0 && q.y<227.0 && source.b>source.r*1.21 && source.b>source.g*1.13 && bright>0.08) {
		pixel.rgb=legwear(q,bright,design);
	}
	if (!coat_tail && garment!=0 && garment!=6 && q.y>=79.0 && q.y<149.0) {
		pixel.rgb=outerwear(pixel.rgb,source,q,row,bright,design);
	} else if (!coat_tail && garment==6 && q.y>=80.0 && q.y<143.0) {
		bool teal = source.g>source.r*1.28 && source.g>source.b*0.81;
		pixel.rgb = trench(pixel.rgb,q,row,bright,teal);
	}
	if (!coat_tail && shoes!=0 && q.y>185.0) {
		int pose = raw.x<340.0 ? 0 : (raw.x<680.0 ? 1 : 2);
		pixel.rgb = footwear(pixel.rgb,q,row,pose,bright);
	}
	if (brows>0 && row!=1 && lid.x<15.0 && eye.y< -15.0 && eye.y> -34.0) {
		float u=profile ? eye.x : sign(p.x)*eye.x;
		float arch=brows==1 ? 0.0 : (brows==2 ? -floor(u*0.32) : floor(u*u*0.038)-3.0);
		float dist=abs(eye.y+24.0-arch);
		if (dist<(brows==2 ? 4.0 : 2.5) && lid.x<13.0) {
			pixel.rgb=mix(vec3(0.12,0.045,0.08),tint_hair.rgb,0.35);
		} else if (source.r<0.48 && face_area(p,row,source) && p.y>79.0) {
			pixel.rgb=tint_skin.rgb*0.92;
		}
	}
	if (mouth>0 && row!=1) {
		vec2 lip=p-(profile ? vec2(44.0,124.0) : vec2(0.0,140.0));
		float w=profile ? 7.0 : 13.0;
		float u=abs(lip.x)/w;
		float v=lip.y;
		if (u<1.23 && abs(v)<6.0 && source.r>0.43) {
			vec3 ink=vec3(0.45,0.12,0.15);
			pixel.rgb=mix(pixel.rgb,tint_skin.rgb,0.87);
			if (mouth==1 && u<0.69 && abs(v)<1.8) { pixel.rgb=ink; }
			if (mouth==2 && u<1.0 && v> -4.0 && v<6.0-9.0*u*u) {
				pixel.rgb=(v> -2.0 && v<1.0 && u<0.79) ? vec3(1.0,0.97,0.88) : ink;
			}
			if (mouth==3 && length(lip)<5.0) { pixel.rgb=v>1.0 ? vec3(0.94,0.39,0.41) : ink; }
		}
	}
	COLOR=pixel;
}
