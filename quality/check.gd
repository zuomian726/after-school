extends SceneTree

var app
var book
var directory:String

const Travel=preload("res://quality/travel.gd")

func _initialize():
	if "--demo-test" not in OS.get_cmdline_user_args():
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://captures"))
	call_deferred("run")

func shot(label:String):
	await create_timer(.49).timeout
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(directory+label+".png")
	print("checked: ",label)

func run():
	book=root.get_node("Book")
	directory=ProjectSettings.globalize_path("user://captures/")
	app=load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	if "--exams-only" in OS.get_cmdline_user_args():
		app.playing=true
		app.set_process(false)
		await exam_tests()
		app._notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
		return
	await shot("title")
	app.cutscene(0)
	await shot("cinema")
	app.enroll()
	await shot("enroll")
	app.playing=true
	app.school_start()
	await shot("hello")
	var seen={}
	for mood in 12:
		app.expression.mood=mood
		app.expression.update_face()
		seen[app.expression.image.region.position]=true
	assert(seen.size()==12)
	app.expression.mood=3
	app.hud()
	await shot("campus")
	app.use_object(0)
	await shot("hall")
	app.use_object(0)
	await shot("locker")
	app.classes()
	await shot("classes")
	book.enter(17,true,Vector2(953,431))
	app.classroom(app.School.group(-1))
	app.take_class(0,2)
	assert(book.hero.study==1 and book.hero.time==585 and book.hero.school.marked==[2,0])
	app.leave_room()
	app.take_class(1,0)
	app.elapse(20)
	assert(book.hero.school.meetings==1)
	await shot("teacher")
	book.hero.school.pending=-1
	app.town_map()
	await shot("map")
	Travel.street(app,18)
	await shot("gym")
	app.activities()
	await shot("clubs")
	app.play(0,0)
	await shot("basket")
	app.hud()
	for sport in 5:
		for mode in 4:
			book.hero.energy=100
			app.play(sport,mode)
			if mode!=3:
				var court=app.ui.get_child(0)
				court.active=true
				for tick in 2100:
					if not court.is_inside_tree():break
					if tick%10==0:court.act(0)
					court._process(.1)
			assert(app.screen=="dialog")
			await process_frame
		print("sport ",sport," complete")
	assert(book.hero.matches==15)
	for who in 85:
		app.chat(who)
		await process_frame
		if who<25:
			app.story(who)
			await process_frame
	app.chat(0)
	app.respond(0,1)
	app.give(0,0)
	app.partner(0,0)
	assert(book.hero.platonic[0])
	app.phone()
	await shot("phone")
	book.hero.visited=range(35)
	book.hero.day=12
	book.hero.time=925
	book.today=book.calendar(12)
	app.School.sync_day()
	for area in 35:
		Travel.street(app,area)
		assert(book.area==area)
		await process_frame
		app.use_object(0)
		assert(book.inside and app.world.objects.size()==(9 if area==23 else 3),"Interior "+str(area)+" count "+str(app.world.objects.size())+" inside "+str(book.inside))
		await process_frame
		if area==23:
			assert(book.hero.house.floor==1)
			for index in range(10,19):
				if index!=17:app.use_object(index)
			app.home_floor(0)
			assert(app.world.objects.size()==9)
		for index in app.world.objects.size():app.use_object(index)
		app.leave_room()
		assert(not book.inside)
		await process_frame
	app.sleep_until(book.db.graduation)
	await shot("graduate")
	book.hero.future=0
	book.save(2)
	var saved=book.read_save(book.path(2))
	assert(not saved.is_empty())
	book.restore(saved)
	assert(book.hero.future==0 and book.hero.platonic[0] and book.today.grade==4)
	app.saves()
	await shot("saves")
	app.school_start()
	await shot("alumni")
	print("NATIVE RUN COMPLETE")
	await exam_tests()
	await click_tests()

func exam_tests():
	var school=load("res://game/school.gd")
	var marks=[]
	for effort in 3:
		book.reset()
		school.sync_day()
		for day in 53:
			book.rest(day)
			school.sync_day()
			if not book.today.school:continue
			for period in school.STARTS.size():
				assert(school.attend(period,effort))
			assert(book.hero.school.marked.size()==2 and school.next_period()==-1)
			book.hero.time=920
			school.process_time()
		marks.append(book.hero.school.grades["0"])
	print("grades ",marks)
	assert(marks==[22,60,98])
	var all_courses={}
	for section in 5:
		var lessons=[]
		for period in school.STARTS.size():lessons.append(school.subject(0,section,period))
		assert(lessons.size()==2 and lessons[0]!=lessons[1])
		all_courses[str(lessons)]=true
	assert(all_courses.size()==5)
	book.reset()
	school.sync_day()
	school.attend(0,0)
	book.hero.time=517
	book.enter(12,false,Vector2(520,366))
	assert(not school.process_time())
	app.sleep_until(book.db.graduation)
	print("graduation tests: ",book.hero.school.grades.size()," grades")
	assert(book.hero.school.grades.size()==16)
	book.hero.future=2
	app.school_start()
	Travel.street(app,17)
	app.classes()
	await shot("finalreport")
	print("EXAMS + TIMETABLE PASS")

