// The inner blouse, outer body and sleeves are dyed separately. The painted
// source supplies the outline, underarm shadows and elbow folds. Neckwear,
// lapels and fasteners are laid on top by GarmentArt at the same scale.
uniform float hem = 0.0;

vec3 tartan(vec3 c, vec2 uv, vec3 trim, float strength) {
	vec2 t = mod(uv, 16.0);
	if (t.x < 5.0) { c *= 0.72; }
	if (t.y < 5.0) { c *= 0.72; }
	if (t.x == 8.0 || t.y == 8.0) { c = mix(c, trim, strength); }
	return c;
}

vec3 jersey(vec3 body, vec2 q, int row, int d, bool arm) {
	vec3 base=tint_coat.rgb;
	vec3 ivory=lining.rgb;
	vec3 trim=thread_color.rgb;
	bool front=row==0;
	bool back=row==1;
	bool side=row==2;
	float x=abs(q.x+0.5);
	float y=q.y;
	float offset=floor(x*0.12);
	float band=y+offset;
	float v=y+floor(x*1.22);
	float waist=y+floor(x*x*0.006);
	vec3 c=base;
	if (d==0 || d==11 || d==19) {
		// Fine-gauge cardigan, contrast V-neck, or fitted waistcoat.
		float neckline=d==0 ? 113.0 : (d==11 ? 106.0 : 119.0);
		if (front && !arm && v<neckline) {
			c=v<neckline-3.0 ? ivory : base*0.58;
		} else if (!arm && d!=19) {
			if (front && d==0 && x<2.0) { c*=0.66; }
			if (waist>132.0) { c*=mod(q.x,3.0)<1.0 ? 0.67 : 0.84; }
		}
		if (d==11 && !arm && waist>=140.0) { c=ivory; }
		if (d==19 && arm) { c=ivory; }
	} else if (d==1 || d==4) {
		// A high waist makes the cropped zip sit above the waistband.
		if (!arm && waist>=128.0) {
			c=bottom.rgb;
			if (waist<131.0) { c=base*0.58; }
			else if (waist<136.0) { c=vec3(0.18,0.15,0.19); }
			else if (waist<138.0 || (front && x<1.6)) { c*=0.55; }
		} else if (d==1) {
			float piping=arm ? (side ? abs(q.x+8.0) : abs(x-32.0)) : abs(band-108.0);
			if ((arm && piping<2.0) || (!arm && (piping<2.0 || piping==4.0)) || (front && x<1.4)) { c=ivory; }
			if (arm && y>135.0) { c=base; }
		} else {
			if (arm && y>124.0) { c=abs(y-133.0)<1.5 ? trim*0.63 : base*0.7; }
			if (front && v<112.0) { c=ivory; }
			if (!arm && abs(band-110.0)<1.0) { c*=0.64; }
		}
	} else if (d==6) {
		// Dungarees: the yoke widens toward the hip, the straps meet
		// on the back. The shirt shows on both sides under the arm.
		float strap=back ? abs(x-max(0.0,13.0-(y-88.0)*0.69)) : abs(x-13.0);
		float inset=y<116.0 ? 16.0 : 16.0+floor((y-116.0)*0.55);
		c=ivory;
		if (d==6 && mod(band,12.0)<2.0) { c=mix(c,trim,0.66); }
		if (!arm && (y>=129.0 || (!side && ((y>=102.0 && x<inset) || strap<3.0)))) {
			c=base;
			if (y<102.0 && strap>1.5) { c*=0.65; }
			if (y==102.0 || y==128.0) { c*=0.52; }
			if (y==104.0 || y==130.0) { c*=1.18; }
		}
	} else if (d==2 || d==12) {
		// Letterman jacket with wool ribbing / raglan baseball jersey.
		if (d==2) {
			if (arm) { c=ivory; }
			if ((!arm && waist>=133.0) || (arm && y>135.0)) {
				c=y==138.0 || y==139.0 || y==143.0 ? ivory : base*0.85;
			}
			if (front && x<2.0) { c=base*0.62; }
		} else {
			if (!arm) {
				c=ivory;
				if (mod(q.x+5.0,10.0)<1.0) { c=mix(c,base,0.28); }
				if (front && x<1.0) { c=base; }
			} else if (abs(y-108.0)<2.0 || y==113.0) { c=ivory; }
		}
	} else if (d==3 || d==10 || d==13) {
		if (d==3) { c=tartan(base,vec2(q.x,band),ivory,0.35); }
		if (front && x<7.0+floor((y-90.0)*0.055)) {
			c=x<6.0+floor((y-90.0)*0.055) ? ivory : base*0.42;
		}
		if (!arm && back && abs(band-103.0)<2.0) { c*=0.64; }
		if (d==10 && !arm && y>=137.0) { c*=y==137.0 ? 0.50 : 0.82; }
		if (d==13 && arm && y>128.0) { c=mix(c,ivory,0.25); }
	} else if (d==14) {
		if (arm || (front && x<9.0)) { c=ivory; }
		if (waist>134.0 && !arm) { c=y==139.0 ? ivory : base*0.65; }
		if (front && x>=9.0 && x<=11.0) { c=base*0.47; }
	} else if (d==5) {
		float cable=abs(mod(x+2.5,12.0)-6.0);
		float crossing=abs(mod(y+floor(x/12.0)*8.0,16.0)-8.0)*0.55;
		if (abs(cable-crossing)<1.0) { c*=1.09; }
		else if (abs(cable-crossing)<2.0) { c*=0.76; }
		if (!arm && y>129.0) { c*=mod(q.x,3.0)<1.0 ? 0.62 : 0.81; }
	} else if (d==17) {
		if (arm) {
			if (y>119.0) { c=ivory; }
			else if (abs(y-113.0)<1.6 || y==108.0) { c=ivory; }
		} else if (y>138.0) { c=ivory; }
		if (!arm && (band==99.0 || band==100.0)) { c=ivory; }
	} else if (d==7) {
		if (front && v<117.0) { c=ivory; }
		if (front && q.x>=0.0 && q.x<2.0) { c*=0.61; }
		if (back && x<1.0) { c*=0.78; }
	} else if (d==8 || d==18) {
		if (d==18) {
			if (band<107.0 || (arm && y>=131.0)) { c=ivory; }
			if (front && x<1.8) { c=bottom.rgb; }
		}
		if (d==8 && front && y>=119.0 && x<min(19.0,8.0+floor((y-119.0)*0.8))) {
			c*=y==119.0 || x>6.0+floor((y-119.0)*0.8) ? 0.55 : 1.08;
		}
		if (y>=137.0) { c*=0.68; }
	} else if (d==9) {
		if (!arm && (y>=126.0 || (front && x<8.0+floor((y-96.0)*0.08)))) { c=bottom.rgb; }
		if (!arm && (y==125.0 || y==123.0)) { c*=0.68; }
	} else if (d==15) {
		if (mod(band-97.0,26.0)<11.0) { c=ivory; }
		if (front && y<105.0 && x<3.0) { c=ivory; }
	} else if (d==16) {
		if (arm) { c=ivory; }
		else {
			float seam=mod(band,12.0);
			c*=seam<1.0 ? 0.58 : (seam<3.0 ? 0.84 : 1.0);
			if (front && x<2.0) { c=bottom.rgb; }
		}
	}
	if (arm && y>=138.0 && d!=2) { c*=y==138.0 ? 0.51 : 0.76; }
	return c*body;
}

