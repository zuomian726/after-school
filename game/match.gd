extends Node2D

signal complete(score:int,total:int)
signal changed

const Arena = preload("res://game/sports_arena.gd")
const View = preload("res://game/sports_view.gd")
const LIMIT := 12.0
const HOOP := Vector2(568,175)
const NET := 320.0
const END_ZONE := 552.0
const DASH_REST := 1.85
enum { BASKET, VOLLEY, SOCCER, FOOTBALL, TENNIS }

var sport:int
var mode:int
var avatar:Texture2D
var students:Texture2D
var total := 3
var turn := 0
var score := 0
var strength := 0.0
var difficulty := 0.0
var tactic := 0
var specialty := 0
var opponent := 0
var message := ""
var phase := ""
var defense := false
var active := false:
	set(value):
		if active == value: return
		active = value and not ended
		if not active:
			pointer = Vector2.INF
			touch_id = -1
		else:
			if not started and phase == "incoming": _impact(ball)
			started = true
		if is_instance_valid(view): view.queue_redraw()
		_special_label()

var started := false
var ended := false
var view
var age := 0.0
var wait := 0.0
var cooldown := 0.0
var burst := 0.0
var recovery := 0.0
var switch_lock := 0.0
var point := Vector2.ZERO
var mate := Vector2.ZERO
var rival := Vector2.ZERO
var runner := Vector2.ZERO
var pointer := Vector2.INF
var touch_id := -1
var aim := -1
var side_target := -1.0
var goal := 175.0
var goalie := 175.0
var power := 0.0
var teammate_controls := false
var rival_swapped := false
var wing := -1
var passes := 0
var assist := 0.0
var returns := 0
var rebound_used := false
var steps := 0.0
var dribble := 0.0
var planted := 0.0
var dodge := 0.0
var dodge_dir := 1.0
var input_buffer := -1
var input_left := 0.0
var jump := 0.0
var swing := 0.0
var rival_swing := 0.0
var mate_swing := 0.0
var verdict := ""
var won := false
var feedback := ""
var feedback_left := 0.0
var spark := Vector2.ZERO
var flash := 0.0

# 所有跑位、抢断和落点判定都在地面坐标完成。高度只参与球路、触球和投影。
var ball := Vector2.ZERO
var ground := Vector2.ZERO
var height := 0.0
var start := Vector2.ZERO
var landing := Vector2.ZERO
var flight := 0.0
var duration := 0.0
var lift := 0.0
var curl := 0.0
var z0 := 0.0
var z1 := 0.0
var shot_error := 0.0
var release_window := .0
var keeper_passed := false
var quality := 0.0
var receiver_ready := false
var target_lane := 175.0
var rng := RandomNumberGenerator.new()

# Local to this fixture. The league result still counts regulation points.
const SPECIAL_BOX := Rect2(484,28,149,32)
const SPECIALS := [
	["空中接力","Alley-oop"],["飞身救球","Dive"],["旋风射门","Curl shot"],
	["二段突进","Double cut"],["网前短球","Drop shot"]
]
var combo := 0
var arcade_score := 0
var award := 0
var award_time := 0.0
var charge := 3
var spent := false
var hot := 0.0
var cut_again := false
var charged_ball := false
var special_button:Button

func move_name() -> String:
	return Book.pick("追身封堵","Chase down") if defense else Book.word(SPECIALS[sport])

func _special_label():
	if not is_instance_valid(special_button):return
	special_button.text="Q  "+move_name()+"  "+("%d/3"%charge if not spent else Book.pick("已用","Used"))
	special_button.disabled=spent or charge<3 or wait>0
	special_button.accessibility_name=special_button.text
	special_button.accessibility_description=Book.pick("按 Q 或点按释放。配合、精准触球和得分可充能，每回合限一次。","Press Q or tap. Teamwork, precise hits and points refill the gauge. Once per play.")
	special_button.tooltip_text=special_button.accessibility_description
	special_button.modulate=Color.WHITE if active else Color("cfc7cf")

func _install_special(typeface:Font):
	special_button=Button.new()
	special_button.name="ArcadeMove"
	special_button.focus_mode=Control.FOCUS_NONE
	special_button.position=SPECIAL_BOX.position
	special_button.custom_minimum_size=SPECIAL_BOX.size
	special_button.size=SPECIAL_BOX.size
	special_button.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
	special_button.add_theme_font_override("font",typeface)
	special_button.add_theme_font_size_override("font_size",11)
	for state in ["normal","hover","pressed","disabled"]:
		var skin=StyleBoxFlat.new()
		skin.bg_color=Color("363052") if state=="disabled" else Color("49dce5") if state=="pressed" else Color("ffdf76") if state=="hover" else Color("ffcf46")
		skin.set_border_width_all(2)
		skin.border_color=Color("191633")
		special_button.add_theme_stylebox_override(state,skin)
		var suffix="" if state=="normal" else "_"+state
		special_button.add_theme_color_override("font"+suffix+"_color",Color("fff4d2") if state=="disabled" else Color("191633"))
	special_button.pressed.connect(act.bind(3))
	add_child(special_button)

