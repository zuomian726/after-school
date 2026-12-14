extends Node2D

# 静态场地只画一次，独立于运动员、飞球和计时器的重绘。
const INK := Color("191633")
const LINE := Color("fff4d2")
const RED := Color("f75241")
const BLUE := Color("166ca3")
const GOLD := Color("ffcf46")
const CYAN := Color("49dce5")
const HAIR := [Color("422a36"),Color("613245"),Color("c56933"),Color("f9be5f"),Color("4c395d")]
const SKIN := [Color("ffd09e"),Color("f8b982"),Color("cd7851"),Color("975036")]
const FANS := [RED,BLUE,Color("d96a45"),Color("498898"),Color("f0be72"),Color("b86876")]
var sport:int
var font:Font
var rng := RandomNumberGenerator.new()

func setup(index:int,typeface:Font):
	sport = index
	font = typeface
	rng.seed = 54712 + sport * 389

func tile(x:float,y:float,w:float,h:float,color:Color):
	draw_rect(Rect2(roundf(x),roundf(y),maxf(1,roundf(w)),maxf(1,roundf(h))),color)

func frame(x:float,y:float,w:float,h:float,color:Color,width:float = 1.5):
	draw_rect(Rect2(x,y,w,h),color,false,width)

func label(text:String,x:int,y:int,w:int,size:int,color:Color):
	draw_string(font,Vector2(x,y),text,HORIZONTAL_ALIGNMENT_CENTER,w,size,color)

func oval(x:float,y:float,rx:float,ry:float,color:Color,solid:bool = false):
	draw_set_transform(Vector2(x,y),0,Vector2(1.0,ry/rx))
	draw_circle(Vector2.ZERO,rx,color,solid,-1 if solid else 1.8)
	draw_set_transform(Vector2.ZERO)

func leaf(pos:Vector2,size:float,paint:Color):
	draw_set_transform(pos,0,Vector2(size,size))
	draw_colored_polygon(PackedVector2Array([
		Vector2(0,-10),Vector2(3,-5),Vector2(5,-7),Vector2(4,0),Vector2(9,-3),
		Vector2(8,1),Vector2(11,2),Vector2(5,6),Vector2(6,8),Vector2(1,7),
		Vector2(1,11),Vector2(-1,11),Vector2(-1,7),Vector2(-6,8),Vector2(-5,6),
		Vector2(-11,2),Vector2(-8,1),Vector2(-9,-3),Vector2(-4,0),Vector2(-5,-7),Vector2(-3,-5)
	]),paint)
	draw_set_transform(Vector2.ZERO)

func _draw():
	rng.seed = 54712 + sport * 389
	tile(0,0,640,303,INK)
	if sport < 2: _gym()
	else: _outside()
	_bleachers()
	var surround:Color = [Color("49254f"),Color("145571"),Color("153c4c"),Color("262447"),Color("192e56")][sport]
	tile(0,62,640,214,surround)
	tile(0,62,640,7,Color("261e3f59"))
	tile(0,69,640,2,Color("fff6e828"))
	for edge in [8,606]:
		for row in 4:
			tile(edge,82+row*50,26,33,Color("1f293531"))
			tile(edge+2,83+row*50,22,2,Color("ffe7b52e"))
		for y in [98,148,198,248]: leaf(Vector2(edge+13,y),.65,Color("ffdf9e47"))
	tile(43,79,554,192,INK)
	tile(45,81,550,188,CYAN if sport in [1,4] else GOLD)
	tile(46,82,548,185,INK)
	if sport < 2: _wood()
	elif sport < 4: _grass()
	else: _hard_court()
	match sport:
		0: _basketball()
		1: _volleyball()
		2: _soccer()
		3: _football()
		4: _tennis()
	frame(48,84,544,181,LINE,2)
	if sport in [1,4]: _net()
	if sport == 0:
		_hoop(1)
		_hoop(-1)
	if sport == 2:
		_goal(1)
		_goal(-1)
	_sidelines()
	tile(0,273,640,2,GOLD)

