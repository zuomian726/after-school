extends RefCounted

# 每种音色只在准备音库时采样一次。C4 主音、C3 低音，音序器负责移调。
# 波形、时长、起音、衰减、声像、延迟颤音、滑入幅度。左右声道共用相位。
const RATE:=22050
const TABLE:=512
const VOICES:={
	&"square":[0,.61,.006,3.15,-.065,.0030,.0],
	&"duty":[1,.49,.005,4.35,.09,.0023,.0],
	&"reed8":[2,.74,.015,2.95,.075,.0041,.0],
	&"hero8":[3,.44,.005,4.65,-.045,.0025,.030],
	&"chime8":[4,.68,.006,5.25,.13,.0,.0],
	&"plink":[1,.25,.004,10.5,-.21,.0,.012],
	&"echo8":[0,.32,.009,7.5,.22,.0,.0],
	&"arp8":[2,.19,.004,12.0,-.15,.0,.0],
	&"triangle":[5,.56,.005,3.45,.0,.0,.0],
	&"pick8":[6,.32,.003,6.2,.0,.0,.023],
	&"tom8":[7,.17,.002,16.5,.04,.0,.0],
	&"kick8":[8,.225,.002,14.0,.0,.0,.0],
	&"snare8":[9,.158,.002,19.0,.06,.0,.0],
	&"hat8":[10,.068,.002,46.0,-.15,.0,.0],
	&"open8":[11,.185,.003,17.0,.20,.0,.0]
}

# 用有限谐波重建三档占空比。谱面最高音不超过 C6，七次谐波仍低于奈奎斯特频率。
# 先去直流再做幅度量化，避免生硬的方波边沿在高八度刺耳。
static func _table(shape:int) -> PackedFloat32Array:
	var wave:=PackedFloat32Array()
	wave.resize(TABLE)
	var width:float=[.5,.25,.375,.125,.5,.5,.5][shape]
	var peak:=.001
	for i in TABLE:
		var a:=TAU*i/TABLE
		var v:=0.0
		for n in range(1,8):
			var damping:=exp(-.032*(n*n-1))
			v+=cos(n*a)*sin(PI*width*n)*damping/n
		var tri:=cos(a)+cos(3*a)*.111+cos(5*a)*.04+cos(7*a)*.0204
		match shape:
			0:v=.91*v+.09*tri
			1:v=.88*v+.12*tri
			2:v=.64*v+.36*tri
			3:v=.62*v+.24*tri
			4:v=.73*tri+.23*cos(2*a)+.13*cos(4*a)
			5:v=tri
			6:v=.61*tri+.32*v+.18*cos(2*a)
		peak=maxf(peak,absf(v))
		wave[i]=v
	for i in TABLE:wave[i]=roundf(wave[i]/peak*127.0)/127.0
	return wave

static func voice(id:StringName) -> PackedFloat32Array:
	var spec:Array=VOICES[id]
	var shape:int=spec[0]
	var duration:float=spec[1]
	var attack:float=spec[2]
	var decay:float=spec[3]
	var vibrato:float=spec[5]
	var glide:float=spec[6]
	var length:=roundi(RATE*duration)
	var wave:=PackedFloat32Array()
	wave.resize(length)
	var table:=_table(shape) if shape<7 else PackedFloat32Array()
	var increment:=TABLE*(130.812783 if shape in [5,6] else 261.625565)/RATE
	var phase:=0.0
	var seed:=0x5d31
	var noise:=0.0
	var smooth:=0.0
	var body:=0.0
	var smoothed:=0.0
	var release:=1.0/minf(.054,duration*.25)
	for i in length:
		var t:=float(i)/RATE
		var fade:=minf(1.0,(float(length-1-i)/RATE)*release)
		var env:=minf(1.0,t/attack)*exp(-t*decay)*fade
		var v:=0.0
		if shape<7:
			var pos:=floori(phase)
			v=lerpf(table[pos & (TABLE-1)],table[(pos+1) & (TABLE-1)],phase-pos)
			var bend:=1.0
			if glide>0.0:bend-=glide*exp(-t*89.0)
			if vibrato>0.0 and t>.105:bend+=vibrato*minf(1.0,(t-.105)*15)*sin((t-.105)*TAU*5.45)
			phase+=increment*bend
			# 低音保留基音，其他声部在音尾轻柔收暗。
			smoothed+=(v-smoothed)*(.72-.25*t/duration)
			v=smoothed
		else:
			# 独立的十五位噪声移位寄存器，不影响游戏随机事件。
			if i%2==0:
				seed=(seed >> 1) | (((seed ^ (seed >> 1)) & 1) << 14)
				noise=1.0 if seed & 1 else -1.0
			smooth+=(noise-smooth)*.48
			body+=(smooth-body)*.18
			match shape:
				7:v=sin(TAU*(128*t+2.25*(1.0-exp(-52*t))))+.18*body
				8:
					var a:=TAU*(57*t+2.05*(1.0-exp(-105*t)))
					v=sin(a)+.16*sin(2*a)+.12*smooth*exp(-100*t)
				9:v=.51*sin(TAU*(181*t+.62*(1-exp(-160*t))))*exp(-t*14)+.85*smooth-.32*body
				_:v=smooth-body
		wave[i]=v*env
	return wave
