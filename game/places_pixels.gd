extends RefCounted

# Each pair shares a small palette and a 23 x 21 pixel working grid. The
# same art appears at two pixels per dot in town and enlarged in the journal.
const INK=Color("39283e")
const WINE=Color("862e41")
const RED=Color("e45642")
const SUN=Color("ffd863")
const PEACH=Color("ff9961")
const BARK=Color("874f3e")
const OAK=Color("d88b4f")
const SAND=Color("ffd399")
const CREAM=Color("fff5d9")
const FIR=Color("205460")
const JADE=Color("399880")
const MINT=Color("90d690")
const SKY=Color("8eddee")
const BLUE=Color("4369a3")
const HAZE=Color("a39cbd")
const PINK=Color("fb9da8")
const PLUM=Color("865287")
var c:CanvasItem
var beat:int
var lift:int
var trim:Color
var choice:int
var shade:float

func px(x:int,y:int,dx:int,dy:int,col:Color):
	c.draw_rect(Rect2(x,y,dx,dy),col.lerp(Color("242242"),shade) if shade>0 else col)

func box(x:int,y:int,dx:int,dy:int,col:Color):
	px(x-1,y-1,dx+2,dy+2,INK)
	px(x,y,dx,dy,col)

func disc(x:int,y:int,r:int,col:Color):
	px(x-r-1,y-r+1,r*2+3,r*2-1,INK)
	px(x-r+1,y-r-1,r*2-1,r*2+3,INK)
	px(x-r,y-r,r*2+1,r*2+1,INK)
	px(x-r+1,y-r,r*2-1,r*2+1,col)
	px(x-r,y-r+1,r*2+1,r*2-1,col)
	px(x-r+1,y-r+1,maxi(1,r-1),1,col.lightened(.42))
	px(x-r+1,y+r-1,2*r-1,1,col.darkened(.2))

func bar(x:int,y:int,end_x:int,end_y:int,col:Color):
	var span:=maxi(1,maxi(absi(end_x-x),absi(end_y-y)))
	for i in span+1:
		var f:=float(i)/span
		px(roundi(lerpf(x,end_x,f)),roundi(lerpf(y,end_y,f)),1,1,col)

func note(x:int,y:int):
	px(x,y,1,5,INK)
	px(x-2,y+4,2,2,INK)
	px(x+1,y,2,2,trim)

func mark(x:int,y:int,col:Color):
	px(x-1,y-1,1,1,col)
	px(x+1,y-1,1,1,col)
	px(x-1,y,3,1,col)
	px(x,y+1,1,1,col)

func text_lines(x:int,y:int,width:int):
	for i in 3:px(x,y+i*2,width-i%2*2,1,BARK if i==0 else OAK)

func book():
	box(-7,-7,14,14,BARK)
	px(-6,-7,12,13,CREAM)
	px(-4,-7,1,13,SAND)
	px(-2,-4,7,2,trim)
	text_lines(-2,0,6)
	px(3,4,2,4,RED)

func mug(color:Color):
	box(4,-3,4,7,CREAM)
	px(5,-2,2,5,INK)
	box(-6,-5,11,11,color)
	px(-6,-5,11,2,CREAM)
	px(-5,-2,1,6,CREAM)
	px(-4,5,8,1,color.darkened(.31))
	mark(0,1,SUN)
	px(-3+lift,-9,1,2,CREAM)

func wood_sign(color:Color):
	box(-1,-5,2,14,OAK)
	box(-8,-6,15,8,color)
	px(-8,-6,14,1,SAND)
	px(-8,1,14,1,color.darkened(.29))
	px(5,-4,1,1,INK)

func flag(cloth:Color):
	box(-7,-7,1,15,OAK)
	disc(-7,-8,1,SUN)
	box(-9,8,6,1,BARK)
	for i in 14:
		var dy=roundi(sin(i*.43+beat*1.57))
		px(-5+i,-7+dy,1,9,INK)
		px(-5+i,-6+dy,1,7,cloth)
		px(-5+i,-6+dy,1,1,cloth.lightened(.35))
	px(-5,0,2,1,INK)

func sprout(x:int,y:int):
	px(x,y,1,6,FIR)
	px(x-4,y-1,4,2,FIR)
	px(x-3,y,3,2,JADE)
	px(x+1,y-3,4,2,FIR)
	px(x+1,y-2,3,2,MINT)
	px(x,y-1,2,1,JADE)