func _sidelines():
	# Stepped light rails, alternating team streamers and a different crest
	# per sport. All geometry stays clear of the interactive playing area.
	for n in 38:
		var x=111+n*11
		tile(x,64,8,3,GOLD if n%4==sport%4 else CYAN if n%2 else LINE)
	for side in 2:
		var x=6+side*598
		var kit=RED if side==0 else BLUE
		for row in [94,233]:
			tile(x,row,30,26,INK)
			tile(x+2,row+2,26,22,kit)
			tile(x+2,row+2,25,2,LINE)
			for step in 4:
				var dx=step*3 if side==0 else 9-step*3
				tile(x+7+dx,row+6+step*2,7,3,GOLD)
				tile(x+7+dx,row+18-step*2,7,3,GOLD)
		for i in 4:
			tile(x+5+i*6,73,4,5,CYAN if i%2 else GOLD)
	for i in 5:
		var x=260+i*26
		tile(x,70,19,6,INK)
		tile(x+1,71,17,3,GOLD if i==sport else BLUE)
		if i==sport:
			tile(x+7,68,5,9,RED)
			tile(x+8,70,3,4,LINE)

func _gym():
	tile(0,0,640,50,Color("272044"))
	for i in 13:
		var x := i*51 - 8
		tile(x,0,46,32,Color("763553"))
		tile(x+3,2,40,28,INK)
		tile(x+5,3,36,24,Color("49dce5"))
		tile(x+5,14,36,13,Color("ffe7b7"))
		tile(x+21,2,3,26,Color("82515a"))
		tile(x+5,12,36,2,Color("805060"))
		tile(x+47,0,2,35,Color("ed926b"))
		if i % 3 == 1:
			tile(x+8,0,26,23,RED if i%2 else BLUE)
			draw_colored_polygon(PackedVector2Array([Vector2(x+8,23),Vector2(x+34,23),Vector2(x+21,31)]),RED if i%2 else BLUE)
			leaf(Vector2(x+21,12),.75,GOLD)
	tile(0,0,640,3,INK)

func _outside():
	var dusk:bool = Book.hero.time >= 1050
	tile(0,0,640,42,Color("f75241") if dusk else Color("49dce5"))
	tile(0,17,640,25,Color("ffca88") if dusk else Color("b6e7da"))
	for x in [14,103,264,438,539]:
		var y := rng.randi_range(3,15)
		tile(x,y+4,66,4,Color("fff4db"))
		tile(x+14,y,27,6,Color("fff4db"))
		tile(x+7,y+9,32,2,Color("ffe6bb"))
	for i in 17:
		var h := rng.randi_range(15,29)
		var x := i*40
		tile(x,40-h,38,h,Color("887881") if dusk else Color("6d9296"))
		tile(x,40-h,38,2,Color("f9c28c"))
		for n in 4: tile(x+4+n*8,45-h,4,5,Color("ffd896") if dusk else Color("aad5cc"))
	var leaves:Color = [Color("cd633a"),Color("528779"),Color("72a150"),Color("378467")][Book.today.season]
	for i in 42:
		var x := i*16
		var y := rng.randi_range(12,28)
		tile(x-3,y+6,24,18,leaves.darkened(.31))
		tile(x,y,16,18,leaves)
		tile(x+4,y-3,8,4,leaves.lightened(.25))
		tile(x-3,y+4,10,4,leaves.lightened(.15))
	for x in [49,583]:
		tile(x,3,3,40,INK)
		tile(x-12,2,27,9,INK)
		for n in 4: tile(x-10+n*6,4,5,5,LINE)

