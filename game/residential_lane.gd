extends Control

const Neighbours=preload("res://game/neighbours.gd")
const Gait=preload("res://game/gait.gd")
const Art=preload("res://game/residential_pixels.gd")
const STEP=384
const FIRST=192
const HEIGHT=118
const DOOR_Y=452
var app
var area:int
var owner_state:Dictionary
var reopen:Callable
var houses:Array=[]
var art=Art.new()
var actors={}
var lit_windows={}
var feet=Vector2(FIRST,546)
var target=Vector2.INF
var knock=-1
var camera=0.0
var gait=Gait.new()
var face=0
var elapsed=0.0
var clock:Label
var hint:Label
var use:Button
var left:Button
var right:Button
var last_tick=-1
var focus=-1

func setup(owner_app,block:int,near:int,callback:Callable):
	app=owner_app
	area=block
	owner_state=Book.hero
	reopen=callback
	size=Vector2(1280,720)
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	for id in 85:
		if Neighbours.district(id)==area:houses.append(id)
	if near>=0:feet=porch(houses.find(near))
	art.build(houses)
	var title=app.text(self,Book.word(Neighbours.STREETS[area]),27,app.PAPER)
	title.position=Vector2(26,17)
	clock=app.text(self,"",21,Color("ffdb92"))
	clock.position=Vector2(320,21)
	_button(Book.pick("住家门牌","House numbers"),app.visits.street.bind(area),782,8,256)
	_button(Book.pick("回到街口","Leave street"),Callable(app,"hud"),1052,8,210)
	left=_button("◀",_next.bind(-1),16,569,100)
	right=_button("▶",_next.bind(1),1164,569,100)
	hint=app.text(self,"",20,app.PAPER,true)
	hint.position=Vector2(20,649)
	hint.size=Vector2(818,67)
	hint.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	use=_button("",_use,858,653,404,true)
	_refresh()
	_update_people(0.0)

func _button(label:String,callback:Callable,x:int,y:int,w:int,primary=false) -> Button:
	var button=app.action(self,label,callback,primary)
	button.position=Vector2(x,y)
	button.custom_minimum_size=Vector2(w,56)
	button.clip_text=true
	button.size=button.custom_minimum_size
	return button

func porch(slot:int) -> Vector2:
	return Vector2(FIRST+slot*STEP,DOOR_Y)

func _live() -> bool:
	return is_inside_tree() and app.screen=="residential" and Book.area==area and not Book.inside and is_same(owner_state,Book.hero)

func _next(delta:int):
	if not _live():return
	var start=focus if target==Vector2.INF else roundi((target.x-FIRST)/STEP)
	target=porch(clampi(start+delta,0,houses.size()-1))+Vector2(0,66)
	knock=-1

func _use():
	if _live():_approach(focus)

func _approach(slot:int):
	knock=houses[slot]
	target=porch(slot)

func _input(event):
	if event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_E,KEY_ENTER,KEY_SPACE]:
		get_viewport().set_input_as_handled()
		_use()

func _gui_input(event):
	if (event is InputEventScreenTouch or event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT) and event.pressed:
		accept_event()
		tap(event.position)

func tap(point:Vector2):
	if not _live() or point.y<74 or point.y>=644:return
	point.x+=camera
	var slot=clampi(roundi((point.x-FIRST)/STEP),0,houses.size()-1)
	if absf(point.x-porch(slot).x)<138 and point.y>=182 and point.y<=422:
		_approach(slot)
		return
	for id in actors:
		if Rect2(actors[id].pos-Vector2(48,HEIGHT),Vector2(96,HEIGHT+8)).has_point(point):
			_approach(houses.find(id))
			return
	target=_limit(point)
	knock=-1

func _limit(point:Vector2) -> Vector2:
	return point.clamp(Vector2(64,DOOR_Y),Vector2(houses.size()*STEP-64,588))

func _walk(amount:float,axis:Vector2):
	if not _live():return
	if axis!=Vector2.ZERO:
		knock=-1
		target=Vector2.INF
		feet=_limit(feet+axis.normalized()*amount)
	elif target!=Vector2.INF:
		feet=feet.move_toward(target,amount)
		if feet==target:
			target=Vector2.INF
			if knock>=0:
				var id=knock
				knock=-1
				app.visits.door(id,reopen.bind(area,id))

func _refresh():
	camera=roundf(clampf(feet.x-640,0,houses.size()*STEP-1280))
	var slot=roundi((feet.x-FIRST)/STEP)
	var tick=floori(Book.hero.time*4)
	if slot==focus and tick==last_tick:return
	last_tick=tick
	focus=slot
	var id=houses[slot]
	var schedule=app.world.schedule
	schedule.refresh()
	lit_windows.clear()
	for resident in houses:
		var state=schedule.current[resident]
		if state.task==0 and state.area==area and not state.walking and Book.hero.time>=420 and Book.hero.time<Neighbours.QUIET:
			lit_windows[resident]=true
	var at_home=lit_windows.has(id)
	clock.text=Book.clock(Book.hero.time)+"     ·     %d / %d"%[slot+1,houses.size()]
	use.text=Book.pick("敲门","Knock")+"   ·   #%d  "%(id+1)+Book.person(id)
	left.disabled=slot==0
	right.disabled=slot==houses.size()-1
	var detail=schedule.description(id) if at_home else Book.pick("点路面行走，点门牌走近敲门","Tap the path to walk or a sign to knock")
	hint.text=Neighbours.hours(schedule,id)+"   ·   "+detail