func fish(x:int,y:int,color:Color):
	box(x-5,y-2,10,5,color)
	px(x-3,y-3,5,1,color)
	px(x-3,y-1,1,1,INK)
	px(x-2,y-2,2,1,CREAM)
	px(x+2,y-2,1,5,SAND)
	for i in 3:px(x+5+i,y-i,1,2*i+1,color)

func duck():
	disc(3,-3,4,SUN)
	px(4,-4,1,2,INK)
	box(7,-2,3,1,PEACH)
	px(-9,0,14,5,INK)
	px(-7,5,10,2,INK)
	px(-8,1,13,3,SUN)
	px(-6,4,9,2,SUN)
	px(-6,1,6,2,PEACH)
	px(-9,7,6,1,SKY)
	px(1,7+lift,6,1,SKY)

func faces(x:int,y:int):
	for d in [-1,1]:
		px(x+d*3,y,1,2 if beat!=3 else 1,INK)
		px(x+d*4,y+2,1,1,PINK)
	px(x-1,y+2,3,1,INK)

func fox():
	for x in [-6,3]:
		box(x,-8,3,5,PEACH)
		px(x+1,-7,1,3,WINE)
	box(-6,-4,12,8,OAK)
	px(-5,-4,10,6,PEACH)
	px(-6,1,12,2,CREAM)
	px(-3,3,6,1,CREAM)
	faces(0,-1)
	box(-4,5,8,2,BARK)
	px(-3,5,6,1,SAND)

func paint(canvas:CanvasItem,p:Vector2,site:int,part:int,branch:int,t:float,scale_px:int=2,night:float=0.0):
	c=canvas
	beat=int(t*3.4+site)%4
	lift=[0,1,0,-1][beat]
	choice=branch
	trim=JADE if choice==1 else RED if choice==0 else [PLUM,BLUE,RED,JADE][site%4]
	shade=clampf(night*.29,0,.29)
	c.draw_set_transform(p.round(),0,Vector2.ONE*scale_px)
	c.draw_rect(Rect2(-9,8,18,2),Color("29163169"))
	c.draw_rect(Rect2(-6,10,12,1),Color("2916313b"))
	var id:=site*2+part
	if id<28:_north(id)
	elif id<48:_middle(id)
	else:_south(id)
	c.draw_set_transform(Vector2.ZERO)
	c=null

