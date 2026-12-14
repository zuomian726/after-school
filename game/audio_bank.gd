extends RefCounted

# 只在准备阶段生成 PCM。工作线程不访问节点、Book 或音频服务器。
const Chip=preload("res://game/audio_chip.gd")
const RATE := Chip.RATE
const BED_RATE := 11025
const BEDS := {&"air":5.29, &"room":4.71, &"rain":6.17, &"surf":7.37}
# 时长、起音秒数、衰减系数、声像。所有旋律采样以 C4 为基准，贝斯用 C3。
const TONES := {
	&"keys":[1.42,.007,3.45,-.08], &"felt":[1.55,.023,3.25,.19],
	&"nylon":[1.13,.004,4.15,-.23], &"wood":[.66,.003,7.7,.16],
	&"pulse":[.69,.010,5.2,-.07], &"flute":[1.23,.036,3.1,.07],
	&"glass":[1.64,.009,3.2,.21], &"reed":[1.58,.062,2.65,-.17],
	&"bass":[.98,.009,4.6,0.0]
}
const HITS := {
	&"kick":.31, &"brush":.20, &"hat":.105, &"tap":.085, &"pop":.19,
	&"sole":.18, &"floor":.22, &"grass":.21, &"wet":.24, &"wheel":.32,
	&"ball":.43, &"racket":.24, &"kick_ball":.31, &"squeak":.29,
	&"page":.56, &"chalk":.47, &"shutter":.26, &"clock":.13,
	&"bird":.85, &"cricket":.71, &"drop":.32, &"wave":1.96, &"thunder":2.53
}

# 桌面后台线程与无线程网页按同一顺序生成，环境采样的随机序列保持一致。
const EARLY_HITS:=[&"kick",&"brush",&"hat",&"pop"]
static func ids(stage:int) -> Array:
	match stage:
		0:return [&"tap",&"keys"]
		1:return Chip.VOICES.keys()+[&"felt",&"wood",&"pulse",&"glass"]+EARLY_HITS
		2:
			var result:=[]
			for name in HITS:
				if name!=&"tap" and name not in EARLY_HITS:result.append(name)
			return result
		3:return BEDS.keys()
	return []

static func noise_for(stage:int) -> RandomNumberGenerator:
	var rng:=RandomNumberGenerator.new()
	rng.seed=721308+stage
	return rng

static func bake_one(id:StringName,rng:RandomNumberGenerator) -> PackedByteArray:
	if Chip.VOICES.has(id):return chip_pcm(id)
	if TONES.has(id):return _tone(id)
	if BEDS.has(id):return _bed(id,rng)
	return _hit(id,rng)

static func bake(stage:int) -> Dictionary:
	var result:={}
	var rng:=noise_for(stage)
	for id in ids(stage):result[id]=bake_one(id,rng)
	return result

static func chip_pcm(id:StringName) -> PackedByteArray:
	var spec:Array=Chip.VOICES[id]
	var room:=.048 if spec[0]<5 and spec[1]>.4 else 0.0
	return _stereo(Chip.voice(id),spec[4],room)

static func stream(name:StringName, pcm:PackedByteArray) -> AudioStreamWAV:
	var sample := AudioStreamWAV.new()
	sample.mix_rate = BED_RATE if BEDS.has(name) else RATE
	sample.stereo = true
	sample.format = AudioStreamWAV.FORMAT_16_BITS
	sample.data = pcm
	if BEDS.has(name):
		sample.loop_mode = AudioStreamWAV.LOOP_FORWARD
		sample.loop_end = pcm.size() >> 2
	return sample

# 交叉早期反射使房间有一点纵深，不需要改玩家的总线或加载混响插件。
static func _stereo(wave:PackedFloat32Array, pan:float, room:float) -> PackedByteArray:
	var pcm := PackedByteArray()
	var length := wave.size()
	var peak := 0.001
	for value in wave: peak = maxf(peak, absf(value))
	var gain := 20200.0 / (peak * (1.0 + absf(pan) + room * 1.43))
	var delay := 2171 if room > 0.0 else 0
	wave.resize(length + delay)
	pcm.resize(wave.size() * 4)
	for i in wave.size():
		var dry := wave[i]
		var left := dry * (1.0 - pan)
		var right := dry * (1.0 + pan)
		if delay and i >= 673:
			left += wave[i - 673] * room
			if i >= 977: right += wave[i - 977] * room
			if i >= 1851: left -= wave[i - 1851] * room * .43
			if i >= 2171: right -= wave[i - 2171] * room * .43
		pcm.encode_s16(i * 4, int(left * gain))
		pcm.encode_s16(i * 4 + 2, int(right * gain))
	return pcm

