extends RefCounted

# Local pixel coordinates. The same motif is screen-printed on the wall
# above the bed, so the hobby is recognizable even before walking over.
const INK=Color("33243d")
const PAPER=Color("fff0ce")
const SUN=Color("ffbc4e")
const RED=Color("cd4853")
const TEAL=Color("31817c")
const BLUE=Color("3d5e91")
const PINK=Color("f09b95")
const GREEN=Color("92be61")
const BROWN=Color("9b553d")
const GREY=Color("b6b3b4")

var c:Control
var index:int
var x:int
var y:int
var main:Color
var accent:Color

func setup(canvas:Control,who:int,base:Color,trim:Color):
	c=canvas
	index=who
	main=base
	accent=trim

func r(dx:int,dy:int,w:int,h:int,color:Color):
	c.draw_rect(Rect2(x+dx,y+dy,w,h),color)

func box(dx:int,dy:int,w:int,h:int,color:Color):
	r(dx,dy,w,h,INK)
	r(dx+1,dy+1,w-2,h-2,color)

func disc(dx:int,dy:int,radius:int,color:Color):
	for row in range(-radius,radius+1):
		var span=roundi(sqrt(radius*radius-row*row))
		r(dx-span,dy+row,span*2+1,1,INK)
		if span:r(dx-span+1,dy+row,span*2-1,1,color)

func _eyes(dx:int,dy:int):
	for side in [-2,2]:r(dx+side,dy,1,2,INK)
	r(dx-1,dy+3,3,1,INK)

func _leaf(dx:int,dy:int,side:int):
	r(dx-2,dy-1,5,3,TEAL)
	r(dx-1,dy-2,3,3,GREEN)
	r(dx+2*side,dy-2,1,2,GREEN)

func _clock(dx:int,dy:int,radius:int):
	disc(dx,dy,radius,PAPER)
	r(dx,dy-radius+2,1,radius-1,INK)
	r(dx,dy,radius-1,1,RED)
	r(dx-radius+1,dy,1,1,INK)

func _cup(dx:int,dy:int,color:Color):
	box(dx-4,dy-5,9,4,color)
	box(dx-3,dy-6,7,7,color)
	r(dx-2,dy-5,1,3,PAPER)
	r(dx-1,dy+1,3,2,color)
	r(dx-3,dy+3,7,2,INK)

func _ball(dx:int,dy:int,radius:int,basket:bool):
	disc(dx,dy,radius,Color("f38a37") if basket else PAPER)
	if basket:
		r(dx-radius,dy,2*radius+1,1,INK)
		r(dx,dy-radius,1,2*radius,INK)
		for i in range(1,radius):
			var t=2+floori(absf(radius*.5-i)*.7)
			for side in [-1,1]:r(dx+side*t,dy+i-floori(radius*.5),1,1,BROWN)
	else:
		r(dx-1,dy-1,3,3,INK)
		for i in [-1,1]:
			r(dx+2*i,dy-3,2,2,INK)
			r(dx+2*i-1,dy+2,2,2,INK)

func _screen(color:Color):
	box(-10,-7,21,13,GREY)
	box(-8,-6,17,11,color)
	r(-2,6,5,2,INK)
	r(-7,8,15,1,INK)

func _envelope(dx:int,dy:int):
	box(dx-5,dy-3,11,7,PAPER)
	for i in 4:
		r(dx-4+i,dy-2+i,1,1,BROWN)
		r(dx+4-i,dy-2+i,1,1,BROWN)
	r(dx-1,dy,3,2,RED)

