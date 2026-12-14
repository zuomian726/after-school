extends RefCounted

const Weather = preload("res://game/scenery_weather.gd")
const SIZE = Vector2(1280,720)

# Multi-panel landmarks are in stage pixels so the atlas can be repacked
# without relocating ripples, lights or seasonal snow. Single canvases
# retain their native art coordinates.
const LIGHTS = {
	0:[[701,273,52]],2:[[631,397,72],[975,306,53]],4:[[671,338,47]],5:[[612,88,54],[392,343,42]],
	9:[[169,225,65],[1112,225,65]],10:[[298,88,52],[974,88,52]],11:[[246,92,53],[1054,92,53]],
	14:[[540,234,58],[646,221,64],[747,234,58]],15:[[637,310,61]],16:[[442,386,47],[832,386,47]],
	17:[[47,136,63],[86,136,62],[321,117,43],[375,117,43],[546,63,57],[588,63,57],[1257,745,53]],
	18:[[372,267,50],[496,276,61],[785,276,61],[912,267,50]],19:[[486,314,43]],20:[[645,206,46]],21:[[652,260,42]],
	22:[[588,305,48],[720,305,48]],23:[[479,214,65],[614,218,53],[722,218,53],[852,214,65]],
	25:[[262,196,64],[567,222,39],[730,223,39],[1018,208,58]],26:[[455,312,51],[832,314,51],[644,241,110]],
	27:[[568,253,97],[979,341,55]],29:[[636,277,58]],30:[[511,279,73],[771,279,73]],
	31:[[1020,198,53]],32:[[531,242,74],[779,242,74]],33:[[639,191,120],[507,345,47],[774,345,48]],
	41:[[1132,235,45]],42:[[147,155,55],[1132,152,55]],43:[[281,170,51],[628,170,49],[1124,214,72]],
	48:[[69,236,53],[714,234,54]],49:[[647,275,78],[1054,248,53]],50:[[191,56,61],[642,55,58],[1088,55,59]],
	51:[[255,149,69],[1039,146,69]],52:[[188,209,64],[1071,212,66]],53:[[635,193,58]],55:[[588,222,57]],
	60:[[317,291,53],[1015,220,76],[1395,739,60]],61:[[1440,204,67],[792,118,48],[894,315,97]]
}
const WATER = {
	3:[[422,286,334,34],[523,253,156,18]],4:[[841,353,249,16]],5:[[787,104,277,107],[818,270,111,51]],
	6:[[453,143,236,58],[688,283,342,30]],12:[[260,215,280,67],[750,183,243,53],[746,251,137,40]],
	13:[[259,176,201,106],[535,122,140,54],[903,312,110,80]],19:[[705,136,256,93]],
	20:[[954,202,122,77]],31:[[440,233,191,11]],34:[[762,85,216,27],[956,113,101,44]],
	46:[[578,204,591,54]]
}
const LEDGES = {
	17:[[19,187,110],[242,7,449],[503,136,664],[1006,425,1156],[1004,476,1157],
		[274,752,460],[283,834,447],[1188,657,1290],[1323,632,1587]],
	23:[[375,159,938],[70,317,279]],24:[[749,161,1016],[198,165,535]],25:[[162,112,493],[759,135,1133]],
	26:[[466,202,824]],30:[[384,130,552],[743,130,923]],31:[[945,137,1107]],12:[[226,350,507]],
	18:[[381,222,891]],0:[[601,197,849]],4:[[376,255,553]],8:[[377,157,663]],13:[[625,347,797]],
	15:[[401,242,881]],19:[[290,179,749]],22:[[365,263,937]],32:[[319,281,925]],47:[[1005,216,1204]]
}

# Window panes in screen coordinates, shared by droplets, frost and motes.
const PANES = {
	40:[Rect2(512,13,257,177)],41:[Rect2(578,30,140,179)],42:[Rect2(479,57,330,157)],
	44:[Rect2(379,4,134,137),Rect2(570,4,132,137),Rect2(762,4,134,137)],
	49:[Rect2(320,59,108,144),Rect2(901,59,104,144)],50:[Rect2(1067,80,127,121)],
	60:[Rect2(360,46,275,171)],61:[Rect2(391,42,114,110)],
	62:[Rect2(17,31,57,246),Rect2(111,5,48,235),Rect2(195,5,41,154)]
}

