extends RefCounted

const Objects=preload("res://game/visits_objects.gd")
const INK=Color("3d263b")
const MILK=Color("fff2d1")
const GOLD=Color("ffcb63")
const NIGHT=Color("30263f")
const SHADOW=Color("3c173748")
const LIGHT=Color("fff3bf47")
const LEAF=Color("397061")

# wall / quilt / piping / timber / plan (bed side, chest side, footboard
# depth, window treatment). Designed in 320 × 180 floor coordinates.
const STYLES=[
	["edbe91","328483","ffc55a","a65943", 4],  # lake atlas
	["8799b4","ad3842","ffb349","815052", 3],  # varsity red
	["efab97","725696","ffdc68","a6654e",10],  # two-color laces
	["b6c498","436d62","f4da87","96644a",13],  # pressed grass
	["bea9be","637599","ffcbad","986055", 8],  # gray kitten
	["9bbacf","304f84","f1a64e","815141", 7],  # notebook ink
	["ffc477","268982","fa714b","98503e", 2],  # lemon stand
	["9ebfb8","416591","ffc854","975f48", 9],  # neat rows
	["c4887f","88395d","f3bd51","6f4151",12],  # stage velvet
	["7eb4ad","225e87","ef8b37","9d6047", 5],  # away colors
	["9aafba","904154","ffe4a3","754858",14],  # road film
	["f4ca92","9d5140","ffdc75","925244", 1],  # pie crust
	["a4b3ba","365676","e7af51","815041", 6],  # graph paper
	["b398ab","5a507b","f7ab8b","86535b",11],  # soft signals
	["99bbb6","247266","f6deaa","8a5d42", 0],  # court green
	["efb69e","428b79","f7d793","ae7152",15],  # fresh mint
	["ae8d81","3d526f","ffb936","76434a", 9],  # bus stop
	["82809e","423853","f07f65","794355", 2],  # darkroom red
	["b490a3","763660","f9b753","884554", 7],  # record jackets
	["c09e83","366976","f48d5b","784448",12],  # amplifier cloth
	["e99a9d","ad3c61","ffd271","935055", 3],  # cinema seats
	["93bdcc","4b6398","ff9858","a96c50",14],  # lake reflections
	["707da0","524279","69e2ce","67425b", 5],  # cabinet glow
	["dfbf8e","8e3944","ffc863","814a3e", 8],  # printer’s red
	["a5b69d","426975","ebae65","925640",11]   # street maps
]

var c:Control
var objects=Objects.new()
var index:int
var resident=-1
var plan:int
var wall:Color
var quilt:Color
var trim:Color
var wood:Color
var dark:Color
var boards:Color
var mirror:bool
var chest:int
var plant:int
var foot:int
var host:Vector2
var night:bool
var winter:bool

func setup(who:int):
	resident=who-25
	index=who if who<25 else preload("res://game/neighbours_stories.gd").theme(who)[0]
	var palette=STYLES[index]
	wall=Color(palette[0])
	quilt=Color(palette[1])
	trim=Color(palette[2])
	wood=Color(palette[3])
	plan=palette[4]
	if resident>=0:
		# Five households per craft. Keep the craft props but vary the plan,
		# wallpaper, textiles and window trim independently of the host sprite.
		var family=floori(resident/12.0)
		var accent=STYLES[[21,11,3,18,5][family]]
		plan=plan^[1,6,11,12,15][family]
		wall=wall.lerp(Color(accent[0]),.48)
		quilt=quilt.lerp(Color(accent[1]),.40)
		trim=trim.lerp(Color(accent[2]),.55)
		wood=wood.lerp(Color(accent[3]),.35)
	dark=wood.lerp(INK,.56)
	boards=wood.lerp(Color("ffc683"),.55)
	mirror=bool(plan&1)
	chest=106 if plan&2 else 194
	plant=210 if plan&2 else 99
	foot=134 if plan&4 else 124
	host=Vector2(172 if plan&2 else 140,116+index%4*2)
	winter=Book.today.season==1

func _point(pos:Vector2) -> Vector2:
	return Vector2(320-pos.x,pos.y) if mirror else pos

func _rect(rect:Rect2) -> Rect2:
	return Rect2(320-rect.end.x,rect.position.y,rect.size.x,rect.size.y) if mirror else rect

func _spot(anchor:Vector2,mark:Vector2,approach:Vector2,hit:Rect2) -> Dictionary:
	return {"anchor":_point(anchor),"mark":_point(mark),"approach":_point(approach),"hit":_rect(hit)}

