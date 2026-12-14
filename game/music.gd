extends Node

const Bank := preload("res://game/audio_bank.gd")
const Score := preload("res://game/audio_score.gd")
const Ambience := preload("res://game/audio_ambience.gd")
const School := preload("res://game/school.gd")

# 每个音符占用一个预留声部，采样和变调交给原生播放器。只改本节点的增益。
class Voice extends AudioStreamPlayer:
	var gain := 0.0
	var target := 0.0
	var speed := 0.0

	func start(clip:AudioStreamWAV, pitch:float, level:float, scale:float = 1.0):
		stream = clip
		pitch_scale = pitch
		gain = level
		target = level
		volume_linear = gain * scale
		play()

	func fade(level:float, seconds:float):
		if level <= 0.0 and gain <= 0.0:
			stop()
			return
		# 切换房间的淡出途中关掉声音时，按更短的静音时间收尾。
		if target == level and speed * seconds >= absf(target - gain): return
		target = level
		speed = absf(target - gain) / seconds

	func advance(delta:float, scale:float = 1.0):
		if not playing: return
		if gain != target:
			gain = move_toward(gain,target,speed * delta)
			if gain <= 0.0:
				stop()
				return
		var level := gain * scale
		if absf(volume_linear - level) > .00001: volume_linear = level

var theme_id := -1
var beats := 0
var enabled := true:
	set(value):
		if enabled == value: return
		enabled = value
		if not enabled: _fade_group(_band,.085)
		else: _intro = .0
var effects := true:
	set(value):
		if effects == value: return
		effects = value
		if not effects:
			_fade_group(_front,.065)
			_fade_group(_details,.09)
			_figure = -1
			_duck_for = 0.0
		_update_beds()

var samples:Dictionary = {}
var _worker := Thread.new()
var _stage := 0
var _silent := false
var _band:Array[Voice] = []
var _front:Array[Voice] = []
var _details:Array[Voice] = []
var _beds:Dictionary = {}
var _space := Ambience.new()
var _song := -1
var _bookmark := {}
var _game_owner:Node
var _game_song:=-1
var _heat:=0
var _offbeat:=false
var _half_length:=0.0
const BAND_DB:=1.0
var _intro := 0.0
var _next := 0.0
var _poll := 0.0
var _music_mix := 1.0
var _duck_for := 0.0
var _duck_gain := 1.0
var _figure := -1
var _tone_index := 0
var _tone_in := 0.0
var _root := 0
var _cooldown := 0.0
var _last_fx := [-1.0,-1.0,-1.0,-1.0,-1.0]
var _lesson_after := 0.0
var _percussion_after:=0.0
var _rhythm_until:=0.0
var _chime_after := 0.0
var _previous_minute := -1
var _previous_day := -1

func _ready():
	enabled = Book.settings.get_value("options","music",true)
	effects = Book.settings.get_value("options","effects",true)
	_pool(_band,20)
	_pool(_front,8)
	_pool(_details,6)
	for id in Bank.BEDS:
		var bed := Voice.new()
		add_child(bed)
		_beds[id] = bed
	_publish(Bank.bake(0))
	scene(0)

func _pool(group:Array[Voice], count:int):
	for i in count:
		var voice := Voice.new()
		add_child(voice)
		group.append(voice)

func _publish(clips:Dictionary):
	for id in clips: samples[id] = Bank.stream(id,clips[id])
	_stage += 1
	if _stage == 4:
		_update_beds()
	elif OS.has_feature("web") and not OS.has_feature("threads"):
		_bake_next.call_deferred()
	elif _worker.start(Bank.bake.bind(_stage),Thread.PRIORITY_LOW) != OK:
		# 单线程平台仍能准备完整音库。
		_bake_next.call_deferred()

func _bake_next():
	# 无线程平台逐个准备音色，避免同一帧合成整批关卡音效或环境声。
	var rng:=Bank.noise_for(_stage)
	for id in Bank.ids(_stage):
		await get_tree().process_frame
		samples[id]=Bank.stream(id,Bank.bake_one(id,rng))
	_publish({})

func _fade_group(group:Array[Voice], seconds:float):
	for voice in group:
		if voice.playing: voice.fade(0.0,seconds)

func _play(group:Array[Voice], id:StringName, pitch:float, db:float):
	if _silent or not samples.has(id): return
	for voice in group:
		if voice.playing: continue
		var music := is_same(group,_band)
		var level := db_to_linear(minf(db,-9.0))
		voice.start(samples[id],pitch,level * (.22 + .78 * _intro) if music else level,_music_mix if music else 1.0)
		if music and _intro < 1.0: voice.fade(level,.54 * (1.0 - _intro))
		return
	# 极端连点时忽略多出的声音，避免截断其他声部的波形。

func _music_note(id:StringName, key:int, volume:float):
	_play(_band,id,pow(2.0,key / 12.0),volume + BAND_DB)

