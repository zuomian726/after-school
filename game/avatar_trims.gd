extends RefCounted

# Hand-placed details in the 180 × 256 character cell, before the body build
# and left/right reflection. All strokes stay on the nearest-pixel canvas.
const INK = Color("301c2c")
const WINE = Color("622439")
const ROSE = Color("b73947")
const SCARLET = Color("eb574f")
const SILK = Color("ff9b7c")
const GOLD = Color("e8a344")
const LIGHT = Color("fff4bd")
const PEARL = Color("fff6e3")
var pen: Node2D
var origin: Vector2
var scale_x: float

func paint(canvas: Node2D, center: Vector2, stretch: float, side: int, look: Dictionary,
		jacket: Color, eyes: Vector4, blink:=false) -> void:
	pen = canvas
	origin = center
	scale_x = stretch
	_at(0,0)
	if side!=1:
		_face(side,look,eyes,blink)
		_at(0,0)
	if look.glasses:
		if side == 0:
			_spectacles(eyes)
		elif side >= 2:
			_temple(eyes.x,eyes.y)
	match look.extra:
		1: _barrette(side,look.style,look.long)
		2:
			var band_drop := 3.0 if look.style==3 else 0.0
			origin.y+=band_drop
			_band(side)
			origin.y-=band_drop
		3: _cap(side,jacket,look.style==2)
	_at(0,0)

func _face(side:int,look:Dictionary,eyes:Vector4,blink:bool):
	for i in (2 if side==0 else 1):
		_at(eyes[i*2],eyes[i*2+1],i==1)
		if not blink:
			match look.get("lashes",0):
				1:_line(INK,2.2,[-10,-7,-6,-4,-2,-6,3,-5])
				2:_line(WINE,2,[-8,1,-6,4,-3,6,2,6])
				3:
					_line(INK,2.5,[-7,-2,-4,-5,1,-6,5,-4])
					for x in [-8,-5,-2]:_pixel(INK,x,-8,2,4)
		match look.get("cheeks",0):
			1:
				for p in [Vector2i(-7,7),Vector2i(-4,9),Vector2i(-1,7),Vector2i(2,9)]:
					_pixel(Color("713332d5"),p.x,p.y,2,2)
			2:
				_pixel(Color("f2486177"),-8,7,11,4)
				_pixel(Color("fa566688"),-6,6,7,6)
				_pixel(SILK,-5,7,3,1)
			3:
				if i==0:
					_pixel(GOLD,-8,8,9,3)
					_pixel(GOLD,-5,5,3,9)
					_pixel(LIGHT,-5,8,3,3)
			4:
				if i==0:
					_pixel(WINE,-8,6,12,6)
					_pixel(Color("ffcc91"),-7,7,10,4)
					_pixel(PEARL,-4,7,4,4)

func _at(x: float, y: float, mirror := false) -> void:
	pen.draw_set_transform(origin+Vector2(x*scale_x,y),0,Vector2(-scale_x if mirror else scale_x,1))

func _path(points: Array) -> PackedVector2Array:
	var result := PackedVector2Array()
	for i in range(0,points.size(),2):
		result.append(Vector2(points[i],points[i+1]))
	return result

func _fill(color: Color, points: Array) -> void:
	pen.draw_colored_polygon(_path(points),color)

func _line(color: Color, width: float, points: Array) -> void:
	pen.draw_polyline(_path(points),color,width)

func _pixel(color: Color, x: int, y: int, w := 1, h := 1) -> void:
	pen.draw_rect(Rect2(x,y,w,h),color)

# Tortoiseshell frames. The bridge passes under the inner rims. The clear
# lower bevel and the two small rivets follow the perspective of the lens.
func _spectacles(eyes: Vector4) -> void:
	_at((eyes.x+eyes.z)*.5,(eyes.y+eyes.w)*.5)
	_line(INK,2.4,[-4,0,-2,-2,2,-2,4,0])
	_line(GOLD,1,[-3,-2,-1,-3,2,-3,3,-2])
	for i in 2:
		_at(eyes[i*2],eyes[i*2+1],i==1)
		_line(INK,2.4,[-10,-4,-14,-5,-18,-5])
		_fill(Color("1e132538"),[-11,-4,-6,-7,4,-7,10,-4,9,6,5,10,-4,10,-9,7])
		_fill(Color("86d7fa24"),[-10,-5,-6,-8,3,-8,9,-6,9,2,7,6,3,8,-4,8,-8,5])
		_line(INK,2,[-11,-5,-10,2,-8,6,-4,9,3,9,7,7,9,4,10,-4])
		_line(INK,3,[-12,-4,-10,-7,-5,-9,3,-9,8,-7,10,-4])
		_line(Color("a06245"),1,[-10,-6,-5,-8,3,-8,7,-6])
		_line(Color("be8b65"),1,[-7,6,-4,8,2,8,5,7])
		_line(Color("fffcf4a6"),1.5,[-8,0,-7,-3,-4,-6])
		_line(Color("e9fbff6e"),1,[4,5,7,2])
		_pixel(GOLD,-12,-6,3,2)
		_pixel(PEARL,-12,-6,2)
		_pixel(PEARL,-6,-9,3)

