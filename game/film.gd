extends RefCounted

const Shots = preload("res://game/film_shots.gd")
const LENGTH = [10.8, 9.6, 11.4]
const TITLES = [
	["搬家前夜", "Moving eve"],
	["九月的枫木镇", "Maplewood in September"],
	["第一天", "The first day"]
]
# Each cut gives the reader two complete lines, including when playback is paused.
const LINES = [
	[
		["搬家前的最后一晚，爸爸刚要封箱，妹妹喊了声「等等！」", "Dad’s taping up the last box. Your sister calls out, “Wait!”"],
		["她从箱底摸出一只信封。里面是一张旧车票。", "She pulls out an envelope. Inside is an old bus ticket."]
	],
	[
		["「你看，背面有两种笔迹。哪一行是你写的？」", "“Look, two kinds of handwriting. Which line is yours?”"],
		["七岁那年，你和莉莉一人写了半句。", "You and Lily were seven. You each wrote half of a promise."]
	],
	[
		["「以后也要……」「……一起回家。」", "“Let’s always…”  “…walk home together.”"],
		["你又想起湖边的风，还有铁盒盖合上的那声轻响。", "You feel the lake breeze again. Hear the tin click shut."]
	],
	[
		["九月，枫木镇。", "September. Maplewood."],
		["隔着车窗，你先认出了钟楼顶上的那片金叶子。", "Through the window you spot the clock tower’s gold leaf."]
	],
	[
		["搬家的车路过了明天要去的学校。", "The moving van passes your new school."],
		["爸爸放慢车速。你把口袋里的旧车票捏得发皱。", "Dad slows down. You crumple the old ticket in your pocket."]
	],
	[
		["「要不要进去看看？」你摇摇头。", "“Want a look inside?” You shake your head."],
		["你只认得球场旁的那棵树。", "The tree by the court is all you recognize."]
	],
	[
		["隔着铁门，你看见了莉莉。她也看见了你。", "Through the gate you spot Lily. She sees you too."],
		["她手抬到一半，又塞回了衣兜。", "She half waves, then stuffs her hand in her pocket."]
	],
	[
		["那天夜里，新卧室的手机响了一声。", "That night, in your new room, your phone lights up."],
		["「蓝色的十七号柜。明天自己去看。」", "“Blue locker. Number seventeen. See for yourself tomorrow.”"]
	],
	[
		["你打了一大段话，最后只回了句「好」。", "You type a long reply. In the end you send just “OK”."],
		["楼下，妈妈已经把闹钟拨到七点。", "Downstairs, Mom sets the alarm for seven."]
	]
]

var app
var _stage: Control
var _clock: Tween
var _last_press := -1000

func setup(owner):
	app = owner

func _mount(key: String, shots) -> Control:
	var layer := Control.new()
	layer.name = key
	layer.size = Vector2(1280, 720)
	layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	layer.clip_contents = true
	app.ui.add_child(layer)
	_stage = layer
	layer.draw.connect(shots.paint.bind(layer))
	layer.tree_exiting.connect(_release.bind(layer), CONNECT_ONE_SHOT)
	_clock = layer.create_tween()
	return layer

func _release(layer: Control):
	if layer != _stage: return
	_stage = null
	if _clock and _clock.is_valid(): _clock.kill()
	_clock = null
	if layer.name == &"OpeningFilm":
		app.chapter = 0
		app.background.scale = Vector2.ONE
		if app.effects.mode == "off": app.effects.mode = layer.get_meta("previous_mode")

# Inserted behind the existing shade, heading and menu. The gate is still the backdrop.
func title():
	if is_instance_valid(_stage): return
	var shots := Shots.new(-1, app.background)
	var layer := _mount("TitleFilm", shots)
	_last_press = -1000
	_clock.set_loops()
	_clock.tween_method(shots.title_frame.bind(layer), 0.0, 120.0, 120.0)

func open(index: int):
	if index >= 3:
		if app.screen == "cinema": app.enroll()
		return
	if index < 0: return
	app.clear("cinema")
	app.chapter = index
	var shots := Shots.new(index, app.background)
	var layer := _mount("OpeningFilm", shots)
	layer.set_meta("previous_mode", app.effects.mode)
	app.effects.mode = "off"
	app.back_action = _skip.bind(layer)
	Music.scene([3, 0, 1][index])
	Music.fx(4)

	var strip = app.rect(layer, Vector2(32,23), Vector2(0,54), Color("25162ade"))
	app.rect(layer, Vector2(32,23), Vector2(5,54), Color("ffbf64"))
	var tag = app.text(layer, "%02d / 03   ·   "%(index + 1) + Book.word(TITLES[index]), 21, Color("ffe4a2"))
	tag.position = Vector2(54, 35)
	strip.size.x = tag.get_combined_minimum_size().x + 42
	var skip = app.action(layer, app.local("跳过片头", "Skip"), _skip.bind(layer))
	skip.position = Vector2(1096, 24)
	skip.size = Vector2(148, 56)
	var first = app.text(layer, "", 27, app.PAPER)
	var second = app.text(layer, "", 25, Color("f4ccae"))
	first.position = Vector2(52, 585)
	second.position = Vector2(52, 638)
	var pause = app.action(layer, app.local("暂停", "Pause"), Callable())
	pause.position = Vector2(930, 606)
	pause.size = Vector2(118, 60)
	pause.pressed.connect(_pause.bind(layer, pause))
	var label = app.local("下一幕  ▶", "Next  ▶") if index < 2 else app.local("入学登记", "Enroll")
	var forward = app.action(layer, label, _advance.bind(layer), true)
	forward.position = Vector2(1062, 606)
	forward.size = Vector2(174, 60)

	var frame := _tick.bind(layer, shots, first, second)
	frame.call(0.0)
	_clock.tween_method(frame, 0.0, LENGTH[index], LENGTH[index])
	_clock.tween_callback(_next.bind(layer))

func _tick(t: float, layer: Control, shots, first: Label, second: Label):
	if layer != _stage: return
	var beat: int = shots.frame(layer, t, LENGTH[app.chapter])
	if beat >= 0:
		var pair: Array = LINES[app.chapter * 3 + beat]
		first.text = Book.word(pair[0])
		second.text = Book.word(pair[1])

func _pause(layer: Control, button: Button):
	if layer != _stage: return
	if _clock.is_running():
		_clock.pause()
		button.text = app.local("继续", "Resume")
	else:
		_clock.play()
		button.text = app.local("暂停", "Pause")

func _skip(layer: Control):
	if layer == _stage and app.screen == "cinema": app.enroll()

func _advance(layer: Control):
	if layer != _stage: return
	var now := Time.get_ticks_msec()
	if now - _last_press < 240: return
	_last_press = now
	_next(layer)

func _next(layer: Control):
	if layer != _stage or app.screen != "cinema": return
	open(app.chapter + 1)