func _spot(id:StringName, pitch:float, volume:float):
	_play(_front,id,pitch,volume)

func _detail(id:StringName, pitch:float, volume:float):
	_play(_details,id,pitch,volume)

func _update_beds():
	if _silent or _stage < 4: return
	var levels:Dictionary = _space.levels() if effects else {}
	for id in _beds:
		var voice:Voice = _beds[id]
		if levels.has(id):
			if not voice.playing: voice.start(samples[id],1.0,0.0)
			voice.fade(db_to_linear(levels[id]),.84)
		elif voice.playing:
			voice.fade(0.0,.73 if effects else .09)

func scene(index:int):
	if index < 0 or index >= Score.SONGS.size(): return
	var resume := _silent
	_silent = false
	set_process(true)
	theme_id = index
	_refresh()
	if resume: _update_beds()

# 小游戏只借用当前面板的生命周期。反复刷新连击不重启曲目，离树自动还原。
# -1 让演出和听音题独占拍点，其他编号沿用街机皮肤的三色顺序。
func arcade(owner:Node,theme:int=0,combo:int=0):
	if _silent or not is_instance_valid(owner) or not owner.is_inside_tree():return
	var tune:int=-2 if theme<0 else [Score.ARCADE,Score.RIDDLE,Score.RUSH][posmod(theme,3)]
	_heat=clampi(combo,0,16)
	if owner!=_game_owner:
		_game_owner=owner
		var leave:=_arcade_left.bind(owner)
		if not owner.tree_exiting.is_connected(leave):owner.tree_exiting.connect(leave,CONNECT_ONE_SHOT)
	if _game_song==tune:return
	_game_song=tune
	if tune==-2:_fade_group(_band,.11)
	_refresh()

func _arcade_left(owner:Node):
	if _game_owner!=owner:return
	var held:=_game_song==-2
	_game_owner=null
	_rhythm_until=0.0
	_game_song=-1
	_heat=0
	if _silent:return
	if held:
		_intro=0.0
		_next=0.0
		_offbeat=false
	_refresh()

func _refresh():
	_poll = .42
	var base:=Score.route(theme_id,Book.area,Book.hero.time>=1110,Book.today.weather in [2,3],Book.inside)
	var song:=_game_song if _game_song>=0 else base
	if song != _song:
		_fade_group(_band,.46)
		if _song >= 0:
			var width := Score.meter(_song)
			# 短暂出入时从下一小节接回，不反复弹奏开头两拍。
			_bookmark[_song] = ceili(float(beats) / width) * width
		_song = song
		beats = _bookmark.get(song,0)
		_next = 0.0
		_offbeat=false
		_intro = .0
	var changed := _space.refresh(theme_id,base)
	if changed:
		_fade_group(_details,.24)
		_update_beds()
	# 只响应在校期间自然走过的铃点，快进、读档和换场不补响。
	var minute := int(Book.hero.time)
	if (not changed and effects and Book.today.school and _space.area in [16,17,18]
			and _previous_day == Book.hero.day and minute > _previous_minute and minute - _previous_minute <= 2):
		for mark in range(_previous_minute + 1,minute + 1):
			if mark in School.STARTS or mark in School.ENDS: cue(&"bell")
	_previous_day = Book.hero.day
	_previous_minute = minute

func play_beat():
	if _silent or not enabled or _stage < 2 or _game_song==-2: return
	var event := int(Book.today.event)
	var festive:bool = event >= 0 and Book.db.events[event][2] == _space.area
	Score.play(_song,beats,Book.today.grade==4,festive,_music_note,_offbeat,_heat)
	if not _offbeat:_half_length=Score.interval(_song,beats)*.5
	else:beats=(beats+1)%(64*Score.meter(_song))
	_next+=_half_length
	_offbeat=not _offbeat

func _process(delta:float):
	if _silent: return
	if _worker.is_started() and not _worker.is_alive():
		_publish(_worker.wait_to_finish())
	# 保留正常帧的拍点余量。唤醒或加载慢帧时不突发补播积累的音符。
	delta = minf(delta,.09)
	_cooldown += delta
	_poll -= delta
	if _poll <= 0.0: _refresh()
	_duck_for -= delta
	var target := _duck_gain if _duck_for > 0.0 else 1.0
	if _cooldown<_rhythm_until:target=0.0
	_music_mix = move_toward(_music_mix,target,delta * (8.0 if target < _music_mix else 1.55))
	for voice in _band: voice.advance(delta,_music_mix)
	for voice in _front: voice.advance(delta)
	for voice in _details: voice.advance(delta)
	for id in _beds:
		var bed:Voice = _beds[id]
		if not bed.playing: continue
		var scale := 1.0
		if id == &"rain":
			# 进屋后雨声隔着窗户，减弱高频。渐变播放速率，保留环形采样的相位。
			var pitch := .68 if _space.indoor else 1.0
			if not is_equal_approx(bed.pitch_scale,pitch):
				bed.pitch_scale = move_toward(bed.pitch_scale,pitch,delta * .52)
		elif id != &"room":
			scale += .12 * sin(_cooldown * .93) + .09 * sin(_cooldown * 1.57)
		bed.advance(delta,scale)
	if enabled and _stage >= 2 and _game_song!=-2:
		_intro = minf(1.0,_intro + delta / .54)
		_next -= delta
		if _next <= 0.0: play_beat()
	if effects:
		if _stage >= 3: _space.advance(delta,_detail)
		if _figure >= 0:
			_tone_in -= delta
			if _tone_in <= 0.0: _chime_next()

