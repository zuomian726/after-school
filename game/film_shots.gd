extends RefCounted

const Motion = preload("res://game/film_motion.gd")
const Paper = preload("res://game/film_paper.gd")
const Weather = preload("res://game/scenery_weather.gd")
const CUTS = [[3.45,7.05], [2.25,6.35], [3.65,7.58]]
const CUES = [
	[[1.28,&"page"],[4.51,&"page"],[7.08,&"drop"]],
	[[.81,&"bell"],[6.56,&"step"],[7.22,&"ball"],[7.63,&"step"]],
	[[1.24,&"ball"],[4.00,&"page"],[6.35,&"page"],[7.60,&"bell"]]
]
const HONEY = Color("ffbf64")
const WHITE = Color("fffada")
const NIGHT = Color("251b30")
const MID = Vector2(640,360)

var chapter: int
var backdrop: TextureRect
var field: Texture2D
var detail: Texture2D
var memory: Texture2D
var time := 0.0
var beat := -1
var progress := 0.0

func _init(index: int, background: TextureRect):
	chapter = index
	match chapter:
		-1:
			backdrop = background
			field = background.texture
		0:
			field = load("res://art/attic.png")
			detail = load("res://art/family.png")
			memory = load("res://art/tin.png")
		1:
			field = load("res://art/gate.png")
			memory = load("res://art/cast.png")
		2:
			field = load("res://art/campus.png")
			detail = load("res://art/expressions_00.png")
			memory = load("res://art/cast.png")

func title_frame(t: float, layer: Control):
	if roundi(t * 30) == roundi(time * 30): return
	time = t
	layer.queue_redraw()

func frame(layer: Control, t: float, length: float) -> int:
	if beat >= 0 and roundi(t * 30) == roundi(time * 30): return -1
	for cue in CUES[chapter]:
		if time < cue[0] and t >= cue[0]: Music.cue(cue[1])
	time = t
	progress = t / length
	layer.queue_redraw()
	var next := int(t >= CUTS[chapter][0]) + int(t >= CUTS[chapter][1])
	if next == beat: return -1
	beat = next
	return beat

func paint(c: Control):
	if chapter < 0:
		_title(c)
		return
	match chapter:
		0: _home(c)
		1: _arrival(c)
		2: _school(c)
	# Short cuts to umber keep the text and controls fully readable throughout.
	var edge := time
	for cut in CUTS[chapter]:
		if chapter == 1 and cut == CUTS[1][1]: continue
		if chapter == 2 and cut == CUTS[2][1]: continue
		edge = minf(edge, absf(time-cut))
	if edge < .17: c.draw_rect(Rect2(0,0,1280,550), Color(NIGHT,.76*(1.0-smoothstep(0,.17,edge))))
	c.draw_rect(Rect2(0,548,1280,172), NIGHT)
	c.draw_rect(Rect2(0,548,1280,4), Color("734452"))
	c.draw_rect(Rect2(0,548,roundf(1280*(chapter + progress)/3.0),4), HONEY)
	for i in [1,2]: c.draw_rect(Rect2(roundf(i*1280/3.0),548,4,4),NIGHT)

static func _glow(c: CanvasItem, p: Vector2, size: float, color: Color, alpha: float):
	for i in range(7,0,-1):
		c.draw_circle(p, size * i / 7, Color(color,alpha*.14))

static func _spark(c: CanvasItem, p: Vector2, strength: float):
	if strength <= 0: return
	var r := roundf(strength * 9)
	var hue := Color(WHITE, strength)
	c.draw_rect(Rect2(p-Vector2(r,1),Vector2(2*r,2)),hue)
	c.draw_rect(Rect2(p-Vector2(1,r),Vector2(2,2*r)),hue)
	c.draw_rect(Rect2(p-Vector2(2,2),Vector2(4,4)),hue)

func _clock(c: CanvasItem, center: Vector2, scale: float):
	var angle := floorf(time + 14) * TAU/60.0 - PI/2
	var hand := Vector2.from_angle(angle)
	c.draw_line((center-hand*5*scale).round(),(center+hand*22*scale).round(),Color("ac4339"),maxf(1,1.5*scale))
	c.draw_circle(center.round(), 2.6*scale,Color("4d2736"))

