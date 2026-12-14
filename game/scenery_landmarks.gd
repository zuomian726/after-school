extends RefCounted

# Tiny map symbols drawn on a three-pixel grid, with (0,0) at the doorstep.
const INK = Color("4b3341")
const MILK = Color("fff0c8")
const BRICK = Color("bd4c3e")
const LIGHT = Color("ffcf56")
const TOMATO = Color("f17943")
const TILE = Color("407579")
const BLUE = Color("407aae")
const SKY = Color("90e0e3")
const HONEY = Color("d7904d")
const WOOD = Color("97553b")
const LEAF = Color("43704b")
const MOSS = Color("89af4b")
var w:CanvasItem
var snow:bool
var crown:Color

func r(x:int,y:int,dx:int,dy:int,c:Color):
	w.draw_rect(Rect2(x,y,dx,dy),c)

func frame(x:int,y:int,dx:int,dy:int,c:Color):
	r(x-1,y-1,dx+2,dy+2,INK)
	r(x,y,dx,dy,c)

func tree(x:int,y:int,pine=false):
	r(x-1,y-8,2,9,INK)
	r(x-1,y-4,1,4,HONEY)
	var tint := LEAF if pine else crown
	for step in 3:
		var d := step+1 if pine else [2,3,2][step] as int
		var top := y-10+step*2
		r(x-d-1,top-1,d*2+3,4,INK)
		r(x-d,top,d*2+1,3,tint)
		r(x-d,top,d+1,1,MILK if snow else tint.lightened(0.31))

func roof(span:int,base:int,h:int,tint:Color):
	for i in h:
		var dx := span-i
		r(-dx,base-i,2*dx+1,1,INK)
		r(-dx+1,base-i,2*dx-1,1,tint.lightened(float(i)*0.08))
		r(-dx+1,base-i,2,1,MILK if snow else tint.lightened(0.43))
		r(dx-2,base-i,2,1,tint.darkened(0.28))
	r(h-span-1,base-h,2*(span-h)+3,1,MILK if snow else INK)
	r(-span,base+1,2*span+1,1,INK)

func house(id:int):
	var wall := MILK
	var tiles := BRICK
	if id in [14,17,18,20,21]:wall=BRICK
	if id in [15,17,20,21,23,29]:tiles=TILE
	if id in [4,22,30]:wall=Color("f4b960")
	if id==22:tiles=BLUE
	if id==29:wall=HONEY
	var dx := 12 if id in [14,15,16,17,18] else 9
	frame(-dx,-9,dx*2,9,wall)
	r(-dx,-8,dx*2,1,wall.darkened(.21))
	r(-dx,-1,dx*2,1,WOOD)
	for x in [-dx+2,dx-5]:
		frame(x,-6,3,3,SKY if id in [15,22,23,29] else LIGHT)
		r(x,-6,1,2,MILK)
	frame(-2,-6,4,6,WOOD)
	r(0,-5,1,5,INK)
	r(-1,-4,1,1,LIGHT)
	r(-3,0,6,1,MILK)
	roof(dx+2,-10,5,tiles)
	if id==17:
		frame(-3,-16,6,8,BRICK)
		roof(5,-16,3,TILE)
		frame(-2,-15,4,4,MILK)
		r(0,-14,1,2,INK)
		r(0,-13,2,1,INK)
	elif id==15:
		for x in [-10,-5,4,9]:
			frame(x,-8,2,8,MILK)
			r(x+1,-7,1,7,HONEY)
		roof(10,-11,6,HONEY)
	elif id==21 or id==20:
		frame(-4,-7,8,7,BRICK)
		for i in 7:
			r(-4+i,-7+i,2,1,MILK)
			r(2-i,-7+i,2,1,MILK)
		if id==20:
			r(-13,0,26,1,BLUE)
			r(-9,1,15,1,SKY)
	elif id in [14,16,18]:
		frame(-4,-15,8,5,MILK)
		if id==18:
			r(-3,-12,6,1,BRICK)
			r(-2,-11,4,2,TOMATO)
		elif id==16:
			r(-2,-14,4,3,BLUE)
			r(-1,-14,2,2,SKY)
		else:r(-3,-14,6,3,HONEY)
	elif id==29:
		for x in [-3,0,3]:r(x-1,-14,2,2,MILK)
		r(-2,-11,4,2,MILK)
	elif id==30:
		for i in 9:r(i*2-9,-9,2,3,MILK if i%2 else BRICK)
		r(-5,-14,10,2,LIGHT)
	elif id==4:
		for i in 3:frame(-14+i*3,-2,2,2,HONEY)
	else:
		frame(5,-17,2,4,WOOD)
		frame(-2,-13,4,3,MILK)
		r(-1,-12,2,2,SKY)