# 保留课堂音高接口。这里的 Do/Mi/Sol/La 不跟随区域移调。
const NOTE_IDS := [&"keys",&"pulse",&"pop",&"hat",&"kick"]
func note(key:int, kind:int, volume:float):
	if _silent or not effects or kind < 0 or kind >= NOTE_IDS.size(): return
	# 舞台数拍和玩家按键分开限频。命中正拍时，节拍器不能吞掉旋律。
	var percussion:=kind>=3
	if percussion:
		if _cooldown<_percussion_after:return
		_percussion_after=_cooldown+.035
		_rhythm_until=_cooldown+1.15
	else:
		if _cooldown<_lesson_after:return
		_lesson_after=_cooldown+.042
	if _rhythm_until>_cooldown:_rhythm_until=_cooldown+1.15
	var listen:=_game_song<0 or (kind==0 and volume>=-10)
	_duck_for=.89 if listen else .28
	_duck_gain=.20 if listen else .52
	var id:StringName=NOTE_IDS[kind]
	if _stage>=2 and _rhythm_until>_cooldown:
		id=[&"square",&"hero8",&"chime8",&"hat8",&"kick8"][kind]
	_spot(id,pow(2.0,clampi(key,-24,24)/12.0),volume)

const FX_GAPS := [.045,.085,.095,.075,.09]
func fx(kind:int = 0):
	if _silent or not effects or kind < 0 or kind >= FX_GAPS.size(): return
	if _cooldown - _last_fx[kind] < FX_GAPS[kind]: return
	_last_fx[kind] = _cooldown
	match kind:
		0: _spot(&"tap",_space.rng.randf_range(.969,1.032),-21.0)
		1: _spot(&"pop" if _stage >= 2 else &"tap",1.12,-19.0)
		2: cue(&"step")
		3: cue(&"ball" if _space.court else &"shutter")
		4: _spot(&"keys",pow(2.0,7.0 / 12.0),-18.0)

# 指定事件可以直接调用，如 Music.cue(&"page")。普通走路和比赛继续走 fx。
func cue(id:StringName):
	if _silent or not effects: return
	if id == &"bell": chime(1)
	else: _space.cue(id,_spot)

const FIGURES := [[0,4,7,14,12],[12,7,12],[7,2,0],[2,9,7,14],[12,7,4,0]]
const CHIME_IDS := [&"glass",&"glass",&"felt",&"wood",&"keys"]
const SPACING := [.118,.236,.167,.112,.258]
func chime(kind:int):
	if _silent or not effects or kind < 0 or kind >= FIGURES.size(): return
	if _cooldown < _chime_after: return
	_chime_after = _cooldown + .095
	_figure = kind
	_tone_index = 0
	_tone_in = .0
	_root = Score.SONGS[_song].key if enabled else 0
	_duck_for = SPACING[kind] * FIGURES[kind].size() + .28
	_duck_gain = .54
	_chime_next()

func _chime_next():
	var notes:Array = FIGURES[_figure]
	var pitch := pow(2.0,(_root + notes[_tone_index]) / 12.0)
	# 莉莉家旧八音盒的末音略低，回应旧书桌线索。
	if _figure == 0 and Book.area == 22 and _tone_index == notes.size() - 1: pitch *= .986
	_spot(CHIME_IDS[_figure] if _stage >= 2 else &"keys",pitch,-14.5 if _tone_index == 0 else -16.0)
	_tone_in += SPACING[_figure]
	_tone_index += 1
	if _tone_index == notes.size(): _figure = -1

func silence():
	_silent = true
	set_process(false)
	_figure = -1
	_duck_for = 0.0
	_music_mix = 1.0
	_previous_minute = -1
	_lesson_after = 0.0
	_percussion_after=0.0
	_chime_after = 0.0
	_last_fx.fill(-1.0)
	_game_owner=null
	_rhythm_until=0.0
	_game_song=-1
	_heat=0
	_offbeat=false
	_song = -1
	theme_id = -1
	for voice in get_children():
		if voice is Voice:
			voice.stop()
			voice.stream = null

func _exit_tree():
	silence()
	if _worker.is_started(): _worker.wait_to_finish()
	samples.clear()