func desk(px:int,py:int):
	x=px
	y=py
	match index:
		0: # folded map and mast
			for i in 3:
				box(-12+i*6,-6+i%2,7,13,PAPER)
				r(-11+i*6,i-3,5,3,TEAL)
				r(-9+i*6,1,1,3,SUN)
			r(4,-8,1,12,INK)
			for n in 7:r(5,-7+n,n+1,1,RED)
			for n in 4:r(-4+n,3+n,17-2*n,1,INK if n==3 else accent)
			r(-4,2,17,1,PAPER)
		1:
			_ball(-4,0,8,true)
			for i in 4:
				box(4,5-i*3,9,3,[RED,TEAL,BLUE,RED][i])
				r(6,6-i*3,3,1,PAPER)
		2: # sneakers, double bows
			for n in 2:
				var dx=-12+n*12
				var hue=SUN if n==0 else Color("a477e6")
				box(dx+1,-3,7,9,PAPER)
				box(dx,2,13,6,main)
				r(dx+1,5,11,2,PAPER)
				for line in 3:r(dx+3,-2+line*2,5,1,hue)
				r(dx+4,-6,2,4,hue)
				r(dx+1,-7,3,3,hue)
				r(dx+6,-7,3,3,hue)
		3:
			box(-11,-5,12,13,PAPER)
			box(0,-5,12,13,PAPER)
			for i in 4:
				r(-9,-3+i*2,5+i%3,1,BLUE)
				r(2,-3+i*2,5-i%3,1,BROWN)
			for n in 9:r(3+n,2-n,2,2,TEAL)
			_leaf(10,-6,1)
		4:
			box(-9,-8,19,17,PAPER)
			r(-7,-4,14,11,GREY)
			for side in [-1,1]:
				for i in 4:r(side*5-1,-7+i,i+1,1,GREY)
				r(side*5,-5,2,2,PINK)
				r(6*side-2,3,5,1,INK)
			_eyes(0,0)
		5:
			box(-12,-7,25,15,TEAL)
			r(0,-6,1,13,PAPER)
			for n in range(5):r(-9+n*4,3-n*2,2,1,PAPER)
			for pos in [Vector2i(-7,2),Vector2i(-2,-3),Vector2i(7,3)]:
				disc(pos.x,pos.y,2,SUN if pos.x<0 else RED)
		6:
			box(-4,-5,13,13,SUN)
			box(-9,-3,6,8,PAPER)
			r(-5,-3,2,7,SUN)
			r(-3,-4,11,3,PAPER)
			r(-2,-7,13,2,INK)
			r(-2,0,2,6,PAPER)
			disc(8,-5,4,SUN)
			r(8,-8,1,7,PAPER)
			r(5,-5,7,1,PAPER)
			disc(-9,5,3,SUN)
			_leaf(-7,2,1)
		7:
			box(-7,-8,15,17,accent)
			r(-5,-6,11,13,BLUE)
			for i in range(6):
				var w=6-i
				r(-w,-6+i,2*w+1,1,PAPER)
				r(-w,6-i,2*w+1,1,PAPER if i>=3 else SUN)
			r(0,-1,1,5,SUN)
			for n in [-8,7]:box(-9,n,19,3,BROWN)
		8:
			for n in 2:
				var dx=n*12-6
				var hue=SUN if n else RED
				box(dx-4,-4+n,9,13-n,hue)
				disc(dx,-2+n,5,hue)
				_eyes(dx,-4+n)
				r(dx-3,4,7,1,PAPER)
				r(dx-2,6,5,1,accent)
				for side in [-1,1]:r(dx+side*3,-8+n,2,4,PAPER)
		9:
			_ball(-5,1,7,false)
			for n in 2:
				box(3+n*5,-3+n*2,6,9,RED)
				r(3+n*5,-3+n*2,6,2,PAPER)
				r(5+n*5,1+n*2,2,2,PAPER)
		10:
			_screen(TEAL)
			r(-7,-1,15,1,PAPER)
			r(-1,-5,1,9,PAPER)
			for n in 4:r(-6+n*3,-4+n%2*5,2,2,RED)
			r(3,-3,2,5,SUN)
			r(6,-3,1,5,SUN)
		11:
			box(-12,0,25,9,GREY)
			for n in 3:
				var dx=-8+n*8
				disc(dx,3,3,BROWN)
				r(dx-2,3,5,1,PAPER)
				r(dx,1,1,5,PAPER)
			box(-6,-8,13,8,PAPER)
			r(-4,-6,9,2,PINK)
		12:
			box(-11,-8,23,17,PAPER)
			for n in range(-9,10,3):r(n,-7,1,15,GREY)
			for n in range(-6,7,3):r(-10,n,21,1,GREY)
			disc(-2,2,5,SUN)
			disc(3,-2,4,SUN)
			r(4,-3,1,1,INK)
			r(6,-1,4,2,RED)
			r(-8,0,4,2,SUN)
		13:
			for n in 2:
				var dx=-11+n*12
				var dy=1-n*5
				box(dx,dy,11,8,RED if n else BLUE)
				box(dx-1,dy-2,13,4,PAPER)
				r(dx+2,dy+2,1,5,SUN)
				r(dx+8,dy+2,1,5,SUN)
			for i in 6:r(-10+i,-8+i,2,1,PAPER)
		14:
			disc(-5,-2,7,GREEN)
			for n in range(-8,0,2):r(n,-6,1,9,PAPER)
			for n in range(-5,3,2):r(-9,n,9,1,PAPER)
			for n in 9:r(n-2,n,3,2,BROWN)
			r(2,3,10,2,RED)
			r(6,5,4,3,RED)
			disc(9,-3,3,GREEN)
		15:
			for n in 2:
				var dx=-6+12*n
				r(dx,-6,1,10,TEAL)
				_leaf(dx-2,-5,-1)
				_leaf(dx+2,-2,1)
				box(dx-4,1,9,7,BROWN)
				r(dx-5,0,11,2,accent)
				r(dx-2,3,1,3,PINK)
		16:
			for n in [-7,7]:disc(n,5,3,SUN)
			box(-12,-2,25,6,main)
			r(-12,-3,3,3,INK)
			r(10,-3,3,3,INK)
			for n in 5:r(-10+4*n,0,2,2,accent)
			for n in 3:disc(-6+6*n,-5,3,[RED,SUN,TEAL][n])
		17:
			box(-11,-5,23,12,GREY)
			r(-10,-1,21,6,INK)
			box(-4,-8,9,5,INK)
			r(-8,-7,3,2,RED)
			r(6,-4,4,2,PAPER)
			disc(0,1,6,BLUE)
			disc(0,1,4,INK)
			r(-2,-2,2,2,PAPER)
		18:
			box(-12,-7,25,16,BROWN)
			disc(-3,0,7,INK)
			disc(-3,0,3,RED)
			r(-3,0,1,1,PAPER)
			r(8,-5,2,8,GREY)
			r(3,2,6,2,GREY)
			r(2,1,2,4,PAPER)
		19:
			disc(-6,2,6,BROWN)
			disc(-1,0,5,BROWN)
			disc(-4,1,3,INK)
			for i in 12:
				r(i,1-floori(i*.6),2,3,INK)
				r(i,2-floori(i*.6),2,1,SUN)
			box(8,-7,5,6,BROWN)
		20:
			box(-7,-2,15,11,RED)
			for i in range(-5,7,4):r(i,0,2,7,PAPER)
			for n in range(5):disc(-8+4*n,-3-(n%2)*2,3,SUN if n%2 else PAPER)
			r(-5,-2,11,2,PAPER)
		21:
			disc(-3,0,9,PAPER)
			disc(-1,4,2,BROWN)
			for n in 5:disc(-9+n*3,-2-(n%2)*2,2,[BLUE,TEAL,SUN,RED,main][n])
			for i in 13:r(9-floori(i*.5),i-6,2,1,BROWN)
			r(8,-8,3,4,BLUE)
		22:
			_screen(INK)
			for n in 2:
				var dx=-6+n*9
				r(dx,-2,4,4,RED if n==0 else TEAL)
				r(dx+1,-3,2,1,PAPER)
				r(dx,-1,1,1,INK)
				r(dx+3,-1,1,1,INK)
			r(-2,2,4,1,SUN)
		23:
			box(-8,-8,17,10,PAPER)
			for n in 3:r(-5,-6+n*2,11-n*2,1,BLUE)
			box(-11,-1,23,10,main)
			r(-12,-2,25,2,INK)
			for row in 2:
				for col in 6:r(-9+col*3,1+row*3,2,2,PAPER)
			r(-5,7,10,1,PAPER)
		24:
			for n in 3:
				box(-12+n*8,-7+n%2,9,14,PAPER)
				r(-9+n*8,n-5,3,10,TEAL)
				r(-10+n*8,n,7,1,SUN)
			for n in 6:r(-9+n*3,4-n,2,1,RED)
			disc(7,-3,3,RED)
			r(7,-4,1,2,PAPER)