func _north(id:int):
	match id:
		0: # headphones
			box(-6,-8,12,2,RED)
			for side in [-1,1]:
				box(side*7-1,-5,2,10,WINE)
				disc(side*6,3,4,RED)
				px(side*5-1,1,2,5,INK)
				px(side*7,0,1,3,PINK)
			note(1,-3+lift)
		1:
			box(-9,-5,18,12,HAZE)
			px(-8,-4,16,9,CREAM)
			px(-7,-4,14,2,trim)
			box(-6,0,12,3,BARK)
			for x in [-4,4]:
				disc(x,1,2,CREAM)
				px(x+lift,0,1,2,INK)
			px(-5,5,10,2,INK)
		2:
			box(-9,-6,1,15,BARK)
			for i in 15:
				var top: int=-7+roundi(i*.17)+roundi(sin(beat*1.57+i*.24))
				var height:=10-floori(i*.31)
				px(-7+i,top,1,height,INK)
				px(-7+i,top+1,1,height-2,RED if i%6<3 else CREAM)
			px(1,-4,3,3,trim)
		3:book()
		4:
			box(-5,-8,10,7,HAZE)
			px(-4,-7,8,5,INK)
			box(-6,-2,12,9,BLUE)
			px(-5,-2,10,6,SKY)
			box(-7,-3,14,1,CREAM)
			box(-2,-5,4,1,RED)
			for i in 4:px(6+i,2-i,2,4,BLUE)
			px(-4,0,2,4,CREAM)
		5:
			for i in 12:px(-5+i,-5+i,3,4,INK)
			bar(-4,-4,7,7,SAND)
			bar(-4,-3,6,7,OAK)
			disc(-4,-4,4,OAK)
			px(-5,-5,4,3,BARK)
			px(-4,-6,2,2,PEACH)
		6:
			box(-1,-1,2,10,BARK)
			disc(0,-1,7,OAK)
			disc(0,-1,5,FIR)
			for i in 6:
				var a:=TAU*(i+beat*.25)/6
				bar(0,-1,roundi(cos(a)*6),roundi(sin(a)*6)-1,SAND)
			disc(0,-1,2,RED)
			px(-9,7,6,1,SKY)
		7:
			disc(0,1,6,JADE)
			for x in [-4,4]:
				disc(x,-4,3,MINT)
				px(x,-5,2,2,INK)
				box(x-2,6,5,2,JADE)
			px(-4,1,9,1,INK)
			px(-2,2,5,1+beat%2,WINE)
		8:
			box(-7,-1,14,8,BARK)
			for i in 4:px(-6+i*4,0,1,6,OAK)
			box(-9,-5,18,6,SAND)
			box(-6,-4,11,4,OAK)
			px(-3,-3,6,2,SAND)
			px(-1,-2,2,1,BARK)
			sprout(-6,-7)
		9:
			disc(-4,-1,5,BARK)
			disc(-4,-1,3,OAK)
			disc(2,3,4,OAK)
			disc(4,-4,4,SAND)
			px(2,-9,2,3,BARK)
			px(6,-5,1,2,INK)
			px(8,-3,2,1,INK)
			px(4,1,3,3,trim)
			px(-5,7,12,1,BARK)
		10:
			box(-2,0,4,8,BARK)
			box(-7,-6,14,10,BLUE)
			px(-6,-7,12,1,INK)
			px(-5,-7,10,2,SKY)
			px(-5,-3,10,2,INK)
			px(-3,1,6,2,CREAM)
			box(7,-8,1,8,RED)
			px(4,-8,3,3,RED)
		11:
			box(-8,-4,16,11,CREAM)
			for i in 8:
				px(-8+i,-4+i,2,1,BLUE)
				px(6-i,-4+i,2,1,BLUE)
			disc(0,3,2,trim)
		12:duck()
		13:
			flag(trim)
			px(0,-3,5,2,SUN)
			px(3,-5,2,3,SUN)
		14:
			box(-6,-7,12,7,OAK)
			px(-5,-6,10,5,INK)
			for i in [-5,0,5]:
				disc(i,-2,3,MINT if i else SUN)
				px(i,-6,1,2,BARK)
			box(-7,0,14,7,OAK)
			for i in 3:px(-6+i,1+i*2,13-i,1,SAND)
			for i in [-5,1,4]:px(i,0,1,7,BARK)
			box(-9,-1,18,1,SAND)
		15,45:
			box(-6,-4,12,12,SKY)
			px(-5,0,10,7,OAK if id==45 else trim)
			px(-5,1,1,5,CREAM)
			if id==45:sprout(0,-6)
			else:
				box(-7,-7,14,3,trim)
				for i in 5:px(-6+i*3,-7,1,3,CREAM)
				px(-3,1,6,4,CREAM)
				mark(0,3,trim)
		16:
			for i in 2:
				var x:=-9+i*7
				var y:=-6+i*7
				box(x,y,6,5,RED if i else BLUE)
				box(x,y+3,11,3,RED if i else BLUE)
				px(x,y+5,11,1,CREAM)
				for j in 2:px(x+3+j*2,y+1+j,2,1,CREAM)
		17:
			wood_sign(OAK)
			px(-2,-4,3,4,INK)
			for i in 3:px(-4+i*2,-5,1,1,INK)
			px(-2,1,3,1,INK)
		18:
			box(-1,2,2,7,OAK)
			disc(0,-3,5,RED)
			disc(0,-3,4,FIR)
			px(-4,-4,9,1,CREAM)
			px(1,-7,1,9,CREAM)
		19,31:
			box(-9,-6,18,13,CREAM)
			px(-8,-5,7,10,SAND)
			px(0,-6,1,12,OAK)
			text_lines(2,-3,6)
			if id==19:
				disc(-5,0,2,trim)
				if choice==0:
					for x in [-6,-4]:px(x,-5,1,4,trim)
				else:px(-5,-3,3,4,SAND)
			else:box(-6,-3,3,6,BLUE)
		20:
			flag(RED)
			px(-1,-5,5,3,CREAM)
		21:
			box(-7,4,1,4,BARK)
			box(6,4,1,4,BARK)
			box(-10,-6,20,11,FIR)
			for x in [-5,5]:
				box(x-3,-5,6,9,CREAM)
				px(x-1,-3,2,5,INK)
				px(x-2,-2,2,1,INK)
				px(x-2,1,4,1,INK)
			px(-9,-1,18,1,HAZE)
		22:
			box(-7,-4,14,11,RED)
			for i in [-6,-2,2]:
				bar(i,-2,i+2,5,CREAM)
				bar(i+2,5,i+4,-2,CREAM)
			box(-8,-6,16,3,SAND)
			px(-7,-5,14,1,CREAM)
			box(-8,6,16,1,SUN)
		23:
			for side in [-1,1]:
				bar(-6*side,8,4*side,-5,INK)
				bar(-6*side+1,8,4*side+1,-5,SAND)
				disc(5*side,-6,3,trim)
		24:
			box(-3,-9,6,18,SAND)
			for i in 8:px(-3,i*2-8,2+i%2*2,1,WINE)
			px(-8,4+lift,13,2,SKY)
			px(-4,7,12,1,BLUE)
		25:
			box(-6,-3,12,11,OAK)
			for i in 6:px(-1-i,-9+i,2+i*2,2,trim)
			disc(0,0,3,INK)
			px(-3,4,6,1,SAND)
		26:
			disc(0,-7,2,BARK)
			box(-5,-4,10,8,OAK)
			px(-4,-4,7,7,SUN)
			px(-3,-3,2,4,CREAM)
			box(-7,4,14,2,SUN)
			box(lift-1,8,2,1,BARK)
		27:
			mug(BLUE)
			for i in [-2,1,4]:px(-4,i,8,1,CREAM)