func _chain(value:int):
	combo+=1
	award=value*mini(combo,8)
	arcade_score+=award
	award_time=.78
	charge=mini(3,charge+1)
	Music.note(mini(combo,7)*2,1,-16)
	_special_label()

func _special():
	if spent or charge<3:return
	if defense:
		if phase not in ["carry","rival_pass"]:return
		hot=.88
		burst=.34
		recovery=0
		pointer=ground.clamp(Vector2(54,88),Vector2(563,261))
		_tip("追上持球人，进圈抢断！","Chase down! Steal inside the ring.",.88)
	elif net_sport():
		if phase not in ["incoming","bounce","set"]:return
		if sport==VOLLEY:
			hot=3.4
			burst=.39
			pointer=landing
			_tip("飞身追球，等金圈亮起再接！","Dive! Tap on gold to save it.",1.1)
		else:
			hot=2.25
			_tip("短球已备好，选边抽击。高吊仍打后场。","Aim and drive short, or lob deep.",1.35)
	elif phase!="carry":return
	elif sport==BASKET:
		var target=Vector2(520,175+aim*18)
		_launch("alley",target,clampf(point.distance_to(target)/198.0+.42,1.22,2.45),37,42)
		hot=duration
		swing=.25
		burst=.38
		_message(Book.pick("空接！跑到篮下金圈，球落下时按投篮。","Alley-oop! Reach gold and shoot as the ball drops."))
	elif sport==SOCCER:
		hot=1.6
		_tip("选好球门一角，蓄力条进入金区时射门。","Pick a corner. Shoot in gold for curl!",1.55)
	else:
		hot=1.25
		cut_again=true
		dodge=.22
		dodge_dir=1 if point.y<175 else -1
		burst=.32
		_tip("第一步！黄条亮时按突破，反向切入。","First step! Cut on gold to reverse.",1.14)
	spent=true
	charge=0
	_special_label()
	_impact(point-Vector2(0,22),false)
	Music.cue(&"squeak")
	Music.note(12,1,-13)

func _alley_finish():
	if flight<.65 or zone_distance(landing)>44:
		_tip("跑进金圈，等球落到手边","Reach the ring, then time the catch")
		return
	ground=point+Vector2(10,0)
	height=39
	ball=ground-Vector2(0,height)
	jump=.5
	swing=.45
	shot_error=0
	release_window=.17
	charged_ball=true
	_launch("shot",HOOP,.29,56,11)
	_chain(65)
	_impact(ball)
	_tip("空接重扣！","Alley-oop slam!")

func prepare(index:int,variant:int,texture:Texture2D,league=false):
	sport = index
	mode = variant
	total = 3 if mode == 0 else 7
	tactic = int(Book.hero.tactic[sport])
	specialty = int(Book.hero.specialty[sport])
	avatar = texture
	position = Vector2(0,48)
	scale = Vector2(2,2)
	strength = .28 + Book.hero.energy * .001 + Book.hero.mood * .001 + minf(.2,Book.hero.skills[sport] * .02)
	strength+=minf(.025,Book.hero.together.skills[1]*.003)
	if sport==0 and Book.hero.together.stories[0].outcome in [1,2]:strength+=.025
	for who in Book.db.teams[sport].players: strength += minf(.04,Book.hero.bond[who] * .005)
	for stat in Book.db.teams[sport].focus: strength += minf(.04,Book.hero.attributes[stat] * .003)
	var stage:int = Book.hero.league[Book.today.grade * 5 + sport]
	difficulty = .07 + .045 * stage if league else 0.0
	opponent = 4 if Book.today.grade == 4 else mini(stage,3) if league else (Book.hero.day+sport+1)%4
	if tactic == (opponent + sport + Book.today.grade) % 3: strength += .05
	strength += Book.hero.position[sport] * .02 + (.04 if specialty else 0.0) - difficulty
	rng.randomize()
	if mode != 3:
		students = load("res://art/cast.png")
		var font:Font = get_parent().get_theme_default_font() if get_parent() is Control else Book.body_font()
		var floor_art = Arena.new()
		floor_art.setup(sport,font)
		add_child(floor_art)
		view = View.new()
		view.setup(self,font)
		add_child(view)
		_install_special(font)
	begin()

func _exit_tree():
	active = false
	ended = true

