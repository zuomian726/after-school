extends SceneTree
var b
var app
var w
var path:String
func _initialize():
	if "--demo-test" not in OS.get_cmdline_user_args():
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://captures"))
	call_deferred("run")

func snap(key:String,delay:float=.42):
	await create_timer(delay).timeout
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path+"story-"+key+".png")
	print("SCREEN ",key," ",app.screen)
	for btn in app.ui.find_children("*","Button",true,false):
		if not btn.is_visible_in_tree():continue
		var r=btn.get_global_rect()
		if r.position.x< -1 or r.end.x>1282:push_error("OVERFLOW "+key+" "+btn.text+str(r))

func run():
	assert("--demo-test" in OS.get_cmdline_user_args())
	b=root.get_node("Book")
	path=ProjectSettings.globalize_path("user://captures/")
	b.locale=0
	b.reset()
	app=load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	w=app.world
	await snap("cover")
	app.cutscene(0)
	await snap("cut1",.86)
	app.cutscene(1)
	await snap("cut2",4.7)
	app.cutscene(2)
	await snap("cut3",.74)
	app.enroll()
	b.hero.look.hair=1
	b.hero.look.style=2
	b.hero.look.skin=2
	b.hero.look.long=true
	b.hero.pet=1
	await snap("enroll")
	app.playing=true
	app.school_start()
	await snap("hello")
	app.hud()
	await snap("school",1.44)
	b.hero.guide=3
	b.hero.hearts.fill(5)
	b.Feelings.migrate()
	b.hero.met.fill(true)
	b.hero.visited=range(35)
	b.rest(19)
	b.enter(17,false,Vector2(640,451))
	b.hero.time=840
	app.School.sync_day()
	app.show_world()
	var count=0
	for area in 35:
		b.area=area
		for d in [Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN]:
			var diff=d*.07
			var point=Vector2(640,539)+d*1800
			var other=area+int(d.x+7*d.y)
			var valid=other>=0 and other<35 and not (d.x and absi(other%7-area%7)!=1)
			var at=w.restrict(point)
			var exit_id=w.exit_at(at,diff)
			assert(exit_id==(other if valid else -1),"Gate %s %s %s"%[area,d,at])
			if valid:
				count+=1
				b.pos=at
				var dest=w.scenery.arrival(other,Vector2(640,444))
				b.area=other
				assert(w.exit_at(dest,-diff)==-1)
				assert(dest.is_equal_approx(w.restrict(dest)),"Illegal arrival %s %s %s"%[area,other,dest])
				b.area=area
	print(count," MAP EDGES PASS")
	b.enter(16,false,Vector2(1919.99,538))
	app.show_world()
	w.analog=Vector2.RIGHT*.3
	w._process(.001)
	assert(b.area==17)
	await snap("walk")
	app.chat(0)
	app.voices._ask(app.voices._ticket(0,false),0)
	await snap("ask")
	app.voices._answer(app.voices._ticket(0,false),0,0)
	await snap("answer")
	b.advance(63)
	app.chat(0)
	assert(app.voices._next(0)==1)
	if app.speech.text!=app.voices._question(0,1)[1]:
		var clicked=false
		for button in app.ui.find_children("*","Button",true,false):
			if button.text.begins_with("接着聊"):
				button.pressed.emit()
				clicked=true
				break
		assert(clicked)
	await snap("follow")
	assert(app.speech.text==app.voices._question(0,1)[1])
	app.voices._answer(app.voices._ticket(0,false),1,0)
	assert(app.voices.recall(0).size()==2)
	app.history(0)
	await snap("history")
	app.chat(0)
	app.story(0)
	await snap("chapter")
	var row=app.panel_root.find_children("*","Button",true,false)
	row[-1].pressed.emit()
	await snap("respond")
	app.panel_root.find_children("*","Button",true,false)[-1].pressed.emit()
	assert(b.hero.chapter[0]==1)
	for i in [35,78,84]:
		app.chat(i)
		await snap("local%d"%i)
		app.dashboard.itinerary(i)
		await snap("schedule%d"%i)
	app.chat(1)
	app.story(1)
	await snap("chapter2")
	b.hero.time=950
	app.hud()
	for i in [0,7,19]:
		b.hero.time=950
		app.visits._book(i,b.hero.day)
		app.visits._enter(i)
		preload("res://quality/travel.gd").arrive(app)
		assert(app.screen=="visit_room")
		await snap("visit%d"%i,.7)
		var room_view=app.ui.get_node("VisitRoom")
		assert(room_view.session.exit_sign.is_visible_in_tree())
		if i==0:
			room_view.session.feet=Vector2(160,151)
			assert(room_view.session.key(KEY_E))
		elif i==7:room_view.session.tap(Vector2(641,616))
		else:app.back_action.call()
		assert(app.screen=="world")
		app.visits._cancel(i)
	b.hero.time=1103
	b.enter(23,true,Vector2(620,545))
	b.hero.house.floor=1
	app.show_world()
	await snap("family",1.1)
	app.family_dialog(1,"我最怕你跟爸爸一样，嘴上说着没事，回房间才偷偷难过。",true)
	await snap("kin")
	app.family_dialog(2,"猜猜谁把奖杯擦亮了！",false)
	await snap("sister")
	app.hud()
	await process_frame
	assert(b.save(6))
	var raw=b.snapshot()
	var saved=b.parse_save(raw)
	assert(not saved.is_empty())
	for change in [{"future":9},{"area":"x"},{"day":.5},{"px":-3},{"notes":{"0":5}},{"chapter":[-1]},{"family":[2,"oops",1]},{"friendOnly":"no"},{"visits":[]},{"voices":{}},{"chapters":[]},{"inside":4},{"club":1.5},{"props":{"0":[]}},{"pet":7}]:
		var bad=saved.duplicate(true)
		bad.merge(change,true)
		assert(b.parse_save(JSON.stringify(bad)).is_empty(),str(change))
	assert(b.parse_save("{broken").is_empty())
	b.restore(saved)
	assert(b.hero.chapter[0]==1 and b.hero.visits.rooms.size()==3 and b.hero.voices.people["0"].size()==2)
	assert(b.hero.look.style==2 and b.hero.look.skin==2 and b.hero.look.long)
	print("VISITS CHAPTERS VOICES 16 INVALID IMPORTS + RESTORE PASS")
	app._notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