var daylight = preload("res://game/daylight.gd").new()
var last_sky := Vector4.ZERO
var last_tick := -1.0
var site:int
var lamps:Array[Vector3] = []
var water:Array[Rect2] = []
var sticks:Array[Vector3] = []
var patches:Array[Vector2] = []
var paths:Array[Rect2] = []
var prints:Array[Vector4] = []
var previous := Vector2.INF
var alternate := -1
var tile:Rect2

func _stage(x:float,y:float) -> Vector2:
	return ((Vector2(x,y)-tile.position)*SIZE/tile.size).round()

func _lamp(x:int,y:int,r:int):
	var center := _stage(x,y)
	lamps.append(Vector3(center.x,center.y,r))

func _garden(zone:Rect2, count:int):
	for i in count:
		var offset := Vector2(fposmod(i*0.618+site*0.37,1.0),fposmod(i*0.376+site*0.17+i*i*0.027,1.0))
		patches.append((zone.position+zone.size*offset).round())

func prepare(sheet:int, room:int, area:int, frame:Rect2):
	tile = Rect2(Vector2.ZERO,SIZE) if sheet in [1,2,3] else frame
	site = area if sheet < 3 else 40+room if sheet==3 else 56+sheet
	last_tick = -1.0
	daylight.prepare(site)
	lamps.clear()
	water.clear()
	sticks.clear()
	patches.clear()
	paths.clear()
	prints.clear()
	previous = Vector2.INF
	for lamp in LIGHTS.get(site,[]):_lamp(lamp[0],lamp[1],lamp[2])
	for spot in WATER.get(site,[]):
		water.append(Rect2(_stage(spot[0],spot[1]),Vector2(spot[2],spot[3])*SIZE/tile.size))
	for ledge in LEDGES.get(site,[]):
		var a := _stage(ledge[0],ledge[1])
		var b := _stage(ledge[2],ledge[1])
		sticks.append(Vector3(a.x,a.y,b.x-a.x))
	if sheet==0:
		_garden(Rect2(289,464,218,104),11)
		_garden(Rect2(388,584,123,113),6)
		_garden(Rect2(754,485,71,217),6)
		_garden(Rect2(829,654,368,57),8)
		_garden(Rect2(372,232,144,35),5)
		paths.assign([Rect2(316,295,392,127),Rect2(911,298,293,98),Rect2(575,143,147,533)])
	elif sheet==1:
		_garden(Rect2(204,492,371,199),17)
		_garden(Rect2(706,487,317,205),16)
		paths.assign([Rect2(54,408,1172,46),Rect2(620,372,58,312)])
	elif sheet==2:
		_garden(Rect2(237,588,296,87),12)
		_garden(Rect2(789,591,321,85),10)
		var cross=536 if area in [10,11,13,14,15,16,19,20,21] else 466 if area in [0,1,3,4,5,6,7,8,9] else 550
		paths.assign([Rect2(87,cross-18,1105,36),Rect2(605,cross,70,720-cross)])
	elif room in [5,6,7,14]:
		if room!=6:
			_garden(Rect2(14,491,103,193),6)
			_garden(Rect2(1168,507,99,167),6)
		paths.assign([Rect2(213,393,881,271)])

func _glow(w:CanvasItem, p:Vector2, radius:float, tint:Color):
	for k in range(6,0,-1):
		w.draw_circle(p,roundf(radius*k/6.0),Color(tint,tint.a*(0.136-k*0.016)))