func net_sport() -> bool:
	return sport in [VOLLEY,TENNIS]

func begin():
	if ended: return
	while turn < total and (mode == 3 or (mode == 2 and turn not in [2,5,6])):
		if rng.randf() < minf(.94,strength): score += 1
		turn += 1
	if turn >= total:
		ended = true
		active = false
		complete.emit(score,total)
		return
	hot=0
	spent=false
	charged_ball=false
	cut_again=false
	award_time=0
	age = 0
	wait = 0
	cooldown = 0
	burst = 0
	dodge = 0
	switch_lock = 0
	recovery = 0
	steps = 0
	dribble = 0
	planted = 0
	input_buffer = -1
	jump = 0
	swing = 0
	rival_swing = 0
	mate_swing = 0
	flash = 0
	feedback_left = 0
	feedback = ""
	verdict = ""
	teammate_controls = false
	rival_swapped = false
	rebound_used = false
	passes = 0
	assist = 0
	returns = 0
	aim = -1 if turn % 2 == 0 else 1
	wing = -1 if turn % 3 != 1 else 1
	pointer = Vector2.INF
	touch_id = -1
	side_target = -1
	goal = 175
	goalie = 175
	power = .5 + .5 * sin(-.9)
	defense = mode > 0 and turn % 2 == 1 and not net_sport()
	point = Vector2(180 if net_sport() else 227,175)
	mate = Vector2(252 if net_sport() else 345,175 + wing * 62)
	rival = Vector2(492 if net_sport() else 463,175 - wing * 14)
	runner = Vector2(392,175 + wing * 67)
	if defense: mate = Vector2(172,175 + wing * 66)
	phase = "carry"
	flight = 0
	if net_sport():
		serve()
		if active: _impact(ball)
	else:
		_hold_ball(0)
		_guide()
	view.reset_poses()
	_special_label()

func _message(text:String):
	message = text
	changed.emit()

func _guide():
	if defense:
		_message(Book.pick("迎上持球人，进金圈抢断。E 换人封堵传球。","Close in and steal in gold. Switch to cut off a pass."))
	elif sport == FOOTBALL and passes > 0:
		_message(Book.pick("接稳了！向右冲线，贴近防守时按突破变向。","Caught! Run right. Cut past the last defender."))
	else:
		_message(Book.word(Book.db.teams[sport].hint))

func _tip(zh:String,en:String,time:float = .72):
	feedback = Book.pick(zh,en)
	feedback_left = time

func _impact(pos:Vector2,sound:bool = true):
	spark = pos
	flash = .23
	if sound: Music.cue(&"ball")

func finish(win:bool,reason:String = ""):
	if wait > 0 or ended: return
	wait = .9
	turn += 1
	won = win
	if win:
		score += 1
		_chain(100)
	else:
		combo=0
		charge=mini(3,charge+1)
		award_time=0
	_special_label()
	verdict = reason
	if verdict.is_empty():
		verdict = Book.pick("拿下这一分","Point won") if win else Book.pick("对手得分","Rival point")
	if win: Music.fx(1)
	_message(verdict + (Book.pick("  ·  我方得分","  ·  Our point") if win else Book.pick("  ·  对方得分","  ·  Rival point")))

func _input(event):
	# 手指从场内滑到下方按钮后抬起，GUI 可能会消费释放事件。
	if event is InputEventScreenTouch and not event.pressed and event.index == touch_id:
		touch_id = -1

func _notification(what:int):
	if what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		pointer = Vector2.INF
		touch_id = -1

func _unhandled_input(event):
	if not active or ended or wait > 0: return
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_SPACE: act(0)
			KEY_E: act(1)
			KEY_SHIFT: act(2)
			KEY_Q: act(3)
			_: return
	elif event is InputEventScreenTouch:
		if event.pressed and SPECIAL_BOX.has_point(get_global_transform_with_canvas().affine_inverse()*event.position):
			act(3)
		elif event.pressed and touch_id == -1:
			if not _target(event.position): return
			touch_id = event.index
		elif not event.pressed and touch_id == event.index: touch_id = -1
		else: return
	elif event is InputEventScreenDrag and event.index == touch_id:
		if not _target(event.position): return
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if not _target(event.position): return
	elif event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
		if not _target(event.position): return
	else: return
	get_viewport().set_input_as_handled()

func _target(screen_pos:Vector2) -> bool:
	var local := get_global_transform_with_canvas().affine_inverse() * screen_pos
	if not Rect2(0,0,640,302).has_point(local): return false
	if net_sport() and local.x > NET and local.y >= 60:
		aim = -1 if local.y < 175 else 1
	elif sport == SOCCER and not defense and local.x >= 554:
		side_target = clampf(local.y,132,218)
		goal = side_target
	else:
		pointer = local.clamp(Vector2(54,88),Vector2(303 if net_sport() else 563,261))
		side_target = -1
		if absf(pointer.y - point.y) > 3: aim = int(signf(pointer.y - point.y))
	return true