func spots() -> Array:
	return [
		_spot(host,host-Vector2(0,47),host+Vector2(23 if plan&2 else -23,4),Rect2(host-Vector2(15,34),Vector2(30,37))),
		_spot(Vector2(264,91),Vector2(262,56),Vector2(244,119),Rect2(224,59,85,61)),
		_spot(Vector2(chest,95),Vector2(chest,54),Vector2(chest,107),Rect2(chest-21,61,42,39)),
		_spot(Vector2(44,foot),Vector2(45,84),Vector2(48,foot+9),Rect2(11,65,66,foot-64))
	]

func obstacles() -> Array:
	return [
		_rect(Rect2(11,80,66,foot-79)),_rect(Rect2(225,80,83,30)),
		_rect(Rect2(256,105,21,17)),_rect(Rect2(chest-20,80,40,19)),
		_rect(Rect2(plant-8,81,16,15)),_rect(Rect2(host-Vector2(7,5),Vector2(14,10)))
	]

func _begin(canvas:Control):
	c=canvas
	c.draw_set_transform(Vector2(1280 if mirror else 0,0),0,Vector2(-4 if mirror else 4,4))

func r(x:int,y:int,w:int,h:int,color:Color):
	c.draw_rect(Rect2(x,y,w,h),color)

func box(x:int,y:int,w:int,h:int,color:Color,edge:Color=INK):
	r(x,y,w,h,edge)
	r(x+1,y+1,w-2,h-2,color)

func _glow(x:int,y:int,radius:int,tint:Color):
	for size in range(radius,1,-3):
		for row in range(-size,size+1,2):
			var half=roundi(sqrt(size*size-row*row))
			if half:r(x-half,y+row,2*half,2,tint)

func paint(canvas:Control,done:int,chapter:int):
	_begin(canvas)
	night=Book.hero.time>=1200
	objects.setup(canvas,index,quilt,trim)
	r(0,0,320,180,NIGHT)
	_wall()
	_floor()
	_window()
	_gallery()
	_shelf()
	_garland()
	_bed(done&8)
	_planter(plant)
	_keepsake(chapter)
	_desk(done&2)
	# Warm task lights pool over the paper, tinting the wood at night.
	_glow(293,68,24,Color("ffc3520b" if night else "ffe08808"))
	_glow(85,49,14,Color("ffca5b0b"))
	if night:r(0,15,320,148,Color("301e5214"))
	r(0,14,320,1,trim)
	r(0,162,320,1,INK)
	r(0,163,320,1,trim)
	c.draw_set_transform(Vector2.ZERO)

func _wall():
	r(0,15,320,68,wall)
	var tint=quilt.lerp(wall,.78)
	for line in 33:
		var x=line*10
		if index in [5,12,23,24]:
			r(x,16,1,46,tint)
			if line<5:r(0,line*10+19,320,1,tint)
		elif index%3==0:
			r(x,16,2,45,tint)
			r(x+2,16,1,45,wall.lightened(.13))
		else:
			for band in 4:
				var y=21+band*12
				var px=x+(band%2)*5
				r(px,y-1,1,3,tint)
				r(px-1,y,3,1,tint)
				if index%3==1:r(px,y,1,1,wall.lightened(.23))
	r(0,15,320,3,dark)
	r(0,18,320,1,boards)
	r(0,19,320,2,SHADOW)
	r(0,60,320,25,dark)
	for x in range(1,320,8):
		r(x,62,7,19,wood)
		r(x,63,1,17,boards)
		r(x+5,65+(x%4),1,9,SHADOW)
	r(0,60,320,1,boards)
	r(0,61,320,1,wood)
	r(0,79,320,1,boards)
	r(0,80,320,3,dark)
	for x in [0,313]:
		r(x,15,7,68,dark)
		r(x+2,15,3,67,wood)
		r(x+2,16,1,66,boards)

