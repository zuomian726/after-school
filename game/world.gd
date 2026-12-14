extends Node2D

var commute=preload("res://game/commute.gd").new()
var avenue=preload("res://game/avenue.gd").new()
var scenery=preload("res://game/scenery.gd").new()
var outfits=preload("res://game/uniform.gd").new()

const Props=preload("res://game/activity_props.gd")
const Schedule=preload("res://game/schedules.gd")
const Home=preload("res://game/home.gd")
const Sprites=preload("res://game/sprites.gd")
const School=preload("res://game/school.gd")
var hovered=-1
var seats=[]
var display_icons={}
var companion=preload("res://game/pet.gd").new()
var life=preload("res://game/life.gd").new()
var draw_order=[]
var family_art:Texture2D
var kin_turn=preload("res://game/kin_turn.gd").new()
signal invited(index:int)
var family_frames={}
const FAMILY_POSITIONS=[Vector2(703,471),Vector2(253,456),Vector2(522,537)]
signal relative(index:int)
signal petted
const ROOMS=preload("res://game/landscapes.gd").ROOMS
var landscapes=preload("res://game/landscapes.gd").new()
var passages=preload("res://game/passages.gd").new()
const PROPS=[
 [["储物柜","Locker"],["公告栏","Notice board"],["窗边","Window"]],
 [["床铺","Bed"],["书桌","Desk"],["照片墙","Photo wall"]],
 [["书架","Bookshelf"],["借阅台","Loans"],["旧报纸","Newspaper"]],
 [["面包柜","Pastries"],["收银台","Till"],["烤箱","Oven"]],
 [["篮球架","Hoop"],["器材室","Gear room"],["长椅","Bench"]],
 [["替补席","Dugout"],["球门","Goal"],["球包","Kit"]],
 [["木箱","Chest"],["小船","Boat"],["水面","Water"]],
 [["林间小径","Trail"],["野餐桌","Picnic table"],["路标","Sign"]],
 [["望远镜","Telescope"],["星图","Chart"],["窗台","Sill"]],
 [["书架","Books"],["旧扶手椅","Armchair"],["壁炉","Fire"]],
 [["点餐机","Order"],["厨房","Kitchen"],["吧台","Counter"]],
 [["红幕","Curtain"],["放映机","Projector"],["旧票箱","Tickets"]],
 [["街机","Arcade"],["双人机","Co-op"],["换币机","Tokens"]],
 [["黑胶唱片","Records"],["吉他","Guitar"],["耳机","Headphones"]],
 [["长椅","Bench"],["花坛","Flowers"],["凉亭","Gazebo"]],
 [["小狗","Dog"],["小猫","Cat"],["食盆","Bowl"]]
]
var busy=false
var active=false
var elapsed=0.0
var last_step=0.0
var target=Vector2.INF
var route=PackedVector2Array()
var paths=preload("res://game/footpaths.gd").new()
# The HUD owns the toggle. Keep it across doors and seamless map wraps,
# independently of the momentary Shift key and the outer stick ring.
const WALK_SPEED := 242.0
const RUN_SPEED := 374.0
var run_lock:bool = false
var running:bool = false
var _stick_run := false
var analog=Vector2.ZERO:
	set(value):
		analog=value.limit_length(1.0)
		if not avenue.crossing or analog!=Vector2.ZERO:
			_stick_run=analog.length()>(.73 if _stick_run else .82)
var direction=0
var moving=false
var gait=preload("res://game/gait.gd").new()
var walk_art=preload("res://game/walk_art.gd").new()
var side_gesture=preload("res://game/side_gesture.gd").new()
var directions=preload("res://game/directional.gd").new()
var schedule=Schedule.new()
var neighbors:Array=[]
var backdrop:Texture2D
var source:Rect2
var character_view:SubViewport
var painter
var cast:Texture2D
var students:Texture2D
var townsfolk:Texture2D
var room=0
var section_id=-1
var sheet_id=""
var step_timer=0.0
var objects=[]
var font:Font
var avatar:Texture2D
var hero_frames=[]
var avatar_key=""
var nearest=-1
signal edge(index:int)
signal used(index:int)
signal talked(index:int)

func _ready():
	font=Book.body_font()