func _process(delta:float):
	if not active or ended or not is_inside_tree(): return
	if wait > 0:
		wait = maxf(0.0,wait - delta)
		if wait <= 0: begin()
		if not ended: view.queue_redraw()
		return
	var dir := Vector2(
		int(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)) - int(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)),
		int(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN)) - int(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP))
	).normalized()
	if dir != Vector2.ZERO:
		pointer = Vector2.INF
		side_target = -1
		if dir.y != 0: aim = int(signf(dir.y))
	# 小步推进，避免冲刺穿过防守人，或慢帧跳过网口、篮圈和门线。
	var remaining := minf(delta,LIMIT - age + .001)
	while remaining > .000001 and wait <= 0:
		var dt := minf(remaining,1.0/90.0)
		remaining -= dt
		_tick(dt,dir)
	view.update_poses(delta)
	view.queue_redraw()

func _tick(dt:float,dir:Vector2):
	age += dt
	if age >= LIMIT - .000001:
		age = LIMIT
		finish(defense,Book.pick("时间到","Time up"))
		return
	hot=maxf(0,hot-dt)
	award_time=maxf(0,award_time-dt)
	cooldown = maxf(0,cooldown - dt)
	burst = maxf(0,burst - dt)
	assist = maxf(0,assist - dt)
	recovery = maxf(0,recovery - dt)
	switch_lock = maxf(0,switch_lock - dt)
	feedback_left = maxf(0,feedback_left - dt)
	dodge = maxf(0,dodge - dt)
	flash = maxf(0,flash - dt)
	jump = maxf(0,jump - dt)
	swing = maxf(0,swing - dt)
	mate_swing = maxf(0,mate_swing - dt)
	rival_swing = maxf(0,rival_swing - dt)
	_move(dt,dir)
	if sport == SOCCER: _keeper_step(dt)
	if phase == "carry":
		_carry(dt)
	else:
		flight = minf(1.0,flight + dt / duration)
		ground = trajectory(flight)
		height = elevation(flight)
		ball = ground - Vector2(0,height)
		_flight_step(dt)

func _move(dt:float,dir:Vector2):
	var speed := (193.0 if tactic == 0 else 165.0) + strength * 19
	if burst > 0: speed *= 1.93
	if recovery > 0 and defense: speed *= .62
	if dodge > 0: speed *= 1.18
	var destination := point + dir * 90 if pointer == Vector2.INF else pointer
	var previous := point
	point = point.move_toward(destination,dt * speed)
	if dodge > 0:
		point += Vector2(132,dodge_dir * 108) * dt
	point = point.clamp(Vector2(54,88),Vector2(303 if net_sport() else 563,261))
	if pointer == point: pointer = Vector2.INF
	var distance := point.distance_to(previous)
	planted = planted + dt if distance < .01 else 0.0
	steps += distance
	if steps > 52:
		steps -= 52
		Music.cue(&"step")
	if sport == SOCCER and side_target < 0:
		goal = clampf(175 + (point.y - 175) * .61,132,218)
	if phase == "carry": power = .5 + .5 * sin(age * 3.65 - .9)

func _dash():
	if cooldown > 0: return
	cooldown = DASH_REST
	burst = .46 if tactic == 0 else .34
	if specialty == 1 and not defense and phase == "carry" and sport in [BASKET,SOCCER]:
		dodge = .22
		dodge_dir = -1.0 if point.y < rival.y else 1.0
		_tip("变向甩开防守","Cut past the marker")
	if sport in [BASKET,VOLLEY]: Music.cue(&"squeak")
	else: Music.cue(&"step")

