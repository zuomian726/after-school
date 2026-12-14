extends Control

# Optional timing lane. Arcade points never replace an order, buy a skill,
# or change wages. No timeout applies to the underlying puzzle.
const INK=Color("191633")
const EDGE=Color("090921")
const GOLD=Color("ffcf46")
const RED=Color("f75241")
const BLUE=Color("49dce5")
const PAPER=Color("fff3d0")
const FACE=Color("ffb274")
const PLUM=Color("453670")
const SHADOW=Color("292454")
const TARGET=0.78
const HEAD=[
	"....###.##.....",
	"..###########..",
	".##ppppppp####.",
	"##ppppppppp###.",
	"##rrrrrrrrrrrr#",
	"##rrwwwwwwwwrr#",
	"###f#fffff#ff#.",
	".##ff##ff#wwf#.",
	".#ffw##fw##wf#.",
	"..#fw##fw##wf#.",
	"..#fffffffrf#..",
	"...##f####ff#..",
	"....#fwwwwf#...",
	".....######...."]
var run:Dictionary
var kind:int
var phase=0.0
var live=true
var swing=0.0
var win=true
var lock=false
var frame=0
var hits=0
var hint=""
var ticker=0.0

static func fresh() -> Dictionary:
	return {"score":0,"combo":0,"slow":false,"feedback":"","peak":0}

static func add(parent:Node,id:int,session:Dictionary):
	var lane=load("res://game/build_rush.gd").new()
	lane.name="RushLane"
	lane.run=session
	lane.kind=id
	lane.custom_minimum_size=Vector2(0,86)
	lane.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	lane.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
	lane.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	lane.clip_contents=true
	lane.hint=session.feedback
	if lane.hint:
		lane.swing=.38
		lane.win=session.combo>0
	session.feedback=""
	parent.add_child(lane)
	return lane

func _ready():
	tooltip_text=Book.pick("选做节拍挑战：物品到黄框时点动作条或按 F。按 S 或点右侧切换慢速。原玩法不限时。","Optional bonus. Tap the lane or press F at the gold gate. S or the right button toggles slow mode. No deadline for orders.")
	accessibility_name=Book.pick("节拍加分区","Bonus rhythm lane")
	accessibility_description=tooltip_text

func _process(dt:float):
	ticker+=dt
	swing=maxf(0,swing-dt)
	if live and hits<3:
		phase+=dt*(.37 if run.slow else .70+.05*hits)
		if phase>=1:
			phase=fmod(phase,1.0)
			lock=false
	var tick=int(ticker*30)
	if tick!=frame:
		frame=tick
		queue_redraw()

func _input(event):
	if not live or not is_visible_in_tree() or not event is InputEventKey:return
	if not event.pressed or event.echo or event.is_command_or_control_pressed() or event.alt_pressed:return
	if event.keycode not in [KEY_F,KEY_S]:return
	get_viewport().set_input_as_handled()
	if event.keycode==KEY_S:slow()
	else:strike()

func _gui_input(event):
	if not live:return
	if event is InputEventScreenTouch and event.pressed or event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		# Mobile may also issue an emulated mouse event for the same finger.
		if event.device==InputEvent.DEVICE_ID_EMULATION:return
		if event.position.x>=size.x-122:slow()
		else:strike()
		accept_event()

func slow():
	run.slow=not run.slow
	queue_redraw()

func _flash(text:String,good:bool):
	win=good
	swing=.42
	hint=text
	queue_redraw()

func strike():
	if not live or lock or hits>=3:return
	lock=true
	var error=absf(phase-TARGET)
	if error<=(.145 if run.slow else .105):
		hits+=1
		var bonus=200 if error<=.046 else 100
		run.score+=bonus
		_flash(("PERFECT  +" if bonus==200 else "GOOD  +")+str(bonus),true)
		Music.fx(2)
	else:
		_flash(Book.pick("早了","EARLY") if phase<TARGET else Book.pick("晚了","LATE"),false)

func move_ok(good:bool):
	if not live:return
	if good and not lock and hits<3 and absf(phase-TARGET)<.095:
		strike()
		return
	_flash(Book.pick("漂亮！","GO!") if good else Book.pick("再试","RETRY"),good)

func finish(ok:bool):
	if not live:return
	live=false
	run.combo=run.combo+1 if ok else 0
	run.peak=maxi(run.peak,run.combo)
	var bonus=300*run.combo if ok else 0
	run.score+=bonus
	run.feedback=("COMBO ×%d  +%d"%[run.combo,bonus]) if ok else Book.pick("再试一次","TRY AGAIN")
	_flash(run.feedback,ok)

func _r(x:float,y:float,w:float,height:float,color:Color):
	draw_rect(Rect2(roundf(x),roundf(y),w,height),color)

func _block(x:float,y:float,w:float,height:float,color:Color):
	_r(x-2,y-2,w+4,height+4,EDGE)
	_r(x,y,w,height,color)

func _text(x:float,y:float,word:String,pt:int,tint:Color):
	draw_string(get_theme_default_font(),Vector2(roundf(x),roundf(y)),word,HORIZONTAL_ALIGNMENT_LEFT,-1,pt,tint)

