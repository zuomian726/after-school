extends SceneTree

# 独立无头验收。仅在内存中按同一谱面抽样混合左右声道，不导出音频或写存档。
const Score=preload("res://game/audio_score.gd")
const Bank=preload("res://game/audio_bank.gd")
const Chip=preload("res://game/audio_chip.gd")
const STRIDE=47
var music
var book
var pcm={}
var notes=[]
var active_until=[]
var used={}
var maximum=0.0
var max_voices=0
var events=0
var ticks=0
var schedule_us=0
var start_us=0
var seconds=0.0

func _initialize():
	if "--demo-test" not in OS.get_cmdline_user_args():
		quit(1)
		return
	start_us=Time.get_ticks_usec()
	call_deferred("run")

func _emit(id:StringName,step:int,db:float):
	notes.append([id,step,db])

func _clips() -> bool:
	var size=0
	var start=Time.get_ticks_usec()
	for id in Chip.VOICES:
		assert(music.samples.has(id))
		var clip:AudioStreamWAV=music.samples[id]
		assert(clip.stereo and clip.mix_rate==Bank.RATE and clip.format==AudioStreamWAV.FORMAT_16_BITS)
		var data:PackedByteArray=clip.data
		assert(data.size()>2000 and data.size()%4==0)
		assert(data.decode_s16(0)==0 and data.decode_s16(data.size()-2)==0)
		assert(data==Bank.chip_pcm(id))
		pcm[id]=data
		size+=data.size()
	var baked=Time.get_ticks_usec()-start
	var largest:=0
	for id in pcm:
		var data:PackedByteArray=pcm[id]
		var peak:=0
		var dc:=0.0
		for i in range(0,data.size(),2):
			var value:=data.decode_s16(i)
			peak=maxi(peak,absi(value))
			dc+=value
		assert(peak>8000 and peak<=20202 and absf(dc/(data.size()/2))<1200)
		largest=maxi(largest,peak)
	assert(size<1024*1024)
	print("CHIP BANK voices=%d bytes=%d peak=%d/32768 bake_ms=%.2f"%[pcm.size(),size,largest,baked/1000.0])
	return true

func _render(song:int) -> bool:
	var tune:Dictionary=Score.SONGS[song]
	var width:=Score.meter(song)
	assert(width in [6,8])
	for block in [tune.a,tune.b,tune.turn,Score.MIDDLE[song]]:
		for line in block:
			assert(line.length()==width+1 and int(line[0]) in range(1,7))
			for i in width:assert(line[i+1]=="." or Score.SCALE.contains(line[i+1]))
	for hand in tune.hands:assert(hand.length()==width)
	var count:=64*width
	var start:=0.0
	var left:=PackedFloat32Array()
	var right:=PackedFloat32Array()
	left.resize(ceili((count*30.0/tune.bpm+3)*Bank.RATE/STRIDE))
	right.resize(left.size())
	active_until.clear()
	var leads:={}
	for beat in count:
		var span:=Score.interval(song,beat)
		assert(span>.18 and span<.5)
		for half in 2:
			notes.clear()
			var t:=Time.get_ticks_usec()
			Score.play(song,beat,false,false,_emit,half==1,6 if song in Score.HOT else 0)
			schedule_us+=Time.get_ticks_usec()-t
			ticks+=1
			for n in range(active_until.size()-1,-1,-1):
				if active_until[n]<=start:active_until.remove_at(n)
			for event in notes:
				var id:StringName=event[0]
				assert(pcm.has(id) and event[1] in range(-24,25) and event[2]<=-12)
				if event[2]>-21:leads[id]=true
				used[id]=true
				events+=1
				var bytes:PackedByteArray=pcm[id]
				var rate:=pow(2.0,event[1]/12.0)
				var gain:=db_to_linear(event[2]+music.BAND_DB)/32768.0
				var end:=start+(bytes.size()>>2)/rate
				active_until.append(end)
				var first:=ceili(start/STRIDE)
				var stop:=ceili(end/STRIDE)
				for frame in range(first,stop):
					var read:=floori((frame*STRIDE-start)*rate)*4
					left[frame]+=gain*bytes.decode_s16(read)
					right[frame]+=gain*bytes.decode_s16(read+2)
			max_voices=maxi(max_voices,active_until.size())
			start+=span*.5*Bank.RATE
	assert(leads.size()>=2 and absf(start/Bank.RATE-count*30.0/tune.bpm)<.001)
	seconds+=start/Bank.RATE
	var square:=0.0
	var peak:=0.0
	for i in left.size():
		peak=maxf(peak,maxf(absf(left[i]),absf(right[i])))
		square+=left[i]*left[i]+right[i]*right[i]
	var rms:=sqrt(square/(left.size()*2))
	assert(peak<.75 and rms>.005 and rms<.15)
	maximum=maxf(maximum,peak)
	return true