func act(button:int):
	if wait > 0 or not active or ended or button not in [0,1,2,3]: return
	if button==3:
		_special()
		return
	if button == 2:
		_dash()
		return
	if defense:
		_defend(button)
	elif net_sport():
		_net_action(button)
	elif phase=="alley" and button==0:
		_alley_finish()
	elif phase == "rebound" and button == 0:
		if flight >= .58 and zone_distance(landing) <= 37:
			receiver_ready = true
			_tip("卡位等球","Box out")
		else: _tip("跑进篮板圈","Chase the rebound")
	elif phase == "pass" and sport == FOOTBALL and button == 0:
		if flight >= catch_window():
			receiver_ready = true
			mate_swing = .38
			_tip("双手迎球","Hands ready")
		else: _tip("等球进入金区","Wait for gold")
	elif phase == "carry":
		if button == 1: _pass()
		elif sport == BASKET: _shoot()
		elif sport == SOCCER: _kick()
		elif sport==FOOTBALL and cut_again and hot>0:
			if hot>.87:
				_tip("等第一步落地","Wait for the first step",.32)
				return
			cut_again=false
			dodge_dir=-dodge_dir
			dodge=.39
			burst=.38
			recovery=.68
			_chain(35)
			_impact(point,false)
			_tip("二段突进！","Double cut!")
		elif sport == FOOTBALL and dodge <= 0 and recovery <= 0:
			dodge = .31 if specialty == 1 else .21
			recovery = 1.25
			dodge_dir = -1.0 if point.y < rival.y else 1.0
			if point.y < 119 or point.y > 231: dodge_dir = signf(175 - point.y)
			_tip("转身突破" if specialty == 1 else "变向突破","Spin move" if specialty == 1 else "Cut inside")
			Music.cue(&"step")

func _hold_ball(dt:float):
	var carrier := rival if defense else point
	var side := -1 if defense else 1
	var before := dribble
	dribble = fmod(dribble + dt * (2.65 if burst > 0 else 1.83),1.0)
	if sport == BASKET:
		height = 6 + 15 * 4 * dribble * (1.0 - dribble)
		if dribble < before: Music.cue(&"ball")
	elif sport == SOCCER: height = 6 + 2 * sin(age * 11)
	else: height = 18
	ground = carrier + Vector2(side * (14 if sport != FOOTBALL else 9),0)
	ball = ground - Vector2(0,height)

func _launch(kind:String,dest:Vector2,seconds:float,end_height:float,arc:float,bend:float = 0.0):
	start = ground
	landing = dest
	phase = kind
	duration = seconds
	flight = 0
	z0 = height
	z1 = end_height
	lift = arc
	curl = bend

func trajectory(t:float) -> Vector2:
	return start.lerp(landing,t) + Vector2(0,4.0 * t * (1.0-t) * curl)

func elevation(t:float) -> float:
	return lerpf(z0,z1,t) + 4.0 * t * (1.0-t) * lift

func _carry(dt:float):
	if defense:
		rival = rival.move_toward(Vector2(74,175 + 61 * sin(age * 2.7 + wing)),(99 + difficulty * 100) * dt)
		runner = runner.move_toward(Vector2(rival.x - 52,175 + wing * 66),dt * 104)
		mate = mate.move_toward(Vector2(maxf(95,rival.x - 110),runner.y),dt * (112 if tactic == 1 else 82))
		_hold_ball(dt)
		if rival.x <= 97:
			finish(false,Book.pick("对手突破底线","They broke through"))
		elif not rival_swapped and rival.x < 352 and point.distance_to(rival) > 58:
			_launch("rival_pass",runner,.61,12,13 if sport != SOCCER else 3)
			_impact(ball)
			_message(Book.pick("切入虚线，在球身边按抢断。","Cut into the lane. Steal as the ball passes."))
		return
	var line := 175 + wing * (71 if tactic != 1 else 52)
	var lead := 158 if sport == FOOTBALL else 116
	var lane := Vector2(minf(523,point.x + lead),line)
	mate = mate.move_toward(lane,dt * (179 if tactic == 1 else 128))
	var speed := 76.0 + difficulty * 101.0 + turn * 1.7
	if mate.distance_to(rival) < 32: speed *= .46
	rival = rival.move_toward(point + Vector2(7,0),dt * speed)
	_hold_ball(dt)
	if sport == FOOTBALL and point.x >= END_ZONE:
		_impact(point)
		finish(true,Book.pick("达阵！","Touchdown!"))
	elif point.distance_to(rival) < 18 and burst <= 0 and dodge <= 0 and assist < 1.14:
		_impact(ball)
		finish(false,Book.pick("被截停，试试传球或冲刺","Stopped! Try passing or dashing"))

func steal_range() -> float:
	return 39.0 + (9 if hot>0 and defense else 0) + 11 * strength + (7 if burst > 0 else 0)

# 俯视球场纵向压缩，与场上触球圈使用相同比例。
func zone_distance(target:Vector2) -> float:
	return ((point-target)*Vector2(1,1.25)).length()

func _defend(button:int):
	if button == 1:
		if switch_lock > 0: return
		_swap()
		switch_lock = .36
		_tip("换防","Switched")
		return
	if recovery > 0: return
	var dist := zone_distance(ground)
	var radius := steal_range() * (.86 if phase == "rival_pass" else 1.0)
	swing = .26
	if dist <= radius:
		if dist<radius*.65 or phase=="rival_pass":_chain(45)
		_impact(ball)
		finish(true,Book.pick("断下传球","Intercepted") if phase == "rival_pass" else Book.pick("抢断成功","Clean steal"))
	else:
		recovery = .44
		_tip("够不到，再靠近些","Get closer")