func _sunlight(c: CanvasItem, offset: Vector2, k: float):
	_clock(c, offset + Vector2(836,178)*k, k)
	var sweep := fposmod(time * 148, 1740)
	for x in [241,389,461,599,1105,1164,1227,1432,1508]:
		var shine := maxf(0,1 - absf(x-sweep)/94)
		if shine <= 0: continue
		var p := (offset + Vector2(x,331)*k).round()
		_glow(c,p,50*k,HONEY,.39*shine)
		_spark(c,p,shine)
	for x in [376,1331]:
		_glow(c,offset+Vector2(x,367)*k,56*k,HONEY,.18+.06*sin(time*2+x))

# Occlusion polygons use the gate's native coordinates. Their UVs trace the
# same points on the unmodified background, including the original camera.
func _cover(c: CanvasItem, origin: Vector2, k: float, edge: PackedVector2Array):
	var uv := PackedVector2Array()
	var points := PackedVector2Array()
	for p in edge:
		points.append(origin + p*k)
		uv.append(p / field.get_size())
	c.draw_polygon(points, PackedColorArray([Color.WHITE]), uv, field)

func _title(c: CanvasItem):
	if not field: return
	var k := maxf(1280.0/field.get_width(),720.0/field.get_height()) * backdrop.scale.x
	var origin := MID - field.get_size() * k * .5
	_sunlight(c, origin, k)
	var phase := fposmod(time, 24)
	var direction := 1 if phase < 12 else -1
	var seconds := fposmod(phase,12)
	var visible_actor := false
	for i in (2 if direction < 0 else 1):
		var age := seconds - .86 - i*1.12
		if age < 0 or age > 8.25: continue
		var dist := age * 109
		var x := 390 + dist if direction > 0 else 1280 - dist
		var p := origin + Vector2(x,673 + i*14) * k
		Motion.student(c,p,2.85*k,dist/2.85,1 if direction > 0 else i*2,direction,time)
		visible_actor = true
	if not visible_actor: return
	_cover(c,origin,k,[Vector2(313,493),Vector2(453,493),Vector2(453,696),Vector2(313,696)])
	_cover(c,origin,k,[Vector2(1257,493),Vector2(1370,493),Vector2(1370,696),Vector2(1257,696)])
	_cover(c,origin,k,[Vector2(671,696),Vector2(683,650),Vector2(711,628),Vector2(698,595),Vector2(708,565),Vector2(741,551),Vector2(780,561),Vector2(792,587),Vector2(778,626),Vector2(809,650),Vector2(817,696)])
	_cover(c,origin,k,[Vector2(837,696),Vector2(857,663),Vector2(869,652),Vector2(854,625),Vector2(863,597),Vector2(892,581),Vector2(913,583),Vector2(938,567),Vector2(964,590),Vector2(967,636),Vector2(972,659),Vector2(995,696)])
	_spark(c, (origin+Vector2(951,732)*k).round(),maxf(0.0,sin(time*2.5)*6-5))

func _leaves(c: CanvasItem, n: int, wind: float):
	for i in n:
		var y := fposmod(i * 151.0 + time * (42+i%5*15), 624)-29
		var swirl := time * 1.96 + i * 2.1
		var x := fposmod(193*i + y*wind + sin(swirl)*28, 1350)-34
		Weather.leaf(c,Vector2(x,y).round(), Weather.AMBER[i%4],0,sin(swirl*1.4), i%3==0)

func _dust(c: CanvasItem):
	for i in 36:
		var p := Vector2(fposmod(i*163+time*13+24*sin(time+i),1280),fposmod(i*53-time*(5+i%4*4),550)).round()
		var alpha := .25 + .24*sin(i+time*2)
		c.draw_rect(Rect2(p,Vector2(2+i%3,2+i%3)),Color(WHITE,alpha))

func _home(c: Control):
	if beat == 2:
		_lake(c,time-CUTS[0][1])
		return
	var k := .83
	var origin := Vector2(-91+roundf(25*smoothstep(0,6,time)), -58)
	c.draw_texture_rect(field, Rect2(origin,field.get_size()*k),false,Color("dcafb3"))
	c.draw_rect(Rect2(0,0,1280,550),Color("34173730"))
	for x in [173,314,938,1370]:
		var y := 156 if x == 1370 else 52
		_glow(c, origin+Vector2(x,y)*k,84,HONEY,.3+sin(x+time*3)*.08)
	_glow(c,origin+Vector2(1162,330)*k,128,HONEY,.48)
	if beat == 0:
		Paper.packing(c,detail,time)
	else:
		c.draw_rect(Rect2(0,0,1280,550),Color("31132899"))
		Paper.ticket(c,time-CUTS[0][0])
	_dust(c)