func _floor():
	r(0,83,320,79,wood)
	for row in 10:
		var y=83+row*8
		for col in range(-1,8):
			var x=col*48+((row*19+index*3)%47)
			var seed=absi(index*13+row*29+col*41)
			var plank=boards.lerp(wood,(seed%6)*.042)
			r(x+1,y,47,7,plank)
			r(x+1,y,47,1,plank.lightened(.09))
			r(x+4+seed%11,y+3,7+seed%17,1,Color("fce3a237"))
			r(x+20+seed%9,y+5,5+seed%13,1,Color("84373d36"))
			if seed%3==0:
				r(x+30,y+2,5,2,wood)
				r(x+31,y+2,3,1,boards)
			r(x+2,y+5,1,1,wood)
	r(0,83,320,6,SHADOW)
	for x in [0,315]:r(x,83,5,79,SHADOW)
	# Staggered window light across the plank seams.
	for step in 15:
		r(121-step*3,86+step*4,29,4,Color("ffe78926" if not night else "b4ddff15"))
		r(154-step*3,86+step*4,26,4,Color("ffe78926" if not night else "b4ddff15"))
	var x0=87 if plan&8 else 92
	var w=320-x0*2
	var color=quilt.lerp(wall,.22)
	r(x0+2,106,w,46,SHADOW)
	for x in [x0-3,x0+w]:
		for n in range(106,148,3):r(x,n,3,2,MILK)
	box(x0,104,w,46,color,dark)
	box(x0+3,106,w-6,41,color,trim)
	box(x0+6,108,w-12,37,color,quilt)
	for n in range(0,7):
		var x=100+n*20
		for y in [111,141]:
			r(x-2,y,5,1,trim)
			r(x-1,y-1,3,3,trim)
			r(x,y,1,1,quilt)
	var stitch=Color(MILK,.58)
	match index:
		1,5,6,3,9,10:
			box(109,115,102,23,color,stitch)
			if index in [3,9,10]:
				for x in range(111,205,14):r(x,116,7,21,Color(LEAF,.27))
			r(159,115,1,23,stitch)
			for x in [109,196]:
				box(x,121,15,11,color,stitch)
				if index in [1,5,6]:
					r(x+1,122,13,9,Color(trim,.46))
					r(x+6,125,3,3,MILK)
			for n in range(-6,7):
				var step=roundi(sqrt(36-n*n)*1.5)
				for sign_x in [-1,1]:r(159+step*sign_x,126+n,2,1,stitch)
		2,4,7,8,14,15:
			box(108,115,104,23,color,stitch)
			for x in [129,190]:r(x,116,1,21,stitch)
			if index in [4,14,15]:
				for y in [118,134]:r(109,y,102,1,stitch)
				r(129,126,62,1,stitch)
			for y in range(115,138,3):r(158,y,3,2,trim)
		11,12,13:
			box(108,115,104,23,color,stitch)
			for x in [109,201]:r(x,116,10,21,Color(trim,.63))
			for x in range(120,201,10):
				r(x,116,1,21,stitch)
				for y in [121,131]:
					for n in 3:r(x+n*3,y,1,2,stitch)
		0,21:
			for band in 3:
				for x in range(105,215):
					var y=116+band*8+roundi(sin(x*.26+band)*1.8)
					r(x,y,1,3,[stitch,Color(trim,.65),Color(quilt,.68)][band])
		17,20:
			for n in range(105,215,14):
				box(n,120,13,13,quilt,trim)
				for y in [116,135]:
					for hole in 3:r(n+1+hole*4,y,3,2,stitch)
		18,19:
			for x in range(104,215,5):
				var h=2+(x*7+index*3)%10
				r(x,126-h,3,h*2,stitch if x%3 else Color(trim,.85))
				r(x,124-h,3,1,trim)
		22:
			for x in range(106,211,21):
				r(x,122,15,8,quilt)
				for dx in [0,10]:r(x+dx,126,5,7,quilt)
				r(x+2,125,5,1,stitch)
				r(x+4,123,1,5,stitch)
				r(x+10,124,2,2,trim)
		16,24:
			for x in range(104,217,10):r(x,126,6,1,trim)
			for y in [119,133]:r(104,y,112,1,Color(MILK,.48))
		_:
			for x in range(111,210,24):
				for y in range(-7,8):
					r(x-8+abs(y),126+y,17-2*abs(y),1,quilt)
					if abs(y)<4:r(x-3+abs(y),126+y,7-2*abs(y),1,trim)