static func _tone(name:StringName) -> PackedByteArray:
	var spec:Array = TONES[name]
	var length:float = spec[0]
	var attack:float = spec[1]
	var decay:float = spec[2]
	var rate := TAU * (130.81278 if name == &"bass" else 261.62556)
	var wave := PackedFloat32Array()
	wave.resize(roundi(RATE * length))
	for i in wave.size():
		var t := float(i) / RATE
		var a := t * rate
		var env := minf(1.0, t / attack) * exp(-decay * t) * minf(1.0, (length - t) * 15.0)
		var edge := exp(-t * 10.0)
		var v := sin(a)
		match name:
			&"keys":
				v = sin(a + .51 * edge * sin(2.003 * a)) + .23 * sin(a * 2.007) + .13 * edge * sin(a * 4.02)
			&"nylon":
				v += .35 * sin(2.002 * a) + edge * (.27 * sin(a * 3.01) + .16 * sin(a * 5.015))
			&"felt":
				v += .42 * sin(a * 1.004) + .29 * sin(a * 2.0) + .17 * edge * sin(a * 3.002)
			&"pulse":
				# 有限谐波的脉冲音，旋律升八度也不使用硬方波边沿。
				v += .28 * sin(a * 2.0) + .21 * sin(a * 3.0) + .12 * edge * sin(a * 5.0)
			&"flute":
				var breath := a + .14 * sin(31.0 * t) * (1.0 - edge)
				v = sin(breath) + .19 * sin(2.0 * breath) + .08 * sin(3.0 * breath)
			&"wood": v += .42 * edge * sin(4.06 * a) + .14 * edge * sin(6.1 * a)
			&"glass": v += .24 * sin(2.01 * a) + .23 * exp(-5.0 * t) * sin(4.15 * a)
			&"reed":
				v += .52 * sin(.996 * a) + .26 * sin(3.004 * a) + .14 * sin(4.0 * a)
			&"bass": v += .39 * sin(2.0 * a) + .18 * edge * sin(3.0 * a)
		wave[i] = v * env
	return _stereo(wave, spec[3], 0.0 if name == &"bass" else .105)

# 短促的起落包络，可叠成翻页、两次快门闭合或鞋跟落地后的摩擦。
static func _puff(t:float, start:float, duration:float) -> float:
	if t <= start or t >= start + duration: return 0.0
	return sin(PI * (t - start) / duration)

