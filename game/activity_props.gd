extends RefCounted

const Attention=preload("res://game/attention.gd")
const Sprites=preload("res://game/sprites.gd")
enum { NONE, BOOK, NOTES, PAINT, PHONE, ROUTE, CAMERA, CUP, WATER, BREAD, FLOWERS, STICKS, GUITAR, TALK, FAMILY }
const INK=Color("422639")
const PAPER=Color("fff1ce")
const LIGHT=Color("fffbe8")
const SHADE=Color("cea283")
const RED=Color("c34843")
const SUN=Color("ffc961")
const TEAL=Color("398884")
const BLUE=Color("6abfce")
const LEAF=Color("73b45e")
const IRON=Color("46475b")
const COVERS=[Color("4b7995"),Color("ba4c46"),Color("498361"),Color("805888")]

# Dispatched only for still front poses. The profile and rear hands are
# already painted behind their respective sprites by side_gesture.
static func kind(w,index:int,a:Dictionary) -> int:
	if a.walk or a.gait.weight>0 or a.gait.facing!=0:return NONE
	if Book.hero.classroom>=0 or a.task in [2,9,12]:return NONE
	var act:int=a.act
	var speaking:bool=w.life.caller==index or a.get("talking",0)>w.life.clock or a.get("listen_until",0)>w.life.clock
	if index>=85:
		if index==86 and not speaking and act not in [1,2,7,8]:return NONE
		return FAMILY
	if speaking or act in [2,8]:return TALK
	var job:int=(index-25)%12 if index>=25 else -1
	if a.task==1:return ROUTE if act==7 else PHONE if act==5 else NONE
	if a.task==15:return PAINT
	if a.task==16 and act==3:
		if index==19:return GUITAR
		if job==6:return STICKS
	if a.task==6:
		match job:
			0:return FLOWERS
			1:return ROUTE
			2:return BOOK
			3:return CUP
			4,7,11:return NOTES
			5:return BREAD if act in [6,7,11] else NOTES
	if a.task in [5,6,7,10] and Attention.photographer(index) and act in [5,7]:return CAMERA
	if a.task in [5,7,10] and index==23 and act in [1,7]:return NOTES
	if a.task==4 and act in [9,10]:return WATER
	match act:
		0:return BOOK
		1,7:return NOTES
		6:return CUP if Book.inside else WATER
		11:return BREAD
		3:return PHONE
		5:
			if a.task in [5,7,10] and (index+a.step)%3==0:return PHONE
	return NONE

# 128 units from soles to crown. Never accumulate offsets across frames:
# the supplied anchor already follows the body and its idle breathing.
static func draw(w,index:int,feet:Vector2,tall:float,actor:Dictionary) -> bool:
	if tall<=0:return false
	var item:=kind(w,index,actor)
	if item==NONE:return false
	var side:int=-1 if actor.face<0 else 1
	var t:float=w.elapsed*(.89+.027*(index%9))+index*1.731+actor.step*.37
	w.draw_set_transform(feet.round(),0,Vector2(side,1)*tall/128.0)
	if item==FAMILY:
		_family(w,index,t,actor.act)
	else:
		var skin:Color=Color(w.FACE_COLORS[index]) if index<25 else Sprites.tone(index)
		match item:
			BOOK,NOTES,PAINT,ROUTE:_pages(w,item,t,skin,COVERS[index%4])
			PHONE:_phone(w,t,skin,actor.act==3)
			CAMERA:_camera(w,t,skin)
			CUP,WATER,BREAD:_break(w,item,t,skin)
			FLOWERS:_flowers(w,t,skin)
			STICKS,GUITAR:_music(w,item,t,skin)
			TALK:_talk(w,t,skin,w.life.caller==index)
	w.draw_set_transform(Vector2.ZERO)
	return true

static func _p(w,x:int,y:int,width:int,height:int,c:Color):
	w.draw_rect(Rect2(x,y,width,height),c)

static func _line(w,x:int,y:int,end_x:int,end_y:int,c:Color,width:int=2):
	w.draw_line(Vector2(x,y),Vector2(end_x,end_y),c,width)

# A deliberate action with a pause before the return. Both ends meet at
# rest, so changing frame rate cannot skip a release or leave a hand up.
static func _lift(t:float,period:float) -> float:
	var q:=fposmod(t,period)
	return smoothstep(.14,.82,q)*(1.0-smoothstep(1.20,1.94,q))

static func _hand(w,x:int,y:int,skin:Color):
	_p(w,x-4,y-3,8,6,INK)
	_p(w,x-3,y-4,6,8,INK)
	_p(w,x-3,y-2,6,5,skin.darkened(.18))
	_p(w,x-3,y-3,6,4,skin)
	_p(w,x-2,y-2,3,1,skin.lightened(.24))

static func _arm(w,side:int,x:int,y:int,skin:Color):
	var wrist:=side*18
	_line(w,wrist,-33,x,y,INK,8)
	_line(w,wrist,-33,x,y,skin.darkened(.15),5)
	_line(w,wrist,-34,x,y-1,skin,3)

