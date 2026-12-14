extends SceneTree

# Exercise the actual map and the after-school board with a local test save.
var app
var world
var book
var finder

func _initialize():
	if "--demo-test" not in OS.get_cmdline_user_args() or DisplayServer.get_name()!="headless":
		quit(1)
		return
	run.call_deferred()

func node(id:String):
	var item=app.ui.find_child(id,true,false)
	assert(item and item.is_visible_in_tree(),id)
	return item

func layout():
	await process_frame
	await process_frame
	await process_frame
	var body=app.panel_root.get_child(0).get_child(1)
	assert(not body.get_v_scroll_bar().visible, str("overflow ",body.get_child(0).name," ",body.size," ",body.get_child(0).size))
	for button in app.panel_root.find_children("*","Button",true,false):
		var box=button.get_global_rect()
		assert(box.position.x>=-1 and box.end.x<=1281,str(button.name,box))

func setup_day(day:int,minute:int):
	book.hero.day=day
	book.today=book.calendar(day)
	book.hero.time=minute
	app.School.sync_day()
	book.Daily.prepare()
	world.schedule.refresh()

func hallway():
	setup_day(0,1033)
	book.enter(17,true,Vector2(539,430))
	world.load_area()
	world.life.next_call=INF
	var ids=world.neighbors.duplicate()
	assert(ids.size()>=2 and ids.size()<=5 and 22 in ids and 10 in ids)
	var motion={}
	for i in ids:motion[i]=world.person_pos(i)
	var walked=[]
	for frame in 500:
		world.life.update(world,.05)
		for i in ids:
			if i not in walked and motion[i].distance_to(world.person_pos(i))>32:walked.append(i)
	assert(walked.size()==ids.size(),str(walked))
	print("17:13 hall ",ids," walking ",walked)

func maps():
	for locale in 2:
		book.locale=locale
		app.town_map()
		node("FindPeople").pressed.emit()
		await layout()
		assert(finder.matches.size()==88)
		assert(finder.board.get_child_count()==35)
		finder._turn(1)
		assert(finder.page==1 and finder.selected==5)
		node("District17").pressed.emit()
		for i in finder.matches:assert(finder.snapshot[i].area==17)
		assert(22 in finder.matches)
		for query in ["dYlan","迪伦"]:
			finder.field.text=query
			finder.field.text_changed.emit(query)
			assert(22 in finder.matches)
			node("Person22").pressed.emit()
			assert(finder.board.destination==17 and finder.snapshot[22].room==-1)
			node("Timeline").pressed.emit()
			await layout()
			assert(node("Now").get_global_rect().intersects(node("TimelineScroll").get_global_rect()))
			app.back_action.call()
			assert(finder.query==query)
		finder.field.text_changed.emit("nobodyhere")
		assert(finder.matches.is_empty() and finder.selected==-1)
		finder._reset()
		node("Group3").pressed.emit()
		assert(finder.matches==[85,86,87])
		assert(not app.ui.find_child("GoFind",true,false))
		node("Person86").pressed.emit()
		assert(finder.snapshot[86].room==-1)
		finder._reset()
		node("Group1").pressed.emit()
		var students=finder.matches.size()
		node("Group2").pressed.emit()
		assert(students>0 and finder.matches.size()==85-students)
		finder._reset()
		finder._search("Dylan")
		finder._select(22)
		assert(book.hero.time==1033)
		node("GoFind").pressed.emit()
		assert(app.screen=="world" and 22 in world.neighbors)
		book.hero.time=1190
		app.together.hub()
		await layout()
		assert(app.together._hub_pick().day==1 and not app.together._hub_pick().live)
		assert(node("HubPrimary").text==book.pick("查看约定","View plan"))
		assert(app.panel_root.find_children("*","Button",true,false).size()<=7)
		app.together._hub_more()
		await layout()
		app.back_action.call()
		node("AfterSchool")
		app.together._hub_projects()
		await layout()
		book.hero.time=925
		app.together.hub()
		assert(app.together._hub_pick().live)
		await layout()
		book.hero.time=1033
		app.hud()
	book.locale=0

func quiet_ai():
	setup_day(4,435)
	var h=book.hero
	var batch=[]
	var peer_points=book.Feelings.points(0,h.daily.rows[0][2])
	for i in 88:
		var r=h.daily.rows[i]
		if i<=r[2]:batch.append([i,12,5,-5,5,-5])
	var before=world.schedule.plans.duplicate(true)
	assert(book.Daily.apply(JSON.stringify(batch)) and h.daily.online)
	for i in 88:
		assert(book.Daily.slot(i).is_empty() and h.daily.rows[i][5]==2)
	book.Daily.settle(h.time,1440)
	world.schedule.refresh()
	assert(before==world.schedule.plans and book.Daily.valid(h.daily,h.day))
	assert(peer_points==book.Feelings.points(0,h.daily.rows[0][2]))
	print("88 AI quiet choices · timetable unchanged")

func passengers():
	setup_day(0,452)
	var riders=[]
	for i in 85:
		var state=world.schedule.current[i]
		if state.area==24 and state.task==1:riders.append(i)
	assert(riders.size() in [1,2])
	for i in riders:
		assert(book.clock(453) in world.schedule.description(i))
	book.hero.time=453
	world.schedule.refresh()
	for i in riders:
		assert(world.schedule.current[i].room==-4 and world.schedule.current[i].when==457)
		assert(i not in world.schedule.visible_people(24))
	book.hero.time=457
	world.schedule.refresh()
	for i in riders:assert(world.schedule.current[i].area==17)
	print("STATION PASS · 07:33–07:37 passengers ",riders)

func compare_schedules():
	book.enter(23,true,Vector2(640,550))
	book.hero.house.floor=1
	var total=0
	for day in [0,2,5,6,7,54,114,365]:
		setup_day(day,420)
		var stops=world.schedule.plans.duplicate(true)
		for time in [421,474,495,668,715,875,924,945,1033,1050,1107,1190,1220,1331]:
			book.hero.time=time
			world.schedule.refresh()
			assert(stops==world.schedule.plans)
			for i in 88:
				var now=app.planner.person_now(i)
				var list=app.planner.person_day(i)
				var at=app.planner._current_step(list)
				assert(at>=0 and list[at][1]==now.area,str(day," ",time," ",i," ",now," ",list))
				if i>=85:
					assert((now.room==-1)==(i-85 in world.relatives()),str(day," ",time," ",i," ",now))
				else:
					var real=world.schedule.current[i]
					assert(now.area==real.area and now.activity==world.schedule.description(i))
					assert(now.room==(-3 if real.task==0 else real.room))
				total+=1
	print(total," time and position checks")

func run():
	book=root.get_node("Book")
	book.reset()
	book.move_in()
	book.option("ai_dialogue",false)
	app=load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	app.set_process(false)
	app.playing=true
	world=app.world
	finder=app.people_map
	book.hero.welcome=true
	book.hero.guide=1
	hallway()
	await maps()
	world.active=false
	passengers()
	quiet_ai()
	compare_schedules()
	root.get_node("Music").silence()
	await create_timer(.35).timeout
	app.queue_free()
	await process_frame
	await process_frame
	print("CAMPUS CLOCK PASS")
	quit()