func _swap():
	var old := point
	point = mate
	mate = old
	teammate_controls = not teammate_controls
	pointer = Vector2.INF
	side_target = -1
	planted = 0
	burst = 0
	dodge = 0
	steps = 0
	view.reset_poses()

func catch_window() -> float:
	return .66 - (.16 if specialty == 2 else 0.0) - (.10 if tactic == 1 else 0.0) - strength * .05

func _pass():
	if sport == FOOTBALL and passes > 0:
		_tip("只能前传一次，向右冲线","One forward pass. Run right!")
		return
	if point.distance_to(mate) < 22:
		_tip("等队友拉开距离","Let your teammate move clear")
		return
	receiver_ready = false
	var deep := sport == FOOTBALL
	var travel := .96 if deep else clampf(point.distance_to(mate) / 376,.31,.64)
	var reach := 101.0 if deep and tactic == 2 else 61.0 if deep else 33.0
	var dest := Vector2(minf(mate.x + reach,543),mate.y)
	if deep: dest.y = clampf(dest.y + wing*10,95,255)
	_launch("pass",dest,travel,7 if sport == SOCCER else 18,41 if deep else 4 if sport == SOCCER else 17)
	swing = .25
	_impact(ball)
	_message(Book.pick("球进入金区时按接球，再冲过右侧红线。","Catch in gold, then cross the right goal line.") if deep else Book.pick("跟进接应，接球后切换到队友。","Follow the pass. Control goes to the receiver."))

func window_size() -> float:
	if phase in ["shot","swish"]: return release_window
	var pressure := clampf(1 - point.distance_to(rival)/85,0,1)
	var bonus := .048 if tactic == 2 else .0
	if specialty == 2 and planted >= .25: bonus += .057
	if assist > 0: bonus += .055 if tactic == 1 else .029
	return clampf(.104 + strength * .063 + (point.x-235) * .00034 + bonus - pressure * .103,.049,.30)

func _shoot():
	charged_ball=false
	release_window = window_size()
	shot_error = (power - .68) / release_window
	var miss := clampf(shot_error,-2.0,2.0)
	var target := HOOP if absf(shot_error) <= 1 else HOOP + Vector2(miss*10,0)
	height = 33
	ground = point + Vector2(11,0)
	ball = ground - Vector2(0,height)
	_launch("shot",target,.40 + point.distance_to(HOOP) / (920 if tactic == 2 else 735),56,42)
	jump = .46
	swing = .34
	_impact(ball,false)
	_message(Book.pick("看篮圈，没进就追篮板。","Watch the rim. Chase a miss."))

func _recover():
	_chain(30)
	jump = .39
	phase = "carry"
	_hold_ball(0)
	_impact(ball)
	_tip("抢到篮板","Rebound!")
	_guide()

func _rim():
	_impact(ball)
	if absf(shot_error) <= 1.0:
		if absf(shot_error)<.26 and not charged_ball:_chain(40)
		_launch("swish",HOOP,.22,10,2)
	elif not rebound_used and absf(shot_error) < 2.05:
		rebound_used = true
		receiver_ready = false
		_launch("rebound",Vector2(457,175 + signf(shot_error)*47),.94,7,31)
		_message(Book.pick("追金圈，球落下时按投篮抢篮板。","Reach the ring. Shoot as the rebound drops."))
	else:
		finish(false,Book.pick("力道不足","Short of the rim") if shot_error < 0 else Book.pick("投得太重","Too much power"))

func keeper() -> float:
	return goalie

func _keeper_step(dt:float):
	if phase != "kick":
		goalie = 175 + sin(age*2.45 + turn*.81) * 42
	elif flight * duration > .23:
		var reach := 66.0 + difficulty * 85.0
		goalie = move_toward(goalie,landing.y,dt * reach)

func _kick():
	keeper_passed = false
	var bend := (27.0 if goal < 175 else -27.0) if specialty == 2 else .0
	var time := .15 + point.distance_to(Vector2(592,goal)) / (865 if tactic == 2 else 712)
	if assist > 0: time *= .83 if tactic == 1 else .92
	charged_ball=hot>=.37 and hot<=1.12
	if charged_ball:
		bend=43.0 if goal<175 else -43.0
		time*=.75
		_chain(35)
		_tip("旋风射门！","Cyclone kick!")
	_launch("kick",Vector2(594,goal),time,8,24 if charged_ball else 13 if specialty == 2 else 6,bend)
	swing = .32
	_impact(ball)
	_message(Book.pick("弧线球绕过防守。","Curling around the marker.") if specialty == 2 else Book.pick("射门！","Shot on goal!"))