func _temple(x: float, y: float) -> void:
	_at(x,y)
	_line(Color("2d142760"),3,[-28,2,-23,-1,-8,-1])
	_line(INK,2.6,[-28,0,-26,-3,-23,-4,-7,-3])
	_line(Color("bd8460"),1,[-25,-4,-20,-4,-10,-3])
	_fill(Color("98daff24"),[-7,-6,-3,-8,4,-8,7,-6,6,4,3,8,-3,8,-6,4])
	_line(INK,2,[-7,-6,-6,4,-3,8,2,9,5,7,7,2,7,-6,5,-8,-2,-9,-6,-8,-7,-6])
	_line(Color("986347"),1.6,[-5,-7,0,-8,5,-7,7,-5])
	_line(Color("e6ffffad"),1.4,[2,-6,5,-4,5,-1])
	_line(Color("d69e6c"),1,[-4,6,-2,8,1,8])
	_pixel(GOLD,-9,-5,4,2)
	_pixel(LIGHT,-9,-5,2)
	_pixel(PEARL,0,-9,3)

# Gold clasp with a cloisonné blossom and a pair of enamel leaves. From
# behind only the end of the clasp and the outside petals clear the hair.
func _barrette(side: int, style: int, long_hair: bool) -> void:
	if side == 1:
		_at(([26,35,28,26] if long_hair else [31,35,33,29])[style],34,true)
		_line(INK,4,[-5,-2,1,1,5,5])
		_line(GOLD,2,[-5,-3,1,0,5,4])
		_fill(WINE,[-4,-5,0,-6,3,-3,2,3,-2,5,-5,2])
		_fill(SCARLET,[-4,-4,-1,-5,2,-3,0,0,-4,1])
		_pixel(LIGHT,-3,-4,2)
		return
	var temple: int = ([-26,-28,-25,-23] if long_hair else [-30,-30,-28,-27])[style]
	_at(temple if side == 0 else -11,34 if side == 0 else 35)
	_line(Color("230c20a0"),6,[-5,6,1,3,13,-3])
	_line(INK,5,[-6,4,0,1,12,-5])
	_line(GOLD,3,[-6,4,0,1,12,-5])
	_line(LIGHT,1,[-5,3,1,0,10,-5])
	_pixel(PEARL,11,-6,2,2)
	_fill(INK,[2,-2,3,-7,7,-10,10,-10,10,-6,8,-3,5,-1,10,-2,14,1,10,4,5,4,2,2])
	_fill(Color("378578"),[3,-3,4,-7,9,-9,8,-5,5,-3])
	_fill(Color("88c694"),[4,1,9,-1,12,1,9,3,6,3])
	_line(LIGHT,1,[4,-4,7,-7])
	_line(Color("235c57"),1,[5,1,10,1])
	# A dark metal lip below each petal gives the flower a raised profile.
	_fill(INK,[-8,-3,-6,-5,-3,-5,-2,-8,2,-8,4,-5,4,-3,7,-2,7,2,4,4,4,7,1,9,-2,7,-4,8,-7,6,-7,3,-9,1])
	_fill(Color("b94a46"),[-7,-3,-2,-4,-1,-7,2,-7,3,-3,6,-1,6,2,3,3,3,6,1,8,-2,5,-5,7,-6,6,-5,2,-8,0])
	_fill(Color("ff9976"),[-7,-3,-3,-4,-1,-1,-1,-6,2,-6,2,-2,5,-2,6,1,2,2,3,5,0,6,-2,3,-5,5,-6,3,-4,1,-7,0])
	_line(PEARL,2,[-6,-2,-4,-3,-3,-2])
	_pixel(PEARL,0,-6,2,2)
	_pixel(PEARL,4,-1,2,2)
	_pixel(SILK,-5,3,2,2)
	_pixel(WINE,-3,-2,5,5)
	_pixel(GOLD,-2,-2,4,4)
	_pixel(LIGHT,-2,-2,2,2)