func _routing() -> bool:
	assert(Score.route(1,17,false)==Score.CAMPUS)
	assert(Score.route(1,17,true)==Score.NIGHT)
	assert(Score.route(1,17,false,true,false)==Score.RAIN)
	assert(Score.route(1,17,false,true,true)==Score.CAMPUS)
	assert(Score.route(5,23,true)==Score.HOME)
	assert(Score.route(4,26,false)==Score.CINEMA)
	assert(Score.route(4,33,false)==Score.ARCADE)
	for i in Score.SONGS.size():
		music.scene(i)
		assert(music.theme_id==i)
	music.scene(Score.CLASS)
	music.beats=11
	var a=Control.new()
	var b=Control.new()
	root.add_child(a)
	root.add_child(b)
	music.arcade(a,0,1)
	assert(music._song==Score.ARCADE)
	music.beats=5
	music.arcade(a,0,8)
	assert(music.beats==5 and music._heat==8)
	music.arcade(b,2,3)
	assert(music._song==Score.RUSH)
	a.free()
	assert(music._song==Score.RUSH)
	b.free()
	assert(music._song==Score.CLASS and music.beats==16)
	var stage=Control.new()
	root.add_child(stage)
	music.arcade(stage,2)
	music.note(0,4,-14)
	music.note(5,0,-10.5)
	var melody=false
	var beat=false
	for v in music._front:
		if v.stream==music.samples[&"square"]:melody=true
		if v.stream==music.samples[&"kick8"]:beat=true
	assert(melody and beat and music._rhythm_until>music._cooldown)
	stage.free()
	assert(music._rhythm_until==0.0)
	var panel=Control.new()
	root.add_child(panel)
	music.arcade(panel,-1)
	var frozen=music.beats
	music.play_beat()
	music.note(0,0,-14)
	assert(music.beats==frozen)
	panel.free()
	assert(music._game_song==-1)
	music.enabled=false
	music.effects=true
	await create_timer(.15).timeout
	for voice in music._band:assert(not voice.playing)
	music.enabled=true
	music.effects=false
	await create_timer(.39).timeout
	var heard=false
	for voice in music._band:
		if voice.playing:heard=true
	assert(heard)
	music.effects=true
	music.chime(1)
	music.fx(1)
	music.silence()
	for voice in music.get_children():assert(not voice.playing and voice.stream==null)
	return true

func run():
	book=root.get_node("Book")
	music=root.get_node("Music")
	while music._stage<4 and Time.get_ticks_usec()-start_us<12000000:await process_frame
	assert(music._stage==4)
	for stage in 4:
		for id in Bank.ids(stage):assert(music.samples.has(id))
	print("BANK READY ms=%.2f"%((Time.get_ticks_usec()-start_us)/1000.0))
	var state=book.hero.duplicate(true)
	assert(_clips())
	var starts={}
	for song in Score.SONGS.size():
		var motif=Score.SONGS[song].a.slice(0,4)
		assert(not starts.has(str(motif)))
		starts[str(motif)]=true
		assert(_render(song))
		await process_frame
	assert(max_voices<=music._band.size() and used.size()==Chip.VOICES.size())
	print("SCORE tracks=%d bars=%d seconds=%.1f events=%d peak_db=%.2f max_voices=%d/%d tick_us=%.2f"%[starts.size(),starts.size()*64,seconds,events,linear_to_db(maximum),max_voices,music._band.size(),float(schedule_us)/ticks])
	var routed=await _routing()
	assert(routed)
	assert(book.hero==state and root.get_node("Relay").requests==0)
	await create_timer(.30).timeout
	print("CHIP PASS")
	quit()
