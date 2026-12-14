extends RefCounted

# All shapes are built on integer pixel grids. No textures or scene nodes to import.
const INK=Color("40283b")
const MILK=Color("ffefcd")
const GOLD=Color("ffe477")
const PINE=Color("195052")
const LEAF=Color("358060")
const MINT=Color("79b968")
const CHERRY=Color("c64443")
const ICE=Color("95edff")

static func _pixel(c:CanvasItem,x:int,y:int,w:int,h:int,color:Color):
	c.draw_rect(Rect2(x,y,w,h),color)

static func _star(c:CanvasItem,x:int,y:int,color:Color):
	_pixel(c,x-2,y,5,1,color)
	_pixel(c,x,y-2,1,5,color)
	_pixel(c,x-1,y-1,3,3,color)
	_pixel(c,x,y,1,1,MILK)

static func preview(c:Control,style:int):
	_pixel(c,0,0,int(c.size.x),135,Color("443650"))
	fir(c,Vector2(roundf(c.size.x/2),129),style,.5)

static func fir(c:CanvasItem,origin:Vector2,style:int,t:float):
	var bulb=GOLD if style==0 else ICE
	var ribbon=CHERRY if style==0 else Color("5280cb")
	c.draw_set_transform(origin,0,Vector2(3,3))
	# Two loops strung across the window. Alternate lit bulbs without flashing.
	for x in range(-29,30):
		var y=-36+roundi(6.0*sin(PI*absf(x)/29.0))
		_pixel(c,x,y,1,1,INK)
		if (x+28)%5==0:
			_pixel(c,x,y+1,1,1,INK)
			_pixel(c,x-1,y+2,3,3,Color(bulb,.25))
			_pixel(c,x,y+2,1,2,bulb if sin(t*2+x)>.0 else MILK)
	_pixel(c,-9,-1,19,2,Color("41202ea1"))
	_pixel(c,-6,-7,13,7,INK)
	_pixel(c,-5,-6,11,5,Color("b04b3b"))
	_pixel(c,-4,-6,3,5,Color("ed8751"))
	_pixel(c,-7,-7,15,2,Color("f6aa61"))
	_pixel(c,-2,-12,5,5,INK)
	_pixel(c,-1,-12,2,5,Color("ad5940"))
	for tier in 4:
		var base=-9-tier*6
		var width=12-tier*2
		for y in 10:
			var half=width-floori(y*width/11.0)
			_pixel(c,-half-1,base-y,half*2+3,2,INK)
			_pixel(c,-half,base-y,half*2+1,1,PINE)
			_pixel(c,-half,base-y,half+floori(half*.45),1,LEAF)
			if y%3!=0:_pixel(c,-half,base-y,2,1,MINT)
			if y==0:
				for x in range(-half,half,4):_pixel(c,x,base+1,2,1,PINE)
		for x in range(-width+3,width-2):
			var y=base-2-floori((x+width)/5.0)
			_pixel(c,x,y,1,1,bulb)
			if (x+tier*3)%5==0:
				_pixel(c,x-1,y,3,3,INK)
				_pixel(c,x-1,y,2,2,ribbon)
				_pixel(c,x-1,y,1,1,MILK if sin(t*3+x)>0 else bulb)
	_pixel(c,-3,-39,7,6,Color(bulb,.22))
	_star(c,0,-36,bulb)
	c.draw_set_transform(Vector2.ZERO)

static func cake(c:CanvasItem,origin:Vector2,cut:bool,t:float):
	c.draw_set_transform(origin,0,Vector2(3,3))
	_pixel(c,-13,-1,27,2,INK)
	_pixel(c,-14,-2,29,2,Color("86cec5"))
	_pixel(c,-11,-12,23,11,INK)
	_pixel(c,-10,-11,21,9,Color("bc5949"))
	_pixel(c,-10,-6,21,2,Color("f7bd7d"))
	_pixel(c,-10,-12,21,4,MILK)
	for x in range(-10,10,4):_pixel(c,x,-9,2,3,MILK)
	for x in [-8,-3,3,8]:
		_pixel(c,x-1,-14,3,3,CHERRY)
		_pixel(c,x,-15,2,1,LEAF)
	if cut:
		_pixel(c,4,-12,7,10,Color("fbb676"))
		_pixel(c,4,-7,7,2,MILK)
		_pixel(c,8,-12,3,11,INK)
	else:
		_pixel(c,-1,-17,2,6,Color("5bb8be"))
		_pixel(c,-1,-15,2,1,MILK)
		_pixel(c,-1,-20,2,3,GOLD)
		_pixel(c,roundi(sin(t*7)),-21,1,2,MILK)
		_pixel(c,-3,-22,6,6,Color(GOLD,.22))
	c.draw_set_transform(Vector2.ZERO)

static func _jersey(c:CanvasItem,x:int,y:int,color:Color,ball=false):
	_pixel(c,x-7,y+6,16,2,Color("49283c70"))
	_pixel(c,x-6,y-4,13,8,INK)
	_pixel(c,x-4,y-6,9,13,INK)
	_pixel(c,x-5,y-3,11,5,color)
	_pixel(c,x-3,y-5,7,11,color)
	_pixel(c,x-1,y-5,3,2,INK)
	_pixel(c,x-1,y,3,3,MILK)
	_pixel(c,x-3,y+5,7,1,Color(color.darkened(.35)))
	if ball:
		_pixel(c,x+4,y-6,6,6,INK)
		_pixel(c,x+5,y-5,4,4,Color("ff964b"))
		_pixel(c,x+5,y-4,4,1,Color("a14038"))
		_pixel(c,x+7,y-5,1,4,Color("a14038"))

static func board(c:Control,play:int):
	c.draw_set_transform(Vector2.ZERO,0,Vector2(2,2))
	_pixel(c,0,0,218,131,INK)
	_pixel(c,3,3,212,125,Color("20565b"))
	for x in range(6,216,9):_pixel(c,x,3,1,125,Color("ffffff09"))
	_pixel(c,74,4,70,62,Color("31696a"))
	_pixel(c,74,4,1,62,MILK)
	_pixel(c,143,4,1,62,MILK)
	_pixel(c,75,65,68,1,MILK)
	c.draw_arc(Vector2(109,65),21,0,PI,18,MILK,1)
	c.draw_arc(Vector2(109,16),92,.12,PI-.12,60,MILK,1)
	_pixel(c,94,8,30,2,MILK)
	_pixel(c,108,10,2,3,MILK)
	c.draw_arc(Vector2(109,18),6,0,TAU,16,Color("ff9555"),2)
	_jersey(c,42,58,Color("51beec"))
	_jersey(c,110,63 if play==2 else 104,GOLD,true)
	for pos in [[Vector2(94,85),Vector2(129,86)],[Vector2(51,42),Vector2(174,83)],[Vector2(58,52),Vector2(107,30)]][play]:
		_jersey(c,int(pos.x),int(pos.y),CHERRY)
	c.draw_set_transform(Vector2.ZERO)