func load_area():
	moving=false
	if not avenue.crossing:
		running=false
		gait.reset()
		commute.guided=false
	commute.speaker=-1
	commute.until=0.0
	schedule.moment=-1
	route.clear()
	if Book.hero.classroom>=0 or (Book.area==17 and not Book.inside):
		paths.prepare(1 if Book.hero.classroom>=0 else 0,self)
	life.clear()
	hovered=-1
	display_icons.clear()
	target=Vector2.INF
	analog=Vector2.ZERO
	var area=Book.area
	room=ROOMS[area]
	var sheet="campus"
	if Home.at_home():
		sheet="kitchen" if Book.hero.house.floor else "attic"
		companion.reset()
		family_frames.clear()
		for item in Book.hero.house.displays:display_icons[item]=Home.icon(item)
	elif Book.hero.classroom>=0:
		sheet="classroom"
		seats=School.roster(Book.hero.classroom)
	elif Book.inside:
		sheet="rooms"
	elif area!=17:
		sheet="streets" if area in Book.db.streets else "places"
	sheet_id=sheet
	landscapes.prepare(self)
	if not Book.inside or Home.at_home():Book.pos=restrict(Book.pos)
	avenue.prepare(self)
	objects.clear()
	if Book.inside:
		var marks=[
			[[259,231],[1171,225],[612,181]],[[300,382],[1030,343],[874,167]],[[237,200],[1110,320],[622,260]],[[321,272],[655,230],[1128,202]],
			[[176,192],[1138,248],[712,289]],[[636,215],[1134,244],[128,239]],[[234,258],[990,305],[754,178]],[[639,214],[1043,258],[180,223]],
			[[395,226],[1088,297],[730,164]],[[226,212],[1081,378],[643,273]],[[281,268],[942,166],[641,300]],[[643,253],[1096,265],[132,297]],
			[[175,253],[1080,196],[688,212]],[[132,193],[1068,213],[539,172]],[[164,302],[927,270],[640,178]],[[847,511],[939,364],[189,621]]]
		for index in 3:objects.append(Vector2(marks[room][index][0],marks[room][index][1]))
		if area==17:objects[0]=get_parent().decor.DOOR.get_center()
	else:objects=[passages.outside(area)]
	if Home.at_home():
		objects.clear()
		for spot in Home.spots():objects.append(Home.MARKS[spot])
	elif Book.hero.classroom>=0:
		objects=[Vector2(660,170),Vector2(964,193),Vector2(363,211)]
	if Home.at_home() and Book.hero.house.floor:make_family()
	if not cast:
		students=load("res://art/peers.png")
		townsfolk=load("res://art/locals.png")
		cast=load("res://art/cast.png")
	outfits.update(self,cast,directions)
	section_id=-1
	update_people()
	life.update(self,0.0)
	var track=2 if area in Book.db.venues else 3 if area in [12,13,20,34] else 4 if area in [25,26,30,32,33] else 5 if Book.hero.time>=1110 or area in [15,22,23] else 1
	Music.scene(6 if Home.at_home() and Book.hero.house.vinyl else 7 if Book.hero.classroom>=0 else track)
	queue_redraw()

func update_people():
	var id=floori(Book.hero.time*4)
	if id==section_id:return
	section_id=id
	neighbors=schedule.visible_people(Book.area)
	if Home.at_home() and Book.hero.house.floor==1:neighbors=neighbors.filter(func(index):return Book.Bonds.walking(index))

func person_pos(index:int) -> Vector2:
	if life.actors.has(index):return life.location(index)
	if index>=85:return FAMILY_POSITIONS[index-85]
	return anchor_point(index)

func actor_height(point:Vector2) -> float:
	if Home.at_home():return 162.0+clampf((point.y-322)/306.0,0,1)*22
	if Book.hero.classroom>=0:return 114+clampf((point.y-400)/236.0,0,1)*12
	if Book.inside:
		var height=[178,211,166,177,116,111,129,124,164,190,168,137,154,163,130,154][room]
		return height+clampf((point.y-436)/190.0,0,1)*15
	var scale=120+clampf((point.y-353)/298.0,0,1)*12
	if Book.area==17:
		var distance=maxf(absf(point.x-640.0),point.y-180.0)
		scale=lerpf(108+clampf((point.y-325)/300.0,0,1)*12,scale,smoothstep(630,936,distance))
	return scale

func anchor_point(index:int) -> Vector2:
	if Home.at_home():return Vector2(846,554)
	if Book.hero.classroom>=0:
		var seat=desk_point(seats.find(index))-Vector2(0,9)
		if schedule.current[index].task==12:
			var walk=clampf((schedule.current[index].when-Book.hero.time)/9.0,0,1)
			seat.x+=walk*109
		return seat
	if Book.inside:
		# Tie an indoor workstation to the person's appointment, not to
		# their transient place in the list of people visible on screen.
		var peer=life.Attention.partner(schedule,index)
		var key=mini(peer,index) if peer>=0 else index
		var slot=posmod(key*17+Book.hero.day*7+Book.area*11,23)
		var point=Vector2(158+(slot*137)%905,426+(slot*79)%184)
		if peer>=0:
			point.x=clampf(point.x,215,1055)+(78 if index>peer else -78)
		return restrict(point)
	if Book.area==17 and Book.hero.day==0 and index<5 and schedule.current[index].task==5 and Book.hero.time<490:
		return [Vector2(706,409),Vector2(935,342),Vector2(431,405),Vector2(621,590),Vector2(292,377)][index]
	return schedule.visual_point(index)

func interaction() -> int:
	var closest=maxf(112,actor_height(Book.pos)*.92)
	var result=-1
	for index in neighbors:
		var dist=Book.pos.distance_to(person_pos(index))
		if dist<closest:
			closest=dist
			result=index
	return result