func _window():
	var sky=Color("4e507e" if night else "e38d77")
	if Book.today.weather in [2,3,4,5]:sky=Color("646884" if night else "9692a4")
	r(124,25,76,49,SHADOW)
	box(121,22,78,49,wood)
	box(124,24,72,44,MILK,dark)
	for n in 8:r(126,26+n*5,68,5,sky.lerp(Color("be8191" if night else "ffdc97"),n*.095))
	r(174,31,7,7,Color("fff0bb"))
	r(175,30,5,9,Color("fff0bb"))
	if night:r(178,30,4,6,sky.lightened(.08))
	for i in 6:
		var x=126+i*11
		var y=49-(i*3+index)%8
		var house=Color("57415d" if night else "a05f65")
		r(x,y,11,66-y,house)
		for level in 4:r(x+level,y-level-1,11-level*2,1,dark)
		for col in 2:
			r(x+2+5*col,y+3,2,4,GOLD if (i+col)%3 else NIGHT)
			r(x+2+5*col,y+4,2,1,wood)
		if winter:r(x,y-1,11,1,MILK)
	var leaves=[Color("b35741"),Color("b1c9ce"),Color("bc8082"),Color("4d7456")][Book.today.season]
	for x in [127,135,146,183,190]:
		var y=52-(index+x)%8
		r(x, y+4,2,62-y,dark)
		r(x-3,y,7,10,leaves.darkened(.28))
		r(x-2,y-2,6,9,leaves)
		r(x,y-3,3,3,leaves.lightened(.22))
	for x in [126,158]:
		r(x,26,2,40,MILK)
		r(x+2,26,1,40,dark)
	r(126,44,68,2,MILK)
	r(126,46,68,1,dark)
	box(118,66,84,5,boards)
	r(119,67,82,1,MILK)
	if plan&8:
		for n in 4:
			r(122,23+n*3,76,3,quilt)
			r(122,23+n*3,76,1,trim)
		r(190,33,1,16,wood)
		r(189,48,3,4,GOLD)
	else:
		for side in [-1,1]:
			for y in range(23,68):
				var d=abs(y-50)
				var width=5+floori(d*.36)
				var x=119 if side<0 else 201-width
				r(x,y,width,1,quilt)
				r(x+2,y,2,1,quilt.lightened(.2))
				r(x+width-2,y,2,1,quilt.darkened(.19))
			r(118 if side<0 else 195,48,7,3,trim)
		box(115,21,90,3,dark)
	for n in range(0,4):
		var x=140+n*6
		r(x,60-n%2*2,5,6+n%2*2,[trim,quilt,wood,MILK][n])
		r(x+1,61-n%2*2,3,1,dark)

func _gallery():
	# A screen-printed emblem over the pillow and a cork strip of photos.
	r(20,29,54,34,SHADOW)
	box(18,26,54,34,dark)
	box(20,28,50,30,MILK)
	box(22,30,46,26,quilt,trim)
	for i in 8:
		r(23+i,53-i,2,2,trim)
		r(65-i,31+i,2,2,trim)
	objects.desk(45,43)
	for x in [25,61]:
		for y in [33,50]:r(x,y,3,2,MILK)
	box(79,29,34,26,boards,dark)
	for i in 3:
		var x=82+i*9
		var y=32+i%2*7
		box(x,y,10,12,MILK,dark)
		r(x+2,y+2,6,6,[quilt,trim,wall][i])
		r(x+3,y+4,2,3,Color("fad095"))
		r(x+5,y+5,2,2,LEAF)
		r(x+4,y,2,2,Color("b83b49"))
	# A separate hand-drawn pennant for the sports teams.
	if resident>=0:
		_plate()
	elif index in range(1,16):
		for n in 19:
			var h=10-floori(n*.49)
			r(214-h,31+n,h,1,trim)
			r(214,31+n,h,1,quilt)
		r(204,30,20,2,dark)
		r(211,35,6,3,MILK)
	else:
		for n in 3:
			var x=205+n*6
			r(x,18,1,18+n*3,dark)
			r(x-1,36+n*3,4,4,[trim,quilt,MILK][n])
			r(x-2,37+n*3,6,2,GOLD)

# A brass number over a tiny hook rail. The two digits read left to right
# even in the reflected layouts. The hooks gradually fill on return visits.
const DIGITS=[
	[7,5,5,5,7],[2,6,2,2,7],[7,1,7,4,7],[7,1,7,1,7],[5,5,7,1,1],
	[7,4,7,1,7],[7,4,7,5,7],[7,1,2,2,2],[7,5,7,5,7],[7,5,7,1,7]
]

