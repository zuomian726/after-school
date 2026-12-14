extends RefCounted

# Anchors in logical 1280 × 720 pixels, measured on the individual panels.
# The sign, click target, E range and return position share the same record.
const GATES=[
	Vector2(694,292),Vector2(656,245),Vector2(923,325),Vector2(625,394),Vector2(663,337),
	Vector2(640,335),Vector2(296,293),Vector2(608,411),Vector2(494,300),Vector2(657,384),
	Vector2(647,452),Vector2(643,451),Vector2(631,302),Vector2(592,419),Vector2(643,397),
	Vector2(640,317),Vector2(649,401),Vector2(266,113),Vector2(642,343),Vector2(476,341),
	Vector2(636,313),Vector2(640,330),Vector2(646,347),Vector2(676,264),Vector2(886,288),
	Vector2(643,259),Vector2(642,354),Vector2(640,394),Vector2(647,372),Vector2(637,324),
	Vector2(638,298),Vector2(538,265),Vector2(633,347),Vector2(638,360),Vector2(632,413)
]
const HALL=Vector2(962,266)
const CLASS=Vector2(1218,186)
const UP=Vector2(1225,173)
const DOWN=Vector2(1105,600)
const FRONT=Vector2(652,673)
const HOME=preload("res://game/home.gd")
var signs:Array=[]

static func outside(area:int) -> Vector2:
	return GATES[area]

static func street_top(area:int) -> float:
	if area==17:return 275.0
	if area in [0,1,3,4,5,6,7,8,9]:return 439.0
	if area in [2,10,11,13,14,15,16,19,20,21,22,27,28,29,32,33,34]:return 513.0
	return 403.0

static func return_to(area:int) -> Vector2:
	if area==17:return Vector2(268,299)
	var gate=outside(area)
	return Vector2(gate.x,clampf(gate.y+161,street_top(area)+36,564))

func mount(app):
	signs.clear()
	if not Book.inside:
		var at=outside(Book.area)
		_add(app,at,return_to(Book.area),Book.pick("进入","Enter"),app.use_object.bind(0),Book.area in [2,6,10,15,21,24,27],true)
		return
	if Book.hero.classroom>=0:
		_add(app,CLASS,Vector2(1189,324),Book.pick("离开","Leave"),app.leave_room,true)
		return
	_add(app,FRONT,Vector2(652,603),Book.pick("离开","Leave"),app.leave_room,false)
	if HOME.at_home():
		if Book.hero.house.floor:
			_add(app,UP,Vector2(1148,405),Book.pick("上楼","Upstairs"),app.home_floor.bind(0),true,true)
		else:
			_add(app,DOWN,Vector2(1018,530),Book.pick("下楼","Downstairs"),app.home_floor.bind(1),true)
	elif Book.area==17:
		_add(app,Vector2(789,307),app.clinic.FEET,Book.pick("医务室","Nurse"),app.clinic.open,true,true)
		_add(app,HALL,Vector2(953,431),Book.pick("去教室","Classrooms"),app.class_list,true,true)

func _add(app,at:Vector2,feet:Vector2,label:String,callback:Callable,left:bool,entering=false):
	callback=_approach.bind(app,feet,label,callback)
	var b=placard(app,app.ui,at,label,callback,left,entering)
	signs.append({"point":at,"feet":feet,"callback":callback,"button":b,"base":b.position})

func _approach(app,feet:Vector2,label:String,callback:Callable):
	if Book.pos.distance_to(feet)<=82:
		app.wayfinder.cancel()
		callback.call()
	else:
		app.wayfinder.to_point(Book.area,Book.hero.classroom if Book.inside else -2,feet,label,callback)

