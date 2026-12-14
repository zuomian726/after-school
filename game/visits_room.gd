extends RefCounted

const Pixels=preload("res://game/visits_pixels.gd")
const FLOOR=Rect2i(10,92,301,64)
const SCALE=4
const SPEED=67.0
const HEIGHT=140
const Passages=preload("res://game/passages.gd")
const EXIT=Vector2(642,615)
const START=Vector2(160,137)

# One Control owns the session. Removing it with app.clear() also stops the
# input and movement callbacks, even if the original world is still visible.
class FloorView extends Control:
	var session
	func _process(delta):
		session.step(delta)
	func _input(event):
		if event is InputEventKey and event.pressed and not event.echo:
			# Esc can remove this Control immediately.
			var viewport=get_viewport()
			if session.key(event.keycode):viewport.set_input_as_handled()
	func _gui_input(event):
		if event is InputEventScreenTouch and event.pressed:
			session.tap(event.position)
			accept_event()
		elif event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and event.pressed:
			session.tap(event.position)
			accept_event()

var app
var visits
var index:int
var owner_state:Dictionary
var closing:int
var view:FloorView
var scene:Control
var art=Pixels.new()
var routes=AStarGrid2D.new()
var path=PackedVector2Array()
var cursor=0
var destination=-1
var feet=START
var direction=1
var elapsed=0.0
var walking=false
var gait=preload("res://game/gait.gd").new()
var frame=0
var cast:Texture2D
var host:Vector2
var host_pose={"face":1,"gait":preload("res://game/gait.gd").new()}
var spots:Array
var focus=-1
var dialog:Control
var dialog_spot=-1
var clock:Label
var hint:Label
var exit_sign:Button
var use:Button
var saved_ok=true

func setup(owner,module,who:int,until:int,saved:bool):
	app=owner
	visits=module
	index=who
	closing=until
	saved_ok=saved
	owner_state=Book.hero
	app.clear("visit_room",leave)
	view=FloorView.new()
	view.name="VisitRoom"
	view.size=Vector2(1280,720)
	view.session=self
	view.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	app.ui.add_child(view)
	if index<25:cast=load("res://art/cast.png")
	else:cast=app.world.students if app.world.Sprites.student(index) else app.world.townsfolk
	art.setup(index)
	spots=art.spots()
	host=spots[0].anchor
	routes.region=FLOOR
	routes.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	routes.default_compute_heuristic=AStarGrid2D.HEURISTIC_OCTILE
	routes.default_estimate_heuristic=AStarGrid2D.HEURISTIC_OCTILE
	routes.update()
	for rect in art.obstacles():
		routes.fill_solid_region(Rect2i(rect).grow_individual(6,3,6,3).intersection(FLOOR))
	view.draw.connect(_paint)
	scene=Control.new()
	scene.size=view.size
	scene.mouse_filter=Control.MOUSE_FILTER_IGNORE
	view.add_child(scene)
	scene.draw.connect(_animate)
	_header()
	_refresh()
	app.world.scenery.arrival_light(view,EXIT)

func _header():
	var name=Book.person(index)+"   ·   "+visits.Story.line(index,visits.Story.TITLE)
	var title=app.text(view,name,24,app.PAPER)
	title.position=Vector2(26,13)
	clock=app.text(view,"",20,Color("ffda8b"))
	clock.position=Vector2(644,17)
	exit_sign=Passages.placard(app,view,EXIT,Book.pick("离开房间","Leave room"),leave,false,false)
	hint=app.text(view,"",19,app.PAPER)
	hint.position=Vector2(24,669)
	hint.size=Vector2(784,38)
	hint.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	hint.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	use=app.action(view,"",_use,true)
	use.position=Vector2(826,660)
	use.custom_minimum_size=Vector2(436,49)

func _live() -> bool:
	return is_instance_valid(view) and view.is_inside_tree() and is_same(owner_state,Book.hero) and visits.active(index)

func leave():
	if not _live():return
	# The map, area, home floor, classroom and player position still belong
	# to the real world. Cancel only a pending walk-to left by the old HUD.
	app.world.target=Vector2.INF
	if not saved_ok and not Book.save():
		app.info(Book.pick("存档失败","Save failed"),Book.pick("当前进度只保留在内存中。请检查存储空间。","Progress is in memory only. Check your storage."),Callable(app,"hud"))
	else:
		app.hud()
		if app.screen=="world":app.world.scenery.arrival_light(app,Book.pos)