func _lake(c: CanvasItem, age: float):
	var k := .84
	var origin := Vector2(-59,-18 - roundf(46*smoothstep(0,3.9,age)))
	c.draw_texture_rect(memory, Rect2(origin,memory.get_size()*k),false)
	_glow(c,origin+Vector2(429,112)*k,135,HONEY,.27+.04*sin(time*2))
	for i in 55:
		var y := 191 + (i*19) % 127
		var x := 425 + (i*71) % 166 - 83 + 5*sin(i+time*3)
		var pos := (origin+Vector2(x,y)*k).round()
		var light := .38+.38*sin(time*4.2+i*1.69)
		c.draw_rect(Rect2(pos,Vector2(i%14+3,2)), Color(WHITE,light))
	_spark(c,(origin+Vector2(695,263)*k).round(),maxf(0,sin(age*3)*3-2))
	var boat := (origin+Vector2(1295+age*24,314+3*sin(age*4))*k).round()
	Weather.ripple(c,boat+Vector2(-23,2),fposmod(age*.89,1),1.45,WHITE)
	c.draw_set_transform(boat,0,Vector2(2,2))
	c.draw_colored_polygon(PackedVector2Array([Vector2(-15,-6),Vector2(-9,1),Vector2(9,1),Vector2(15,-6),Vector2(0,-2)]),Color("fece90"))
	c.draw_colored_polygon(PackedVector2Array([Vector2(-8,-4),Vector2(1,-13),Vector2(7,-4),Vector2(0,-2)]),WHITE)
	c.draw_line(Vector2(1,-13),Vector2(0,-3),Color("c98e68"))
	c.draw_rect(Rect2(-10,1,19,1),Color("713947"))
	c.draw_set_transform(Vector2.ZERO)
	_dust(c)

func _arrival(c: CanvasItem):
	if beat == 0:
		var offset := Vector2(-432+roundf(18 * smoothstep(0,2.3,time)),0)
		c.draw_texture_rect(field,Rect2(offset,field.get_size()*1.27),false)
		_sunlight(c,offset,1.27)
		_spark(c,offset+Vector2(836,20)*1.27,maxf(0,1-absf(time-.77)*3))
		_leaves(c,13,.36)
		return
	# Frame the entrance between the posts so the parked bus on the far
	# edge of the original landscape is outside this second camera.
	var age: float = time - CUTS[1][0]
	var offset := Vector2(-381+roundf(18*smoothstep(0,4,age)),-211)
	c.draw_texture_rect(field,Rect2(offset,field.get_size()*1.21),false)
	c.draw_rect(Rect2(0,0,1280,550),Color("ffb66120"))
	c.draw_rect(Rect2(0,433,1280,122),Color("484057"))
	c.draw_rect(Rect2(0,427,1280,10),Color("dfaca0"))
	c.draw_rect(Rect2(0,427,1280,3),Color("ffe3ab"))
	c.draw_rect(Rect2(0,437,1280,6),Color("302c43"))
	for j in 6: c.draw_rect(Rect2(j*255-33,525,143,6),Color("c59563"))
	for j in 30: c.draw_rect(Rect2((j*171)%1280,447+(j*59)%94,3+j%7,2),Color("846769"))
	var u := clampf(age/3.48,0,1)
	var road := (u if u < .5 else .75-(1-u)*(1-u))/.75
	var brake := clampf(2*u-1,0,1)
	var travel := road * 280.0
	Motion.bus(c,travel,time,brake,smoothstep(3.52,4.07,age))
	for i in 2:
		var walking := age-4.07-i*1.06
		if walking < 0: continue
		var distance := walking * 133
		var step := smoothstep(0,.56,walking)
		var feet := Vector2(719+distance,451+step*(50+14*i))
		_classmate(c,feet,150+10*i,1 if i==0 else 2,distance,.0)
	_leaves(c,19,.72)

