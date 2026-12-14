extends SceneTree
func _initialize():
	if "--demo-test" not in OS.get_cmdline_user_args():
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://captures"))
	call_deferred("run")
func run():
	assert("--demo-test" in OS.get_cmdline_user_args())
	var b=root.get_node("Book")
	var app=load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	b.hero.welcome=true
	app.playing=true
	app.school_start()
	var nav=app.world.paths
	var rng=RandomNumberGenerator.new()
	rng.seed=17
	for room in 2:
		if room:app.classroom(0)
		var around=0
		var missed=0
		for sample in 750:
			var a=nav.nearest(Vector2(rng.randf_range(0,1280),rng.randf_range(250,690)))
			var c=nav.nearest(Vector2(rng.randf_range(0,1280),rng.randf_range(250,690)))
			var points=nav.route(a,c)
			if points.size()==0:
				missed+=1
				if missed<4:print("missed ",a,c)
				continue
			assert(points[-1]==c)
			if points.size()>1:around+=1
			var start=a
			for pt in points:
				assert(nav.clear_segment(start,pt))
				assert(nav.slide(start,pt)==pt)
				assert(nav.walkable(pt))
				for k in 11:assert(nav.walkable(start.lerp(pt,k*.1)))
				start=pt
		print(room," 750 PATHS ",around," DETOURS ",missed," UNREACHABLE")
		assert(not missed and around>25)
	app.chat(1)
	b.hero.calls["1"]=[int(b.hero.time),17,"personal"]
	var life=app.world.life
	life.caller=1
	life.caller_kind="personal"
	var topic=app.voices._question(1,0)[0]
	assert(life.title(1).contains(topic))
	b.locale=1
	assert(life.title(1).contains(app.voices._question(1,0)[0]))
	b.locale=0
	app.missed_calls()
	var found=false
	for button in app.ui.find_children("*","Button",true,false):
		if button.text.contains(life.title(1)):found=true
	assert(found)
	app.answer_invite(1)
	assert(app.speech.text==app.voices._question(1,0)[1])
	var token=app.voices._ticket(1,false)
	app.voices._later(token,[int(b.hero.time),17,"personal"])
	assert(b.hero.calls.has("1"))
	app.answer_invite(1,true)
	assert(app.remote_chat)
	app.voices._answer(app.voices._ticket(1,true),0,1)
	assert(app.voices.recall(1).size()==1)
	assert(app.voices.recall(2).size()==0)
	b.advance(63)
	b.hero.calls["1"]=[int(b.hero.time),17,"personal"]
	app.world.schedule.refresh()
	assert(app.call_subject(1,"personal").contains(topic))
	app.answer_invite(1,true)
	assert(app.speech.text==app.voices._question(1,1)[1])
	for lang in 2:
		b.locale=lang
		app.options()
		app.credits()
		var licenses=""
		for label in app.ui.find_children("*","Label",true,false):licenses+=label.text
		assert(licenses.contains("Godot Engine") and licenses.contains("OPEN FONT LICENSE"))
	print("ROUTES AND ACTIVE CHAT PASS")
	b.locale=0
	# 2028 is a leap year. September 6 is still sophomore year.
	for day in [0,365,730,731]:
		b.rest(day)
		b.enter(24,false,Vector2(640,436))
		b.hero.time=960
		b.hero.energy=90
		b.hero.money=85
		app.School.sync_day()
		var transit=app.town.transit
		assert(transit._exam_block().is_empty()==(day==731))
		transit.test_result(true,true)
		assert(not transit.state.licensed and b.hero.money==85)
		transit.test_result(true,false)
		assert(transit.state.licensed==(day==731))
		assert(b.hero.money==(73 if day==731 else 85))
	assert(b.save(3))
	var licensed=b.read_save(b.path(3))
	assert(not licensed.is_empty())
	b.restore(licensed)
	assert(app.town.transit.state.licensed)
	print("DRIVING PRACTICE + JUNIOR TEST + SAVE PASS")
	app._notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