func keepsake(px:int,py:int):
	x=px
	y=py
	match index:
		0:
			box(-8,-5,16,12,BLUE)
			r(-6,-6,11,2,BLUE)
			r(-6,-3,11,1,PAPER)
			r(5,-9,1,6,INK)
			r(6,-9,4,3,RED)
			_envelope(-2,3)
		1:
			box(-10,-6,21,13,INK)
			for dx in [-7,2]:
				r(dx,-4,5,7,SUN)
				r(dx+1,-3,3,5,INK)
			r(0,4,1,1,RED)
			r(3,4,1,1,RED)
		2:
			for n in range(-8,9,4):r(n,-2,1,5,SUN)
			r(-2,-9,5,17,SUN)
			disc(0,-1,6,SUN)
			_eyes(0,-3)
		3:
			box(-5,-7,11,14,TEAL)
			for n in range(-4,5,3):r(-5,n,10,1,GREEN)
			for n in [-8,5]:box(-7,n,15,3,BROWN)
			r(4,3,7,1,TEAL)
		4:
			r(-8,-7,4,5,GREY)
			r(3,-7,4,5,GREY)
			disc(-1,1,7,GREY)
			_eyes(-1,-1)
			r(5,5,5,2,GREY)
			r(8,1,2,6,GREY)
		5:
			box(-7,-8,14,6,BLUE)
			for dx in [-7,5]:r(dx,-4,2,7,INK)
			box(-8,0,17,4,main)
			for n in range(5):
				r(-7+n*2,n+3,2,1,INK)
				r(6-n*2,n+3,2,1,INK)
		6:
			disc(0,-6,3,SUN)
			box(-6,-5,13,10,BROWN)
			r(-4,-4,2,8,SUN)
			box(-9,3,19,4,SUN)
			r(-2,7,5,2,INK)
		7:
			for n in 3:
				var dx=-7+n*7
				var dy=2-n%2*6
				r(dx-3,dy-5,7,3,RED)
				_clock(dx,dy,4)
		8:
			box(-9,-7,19,14,SUN)
			_eyes(0,-4)
			r(-4,0,2,2,INK)
			r(3,0,2,2,INK)
			r(-2,2,5,1,INK)
			r(-1,6,3,2,BROWN)
		9:
			for dx in [-8,1]:
				box(dx,-8,7,15,BLUE)
				r(dx+1,-6,5,2,PAPER)
				r(dx-2,3,8,4,BLUE)
				r(dx+1,0,4,1,SUN)
				r(dx+2,-1,1,3,SUN)
		10:
			box(-10,-5,21,11,SUN)
			for i in 4:r(-8+4*i,-3,3,4,BLUE)
			for dx in [-6,6]:disc(dx,6,2,INK)
			r(-9,2,18,1,BROWN)
		11:
			box(-9,-5,7,8,BLUE)
			box(-5,-7,13,15,PAPER)
			for i in 4:r(1,i*3-5,6-i%2*3,1,RED)
			r(5,1,3,4,BROWN)
		12:
			r(-3,-10,7,18,BROWN)
			disc(0,-1,7,PAPER)
			r(0,-1,5,1,INK)
			r(-1,-2,3,3,RED)
		13:
			r(-8,4,17,1,GREY)
			for dx in [-9,3]:
				box(dx,-6,7,12,RED)
				r(dx,-5,7,2,PAPER)
				r(dx+1,-2,2,5,PINK)
		14:
			r(-1,-8,2,16,INK)
			r(-7,6,14,2,BROWN)
			r(-10,-4,20,2,BROWN)
			for i in 6:
				r(5+i,-6+i,1,7-i,RED)
				r(-9+i,-6,1,7-i,TEAL)
		15:
			for dx in [-5,5]:_cup(dx,1,GREY)
			_leaf(-5,-6,-1)
		16:
			box(-9,-8,18,4,BLUE)
			r(-1,-5,2,8,BLUE)
			box(-5,0,10,8,BLUE)
			r(-3,2,6,4,accent)
		17:
			box(-10,-7,20,14,BROWN)
			box(-8,-5,16,10,main)
			r(-7,1,14,3,PINK)
			r(-5,-4,3,3,SUN)
		18:
			for i in range(14):
				var w=mini(7,14-i)
				r(-w,i-7,2*w+1,1,INK)
				r(-w+1,i-7,2*w-1,1,RED)
			r(-3,-4,3,4,PAPER)
		19:
			box(-4,-8,9,5,BROWN)
			box(-6,-4,13,12,PAPER)
			for n in 3:
				disc(-3+n*3,4-(n%2)*4,2,RED)
				r(-3+n*3,4-(n%2)*4,1,1,INK)
		20:
			box(-10,-7,21,13,PAPER)
			r(-9,-6,19,6,BLUE)
			r(-9,0,19,5,TEAL)
			r(4,-5,3,3,SUN)
			for dx in [-8,6]:r(dx,5,2,3,INK)
		21:
			r(-1,-8,2,16,BROWN)
			box(-10,-6,21,11,TEAL)
			r(-7,-4,14,6,BLUE)
			r(-6,-3,5,2,PAPER)
			r(1,-1,5,2,PAPER)
		22:
			disc(0,-1,7,accent)
			r(-7,-1,15,6,accent)
			for n in [-7,-1,5]:r(n,4,3,3,accent)
			for dx in [-3,2]:r(dx,-3,2,4,INK)
		23:
			box(-10,-6,21,13,BROWN)
			for i in 3:
				box(-9+i*6,-4,7,9,PAPER)
				r(-7+i*6,-2,3,1,INK)
				r(-5+i*6,-1,1,2,INK)
				r(-6+i*6,2,1,1,INK)
		24:
			disc(0,-5,5,SUN)
			disc(0,-5,3,main)
			for n in 6:
				var dx=-8+3*n
				r(dx,-1,2,7-n%2,[SUN,GREY][n%2])
				r(dx,5-n%2,3,2,BROWN)

func pulse(canvas:Control,px:int,py:int,t:float):
	c=canvas
	x=px
	y=py
	var frame=int(t*3)%4
	match index:
		0,3,4,12,15,21,24:
			for i in 3:r(3+i*3+frame,-6-i,2,1,PAPER)
		1,5,9,10,14,16:
			r(-8+frame*4,-6+frame,2,2,PAPER)
		6,11:
			for n in range(3):r(-3+n*4+frame%2,-9-(frame+n)%3,1,2,Color("ffefcaab"))
		7:
			r(0,frame,1,2,SUN)
		8,13,18,19,20:
			r(8+frame,-9-frame,1,4,PAPER)
			r(6+frame,-6-frame,3,2,PAPER)
			r(9+frame,-9-frame,2,1,PAPER)
		17,22:
			r(-8,-6,2,1,RED if frame%2 else SUN)
		2,23:
			r(-6+frame*3,0,2,1,PAPER)