func serve():
	ground = rival + Vector2(-9,0)
	height = 39 if sport == VOLLEY else 27
	ball = ground - Vector2(0,height)
	rival_swing = .32
	_incoming()
	if returns == 0: _guide()

func _incoming():
	var lane := rng.randf_range(102,247)
	if returns > 0: lane = 112 if point.y > 175 else 238
	var dest := Vector2(rng.randf_range(122,215),lane)
	if sport == TENNIS and returns > 0: dest.x = rng.randf_range(107,173)
	var time := maxf(1.07,1.64 - returns * .105 - difficulty * .76)
	charged_ball=false
	_launch("incoming",dest,time,6,53 if sport == VOLLEY else 31)
	target_lane = trajectory(clampf((NET - start.x) / (landing.x - start.x),0,1)).y
	input_buffer = -1
	side_target = -1
	if returns > 0:
		_message(Book.pick("对方回球！跟上新落点。","Returned! Chase the next ring."))
		_impact(ball)

func reach() -> float:
	var radius := 36.0 + (11 if hot>0 and sport==VOLLEY else 0) + strength * 7 + (10 if tactic == 1 else 0)
	if specialty == 1 and phase != "set": radius += 14
	if phase == "set" and specialty == 2: radius += 7
	return radius

func ready_time() -> float:
	if phase == "set": return .57 if specialty == 2 else .67
	if phase == "bounce": return .0
	return .78 if sport == TENNIS else .79

func can_block() -> bool:
	return sport == VOLLEY and phase == "incoming" and point.x >= 265 and absf(point.y - target_lane) <= reach() and absf(ground.x - NET) < 55

func _net_action(button:int):
	if phase not in ["incoming","bounce","set"]: return
	if sport == VOLLEY and button == 1:
		if phase == "set": return
		if not can_block():
			_tip("到网前，等球越网再拦","Block as it crosses the net")
			return
		jump = .46
		swing = .32
		quality = .94
		_chain(45)
		input_buffer = -1
		_impact(ball)
		_launch("out",Vector2(378,clampf(target_lane + aim*26,101,249)),.43,6,6)
		_message(Book.pick("双手封网！","Blocked at the net!"))
		return
	if flight + .19 / duration < ready_time():
		_tip("稍早，等外圈收拢","Early. Wait for the ring")
		return
	# 提前很短时间按下可预备挥拍；真正触球仍要同时满足位置和时机。
	input_buffer = button
	input_left = .20
	_contact()

func _contact():
	if input_buffer < 0 or flight < ready_time(): return
	var aim_point := ground if phase == "bounce" else landing
	var distance := zone_distance(aim_point)
	if distance > reach() or point.distance_to(ground) > reach() + 9:
		_tip("靠近落点圈","Move inside the ring",.33)
		return
	var ideal := .83 if phase == "set" else .91
	var timing := .35 if phase == "bounce" else absf(flight - ideal) * 3.5
	quality = clampf(1.0 - distance / reach() * .45 - timing,.12,1.0)
	var lob := input_buffer == 1
	input_buffer = -1
	swing = .36
	feedback_left = 0
	if specialty == 1 and phase != "set" and distance > reach()-14:
		_tip("鱼跃救球" if sport == VOLLEY else "滑步救球","Diving save" if sport == VOLLEY else "Sliding return")
	_impact(ball)
	if sport == VOLLEY and phase == "incoming":
		_chain(25)
		_launch("dig",mate,.41,29,29)
		_message(Book.pick("垫起！跑向网前金圈，等二传。","Dig! Move to the gold ring for the set."))
		return
	var spike := sport == VOLLEY
	charged_ball=hot>0 and not lob
	if quality>.78 or charged_ball:_chain(45)
	if spike: jump = .49
	var speed_bonus := (.085 if tactic == 2 else 0.0) + (.087 if specialty == 2 else 0.0)
	var time := (1.04 if lob else .75) - quality * .18 - speed_bonus
	if spike:
		time = maxf(.30,time - .12)
	var target=attack_target(aim,lob)
	if charged_ball:
		time=.34 if spike else .51
		_tip("飞身重扣" if spike else "网前短球","Power spike" if spike else "Drop shot")
	hot=0
	_launch("out",target,time,6,7 if spike else 61 if lob else 21)
	if spike:
		_message(Book.pick("扣向空当！","Spike into space!"))
	elif lob: _message(Book.pick("高吊到底线，准备接回球。","Deep lob. Get ready for the return."))
	else: _message(Book.pick("换边抽击，让对手来回跑。","Alternate corners to stretch your rival."))