func click_tests():
	app.title()
	book.locale=0
	await push_label("新的学期")
	await push_label("跳过片头")
	await push_label("马尾")
	await push_label("C")
	await push_label("在新家醒来")
	assert(book.area==23 and book.inside and book.hero.house.floor==0)
	await walk_click("整理搬家箱  ›",23,-1,Vector2(1136,421))
	assert(book.hero.props.has("unpacked") and book.hero.house.floor==0)
	await walk_click("下楼",23,-1,Vector2(1018,530))
	assert(book.hero.house.floor==1)
	await walk_click("吃早餐  ›",23,-1,Vector2(343,324))
	assert(book.Home.today("breakfast"))
	await push_label("继续探索")
	await walk_click("离开",23,-1,Vector2(652,603))
	assert(not book.inside and book.area==23)
	await push_label("校车  07:30  ›")
	for frame in 540:
		if app.ui.find_child("BusWait",true,false):break
		await process_frame
	assert(app.town.transit.at_stop() and book.area==23)
	await push_label("等下一班")
	for frame in 300:
		if app.ui.find_child("BusBoard",true,false):break
		await process_frame
	assert(int(book.hero.time)==450 and book.area==23)
	await push_label("上车")
	for frame in 300:
		if book.area==17:break
		await process_frame
	assert(book.area==17 and app.screen=="dialog")
	assert(book.hero.look.style==2 and book.hero.group==2)
	await push_label("展开互动")
	await push_label("一起聊聊")
	await push_label("返回")
	await walk_click("进入",17,-2,app.world.passages.return_to(17))
	assert(book.inside and book.area==17)
	await push_label("课表")
	await walk_click("听课",17,2,Vector2.INF)
	assert(book.hero.classroom==2 and book.hero.school.marked==[1,0])
	await push_label("课间走走")
	await push_label("手机")
	await push_label("存档")
	await push_label("保存",1)
	var previous=book.read_save(book.path(1))
	assert(previous.study==1 and previous.group==2 and previous.school.marked==[1,0])
	app.title()
	await push_label("读取存档")
	await push_label("读取",1)
	assert(book.hero.group==2 and book.hero.look.style==2 and book.hero.school.marked==previous.school.marked)
	print("CLICK TEST PASS")
	var old=book.db.initial.duplicate(true)
	old.erase("school")
	old.erase("guide")
	old.erase("recollections")
	var path=book.path(8)
	var file=FileAccess.open(path,FileAccess.WRITE)
	file.store_string(JSON.stringify(old))
	file.close()
	var migrated=book.read_save(path)
	assert(not migrated.is_empty())
	app.restore_game(migrated)
	assert(book.hero.version==2 and book.hero.recollections.size()==85)
	print("MIGRATION PASS")
	root.get_node("Music").silence()
	await create_timer(.2).timeout
	quit()

func walk_click(label:String,area:int,room:int,feet:Vector2):
	await push_label(label)
	var nav=app.wayfinder
	if room>=0:assert(nav.walking and book.hero.school.marked==[0,0])
	if nav.walking:
		assert(nav.manual.area==area and nav.manual.room==room and nav.manual.feet==feet,str([label,nav.manual]))
	for frame in 600:
		if not nav.walking and not app.has_node("DoorTransition"):break
		await process_frame
	assert(not nav.walking and nav.manual.is_empty(),str([label,book.area,book.pos,nav.target_scene]))

func push_label(label:String,slot:int=-1):
	for node in app.ui.find_children("*","Button",true,false):
		if (node.text==label or node.accessibility_name==label) and node.is_visible_in_tree() and not node.disabled:
			if slot>=0:
				var matched=false
				for caption in node.get_parent().find_children("*","Label",true,false):
					if caption.text.begins_with("存档 #%d "%slot):matched=true
				if not matched:continue
			node.pressed.emit()
			await process_frame
			return
	print("Missing: ",label)
	assert(false)
