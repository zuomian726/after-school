extends RefCounted

const AMBER = [Color("f47b28"),Color("ffd252"),Color("e84a32"),Color("ed9839")]
const BLOSSOM = [Color("ffbecd"),Color("fff2e5"),Color("ffa8b7"),Color("ffd2d5")]
const GREEN = [Color("b4d953"),Color("e5ed82"),Color("63ad50"),Color("ddda6d")]

# Deterministic phases keep the wind continuous at scene edges and avoid
# consuming the game's random stream. Near particles live below the interface.
static func gust(t:float) -> float:
	return sin(t*0.87)*0.57 + sin(t*1.67+0.34)*0.26 + cos(t*0.46)*0.17

static func leaf(w:CanvasItem, p:Vector2, hue:Color, season:int, roll:float, near:bool):
	var flip := 1.0 if roll>=0 else -1.0
	var scale := 2.0 if near else 1.0
	var width := roundf(1.0+absf(roll)*2.0)
	w.draw_set_transform(p,0,Vector2(flip,1)*scale)
	if season == 0:
		w.draw_rect(Rect2(-1,1,1,3),hue.darkened(0.44))
		w.draw_rect(Rect2(-width,0,width*2,2),hue.darkened(0.21))
		w.draw_rect(Rect2(-width-1,-2,width*2+2,2),hue)
		w.draw_rect(Rect2(-1,-4,2,5),hue.lightened(0.19))
		w.draw_rect(Rect2(width,-3,1,2),hue)
		w.draw_rect(Rect2(-width,-3,1,2),hue)
	elif season == 2:
		w.draw_rect(Rect2(-width*0.5,0,width,2),hue.darkened(0.12))
		w.draw_rect(Rect2(0,-1,width,2),hue)
		w.draw_rect(Rect2(0,-2,1,2),hue.lightened(0.44))
	else:
		w.draw_rect(Rect2(-width,0,width*2,2),hue.darkened(0.28))
		w.draw_rect(Rect2(-1,-1,width+2,2),hue)
		w.draw_rect(Rect2(width,-2,2,2),hue.lightened(0.19))
	w.draw_set_transform(Vector2.ZERO)

static func particles(w:CanvasItem, t:float, near:bool, night:float, shift:=Vector2.ZERO):
	# Near rain is drawn by the screen sibling. Distant particles are drawn
	# on World, so offset them back into the viewport as the map slides.
	var origin:Vector2 = Vector2.ZERO if near else -w.position
	var face := Book.pos+shift-Vector2(0,86)
	var season:int = Book.today.season
	var weather:int = Book.today.weather
	var wind := gust(t)
	var seed_x := 101 if near else 43
	if weather in [2,3]:
		var storm := weather == 3
		var count := (30 if storm else 15) if near else (146 if storm else 83)
		var slope := (0.29 if storm else 0.115) + wind*0.048
		for i in count:
			var speed := (820.0 if near else 542.0) + (i%7)*39 + (158 if storm else 0)
			var y := fposmod(i*229.0+t*speed,763.0)-30
			var x := fposmod(seed_x*i*3.0+i*i*17.0-y*slope-t*55,1344.0)-28
			var p := (Vector2(x,y)+origin).round()
			if near and p.distance_squared_to(face) < 8100.0:continue
			var d := (14 if near else 7) + i%5
			w.draw_line(p,p+Vector2(roundf(-d*slope),d),Color(0.79,0.92,1,0.48 if near else 0.31),2.0 if near else 1.0)
		return
	if weather == 5:
		for i in (17 if near else 102):
			var y := fposmod(i*139.0+t*((95 if near else 37)+i%8*6),761.0)-21
			var x := fposmod(i*seed_x*1.59+t*17.0+y*0.16+sin(t*1.4+i)*16.0+wind*22.0,1336.0)-28
			var p := (Vector2(x,y)+origin).round()
			if near and p.distance_squared_to(face)<6400.0:continue
			var size := 3 if near else 1+i%2
			var tint := Color(0.94,0.98,1.0,(0.78 if near else 0.59)+0.14*sin(i+t*2))
			w.draw_rect(Rect2(p,Vector2(size,size)),tint)
			if near and i%3==0:
				w.draw_rect(Rect2(p.x-2,p.y+1,7,1),tint)
				w.draw_rect(Rect2(p.x+1,p.y-2,1,7),tint)
		return
	if season == 1:return
	var count := [17,0,23,7][season] as int
	if near:count = 3 if season != 3 else 1
	var hues:Array = [AMBER,[],BLOSSOM,GREEN][season]
	for i in count:
		var phase := i*2.78+t*(1.12+i%4*0.27)
		var speed := (42 if near else 24) + i%6*5
		var y := fposmod(i*223+t*speed+sin(phase)*7.0,790.0)-35
		var x := fposmod(seed_x*i*3.0+sin(phase*0.67)*24.0+y*0.43+wind*33.0+t*25,1360.0)-41
		var p := (Vector2(x,y)+origin).round()
		if near and p.distance_squared_to(face) < 9900.0:continue
		var hue:Color = hues[i%4].darkened(night*0.39)
		if not near and y > 347.0:
			w.draw_rect(Rect2(p+Vector2(-5,15),Vector2(6,2)),Color(0.12,0.1,0.23,0.16))
		leaf(w,p,hue,season,sin(phase*1.69),near)

# An elliptical ring in stepped pixels, then a pair of tiny impact droplets.
static func ripple(w:CanvasItem, p:Vector2, age:float, size:float, tint:Color):
	var dx := roundf((2.0+age*11.0)*size)
	var dy := roundf(dx*0.28)
	var color := Color(tint,tint.a*(1.0-age))
	for side in [-1,1]:
		w.draw_rect(Rect2(p.x+side*dx-1,p.y-1,2,2),color)
		w.draw_rect(Rect2(p.x-dx*0.57,p.y+side*dy,roundf(dx*1.14),1),color)
		if dx>6.0:
			w.draw_rect(Rect2(p.x+side*roundf(dx*0.79)-1,p.y+dy-1,3,1),color)
			w.draw_rect(Rect2(p.x+side*roundf(dx*0.79)-1,p.y-dy+1,3,1),color)
		if age<0.34:
			w.draw_rect(Rect2(p.x+side*dx,p.y-roundf(sin(age*9.0)*5),2,2),color)