func _plate():
	var number=resident+26
	r(207,29,1,5,dark)
	r(220,29,1,5,dark)
	box(204,33,20,11,boards,dark)
	box(205,34,18,8,quilt,trim)
	for digit in 2:
		var pattern=DIGITS[floori(number/10.0) if digit==0 else number%10]
		for y in 5:
			for x in 3:
				if pattern[y]&(4>>x):
					var dx=5+digit*6+x
					r(204+(19-dx if mirror else dx),36+y,1,1,MILK)
	var count=Book.hero.visits.rooms.get(str(number-1),{}).get("count",0)
	for i in 3:
		var px=207+i*6
		r(px,44,1,3,dark)
		if count>i:
			box(px-2,46,5,5,[trim,LEAF,GOLD][i])
			r(px-1,47,1,1,MILK)
			r(px,50,1,4,GOLD)
			r(px+1,52,1,1,GOLD)

func _shelf():
	r(228,49,79,6,SHADOW)
	box(226,48,78,4,boards)
	for x in [232,295]:r(x,52,3,6,dark)
	for n in 7:
		var x=228+n*5
		var h=8+(n*11+index)%9
		box(x,48-h,5,h,[quilt,MILK,trim,wood,LEAF][(n+index)%5])
		r(x+1,50-h,3,1,MILK)
		r(x+1,45,3,1,boards)
	if index in [1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,20]:
		box(265,34,15,6,GOLD)
		r(268,33,9,8,GOLD)
		r(270,40,5,4,GOLD)
		r(269,33,2,6,MILK)
		box(266,44,13,4,dark)
		r(270,45,5,2,GOLD)
	else:
		box(265,36,14,12,INK)
		r(267,38,10,7,quilt)
		r(270,39,4,4,trim)
		r(266,37,1,9,MILK)
	box(285,39,13,9,wood)
	r(287,39,9,2,trim)
	for i in 8:
		var x=281+i*3
		var y=31+(i*7+index)%7
		r(x+1,y+2,2,6,LEAF)
		r(x,y,4,4,LEAF.lightened(.08*i))

func _garland():
	for x in range(7,313):
		var y=17+roundi(absf(sin((x-7)*PI/76))*5)
		r(x,y,1,1,dark)
		if x%14!=0:continue
		r(x,y,1,3,INK)
		r(x-1,y+2,3,3,trim)
		r(x,y+2,1,2,MILK)

func _bed(rested:bool):
	r(13,85,70,foot-79,SHADOW)
	box(11,65,66,foot-64,wood)
	box(14,68,60,16,boards,dark)
	for i in range(17,74,7):r(i,70,2,11,wood)
	box(14,78,60,foot-82,MILK,dark)
	box(21,78,45,13,Color("f2cba6"))
	r(23,79,41,8,MILK)
	r(25,80,38,1,Color.WHITE)
	r(22,87,7,1,boards)
	box(14,90,60,foot-93,quilt,dark)
	for i in range(0,5):
		var x=15+i*12
		r(x,92,2,foot-96,quilt.darkened(.15))
		for y in range(96,foot-10,10):
			if index%4==0:
				r(x+1,y,9,6,quilt.lerp(trim,.25 if (i+floori(y/10.0))%2 else .1))
				r(x+4,y+2,3,2,trim)
			elif index%4==1:
				r(x+3,y,3,4,MILK)
				r(x+4,y+1,5,2,trim)
			elif index%4==2:
				r(x+3,y,1,10,trim)
				r(x,y+2,10,1,trim)
			else:
				r(x+3,y+1,5,3,trim)
				r(x+4,y,3,5,trim)
				r(x+5,y+1,1,2,MILK)
	r(14,90,60,5,trim)
	r(14,91,60,1,MILK)
	r(14,94,60,2,SHADOW)
	if rested:
		box(50,98,18,9,MILK)
		r(52,100,14,1,trim)
		r(54,105,11,1,boards)
	box(11,foot-6,66,8,wood)
	r(13,foot-5,62,2,boards)
	for x in [11,71]:
		box(x,59,6,25,wood)
		box(x-1,58,8,6,boards)
		box(x,foot-10,6,14,dark)
		r(x+1,foot-9,4,3,trim)
	if plan&8:
		r(12,58,63,3,dark)
		for i in 8:r(14+i*7,60,4,4,trim)

func _planter(x:int):
	r(x-9,92,20,5,SHADOW)
	box(x-7,82,14,13,wood)
	box(x-9,80,18,6,trim)
	r(x-5,86,2,7,boards)
	for n in 7:
		var h=11+(n*7+index)%12
		var px=x-6+n*2
		r(px,82-h,1,h,LEAF.darkened(.25))
		r(px-2,80-h,5,6,LEAF)
		r(px-1,79-h,3,6,LEAF.lightened(.24))
		if n%3==0:
			r(px-2,77-h,5,3,trim)
			r(px-1,76-h,3,5,MILK)
			r(px,78-h,1,1,GOLD)

