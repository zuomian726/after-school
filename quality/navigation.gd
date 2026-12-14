extends SceneTree

# 只在隔离测试档运行。驱动真实世界的移动和导航，途中不改人物坐标。
const DT=.04
const LIMIT=2400
var b
var a
var w
var nav
var errors=0
var passed=0
var stage=""
var trace:Array=[]
var frames=0
var crossings=0
var longest=0.0

func _initialize():
	if DisplayServer.get_name()!="headless" or "--demo-test" not in OS.get_cmdline_user_args():
		printerr("navigation.gd requires --headless and --demo-test")
		quit(2)
		return
	create_timer(75.0).timeout.connect(_timeout)
	run.call_deferred()

func _timeout():
	printerr("NAV_TIMEOUT ",stage," ",trace)
	quit(2)

func _where() -> String:
	if not b.inside:return str(b.area)+"/street"
	if b.area==23:return "23/home"+str(b.hero.house.floor)
	if b.hero.classroom>=0:return "17/class"+str(b.hero.classroom)
	return str(b.area)+"/inside"

func _record():
	var here=_where()
	if trace.is_empty() or trace.back()!=here:trace.append(here)

func _fail(reason:String) -> bool:
	errors+=1
	printerr("NAV_FAIL ",stage," ",reason," frame=",frames," trace=",trace,
		" screen=",a.screen," pos=",b.pos," target=",w.target," route=",w.route.size(),
		" walking=",nav.walking," step=",nav.target_scene," retries=",nav.retries,
		" active=",w.active," busy=",w.busy," veil=",a.has_node("DoorTransition"))
	return false

func _start(label:String):
	stage=label
	frames=0
	trace.clear()
	_record()

func _settle():
	if a.has_node("DoorTransition"):await create_timer(.4).timeout
	await process_frame

# 验证每次过街的连续性。跨区时先把相邻街区的坐标换回上一个街区的坐标。
func _motion(area:int,point:Vector2) -> bool:
	var movement=b.pos-point
	if b.area!=area:
		var side=b.area-area
		if b.inside or absi(side) not in [1,7] or (absi(side)==1 and area/7!=int(b.area)/7):
			return _fail("nonadjacent area change from "+str(area))
		movement+=w.avenue.edge_delta(side)
		crossings+=1
	longest=maxf(longest,movement.length())
	if movement.length()>w.RUN_SPEED*DT*1.18+1.0:
		return _fail("position jump from "+str(point)+" delta="+str(movement))
	return true

func _walk(destination:String,screen:String="world",via:Array=[]) -> bool:
	var stalled=0
	while nav.walking and frames<LIMIT:
		if a.has_node("DoorTransition"):await _settle()
		if a.screen!="world":return _fail("walking outside world")
		var area=int(b.area)
		var point:Vector2=b.pos
		var before=_where()
		w._process(DT)
		_record()
		if not _motion(area,point):return false
		var street=b.area
		if frames%4==0:nav.update()
		if b.area!=street:return _fail("block change without walking")
		_record()
		frames+=1
		if before==_where() and b.pos.is_equal_approx(point):stalled+=1
		else:stalled=0
		if stalled>100:return _fail("no progress for 4 simulated seconds")
		if frames%25==0:await process_frame
	await _settle()
	if nav.walking:return _fail("frame limit")
	if _where()!=destination or a.screen!=screen:
		return _fail("expected "+destination+" "+screen)
	if not nav.manual.is_empty() or w.target.is_finite() or not w.route.is_empty():
		return _fail("leftover navigation")
	var cursor=0
	for step in via:
		cursor=trace.find(step,cursor)
		if cursor<0:return _fail("missing "+step)
		cursor+=1
	print("NAV_LEG ",stage," frames=",frames," path=",trace," pos=",b.pos," screen=",a.screen)
	passed+=1
	return true

func _press(button) -> bool:
	if not is_instance_valid(button) or not button.is_visible_in_tree() or button.disabled:
		return _fail("button unavailable")
	var bounds=button.get_global_rect()
	if not Rect2(0,0,1280,720).encloses(bounds) or bounds.size.y<40:
		return _fail("button bounds "+str(bounds))
	for down in [true,false]:
		var event=InputEventMouseButton.new()
		event.button_index=MOUSE_BUTTON_LEFT
		event.button_mask=MOUSE_BUTTON_MASK_LEFT if down else 0
		event.pressed=down
		event.position=bounds.get_center()
		event.global_position=event.position
		root.push_input(event,true)
	return true

func _school() -> bool:
	_start("home-to-class")
	if _where()!="23/home0":return _fail("expected upstairs start")
	nav.go(17,0)
	return await _walk("17/class0","world",["23/home1","23/street","17/street","17/inside"])