# Bias-cut woven band. A raised fold runs from the tied knot down to the
# far ear. In profile the band passes behind the ear, never across the eye.
func _band(side: int) -> void:
	if side >= 2:
		_at(-3,0)
		_fill(Color("2c11288a"),[-22,52,-23,45,-18,26,-6,10,3,7,6,11,-3,27,-14,52])
		_fill(INK,[-23,49,-23,42,-20,31,-15,21,-8,10,-2,5,4,5,8,9,0,19,-8,32,-16,51])
		_fill(WINE,[-22,48,-21,38,-16,26,-7,12,1,6,6,9,-5,23,-12,37,-17,50])
		_fill(ROSE,[-21,44,-18,32,-13,22,-5,10,1,6,5,8,-3,17,-12,31,-18,47])
		_fill(SCARLET,[-20,41,-15,26,-7,13,1,7,4,8,-5,17,-14,29])
		_line(SILK,2,[-13,25,-8,17,-3,12])
		_line(WINE,1.5,[-8,14,-10,21,-14,27])
		_line(SCARLET,1.5,[-17,43,-13,33,-6,22])
		_knot(-4,11,false)
		return
	var rear := side == 1
	_at(0,0,rear)
	_fill(Color("230f2294"),[-40,47,-37,29,-28,17,-13,10,4,9,25,15,38,31,41,49,36,46,31,32,22,24,6,19,-11,20,-24,25,-32,34,-36,47])
	_fill(INK,[-42,42,-39,29,-34,20,-25,11,-14,6,-3,4,10,5,22,9,32,17,38,26,42,39,41,47,36,46,31,32,25,24,17,20,4,17,-10,18,-21,22,-30,31,-36,46,-40,47])
	_fill(WINE,[-40,44,-38,30,-31,19,-23,12,-12,7,1,5,15,7,26,13,35,23,40,36,40,45,37,44,32,31,24,22,13,17,-5,15,-20,19,-31,29,-37,44])
	_fill(ROSE,[-39,39,-35,25,-29,18,-19,11,-8,7,7,6,21,10,31,18,37,30,39,40,32,27,23,19,9,15,-1,13,-18,16,-29,24,-35,34])
	_fill(SCARLET,[-34,25,-26,15,-15,9,0,6,14,8,25,13,32,21,22,15,8,12,-7,13,-22,17])
	_line(SILK,2,[-18,12,-6,9,4,9,12,10])
	_line(WINE,1.5,[-11,15,1,12,11,12,23,16])
	_line(Color("ff8066"),1,[19,17,26,21,32,29,36,39])
	_line(ROSE,2,[-32,28,-36,36,-38,43])
	# Little running stitches are interrupted by the two gathered folds.
	for point in [Vector2(15,11),Vector2(19,12),Vector2(23,14),Vector2(27,17),Vector2(30,20)]:
		_pixel(SILK,int(point.x),int(point.y),2)
	_knot(22 if rear else -22,14,rear)

func _knot(x: float, y: float, mirror: bool) -> void:
	_at(x,y,mirror)
	_fill(Color("30122492"),[-11,-3,3,-4,10,3,6,8,-3,9,-10,5])
	_fill(INK,[-3,1,-12,2,-14,-3,-12,-7,-6,-8,0,-4,4,-9,11,-10,13,-7,11,-2,4,3,2,7,-4,7])
	_fill(WINE,[-4,0,-11,1,-13,-3,-11,-6,-6,-6,0,-2,5,-8,11,-9,11,-4,3,2,1,6,-3,5])
	_fill(SCARLET,[-11,-2,-11,-6,-6,-6,0,-2,-6,-3])
	_fill(ROSE,[2,-2,5,-7,11,-8,9,-4,4,0])
	_line(SILK,1.5,[2,-3,6,-7,10,-8])
	_line(SILK,1.5,[-11,-4,-8,-5,-5,-4])
	_fill(ROSE,[-5,0,-3,-4,1,-4,4,-1,3,3,0,5,-4,4])
	_fill(SCARLET,[-4,-1,-2,-3,2,-2,0,0,-1,4,-4,3])
	_pixel(SILK,-3,-2,3,2)
	_pixel(WINE,1,1,2,3)