static func _hit(name:StringName, rng:RandomNumberGenerator) -> PackedByteArray:
	var length:float = HITS[name]
	var wave := PackedFloat32Array()
	wave.resize(roundi(RATE * length))
	var low := 0.0
	var mid := 0.0
	var phase := 0.0
	for i in wave.size():
		var t := float(i) / RATE
		var a := TAU * t
		var white := rng.randf_range(-1.0, 1.0)
		low += .043 * (white - low)
		mid += .39 * (white - mid)
		var hiss := mid - low
		var v := 0.0
		match name:
			&"tap": v = sin(a * (640.0 - 1900.0 * t)) * exp(-64.0 * t) + .19 * hiss * exp(-120.0 * t)
			&"pop": v = sin(a * (487.0 + 1670.0 * t)) * exp(-25.0 * t)
			&"kick": v = sin(a * 69.0 + 12.2 * (1.0 - exp(-48.0 * t))) * exp(-18.0 * t)
			&"brush": v = (hiss + .23 * sin(a * 192.0)) * exp(-23.0 * t)
			&"hat": v = (white - mid + .65 * hiss) * exp(-41.0 * t)
			&"floor", &"sole", &"grass", &"wet":
				var contact := exp(-40.0 * t)
				var toe := _puff(t,.034,.095)
				v = (sin(a * 109.0) + 2.3 * low + .28 * hiss) * contact
				if name == &"floor": v += .41 * sin(a * 236.0) * exp(-25.0 * t) + .23 * hiss * toe
				if name == &"sole": v += (.56 * hiss + 1.2 * low) * toe
				if name == &"grass": v = v * .61 + (mid + 1.2 * low) * _puff(t,.009,.172)
				if name == &"wet": v += (1.6 * hiss + low) * _puff(t,.012,.188) * (.65 + .32 * sin(a * 23.0))
			&"wheel":
				v = (1.6 * low + .3 * mid) * (.55 + .34 * sin(a * 42.0)) * _puff(t,0,.32)
				v += .43 * sin(a * 202.0) * exp(-50.0 * t)
			&"ball", &"kick_ball", &"racket":
				var body := 154.0 if name == &"ball" else 103.0 if name == &"kick_ball" else 431.0
				var ring := a * body + 4.6 * (1.0 - exp(-59.0 * t))
				v = (sin(ring) + .34 * sin(ring * 1.59)) * exp(-19.0 * t)
				v += (1.4 * hiss + 2.0 * low) * exp(-56.0 * t)
				if name == &"ball": v += .26 * sin(a * 78.0) * exp(-14.0 * t)
			&"squeak":
				phase += TAU * (980.0 + 314.0 * sin(22.0 * t) + 38.0 * mid) / RATE
				v = (sin(phase) + .26 * sin(phase * 2.0) + .4 * hiss) * (_puff(t,.025,.115) + .41 * _puff(t,.15,.07))
			&"page":
				var paper := _puff(t,0,.125) * .43 + _puff(t,.067,.285) + .52 * _puff(t,.29,.17)
				v = (hiss * (.54 + .35 * sin(a * (16.0 + t * 38.0))) + low) * paper
				v += (.2 * sin(a * 178.0) + .6 * low) * _puff(t,.325,.078)
			&"chalk":
				var strokes := _puff(t,0,.112) + .8 * _puff(t,.154,.08) + _puff(t,.266,.153)
				v = (hiss + .18 * sin(a * (1370.0 + t * 422.0))) * strokes
			&"shutter", &"clock":
				v = (hiss + .56 * sin(a * 720.0)) * exp(-93.0 * t)
				if name == &"shutter" and t > .083:
					v += (hiss + .37 * sin(a * 354.0)) * exp(-49.0 * (t - .083))
			&"bird":
				phase += TAU * (1900.0 + 395.0 * sin(t * 27.0) + 171.0 * sin(t * 49.0)) / RATE
				v = sin(phase) * (_puff(t,.04,.155) + .78 * _puff(t,.27,.082) + .63 * _puff(t,.435,.214))
			&"cricket":
				phase += TAU * (2770.0 + 64.0 * sin(t * 122.0) + 126.0 * mid) / RATE
				v = sin(phase) * _puff(fmod(t,.047),0,.035) * (_puff(t,0,.23) + .69 * _puff(t,.343,.205))
			&"drop":
				v = sin(a * 964.0 - 43.0 * (1.0 - exp(-46.0 * t))) * exp(-22.0 * t) + hiss * exp(-72.0 * t)
			&"wave":
				v = (low * 2.8 + hiss * (.27 + .2 * sin(t * 3.07))) * _puff(t,.01,1.89)
			&"thunder":
				phase += .023 * (low - phase)
				v = (phase + .13 * low) * (_puff(t,.01,1.48) + .64 * _puff(t,.69,1.82))
		wave[i] = v * minf(1.0, t * 730.0) * minf(1.0, (length - t) * 75.0)
	var pan := rng.randf_range(-.28,.28) if name in [&"drop",&"bird",&"cricket",&"page",&"chalk",&"squeak"] else 0.0
	var echo := .23 if name in [&"ball",&"squeak",&"floor",&"racket"] else 0.0
	return _stereo(wave, pan, echo)

# 同一房间的底噪和窗外的雨各有独立时钟。把尾部 120 ms 等功率叠回开头，
# 环接点穿过连续的滤波序列，不在每轮边界静音或重置滤波器。
static func _bed(name:StringName, rng:RandomNumberGenerator) -> PackedByteArray:
	var size := roundi(BED_RATE * BEDS[name])
	var overlap := roundi(BED_RATE * .12)
	var pcm := PackedByteArray()
	pcm.resize(size * 4)
	for channel in 2:
		var values := PackedFloat32Array()
		values.resize(size + overlap)
		var low := 0.0
		var mid := 0.0
		var slow := 0.0
		var peak := 0.001
		for i in values.size():
			var white := rng.randf_range(-1.0, 1.0)
			low += .063 * (white - low)
			mid += .42 * (white - mid)
			slow += .017 * (low - slow)
			var v := low - slow
			match name:
				&"rain": v = mid - slow + .26 * (white - mid)
				&"room": v = slow + .14 * low
				&"surf": v = low + .42 * slow + .26 * mid
				&"air": v += .14 * mid
			values[i] = v
			peak = maxf(peak, absf(v))
		for i in overlap:
			var angle := .5 * PI * i / overlap
			values[i] = values[size + i] * cos(angle) + values[i] * sin(angle)
		var gain := 19100.0 / peak
		for i in size:
			pcm.encode_s16(i * 4 + channel * 2, int(values[i] * gain))
	return pcm