func _lights(w:CanvasItem, sky:Vector4, t:float):
	var power := smoothstep(0.0,0.85,sky.x+sky.z*0.34+sky.w*0.19)
	if site in [2,26,33,48,49,51,52,61]:power = maxf(power,0.41)
	if power < 0.025:return
	var hue := Color("ffb754")
	if site in [9,10,11,33,52]:hue = Color("91ddff")
	for i in lamps.size():
		var beam := lamps[i]
		var point := Vector2(beam.x,beam.y)
		if site==60 and not Book.hero.house.light:continue
		var intensity := power*(0.93+0.045*sin(t*1.76+point.x)+0.017*sin(t*4.16+i))
		_glow(w,point,beam.z,Color(hue,intensity))
		# A tiny hot core belongs only on the bulbs, never on a face in a window.
		if site in [18,61]:
			w.draw_rect(Rect2(point-Vector2(3,5),Vector2(6,9)),Color(1,0.96,0.73,intensity))
			w.draw_rect(Rect2(point-Vector2(8,1),Vector2(16,2)),Color(1,0.9,0.59,intensity*0.68))
	if site==17:
		var lit := Color(1,0.77,0.35,power*0.32)
		# Separate panes cast two warm strips down the steps. Keep their
		# shadow gaps and the blue locker doors on either side untouched.
		for x in [235,275]:
			for line in 4:
				w.draw_rect(Rect2(x-line*2,169+line*16,24+line*4,11),Color(lit,lit.a*(1-line*0.18)))
		for i in 3:
			w.draw_rect(Rect2(943,568+i*12,30,4),Color(0.85,0.98,1,power*0.82))
	if site==2:
		for i in 10:
			var rise := fposmod(t*48+i*17,69.0)
			w.draw_rect(Rect2(625+i%3*4+roundf(7*sin(i+rise*0.09)),395-rise,2,3),Color(1,0.81,0.39,1-rise/69.0))

func _landmark(w:CanvasItem,t:float,sky:Vector4):
	if site==3:
		# The cascade moves down, while the bottom pool ripples sideways.
		for i in 18:
			var frac := fposmod(i*0.618+t*(1.12+i%4*0.19),1.0)
			var p := _stage(499+i%11*20+frac*15,125+frac*119)
			w.draw_rect(Rect2(p,Vector2(2+i%3,10+i%5*4)),Color(0.91,0.98,1,(0.40-sky.x*0.21)*sin(frac*PI)))
			var mist := _stage(493+i*13,251-sin(frac*PI)*16)
			w.draw_rect(Rect2(mist,Vector2(4,3)),Color(0.88,0.96,1,0.58*(1-frac)))
	elif site==31 and Book.today.season!=1:
		for side in [-1,1]:
			for i in 12:
				var u := fposmod(i*0.373+t*0.78,1.0)
				var p := _stage(539+side*(18+76*u),101+116*u*u)
				w.draw_rect(Rect2(p,Vector2(2,3)),Color(0.8,0.98,1,0.57))
	elif site==5 and sky.x+sky.w>0.38:
		var arc := sin(t*0.73)*0.31
		var anchor := _stage(612,88)
		var tint := Color(1,0.91,0.61,clampf(sky.x+sky.w,0,1)*0.097)
		for layer in 3:
			var width := 0.036*(layer+1)
			w.draw_colored_polygon(PackedVector2Array([anchor,
				anchor+Vector2(566,0).rotated(arc-width),
				anchor+Vector2(566,0).rotated(arc+width)]),tint)
	elif site in [26,27]:
		for i in 24:
			var bulb:Vector2
			if site==26:
				bulb = _stage(465+(i%12)*32,204 if i<12 else 272)
			else:
				var a := TAU*i/24.0
				bulb = _stage(557+206*cos(a),240+202*sin(a))
			var power := (0.37+0.56*sky.x)*(0.66+0.34*sin(4.7*t-i*1.57))
			w.draw_rect(Rect2(bulb-Vector2(2,2),Vector2(5,5)),Color(1,0.94,0.57,power))

func _snow(w:CanvasItem, cover:float, night:float):
	var snow := Color("f4faff").lerp(Color("879fc9"),night)
	var edge := Color("97b4d5").lerp(Color("526e92"),night)
	for ledge in sticks:
		var n := ceili(ledge.z/13.0)
		var width := ledge.z/n
		for i in n:
			var left := roundf(ledge.x+i*width)
			var dx := roundf(ledge.x+(i+1)*width)-left
			var depth := roundf(cover*(6+posmod(i*i+site*11+i*3,5)))
			w.draw_rect(Rect2(left,ledge.y+1,dx,3),edge)
			w.draw_rect(Rect2(left,ledge.y-depth+2,dx,depth),snow)
			if i%4==1:
				w.draw_rect(Rect2(left+4,ledge.y+2,3,roundf(cover*6)),edge)
				w.draw_rect(Rect2(left+4,ledge.y+2,1,roundf(cover*5)),snow)

