extends RefCounted

const INK = Color("462337")
const BERRY = Color("ac3f40")
const BLUE = Color("346177")
const PAPER = Color("fff3cc")
const LIGHT = Color("fff9de")
const CREASE = Color("c38a5c")
const KRAFT = Color("eab471")
const EDGE = Color("774131")
const SKY = Color("b7ced4")
const OUTLINE = Color("342837")

static func _p(c: CanvasItem, x: int, y: int, w: int, h: int, color: Color):
	c.draw_rect(Rect2(x, y, w, h), color)

static func _triangle(c: CanvasItem, a: Vector2, b: Vector2, d: Vector2, color: Color):
	c.draw_colored_polygon(PackedVector2Array([a,b,d]), color)

static func _stamp(c: CanvasItem, x: int, y: int):
	_p(c,x-9,y-5,19,13,INK)
	_p(c,x-6,y-8,13,19,INK)
	_p(c,x-8,y-5,17,11,BERRY)
	_p(c,x-6,y-7,13,16,BERRY)
	_p(c,x-5,y-7,10,1,Color("fb8971"))
	_p(c,x-7,y-4,2,4,Color("fb8971"))
	_p(c,x-1,y-4,3,8,PAPER)
	_p(c,x-4,y-1,9,3,PAPER)
	for k in [-4,3]: _p(c,x+k,y-3,2,3,PAPER)
	_p(c,x,y+4,1,2,PAPER)

static func _box(c: CanvasItem, origin: Vector2):
	c.draw_set_transform(origin, 0, Vector2(3,3))
	_p(c,-4,-4,132,78,INK)
	_p(c,-3,-3,130,76,EDGE)
	_p(c,1,0,122,69,Color("b46845"))
	_p(c,3,1,119,68,Color("d99456"))
	_p(c,88,2,11,67,Color("ebbc79"))
	_p(c,94,4,2,62,KRAFT)
	_p(c,-8,-3,140,13,INK)
	_p(c,-7,-2,138,10,Color("b96739"))
	_p(c,-7,-2,138,2,KRAFT)
	_p(c,87,-2,13,10,Color("e8ae66"))
	_p(c,41,17,40,8,EDGE)
	_p(c,42,18,38,5,INK)
	_p(c,10,35,40,22,EDGE)
	_p(c,10,34,40,21,PAPER)
	for i in 2: _p(c,15,39 + i * 5,25 - i * 6,2,BLUE)
	for x in [105,114]:
		_p(c,x,40,3,12,EDGE)
		_triangle(c,Vector2(x-3,41),Vector2(x+1,36),Vector2(x+6,41),EDGE)
	_p(c,102,53,17,2,EDGE)
	c.draw_set_transform(Vector2.ZERO)

static func packing(c: CanvasItem, family: Texture2D, t: float):
	# A family snapshot taped to the packing box.
	_box(c, Vector2(95, 388))
	var shift := roundf(43 * (1.0 - smoothstep(.1, 1.0, t)))
	c.draw_set_transform(Vector2(267, 303 + shift), -.10)
	c.draw_rect(Rect2(-137,-105,290,258), Color("30172a83"))
	c.draw_rect(Rect2(-145,-114,290,254), PAPER)
	c.draw_rect(Rect2(-133,-102,266,208), Color("805050"))
	c.draw_texture_rect_region(family, Rect2(-133,-82,266,177.33), Rect2(0,0,1536,1024))
	c.draw_rect(Rect2(-42,-125,84,26), Color("ffda82bf"))
	c.draw_rect(Rect2(-82,117,164,3), CREASE)
	c.draw_set_transform(Vector2.ZERO)
	var lift := smoothstep(1.1, 1.9, t)
	var bob := roundf(2 * sin(t * 4) + 24 * (1.0-lift))
	c.draw_texture_rect_region(family, Rect2(788,80+bob,334,503), Rect2(1027,258,506,762))
	c.draw_set_transform(Vector2(815, 418 - 107 * lift).round(), -.09, Vector2(2,2))
	_p(c,-68,-29,136,78,INK)
	_p(c,-66,-27,132,74,PAPER)
	_triangle(c,Vector2(-66,-27),Vector2(66,-27),Vector2(0,18),CREASE)
	_triangle(c,Vector2(-66,-27),Vector2(66,-27),Vector2(0,15),LIGHT)
	_stamp(c,0,12)
	# The cuff and thumb travel with the paper over the lip of the box.
	_p(c,67,4,20,15,INK)
	_p(c,68,5,17,12,Color("d95724"))
	_p(c,65,6,9,11,INK)
	_p(c,57,6,12,7,INK)
	_p(c,58,7,12,5,Color("ffc28d"))
	_p(c,66,7,6,9,Color("fba273"))
	_p(c,59,7,7,1,Color("ffe3b9"))
	_box(c, Vector2(737,441))

