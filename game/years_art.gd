extends RefCounted

# Small original stage sets on a 3 px grid. The UI owns all draw callbacks and tweens.
const INK=Color("39263f")
const BLUE=Color("295674")
const TEAL=Color("498ca2")
const SEA=Color("84ced0")
const CREAM=Color("fff0c8")
const BRICK=Color("a33b47")
const STRAW=Color("ffcc69")
const PEACH=Color("ef875d")
const PAPER=Color("fff9e1")

static func strip(parent:Node,scene:int,accent=0):
	var canvas=Control.new()
	canvas.custom_minimum_size=Vector2(0,126)
	canvas.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	canvas.mouse_filter=Control.MOUSE_FILTER_IGNORE
	parent.add_child(canvas)
	canvas.draw.connect(_paint.bind(canvas,scene,accent))
	if scene>=2:
		var motion=canvas.create_tween()
		motion.tween_method(_move.bind(canvas),0.0,1.0,2.35)
	else:canvas.set_meta("step",1.0)

static func _move(progress:float,canvas:Control):
	canvas.set_meta("step",progress)
	canvas.queue_redraw()

static func _r(c:CanvasItem,x:int,y:int,w:int,h:int,color:Color):
	c.draw_rect(Rect2(x,y,w,h),color)

static func _spark(c:CanvasItem,x:int,y:int,tint:Color):
	_r(c,x-2,y,5,1,tint)
	_r(c,x,y-2,1,5,tint)
	_r(c,x,y,1,1,PAPER)

static func _lockers(c:CanvasItem,center:int,accent:int):
	for i in range(-7,8):
		var x=center+i*25-12
		_r(c,x,1,24,40,BLUE)
		_r(c,x+1,2,22,37,TEAL if i!=0 else SEA)
		_r(c,x+1,2,1,34,SEA if i!=0 else PAPER)
		_r(c,x+3,38,20,1,BLUE)
		for v in 3:_r(c,x+5,5+2*v,14,1,BLUE)
		_r(c,x+3,20,3,6,INK)
		_r(c,x+3,20,2,4,STRAW)
		if i==0:
			_r(c,x+7,12,12,9,INK)
			_r(c,x+7,12,12,8,CREAM)
			_r(c,x+10,13,1,6,INK)
			_r(c,x+9,14,1,1,INK)
			_r(c,x+13,13,4,1,INK)
			_r(c,x+15,14,2,2,INK)
			_r(c,x+14,16,1,3,INK)
			_r(c,x+6,26,13,9,PAPER)
			_r(c,x+6,26,13,2,[BRICK,BLUE,PEACH,TEAL][accent%4])
			for n in 2:_r(c,x+8,30+n*2,7-n*2,1,TEAL)
			_r(c,x+10,24,5,3,STRAW)
		elif (i+7)%3==1:
			_r(c,x+9,13,10,7,CREAM)
			_r(c,x+10,14,8,4,PEACH)
			_r(c,x+13,12,2,2,BRICK)
		elif i%2==0:_spark(c,x+14,17,STRAW)
	for shift in [-52,52]:
		_r(c,center+shift-1,0,4,42,Color("ffdc9060"))
		_r(c,center+shift+4,0,12,42,Color("ffedbc30"))