func _street(area:int,via:Array=[]) -> bool:
	_start("walk-to-"+str(area))
	var origin=b.area
	a.change_area(area)
	# 角色刚进教室就站在出口，导航可同步退到走廊，但不得跳过街区。
	_record()
	if not nav.walking or b.area!=origin:return _fail("travel did not start on foot")
	return await _walk(str(area)+"/street","world",via)

func _site(area:int,suggested=false) -> bool:
	var shop=area==25
	var goal=nav.STORE if shop else nav.LANE
	var name="CornerShelf" if shop else "ResidentialLane"
	var here=str(area)+"/street"
	_start(("task-" if suggested else "door-")+name)
	if suggested:
		nav.update()
		await process_frame
		if nav.current.get("area")!=area:return _fail("wrong suggested destination")
	var button=nav.task if suggested else a.ui.get_node_or_null("LocalDoor")
	var origin=b.area
	if not _press(button):return false
	if b.area!=origin:return _fail("button skipped the walk")
	_record()
	if not await _walk(here,"menu" if shop else "residential"):return false
	if b.pos.distance_to(goal)>30 or w.active:return _fail("incorrect entrance")
	var view=a.ui.find_child(name,true,false)
	if not view or not view.is_visible_in_tree():return _fail("missing "+name)
	var arrival=b.pos
	var backs=0
	# 便利店先退到地点活动，再回户外。居民街直接回到原来的路牌。
	while a.screen!="world" and backs<2:
		if not a.back_action.is_valid():return _fail("no back action")
		a.back_action.call()
		backs+=1
		await _settle()
	if a.screen!="world" or not w.active or _where()!=here or not b.pos.is_equal_approx(arrival):
		return _fail("exit changed position or did not restore world")
	if nav.walking or a.ui.find_child(name,true,false):return _fail("site still active")
	print("NAV_EXIT ",name," backs=",backs," at=",arrival)
	return true

func _ordinary_door(area:int):
	# 挂了额外入口的街区，原建筑仍应可以走进去、走出来。
	_start("enter-building-"+str(area))
	nav.go(area,-1)
	if not await _walk(str(area)+"/inside"):return
	_start("leave-building-"+str(area))
	nav.go(area,-2)
	await _walk(str(area)+"/street")

func _home():
	_start("bedtime")
	b.hero.time=1250
	nav.update()
	await process_frame
	if nav.current.get("area")!=23:
		_fail("missing bedtime task")
		return
	if not _press(nav.task):return
	if await _walk("23/home0","world",["23/street","23/home1"]):
		if b.pos.distance_to(Vector2(233,397))>30:_fail("missed bedside")

func _fixture(area:int):
	# 跨区失败后单独验证当地入口。失败仍计入退出码，不能把重置算作走到目的地。
	print("NAV_FIXTURE independent local check at ",area)
	nav.cancel()
	b.enter(area,false,w.passages.return_to(area))
	a.show_world()
	await _settle()

func _new_day(locale:int):
	b.reset()
	b.locale=locale
	b.move_in()
	b.hero.guide=3
	b.hero.welcome=true
	a.School.sync_day()
	a.show_world()
	await _settle()

func run():
	b=root.get_node("Book")
	if not b.path(0).begins_with("user://qa_"):
		quit(2)
		return
	b.option("ai_dialogue",false)
	b.option("stick",true)
	root.get_node("Music").silence()
	a=load("res://scenes/main.tscn").instantiate()
	root.add_child(a)
	a.set_process(false)
	a.playing=true
	w=a.world
	w.set_process(false)
	nav=a.wayfinder
	await _new_day(0)
	var school_ok=await _school()
	if not school_ok:nav.cancel()
	b.hero.time=1090
	if not await _street(25,["17/inside","17/street"] if school_ok else []):
		await _fixture(25)
	if not await _site(25):await _fixture(25)
	await _ordinary_door(25)
	b.hero.time=1160
	if not await _street(22):await _fixture(22)
	if not await _site(22):await _fixture(22)
	await _ordinary_door(22)
	await _home()
	# 英文横屏从家里直接点当前时段的任务，验证跨街后的到达回调。
	await _new_day(1)
	b.hero.time=1090
	if not await _site(25,true):await _fixture(25)
	b.hero.time=1160
	await _site(22,true)
	var calls=root.get_node("Relay").requests
	if calls!=0:_fail("unexpected relay activity")
	print("NAVIGATION_OK" if errors==0 else "NAVIGATION_FAILED",
		" legs=",passed," errors=",errors," crossings=",crossings," max_step=",snappedf(longest,.01)," relay=",calls)
	a.playing=false
	root.get_node("Music").silence()
	nav=null
	a.queue_free()
	# 给切换场景后的资源回收和音频线程留出收尾时间。
	await create_timer(.4).timeout
	quit(0 if errors==0 else 1)