func make_family():
	family_art=preload("res://game/kin_faces.gd").family_texture(self)
	kin_turn.setup(self,directions.sheet(85,2),directions.sheet(85,1))
	for index in 3:
		family_frames[index]=Book.atlas(family_art,index,0,3,1,3)

func relatives() -> Array:
	if not Home.at_home() or not Book.hero.house.floor:return []
	var now=Book.hero.time
	var at_table=[]
	if now>=1320:return []
	if Book.hero.day%7>=5 or now<475 or now>=1050:at_table.append(0)
	if now<455 or now>=930 or Book.hero.day%7==6:at_table.append(1)
	if now<1215 and (not Book.today.school or now<480 or now>=940):at_table.append(2)
	return at_table

func relative_at(point:Vector2) -> int:
	for index in relatives():
		if point.distance_to(person_pos(index+85))<110:return index
	return -1

func point_to(point:Vector2):
	if not active:return
	get_parent().wayfinder.cancel()
	if not Book.inside and commute.speaker>=0 and commute.bubble.has_point(point):
		talked.emit(commute.speaker)
		commute.speaker=-1
		return
	if life.caller>=0 and life.bubble.has_point(point):
		invited.emit(life.caller)
		return
	if Home.at_home():
		var item=Home.hover(point)
		if item>=0 and point.distance_to(Home.MARKS[item])<28:
			used.emit(item)
			return
		if point.distance_to(companion.point-Vector2(0,38))<46:
			petted.emit()
			return
		for index in relatives():
			var foot=person_pos(85+index)
			var height=actor_height(foot)*[1.1,1.04,.77][index]
			if Rect2(foot-Vector2(55,height),Vector2(110,height+6)).has_point(point):
				if life.caller==index+85:invited.emit(index+85)
				else:relative.emit(index)
				return
		if item>=0:
			used.emit(item)
			return
	if passages.tap(get_parent(),point):return
	if get_parent().street_life.tap(point):return
	for index in 0 if Home.at_home() or not Book.inside else objects.size():
		if not _prop_hit(index,point):continue
		if _locker_prop(index):get_parent().decor.open_locker()
		else:used.emit(index)
		return
	for offset in neighbors.size():
		var index=neighbors[neighbors.size()-1-offset]
		var foot=person_pos(index)
		var tall=actor_height(foot)
		if Rect2(foot-Vector2(tall*.31,tall),Vector2(tall*.62,tall+7)).has_point(point):
			if life.caller==index or Book.hero.calls.has(str(index)):invited.emit(index)
			else:talked.emit(index)
			return
	var project=get_parent().together.art.tap(point)
	if project>=0:
		get_parent().together.site(project)
		return
	if get_parent().decor.tap(self,point) or get_parent().places.tap(self,point):return
	route.clear()
	if not Book.inside:
		walk_outside(point)
	elif Book.hero.classroom>=0 or Home.at_home():
		paths.prepare(2+int(Book.hero.house.floor) if Home.at_home() else 1,self)
		route=paths.route(Book.pos,point)
		follow_route()
	else:target=restrict(point)

# 方向牌与地图共用步行动线。手动移动可以随时中止。
func walk_to_block(other:int):
	var side=other-Book.area
	if Book.inside or absi(side) not in [1,7]:return
	if not avenue.edge_open(side):
		edge.emit(other)
		return
	var north=side==-7
	var gate=Vector2(0 if Book.pos.x<640 else 1280,-299)
	var out=gate if north else Vector2(640,1764)
	var enter=Vector2(640,1764) if north else gate
	if absi(side)==1:
		var y=clampf(Book.pos.y,540,620)
		if Book.pos.y>771:y=1110
		elif Book.pos.y<0:y=-286
		out=Vector2(1910 if side>0 else -630,y)
		enter=Vector2(-630 if side>0 else 1910,y)
	# 在街道另一侧留一小段足够越界的路，然后继续往地标走。
	walk_outside(out)
	var delta=avenue.edge_delta(side)
	if absi(side)==7:
		route.append(Vector2(640,-300)+delta if side>0 else Vector2(gate.x,1764)+delta)
	route.append(enter+delta)
	var finish=Vector2(640,555 if absi(side)==7 else enter.y)
	var start=enter
	for point in avenue.walk_path(enter,finish,passages.street_top(other)):
		if other==17 and minf(start.y,point.y)>=275 and maxf(start.y,point.y)<=657:
			paths.prepare(0,self)
			for corner in paths.route(start,point):route.append(corner+delta)
		else:route.append(point+delta)
		start=point

func walk_outside(point:Vector2):
	commute.cancel(self)
	get_parent().street_life.intent=-1
	route.clear()
	var origin=Book.pos
	for dest in avenue.walk_path(origin,point,passages.street_top(Book.area)):
		if Book.area==17 and minf(origin.y,dest.y)>=275 and maxf(origin.y,dest.y)<=657:
			paths.prepare(0,self)
			route.append_array(paths.route(origin,dest))
		else:route.append(dest)
		origin=dest
	follow_route()