static func _stage(c:CanvasItem,center:int,t:float,accent:int):
	var shade=[PEACH,SEA,STRAW][accent%3]
	_r(c,0,5,center*2,30,Color("352f56"))
	for x in range(4,center*2-3,11):
		var y=6+(x*33)%15
		_r(c,x,y,1,1,STRAW)
	for side in [-1,1]:
		var light=center+side*44
		for y in range(5,35):
			var span=2+floori(y*.54)
			_r(c,light-floori(side*y*.9)-span,y,span*2,1,Color(shade,.23))
		_r(c,light-3,1,7,4,INK)
		_r(c,light-2,4,5,1,STRAW)
	_r(c,0,35,center*2,5,Color("b06154"))
	_r(c,0,35,center*2,1,STRAW)
	for x in range(center-68,center+69,9):
		_r(c,x,37,4,1,PEACH)
		_r(c,x+2,36,1,1,CREAM)
	# Three microphones and a ribbon of notes.
	for i in [-1,0,1]:
		var x=center+i*25
		_r(c,x-4,34,9,1,INK)
		_r(c,x,21,1,13,INK)
		_r(c,x-2,17,5,6,INK)
		_r(c,x-1,17,3,4,shade)
		_r(c,x-1,18,3,1,PAPER)
	for i in 9:
		var x=center-55+i*14
		var y=12+roundi(4*sin(i+t*4.5))
		if i%2==0:_spark(c,x,y,shade)
		else:
			_r(c,x-2,y,3,2,CREAM)
			_r(c,x,y-5,1,6,CREAM)
			_r(c,x+1,y-4,2,1,CREAM)
	var opening=roundi(24+98*(1-pow(1-t,3)))
	for offset in range(opening,center):
		var tint=[Color("5d2845"),BRICK,Color("c64d50"),BRICK][floori(offset/3.0)%4]
		for side in [-1,1]:_r(c,center+side*offset,2,1,33,tint)
	for x in range(1,center*2,10):
		_r(c,x,0,9,4,BRICK)
		_r(c,x+1,4,7,1,PEACH)

static func _gate(c:CanvasItem,center:int,t:float,accent:int):
	for y in 34:_r(c,0,y,center*2,1,Color("bb7291").lerp(STRAW,y/34.0))
	for y in range(-8,9):
		var half=roundi(sqrt(70-y*y))
		_r(c,center+24-half,21+y,2*half+1,1,CREAM)
	for x in range(3,center*2-23,27):
		_r(c,x,5+(x*7)%13,21,1,Color("fff0c890"))
		_r(c,x+4,4+(x*7)%13,6,1,Color("fff0c890"))
	for x in range(0,center*2,7):
		var height=5+(x*13)%8
		_r(c,x,34-height,7,height,Color("945267"))
		_r(c,x+2,36-height,2,2,STRAW)
	_r(c,0,34,center*2,8,Color("6e4256"))
	for y in 8:_r(c,center-13-y*3,34+y,28+6*y,1,PEACH)
	for side in [-1,1]:
		var post=center+45*side
		_r(c,post-5,8,10,30,INK)
		_r(c,post-4,9,7,28,BRICK)
		_r(c,post-6,7,12,3,INK)
		_r(c,post-5,7,10,1,CREAM)
		_r(c,post-2,3,4,4,STRAW)
		for x in range(54,center,6):
			_r(c,center+side*x,19,2,18,INK)
			_r(c,center+side*x,18,2,1,STRAW)
		for y in [21,33]:_r(c,post+5 if side==1 else 0,y,center-50,2,INK)
		for i in 6:
			var x=post+side*(15+i*19)
			_r(c,x-2,8,4,30,INK)
			for j in 4:
				_r(c,x-10+j*2,3+j*4,20-j*3,5,[PEACH,BRICK,Color("803b53"),INK][j])
	# A mortarboard, tassel and gown recede through the gate.
	var x=center+roundi(t*10)
	var y=41-roundi(8*t)+int(sin(16*t)>.1)
	_r(c,x-4,y-9,9,8,INK)
	_r(c,x-2,y-12,5,4,INK)
	_r(c,x-5,y-13,11,2,INK)
	_r(c,x+4,y-12,1,4,STRAW)
	_r(c,x-3,y-8,7,1,[STRAW,SEA,PEACH][accent%3])
	for side in [-1,1]:_r(c,x+2*side,y-2,2,2,INK)
	for i in 16:
		var leaf_x=roundi(fposmod(i*53+t*26,center*2-5))+2
		var leaf_y=roundi(fposmod(i*17+t*27,37))+1
		_r(c,leaf_x,leaf_y,2,1,STRAW if i%2 else BRICK)

static func _paint(c:Control,scene:int,accent:int):
	var center=floori(c.size.x/6.0)
	if center<80:return
	var t=c.get_meta("step",0.0)
	c.draw_set_transform(Vector2.ZERO,0.0,Vector2(3,3))
	_r(c,0,0,center*2,42,INK)
	match scene:
		0,1:_lockers(c,center,accent)
		2:_stage(c,center,t,accent)
		3:_gate(c,center,t,accent)
	c.draw_set_transform(Vector2.ZERO)