func field(id:int):
	frame(-13,-12,26,12,LEAF if id!=9 else TILE)
	r(-12,-11,24,10,MILK)
	r(-11,-10,22,8,MOSS if id!=9 else TILE)
	if id==11:
		for x in [-9,-6,-3,0,3,6,9]:r(x,-10,1,8,MILK)
		for x in [-10,10]:
			r(x,-17,1,9,INK)
			r(x-3,-14,7,1,LIGHT)
			for d in [-3,3]:r(x+d,-17,1,4,LIGHT)
	elif id==10:
		r(0,-10,1,8,MILK)
		frame(-2,-8,4,4,LEAF)
		for x in [-13,11]:frame(x,-9,2,6,MILK)
		r(-1,-7,2,2,MILK)
	else:
		r(-11,-6,22,1,MILK)
		frame(-1,-13,2,13,SKY)
		r(4,-9,2,2,LIGHT)

func shop(id:int):
	var neon := id==33
	var paper := Color("ffc6e7") if neon else MILK
	frame(-11,-11,22,11,Color("675398") if neon else BRICK)
	frame(-3,-7,6,7,TILE)
	for x in [-10,4]:
		frame(x,-7,6,4,SKY if neon else LIGHT)
		r(x+2,-7,1,4,INK)
		r(x,-7,1,2,paper)
	if id==25:
		for i in 12:r(-12+i*2,-11,2,4,paper if i%2 else TOMATO)
		frame(2,-16,7,4,HONEY)
		r(5,-15,2,2,LIGHT)
	else:
		frame(-12,-12,24,4,paper)
		for i in 8:r(-11+i*3,-11,1,1,BRICK)
		if id==26:
			for i in range(-2,3):frame(i*3-1,-18+absi(i)*2,2,6-absi(i)*2,LIGHT)
		elif id==32:
			frame(-6,-15,12,4,MILK)
			r(-4,-15,8,1,TOMATO)
			r(-5,-13,10,1,LEAF)
			r(-4,-12,8,1,HONEY)
		else:
			frame(-6,-16,12,5,Color("7653bc"))
			r(-5,-14,4,1,SKY)
			r(-4,-15,1,3,SKY)
			r(2,-14,1,1,LIGHT)
			r(4,-15,1,1,paper)

func water(id:int):
	for i in 5:
		var d := 14-absi(i-2)
		r(-d,-10+i*2,d*2,2,BLUE if i%2 else TILE)
		r(-d+i*4,-10+i*2,6,1,SKY)
	if id==3:
		for side in [-1,1]:
			frame(side*8-3,-14,6,10,WOOD)
			tree(side*10,-9,true)
		frame(-5,-14,10,12,SKY)
		for x in [-4,-1,3]:r(x,-14,1,10+x%3,MILK)
		r(-7,-3,14,2,MILK)
	elif id==5:
		frame(-3,-15,6,15,MILK)
		r(-3,-11,6,3,BRICK)
		r(-3,-5,6,3,BRICK)
		frame(-3,-16,6,3,LIGHT)
		roof(5,-17,2,BRICK)
		for i in [0,1,2]:r(5+i*3,-15-i,2,1,LIGHT)
	elif id==13:
		for i in range(-3,4):frame(i*3-2,-8,2,4,HONEY)
		for i in 4:r(-2,-5+i*2,4,1,HONEY)
		for x in [-10,9]:r(x,-10,2,8,WOOD)
	elif id==31:
		r(-2,-14,4,10,MILK)
		frame(-8,-9,16,2,HONEY)
		r(-5,-13,10,2,SKY)
		for x in [-6,-3,2,5]:r(x,-16+absi(x)/3,1,2,BLUE)
	else:
		r(-7,-6,15,2,WOOD)
		r(-5,-4,11,1,HONEY)
		r(0,-16,1,10,INK)
		for i in 7:r(1,-15+i,i+1,1,MILK if id==12 else LIGHT)