static func placard(app,parent,at:Vector2,label:String,callback:Callable,left:bool,entering:bool) -> Button:
	var b=app.action(parent,label,callback,true)
	b.name="DoorSign"
	# Press and release can span several frames on touch. Start dimming
	# on contact and undo it immediately on drag-out or cancellation.
	b.button_down.connect(func():
		var shade=app.rect(b,Vector2.ZERO,Vector2(1280,720),Color("27162a00"))
		shade.name="Shade"
		shade.position=-b.position
		shade.z_index=7
		shade.create_tween().tween_property(shade,"color:a",.56,.115))
	b.button_up.connect(func():
		var shade=b.get_node_or_null("Shade")
		if shade:shade.queue_free())
	b.add_theme_font_size_override("font_size",19)
	b.custom_minimum_size=Vector2(88,46)
	for state in ["normal","hover","pressed"]:
		var box=app.skin(Color("8c3541") if state=="normal" else Color("b44a39") if state=="hover" else Color("f4be68"),Color("482739"))
		box.content_margin_left=13
		box.content_margin_right=13
		box.content_margin_top=5
		box.content_margin_bottom=5
		b.add_theme_stylebox_override(state,box)
	var width=b.get_combined_minimum_size().x
	var offset=95 if at==FRONT or at==DOWN or at==HALL else 65
	var top=clampf(at.y-25,100,610)
	if at==UP:top=147
	if at==FRONT:top=586
	if at==HALL:top=196
	b.position=Vector2(at.x-offset-width if left else at.x+offset,top).round()
	# A short enamel pointer always points at the actual passage.
	var tip=Control.new()
	tip.mouse_filter=Control.MOUSE_FILTER_IGNORE
	b.add_child(tip)
	tip.draw.connect(func():
		var x=b.size.x if left else 0.0
		var y=roundf(b.size.y*.5)
		var side=1 if left else -1
		for i in 6:
			var pos=Vector2(x+side*i*2-(0 if left else 2),y-11+i*2)
			tip.draw_rect(Rect2(pos,Vector2(2,22-i*4)),Color("482739"))
			if i<4:tip.draw_rect(Rect2(pos+Vector2(0,3),Vector2(2,16-i*4)),Color("ffe2a2") if entering else Color("f5cb79")))
	var hint=app.text(b,"E",16,Color("fff3cb"))
	hint.name="Shortcut"
	hint.add_theme_color_override("font_outline_color",Color("392037"))
	hint.add_theme_constant_override("outline_size",6)
	hint.position=Vector2(width*.5-5,b.custom_minimum_size.y+1)
	hint.hide()
	return b

func nearby() -> int:
	for i in signs.size():
		var sign_record=signs[i]
		if Book.pos.distance_to(sign_record.feet)<=82:return i
	return -1

func tap(app,point:Vector2) -> bool:
	if app.screen!="world":return false
	for record in signs:
		var delta:Vector2=(record.point-point).abs()
		var step=record.point in [FRONT,DOWN]
		var at_door=delta.x<=(81 if step else 61) and delta.y<=(43 if step else 59)
		# Bridge the distance between the painted frame and the arrow tip.
		var hit=Rect2(record.base,record.button.size).grow_individual(16,10,16,10)
		if at_door or hit.has_point(point):
			record.callback.call()
			return true
	return false

func paint(canvas):
	if not Book.inside or Book.hero.classroom>=0:return
	if Book.area==17:hall_door(canvas)
	var path=not HOME.at_home() and canvas.room in [5,6,7,14]
	threshold(canvas,FRONT,path)