func _runner(x:int,y:int,dash:int):
	var stride=[-9,-5,3,9,6,-2][(frame/3)%6]
	var band=GOLD if kind%2 else BLUE
	# Receding outlines follow the leap, with a different pose at contact.
	for i in 3:
		var left=x-8-i*9
		_r(left,y+14+i*7,14+dash,4,[RED,GOLD,BLUE][i])
		_r(left-10,y+17+i*7,6,2,PLUM)
	for side in [-1,1]:
		var foot=side*(stride if dash<5 else 13)
		var dy=5 if side==1 and dash>5 else 0
		_block(x+7+foot,y+38-dy,8,11,PLUM)
		_block(x+6+foot,y+46-dy,15,6,PAPER)
		_r(x+5+foot,y+51-dy,16,3,RED)
	_block(x+2,y+23,22,17,band)
	_r(x+5,y+28,13,3,PAPER)
	_r(x+11,y+34,9,3,RED)
	_block(x-6,y+28,8,9,FACE)
	_block(x+20,y+28-dash*.3,10+dash,7,band)
	_block(x+27+dash,y+25-dash*.3,10,10,FACE)
	for j in 2:_r(x-10-j*4,y+8+j*5,17,4,RED)
	var palette={"#":EDGE,"p":PLUM,"r":RED,"f":FACE,"w":PAPER}
	for j in HEAD.size():
		for k in HEAD[j].length():
			var mark=HEAD[j][k]
			if mark!=".":_r(x+2*k,y+2*j,2,2,palette[mark])

func _token(x:float,y:float):
	match kind:
		0: # library return
			_block(x-12,y-11,24,23,RED)
			_r(x-8,y-10,3,21,GOLD)
			_r(x-3,y-6,12,5,PAPER)
		1:
			_r(x-1,y,4,16,BLUE)
			for j in 5:
				var v=Vector2.from_angle(j*TAU/5)*9
				_block(x+v.x-4,y+v.y-7,8,8,RED)
			_block(x-4,y-7,8,8,GOLD)
		2:
			_block(x-12,y-7,25,18,GOLD)
			_r(x-8,y-11,17,5,GOLD)
			for n in 3:_r(x-8+n*6,y-4,3,7,RED)
		3:
			_block(x-10,y-12,20,24,GOLD)
			_r(x-13,y-8,26,16,GOLD)
			_text(x-5,y+6,"$",17,INK)
		4:
			_block(x-8,y-8,17,21,PAPER)
			_r(x-8,y-2,17,8,RED)
			_block(x-12,y-12,25,4,BLUE)
		5,7:
			_block(x-8,y-13,16,10,GOLD)
			_r(x-5,y-10,10,8,INK)
			_block(x-13,y-6,26,20,RED)
			_r(x-2,y-5,5,18,GOLD)
		6:
			_block(x-4,y-6,7,21,GOLD)
			_block(x-12,y-12,23,10,BLUE)
		_:
			_block(x-6,y-13,11,20,PAPER)
			_block(x-12,y+4,15,9,BLUE)
			_r(x+4,y-13,9,6,PAPER)

func _draw():
	if size.x<400:return
	var right=size.x-122
	var end=right-18
	var gate=344.0
	var reach=end-gate
	var width=reach/(TARGET)*(.145 if run.slow else .105)
	_r(0,0,size.x,size.y,INK)
	_r(2,2,size.x-4,3,BLUE)
	_r(2,size.y-5,size.x-4,3,RED)
	for i in 14:
		var k=posmod(37*i-frame*(2+i%4),int(right-166))
		_r(152+k,8+i*5,8+i%4*6,3,SHADOW if i%2 else PLUM)
	_text(12,32,"%06d"%run.score,21,GOLD)
	_text(12,61,"COMBO ×%d"%run.combo,17,BLUE)
	var power=sin(swing/.42*PI)
	var dash=roundi(18*power)
	if live and hits<3:
		var on_beat=absf(phase-TARGET)<=(.145 if run.slow else .105) and not lock
		_r(gate-width,9,width*2,40,Color("21777d") if on_beat else Color("644435"))
		for side in [-1,1]:_r(gate+side*width,9,4,40,GOLD)
		_r(gate-width,47,width*2+4,3,GOLD)
		var x=end-reach*phase/TARGET
		if not lock and x>205:
			for i in 3:_r(x+19+i*7,18+i*7,11,3,[BLUE,PAPER,RED][i])
			_token(x,28)
		_text(401,72,Book.pick("抵达黄框时点按 / F    加分 %d/3","Tap / F at gold gate    Bonus %d/3")%hits,17,PAPER)
	else:
		_text(401,68,Book.pick("节拍加分 %d/3","Rhythm bonus %d/3")%hits,17,BLUE)
	var lunge=roundi(129*power) if win else -dash
	for i in 3:
		var length=roundi(lunge*(.5+i*.15))
		if length>3:_r(146,19+i*9,length,5,[RED,GOLD,BLUE][i])
	_runner(147+lunge,15-roundi(power*9)+frame%3,dash)
	for k in 3:_block(right-79+23*k,62,12,10,GOLD if k<hits else PLUM)
	if swing>0:
		var span=(.42-swing)*90
		for i in 9:
			var v=Vector2.from_angle(i*TAU/9)*span
			var tint=[PAPER,GOLD,RED][i%3] if win else BLUE
			_r(gate+v.x-3,28+v.y,11,3,tint)
			_r(gate+v.x+1,24+v.y,3,11,tint)
	if swing>0 or not live or hits>=3:
		_text(gate+width+16,36,hint if hint else "MAX!",20,GOLD if win else RED)
	if not live:
		_block(right+3,11,109,61,BLUE)
		_text(right+15,37,Book.pick("最高连击","BEST"),17,INK)
		_text(right+16,60,"×%02d"%run.peak,18,INK)
		return
	_block(right+3,11,109,61,BLUE if run.slow else GOLD)
	_text(right+12,37,Book.pick("慢速","SLOW") if run.slow else Book.pick("标准","NORMAL"),17,INK)
	_text(right+12,60,Book.pick("切换 S","Swap S"),16,INK)
