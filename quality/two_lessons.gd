extends SceneTree

var book
var school

# Isolate travel time from the lesson test. Pass --live-route to exercise
# the shared navigator's update loop at the same arrival coordinates.
class RouteProbe:
	var manual={}
	func go(area:int,room:int,who:int,then:Callable):
		assert(who==-1)
		manual={"area":area,"room":room,"then":then}
	func cancel():manual={}
	func mount():pass
	func follow():pass
	func draw():pass
	func arrive():
		var callback=manual.then
		cancel()
		callback.call()

func _initialize():
	if "--demo-test" not in OS.get_cmdline_user_args() or DisplayServer.get_name()!="headless":
		quit(1)
		return
	create_timer(15.0).timeout.connect(quit.bind(1))
	run.call_deferred()

func start(day:int=0):
	book.reset()
	book.hero.day=day
	book.today=book.calendar(day)
	book.hero.time=420
	school.sync_day()

func run():
	book=root.get_node("Book")
	school=load("res://game/school.gd")
	start()
	assert(school.STARTS==[495,810] and school.ENDS==[585,900])
	var music=root.get_node("Music")
	music.scene(music.Score.CAMPUS)
	for t in [495,545,555,585,665,735,810,900]:
		book.hero.time=t-1
		music._refresh()
		music._figure=-1
		music._cooldown+=1
		book.hero.time=t
		music._refresh()
		assert((music._figure==1)==(t in [495,585,810,900]),str("bell ",t))
	var plan=load("res://game/routes_day.gd").new()
	var students=0
	for i in 85:
		if not school.is_student(i):continue
		students+=1
		var section=school.group(i)
		var entries=plan.build(i)
		var lessons=0
		var prior=-1
		for stop in entries:
			assert(stop[0]>prior)
			prior=stop[0]
			if stop[0] in school.STARTS:
				var course=school.course_at(0,section,stop[0])
				assert(stop[1]==school.destination(course) and stop[2]==(4 if course==4 else 2))
				lessons+=1
			elif stop[0]>=585 and stop[0]<810:assert(stop[2] not in [2,4])
		assert(lessons==2)
	assert(students==55)
	for t in [494,495,584,585,809,810,899,900]:
		assert(school.period_at(t)==(0 if 495<=t and t<585 else 1 if 810<=t and t<900 else -1))
	print("Bells + student plans PASS")
	start()
	assert(school.attend(0,1) and book.hero.time==585 and school.next_period()==1)
	assert(not school.attend(0,2) and not school.attend(2,2))
	assert(school.attend(1,1) and book.hero.time==900 and school.next_period()==-1)
	assert(school.projected()==60 and book.hero.school.periods==2)
	start()
	book.hero.time=515
	assert(school.process_time() and school.catch_up())
	assert(book.hero.missed==0 and book.hero.school.periods==1)
	book.hero.time=900
	school.process_time()
	school.process_time()
	assert(book.hero.missed==1 and book.hero.school.periods==2)
	assert(school.tutor(school.subject(0,school.group(-1),1)) and book.hero.missed==0)
	for day in [5,6,108,book.db.graduation]:
		start(day)
		book.hero.time=1439
		assert(not book.today.school and not school.process_time() and school.next_period()==-1)
		assert(book.hero.school.periods==0 and book.hero.missed==0 and not school.attend(0,1))
	start()
	var legacy=JSON.parse_string(book.snapshot())
	legacy.school.marked=[-1,2,1,0,-1,0]
	legacy.school.checks=[0,1,4,5]
	legacy.school.pending=4
	legacy.school.grades={"0":48}
	legacy.agenda.appointment=[0,2,5]
	legacy.agenda.last_bell=5
	var parsed=book.parse_save(JSON.stringify(legacy))
	assert(parsed.school.marked==[2,-1] and parsed.school.checks==[0,1] and parsed.school.pending==1)
	assert(parsed.agenda.appointment==[0,2,1] and parsed.agenda.last_bell==1)
	assert(parsed.school.grades["0"]==48 and not book.parse_save(JSON.stringify(parsed)).is_empty())
	parsed.school.pending=2
	assert(book.parse_save(JSON.stringify(parsed)).is_empty())
	print("Attendance + holidays + migration PASS")
	start()
	var days=0
	for day in book.db.graduation:
		book.hero.day=day
		book.today=book.calendar(day)
		book.hero.time=1439
		school.process_time()
		if book.today.school:days+=1
		assert(book.hero.missed==2*days)
		if school.exam_day(day)>=0:assert(book.hero.school.grades.has(str(4*book.today.grade+school.exam_day(day))))
	assert(book.hero.school.grades.size()==16 and school.active_cost()==6)
	assert(not school.retake("0"))
	book.hero.time=900
	assert(school.retake("1") and book.hero.time==960 and not school.retake("1"))
	assert(book.hero.school.retakes["1"]==22 and book.hero.school.grades["1"]==60)
	assert(not book.parse_save(book.snapshot()).is_empty())
	for n in range(3,16,2):assert(school.retake(str(n)))
	assert(school.active_cost()==4)
	assert(load("res://game/main.gd").can_instantiate())
	start()
	var app=load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	var live="--live-route" in OS.get_cmdline_user_args()
	if not live:app.wayfinder=RouteProbe.new()
	app.set_process(false)
	app.playing=true
	book.hero.welcome=true
	book.hero.group=1
	book.enter(17,true,Vector2(515,436))
	app.show_world()
	for minute in [584,585,665,809,899,900]:
		book.hero.time=minute
		assert(app.world.life.hour_key(0)=="0:"+str(0 if minute<585 else 1 if minute<900 else 2))
	for minute in [495,584,585,730,810,899]:
		book.hero.time=minute
		app.world.schedule.refresh()
		for i in 85:
			if not school.is_student(i):continue
			var state=app.world.schedule.current[i]
			var course=school.course_at(0,school.group(i),minute)
			if course<0:assert(state.task not in [2,4])
			else:
				assert(state.area==school.destination(course) and state.room==(-1 if course==4 else school.group(i)),str([minute,i,state]))
				assert(state.task==(4 if course==4 else 2))
	book.hero.time=485
	for locale in 2:
		book.locale=locale
		for section in 5:
			app.classes(section)
			await process_frame
			await process_frame
			for button in app.panel_root.find_children("*","Button",true,false):
				var box=button.get_global_rect()
				assert(box.position.x>=0 and box.end.x<=1280 and box.size.y>=44,str([button.text,box]))
		app.years._timetable(app.panel("School",app.hud))
	app.classes()
	app.take_class(0,1)
	assert(app.wayfinder.manual.area==17 and app.wayfinder.manual.room==1 and book.hero.study==0)
	book.pos=Vector2(953,431)
	if live:
		if app.has_node("DoorTransition"):await create_timer(.45).timeout
		app.wayfinder.update()
		if app.has_node("DoorTransition"):await create_timer(.45).timeout
		app.wayfinder.update()
	else:
		app.classroom(1)
		app.wayfinder.arrive()
	assert(book.hero.classroom==1 and book.hero.time==585 and book.hero.school.marked==[1,0])
	app.classes()
	app.take_class(1,2)
	assert(app.wayfinder.manual.area==18 and app.wayfinder.manual.room==-1 and book.hero.time==585)
	book.enter(18,true,Vector2(636,550))
	if live:
		if app.has_node("DoorTransition"):await create_timer(.45).timeout
		app.wayfinder.update()
	else:app.wayfinder.arrive()
	assert(book.hero.time==900 and book.hero.school.marked==[1,2])
	app.wayfinder.cancel()
	print("Live schedule + EN/ZH controls + classroom and PE arrivals PASS, live navigator = ",live)
	var stream=app.network.stream
	for section in 5:
		start()
		book.hero.group=section
		var morning=school.subject(0,section,0)
		var afternoon=school.subject(0,section,1)
		assert(morning not in stream._subjects() and afternoon not in stream._subjects())
		assert(school.attend(0,1))
		assert(morning in stream._subjects() and afternoon not in stream._subjects())
		assert(stream.available(1).size()==1)
		book.hero.time=586
		assert(stream.available(1).front()[6]==morning)
		assert(school.attend(1,2))
		assert(morning in stream._subjects() and afternoon in stream._subjects())
		book.hero.time=905
		assert(stream.available(1).front()[6]==afternoon)
		book.hero.time=1439
		assert(stream.available(1).size()==5)
		for channel in 7:
			for msg in stream.available(channel):
				assert(school.period_at(msg[2])==-1 and school.period_at(msg[2]+2)==-1)
	start()
	var legacy_post=[0,11,546,0,1,0,3,1,549]
	book.hero.network.posts.append(legacy_post)
	book.hero.time=550
	assert(stream.available(1).front()==legacy_post)
	book.hero.time=590
	assert(stream.available(1).count(legacy_post)==1)
	for pair in [[494,494],[495,587],[584,587],[585,585],[809,809],[810,902],[899,902],[900,900]]:
		var post=[0,10,426,0,1,0,3,0,pair[0]-19]
		assert(stream._due(post)==pair[1])
		post[0]=5
		assert(stream._due(post)==5*1440+pair[0])
	assert(not book.parse_save(book.snapshot()).is_empty())
	print("Class posts + saved threads + school and weekend replies PASS")
	start()
	assert(school.attend(0,1))
	app.sleep_until(7)
	assert(book.hero.day==7 and book.hero.time==420 and book.hero.missed==9)
	assert(book.hero.school.checks.is_empty() and book.hero.school.marked==[0,0])
	assert(book.hero.school.periods==10 and book.hero.school.meetings==0)
	app.sleep_until(99)
	assert(school.exam_day(99)==1 and book.hero.school.grades.keys()==["0"])
	assert(stream.available(1).is_empty())
	book.hero.time=426
	assert(stream.available(1).front()[6]==24)
	app.sleep_until(108)
	assert(not book.today.school and book.hero.school.grades.size()==2)
	var misses=book.hero.missed
	app.sleep_until(118)
	assert(book.hero.missed==misses and book.hero.school.grades.size()==2)
	assert(book.hero.school.periods==0 and not book.parse_save(book.snapshot()).is_empty())
	assert(root.get_node("Relay").requests==0)
	print("Sleep across weekend, midterm, final and winter break PASS")
	var stream_ref=weakref(stream)
	stream=null
	app.playing=false
	music.silence()
	app.queue_free()
	await process_frame
	await create_timer(.4).timeout
	assert(stream_ref.get_ref()==null)
	print("TWO LESSONS PASS · ",days," school days · 16 exams · 8 retakes")
	quit()