static func _ticket(c: CanvasItem, y: int):
	# Notched card stock, a detachable stub and two rows of tiny pinholes.
	_p(c,-82,y,164,62,EDGE)
	_p(c,-84,y+2,168,24,EDGE)
	_p(c,-84,y+36,168,24,EDGE)
	_p(c,-81,y+1,162,59,Color("ffda94"))
	_p(c,-83,y+3,166,22,Color("ffda94"))
	_p(c,-83,y+37,166,22,Color("ffda94"))
	_p(c,-79,y+2,158,1,PAPER)
	for side in [-77,52,76]: _p(c, side, y+6, 1,50,BERRY)
	for j in [6,55]:
		_p(c,-77,y+j,154,1,BERRY)
		for i in 21:
			_p(c,-72+i*6,y+j+(-3 if j==6 else 2),1,1,EDGE)
			_p(c,-72+i*6,y+j+(-2 if j==6 else 3),1,1,PAPER)
	for i in 12: _p(c,57,y+i*5,1,3,CREASE)
	for i in 10: _p(c,61,y+10+i*4,6 + (i * 7) % 8,1 + i % 2,BERRY)
	for i in 19:
		for j in [11,48]: _p(c,-70 + i*6,y+j,4,2,BERRY if i % 4 != 0 else CREASE)
	_p(c,-53,y+22,59,15,BERRY)
	_p(c,-51,y+20,54,3,BERRY)
	_p(c,5,y+28,10,9,BERRY)
	for i in 7: _p(c,-50+i*8,y+23,6,6,Color("ffda94"))
	for x in [-42,4]:
		c.draw_circle(Vector2(x,y+38),6,BERRY)
		c.draw_circle(Vector2(x,y+38),3,Color("ffda94"))
		_p(c,x-1,y+37,2,2,BERRY)
	_p(c,21,y+29,17,2,BERRY)
	for i in 6: _p(c,32+i*2,y+24+i,2,13-i*2,BERRY)
	for i in 22: _p(c,-75+(i*29)%122,y+13+(i*9)%35,1,1,Color("a844352f"))

static func ticket(c: CanvasItem, age: float):
	var opened := smoothstep(.25, 1.07, age)
	var pull := smoothstep(1.02, 2.39, age)
	var settle := roundf(80 * (1.0 - smoothstep(0, .41, age)))
	c.draw_set_transform(Vector2(640, 238 + 64 * pull + settle).round(), 0, Vector2(3,3))
	_p(c,-98,5,200,79,Color("2e182d8c"))
	_p(c,-99,-1,198,80,INK)
	_p(c,-98,0,196,77,CREASE)
	# The hinge stays fixed. The flap passes through edge-on, then behind the ticket.
	var crease := roundi(46.0 - opened * 93.0)
	if crease < 0:
		_triangle(c,Vector2(-98,0),Vector2(0,crease-2),Vector2(98,0),EDGE)
		_triangle(c,Vector2(-96,0),Vector2(0,crease),Vector2(96,0),KRAFT)
	if opened > .49: _ticket(c, roundi(9 - 76 * pull))
	_triangle(c,Vector2(-98,0),Vector2(-98,76),Vector2(0,46),PAPER)
	_triangle(c,Vector2(98,0),Vector2(98,76),Vector2(0,46),Color("fbdba6"))
	_triangle(c,Vector2(-98,77),Vector2(98,77),Vector2(0,27),CREASE)
	_triangle(c,Vector2(-98,77),Vector2(98,77),Vector2(0,29),Color("ffebbb"))
	for i in 23:
		var tint := BERRY if i % 2 == 0 else BLUE
		_p(c,-92+i*8,72,5,3,tint)
		_p(c,-91+i*8,71,5,2,tint)
	if crease > 0:
		_triangle(c,Vector2(-98,0),Vector2(0,crease+3),Vector2(98,0),EDGE)
		_triangle(c,Vector2(-98,0),Vector2(0,crease),Vector2(98,0),LIGHT)
	_stamp(c,0,43)
	c.draw_set_transform(Vector2.ZERO)