func _garden_motion(w:CanvasItem, sky:Vector4, surface:Vector4, t:float):
	var wind := Weather.gust(t)
	var season:int = Book.today.season
	var blade := Color("c8cb44") if season==0 else Color("b9e659") if season==2 else Color("83c94a")
	blade = blade.lerp(Color("63749c"),sky.x*0.82)
	var fireflies := season==3 and sky.x+sky.z>0.29 and surface.x==0.0
	for i in patches.size():
		var p := patches[i]
		var phase := sin(i*1.72+t*2.53)
		if surface.z > 0:
			var glint := maxf(0,sin(t*1.71+i*3.28)-0.71)*2.65
			var tint := Color(0.93,0.98,1.0,glint)
			w.draw_rect(Rect2(p-Vector2(4,0),Vector2(9,1)),tint)
			w.draw_rect(Rect2(p-Vector2(0,3),Vector2(1,7)),tint)
			continue
		var bend := roundf((wind*(5.0+surface.x*3)+phase*1.38))
		for k in [-1,0,1]:
			var h := 6 + posmod(3*i-k,5)
			var root := p+Vector2(k*3,0)
			var tip := root+Vector2(k*3+bend,-h)
			w.draw_line(root,tip,blade.darkened(0.39 if k==0 else 0.15),2)
			w.draw_rect(Rect2(tip,Vector2(2,3)),blade)
		if season==2 and i%3!=0:
			var flower := p+Vector2(bend,-11)
			w.draw_rect(Rect2(flower-Vector2(4,1),Vector2(8,3)),Color("ffcbde").darkened(sky.x*0.45))
			w.draw_rect(Rect2(flower-Vector2(1,3),Vector2(3,7)),Color("fff4ec").darkened(sky.x*0.45))
			w.draw_rect(Rect2(flower,Vector2(2,2)),Color("ffb632"))
		if fireflies and i%2==1:
			var light := (p+Vector2(cos(i+t*0.7)*26,-40+sin(i+t*1.01)*20)).round()
			var power := (0.5+0.5*sin(t*1.87+i))*minf(1.0,sky.x+sky.z)
			_glow(w,light,15.0,Color(0.91,1,0.37,power))
			w.draw_rect(Rect2(light,Vector2(3,3)),Color(1.0,1.0,0.62,power))

func _windows(w:CanvasItem, sky:Vector4, t:float):
	for pane in PANES.get(site,[]):
		if Book.today.weather in [2,3,5]:
			var snow:bool = Book.today.weather==5
			for i in ceili(pane.size.x/8):
				var speed := (21 if snow else 105) + i%6*3
				var u := fposmod(i*53+(sin(i+t)*4 if snow else 0),pane.size.x-5)
				var v := fposmod(i*37+t*speed,pane.size.y-16)
				var p:Vector2 = (pane.position+Vector2(u,v)).round()
				w.draw_rect(Rect2(p,Vector2(2,2 if snow else 9)),Color(0.8,0.93,1,0.59))
				if not snow:w.draw_rect(Rect2(p+Vector2(-1,8),Vector2(3,2)),Color(0.87,0.95,1,0.74))
		var sun := (1.0-sky.x)*(1.0-sky.w)
		if sun>0.01:
			for i in 9:
				var dust:Vector2 = pane.end+Vector2(36*sin(i*4.7+t*0.41),fposmod(i*23-t*10,239))
				w.draw_rect(Rect2(dust.round(),Vector2(2,2)),Color(1,0.96,0.72,(0.37+0.33*sin(i+t*1.6))*sun))
	if site==62:
		# Match the hands of the small brass wall clock to school time.
		var clock := Vector2(736,39)
		w.draw_circle(clock,24,Color("ffe3b9").darkened(0.28*sky.x))
		for hand in 2:
			var minutes:float = Book.hero.time
			var angle := minutes*TAU/(720.0 if hand==0 else 60.0)
			var tip := (clock+Vector2.UP.rotated(angle)*(16 if hand==0 else 23)).round()
			w.draw_line(clock,tip,Color("402734"),3 if hand==0 else 2)
		w.draw_circle(clock,3,Color("a04a39"))