func _refresh():
	var page=visits.record(index)
	var total=0
	for bit in [1,2,8]:
		if page.done&bit:total+=1
	clock.text=Book.clock(Book.hero.time)+" / "+Book.clock(closing)+"    ·    "+Book.pick("日常 ","Daily ")+"%d/3"%total
	clock.text+=Book.pick("   纪念物 ","   Story ")+"%d/2"%page.story
	if not saved_ok:hint.text=Book.pick("存档失败。离开时会重试。","Save failed. Leaving will retry.")
	elif Book.hero.time>=closing:hint.text=Book.pick("该告别了。可以重看故事，或点门槛旁离开。","Time to go. Reread stories or tap the exit by the door.")
	elif not page.done&1:hint.text=Book.pick("点人或物自动走近  ·  方向键 / WASD 移动，E 互动，Esc 返回","Tap to walk or interact  ·  Arrows / WASD move, E use, Esc back")
	elif not page.done&2:hint.text=Book.pick("看看书桌上的东西吧。点发亮的标记可以走过去。","Try the desk. Tap a glowing marker to walk over.")
	elif not page.story:hint.text=Book.pick("主人愿意和你一起打开纪念物了。","Your host is ready to share a keepsake with you.")
	elif page.story==1:hint.text=Book.pick("改天再来聊聊，听听这件事的下文。","Come chat another day to hear the rest.")
	else:hint.text=Book.pick("故事已收进串门手账。点人或物可以重温。","Saved in Home visits. Tap a person or object to revisit.")
	view.queue_redraw()
	_focus(true)

func _at_door() -> bool:
	return absf(feet.x*SCALE-EXIT.x)<=72 and feet.y*SCALE>=EXIT.y-38

func _focus(force=false):
	use.visible=not _at_door()
	exit_sign.get_node("Shortcut").visible=_at_door() and not app.touch_mode()
	var next=0
	var best=INF
	for i in spots.size():
		var distance=feet.distance_to(spots[i].approach)
		if distance<best:
			next=i
			best=distance
	if not force and focus==next:return
	focus=next
	use.text="E   ·   "+visits.label(index,focus)

func _paint():
	var page=visits.record(index)
	art.paint(view,page.done,page.story)
	Passages.threshold(view,EXIT)

func _animate():
	if not _live():return
	art.animate(scene,elapsed)
	for is_player in [feet.y<host.y,feet.y>=host.y]:
		_actor(is_player)
	if dialog:return
	if cursor<path.size():
		art.marker(scene,path[-1],elapsed,true,false)
	var page=visits.record(index)
	for i in spots.size():
		var done=page.done&(1<<i) or i==visits.CHEST and page.story
		art.marker(scene,spots[i].mark,elapsed+i,focus==i,done)
	var name=Book.person(index)
	var font=view.get_theme_default_font()
	var pos=(host+Vector2(0,-36))*SCALE
	pos.x-=font.get_string_size(name,HORIZONTAL_ALIGNMENT_LEFT,-1,19).x*.5
	scene.draw_string_outline(font,pos,name,HORIZONTAL_ALIGNMENT_LEFT,-1,19,5,app.INK)
	scene.draw_string(font,pos,name,HORIZONTAL_ALIGNMENT_LEFT,-1,19,Color("fff2bb"))

func _actor(player:bool):
	var point=(feet if player else host)*SCALE
	point=point.round()
	for n in 3:
		var span=66-n*12
		scene.draw_rect(Rect2(point.x-span*.5,point.y-3-n*2,span,6+n*4),Color("311d3630"))
	if player:
		app.world.walk_art.player(scene,app.world,point,HEIGHT,direction,gait,elapsed)
	else:
		var lift=roundf(sin(elapsed*2.4)*2)
		if absf(feet.x-host.x)>3:host_pose.face=-1 if feet.x<host.x else 1
		var span=cast.get_size()/5
		var tile=Rect2(Vector2(index%5,floori(index/5.0))*span,span).grow(-2)
		if index>=25:tile=app.world.Sprites.region(index)
		var width=122.0 if index<25 else roundf(122*tile.size.x/tile.size.y)
		app.world.walk_art.person(scene,index,cast,tile,point,width,122,host_pose,lift)
		scene.draw_set_transform(Vector2.ZERO)

func _free(point:Vector2) -> bool:
	var cell=Vector2i(point.round())
	return FLOOR.has_point(cell) and not routes.is_point_solid(cell)

func _snap(point:Vector2) -> Vector2i:
	var cell=Vector2i(point.round()).clamp(FLOOR.position,FLOOR.end-Vector2i.ONE)
	if not routes.is_point_solid(cell):return cell
	# Clicking a wall, a pot or the corner of a rug should still move to
	# the closest accessible floor without entering the furniture.
	for radius in range(1,65):
		for d in range(-radius,radius+1):
			for offset in [Vector2i(d,radius),Vector2i(d,-radius),Vector2i(radius,d),Vector2i(-radius,d)]:
				var at=cell+offset
				if FLOOR.has_point(at) and not routes.is_point_solid(at):return at
	return Vector2i(feet.round())

func tap(point:Vector2):
	if not _live() or dialog:return
	if Rect2(EXIT-Vector2(86,34),Vector2(172,74)).has_point(point) or exit_sign.get_global_rect().grow(12).has_point(point):
		leave()
		return
	var pixel=point/SCALE
	if pixel.y<15 or pixel.y>=163:return
	for i in spots.size():
		if pixel.distance_to(spots[i].mark)<=9 or spots[i].hit.has_point(pixel):
			_approach(i)
			return
	_route(pixel,-1)

func _route(pixel:Vector2,spot:int):
	path=routes.get_point_path(Vector2i(feet.round()),_snap(pixel))
	cursor=0
	destination=spot if path.size() else -1