// Replace the original track jacket, including the light piping, welt
// pockets, old zipper and shirt. Don't dye hands, hair or the jawline.
vec3 outerwear(vec3 original,vec3 src,vec2 q,int row,float bright,int d) {
	bool side=row==2;
	float y=q.y;
	float x=abs(q.x+0.5);
	bool arm=side ? (q.x>=-21.0 && q.x<4.0) : x>20.0+clamp((y-90.0)*0.12,0.0,3.0);
	bool warm=src.r>src.b*1.16 && src.r>src.g*1.13;
	// The source zipper has warm and almost-black teeth.
	bool panel=(row==0 && x<=21.0 && y>=91.0 && y<141.0) ||
		(side && q.x>6.0 && q.x<=14.0 && y>=96.0 && y<140.0);
	if (!panel && (warm || bright<0.081 || (y<90.0 && row==0 && x<9.0))) { return original; }
	bool fabric=src.g>src.r*1.24 && src.g>src.b*0.81;
	bool inside=side ? (q.x>-22.0 && q.x<16.0) : x<22.0;
	if (y>=140.0 && src.b>src.g*1.13 && bright<0.39 && !fabric) { return original; }
	if (!fabric && y<85.0 && row!=1) { return original; }
	float shade=clamp(0.16+bright*2.07,0.32,1.16);
	if (!fabric || bright>0.49) {
		float rim=side ? abs(q.x+5.0) : x;
		shade=inside ? 0.96 : (rim>32.0 ? 0.72 : 0.88);
	}
	if (inside && !arm && (row==0 || side)) {
		// Shallow folds either side of the placket, and cast shadow below a chin.
		shade=0.98-0.17*floor(x/15.0)-0.2*step(19.0,x);
		if (y<99.0-floor(x*0.31)) { shade*=0.83; }
		if (y>=130.0 && y<134.0 && y==131.0+floor(x*0.12)) { shade*=0.81; }
		if (y>136.0 && y>=143.0-floor(x*0.09)) { shade*=0.68; }
		if (x>10.0 && x<16.0 && abs(y+floor(x*0.5)-130.0)<1.1) { shade*=0.87; }
	}
	if (inside && !arm && row==0) {
		float ruche=y+floor((q.x+13.0)*0.36);
		shade+=max(0.0,0.10-0.008*abs(q.x+7.0));
		if (x>16.0 && y>111.0 && abs(ruche-125.0)<2.0) { shade*=0.80; }
		if (x>18.0 && y>96.0) { shade*=0.84; }
		if (x<12.0 && y>105.0 && ruche>133.0 && ruche<137.0) { shade*=0.88; }
		if (y>=127.0 && x>7.0 && x<20.0 && abs(y-floor(q.x*0.32)-131.0)<1.3) { shade*=0.84; }
	}
	if (arm && y>=138.0) { shade=min(shade,0.88); }
	return jersey(vec3(shade),q,row,d,arm);
}