func _middle(id:int):
	match id:
		28:
			box(-6,-7,12,5,BARK)
			box(-9,-4,16,11,OAK)
			disc(-4,1,4,FIR)
			for y in [-1,1,3]:px(-7,y,7,1,HAZE)
			box(2,-2,4,2,CREAM)
			px(3+lift,-2,1,2,RED)
			disc(4,4,1,RED)
			box(8,0,1,4,HAZE)
			px(9,4,2,1,INK)
		29:
			box(-1,1,2,8,HAZE)
			box(-5,8,10,1,INK)
			box(-4,-8,8,10,HAZE)
			for i in 4:px(-3,-7+i*2,7,1,INK)
			px(-3,0,6,1,trim)
			note(8,-6+lift)
		30:
			box(-9,-4,18,12,BARK)
			for i in 5:
				var d=2+i%3
				box(-7+3*i,-5-d,2,9,[RED,BLUE,JADE,SUN,PLUM][i])
				px(-7+3*i,-4-d,2,1,CREAM)
			px(-9,0,18,7,OAK)
			px(-9,0,18,1,SAND)
			box(-3,2,6,3,CREAM)
			px(-2,3,4,1,BARK)
		31:_north(id)
		32,33:
			box(-3,-7,6,12,CREAM)
			box(-7,3,10,4,CREAM)
			if id==32:
				box(-4,-8,8,2,BLUE)
				px(-3,-4,6,1,RED)
				px(-7,3,3,4,PEACH)
			else:
				if choice==0:
					for x in [-3,2]:box(x,-9,2,4,PINK)
				box(-5,-5,10,6,SAND)
				faces(0,-4)
				box(-5,2+lift,10,2,WINE)
				if choice==1:
					for i in 4:px(-4+2*i,2+lift,1,1,CREAM)
		34:fox()
		35:
			wood_sign(SAND)
			var side: int=1 if choice==1 else -1
			px(-5,-3,10,2,INK)
			for i in 3:px((i+4)*side,-5+i,1,6-i*2,INK)
			px(0,-7,3,2,trim)
		36:
			for side in [-1,1]:
				for i in 10:
					var x: int=(-5+i)*side
					px(x,-2+i,3,2,INK)
					px(x+1,-2+i,1,1,SAND)
			box(-8,-6,16,4,BLUE)
			px(-7,-6,14,1,SKY)
			px(-3,-4,6,1,CREAM)
		37:
			for i in 4:
				var x:=i*3-5
				var y:=-8+i%3*2
				box(x,y,2,10,[RED,SUN,BLUE,FIR][i])
				px(x,y-2,1,2,INK)
			box(-6,-1,12,9,trim)
			px(-5,0,1,6,CREAM)
			mark(0,4,SAND)
		38:
			box(-9,-4,18,10,WINE)
			px(-8,-5,16,9,RED)
			for i in [-7,-1,5]:px(i,-5,2,9,PINK)
			for i in [-3,1]:px(-8,i,16,2,SAND)
			for x in [-6,0,6]:px(x,-1,1,1,WINE)
		39:
			for x in [-7,6]:box(x,1,1,7,BARK)
			for y in [-5,-2,3]:box(-9,y,18,2,OAK)
			for x in [-9,8]:box(x,-1,1,5,FIR)
			if choice==1:disc(4,1,2,BARK)
			else:disc(0,2,2,RED)
		40:
			for i in 15:
				px(-8+i,6-i,3,3,INK)
				px(-7+i,7-i,1,1,SAND)
			for j in 7:
				px(-10+j,3-j,6,6,INK)
				px(-9+j,4-j,4,4,trim)
				px(-8+j,4-j,1,2,SAND)
			box(5,-9,4,2,OAK)
		41:
			px(-1,-9,1,12,INK)
			for i in 8:px(0,-8+i,1+i,1,CREAM if i<5 else trim)
			for i in 5:px(-9+i,2+i,18-i*2,2,INK)
			px(-7,3,14,2,OAK)
			px(-5,5,10,1,trim)
			px(-8,8,10,1,SKY)
		42:
			box(-1,0,2,9,BARK)
			box(-9,0,18,2,OAK)
			box(-4,-1,8,7,BLUE)
			disc(0,-4,4,SAND)
			px(-6,-7,13,2,OAK)
			px(-4,-9,9,3,OAK)
			faces(0,-4)
			px(-4,1,8,2,RED)
		43:
			box(-5,-6,10,7,OAK)
			px(-4,-7,8,3,SAND)
			px(-5,-1,10,2,trim)
			box(-9,2,18,3,OAK)
			px(-8,2,16,1,SAND)
			px(5,-9,1,7,MINT)
		44:
			for i in 10:
				var k:=floori(i*.25)
				px(-7+k,i-2,14-2*k,1,INK)
				px(-6+k,i-2,12-2*k,1,RED)
			box(-8,-4,16,3,PEACH)
			bar(0,-2,-2,2,INK)
			bar(-2,2,0,6,INK)
			sprout(3,-7)
		45:_north(id)
		46:
			box(-8,-8,16,2,OAK)
			for i in 4:
				var x: int=i*4-6
				var y: int=i%3*2
				px(x,-6,1,4,INK)
				box(x+lift,-3,2,6+y,SKY if i%2 else SUN)
				px(x+lift,-2,1,4,CREAM)
		47:
			for i in 15:
				px(-9+i,-7+i,4,2,INK)
				px(-8+i,-7+i,2,1,trim)
				px(5-i,-7+i,4,2,INK)
				px(6-i,-7+i,2,1,SAND)
			disc(0,0,3,HAZE)
			px(-1,-1,3,3,INK)
			px(0,0,1,1,CREAM)