func _keepsake(chapter:int):
	var x=chest
	r(x-20,91,43,10,SHADOW)
	box(x-19,78,38,21,wood)
	for y in [84,91]:
		box(x-17,y,34,7,boards,dark)
		r(x-3,y+2,6,2,dark)
		r(x-2,y+2,4,1,GOLD)
	box(x-21,77,42,7,boards)
	r(x-20,78,40,2,trim)
	r(x-13,80,26,2,SHADOW)
	objects.keepsake(x,71)
	if chapter:
		box(x+11,68,8,11,MILK)
		r(x+12,70,6,5,quilt)
		r(x+14,71,2,3,GOLD)
		if chapter==2:r(x+13,76,4,1,wood)

func _desk(used:bool):
	r(226,96,84,17,SHADOW)
	for x in [226,301]:
		box(x,88,6,22,dark)
		r(x+1,91,3,14,wood)
	box(230,90,21,19,wood)
	for y in [91,99]:
		box(231,y,19,8,boards,dark)
		r(237,y+3,7,2,dark)
	box(224,77,84,16,boards)
	r(225,78,82,2,boards.lightened(.2))
	r(225,88,82,4,wood)
	r(225,89,82,1,boards)
	box(244,79,32,8,quilt,dark)
	for i in 3:
		r(229,82-i*3,13+i*2,3,[trim,wood,MILK][i])
		r(229,84-i*3,13+i*2,1,dark)
	for x in [281,284,286]:r(x,69+x%5,1,10,[quilt,trim,dark][x%3])
	box(280,76,8,8,quilt)
	r(282,77,2,5,trim)
	r(296,62,2,18,dark)
	box(291,80,12,4,wood)
	for y in 10:
		var width=4+floori(y*.4)
		r(297-width,58+y,width*2,1,GOLD)
		r(298-width,58+y,2,1,MILK)
	r(289,67,16,2,wood)
	r(294,69,6,2,MILK)
	objects.desk(262,74)
	if used:
		box(271,75,8,10,MILK)
		for i in 3:r(273,77+i*2,4,1,quilt)
		r(274,79,2,1,trim)
	# Upholstered stool in front of the work surface.
	r(254,117,25,7,SHADOW)
	for x in [256,272]:box(x,107,5,15,wood)
	box(254,102,25,12,wood)
	box(255,103,23,8,quilt)
	r(257,104,19,2,quilt.lightened(.3))
	r(257,109,19,1,trim)

func animate(canvas:Control,t:float):
	_begin(canvas)
	for x in range(14,313,14):
		if (x+int(t*2))%5<2:
			var y=20+roundi(absf(sin((x-7)*PI/76))*5)
			r(x-2,y-1,5,3,LIGHT)
			r(x,y,1,1,Color.WHITE)
	for n in 18:
		var x=132+(n*19+index)%55
		if x in range(157,162):continue
		if Book.today.weather in [2,3,5]:
			var snow=Book.today.weather==5
			var y=35+int(t*(7+n%4 if snow else 43)+n*11)%27
			if abs(y-45)>2:r(x,y,1,1 if snow else 3,Color("f3ecffc0"))
		elif n%3==0 and int(t*2+n)%5==0:
			r(x,36+n%6,1,1,MILK)
	for n in 12:
		var x=88+int(fposmod(n*23+t*2,126))
		var y=88+roundi(sin(t*.9+n)*9)+n%4*6
		r(x,y,1,1,Color("ffebab66"))
	objects.pulse(canvas,262,74,t)
	c.draw_set_transform(Vector2.ZERO)

func marker(canvas:Control,at:Vector2,t:float,highlight:bool,done:bool):
	c=canvas
	c.draw_set_transform(Vector2.ZERO,0,Vector2(4,4))
	var x=int(at.x)
	var y=int(at.y)+roundi(sin(t*3))
	var color=Color("8fdcc2") if done else GOLD
	if highlight:r(x-5,y-1,11,3,Color("fff1b477"))
	for n in range(-4,5):
		var width=4-abs(n)
		r(x-width,y+n,1+2*width,1,INK)
		if width:r(x-width+1,y+n,2*width-1,1,color)
	if done:
		r(x-2,y,1,1,INK)
		r(x-1,y+1,1,1,INK)
		for n in 3:r(x+n,y-n,1,1,INK)
	else:r(x-1,y-1,2,2,MILK)
	c.draw_set_transform(Vector2.ZERO)
