extends SceneTree

func _initialize():
	if "--demo-test" not in OS.get_cmdline_user_args() or DisplayServer.get_name()!="headless":
		quit(2)
		return
	create_timer(25.0).timeout.connect(func():quit(1))
	run.call_deferred()

func run():
	var b=root.get_node("Book")
	b.reset()
	b.option("ai_dialogue",false)
	root.get_node("Music").silence()
	var app=load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	app.playing=true
	app.set_process(false)
	var street=app.residential
	var h=b.hero
	h.day=2
	b.today=b.calendar(h.day)
	h.time=1081
	app.School.sync_day()
	var anchor=Vector2(625,530)
	b.enter(22,false,anchor)
	app.world.load_area()
	app.hud()
	var schedule=app.world.schedule
	schedule.refresh()
	var times={}
	for id in 85:
		var last=-1
		for stop in schedule.plans[id]:
			assert(stop[0]>last)
			last=stop[0]
			if stop[2]==0:
				assert(stop[1]==app.visits.district(id))
				if stop[0]>=920 and stop[0]<1080:times[stop[0]]=true
		assert(schedule.plans[id][-1][2]==0)
	assert(times.size()>10)
	assert(b.db.names.size()==35)
	assert(not street.open_street(23))
	for locale in 2:
		b.locale=locale
		assert(street.open())
		await process_frame
		var lane=app.ui.get_node("ResidentialLane")
		lane.set_process(false)
		assert(lane.houses.size()==18 and lane.houses[0]==0)
		assert(lane.art.strip.get_width()==18*96)
		assert(lane.art.strip.get_height()==180)
		assert(lane.use.get_rect().end.x<=1280 and lane.use.get_rect().end.y<=720)
		var tap=InputEventScreenTouch.new()
		tap.pressed=true
		tap.position=Vector2(576,228)
		lane._gui_input(tap)
		assert(lane.knock==3)
		lane._walk(30,Vector2.ZERO)
		assert(lane.feet.x>192 and lane.feet.x<=222 and app.screen=="residential")
		lane._walk(480,Vector2.ZERO)
		assert(app.screen=="menu")
		app.back_action.call()
		lane=app.ui.get_node("ResidentialLane")
		assert(lane.feet==lane.porch(1))
		lane._walk(9000,Vector2.RIGHT)
		lane._refresh()
		assert(lane.focus==17 and lane.camera>5000)
		app.back_action.call()
		assert(app.screen=="world" and b.area==22 and not b.inside and b.pos==anchor)
	var addresses={}
	var moved=false
	h.time=1200
	for area in app.visits.Neighbours.STREETS:
		b.enter(area,false,anchor)
		app.world.load_area()
		assert(street.open_street(area))
		var lane=app.ui.get_node("ResidentialLane")
		lane.set_process(false)
		for id in lane.houses:
			assert(not addresses.has(id) and app.visits.district(id)==area)
			assert(lane.lit_windows.has(id)==(app.visits.Neighbours.closing(schedule,id)>0))
			addresses[id]=true
		for n in 20:
			lane.elapsed+=.08
			lane._update_people(.08)
			for id in lane.actors:
				var actor=lane.actors[id]
				if actor.gait.walking:moved=true
				assert(schedule.current[id].area==area)
				assert(absf(actor.pos.x-lane.porch(lane.houses.find(id)).x)<=126)
		await process_frame
		app.back_action.call()
	assert(addresses.size()==85 and moved)
	b.enter(22,false,anchor)
	app.world.load_area()
	h.time=1332
	h.hearts[0]=2
	b.Feelings.migrate()
	assert(street.open())
	var lane=app.ui.get_node("ResidentialLane")
	assert(lane.actors.is_empty())
	lane._use()
	lane._walk(150,Vector2.ZERO)
	assert(app.screen=="menu")
	app.visits._walk_in(0)
	assert(app.screen=="visit_room")
	app.back_action.call()
	assert(app.screen=="world" and b.area==22)
	b.enter(22,true,anchor)
	assert(not street.open())
	print("RESIDENTIAL_OK 6 streets, 85 homes, 18 on Paperboat Lane, ",times.size()," return times, 2 languages, Lily visit")
	app.playing=false
	root.get_node("Music").silence()
	await create_timer(.35).timeout
	app.queue_free()
	await process_frame
	await process_frame
	quit()