func _bleachers():
	tile(0,28,640,34,Color("2c254b"))
	for row in 2:
		var base := 24 + 13*row
		tile(0,base+9,640,5,Color("68334f"))
		for i in 43:
			if (i+2)%11 == 0: continue
			var x := i*15 - row*6
			var y := base + rng.randi_range(-2,1)
			var hair:Color = HAIR[rng.randi_range(0,HAIR.size()-1)]
			var skin:Color = SKIN[rng.randi_range(0,SKIN.size()-1)]
			tile(x+1,y+8,12,7,FANS[rng.randi_range(0,FANS.size()-1)])
			tile(x+3,y-1,8,11,hair)
			tile(x+2,y+1,10,6,hair)
			tile(x+4,y+3,6,6,skin)
			tile(x+5,y+5,1,2,INK)
			tile(x+8,y+5,1,2,INK)
			tile(x+5,y+10,4,1,LINE)
			if (row+i)%6==2:
				tile(x-1,y+5,3,7,skin)
				tile(x+11,y+4,3,8,skin)
				tile(x-1,y+3,4,3,GOLD)
			if (i+row)%5 == 0: tile(x+2,y+1,10,2,GOLD)
	tile(0,49,640,13,INK)
	for n in 8:
		var x := n*80
		tile(x+1,50,78,11,RED if n%2 == 0 else BLUE)
		tile(x+2,50,76,1,GOLD if n%2==0 else CYAN)
		leaf(Vector2(x+10,55),.43,GOLD)
		leaf(Vector2(x+70,55),.43,GOLD)
		for i in 5:
			tile(x+22+i*8,54,6,2,GOLD if n%2==0 else CYAN)
			tile(x+24+i*8,56,6,2,LINE)
	for edge in [24,607]:
		tile(edge,66,9,12,INK)
		tile(edge+1,67,7,9,GOLD)
		tile(edge+2,68,5,3,LINE)

func _wood():
	var base := Color("efac58") if sport == 0 else Color("ed8751")
	tile(48,84,544,181,base)
	for row in 20:
		var x := 48 - row * 23 % 51
		var y := 84 + row * 9
		while x < 592:
			var span := rng.randi_range(39,76)
			var left := maxi(48,x)
			var right := mini(592,x+span)
			tile(left,y,right-left,9,base.lerp(Color("a24a40"),rng.randf_range(.0,.21)))
			tile(left,y,right-left,1,Color("ffe5b04a"))
			tile(left,y,1,9,Color("9343322f"))
			if right-left > 22: tile(left+4,y+5,right-left-16,1,Color("f7e1a538"))
			x += span
	for x in [113,260,396,523]:
		draw_colored_polygon(PackedVector2Array([Vector2(x,85),Vector2(x+48,85),Vector2(x-3,263),Vector2(x-51,263)]),Color("fff8be1b"))
		for y in range(91,182,12): tile(x+3-(y-91)*.25,y,25,2,Color("fff8c12b"))

func _grass():
	var green := Color("238460") if sport == 2 else Color("18646c")
	for n in 16:
		tile(48+34*n,84,34,181,green if n%2 else green.lightened(.062))
	for n in 780:
		var x := rng.randi_range(49,588)
		var y := rng.randi_range(85,263)
		tile(x,y,2,1,Color("c9e59045") if n%2 else Color("152e3e33"))
	tile(48,84,544,7,Color("283d4b26"))
	if Book.hero.time >= 1050: tile(48,84,544,181,Color("40255030"))

func _hard_court():
	tile(48,84,544,181,Color("243882"))
	for n in 11: tile(48,85+n*16,544,8,Color("6fcee40b"))
	tile(48,100,544,150,Color("3368ad"))
	for n in 390:
		tile(rng.randi_range(49,588),rng.randi_range(85,263),2,1,Color("ceeef31b"))

func _basketball():
	for side in [-1,1]:
		var end := 48 if side == 1 else 592
		var key:int = end + side * 97
		var color := BLUE if side == 1 else RED
		tile(mini(key,end),138,97,74,color)
		frame(mini(key,end),138,97,74,LINE)
		oval(key,175,36,31,LINE)
		for tick in 4: tile(mini(key,end)+16+tick*21,133,2,5,LINE)
		for tick in 4: tile(mini(key,end)+16+tick*21,212,2,5,LINE)
		draw_set_transform(Vector2(end,175),0,Vector2(side,.52))
		draw_arc(Vector2.ZERO,155,-PI/2,PI/2,68,LINE,2)
		draw_set_transform(Vector2.ZERO)
	oval(320,175,49,37,LINE)
	tile(319,84,2,181,LINE)
	oval(320,175,30,24,RED,true)
	oval(320,175,27,21,GOLD)
	leaf(Vector2(320,175),1.55,LINE)

