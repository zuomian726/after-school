extends SceneTree

var book
var app
var school

func _initialize():
	if "--demo-test" not in OS.get_cmdline_user_args():
		quit(1)
		return
	call_deferred("run")

func press(label:String):
	for button in app.ui.find_children("*","Button",true,false):
		if button.text==label:
			button.pressed.emit()
			return
	assert(false,"Missing "+label)

func clock_at(minute:int):
	book.hero.time=minute
	school.process_time()
	app.update_hud()

func run():
	book=root.get_node("Book")
	school=load("res://game/school.gd")
	book.reset()
	book.hero.welcome=true
	book.hero.time=445
	app=load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	app.playing=true
	app.school_start()
	app.set_process(false)
	var hud=app.dashboard
	assert(app.clock_rate==1 and book.today.school)
	app._process(2.0)
	assert(is_equal_approx(book.hero.time,446.0))
	assert(hud.lesson.visible and "08:15" in hud.lesson.text and "49 分钟" in hud.lesson.text)
	app.options()
	app._process(35.0)
	assert(book.hero.time==446)
	for rate in 4:
		press(["悠闲","舒缓","轻快","快速"][rate])
		assert(book.settings.get_value("options","clock_rate")==rate)
		app.hud()
		var previous=book.hero.time
		app._process(4.0)
		assert(is_equal_approx(book.hero.time-previous,float([1,2,4,8][rate])))
		app.options()
	press("舒缓")
	app.hud()
	app.chat(0)
	var before=book.hero.time
	app._process(16.0)
	assert(app.screen=="dialog" and before==book.hero.time)
	app.hud()
	book.hero.agenda.last_bell=-1
	clock_at(484)
	assert(hud.lesson_stage==0)
	clock_at(485)
	assert(hud.lesson_stage==1 and book.hero.agenda.last_bell==-1)
	await create_timer(.21).timeout
	clock_at(490)
	assert(root.get_node("Music")._figure==2)
	assert(book.hero.agenda.last_bell==0 and "5 分钟" in hud.lesson.text)
	hud.lesson.pressed.emit()
	assert(app.screen=="menu")
	var active=0
	for label in app.ui.find_children("*","Label",true,false):
		if label.text.begins_with("▶"):active+=1
	assert(active==1)
	app.hud()
	assert(book.parse_save(book.snapshot()).agenda.last_bell==0)
	assert(not hud.lesson.pivot_offset,"A reopened notice must not pulse again")
	book.enter(17,true,Vector2(638,550))
	book.hero.classroom=school.group(-1)
	app.show_world()
	clock_at(495)
	assert("正在上课" in hud.lesson.text and hud.lesson_stage==2)
	hud.lesson.pressed.emit()
	press("听课")
	assert(book.hero.school.marked==[1,0] and book.hero.time==585)
	app.hud()
	assert("13:30" in hud.lesson.text and hud.lesson_stage==0)
	book.enter(23,true,Vector2(640,550))
	app.show_world()
	var notices=0
	var courses={}
	for lang in 2:
		book.locale=lang
		for sample in 15:
			var group=sample%5
			book.rest(7+floori(sample/5.0)*7+group)
			book.hero.group=group
			school.sync_day()
			app.hud()
			assert(book.today.school)
			for period in school.STARTS.size():
				var start=school.STARTS[period]
				var course=school.subject(book.hero.day,group,period)
				courses[course]=true
				clock_at(start-5)
				assert(book.hero.agenda.last_bell==book.hero.day*school.STARTS.size()+period)
				notices+=1
				assert(book.word(school.COURSES[course]) in hud.lesson.text)
				assert(book.clock(start) in hud.lesson.text)
				assert(hud.lesson.get_combined_minimum_size().x<=344)
				clock_at(start)
				assert(hud.lesson.visible and hud.lesson_stage==2)
				assert(hud.lesson.get_combined_minimum_size().x<=344)
				clock_at(school.ENDS[period])
				if period==0:assert("13:30" in hud.lesson.text)
			assert(book.hero.school.marked==[-1,-1])
			assert(not hud.lesson.visible)
	assert(notices==60 and courses.size()==8)
	for day in [12,13,108,book.db.graduation]:
		book.rest(day)
		book.hero.future=0
		school.sync_day()
		app.hud()
		var old_id=book.hero.agenda.last_bell
		clock_at(490)
		assert(not book.today.school and not hud.lesson.visible and old_id==book.hero.agenda.last_bell)
	print("CLOCK + PAUSE + 60 CLASS NOTICES + HOLIDAYS + SAVE PASS")
	await create_timer(.38).timeout
	app._notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