static func _locker(c: CanvasItem, x: int, selected: bool):
	var steel := Color("244566") if not selected else Color("3978a0")
	_p(c,x-66,0,132,184,Color("16263f"))
	_p(c,x-65,0,130,184,Color("4b7494"))
	_p(c,x-63,0,126,184,steel)
	_p(c,x-62,0,2,184,Color("9bd4df") if selected else Color("6584a5"))
	_p(c,x+60,0,4,184,Color("1c314a"))
	for i in 3:
		var y := 11 + i*6
		_p(c,x-29,y,58,4,Color("112a42"))
		_p(c,x-30,y,60,2,Color("719eb6"))
		_p(c,x-28,y,54,1,Color("a8d8d7"))
	for y in [36,149]:
		_p(c,x+58,y,6,17,Color("112a42"))
		_p(c,x+58,y+2,4,12,Color("527397"))
		_p(c,x+59,y+2,1,10,SKY)
	_p(c,x-56,98,8,26,Color("16304a"))
	_p(c,x-55,99,6,22,SKY)
	_p(c,x-54,100,2,19,LIGHT)
	_p(c,x-54,115,4,4,INK)
	for i in 16:
		_p(c,x-51+(i*41)%98,27+(i*73)%152,1 + i%5,1,Color("fff9d51b"))

static func _number(c: CanvasItem, age: float):
	_p(c,-32,36,64,34,Color("18344e"))
	_p(c,-31,36,62,31,EDGE)
	_p(c,-30,37,60,29,KRAFT)
	_p(c,-30,37,60,2,LIGHT)
	_p(c,-29,39,58,25,Color("ffe19b"))
	for x in [-26,23]:
		_p(c,x,50,3,3,EDGE)
		_p(c,x,50,2,1,LIGHT)
	for dx in [0,1]:
		var tone := CREASE if dx == 0 else INK
		_p(c,-12-dx,43-dx,4,20,tone)
		_p(c,-16-dx,45-dx,5,4,tone)
		_p(c,-17-dx,60-dx,14,3,tone)
		_p(c,2-dx,43-dx,16,4,tone)
		for i in 5: _p(c,14-dx-i*2,47-dx+i*3,4,4,tone)
	var edge := roundi(87 * smoothstep(.3,1.45,age)) - 36
	for j in 28:
		var x := edge - (j >> 1)
		if x > -30 and x < 23: _p(c,x,37+j,7,1,Color("fffecc78"))

static func _note(c: CanvasItem, age: float):
	_p(c,-44,135,88,6,Color("172540"))
	_p(c,-45,134,90,1,SKY)
	var y := roundi(81 + 47 * smoothstep(1.58, 3.0, age))
	_p(c,-39,y+2,80,51,Color("1c3551"))
	_p(c,-40,y,80,50,INK)
	_p(c,-39,y+1,78,48,PAPER)
	_triangle(c,Vector2(-38,y+2),Vector2(0,y+32),Vector2(38,y+2),CREASE)
	_triangle(c,Vector2(-38,y+1),Vector2(0,y+30),Vector2(38,y+1),LIGHT)
	for i in 3: _p(c,-34,y+38+i*3,20+4*i,1,CREASE)
	_stamp(c,0,y+28)
	# The locker lip hides the paper progressively without scaling it.
	_p(c,-45,139,90,44,Color("3978a0"))
	_p(c,-45,139,90,4,Color("1e405f"))
	_p(c,-45,139,90,1,SKY)
	_p(c,-43,143,86,2,Color("2e567c"))

static func _portrait(c: Control, face: Texture2D, x: float, age: float):
	var y := roundf(298 + 440 * (1 - smoothstep(.03,.68,age)))
	c.draw_set_transform(Vector2(x,y), -.067)
	c.draw_rect(Rect2(-139,-144,300,350), Color("1520388f"))
	c.draw_rect(Rect2(-150,-155,300,350), PAPER)
	c.draw_rect(Rect2(-138,-143,276,276), EDGE)
	c.draw_texture_rect_region(face,Rect2(-135,-140,270,270),Rect2(365,3,356,356))
	c.draw_rect(Rect2(-43,-172,86,35), Color("ffcd73ce"))
	c.draw_string(c.get_theme_default_font(),Vector2(-134,173),Book.pick("莉莉", "Lily"),HORIZONTAL_ALIGNMENT_CENTER,268,27,BERRY)