# A six-panel ball cap with a covered crown button, piping, stitched bill
# and a linen maple patch. Match the player's jacket rather than gender.
func _cap(side: int, jacket: Color, pony: bool) -> void:
	var cloth := jacket.lerp(Color("243252"),.32)
	var dark := cloth.lerp(INK,.55)
	var rim := cloth.lerp(Color("fce7bf"),.44)
	var sun := cloth.lerp(Color("fff1d2"),.21)
	var side_on := side >= 2
	var rear := side == 1
	var cx := -4 if side_on else 0
	_at(cx,0)
	_fill(Color("240e2292"),[-43,37,-37,27,37,27,43,40,34,44,25,41,5,39,-18,40,-33,44,-41,43])
	_fill(INK,[-44,39,-43,26,-39,17,-34,11,-26,6,-16,3,-6,2,7,2,18,3,28,7,36,14,41,22,44,34,43,41,32,40,14,37,-9,37,-32,40,-41,42])
	_fill(dark,[-42,39,-41,26,-37,17,-30,10,-21,6,-9,4,11,4,22,6,32,12,39,23,42,37,33,38,13,35,-8,35,-33,38])
	_fill(cloth,[-40,31,-38,20,-31,12,-21,6,-9,4,11,4,21,6,31,12,37,21,39,32,17,31,0,30,-20,33,-40,37])
	_fill(sun,[-37,21,-32,13,-23,7,-11,4,7,4,20,7,26,11,14,10,1,12,-17,13,-29,17])
	_line(rim,1.5,[-31,13,-23,9,-16,7,-9,6])
	_fill(dark,[22,9,30,12,36,20,40,29,41,35,34,34,32,23,28,15])
	_line(INK,1,[-40,35,-23,32,-7,31,8,31,27,33,40,36])
	_line(sun,1,[-39,36,-20,33,0,32,20,33,39,36])
	for sign_x in [-1,1]:
		_at(cx,0,sign_x<0)
		_line(dark,2,[3,4,13,8,20,15,24,24,25,32])
		_line(sun,1,[7,5,14,9,20,16,23,24,24,31])
		for stitch in [Vector2(14,10),Vector2(17,13),Vector2(20,18),Vector2(22,23),Vector2(23,28)]:
			_pixel(rim,int(stitch.x),int(stitch.y),1,2)
		_pixel(dark,29,19,4,4)
		_pixel(INK,30,20,2,2)
		_pixel(rim,30,22,3)
	_at(cx,0)
	_fill(INK,[-6,5,-5,2,-3,1,3,1,6,3,6,5,2,6,-4,6])
	_pixel(cloth,-4,2,8,2)
	_pixel(rim,-3,2,4)
	if rear:
		# The ponytail passes behind the crown. The adjuster remains visible.
		_fill(INK,[-17,35,-15,29,-11,25,-6,23,5,23,11,25,15,29,17,35,14,39,-14,39])
		_fill(dark,[-15,35,-13,30,-8,26,0,25,9,27,14,32,14,36])
		_fill(INK,[-21,32,20,32,21,39,-19,39])
		_pixel(cloth,-19,33,38,4)
		_pixel(sun,-17,33,33)
		for i in 5:_pixel(INK,-14+i*4,35,2,2)
		_pixel(GOLD,6,32,8,7)
		_pixel(dark,7,33,5,5)
		_pixel(LIGHT,7,32,6)
		_pixel(GOLD,9,34,4,2)
		if pony:_pixel(SCARLET,-3,38,7,2)
	elif side_on:
		_line(dark,2,[-2,5,-8,11,-12,21,-13,33])
		_line(rim,1,[-4,6,-10,14,-12,24])
		_fill(INK,[8,32,23,29,39,29,54,32,62,36,64,40,60,43,49,42,37,39,21,38,12,36])
		_fill(dark,[11,33,38,30,53,33,62,39,59,41,48,40,33,37,19,36])
		_fill(cloth,[11,32,33,30,45,31,57,35,61,38,41,35,25,34])
		_line(rim,1.5,[17,32,33,31,45,32,56,35])
		_line(sun,1,[24,36,42,37,58,40])
		_at(cx+31,19)
		_fill(INK,[-3,-5,1,-7,4,-4,6,3,3,7,-2,6,-4,0])
		_fill(PEARL,[-2,-4,1,-5,3,-3,5,3,2,5,-1,4])
		_line(ROSE,2,[0,-2,2,2,2,4])
	else:
		_line(dark,1,[0,6,0,31])
		_fill(INK,[-38,37,-32,31,-22,28,-9,27,10,27,23,28,32,31,38,37,36,41,29,44,16,41,0,40,-16,41,-29,44,-36,41])
		_fill(dark,[-36,37,-27,32,0,30,27,32,36,37,33,41,28,42,14,39,0,38,-14,39,-28,42,-34,40])
		_fill(cloth,[-36,37,-29,31,-17,29,0,28,17,29,29,31,36,37,32,39,17,36,0,35,-17,36,-32,39])
		_line(sun,2,[-34,36,-27,32,-15,30,0,30,15,30,27,32,34,36])
		for x in range(-29,30,4):_pixel(rim,x,32+roundi(x*x*.005),2)
		_line(rim,1,[-34,39,-29,39,-18,37,-3,36])
		# Embroidered maple leaf with a cream border and a single gold vein.
		_at(0,18)
		_fill(dark,[-11,-6,-5,-9,5,-9,11,-6,10,4,6,8,0,10,-6,8,-10,4])
		_fill(PEARL,[-9,-5,-4,-7,4,-7,9,-5,8,3,4,6,0,8,-4,6,-8,3])
		_fill(ROSE,[-7,-2,-4,-1,-4,-4,-2,-3,0,-6,2,-3,4,-4,4,-1,7,-2,5,2,2,3,3,4,-3,4,-2,3,-5,2])
		_pixel(WINE,-1,1,2,5)
		_pixel(GOLD,0,-2,1,5)