// Continuous across the hips, with a slightly bowed hem. Pleats fan
// out from the waistband.
vec4 fall(vec2 q,int row,int d) {
	bool side=row==2;
	bool box=d!=9;
	float y=q.y;
	float u=q.x+(side ? 5.0 : 0.0);
	float x=abs(u+0.5);
	float top=d==0 || d==9 ? 127.0 : (d==7 ? 142.0 : 135.0);
	if (y<top || y>=hem) { return vec4(0.0); }
	float drop=(y-top)/(hem-top);
	float flare=box ? 13.0 : 11.0;
	float edge=(side ? 20.0 : 24.0)+floor(flare*drop);
	float turn=floor(3.7*x*x/(edge*edge));
	float h=hem-y-turn;
	if (x>edge || h<=0.0) { return vec4(0.0); }
	vec3 cloth=bottom.rgb;
	float depth=0.99;
	float fold=mod(u*(side ? 5.0 : 6.0)/edge+1.0,2.0);
	if (d==7) { cloth=tartan(cloth,vec2(floor(u*32.0/edge),y+turn),lining.rgb,0.29); }
	if (box) {
		depth=fold<0.32 ? 0.56 : (fold<0.62 ? 0.78 : (fold<0.91 ? 1.13 : 0.98));
	} else {
		float flute=abs(fold-0.7);
		depth=flute<0.18+drop*0.22 ? 0.73 : (flute<0.53 ? 0.89 : 1.0);
		if (d==9) {
			vec2 bud=abs(mod(vec2(u+6.0*floor(y/12.0),y+turn),12.0)-6.0);
			if (bud.x+bud.y<=2.0 && min(bud.x,bud.y)<1.0) { cloth=lining.rgb; }
			if (bud.x+bud.y<1.0) { cloth=vec3(0.98,0.71,0.32); }
		}
	}
	if (y<top+6.0) { depth=y==top || y==top+5.0 ? 0.4 : 0.68; }
	if (x>=edge-5.0) { depth*=0.71; }
	if (h==5.0 && d!=7) { depth*=0.64; }
	if (h==4.0) { depth*=1.10; }
	if (h<=2.0 || x>=edge-1.5) { return vec4(cloth*0.24+vec3(0.064,0.028,0.075),1.0); }
	return vec4(cloth*depth,1.0);
}

vec3 legwear(vec2 q,float bright,int d) {
	bool skirt=hem>0.0;
	vec3 cloth=bottom.rgb;
	float value=clamp(0.10+(bright-0.06)*3.7,0.29,1.34);
	if (skirt) {
		// Matte tights and soft knee socks avoid the old denim knee seams.
		cloth=d==0 || d==7 ? vec3(0.225,0.20,0.26) : vec3(0.33,0.235,0.24);
		value=clamp(0.59+bright*1.52,0.52,1.12);
		if (d==9 || d==5) { cloth=vec3(0.98,0.93,0.87); }
		if (q.y<hem+5.0) { value*=0.72; }
		if (q.y>205.0 && q.y<212.0 && d==0) {
			cloth=lining.rgb;
			if (q.y==209.0) { cloth=tint_coat.rgb; }
		}
	} else if ((d==6 || d==13) && q.y>210.0 && q.y<220.0) {
		cloth=mix(cloth,lining.rgb,0.26);
		if (q.y==211.0) { value*=0.6; }
	}
	return cloth*value;
}