func _process(delta):
	if not _live():return
	var before=int(Book.hero.time)
	Book.advance(delta*app.CLOCK_RATES[app.clock_rate])
	if before!=int(Book.hero.time) and (app.School.process_time() or Book.hero.time>=1439):
		app.hud()
		return
	var axis=Vector2(int(Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A)),
		int(Input.is_key_pressed(KEY_DOWN) or Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_UP) or Input.is_key_pressed(KEY_W)))
	var dt=minf(delta,.08)
	elapsed+=dt
	var previous=feet
	_walk(342*dt,axis)
	if not _live():return
	gait.advance(feet-previous,dt,HEIGHT)
	face=gait.direction(face)
	_refresh()
	_update_people(dt)
	queue_redraw()

# 仅呈现自家院子和到家的最后一段。途经同一区、赴约、同行或已上车都不算回家。
func _arriving(schedule,id:int,state:Dictionary) -> bool:
	if not state.walking or state.next!=area or state.task!=12 or state.when-Book.hero.time>1.6:return false
	for stop in schedule.plans[id]:
		if stop[0]==state.when:return stop[2]==0
	return false

func _update_people(dt:float):
	var schedule=app.world.schedule
	var now=Book.hero.time
	for slot in houses.size():
		var id=houses[slot]
		var state=schedule.current[id]
		var home=state.task==0 and not state.walking
		if state.area!=area or now<420 or now>=1308 or not (home or _arriving(schedule,id,state)):
			actors.erase(id)
			continue
		var door=porch(slot)-Vector2(0,43)
		var side=1 if slot%2 else -1
		var post=door+Vector2(125*side,45)
		var goal=door
		if not home:
			goal=door.lerp(post,clampf((state.when-now)/1.6,0,1))
		else:
			# 在各户门廊、花箱、信箱之间错时走动，进屋休息时只留下窗灯。
			var phase=fposmod(elapsed+slot*7.3+id*2.1,22.0+id%6)
			if phase<5:goal=post
			elif phase<10:goal=door+Vector2(-96*side,16)
			elif phase>=14 and (not actors.has(id) or actors[id].pos==door):
				actors.erase(id)
				continue
		if not actors.has(id):
			actors[id]={"pos":goal if not home or dt==0 else door,"face":side,"gait":Gait.new(id)}
		var actor=actors[id]
		var move=actor.pos.move_toward(goal,(72+id%8)*dt)-actor.pos
		actor.pos+=move
		if absf(move.x)>.01:actor.face=signf(move.x)
		actor.gait.advance(move,dt,HEIGHT-14)
		actor.gait.orient(dt,false,0)

func _person(id:int):
	var player=id<0
	var pos=(feet if player else actors[id].pos)-Vector2(camera,0)
	if pos.x< -80 or pos.x>1360:return
	pos=pos.round()
	var world=app.world
	draw_rect(Rect2(pos.x-24,pos.y-4,48,8),Color("40233755"))
	if player:
		world.walk_art.player(self,world,pos,HEIGHT,face,gait,elapsed)
	else:
		var actor=actors[id]
		var facing=actor.gait.facing
		var lift=sin(elapsed*2+id)*1.3
		if facing!=0:
			var pose=world.directions.get_pose(id,facing)
			var atlas=world.outfits.turned(facing==1) if id<25 else world.directions.sheet(id,facing)
			world.walk_art.turned(self,id,atlas,pose,pos,HEIGHT-14,actor.gait,lift)
		else:
			var sheet=world.outfits.atlas(world.cast) if id<25 else (world.students if world.Sprites.student(id) else world.townsfolk)
			var cell=world.cast.get_size()/5
			var tile=Rect2(Vector2(id%5,floori(id/5.0))*cell,cell).grow(-2) if id<25 else world.Sprites.region(id)
			world.walk_art.person(self,id,sheet,tile,pos,(HEIGHT-14)*tile.size.x/tile.size.y,HEIGHT-14,actor,lift)
	draw_set_transform(Vector2.ZERO)

func _sign(slot:int,center:float):
	var id=houses[slot]
	var lit=lit_windows.has(id)
	var label="#%d  "%(id+1)+Book.person(id)
	var font=get_theme_default_font()
	var x=center-121
	draw_rect(Rect2(x-4,202,250,68),Color("45263b"))
	draw_rect(Rect2(x,206,242,56),Color("fff0bd") if focus==slot else Color("f7d59d"))
	draw_rect(Rect2(x+10,228,12,12),app.TEAL if lit else Color("ac7a6a"))
	draw_string(font,Vector2(x+23,242),label,HORIZONTAL_ALIGNMENT_CENTER,211,22,app.INK)
	if lit:art.light(self,center)

func _draw():
	if not _live():return
	art.paint(self,camera,elapsed)
	for slot in houses.size():
		var x=porch(slot).x-camera
		if x>=-192 and x<=1472:_sign(slot,x)
	if target!=Vector2.INF:
		var point=target-Vector2(camera,0)
		draw_arc(point,16+sin(elapsed*6)*3,0,TAU,12,Color("fffaad"),4)
	for id in actors:_person(id)
	_person(-1)
	draw_rect(Rect2(0,0,1280,73),app.INK)
	draw_rect(Rect2(0,644,1280,76),app.INK)
	draw_rect(Rect2(0,644,1280,4),Color("d99761"))
	var step=1280.0/houses.size()
	for i in houses.size():
		draw_rect(Rect2(i*step+2,641,step-4,7),Color("ffed9a") if focus==i else Color("995061"))