static func _ball(c: CanvasItem, x: int, y: int, id: int):
	var hue: Color = [Color("f07536"),LIGHT,PAPER,Color("bc5937"),Color("c8cb45")][id]
	if id == 3:
		for i in range(-7,8):
			var w := 13 - roundi(i*i*.17)
			_p(c,x-w-1,y+i,w*2+3,1,INK)
			if absi(i) < 7: _p(c,x-w,y+i,w*2+1,1,hue)
		_p(c,x-6,y,13,1,PAPER)
		for j in 4: _p(c,x-5+j*3,y-2,1,5,PAPER)
		return
	c.draw_circle(Vector2(x,y),11,INK)
	c.draw_circle(Vector2(x,y),10,hue)
	match id:
		0:
			_p(c,x-10,y,20,1,INK)
			_p(c,x,y-10,1,20,INK)
			for i in range(-7,8):
				for side in [-1,1]: _p(c,x+side*(4+roundi(i*i*.08)),y+i,1,1,INK)
		1:
			for i in 3:
				var d := Vector2.from_angle(i*TAU/3)
				c.draw_line(Vector2(x,y),Vector2(x,y)+d*10,BLUE,2)
				c.draw_line(Vector2(x,y)+d*4,Vector2(x,y)+d.rotated(.65)*10,BLUE,1)
		2:
			c.draw_circle(Vector2(x,y),3,OUTLINE)
			for i in 5:
				var p := Vector2(x,y)+Vector2.from_angle(i*TAU/5)*8
				c.draw_circle(p,2,OUTLINE)
				c.draw_line(Vector2(x,y),p,OUTLINE,1)
		4:
			for i in range(-8,9):
				for side in [-1,1]: _p(c,x+side*(4+roundi(i*i*.06)),y+i,2,1,LIGHT)

static func _flyer(c: Control, x: float, age: float):
	var y := roundf(292 + 455 * (1 - smoothstep(3.15,3.88,age)))
	c.draw_set_transform(Vector2(x,y),.057,Vector2(3,3))
	_p(c,-46,-51,101,115,Color("1520388f"))
	_p(c,-50,-55,100,114,BERRY)
	_p(c,-47,-52,94,108,PAPER)
	_p(c,-46,-51,92,23,BLUE)
	_p(c,-46,-28,92,2,KRAFT)
	_p(c,-37,43,74,1,BERRY)
	for i in 6: _p(c,-37+i*13,47,9,3,CREASE)
	for i in 3: _ball(c, -29+29*i, -7, i)
	_ball(c,-18,23,3)
	_ball(c,17,23,4)
	c.draw_circle(Vector2(0,-54),5,INK)
	c.draw_circle(Vector2(0,-55),4,KRAFT)
	_p(c,-2,-57,3,1,LIGHT)
	c.draw_set_transform(Vector2(x,y),.057)
	c.draw_string(c.get_theme_default_font(),Vector2(-134,-106),Book.pick("社团试课", "Try a club"),HORIZONTAL_ALIGNMENT_CENTER,268,29,LIGHT)

static func locker(c: Control, face: Texture2D, age: float):
	var center := roundf(722 - 82 * smoothstep(0,1.24,age))
	c.draw_set_transform(Vector2(center,0),0,Vector2(3,3))
	_p(c,-250,0,500,184,Color("0f213c"))
	for i in range(-2,3): _locker(c,134*i,i==0)
	_number(c,age)
	_note(c,age)
	_portrait(c,face,center-388,age)
	_flyer(c,center+386,age)
	c.draw_set_transform(Vector2.ZERO)
	var light := roundf(125 + sin(age*.71) * 29)
	for offset in [0,99,620,719]:
		var p := Vector2(light+offset,0)
		var shift := Vector2(-265,550)
		c.draw_colored_polygon(PackedVector2Array([p,p+Vector2(67,0),p+Vector2(67,0)+shift,p+shift]),Color("ffe19a18"))
