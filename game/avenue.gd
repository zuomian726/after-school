extends "res://game/terraces.gd"

const LANES=[3,3,0,3,3,0,3,1,2,2,2,0,0,3,2,2,2,2,0,0,3,1,0,1,1,0,1,1,3,1,1,1,0,3,3]
var wildlife=preload("res://game/wildlife.gd").new()
var atlas:Texture2D
var garden:Texture2D
var brook:Texture2D
var maple:Texture2D
var crossing=false
var shift=Vector2.ZERO

func prepare(w):
	if not Book.inside and not atlas:
		brook=load("res://art/brook.png")
		maple=load("res://art/road_maple.png")
		atlas=load("res://art/avenue.png")
		garden=load("res://art/greenway.png")
	follow(w)

func follow(w):
	if Book.inside:shift=Vector2.ZERO
	else:
		var x=Book.pos.x-SPINE
		var slack=76.0*(1.0-smoothstep(90.0,950.0,absf(x)))
		# The hero is drawn at rounded feet. Quantize the desired screen
		# anchor first, then subtract those exact pixels. Rounding a floating
		# camera offset separately used to make the feet alternate by 1 px.
		var pin_x=SPINE+clampf(x,-slack,slack)
		var y=Book.pos.y
		var pin_y=clampf(y,360.0,562.0)-202*smoothstep(562,1110,y)
		shift=Vector2(pin_x,pin_y).round()-Book.pos.round()
	w.position=shift
	var north=w.get_parent().ui.get_node_or_null("BlockNorth")
	if north:north.position.y=90
	for item in w.passages.signs:
		if is_instance_valid(item.button):
			var p:Vector2=item.base+shift
			item.button.visible=Book.inside or (p.x>=4 and p.x+item.button.size.x<=1277 and p.y>=8 and p.y<=652)
			item.button.position=Vector2(p.x,maxf(p.y,100.0))
			if north and item.button.visible and north.get_rect().grow(5).intersects(item.button.get_rect()):north.position.y=item.button.get_rect().end.y+9

static func lane_id(side:int) -> int:
	return clampi(Book.area+(-1 if side<0 else 0),0,34)

func wrap(w,side:int):
	var app=w.get_parent()
	var delta=edge_delta(side)
	var aim:Vector2=w.target
	var pending:PackedVector2Array=w.route.duplicate()
	var input:Vector2=w.analog
	var companion=-1
	var at=Vector2.ZERO
	for id in w.neighbors:
		if Book.Bonds.walking(id):
			companion=id
			at=w.person_pos(id)-delta
			break
	crossing=true
	Book.area+=side
	if Book.area not in Book.hero.visited:Book.hero.visited.append(Book.area)
	Book.pos-=delta
	var stride=w.moving
	var facing=w.direction
	w.load_area()
	w.moving=stride
	if companion>=0 and w.life.actors.has(companion):
		w.life.actors[companion].pos=at
	w.target=aim-delta if aim.is_finite() else Vector2.INF
	for next in pending:w.route.append(next-delta)
	app.hud()
	w.scenery.before_change(w)
	follow(w)
	w.analog=input
	w.direction=facing
	crossing=false
	Book.save()