static func hall_door(c):
	# A recessed stair door in the oak panelling, with a window looking
	# onto the landing. The brass lever moves when the player approaches.
	var near=Book.pos.distance_to(Vector2(953,431))<102
	var dark=Color("432130")
	var oak=Color("995035")
	var bright=Color("d78245")
	var gold=Color("ffcf70")
	c.draw_set_transform(Vector2(877,102))
	c.draw_rect(Rect2(-7,-2,184,284),dark)
	c.draw_rect(Rect2(-4,2,178,274),oak)
	c.draw_rect(Rect2(4,5,162,271),dark)
	for x in [-4,158]:
		c.draw_rect(Rect2(x,1,16,272),Color("73312a"))
		c.draw_rect(Rect2(x,2,11,270),bright)
		c.draw_rect(Rect2(x+3,3,5,266),oak)
		for y in [11,229,260]:c.draw_rect(Rect2(x-2,y,20,5),gold)
	c.draw_rect(Rect2(-11,-8,192,17),dark)
	c.draw_rect(Rect2(-9,-6,188,10),bright)
	c.draw_rect(Rect2(-7,-5,185,3),gold)
	c.draw_rect(Rect2(16,13,138,258),Color("bb6536"))
	for i in 20:
		var x=19+(i*51)%132
		var y=21+(i*53)%202
		c.draw_rect(Rect2(x,y,2,7+i%5*6),Color("83362769"))
	c.draw_rect(Rect2(29,26,112,118),dark)
	c.draw_rect(Rect2(33,30,104,108),Color("3b555e"))
	for i in 9:
		c.draw_rect(Rect2(34,32+i*11,102,11),Color("446470").lerp(Color("ffc370"),i*.1))
	for i in 7:
		c.draw_rect(Rect2(38+i*13,117-i*9,101-i*13,8),Color("69413a"))
		c.draw_rect(Rect2(38+i*13,117-i*9,101-i*13,3),Color("eab569"))
	for j in 26:
		c.draw_rect(Rect2(40+j*3,110-j*3,7,4),Color("3e2432"))
	for x in [57,108]:c.draw_rect(Rect2(x,30,5,109),dark)
	c.draw_rect(Rect2(61,44,48,29),dark)
	c.draw_rect(Rect2(63,46,44,25),gold)
	c.draw_string(c.font,Vector2(75,66),"2F",HORIZONTAL_ALIGNMENT_LEFT,-1,18,dark)
	for x in [31,90]:
		c.draw_rect(Rect2(x,163,48,92),dark)
		c.draw_rect(Rect2(x+3,166,42,86),bright)
		c.draw_rect(Rect2(x+7,170,34,78),oak)
	c.draw_rect(Rect2(129,146,20,34),dark)
	c.draw_rect(Rect2(133,150,12,26),gold)
	c.draw_rect(Rect2(106,154+(6 if near else 0),34,9),dark)
	c.draw_rect(Rect2(107,155+(6 if near else 0),31,4),gold)
	c.draw_rect(Rect2(-6,274,183,7),bright)
	c.draw_rect(Rect2(0,275,175,2),gold)
	c.draw_set_transform(Vector2.ZERO)

static func threshold(c,at:Vector2,path=false):
	c.draw_set_transform(at)
	var dark=Color("492b31")
	var wood=Color("9c5337")
	var rim=Color("e69d57")
	var gold=Color("ffda83")
	c.draw_rect(Rect2(-88,-11,176,46),Color("48213455"))
	if not path:
		c.draw_rect(Rect2(-62,-39,124,43),dark)
		c.draw_rect(Rect2(-59,-36,118,37),Color("b94638"))
		c.draw_rect(Rect2(-54,-32,108,28),gold,false,2)
		c.draw_rect(Rect2(-49,-28,98,20),Color("87333a"))
		for x in [-36,-24,24,36]:
			c.draw_rect(Rect2(x-2,-20,4,4),rim)
	for i in 3:
		var y=4+i*16
		c.draw_rect(Rect2(-75,y,150,16),dark)
		c.draw_rect(Rect2(-72,y+2,144,7),wood if not path else Color("9b8271"))
		c.draw_rect(Rect2(-72,y+2,144,3),rim if not path else Color("e4c997"))
		c.draw_rect(Rect2(-71,y+10,142,3),Color("703936"))
	for side in [-1,1]:
		var x=70*side
		c.draw_rect(Rect2(x-10,-42,20,71),dark)
		c.draw_rect(Rect2(x-7,-40,14,65),wood)
		c.draw_rect(Rect2(x-5,-35,4,58),rim)
		c.draw_rect(Rect2(x-12,-46,24,13),dark)
		c.draw_rect(Rect2(x-10,-44,20,7),rim)
		c.draw_rect(Rect2(x-7,-44,14,3),gold)
		c.draw_rect(Rect2(x-9,8,18,5),rim)
	for i in 4:
		for side in [-1,1]:c.draw_rect(Rect2(-2+side*i*4,-15-i*3,5,5),gold)
	c.draw_set_transform(Vector2.ZERO)
