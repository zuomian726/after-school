extends SceneTree
const Travel=preload("res://quality/travel.gd")
var app
var book
var world
var school
var greetings
func _initialize():
	if "--demo-test" not in OS.get_cmdline_user_args():
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://captures"))
	call_deferred("run")

func run():
	assert("--demo-test" in OS.get_cmdline_user_args())
	book=root.get_node("Book")
	book.locale=0
	book.reset()
	school=load("res://game/school.gd")
	greetings=load("res://game/greetings.gd")
	app=load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	world=app.world
	app.playing=true
	book.hero.welcome=true
	app.school_start()
	var offers={}
	for lang in 2:
		book.locale=lang
		for index in 25:
			var lines=greetings.exchange(index,"personal",app.INVITES)
			assert(lines[0].length()>3 and lines[1].length()>2 and lines[2].length()>3)
			offers[greetings.title(index,"personal")]=true
		for kind in greetings.TOPICS:
			var who=25 if kind in ["news","local"] else 1
			assert(not greetings.title(who,kind).is_empty())
			assert(not greetings.exchange(who,kind,app.INVITES)[0].is_empty())
	assert(offers.size()==50)
	book.locale=0
	book.hero.guide=1
	world.life.update(world,1.4)
	assert(world.life.caller==0)
	world.life.update(world,10)
	assert(world.life.caller==-1 and book.hero.calls.has("0"))
	book.save(3)
	var first=book.read_save(book.path(3))
	assert(first.calls["0"][2]=="note")
	app.restore_game(first)
	app.missed_calls()
	app.answer_invite(0,true)
	assert(app.remote_chat and book.hero.calls.is_empty())
	for button in app.ui.find_children("*","Button",true,false):
		if button.text=="看到了。龙还住在那儿吗？":button.pressed.emit()
	assert(book.hero.guide==2 and book.hero.trust[0]>0 and book.hero.notes["0"].size()>=2)
	book.hero.chapter[3]=3
	book.hero.hearts[3]=7
	book.Feelings.migrate()
	book.hero.time=910
	assert(greetings.topic(3,4)=="confess")
	app.partner(3,0)
	assert(greetings.topic(3,4)!="confess")
	print("50 TITLES + MISSED + PHONE + FRIENDSHIP PASS")
	book.hero.visited=range(35)
	for day in [0,1,5,7,23,54,121,232,428,1401,1461]:
		book.rest(day)
		school.sync_day()
		for minute in range(420,1400,5):
			book.hero.time=minute
			world.schedule.refresh()
			for who in 85:
				var state=world.schedule.current[who]
				assert(state.area>=0 and state.area<35)
				if state.task==world.schedule.DayPlan.SCHOOL_RIDE:
					assert(state.room==-4 and state.area==24 and book.today.school and school.is_student(who))
				elif state.room==-4:
					assert(state.task==12 and state.get("shuttle",false) and not state.walking)
				else:assert(state.room in range(-2,5))
				if state.room>=0:assert(state.area==17 and school.group(who)==state.room and school.is_student(who))
				if not book.today.school or not school.is_student(who):continue
				var subject=school.course_at(day,school.group(who),minute)
				if subject>=0:
					assert(state.area==school.destination(subject),"subject at %s %s %s %s"%[day,minute,who,state])
					assert(state.room==(-1 if subject==4 else school.group(who)))
	print("SCHEDULES THROUGH GRADUATION PASS")
	book.reset()
	book.hero.visited=range(35)
	book.rest(14)
	school.sync_day()
	book.hero.time=501
	for who in 25:
		Travel.locate(app,who)
		assert(who in world.neighbors,"lost "+str(who))
	book.hero.time=976
	Travel.street(app,23)
	app.use_object(0)
	assert(book.inside and book.hero.house.floor==1)
	var study_before=book.hero.study
	app.visit(3,true)
	var visit_goal=app.wayfinder.manual
	assert(app.wayfinder.walking and visit_goal.area==23 and visit_goal.room==-1 and visit_goal.floor==0)
	assert(visit_goal.then.is_valid() and book.hero.house.floor==1 and book.hero.study==study_before)
	Travel.arrive(app)
	assert(book.area==23 and book.inside and book.hero.house.floor==0)
	assert(book.pos.distance_to(visit_goal.feet)<=29)
	assert(book.hero.house.visitors==[3,book.hero.day] and book.hero.study==study_before+1)
	assert(3 in world.neighbors and world.schedule.current[3].area==23)
	app.home_floor(1)
	assert(3 not in world.neighbors)
	Travel.locate(app,3)
	assert(3 in world.neighbors and book.hero.house.floor==0)
	print("LOCATE + VISIT PASS")
	var lines={}
	for who in range(25,85):
		if who%15==0:
			book.rest(book.hero.day+1)
			school.sync_day()
		book.hero.time=917
		app.chat(who)
		app.resident_note(who)
		lines[app.speech.text]=true
		var target=app.People.Resident.place(who)
		Travel.street(app,(target+1)%35)
		app.resident_return(who)
		assert(book.hero.favors[who-25]==1)
		Travel.street(app,target)
		app.resident_return(who)
		assert(book.hero.favors[who-25]==2)
		lines[app.speech.text]=true
		var cash=book.hero.money
		app.resident_return(who)
		assert(book.hero.money==cash)
		await process_frame
	app.town_requests()
	assert(lines.size()==120)
	book.save(3)
	assert(book.read_save(book.path(3)).favors.count(2)==60)
	print("ALL 60 TOWN STORIES + 120 LINES + SAVE PASS")
	root.get_node("Music").silence()
	await create_timer(.25).timeout
	quit()