static func _pages(w,item:int,t:float,skin:Color,cover:Color):
	var y:=-42-roundi(2*_lift(t+1,5.7))
	var turn:=_lift(t,4.9)
	var writing:=item==NOTES or item==PAINT
	var pen:=5+roundi(8*turn)
	_arm(w,-1,-15,y+4,skin)
	_arm(w,1,pen if writing else 15,y+4,skin)
	_p(w,-18,y-9,36,21,INK)
	_p(w,-16,y-7,32,18,cover)
	_p(w,-15,y-8,30,16,SHADE)
	_p(w,-15,y-8,30,14,PAPER)
	if item==ROUTE:
		_p(w,-15,y-8,30,4,SUN)
		_p(w,-12,y-7,7,2,IRON)
		_line(w,-12,y+3,0,y-1,TEAL)
		_line(w,0,y-1,11,y+2,TEAL)
		for at in [Vector2i(-12,3),Vector2i(0,-1),Vector2i(11,2)]:
			_p(w,at.x-1,y+at.y-1,3,3,RED)
		_p(w,-12+roundi(21*turn),y+6,3,2,TEAL)
	elif item==PAINT:
		_p(w,-13,y-6,20,10,BLUE)
		_p(w,-13,y,20,2,TEAL)
		_p(w,-11,y-5,4,4,SUN)
		_p(w,-6,y+2,9,1,LIGHT)
		_p(w,9,y-5,4,3,RED)
		_p(w,9,y,4,3,LEAF)
	else:
		_p(w,-1,y-8,2,15,SHADE)
		_p(w,-13,y-6,8,2,RED)
		for row in 3:
			_p(w,-13,y-2+row*3,10-row,1,SHADE)
			_p(w,3,y-5+row*3,10,1,SHADE)
		if item==BOOK:
			var fold:=roundi(10*turn)
			_p(w,10,y+5,3,7,RED)
			if fold>0:
				_p(w,1,y-9,fold,14,LIGHT)
				_p(w,fold,y-9,1,14,SHADE)
		else:_p(w,-5,y-10,10,4,IRON)
	_hand(w,-15,y+4,skin)
	if writing:
		var tip:=y+1+roundi(sin(t*9)*turn*2)
		_line(w,pen-4,tip,pen+5,tip-12,INK,4)
		_line(w,pen-3,tip-1,pen+5,tip-12,SUN)
		_hand(w,pen+1,tip+1,skin)
	else:_hand(w,15,y+4,skin)

static func _phone(w,t:float,skin:Color,music:bool):
	var tap:=_lift(t,3.7)
	var y:=-42-roundi(tap*3)
	_arm(w,1,11,y+5,skin)
	_p(w,2,y-11,14,23,INK)
	_p(w,4,y-9,10,17,IRON)
	_p(w,5,y-8,8,3,BLUE)
	if music:
		for i in 4:
			var h:=3+roundi(2*sin(t*5+i))
			_p(w,5+i*2,y+4-h,1,h,SUN)
	else:
		_p(w,5,y-3,7,2,LIGHT)
		_p(w,7,y+1-roundi(2*tap),6,2,LEAF)
	_p(w,8,y+9,3,1,PAPER)
	_hand(w,15,y+5,skin)
	_p(w,10,y+3-roundi(4*tap),5,3,skin)

static func _camera(w,t:float,skin:Color):
	var press:=_lift(t,5.6)
	var y:=-40-roundi(7*press)
	for s in [-1,1]:
		_line(w,s*10,-57,s*15,y,INK,3)
		_arm(w,s,s*15,y+2,skin)
	_p(w,-16,y-7,32,16,INK)
	_p(w,-14,y-5,28,11,IRON)
	_p(w,-14,y-5,28,3,SHADE)
	_p(w,-5,y-10,10,5,INK)
	_p(w,-3,y-9,6,2,BLUE)
	_p(w,8,y-9+roundi(press),5,2,RED)
	w.draw_circle(Vector2(0,y),8,INK)
	w.draw_circle(Vector2(0,y),6,BLUE)
	w.draw_circle(Vector2(0,y),4+roundi(press),IRON)
	_p(w,-3,y-4,3,2,LIGHT)
	_hand(w,-15,y+2,skin)
	_hand(w,15,y+2,skin)

static func _steam(w,x:int,y:int,t:float):
	for i in 2:
		var breath:=fposmod(t*.6+i*.5,1.0)
		var drift:=roundi(sin(t*2+i))
		var fade:=sin(breath*PI)*.55
		_p(w,x+i*4+drift,y-roundi(7*breath),2,3,Color(1,.95,.78,fade))