func follow_route():
	target=route[0] if route else Vector2.INF
	if route:route.remove_at(0)

func restrict(point:Vector2) -> Vector2:
	if Home.at_home():
		paths.prepare(2+int(Book.hero.house.floor),self)
		return paths.nearest(point)
	if Book.hero.classroom>=0:
		paths.prepare(1,self)
		return paths.nearest(point)
	if Book.inside:
		var top=400 if room in [4,5,7,12,14,15,0] else 469
		return point.clamp(Vector2(110,top),Vector2(1165,659))
	var bounded=avenue.clamp_street(point,passages.street_top(Book.area))
	if Book.area==17 and bounded.y>=275 and bounded.y<=657:
		paths.prepare(0,self)
		return paths.nearest(bounded)
	return bounded

func _exit_tree():
	landscapes.finish()

func _foot_speed(shift_pressed:bool) -> float:
	if run_lock or shift_pressed or _stick_run:return RUN_SPEED
	var amount:float=analog.length()
	if amount<=.10:return WALK_SPEED
	return lerpf(74.0,WALK_SPEED,minf(1.0,amount/.82))

func _notification(what:int):
	if what==NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		analog=Vector2.ZERO

func _process(delta):
	landscapes.poll()
	if not active:return
	elapsed+=delta
	if Home.at_home():
		hovered=Home.hover(get_local_mouse_position())
		companion.update(delta)
	update_people()
	life.update(self,delta)
	var vector=Vector2(int(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT))-int(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)),int(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))-int(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)))+analog
	if vector.length_squared()>0.01:
		get_parent().wayfinder.cancel()
		commute.cancel(self)
		get_parent().street_life.intent=-1
		route.clear()
		target=Vector2.INF
	var speed:float=get_parent().town.speed()
	var ride=speed>0
	if not ride:speed=_foot_speed(Input.is_key_pressed(KEY_SHIFT))
	var sprint=not ride and speed==RUN_SPEED
	if Home.at_home():speed*=1.18
	var next=Book.pos
	if target!=Vector2.INF:
		next=Book.pos.move_toward(target,delta*speed)
		if next==target:follow_route()
	elif vector.length_squared()>0.01:next+=vector.normalized()*delta*speed
	var origin=Book.pos
	var intent=next-origin
	if not intent.is_zero_approx():
		if Home.at_home():
			paths.prepare(2+int(Book.hero.house.floor),self)
			Book.pos=paths.slide(origin,next)
		elif Book.hero.classroom>=0:Book.pos=paths.slide(origin,next)
		elif Book.inside:Book.pos=restrict(next)
		else:
			next=avenue.outdoors(origin,next,passages.street_top(Book.area))
			if Book.area==17 and minf(origin.y,next.y)>=275 and maxf(origin.y,next.y)<=657:
				paths.prepare(0,self)
				Book.pos=paths.slide(origin,next)
			else:Book.pos=next
		if origin.is_equal_approx(Book.pos) and target!=Vector2.INF:
			route.clear()
			target=Vector2.INF
	var delta_pos:Vector2=Book.pos-origin
	moving=not delta_pos.is_zero_approx()
	running=sprint and moving
	if ride:
		gait.reset()
		if moving:direction=(2 if delta_pos.x>0 else 3) if absf(delta_pos.x)>absf(delta_pos.y) else (0 if delta_pos.y>0 else 1)
	else:
		var contact=gait.advance(delta_pos,delta,actor_height(Book.pos),sprint)
		direction=gait.direction(direction)
		if contact and elapsed-last_step>.125:
			last_step=elapsed
			Music.fx(2)
	if not Book.inside and not busy:
		var to=exit_at(Book.pos,intent)
		if to>=0:
			var side=to-Book.area
			if avenue.edge_open(side):avenue.wrap(self,side)
			else:
				Book.pos-=avenue.edge_delta(side).normalized()*27
				route.clear()
				target=Vector2.INF
				edge.emit(to)
				return
		avenue.follow(self)
		get_parent().wayfinder.follow()
		commute.tick(self)
		if not target.is_finite():
			get_parent().street_life.arrived()
			commute.next(self)
	nearest=interaction()
	queue_redraw()

func exit_at(at:Vector2,diff:Vector2) -> int:
	if diff.y<0 and at.y<=avenue.TOP and Book.area>=7:return Book.area-7
	if diff.y>0 and at.y>=avenue.BOTTOM and Book.area<28:return Book.area+7
	if diff.x<0 and at.x<=avenue.LEFT and Book.area%7>0:return Book.area-1
	if diff.x>0 and at.x>=avenue.RIGHT and Book.area%7<6:return Book.area+1
	return -1