// A loose cut falls over the sneaker rather than ending at a narrow
// ankle. Shape in atlas coordinates so the knee and cuff pivot with it.
vec4 loose_fit(vec2 q,int row,int d) {
	bool side=row==2;
	bool cargo=d==8 || d==16 || d==18;
	bool flare=d==1 || d==4;
	bool faded=d==1 || d==2 || d==3 || d==6 || d==10 || d==14;
	float y=q.y;
	float u=side ? q.x+7.0 : abs(q.x+0.5);
	float x=side ? abs(u) : u;
	float rise=row==1 ? 218.0 : 223.0;
	float outward=clamp((y-158.0)/50.0,0.0,1.0);
	float edge=(side ? 14.0 : 23.0)+floor(1.0+outward*(flare ? 4.0 : 2.0));
	if (flare && y>169.0 && y<197.0) { edge-=floor(2.8-smoothstep(185.0,197.0,y)*2.0); }
	if (cargo && y>=165.0 && y<187.0) { edge+=2.0; }
	if (cargo && y>207.0) { edge-=floor((y-207.0)*0.32); }
	if (y>199.0 && y<203.0) { edge-=1.0; }
	if (y>211.0 && y<216.0) { edge+=1.0; }
	float cuff=rise-y-floor(2.3*x/edge);
	if (x>=edge || cuff<0.0) { return vec4(0.0); }
	vec3 base=bottom.rgb;
	vec3 ink=mix(vec3(0.073,0.035,0.095),base,0.23);
	float leg=side ? u : x-edge*0.52;
	float shade=0.96;
	float crease=abs(leg+floor((y-181.0)*0.12));
	if (crease>5.0) { shade*=0.81; }
	if (crease<3.0 && y<200.0) { shade*=1.07; }
	if (leg< -6.0 && y<199.0) { shade*=0.74; }
	if (x>edge-4.0 || (!side && x<4.0)) { shade*=0.65; }
	if (x>edge-7.0 && x<=edge-5.0) { shade+=0.13; }
	if (!side && x<2.0 && y>159.0+4.0*x) { return vec4(ink,1.0); }
	if (x>=edge-1.7 || cuff<2.0) { return vec4(ink,1.0); }
	if (y<154.0) { shade*=0.77; }
	if (faded) {
		float wash=clamp(1.0-length(vec2(leg/10.0,(y-174.0)/23.0)),0.0,1.0);
		base=mix(base,vec3(0.95,0.97,1.0),floor(wash*4.0)*0.041);
		if (x>=edge-4.0 && x<edge-3.0 && mod(y,4.0)<2.0) { shade*=1.38; }
	}
	if (!side && y<170.0 && x>12.0 && abs(x+y-170.0)<1.3) { shade*=0.52; }
	if (row==1 && y>=151.0 && y<166.0 && x>5.0 && x<20.0) {
		float k=y-floor(abs(x-12.0)*(-0.53));
		if (k<166.0) {
			shade*=k>=164.0 || y==151.0 || x<7.0 || x>18.0 ? 0.56 : 1.1;
		}
	}
	float tuck=y+floor(leg*0.33);
	if ((tuck==158.0 && leg<2.0) || (tuck>193.0 && tuck<196.0 && leg>0.0) ||
		(y-floor(leg*0.24)==190.0 && leg<0.0)) { shade*=0.69; }
	if (tuck>209.0 && tuck<214.0 && leg> -5.0) { shade*=tuck>=212.0 ? 1.09 : 0.68; }
	if (cuff<7.0) { shade*=cuff<5.0 ? 0.81 : 0.60; }
	if (cargo) {
		float pouch=side ? abs(u+1.0) : abs(x-21.0);
		float k=y+floor(pouch*0.19);
		if (pouch<=(side ? 10.0 : 6.0) && k>=166.0 && k<187.0) {
			shade=0.85;
			if (pouch>=(side ? 9.0 : 5.0) || k==186.0 || k==166.0 || k==173.0) { shade=0.44; }
			else if (k<173.0 || pouch<2.0) { shade=1.13; }
			if (pouch<1.8 && k>168.0 && k<172.0) { shade=0.40; }
		}
	}
	return vec4(base*shade,1.0);
}