func icon(canvas:CanvasItem, at:Vector2, id:int):
	w=canvas
	crown=[Color("e98130"),Color("96acc1"),Color("efaab0"),MOSS][Book.today.season]
	snow=Book.today.season==1
	w.draw_set_transform(at.round(),0,Vector2(3,3))
	r(-12,0,24,2,Color("57364862"))
	r(-9,2,18,1,Color("57364838"))
	match id:
		0:
			frame(-9,-7,18,7,MILK)
			roof(10,-8,7,BLUE)
			for x in [-7,-1,5]:frame(x,-5,2,4,LIGHT)
			for i in 6:frame(i*2-2,-12-i,3,2,HONEY)
			frame(8,-18,4,3,LIGHT)
		1,2,8:
			for i in 13:
				r(-i,-14+i,2*i+1,1,INK)
				if i:r(-i+1,-14+i,2*i-1,1,MILK if i<4 else TILE)
			tree(-11,0,true)
			tree(10,0,true)
			if id==2:
				for i in 9:r(-i,-8+i,2*i+1,1,LIGHT if i<6 else TOMATO)
				r(-1,-5,3,6,INK)
			if id==8:
				for i in 6:r(roundi(sin(i)*3)-2,i-5,4,1,MILK)
			if id==1:
				r(0,-18,1,6,INK)
				r(1,-18,5,3,BRICK)
		3,5,6,12,13,31:water(id)
		7,28:
			if id==7:
				for i in [-9,0,9]:
					tree(i,-4 if i==0 else -1)
					for x in [-3,1]:r(x+i,-9,2,2,BRICK)
			else:
				for i in 9:
					var x := i*3-12
					var y := -5-posmod(i*7,8)
					r(x,y,1,-y,LEAF)
					r(x-2,y,5,2,BRICK if i%2 else MILK)
					r(x-1,y-1,2,4,LIGHT)
		9,10,11:field(id)
		19:
			tree(-11,0)
			tree(10,0)
			for x in [-6,5]:frame(x,-8,1,8,MILK)
			r(-7,-3,14,2,WOOD)
			roof(9,-9,6,TILE)
		24:
			frame(-13,-11,26,10,LIGHT)
			r(-13,-3,26,1,WOOD)
			for i in 6:frame(-12+4*i,-9,3,3,TILE)
			for x in [-10,7]:
				frame(x,-2,3,3,INK)
				r(x+1,-1,1,1,SKY)
			r(11,-5,2,1,MILK)
		25,26,32,33:shop(id)
		27:
			for i in 8:
				var tip := (Vector2(0,-8)+Vector2(8,0).rotated(i*PI/4)).round()
				w.draw_line(Vector2(0,-8),tip,INK,1)
				frame(int(tip.x)-1,int(tip.y)-1,2,2,LIGHT if i%2 else BRICK)
			frame(-1,-9,2,2,MILK)
			r(-6,1,12,1,BRICK)
		34:
			r(-14,-3,28,4,HONEY)
			r(-13,0,11,1,MILK)
			r(0,-12,1,12,WOOD)
			for i in 5:
				r(-2*i-2,-14+i,4*i+4,1,BRICK)
				r(-i,-14+i,2*i+1,1,MILK)
			frame(5,-5,4,4,LIGHT)
		_:house(id)
	w.draw_set_transform(Vector2.ZERO)