func nameplate(point:Vector2,text:String,highlight=false):
	var size=18
	var length=font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	var line=point-Vector2(length*.5,0)
	draw_string_outline(font,line,text,HORIZONTAL_ALIGNMENT_LEFT,-1,size,5,Color("381c31"))
	draw_string(font,line,text,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color("ffe584") if highlight else Color("fff8da"))

func hero_texture(frame:int,face:int) -> Texture2D:
	if not character_view:
		character_view=SubViewport.new()
		character_view.size=Vector2i(720,1024)
		character_view.transparent_bg=true
		character_view.disable_3d=true
		character_view.canvas_item_default_texture_filter=Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
		add_child(character_view)
		painter=preload("res://game/avatar.gd").new()
		character_view.add_child(painter)
		painter.setup()
		avatar=character_view.get_texture()
		for slot in 16:hero_frames.append(Book.atlas(avatar,slot%4,floori(slot/4.0),4,4))
	var key=str([Book.hero.look,Book.hero.gender,Book.hero.house.pin,Book.hero.house.outfit,Book.hero.town.wear])
	if avatar_key!=key:
		avatar_key=key
		painter.change()
		character_view.render_target_update_mode=SubViewport.UPDATE_ONCE
	return hero_frames[face*4+frame]

const EYES=[
 [155,90],[143,88],[144,90],[114,90],[115,83],[153,79],[154,87],[137,84],[115,83],[102,80],
 [152,76],[136,72],[132,76],[105,81],[110,79],[155,75],[142,75],[126,78],[121,77],[103,76],
 [151,71],[142,73],[127,70],[119,74],[103,69]
]
const FACE_COLORS=["ffc395","b66a45","ffcba4","ffccab","ffbe98","f5b785","b87352","f4b786","d08a57","ffc197","c67951","ffca9d","f6bb93","af644c","ecad8d","f3ae8d","f8c59b","f3bc92","f9bc99","f3b085","b66448","f9bc9f","f2b282","ffbd93","ffc19a"]

# Match the tap targets without changing interaction or pathfinding. Wall props
# can be well above the walkable floor, so measure from their approach point.
func _locker_prop(index:int) -> bool:
	return index==0 and Book.inside and Book.area==17 and Book.hero.classroom<0

func _prop_hit(index:int,point:Vector2) -> bool:
	if _locker_prop(index):
		var decor=get_parent().decor
		if decor.DOOR.has_point(point):return true
		return Book.hero.guide==0 and not Book.hero.guideHidden and point.distance_to(decor.MARK)<=20
	return point.distance_to(objects[index])<69

func _prop_focus(cursor:Vector2) -> int:
	if not Book.inside or Home.at_home():return -1
	var selected=-1
	var distance=139.0
	for index in objects.size():
		var center:Vector2=objects[index]
		if _prop_hit(index,cursor):return index
		var approach=restrict(center) if Book.hero.classroom<0 else center+Vector2(0,96)
		var gap=Book.pos.distance_to(approach)
		if gap<distance:
			distance=gap
			selected=index
	return selected

func _name_focus(cursor:Vector2) -> int:
	if life.caller>=0 or (not Book.inside and commute.speaker>=0 and elapsed<commute.until):return -1
	for offset in draw_order.size():
		var index=draw_order[-1-offset][1]
		if index<0 or index>=100:continue
		var foot=person_pos(index)
		var tall=size_for(index,foot)
		var half=55.0 if index>=85 else actor_height(foot)*.31
		if Rect2(foot-Vector2(half,tall),Vector2(half*2,tall+7)).has_point(cursor):return index
	if Home.at_home():
		var kin=relative_at(Book.pos)
		if kin>=0:return kin+85
	return nearest

