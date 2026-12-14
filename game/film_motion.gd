extends RefCounted

# Distances are measured on the sprite grid, independent of screen size and frame rate.
const OUT = Color("2d2033")
const STEEL = Color("4f5573")
const SKY = Color("aec9cf")
const PAPER = Color("fff2ce")
const GOLD = Color("ffbd38")
const RUST = Color("af4b29")
const SUN = Color("fff398")
const SKIN = [Color("ffd19a"), Color("c57c53"), Color("ffca92")]
const HAIR = [Color("51303a"), Color("362333"), Color("ac4728")]
const LIGHT = [Color("a15841"), Color("76404a"), Color("f79145")]
const COAT = [Color("226264"), Color("dd8633"), Color("ae3343")]
const TRIM = [Color("4b9c90"), Color("ffd478"), Color("ff8064")]
const BAG = [Color("ce7431"), Color("487cab"), Color("499487")]

# Heel strike, loading, passing, rise. The far leg is offset by half a cycle.
# Knee X/Y, shoe X/Y and toe lift. The planted foot moves back four units per pose.
const STEPS = [
	[5,-10,8,0,1], [5,-10,4,0,0], [2,-11,0,0,0], [-1,-10,-4,0,0],
	[-2,-9,-8,-1,-1], [1,-9,-7,-4,-2], [5,-11,-1,-6,-1], [7,-11,5,-3,0],
	[2,-10,3,0,0], [-2,-10,-4,0,0] # standing, for Lily at the gate
]
const ARM = [[-4,0,-6,1],[-3,1,-5,2],[-2,1,-1,3],[0,1,4,2],[2,0,8,-1],[2,0,7,0],[0,1,3,2],[-2,1,-2,2]]

static func _p(c: CanvasItem, x: int, y: int, w: int, h: int, color: Color):
	c.draw_rect(Rect2(x, y, w, h), color)

static func _link(c: CanvasItem, a: Vector2i, b: Vector2i, width: int, color: Color):
	var count := maxi(absi(b.x - a.x), absi(b.y - a.y))
	var r := width >> 1
	for i in count + 1:
		var p := Vector2(a).lerp(b, float(i) / maxi(1, count)).round()
		_p(c, int(p.x) - r, int(p.y) - r, width, width, color)

static func _leg(c: CanvasItem, pose: int, hip: int, near: bool):
	var key: Array = STEPS[pose]
	var a := Vector2i(0, hip)
	var b := Vector2i(key[0], key[1])
	var shoe := Vector2i(key[2], key[3])
	var d := shoe + Vector2i(0, -4)
	var denim := Color("47557c") if near else Color("343451")
	_link(c, a, b, 7, OUT)
	_link(c, b, d, 6, OUT)
	_link(c, a, b, 5, denim)
	_link(c, b, d, 4, denim)
	if near:
		_link(c, a + Vector2i(2,0), b + Vector2i(2,0), 1, Color("8090a9"))
		_p(c, d.x - 2, d.y, 4, 1, Color("96a0b7"))
	var toe := shoe.y - int(key[4])
	_p(c, shoe.x - 3, shoe.y - 4, 6, 5, OUT)
	_p(c, shoe.x + 1, toe - 3, 6, 4, OUT)
	_p(c, shoe.x - 2, shoe.y - 3, 4, 3, PAPER if near else SKY)
	_p(c, shoe.x + 2, toe - 2, 4, 2, PAPER if near else SKY)
	_p(c, shoe.x - 2, shoe.y - 2, 3, 1, RUST)

static func _arm(c: CanvasItem, pose: int, shoulder: int, who: int, near: bool, wave: int):
	var key: Array = ARM[pose]
	var a := Vector2i(0, shoulder)
	var b := Vector2i(key[0], shoulder + 6 + int(key[1]))
	var d := Vector2i(key[2], shoulder + 10 + int(key[3]))
	if wave >= 0:
		b = Vector2i(9, shoulder - 1)
		d = Vector2i(12 + wave, shoulder - 9)
	var hue: Color = COAT[who] if near else COAT[who].darkened(.35)
	_link(c, a, b, 6, OUT)
	_link(c, b, d, 5, OUT)
	_link(c, a, b, 4, hue)
	_link(c, b, d, 3, hue)
	if near: _p(c, -1, shoulder - 2, 3, 2, TRIM[who])
	_p(c, d.x - 1, d.y - 1, 3, 3, SKIN[who])
	if wave >= 0:
		_p(c, d.x - 2, d.y - 4, 5, 5, OUT)
		_p(c, d.x - 1, d.y - 3, 3, 5, SKIN[who])

