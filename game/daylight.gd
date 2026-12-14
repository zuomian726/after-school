extends RefCounted

# Street fixtures use the cropped district coordinates. Each triplet is
# bulb x, bulb y, pavement y. A wall sconce has no free-standing pole.
const POSTS = {
	12:[[542,297,364],[737,297,364]],
	25:[[86,243,404],[1201,243,404]],
	26:[[72,287,450],[1216,287,450]],
	30:[[107,221,355]],
	31:[[263,118,318],[784,118,318]]
}
const PUBLIC_ENTRIES = [0,4,5,14,15,16,17,18,21,22,23,25,26,29,30,32,33]
var poles:Array[Vector3] = []

func prepare(site:int):
	poles.clear()
	var points:Array = POSTS.get(site,[])
	if site in [0,1,3,4,5,6,7,8,9]:
		points = [[112,381,493],[1176,381,493]]
	elif site in [10,11,13,14,15,16,19,20,21]:
		points = [[158,406,562],[1130,406,562]]
	elif site in [2,22,27,28,29,32,33,34]:
		points = [[66,380,526],[1213,380,526]]
	for p in points:poles.append(Vector3(p[0],p[1],p[2]))

static func _pool(w:CanvasItem, foot:Vector2, radii:Vector2, hue:Color, power:float):
	if power < 0.01:return
	w.draw_set_transform(foot,0.0,radii)
	for i in range(6,0,-1):
		w.draw_circle(Vector2.ZERO,i/6.0,Color(hue,power*(0.025+0.014*(6-i))))
	w.draw_set_transform(Vector2.ZERO)

static func _shadow(w:CanvasItem, base:Vector2, delta:Vector2, width:float, energy:float):
	if energy<0.03:return
	var side := Vector2(width,0)
	var tip := (base+delta).round()
	w.draw_colored_polygon(PackedVector2Array([base-side,base+side,tip+side*0.74,tip-side*0.74]),
		Color(0.125,0.108,0.245,0.18*energy))
	w.draw_set_transform(tip,0.0,Vector2(width*0.88,width*0.39))
	w.draw_circle(Vector2.ZERO,1.0,Color(0.125,0.108,0.245,0.14*energy))
	w.draw_set_transform(Vector2.ZERO)

func draw(w, site:int, air:bool, sky:Vector4, surface:Vector4):
	var minute:float = Book.hero.time
	var azimuth := cos(PI*smoothstep(342.0,1160.0,minute))
	var direct := (1.0-sky.x)*(1.0-0.95*sky.w)
	var home := site==60 or site==61
	var lamp:bool = home and Book.hero.house.get("light",true)
	var veil := 0.0
	if home:
		veil = clampf((minute-1030.0)/450.0,0,0.52)+(0.0 if lamp else 0.11)
	w.scenery.active.material.set_shader_parameter("sun",Vector4(azimuth,direct,veil,float(lamp)))
	var power := smoothstep(0.0,0.85,sky.x+0.34*sky.z+0.19*sky.w)
	if not air:
		if site==62:
			for x in [330,915]:
				_pool(w,Vector2(x,283),Vector2(334,225),Color("ffe2a3"),power*0.42)
		elif site==61 or (site==60 and lamp):
			var target := Vector2(703,472) if site==61 else Vector2(857,417)
			_pool(w,target,Vector2(181,61),Color("ffc466"),0.29+power*0.53)
		return

	var drift := Vector2(azimuth*0.67,0.15+0.22*absf(azimuth))
	var gold := Color("ffbf54")
	for pole in poles:
		var base := Vector2(pole.x,pole.z)
		var bulb := Vector2(pole.x,pole.y)
		_shadow(w,base,drift*(pole.z-pole.y),5.0,direct)
		if power<0.01:continue
		_pool(w,base,Vector2(91,30),gold,power*(0.88-0.15*surface.z))
		_pool(w,bulb,Vector2(61,64),gold,power*1.27)
		w.draw_rect(Rect2(bulb-Vector2(5,7),Vector2(10,15)),Color(1,0.96,0.73,power))
		w.draw_rect(Rect2(bulb-Vector2(13,1),Vector2(26,2)),Color(1,0.85,0.51,power*0.65))
		if surface.x>0:
			for i in 7:
				var wave := roundf(sin(3.0*w.elapsed+i*2.7+pole.x)*4.0)
				var width := 15.0-i*1.6
				w.draw_rect(Rect2(base.x-width+wave,base.y+6+i*6,2*width,3),
					Color(1.0,0.78,0.37,power*surface.x*(0.54-0.061*i)))
	if site in PUBLIC_ENTRIES:
		var entry := Vector2(266,182) if site==17 else Vector2(643,391 if site in [18,23,25,26,30] else 462)
		_pool(w,entry,Vector2(103,34),gold,power*0.68)
	_shadow(w,Book.pos,drift*w.actor_height(Book.pos)*0.64,13.0,direct)
	for index in w.neighbors:
		if w.life.actors.has(index):
			var foot:Vector2 = w.person_pos(index)
			_shadow(w,foot,drift*w.actor_height(foot)*0.64,12.0,direct)