func _south(id:int):
	match id:
		48:
			box(0,-6,1,13,HAZE)
			px(-3,7,5,2,INK)
			px(-3,5,2,3,INK)
			for i in 7:
				var d:=mini(9,i*2+2)
				px(-d,-8+i,2*d+1,1,INK)
				px(-d+1,-8+i,2*d-1,1,BLUE)
				px(-i+1,-8+i,i,1,SKY)
			for x in [-8,-2,4]:px(x,-1,5,1,FIR)
			px(7,1+lift,1,2,SKY)
		49:
			for i in 3:
				box(-6+i*5,-7+i%2,2,10,[trim,SKY,PLUM][i])
				px(-6+i*5,-9+i%2,1,2,INK)
			box(-7,-1,14,9,OAK)
			box(-8,-2,16,2,SUN)
			px(-5,1,2,6,SAND)
			mark(1,4,SUN)
		50:
			box(-9,5,18,3,BARK)
			box(2,-5,6,10,FIR)
			disc(8,-2,2,HAZE)
			box(-8,-6,15,4,JADE)
			box(-8,-1,3,2,FIR)
			px(-7,2+lift,1,3,INK)
			box(2,-9,3,2,RED)
			px(-4,-5,6,1,CREAM)
			px(-8,4,8,1,PINK)
		51:
			box(-6,-8,12,6,BARK)
			px(-5,-7,10,4,INK)
			box(-9,-3,18,11,BLUE)
			box(-8,-4,16,5,FIR)
			px(-1,0,3,4,SUN)
			px(3,2,4,4,trim)
			px(4,3,2,1,CREAM)
		52:
			box(-9,-2,18,10,INK)
			for i in 4:
				px(-9+i*5,-5-i%2,3,3,CREAM)
				px(-9+i*5,-2,3,2,HAZE)
			px(-8,1,16,1,CREAM)
			px(-6,3,5,2,SUN)
			px(2,3,4,2,CREAM)
		53:
			disc(0,0,8,HAZE)
			for i in 5:
				var angle:=TAU*(i+beat*.25)/5
				disc(roundi(sin(angle)*5),roundi(cos(angle)*5),2,INK)
			disc(0,0,1,trim)
		54:
			box(0,-9,1,17,SUN)
			box(-6,-1,12,5,SAND)
			box(3,-7,5,6,OAK)
			px(6,-8,2,2,INK)
			px(6,-5,1,1,INK)
			px(7,-3,4,3,SAND)
			px(-9,-2+lift,4,6,BARK)
			box(-3,-2,5,3,RED)
			for x in [-5,4]:px(x,4,2,4,BARK)
			box(-8,8,16,1,RED)
		55:
			for i in 3:box(-3+i*3,1,5,5,[SUN,RED,JADE][i])
			disc(-3,-1,7,trim)
			disc(-3,-1,4,SAND)
			disc(-3,-1,2,INK)
			for x in [5,8]:px(x,1,1,5,CREAM)
		56:
			box(-7,-4,14,12,OAK)
			for i in 6:px(-2-i,-9+i,4+i*2,2,BARK)
			for y in [-2,2,6]:
				for x in [-5,0,5]:disc(x,y,1,FIR)
			px(7,-7+lift,3,2,SUN)
		57:
			for i in 8:
				px(0+i,i-1,4,4,INK)
				px(1+i,i,2,2,trim)
			disc(-3,-3,6,HAZE)
			disc(-3,-3,4,SKY)
			px(-5,-6,2,3,CREAM)
			px(-2,-1,2,1,CREAM)
		58:
			box(-8,-4,16,12,OAK)
			for i in 7:px(-2-i,-9+i,4+i*2,2,SAND)
			disc(0,3,5,BARK)
			box(-4,2,8,5,INK)
			px(-3,5,3,2,CREAM)
			if beat==2:px(2,3,2,1,MINT)
		59:
			fish(-1,0,trim)
			for i in 3:px(-4+i*2,1,1,1,SAND)
			if choice==0:bar(6,0,10,-6,trim)
		60:
			disc(-4,-5,3,OAK)
			disc(4,-5,3,OAK)
			disc(0,2,6,PEACH)
			disc(0,2,4,BARK)
			px(-4,-6,1,5,SAND)
			px(3,-6,1,5,SAND)
		61:
			box(-5,-7 if choice else -3,3,7,SAND)
			box(2,-8,3,8,SAND)
			disc(0,2,6,OAK)
			px(-4,-2,9,6,SAND)
			faces(0,0)
		62:
			for i in 16:
				var d:=2+floori(i*.29)
				px(-d,-8+i,2*d+1,1,INK)
				px(-d+1,-8+i,2*d-1,1,BARK)
			px(-1,-6,3,10,SAND)
			bar(0,5,lift*5,-6,CREAM)
			box(lift*4-1,-5,2,2,RED)
			box(-7,7,14,1,OAK)
		63:
			box(-10,-4,20,9,BLUE)
			px(-9,-3,18,7,HAZE)
			for i in 7:box(-9+i*3,-1,1,2,INK)
			px(-9,-3,18,1,CREAM)
			note(5,-10+lift)
		64:
			for x in [-8,1]:
				box(x+1,-7,4,3,HAZE)
				box(x,-3,6,10,CREAM if x<0 else BARK)
				px(x+1,-2,1,6,SKY)
				for j in 2:px(x+1+j*2,-7,1,1,INK)
				px(x,1,6,2,trim)
		65:
			box(-4,-7,8,5,HAZE)
			box(-9,-3,18,11,trim)
			box(-10,-4,20,3,trim.lightened(.33))
			box(-2,-1,4,3,SUN)
			px(-7,4,14,1,SAND)
		66:
			box(-9,3,18,5,BLUE)
			px(-8,3,16,1,SKY)
			box(5,1,2,1,SUN)
			box(-3,-4,2,6,HAZE)
			disc(-2,-5,4,RED)
			px(-4,-7,3,1,CREAM)
		67:
			box(-8,-5,16,11,FIR)
			for x in [-7,4]:
				box(x,-8,3,4,trim)
				px(x+1,-7,1,2,PINK)
			px(-7,-4,14,9,JADE)
			faces(0,0)
			for x in [-6,3]:box(x,7+lift,3,1,SUN)
		68:
			disc(0,-4,5,SAND)
			box(-4,-3,8,10,SAND)
			box(-3,7,6,1,OAK)
			for side in [-1,1]:
				for i in 5:px(i*side-1,-5+i,2,4,trim)
			px(-2,5,4,1,RED)
		69:
			flag(trim)
			px(0,-4,3,4,SAND)
			for x in [0,2,4]:px(x,-6,1,1,CREAM)