static func _head(c: CanvasItem, y: int, who: int, pose: int, blink: bool):
	var hair: Color = HAIR[who]
	var lit: Color = LIGHT[who]
	if who == 2:
		var swing: int = [0,1,2,1,0,-1,-2,-1][pose]
		_p(c, -11, y + 2, 8, 8, OUT)
		_p(c, -13 + swing, y + 6, 7, 10, OUT)
		_p(c, -10, y + 3, 7, 7, hair)
		_p(c, -12 + swing, y + 7, 5, 8, hair)
		_p(c, -12 + swing, y + 7, 2, 5, lit)
		_p(c, -9, y + 4, 3, 4, GOLD)
	_p(c, -5, y, 12, 16, OUT)
	_p(c, -7, y + 2, 16, 11, OUT)
	_p(c, 4, y + 10, 6, 3, OUT)
	_p(c, -3, y + 6, 11, 7, SKIN[who])
	_p(c, 0, y + 12, 7, 3, SKIN[who])
	_p(c, 8, y + 11, 1, 1, SKIN[who])
	_p(c, 5, y + 9, 2, 1 if blink else 3, OUT)
	_p(c, 3, y + 12, 2, 1, Color("e47b59"))
	_p(c, 6, y + 13, 2, 1, RUST)
	_p(c, -6, y + 3, 14, 4, hair)
	_p(c, -4, y + 1, 10, 3, hair)
	_p(c, -6, y + 6, 6, 7, hair)
	_p(c, -1, y + 5, 4, 4, hair)
	_p(c, 3, y + 5, 3, 2, hair)
	_p(c, -1, y + 10, 2, 2, SKIN[who])
	_p(c, -4, y + 3, 4, 2, lit)
	_p(c, 1, y + 2, 4, 1, lit)
	if who == 1:
		_p(c, -6, y, 11, 4, OUT)
		_p(c, -8, y + 3, 16, 4, OUT)
		_p(c, -6, y + 2, 12, 3, hair)
		_p(c, -6, y + 4, 3, 1, lit)
		_p(c, 5, y + 4, 3, 2, hair)
	elif who == 2:
		_p(c, 2, y + 5, 3, 1, SUN)
		_p(c, 3, y + 4, 1, 3, SUN)
	else:
		_p(c, -5, y - 1, 11, 4, OUT)
		_p(c, -7, y + 2, 18, 3, OUT)
		_p(c, -4, y, 9, 3, Color("5b7894"))
		_p(c, -6, y + 3, 16, 1, SKY)
		_p(c, 4, y + 1, 1, 2, PAPER)

static func student(c: CanvasItem, feet: Vector2, unit: float, distance: float, who: int, facing: int, t: float, wave := false):
	var pose := 2 if wave else floori(distance / 4.0) % 8
	var rise: int = [0,1,0,-1,0,1,0,-1][pose]
	var hip := -18 + rise
	var shoulder := hip - 12
	c.draw_set_transform(feet.round(), 0, Vector2(facing * unit, unit))
	_p(c, -13, -1, 26, 3, Color("31193044"))
	_p(c, -9, 0, 18, 1, Color("31193050"))
	_arm(c, (pose + 4) % 8, shoulder, who, false, -1)
	_leg(c, 9 if wave else (pose + 4) % 8, hip, false)
	_leg(c, 8 if wave else pose, hip, true)
	_p(c, -5, shoulder - 3, 11, 17, OUT)
	_p(c, -4, shoulder - 2, 9, 15, COAT[who])
	_p(c, 4, shoulder, 1, 9, TRIM[who])
	_p(c, -4, hip - 1, 9, 1, TRIM[who])
	_p(c, -4, shoulder - 1, 7, 1, PAPER)
	var bag_y := shoulder + int(pose % 4 == 1)
	_p(c, -11, bag_y - 1, 9, 15, OUT)
	_p(c, -10, bag_y, 7, 13, BAG[who])
	_p(c, -10, bag_y + 1, 7, 2, BAG[who].lightened(.36))
	_p(c, -12, bag_y + 6, 7, 7, OUT)
	_p(c, -11, bag_y + 7, 5, 5, BAG[who])
	_p(c, -10, bag_y + 8, 3, 1, GOLD)
	_p(c, -4, shoulder - 2, 6, 2, BAG[who])
	_arm(c, pose, shoulder, who, true, roundi(sin(t * 10.0) * 2.0) + 2 if wave else -1)
	_head(c, shoulder - 17, who, floori(t*6)%8 if wave else pose, fposmod(t + who, 3.2) < .12)
	c.draw_set_transform(Vector2.ZERO)

