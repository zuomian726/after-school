extends RefCounted

const Score := preload("res://game/audio_score.gd")
const SHORE := [3,5,6,12,13,19,20,34]
const GREEN := [1,2,3,4,7,8,10,11,19,21,28]
# 部分「进入」区域仍是露天球场、花园、栈道或林间小径。
const OPEN_AIR := [3,4,6,7,8,9,10,11,12,13,19,20,21,27,28,31,34]
const GYMS := [14,16,18]
var rng := RandomNumberGenerator.new()
var area := -1
var indoor := false
var classroom := false
var court := false
var vinyl := false
var wet := false
var weather := -1
var season := -1
var night := false
var quiet := false
var floor_id := 0
var detail_in := 0.0
var weather_in := 0.0
var rumble_in := 0.0
var rebounds := 0
var left_foot := false
var previous_detail := &""

func _init():
	# 不消耗比赛判定、剧情或课堂挑战的随机数序列。
	rng.seed = 3419729

# 同曲进出教室、上下楼和站在原地等到傍晚，都要重新判定声场。
func refresh(theme:int, song:int) -> bool:
	var place := -1 if theme == Score.GATE else Book.area
	var study:bool = theme == Score.CLASS or (place == 17 and Book.hero.classroom >= 0)
	var enclosed := study or (place >= 0 and Book.inside and place not in OPEN_AIR)
	var gym := song == Score.TEAM
	var record := theme == Score.RECORD
	var floor_number := int(Book.hero.house.floor) if place == 23 and enclosed else 0
	var sky := int(Book.today.weather) if place >= 0 else 0
	var late:bool = place >= 0 and Book.hero.time >= 1110
	var asleep:bool = place >= 0 and Book.hero.time >= 1320
	if (area == place and indoor == enclosed and classroom == study and court == gym
			and vinyl == record and floor_id == floor_number and weather == sky
			and season == Book.today.season and night == late and quiet == asleep):
		return false
	area = place
	indoor = enclosed
	classroom = study
	court = gym
	vinyl = record
	floor_id = floor_number
	weather = sky
	wet = sky in [2,3]
	season = Book.today.season
	night = late
	quiet = asleep
	rebounds = 0
	previous_detail = &""
	detail_in = rng.randf_range(.85,2.25) if classroom or court else rng.randf_range(2.4,5.7)
	weather_in = rng.randf_range(.55,1.75)
	rumble_in = rng.randf_range(9,19)
	return true

# 循环层只负责平滑底色。房间与门外共用同一场雨，不会重播开头。
func levels() -> Dictionary:
	var levels_db := {}
	if indoor:
		levels_db[&"room"] = -28.0 if not court else -25.5
	elif area in SHORE:
		levels_db[&"surf"] = -23.5 if area in [3,6,34] else -27.5
	else:
		levels_db[&"air"] = -32.0 if weather == 5 or quiet else -28.0
	if wet:
		levels_db[&"rain"] = (-22.5 if weather == 3 else -25.0) - (8.5 if indoor else 0.0)
	return levels_db

func _sound(emit:Callable, name:StringName, db:float, pitch:float = 1.0, spread:float = .08):
	emit.call(name, pitch * rng.randf_range(1.0 - spread,1.0 + spread), db + rng.randf_range(-1.5,.4))

func _ball(emit:Callable, db:float):
	match area:
		9: _sound(emit, &"racket", db, 1.08)
		10,11: _sound(emit, &"kick_ball", db)
		16: _sound(emit, &"ball", db, 1.33)
		_: _sound(emit, &"ball", db)

func _step(emit:Callable):
	left_foot = not left_foot
	var side := .955 if left_foot else 1.032
	if not Book.inside and (Book.hero.board or Book.hero.ride == 2):
		_sound(emit, &"wheel", -23.5, side)
	elif not indoor and wet:
		_sound(emit, &"wet", -22.5, side)
	elif not indoor and (area in GREEN or weather == 5 or area == 34):
		_sound(emit, &"grass", -22.0, side * (.75 if weather == 5 else 1.0))
	elif indoor or area in [13,20]:
		_sound(emit, &"floor", -21.5 if court else -25.0, side)
		if court and rng.randf() < .20: _sound(emit, &"squeak", -32.0, side)
	else:
		_sound(emit, &"sole", -23.5, side)

func cue(name:StringName, emit:Callable):
	match name:
		&"step": _step(emit)
		&"ball": _ball(emit,-17.5)
		&"page", &"shutter": _sound(emit,name,-18.0)
		&"chalk", &"squeak": _sound(emit,name,-25.0)
		&"drop": _sound(emit,name,-25.0,1.0,.24)

func advance(delta:float, emit:Callable):
	if wet:
		weather_in -= delta
		if weather_in <= 0.0:
			_sound(emit, &"drop", -34.0 if indoor else -29.5, .84 if indoor else 1.0, .28)
			weather_in = rng.randf_range(1.1,4.7)
		if weather == 3:
			rumble_in -= delta
			if rumble_in <= 0.0:
				_sound(emit, &"thunder", -28.0 if indoor else -22.0)
				rumble_in = rng.randf_range(24,52)
	detail_in -= delta
	if detail_in > 0.0: return
	detail_in = rng.randf_range(6.0,13.5)
	if court and not quiet:
		# 运球由回弹间隔和衰减组成，远处球场只留下较弱的击球声。
		var distant := 0.0 if indoor else -5.0
		if rebounds > 0:
			rebounds -= 1
			_ball(emit, -31.5 + rebounds * 2.4 + distant)
			if rebounds > 0: detail_in = rng.randf_range(.24,.37)
		elif previous_detail == &"ball" and indoor and rng.randf() < .57:
			_sound(emit, &"squeak", -33.0)
			previous_detail = &"squeak"
		else:
			_ball(emit, -25.0 + distant)
			previous_detail = &"ball"
			if area in [14,18]:
				rebounds = rng.randi_range(1,2)
				detail_in = rng.randf_range(.40,.59)
	elif classroom or (indoor and area == 15):
		if previous_detail == &"page" and classroom and Book.today.school and Book.hero.time < 900:
			_sound(emit, &"chalk", -31.0)
			previous_detail = &"chalk"
		else:
			_sound(emit, &"page", -24.0, 1.0, .18)
			previous_detail = &"page"
	elif indoor:
		if vinyl:
			_sound(emit, &"clock", -37.0, .72, .24)
			detail_in = rng.randf_range(2.1,8.9)
		elif area == 23 and floor_id == 1:
			_sound(emit, &"clock", -31.0, .82)
		elif not quiet and area in [17,25,30,32]:
			_sound(emit, &"floor", -34.0, .91)
	elif area in SHORE and (wet or not night or rng.randf() < .48):
		_sound(emit, &"wave", -24.0 if area in [3,6,34] else -29.0, .93, .21)
		detail_in = rng.randf_range(3.1,8.6)
	elif not wet and season != 1 and weather != 5:
		if night and (season in [2,3] or Book.today.month == 9):
			_sound(emit, &"cricket", -35.0, .93, .1)
			detail_in = rng.randf_range(2.35,6.4)
		elif not night and (area in GREEN or area in [-1,17,22,23,24,29]):
			_sound(emit, &"bird", -32.0, .90, .25)
			detail_in = rng.randf_range(7.1,17.0)