func _water_motion(w:CanvasItem, t:float, sky:Vector4, rain:float):
	var hue := Color("edffff").lerp(Color("fdb165"),sky.z)
	var intensity := (0.67-sky.x*0.24-rain*0.23)
	for zone in water:
		for i in clampi(ceili(zone.get_area()/1624.0),3,19):
			var p := zone.position + zone.size * Vector2(0.09+fposmod(i*0.723,0.76),0.12+fposmod(i*0.627,0.73))
			var wave := sin(t*2.6+i*4.5)
			p.x += roundf(4*wave)
			w.draw_rect(Rect2(p.round(),Vector2(4+i%5*2,2)),Color(hue,(0.53+wave*0.47)*intensity))
			if i%4==0:
				Weather.ripple(w,p.round(),fposmod(t*(0.82+rain*1.45)+i*0.43,1.0),0.82,Color(hue,0.56))

func _rain(w:CanvasItem, t:float, rain:float):
	if paths.is_empty():return
	var tint := Color(0.79,0.93,1,0.72)
	for i in (25 if rain>0.85 else 15):
		var zone := paths[i%paths.size()]
		var tick := t*(1.32+rain*0.46)+i*0.267
		var phase := floorf(tick)
		var p := zone.position+zone.size*Vector2(fposmod(i*0.617+phase*0.729,1.0),fposmod(i*0.47+phase*0.344,1.0))
		Weather.ripple(w,p.round(),tick-phase,0.65+(i%6)*0.09,tint)
	for zone in paths:
		for i in 4:
			var p := (zone.position+zone.size*Vector2(0.16+0.211*i,0.56+0.23*sin(i*4.0))).round()
			var len_px := 9+i*4
			w.draw_rect(Rect2(p-Vector2(len_px,1),Vector2(2*len_px,4)),Color(0.38,0.57,0.79,0.16))
			w.draw_rect(Rect2(p+Vector2(-len_px,3),Vector2(len_px,2)),Color(0.89,0.96,1,0.2+sin(t*4+i)*0.09))

func _tracks(w, t:float, snow:float):
	# Transient boots only. Teleports, wheeled movement and new locations
	# start a fresh trail, without modifying the save or the movement code.
	var riding:bool = not Book.inside and (Book.hero.board or Book.hero.ride==2 or Book.hero.get("town",{}).get("driving",false))
	if previous==Vector2.INF or previous.distance_to(Book.pos)>103 or riding:
		previous = Book.pos
	if previous.distance_to(Book.pos)>23:
		var step := previous.direction_to(Book.pos)
		var mark := previous+step.orthogonal()*alternate*7
		alternate *= -1
		prints.append(Vector4(roundf(mark.x),roundf(mark.y),t,step.angle()))
		previous = Book.pos
	while not prints.is_empty() and (t-prints[0].z>6.0 or prints.size()>18):prints.pop_front()
	for stamp in prints:
		var alpha := (1.0-smoothstep(1.5,6.0,t-stamp.z))*snow
		w.draw_set_transform(Vector2(stamp.x,stamp.y),stamp.w)
		w.draw_rect(Rect2(-6,-2,11,6),Color(0.33,0.4,0.59,0.35*alpha))
		w.draw_rect(Rect2(0,-3,5,5),Color(0.33,0.4,0.59,0.34*alpha))
		w.draw_rect(Rect2(-6,3,9,1),Color(1,1,1,0.77*alpha))
		w.draw_set_transform(Vector2.ZERO)

func draw(w, air:bool, sky:Vector4, surface:Vector4):
	var t:float = w.elapsed
	# Talking, doing homework and waiting can advance the clock by an hour
	# in one step. Only carry light between frames of the same location.
	if last_tick>=0.0 and w.active and t>=last_tick:
		var weight := 1.0-exp(-9.0*(t-last_tick))
		if last_sky.distance_squared_to(sky)>0.000001:
			sky = last_sky.lerp(sky,weight)
			w.scenery.climate = sky
			w.scenery.active.material.set_shader_parameter("sky",sky)
	last_tick = t
	last_sky = sky
	daylight.draw(w,site,air,sky,surface)
	_lights(w,sky,t)
	if not air:
		_windows(w,sky,t)
		return
	if surface.z>0:
		_snow(w,surface.z,sky.x)
		_tracks(w,t,surface.z)
	_landmark(w,t,sky)
	_garden_motion(w,sky,surface,t)
	_water_motion(w,t,sky,surface.x)
	if surface.x>0:_rain(w,t,surface.x)
	Weather.particles(w,t,false,sky.x)