static func _wheel(c: CanvasItem, x: int, angle: float):
	var hub := Vector2(x, 69)
	for ring in [[13,OUT],[11,Color("3b3546")],[9,OUT],[8,STEEL],[7,SKY],[6,STEEL],[3,OUT],[2,PAPER]]:
		c.draw_circle(hub, ring[0], ring[1])
	for i in 8:
		var rim := Vector2.from_angle(angle + i * TAU / 8)
		var lug := hub + (rim * 4.6).round()
		_p(c, int(lug.x), int(lug.y), 2, 2, OUT)
		var tread := hub + (rim * 10.8).round()
		_p(c, int(tread.x), int(tread.y), 1, 2, Color("655569") if i != 0 else SKY)
	_p(c, x - 4, 62, 7, 1, PAPER)
	_p(c, x - 1, 68, 2, 1, Color.WHITE)

static func _window(c: CanvasItem, x: int, rider: int, t: float, travel: float):
	_p(c, x, 10, 18, 27, OUT)
	_p(c, x + 1, 11, 16, 25, STEEL)
	_p(c, x + 2, 12, 14, 23, Color("3c5268"))
	_p(c, x + 2, 12, 14, 9, Color("528198"))
	_p(c, x + 2, 12, 14, 3, Color("7db0bb"))
	_p(c, x + 2, 18, 14, 1, Color("c4dfd4"))
	_p(c, x + 1, 19, 16, 1, OUT)
	_p(c, x + 2, 29, 5, 6, OUT)
	if rider >= 0:
		var y := 21 + roundi(sin(t * 2 + x))
		_p(c, x + 5, y, 8, 9, OUT)
		_p(c, x + 3, y + 2, 11, 5, OUT)
		_p(c, x + 9, y + 4, 5, 4, SKIN[rider])
		_p(c, x + 5, y + 1, 7, 3, HAIR[rider])
		_p(c, x + 6, y + 1, 3, 1, LIGHT[rider])
		_p(c, x + 12, y + 5, 1, 1, OUT)
		_p(c, x + 5, y + 9, 9, 34 - y - 8, OUT)
		_p(c, x + 6, y + 9, 7, 34 - y - 8, COAT[rider])
		if x == 166: _link(c, Vector2i(x + 9,32), Vector2i(x + 15,29), 2, GOLD)
	_p(c, x + 2, 21, 14, 14, Color("8ccee22e"))
	var shine := roundi(fposmod(travel * .35 + x + t * 3, 65))
	for j in 23:
		var k := shine - (j >> 1)
		if k > 1 and k < 14: _p(c, x + k, j + 12, 3, 1, Color("d7feff42"))