func _draw():
	if not backdrop:return
	scenery.draw(self)
	avenue.paint(self)
	get_parent().places.draw(self)
	get_parent().together.art.draw(self)
	get_parent().decor.draw(self)
	if Home.at_home():
		draw_house()
		get_parent().street_life.draw_box(self)
	passages.paint(self)
	get_parent().wayfinder.draw()
	draw_order.clear()
	for index in neighbors:
		if life.actors.has(index):draw_order.append([person_pos(index).y,index])
	if Home.at_home():
		for index in relatives():
			if life.actors.has(index+85):draw_order.append([person_pos(index+85).y,index+85])
		draw_order.append([companion.point.y,-2])
	if Book.hero.classroom>=0:
		for seat in 12:draw_order.append([desk_point(seat).y,100+seat])
	if not Book.inside and Book.area in [17,23,24]:
		draw_order.append([348 if Book.area==24 else 470 if Book.area==23 else 426,-3])
	draw_order.append([Book.pos.y,-1])
	# Characters on the same screen row must keep the same overlap order.
	draw_order.sort_custom(func(first,second):
		var a=roundi(first[0])
		var b=roundi(second[0])
		return first[1]<second[1] if a==b else a<b)
	var cursor=get_local_mouse_position() if active and not get_viewport().gui_get_hovered_control() and not DisplayServer.is_touchscreen_available() else Vector2.INF
	var prop=_prop_focus(cursor)
	var named=_name_focus(cursor)
	if prop>=0 and _prop_hit(prop,cursor):named=-1
	elif named>=0 or life.caller>=0:prop=-1
	for record in draw_order:
		var index=record[1]
		if index==-1:draw_player()
		elif index==-3:
			var transit=get_parent().town.transit
			transit.Coach.draw_stop(self,transit.MORNING,transit.EVENING)
		elif index==-2:companion.draw(self)
		elif index>=100:draw_desk(index-100)
		else:draw_actor(index,index==named)
	for index in 0 if Home.at_home() or not Book.inside else objects.size():
		var locker=_locker_prop(index) and Book.hero.guide==0 and not Book.hero.guideHidden
		if index!=prop and not locker:continue
		var center=objects[index]
		var label=Book.word(PROPS[room][index])
		if Book.hero.classroom>=0:label=Book.pick(["黑板","班级日程","课本"][index],["Board","Agenda","Books"][index])
		var point=center+Vector2(0,sin(elapsed*2+index)*3)
		if _locker_prop(index):
			point=get_parent().decor.MARK
			label=Book.pick("17 号柜","Locker 17")
		if locker:
			draw_circle(point,17,Color("6a2234de"))
			draw_circle(point,16,Color("ffe1a3"),false,2)
			nameplate(point+Vector2(0,6),"!",true)
		else:sparkle(point,.88)
		nameplate(point+Vector2(0,38 if locker else 32),label,true)
	get_parent().dispute.draw(self)
	if life.caller<0 or commute.speaker<0 or commute.guided:commute.draw(self)
	if life.caller>=0 and life.actors.has(life.caller):
		var actor_pos=person_pos(life.caller)
		life.draw_sign(self,life.caller,actor_pos,size_for(life.caller,actor_pos))

func draw_player():
	if get_parent().town.draw_ride(self):return
	var point=Book.pos.round()
	var tall=roundf(actor_height(point)*1.045)
	draw_shadow(point,Vector2(tall*.225,tall*.052),Color("38132b63"))
	if Book.hero.board and not Book.inside:
		draw_rect(Rect2(point-Vector2(41,4),Vector2(82,7)),Color("8f3533"))
		for side in [-1,1]:draw_circle(point+Vector2(side*29,4),5,Color("382338"))
	walk_art.player(self,self,point,tall,direction,gait,elapsed)
	nameplate(point-Vector2(0,tall+12),"▼",true)

func size_for(index:int,point:Vector2) -> float:
	if index>=85:return roundf(actor_height(point)*[1.09,1.035,.77][index-85])
	return roundf(actor_height(point)*(.87+.012*(index%5)))

func draw_actor(index:int,named:bool=false):
	var actor=life.actors[index]
	var point=actor.pos.round()
	var base_height=size_for(index,point)
	var tall=base_height*walk_art.Appearance.height(index)
	var family=index>=85
	var walked=actor.walk or actor.gait.weight>0
	var beat=elapsed*2.35+index
	var lift=roundf(sin(beat)*.009*tall)
	if not walked and actor.act==9:lift+=roundf(maxf(0,sin(beat*.6))*.045*tall)
	draw_shadow(point,Vector2(tall*.215*walk_art.Appearance.width(index),tall*.048),Color("38132b56"))
	var sheet:Texture2D
	var tile:Rect2
	var span=base_height
	if family:
		sheet=family_art
		span=base_height*([.50,.50,.67][index-85])
		tile=family_frames[index-85].region
		if index==87:tile=Rect2(1027,258,506,762)
	elif index<25:
		sheet=outfits.atlas(cast)
		var cell=cast.get_size()/5
		tile=Rect2(Vector2(index%5,floori(index/5.0))*cell,cell).grow(-2)
	else:
		sheet=students if Sprites.student(index) else townsfolk
		tile=Sprites.region(index)
		span=roundf(base_height*tile.size.x/tile.size.y)
	var facing:int=actor.gait.facing
	var anchor:Vector2
	if facing!=0:
		var pose=directions.get_pose(index,facing)
		var atlas:Texture2D
		if index<25:atlas=outfits.turned(facing==1)
		elif family:atlas=kin_turn.atlas(facing==1)
		else:atlas=directions.sheet(index,facing)
		# 先画远侧手与道具，头发、衣袖和背包按方向图集的透明轮廓遮挡它们。
		if not walked:side_gesture.draw(self,index,actor,point,tall,lift,pose)
		anchor=walk_art.turned(self,index,atlas,pose,point,base_height,actor.gait,lift)
	else:
		anchor=walk_art.person(self,index,sheet,tile,point,span,base_height,actor,lift)
		if not family and (actor.blink or actor.sign):
			var original=Vector2(EYES[index][0]-125,EYES[index][1]-250)/250.0 if index<25 else Sprites.eye(index)
			var scale=walk_art.face_scale
			draw_set_transform(walk_art.face_origin-original*scale*235.0,0,scale)
			draw_expression(index,actor,235.0)
	draw_set_transform(Vector2.ZERO)
	if index<25:outfits.detail(self,index,anchor,tall,actor.face,schedule.current[index].task,facing)
	var feet=Vector2(point.x,anchor.y)
	if facing==0 and not walked:
		if not Props.draw(self,index,feet,tall,actor) and (not family or actor.act in [2,8]):
			draw_gesture(index,feet,tall,actor)
	if named and life.caller!=index and not actor.sign:
		var label=Book.pick(["爸爸","妈妈","妹妹"][index-85],["Dad","Mom","Sister"][index-85]) if family else Book.person(index)
		var tag=point-Vector2(0,tall+7)
		if _label_clear(tag,index,tall):nameplate(tag,label,nearest==index)
	if life.caller<0 and (Book.inside or commute.speaker<0):life.draw_sign(self,index,point,tall)