func _hoop(side:int):
	draw_set_transform(Vector2(320,0),0,Vector2(side,1))
	tile(274,173,29,9,INK)
	tile(286,118,5,59,INK)
	tile(288,119,2,55,Color("946373"))
	tile(258,116,32,5,INK)
	tile(257,94,7,49,INK)
	tile(258,95,5,47,LINE)
	tile(258,106,2,25,RED)
	for i in 5:
		draw_line(Vector2(239+i*4,119),Vector2(243+i*3,132),LINE,1)
	tile(241,123,15,1,LINE)
	tile(243,132,13,1,LINE)
	tile(238,116,21,6,Color("a83131"))
	tile(240,116,17,2,Color("fc7137"))
	draw_set_transform(Vector2.ZERO)

func _volleyball():
	tile(227,84,186,181,Color("23489587"))
	for end in [48,558]:
		for mark in range(86,264,8):
			tile(end,mark,34,3,Color("fcce763f"))
	for x in [226,412]:
		tile(x,84,2,181,LINE)
		for y in [72,77,268]: tile(x,y,2,3,LINE)
	for x in [132,508]:
		oval(x,175,35,28,Color("b8504224"),true)
		leaf(Vector2(x,175),1.8,Color("fff1c358"))

func _tennis():
	for x in [167,472]: tile(x,100,2,150,LINE)
	for y in [99,249]: tile(48,y,544,2,LINE)
	tile(167,174,306,2,LINE)
	for x in [48,584]: tile(x,174,8,2,LINE)

func _net():
	var w := 9 if sport == 1 else 6
	tile(320,82,w+2,184,Color("1e223750"))
	tile(320-w,80,w,186,Color("193348a2"))
	for y in range(81,266,5): tile(320-w,y,w,1,Color("ffedc47f"))
	tile(320-w,79,2,189,LINE)
	tile(319,80,2,186,INK)
	for y in [71,255]:
		tile(315,y,10,16,INK)
		tile(316,y+1,6,14,BLUE)
		tile(316,y+1,2,14,Color("80dbc4"))
		tile(315,y,10,3,LINE)

func _soccer():
	oval(320,175,50,37,LINE)
	tile(319,84,2,181,LINE)
	oval(320,175,25,19,Color("246456"),true)
	leaf(Vector2(320,175),1.35,Color("bee493"))
	for x in [48,481]: frame(x,102,111,146,LINE)
	for x in [48,544]: frame(x,128,48,94,LINE)
	for x in [123,517]: draw_circle(Vector2(x,175),2,LINE)
	for n in 2:
		var angle := -.92 + n * PI
		draw_arc(Vector2(135+n*370,175),39,angle,angle+1.84,25,LINE,1.5)

func _goal(side:int):
	draw_set_transform(Vector2(320,0),0,Vector2(side,1))
	tile(272,118,27,108,Color("1e354bb0"))
	for y in range(119,226,6): tile(272,y,26,1,Color("fbecc491"))
	for x in range(276,299,5): tile(x,118,1,108,Color("fbecc491"))
	frame(272,118,26,108,INK,5)
	frame(272,118,26,108,LINE,2)
	tile(271,117,3,110,LINE)
	draw_set_transform(Vector2.ZERO)

func _football():
	for n in 2:
		tile(48+n*504,84,40,181,BLUE if not n else RED)
		for j in 3: leaf(Vector2(68+n*504,118+j*56),1.1,GOLD if j==1 else LINE)
	for n in 11:
		var x := roundi(88 + n * 46.4)
		tile(x,84,2,181,LINE if n in [0,5,10] else Color("d9eabe9f"))
		if n>0 and n<10:
			for y in [107,254]: label(str(mini(n,10-n)*10),x-13,y,26,11,LINE)
		if n == 10: break
		for i in range(1,5):
			for y in [144,202]: tile(x+roundi(i*9.28),y,1,5,Color("daebc4"))
	oval(320,175,25,19,RED,true)
	leaf(Vector2(320,175),1.28,LINE)