func attack_target(side:int,lob:bool = false) -> Vector2:
	var far := 565 if lob or specialty == 2 else 542
	if sport == VOLLEY: far = 558 if tactic == 2 else 518
	elif sport==TENNIS and not lob and (hot>0 or phase=="out" and charged_ball):far=373
	return Vector2(far,175 + side * (72 if specialty == 2 or tactic == 2 else 64))

func _net_step(dt:float):
	if phase == "out":
		var chase := 99.0 + difficulty * 107.0 - minf(24,returns * 7)
		if flight * duration > .082:
			rival = rival.move_toward(landing,dt * chase)
		if flight < 1: return
		if rival.distance_to(landing) <= 27 + difficulty * 22:
			returns += 1
			rival_swing = .36
			_incoming()
		else:
			_impact(ball)
			finish(true,Book.pick("落地得分","Clean winner") if quality < .87 else Book.pick("精准压线","On the line!"))
		return
	if phase == "dig":
		if flight >= 1:
			mate_swing = .32
			_impact(ball)
			_launch("set",set_target(),1.04,19,48)
			_message(Book.pick("在金圈扣球，上下移动或点对场选边。","Spike in gold. Aim up/down or tap their half."))
		return
	if phase == "incoming" and sport == VOLLEY:
		mate = mate.move_toward(Vector2(235,175 + wing * 42),dt*75)
	if input_buffer >= 0:
		input_left -= dt
		if input_left < 0: input_buffer = -1
		else: _contact()
	if flight < 1: return
	if phase == "incoming" and sport == TENNIS:
		_impact(ball)
		_launch("bounce",Vector2(maxf(54,ground.x-49),ground.y),.39,6,16)
		_tip("还有一次挥拍机会","Swing before the second bounce")
	else:
		_impact(ball)
		finish(false,Book.pick("来球落地","Ball down") if phase != "set" else Book.pick("错过二传","Missed the set"))

func set_target() -> Vector2:
	return Vector2(277,175 - wing * 17)

func _flight_step(dt:float):
	if net_sport():
		_net_step(dt)
		return
	match phase:
		"alley":
			if flight>=1:finish(false,Book.pick("错过空接，先到金圈再起跳","Missed alley-oop. Jump inside gold."))
		"rival_pass":
			if flight >= 1:
				var previous := rival
				rival = runner
				runner = previous
				rival_swapped = true
				phase = "carry"
				_hold_ball(0)
				_impact(ball)
				view.reset_poses()
				_guide()
		"pass":
			mate = mate.move_toward(landing,dt * (219 if tactic == 1 else 165))
			# 防守人先读出球方向再回追，初始阵型的前传也有可接窗口。
			var reaction := .38 if sport == FOOTBALL else .105
			if flight * duration >= reaction:
				rival = rival.move_toward(landing,dt * (86 + 64 * difficulty))
			if ground.distance_to(rival) < (13 if tactic == 1 else 19) and height < 28:
				_impact(ball)
				finish(false,Book.pick("传球被截","Pass intercepted"))
			elif flight >= 1:
				_impact(ball)
				if sport == FOOTBALL and not receiver_ready:
					finish(false,Book.pick("没接住，等球进入金区","Incomplete. Catch in gold"))
					return
				_swap()
				passes += 1
				if passes<=2:_chain(50 if sport==FOOTBALL else 25)
				assist = 1.38
				wing = -wing
				phase = "carry"
				_hold_ball(0)
				_tip("传切成功","Pass complete")
				_guide()
		"shot":
			if flight >= 1: _rim()
		"swish":
			if flight >= 1:
				_impact(ball)
				finish(true,Book.pick("空心入网","Nothing but net") if absf(shot_error)<.26 else Book.pick("投篮命中","Basket made"))
		"rebound":
			rival = rival.move_toward(landing,dt * 92)
			if receiver_ready and height <= 35 and zone_distance(landing) <= 37:
				_recover()
			elif flight >= 1:
				if zone_distance(landing) <= 33: _recover()
				else: finish(false,Book.pick("没能拿下篮板","Lost the rebound"))
		"kick":
			if flight < .93 and ground.distance_to(rival) < 17 and height < 20:
				_impact(ball)
				finish(false,Book.pick("射门被封堵","Shot blocked"))
				return
			if ground.x >= 572 and not keeper_passed:
				keeper_passed = true
				if absf(ground.y - goalie) < (11 if charged_ball else 14 if specialty == 2 else 20):
					_impact(ball)
					finish(false,Book.pick("门将扑出","Keeper save"))
					return
			if flight >= 1:
				_impact(ball)
				finish(true,Book.pick("弧线破门","Curled it in") if specialty == 2 else Book.pick("进球！","Goal!"))