func _label_clear(tag:Vector2,index:int,tall:float) -> bool:
	var screen=tag+position
	if screen.x<41 or screen.x>1239 or screen.y<110:return false
	for sign in passages.signs:
		if is_instance_valid(sign.button) and sign.button.visible and sign.button.get_rect().grow_individual(65,8,65,24).has_point(screen):return false
	for other in draw_order:
		var id=other[1]
		if id==index or id>=100 or id==-2:continue
		var foot=Book.pos if id==-1 else person_pos(id)
		if absf(tag.x-foot.x)>.38*tall+35:continue
		if foot.y>tag.y-22 and foot.y<tag.y+tall+4:return false
	return true

func draw_expression(index:int,actor:Dictionary,tall:float):
	if not actor.blink and not actor.sign:return
	var anchor=Vector2(EYES[index][0]-125,EYES[index][1]-250)*tall/250.0 if index<25 else Sprites.eye(index)*tall
	for side in [-1,1]:
		var eye=anchor+Vector2(side*.077*tall,0)
		if actor.blink or actor.mood==8 and actor.sign:
			draw_rect(Rect2(eye-Vector2(.043,.038)*tall,Vector2(.086,.072)*tall),Color(FACE_COLORS[index]) if index<25 else Sprites.tone(index))
			draw_line(eye+Vector2(-.032,.006)*tall,eye+Vector2(.032,.006)*tall,Color("482030"),maxf(1,tall*.014))
		if actor.mood in [1,4,10,11] and actor.sign:
			draw_circle(eye+Vector2(side*.03,.048)*tall,.035*tall,Color("ff687574"))
		if actor.mood in [2,6] and actor.sign and side==1:
			draw_circle(eye+Vector2(.03,.058+.026*sin(elapsed*4))*tall,.019*tall,Color("91ddf7"))

func draw_gesture(index:int,feet:Vector2,tall:float,actor:Dictionary):
	var center=feet-Vector2(0,tall*.344)
	var act=actor.act
	var phase=sin(elapsed*5+index)
	var ink=Color("49283b")
	var size=tall/130.0
	if act in [0,1,7] and (actor.beat<3.4 or Book.hero.classroom>=0):
		draw_set_transform(center.round(),0,Vector2.ONE*size)
		draw_rect(Rect2(-18,-8,36,24),ink)
		draw_rect(Rect2(-16,-6,32,18),Color("ffefd0"))
		draw_rect(Rect2(-1,-6,2,19),Color("bd856b"))
		for offset in 3:draw_rect(Rect2(-13,-3+offset*5,10,2),Color("bca188"))
		draw_line(Vector2(8+phase*5,4),Vector2(17+phase*5,-12),Color("a15636"),3)
		draw_set_transform(Vector2.ZERO)
	elif act==4:
		var ball=feet+Vector2(tall*.29,-tall*(.11+absf(sin(elapsed*6))*.32))
		draw_circle(ball,tall*.094,ink)
		draw_circle(ball,tall*.08,Color("e48234"))
		draw_line(ball-Vector2(tall*.08,0),ball+Vector2(tall*.08,0),ink,2)
		draw_line(ball-Vector2(0,tall*.08),ball+Vector2(0,tall*.08),ink,2)
	elif act in [6,11] and actor.beat<2.6 and index!=85:
		var snack=center+Vector2(tall*.09,-tall*.15*absf(phase))
		draw_circle(snack,tall*.062,ink)
		draw_circle(snack,tall*.051,Color("f3a853") if act==11 else Color("f9e9b9"))
	elif act in [2,8] and (actor.beat<1.5 or life.caller==index):
		# Small manga-style motion accents follow the head, keeping hands on the sprite.
		var side=actor.face
		var base=feet+Vector2(side*(.24 if index<85 else .18),-.76)*tall
		for offset in 3:
			var ray=Vector2(side,-.7+offset*.59).normalized()
			var start=base+ray*tall*.044
			var tip=base+ray*tall*(.084+.023*sin(elapsed*8-offset))
			draw_line(start,tip,ink,4)
			draw_line(start,tip,Color("ffd982"),2)