func paint(w):
	if Book.inside or not atlas:return
	var tint=w.scenery.Palette.outdoor_modulate(w.scenery.climate)
	var view=Rect2(-shift,Vector2(1280,720))
	for side in [-1,1]:
		var r=Rect2(1280*side,0,1280,720)
		if not view.intersects(r):continue
		var cell=LANES[lane_id(side)]
		var src=w.landscapes.rect(["avenue",cell,2],atlas.get_size())
		# Align the paved verge on all four road types. The detail layer
		# below covers the changes in stone and grass at each junction.
		var verge=[.58,.58,.55,.52][cell]
		w.draw_texture_rect_region(atlas,Rect2(r.position,Vector2(1280,477)),Rect2(src.position,Vector2(src.size.x,src.size.y*verge)),tint,false,true)
		w.draw_texture_rect_region(atlas,Rect2(r.position+Vector2(0,477),Vector2(1280,243)),Rect2(src.position+Vector2(0,src.size.y*verge),Vector2(src.size.x,src.size.y*(1-verge))),tint,false,true)
	# Both ends of the same connector remain visible when the camera crosses.
	for x in [-1280,0,1280,2560]:
		if view.position.y>720 or view.end.y<0 or absf(x+shift.x-640)>1040:continue
		var cell=LANES[lane_id(-1 if x<=0 else 1)]
		w.draw_texture_rect(maple,Rect2(x+33 if absi(x)==1280 else x-398,-38,365,418),false,tint)
		post(w,x+89,354,tint,w.scenery.climate.x)
		var size=garden.get_size()
		# Cross street with a narrow garden path and a raised flower bed.
		w.draw_texture_rect_region(garden,Rect2(x-62,0,124,720),Rect2(size*Vector2(.459,0),size*Vector2(.082,1)),tint,false,true)
		var lamp=Vector2(x,385)
		if view.has_point(lamp):
			w.nameplate(lamp,Book.pick(["河畔小桥","苹果集市","校队小径","枫林溪谷"][cell],["Canal","Market","Track","Falls"][cell]))
	for offset in [-720,1440]:
		if view.end.y<=offset or view.position.y>=offset+720:continue
		for tile in [-1,0,1]:
			var left=1280*tile
			var r=Rect2(left,offset,1280,720)
			if not view.intersects(r):continue
			w.draw_texture_rect(brook,r,false,tint)
			# 水波、浮光按世界时间连续移动，过区块时不重新播放。
			for i in 28:
				var x=left+fposmod(91*i+w.elapsed*6,1240)
				var y=offset+23+(i*53)%144
				if absf(x-left-640)<141:continue
				var glow=.23+.2*sin(w.elapsed*1.7+i)
				w.draw_rect(Rect2(x,y,12+9*sin(w.elapsed+i),2),Color(1,.93,.59,glow)*tint)
	if view.end.y>720:
		for tile in [-1,0,1]:
			var r=Rect2(1280*tile,720,1280,720)
			if view.intersects(r):w.draw_texture_rect(garden,r,false,tint)
		# Dappled leaves drift at different speeds over the garden path.
		for i in 17:
			var f=Vector2(97+fposmod(i*619+w.elapsed*13,1130),1007+fposmod(i*33+w.elapsed*7,160))
			w.draw_rect(Rect2(f,Vector2(6,3)),Color("ffbb62")*tint)
			w.draw_rect(Rect2(f+Vector2(1,-2),Vector2(3,2)),Color("e57b38")*tint)
	wildlife.seams(w,view,tint)
	if view.end.y>640:
		# The global column stays identical while ownership of a block changes.
		for i in range(-7,8):
			var x=i*320+640
			if i%8==0 or absf(x+shift.x-640)>896:continue
			var key=(i+Book.area*8+8)
			var silhouette=Vector2(350+key*19%69,304+key*39%78)
			var shade=[Color("ffc893"),Color("ffd7a1"),Color.WHITE,Color("dcb6ac")][key*7%4]
			var at=Vector2(x-silhouette.x*.5,645+key*23%34)
			if key%3==1:
				# Leave the reading nook and fountain open to the path.
				# A low pair of ornamental maples instead of a second tall canopy.
				w.draw_texture_rect(maple,Rect2(x-168,639,-216,188),false,shade*tint)
				w.draw_texture_rect(maple,Rect2(x-36,664,208,170),false,Color("ffca7d")*tint)
			else:
				if key%2:
					silhouette.x=-silhouette.x
				w.draw_texture_rect(maple,Rect2(at,silhouette),false,shade*tint)
		for x in [556,724]:post(w,x,715,tint,w.scenery.climate.x)
		w.nameplate(Vector2(640,704),Book.pick("林荫道","Greenway"),true)
	wildlife.living(w,view,tint,w.scenery.climate.x)
	w.get_parent().street_life.draw(w)

func post(w,x:int,y:int,tint:Color,night:float):
	var ink=Color("372332")*tint
	var metal=Color("86532f")*tint
	w.draw_set_transform(Vector2(x,y))
	w.draw_rect(Rect2(-6,-167,12,162),ink)
	w.draw_rect(Rect2(-2,-153,3,128),metal)
	for i in 4:
		w.draw_rect(Rect2(-16+i*3,-6-i*7,32-i*6,7),ink)
		w.draw_rect(Rect2(-12+i*3,-6-i*7,23-i*6,2),metal)
	w.draw_rect(Rect2(-19,-183,38,42),ink)
	w.draw_rect(Rect2(-14,-178,28,32),Color("ffdf85").lerp(Color("fff9c1"),night))
	w.draw_rect(Rect2(-2,-180,4,37),ink)
	for n in 6:w.draw_rect(Rect2(-26+n*4,-185-n*4,52-n*8,5),ink)
	w.draw_set_transform(Vector2.ZERO)
	if night>.1:
		for i in 8:w.draw_circle(Vector2(x,y-161),26.0+i*5,Color(1,.65,.21,.046*night))