# Walk cycles for close shots use the same hand-finished faces as the schoolyard.
func _classmate(c:CanvasItem, feet:Vector2, height:float, id:int, distance:float, wave:float):
	var cell:=memory.get_size()/5.0
	var src:=Rect2(Vector2(id%5,floori(id/5.0))*cell,cell).grow(-2)
	var phase:=distance*.099
	var lift:=roundf(absf(sin(phase))*5.0+2*sin(time*4.2+id))
	c.draw_set_transform(feet.round(),0,Vector2(1,.16))
	c.draw_circle(Vector2.ZERO,height*.222,Color("43213b55"))
	c.draw_set_transform(feet.round()-Vector2(0,lift),.012*sin(phase))
	var dest:=Rect2(-height*.5,-height,height,height)
	c.draw_texture_rect_region(memory,Rect2(dest.position,dest.size*Vector2(1,.80)),Rect2(src.position,src.size*Vector2(1,.80)))
	for k in 2:
		var shift:=Vector2(k*.5,.8)
		var size:=Vector2(.5,.2)
		var knee:=maxf(0,sin(phase)*(1 if k else -1))
		var shoe:=Rect2(dest.position+dest.size*shift,dest.size*size)
		shoe.size.y-=roundf(height*.049*knee)
		c.draw_texture_rect_region(memory,shoe,Rect2(src.position+src.size*shift,src.size*size))
	if wave>0:
		var elbow:=Vector2(.25,-.34)*height
		var wrist:=elbow+Vector2(.139,-.125).rotated(.36*sin(time*10.8))*height
		var ink:=Color("38152a")
		for pass_id in 2:
			var width:=21 if pass_id==0 else 15
			var sleeve:=ink if pass_id==0 else Color("ce3c36")
			c.draw_line(elbow-Vector2(14,5),elbow,sleeve,width)
			c.draw_line(elbow,wrist,sleeve,width)
			c.draw_circle(elbow,width*.5,sleeve)
		c.draw_line(wrist,wrist+(elbow-wrist)*.2,WHITE,13)
		var palm:=wrist+Vector2(3,-9)
		c.draw_circle(palm,12,ink)
		c.draw_circle(palm,9,Color("ffb77c"))
		for finger in 3:
			var p:=palm+Vector2(finger*6-7,-14+(finger-1)*(finger-1)*2)
			c.draw_rect(Rect2(p,Vector2(4,10)),Color("ffce93"))
	c.draw_set_transform(Vector2.ZERO)

func _school(c: Control):
	if beat > 0:
		Paper.locker(c,detail,time-CUTS[2][0])
		_dust(c)
		return
	var pan := smoothstep(.28,3.6,time)
	var origin := Vector2(roundf(-390+390*pan),-31)
	c.draw_texture(field,origin)
	# An arc into the hoop followed by two shorter bounces.
	var ball := Vector2(1150+335*time,215-425*time+300*time*time)
	if time > 1.24:
		var dt := time-1.24
		ball.x = 1565-dt*144
		if dt < .74: ball.y = 149+360*dt*dt
		elif dt < 1.63: ball.y = 346-440*(dt-.74)*(1.63-dt)
		else: ball.y = 346-290*maxf(0,(dt-1.63)*(2.21-dt))
	if ball.x + origin.x < 1300:
		var center := (origin+ball).round()
		c.draw_rect(Rect2(origin.x+ball.x-12,origin.y+361,25,4),Color("29193572"))
		c.draw_circle(center,12,Color("432439"))
		c.draw_circle(center,10,Color("f58639"))
		for j in 2:
			var axis := Vector2.from_angle(time*8 + PI*.5*j) * 10
			c.draw_line((center-axis).round(),(center+axis).round(),Color("87352e"),2)
	for i in 2:
		var d := time*(118+i*8)
		_classmate(c,origin+Vector2(1084-d+i*138,387+i*22),132+i*8,6 if i==0 else 12,d,0)
	_classmate(c,origin+Vector2(485,520),207,0,0,1)
	var ping:=origin+Vector2(611,329+7*sin(time*5))
	_spark(c,ping,1.3)
	_spark(c,ping+Vector2(21,19),.7)
	_spark(c,origin+Vector2(557,176),maxf(0,1-absf(time-2.86)*2))
	_leaves(c,22,.59)