# The axle follows distance / radius even during braking. Suspension moves only the body.
static func bus(c: CanvasItem, travel: float, t: float, brake: float, door: float, unit:float=3.0, roof:float=246.0):
	var origin := Vector2(roundf(-580 + travel * 3), roof)
	c.draw_set_transform(origin, 0, Vector2(unit,unit))
	_p(c, -4, 79, 222, 5, Color("291c384d"))
	_p(c, 8, 80, 193, 3, Color("21162e7c"))
	_p(c, 9, 59, 194, 16, OUT)
	var bounce := roundf((1.0 - brake) * sin(travel * .16) + sin(brake * PI))
	c.draw_set_transform(origin + Vector2(0,bounce * unit), 0, Vector2(unit,unit))
	# Rolled roof, rain rail, windshield pillar, stepped bonnet and bumper.
	_p(c, 6, 0, 173, 71, OUT)
	_p(c, 2, 3, 183, 67, OUT)
	_p(c, 0, 7, 187, 60, OUT)
	_p(c, 3, 5, 180, 61, GOLD)
	_p(c, 5, 3, 175, 5, Color("ffdc75"))
	_p(c, 7, 1, 169, 3, PAPER)
	_p(c, 4, 8, 179, 2, RUST)
	_p(c, 3, 38, 182, 3, RUST)
	_p(c, 3, 39, 182, 1, SUN)
	_p(c, 3, 57, 181, 11, Color("db6e2a"))
	_p(c, 3, 67, 181, 2, RUST)
	_p(c, 183, 38, 25, 32, OUT)
	_p(c, 205, 41, 8, 28, OUT)
	_p(c, 183, 40, 24, 24, GOLD)
	_p(c, 206, 43, 5, 21, GOLD)
	_p(c, 185, 40, 21, 2, SUN)
	_p(c, 209, 44, 3, 10, OUT)
	_p(c, 198, 54, 14, 11, RUST)
	_p(c, 204, 55, 7, 4, OUT)
	_p(c, 205, 56, 5, 2, SUN)
	_p(c, 210, 56, 6, 2, Color("fff9b877"))
	for y in [41,54,63]:
		_p(c, 2, y, 142, 3, OUT)
		_p(c, 2, y + 1, 141, 1, STEEL)
	for x in [0,201]:
		_p(c, x, 64, 17, 7, OUT)
		_p(c, x, 65, 16, 3, STEEL)
		_p(c, x, 65, 16, 1, SKY)
	for x in [7,15,164,173]:
		_p(c, x, 4, 6, 4, OUT)
		_p(c, x + 1, 5, 4, 2, Color("ef4938") if (floori(t * 3) + x) % 2 == 0 else RUST)
	_p(c, 1, 46, 4, 7, OUT)
	_p(c, 2, 47, 2, 5, Color("ff5946") if brake > .12 else RUST)
	for i in 7:
		_window(c, 6 + i * 19, [1,-1,0,2,-1,1,0][i], t, travel)
	_window(c, 166, 1, t, travel)
	_p(c, 184, 16, 10, 2, OUT)
	_p(c, 192, 15, 5, 12, OUT)
	_p(c, 193, 16, 2, 9, SKY)
	for j in 5: _p(c, 191 + 2 * j, 45, 1, 4, RUST)
	for x in [7,28,50,110,134]:
		_p(c, x, 46, 1, 6, Color("e18e31"))
		_p(c, x + 1, 46, 1, 1, SUN)
	# Painted school pennant and parallel pinstripes.
	for x in [57,86]:
		_p(c, x, 47, 16, 1, RUST)
		_p(c, x + 3, 50, 10, 1, RUST)
	for i in 7: _p(c, 75, 45 + i, 10 - absi(i - 3) * 2, 1, Color("9a3037"))
	_p(c, 77, 47, 2, 2, PAPER)
	_p(c, 81, 47, 2, 2, PAPER)
	for x in [43,185]:
		for y in 16:
			var extent := roundi(sqrt(225.0 - y*y))
			_p(c,x-extent-1,68-y,extent*2+3,1,RUST)
			_p(c,x-extent,69-y,extent*2+1,1,OUT)
		_p(c, x - 7, 53, 13, 1, SUN)
	# The two folding leaves uncover the steps from the center.
	_p(c, 141, 9, 24, 62, OUT)
	for i in 3:
		_p(c, 143, 57 + i * 5, 20, 3, STEEL)
		_p(c, 143, 57 + i * 5, 20, 1, SKY)
	# The student on the steps can be seen through the widening doorway.
	if door > 0 and t < 7.38:
		var who := 0 if t < 6.32 else 1
		var y := -roundi(5 * (1 - smoothstep(6.33,6.92,t))) if who else 0
		c.draw_set_transform(origin + Vector2(153*unit,unit*y), 0, Vector2(unit,unit))
		_p(c, -4, 48, 4, 15, STEEL)
		_p(c, 1, 48, 4, 15, STEEL)
		_p(c, -5, 62, 6, 2, SKY)
		_p(c, 1, 62, 6, 2, SKY)
		_p(c, -6, 32, 12, 17, COAT[who])
		_p(c, -6, 32, 2, 13, BAG[who])
		_head(c,17,who,2,false)
		c.draw_set_transform(origin, 0, Vector2(unit,unit))
	var panel := 10 - roundi(door * 8)
	for x in [143,163-panel]:
		_p(c, x, 11, panel, 56, Color("a35329"))
		_p(c, x, 11, 1, 56, GOLD)
		if panel < 5: continue
		for y in [13,40]:
			_p(c, x + 1, y, panel - 2, 24, OUT)
			_p(c, x + 2, y + 1, panel - 4, 22, Color("47687f"))
			_p(c, x + 2, y + 1, panel - 4, 5, Color("8dbecc"))
			_p(c, x + 2, y + 6, panel - 4, 1, SKY)
	c.draw_set_transform(origin, 0, Vector2(unit,unit))
	for x in [43,185]: _wheel(c, x, travel / 13.0)
	c.draw_set_transform(Vector2.ZERO)