static func _break(w,item:int,t:float,skin:Color):
	var sip:=_lift(t,6.8)
	var y:=-38-roundi(8*sip)
	var x:=11-roundi(6*sip)
	_arm(w,1,x+7,y+4,skin)
	if item==BREAD:
		_p(w,x-10,y-6,20,14,INK)
		_p(w,x-8,y-9,16,4,INK)
		_p(w,x-8,y-5,16,12,Color("c16432"))
		_p(w,x-6,y-7,12,7,SUN)
		for i in 3:_p(w,x-5+4*i,y-5+i%2,2,2,PAPER)
		_p(w,x-8,y+2,16,5,PAPER)
		_p(w,x-8,y+3,16,2,RED)
	elif item==CUP:
		_p(w,x-8,y-7,16,16,INK)
		_p(w,x-6,y-5,12,12,PAPER)
		_p(w,x-5,y-5,10,2,Color("814533"))
		_p(w,x-6,y+1,12,3,TEAL)
		_p(w,x-5,y+1,3,3,BLUE)
		_steam(w,x-3,y-9,t)
	else:
		_p(w,x-6,y-8,12,20,INK)
		_p(w,x-4,y-11,8,5,INK)
		_p(w,x-3,y-10,6,3,TEAL)
		_p(w,x-4,y-6,8,16,BLUE)
		_p(w,x-4,y,8,5,PAPER)
		_p(w,x-3,y-5,2,13,Color("e3ffff"))
	_hand(w,x+6,y+4,skin)

static func _flowers(w,t:float,skin:Color):
	var shift:=roundi(2*sin(t*1.9))
	_arm(w,-1,-7,-34,skin)
	for i in 3:
		var x:=-7+(i-1)*8+shift
		var y:=-47-(i%2)*5
		_line(w,-6,-31,x,y,TEAL,3)
		_p(w,x-2,y+4,5,4,LEAF)
		_p(w,x-5,y-3,10,6,INK)
		_p(w,x-3,y-5,6,10,INK)
		var petal:=RED if i!=1 else SUN
		_p(w,x-4,y-2,8,4,petal)
		_p(w,x-2,y-4,4,8,petal)
		_p(w,x-2,y-2,3,3,LIGHT)
	_p(w,-13,-39,15,4,PAPER)
	_p(w,-11,-35,11,5,SHADE)
	_hand(w,-7,-33,skin)

static func _music(w,item:int,t:float,skin:Color):
	var beat:=roundi(3*sin(t*7))
	if item==STICKS:
		for s in [-1,1]:
			_arm(w,s,s*12,-36,skin)
			_line(w,s*15,-33,-s*4,-50+s*beat,INK,4)
			_line(w,s*15,-33,-s*4,-50+s*beat,SUN)
			_hand(w,s*12,-36,skin)
		return
	_arm(w,1,19,-43,skin)
	_arm(w,-1,-14,-37+beat,skin)
	_line(w,-6,-37,28,-47,INK,9)
	_line(w,-6,-37,28,-47,SHADE,5)
	for center in [Vector2(-12,-36),Vector2(-2,-39)]:
		w.draw_circle(center,11,INK)
		w.draw_circle(center,9,Color("d16b35"))
	w.draw_circle(Vector2(-6,-38),5,SUN)
	w.draw_circle(Vector2(-6,-38),3,INK)
	_line(w,-14,-35,28,-47,PAPER,1)
	_hand(w,19,-43,skin)
	_hand(w,-12,-37+beat,skin)

static func _talk(w,t:float,skin:Color,calling:bool):
	var open:=_lift(t,3.3 if calling else 4.8)
	var x:=20+roundi(6*open)
	var y:=-33-roundi((17 if calling else 10)*open)
	_arm(w,1,x,y,skin)
	_hand(w,x,y,skin)
	if open>.45:
		_p(w,x-5,y-2,4,4,skin)
		_p(w,x-4,y-3,2,1,skin.lightened(.22))

# The family sheet already shows the cup and paper boat. Coordinates here
# follow those exact silhouettes, including the little sister's cropped tile.
static func _family(w,index:int,t:float,act:int):
	match index:
		85:
			_steam(w,-2,-79,t)
			_p(w,-2+roundi(sin(t)), -76,3,1,SHADE)
		86:
			if act not in [1,7]:
				# The hands are clasped in this frame. Move the thumb, not
				# another arm across the apron, when she answers.
				var shift:=roundi(2*_lift(t,4.4))
				_p(w,-2+shift,-57,5,2,Color("ffc197"))
				_p(w,-2+shift,-55,4,1,Color("cd7046"))
				return
			_p(w,-9,-64,20,13,INK)
			_p(w,-8,-63,18,11,PAPER)
			_p(w,-7,-62,10,2,RED)
			for i in 2:_p(w,-6,-58+i*3,12,1,SHADE)
			_p(w,-4+roundi(3*sin(t)),-55,6,3,Color("ffb684"))
		87:
			var edge:=roundi(2*sin(t*1.7))
			_p(w,1,-81,1,9,SHADE)
			_p(w,2,-81,6,4,RED)
			_p(w,7,-81+edge,3,3,SUN)
