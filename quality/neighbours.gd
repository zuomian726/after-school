extends SceneTree

func _initialize():
	if "--demo-test" not in OS.get_cmdline_user_args():
		quit(1)
		return
	call_deferred("run")

func run():
	var b=root.get_node("Book")
	b.reset()
	# This batch enters every house in just 17 frames. No realtime mixer in headless QA.
	if DisplayServer.get_name()=="headless":root.get_node("Music").silence()
	var app=load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	app.playing=true
	var v=app.visits
	var h=b.hero
	h.day=5
	b.today=b.calendar(h.day)
	app.School.sync_day()
	b.enter(23,false,Vector2(600,551))
	app.world.load_area()
	app.hud()
	var legacy=h.visits.duplicate(true)
	h.visits.erase("mail")
	assert(b.parse_save(b.snapshot()).visits==legacy)
	assert(v.valid({"plan":[24,5],"rooms":{}}))
	assert(not v.valid({"plan":[25,5],"rooms":{}}))
	assert(not v.valid({"plan":[],"rooms":{},"mail":{"85":[1,1,0]}}))
	assert(v.district(0)==22 and v.district(25)==23)
	assert(v.address(-1)=="" and v.district(85)==-1)
	for lang in 2:
		b.locale=lang
		var seen={}
		for id in 85:
			var addr=v.address(id)
			assert(addr and not seen.has(addr))
			seen[addr]=true
			assert(v.district(id) in range(35))
			for field in 8:assert(v.Story.line(id,field)!="")
			assert(v.Story.question(id) and v.Story.answer(id))
		assert(seen.size()==85)
		v.street(23)
		await process_frame
	h.time=1332
	v.door(84)
	v._walk_in(84)
	assert(app.screen=="menu" and h.familiarity[59]==0)
	h.time=1380
	v.door(25)
	assert(v.Neighbours.closing(app.world.schedule,25)<0 and h.familiarity[0]==0)
	h.time=700
	v.door(25)
	assert(v.Neighbours.closing(app.world.schedule,25)<0)
	v._note(25,0)
	v._note(25,1)
	assert(v.Neighbours.card(25)[2]==0)
	assert(b.parse_save(b.snapshot()).visits.mail["25"][2]==0)
	h.hearts.fill(1)
	b.Feelings.migrate()
	for id in 85:
		h.time=1332
		b.enter(v.district(id),false,Vector2(600,551))
		var before=b.Feelings.points(id)
		v.door(id)
		v.door(id)
		assert(v.Neighbours.card(id)[2]==-1)
		assert(b.Feelings.points(id)==before+10)
		assert(h.hearts[id]==2 if id<25 else h.familiarity[id-25]==1)
		v._walk_in(id)
		assert(app.screen=="visit_room")
		var room=app.ui.get_node("VisitRoom").session
		for spot in room.spots:
			assert(room.routes.get_id_path(Vector2i(room.feet),Vector2i(spot.approach)).size()>0)
		if id in [0,25,31,84]:
			await process_frame
			for spot in 4:
				var touch=InputEventScreenTouch.new()
				touch.pressed=true
				touch.position=room.spots[spot].mark*room.SCALE
				room.view._gui_input(touch)
				room._walk(500,Vector2.ZERO)
				assert(room.dialog and room.dialog_spot==spot)
				room._dismiss()
		for spot in [0,1,2,3]:
			assert(v.interact(id,spot,room.closing).saved)
			assert(v.interact(id,spot,room.closing).is_empty())
		assert(v.record(id).story==1)
		room.tap(room.EXIT)
		assert(app.screen=="world")
		if id%5==0:await process_frame
	assert(b.parse_save(b.snapshot()).visits.rooms.size()==85)
	h.day+=1
	b.today=b.calendar(h.day)
	h.time=1332
	app.School.sync_day()
	v.door(84)
	v._walk_in(84)
	assert(v.interact(84,0,1380).saved and v.record(84).story==2)
	app.back_action.call()
	assert(not b.parse_save(b.snapshot()).is_empty())
	h.time=950
	v._book(0,h.day)
	v._enter(0)
	preload("res://quality/travel.gd").arrive(app)
	assert(app.screen=="visit_room")
	app.back_action.call()
	v._cancel(0)
	assert(not h.visits.plan)
	print("NEIGHBOURS_OK 85 homes, 340 interactions, 2 locales, notes, return, booking")
	root.get_node("Music").silence()
	app.playing=false
	app.queue_free()
	await create_timer(.2).timeout
	quit()