func _stop():
	path.clear()
	cursor=0
	destination=-1
	walking=false

func _approach(spot:int):
	if not _live() or dialog:return
	var point=spots[spot].approach
	if feet.distance_to(point)<=7:
		_stop()
		_show(spot)
	else:_route(point,spot)

func _use():
	_approach(focus)

func key(code:int) -> bool:
	if not _live():return false
	if code==KEY_ESCAPE:
		if dialog:_dismiss()
		else:leave()
		return true
	if code not in [KEY_E,KEY_ENTER,KEY_KP_ENTER,KEY_SPACE,KEY_TAB]:return false
	if dialog:
		if code!=KEY_TAB:_confirm(dialog)
	elif code==KEY_E and _at_door():leave()
	elif code==KEY_TAB:_approach(((destination if destination>=0 else focus)+1)%4)
	else:_use()
	return true

func _walk(amount:float,input_axis:Vector2):
	var previous=feet
	if input_axis.length_squared()>0:
		_stop()
		var axis=input_axis.normalized()
		while amount>0:
			var delta=axis*minf(amount,.65)
			if _free(feet+Vector2(delta.x,0)):feet.x+=delta.x
			if _free(feet+Vector2(0,delta.y)):feet.y+=delta.y
			amount-=.65
	else:
		while amount>0 and cursor<path.size():
			var before=feet
			feet=feet.move_toward(path[cursor],amount)
			amount-=before.distance_to(feet)
			if feet==path[cursor]:cursor+=1
			else:break
	var diff=feet-previous
	walking=not diff.is_zero_approx()
	if walking:_focus()
	if cursor>=path.size() and destination>=0:
		var target=destination
		_stop()
		if feet.distance_to(spots[target].approach)<=7:_show(target)

func step(delta:float):
	if not _live():return
	elapsed+=delta
	if not dialog:
		var horizontal=int(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT))-int(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT))
		var vertical=int(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))-int(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP))
		var speed=SPEED*(1.5 if Input.is_key_pressed(KEY_SHIFT) else 1.0)
		var previous=feet
		var dt=minf(delta,.08)
		_walk(dt*speed,Vector2(horizontal,vertical))
		if not dialog:
			if gait.advance((feet-previous)*SCALE,dt,HEIGHT,speed>SPEED):Music.fx(2)
			direction=gait.direction(direction)
	var tick=int(elapsed*24)
	if walking or tick!=frame:
		frame=tick
		scene.queue_redraw()

func _dismiss():
	if not dialog:return
	view.remove_child(dialog)
	dialog.queue_free()
	dialog=null
	dialog_spot=-1
	scene.queue_redraw()

func _ask(panel:Control):
	if _live() and dialog and dialog==panel:_show(visits.TALK,"",true)

func _show(spot:int,result:String="",asked=false):
	gait.reset()
	_dismiss()
	dialog_spot=spot
	direction=1
	if spot==visits.TALK:direction=2 if feet.x<host.x else 3
	var data=visits.prompt(index,spot,closing)
	var title=visits.label(index,spot)
	if spot==visits.TALK:title=Book.pick("晚饭后","After dinner") if Book.hero.time>=1080 else Book.pick("做客闲聊","House call")
	if asked:
		title=visits.Story.question(index)
		data.line=visits.Story.answer(index)
		data.note=""
	dialog=PanelContainer.new()
	dialog.position=Vector2(44,464)
	dialog.size=Vector2(1192,235)
	dialog.add_theme_stylebox_override("panel",app.skin(app.PAPER))
	view.add_child(dialog)
	var row=HBoxContainer.new()
	row.add_theme_constant_override("separation",22)
	dialog.add_child(row)
	var mood=7 if spot==visits.CHEST else 1 if result else 11
	app.photo(row,app.Face.portrait(index,mood),Vector2(174,166))
	var body=app.column(row)
	body.add_theme_constant_override("separation",6)
	app.text(body,Book.person(index)+"    ·    "+title,21,app.RED,true)
	app.text(body,data.line,23,app.INK,true).size_flags_vertical=Control.SIZE_EXPAND_FILL
	var actions=app.flow(body)
	var action_name=data.button if data.button else Book.pick("继续走走","Keep exploring")
	app.action(actions,action_name,_confirm.bind(dialog),true)
	if data.button:app.action(actions,Book.pick("稍后","Later"),_dismiss)
	elif spot==visits.TALK and not asked and visits.record(index).done&1:
		app.action(actions,visits.Story.question(index),_ask.bind(dialog))
	app.text(actions,result if result else data.note,19,app.TEAL if saved_ok else app.RED).vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	scene.queue_redraw()

func _confirm(panel:Control):
	if not _live() or not dialog or panel!=dialog:return
	var spot=dialog_spot
	var result=visits.interact(index,spot,closing)
	if not result:
		_dismiss()
		return
	saved_ok=result.saved
	if Book.hero.school.pending>=0:
		leave()
		return
	_refresh()
	_show(spot,Book.pick("已保存","Saved") if saved_ok else Book.pick("存档失败，离开时将重试","Save failed. Will retry on exit."))