func desk_point(seat:int) -> Vector2:
	return Vector2(254+seat%4*253,405+floori(seat/4.0)*101)

func draw_desk(seat:int):
	var point=desk_point(seat)
	draw_shadow(point+Vector2(1,24),Vector2(67,9),Color("411b2d44"))
	for side in [-1,1]:
		draw_rect(Rect2(point+Vector2(side*47,0),Vector2(6,26)),Color("563444"))
	draw_rect(Rect2(point-Vector2(59,24),Vector2(118,41)),Color("512834"))
	draw_rect(Rect2(point-Vector2(56,21),Vector2(112,34)),Color("ae5d42"))
	draw_rect(Rect2(point-Vector2(56,21),Vector2(112,25)),Color("f3b667"))
	draw_rect(Rect2(point-Vector2(53,20),Vector2(106,3)),Color("ffdb86"))
	draw_rect(Rect2(point-Vector2(22,18),Vector2(39,20)),Color("ffedc1"))
	draw_rect(Rect2(point-Vector2(3,18),Vector2(2,20)),Color("bf7955"))
	draw_rect(Rect2(point+Vector2(23,-8),Vector2(21,4)),Color("336765"))

func sparkle(point:Vector2,value:float):
	var length=roundf(10*value)
	var hue=Color(1,.95,.62,value)
	draw_circle(point,12*value,Color(1,.65,.18,.25*value))
	draw_rect(Rect2(point-Vector2(1,length),Vector2(3,2*length+1)),hue)
	draw_rect(Rect2(point-Vector2(length,1),Vector2(2*length+1,3)),hue)
	draw_rect(Rect2(point-Vector2(2,2),Vector2(5,5)),Color(1,1,.95,value))

func draw_house():
	var house=Book.hero.house
	var night=clampf((Book.hero.time-1030)/450.0,0,.52)
	draw_rect(Rect2(0,0,1280,720),Color(.12,.08,.26,night+(.11 if not house.light else 0.0)))
	var light=Vector2(680,253) if house.floor else Vector2(767,170)
	if house.light or house.floor:
		for radius in range(16,112,8):
			draw_circle(light,radius,Color(1,.77,.33,.023+.009*sin(elapsed*5)))
	for index in 24:
		var point=Vector2(390+fposmod(index*139+elapsed*5,452),162+fposmod(index*177-elapsed*11,430))
		draw_rect(Rect2(point,Vector2(3,3)),Color(1,.94,.69,.29+sin(elapsed*2+index)*.27))
	if not house.floor:
		if house.plant:
			var bottom=Vector2(315,310)
			var plant_top=bottom-Vector2(0,16*house.plant)
			draw_line(bottom,plant_top,Color("507634"),4)
			for side in [-1,1]:draw_circle(plant_top+Vector2(6*side,8),6,Color("93ba43"))
			if house.plant==3:
				for petal in 9:draw_circle(plant_top+Vector2(10,0).rotated(petal*TAU/9+sin(elapsed)*.12),6,Color("ffb721"))
				draw_circle(plant_top,7,Color("793c26"))
			draw_rect(Rect2(bottom-Vector2(13,4),Vector2(26,13)),Color("c36042"))
		for index in house.displays.size():
			var item=house.displays[index]
			if display_icons.has(item):
				var corner=Vector2(65+index*55,93)
				draw_rect(Rect2(corner-Vector2(3,3),Vector2(53,57)),Color("ffedc6"))
				draw_texture_rect(display_icons[item],Rect2(corner,Vector2(47,47)),false)
				draw_circle(corner+Vector2(23,0),4,Color("a53435"))
	else:
		for index in 8:
			var top=fmod(elapsed*41+index*19,79)
			draw_rect(Rect2(658+index*7+sin(elapsed*2+index)*6,266-top,3,4),Color(1,.8,.32,1-top/80))
	get_parent().kinship.draw(self)
	if house.vinyl:
		var source_point=Home.MARKS[15 if house.floor else 8]
		for index in 3:
			var offset=fmod(elapsed*22+index*17,55)
			nameplate(source_point+Vector2(36+sin(offset*.08+index)*11,-offset),"♪",true)
	for index in Home.spots():
		var phase=fposmod(elapsed+index*1.27,4.3)
		if Home.glints(index) and phase<1.35:
			sparkle(Home.MARKS[index],sin(phase*PI/1.35))
	var focus=hovered if hovered>=0 else Home.nearest()
	if focus>=0:
		var location=Home.MARKS[focus]
		sparkle(location,.96)
		nameplate(Vector2(clampf(location.x,81,1198),location.y-24),Book.word(Home.LABELS[focus]),true)

func draw_shadow(center:Vector2,radii:Vector2,color:Color):
	draw_set_transform(center,0.0,radii)
	draw_circle(Vector2.ZERO,1.0,color)
	draw_set_transform(Vector2.ZERO)
