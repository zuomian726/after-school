extends SceneTree
var app

func _initialize():
	if "--demo-test" not in OS.get_cmdline_user_args():
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://captures"))
	call_deferred("verify")

func verify():
	assert("--demo-test" in OS.get_cmdline_user_args())
	var book=root.get_node("Book")
	book.reset()
	book.settings.set_value("options","stick",true)
	book.locale=0
	app=load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	app.playing=true
	book.hero.guide=1
	book.hero.welcome=true
	app.school_start()
	for level in 3:
		book.hero.controlSize=level
		app.hud()
		var stick=app.ui.get_child(-1)
		var event=InputEventScreenTouch.new()
		event.index=0
		event.pressed=true
		event.position=stick.position+stick.size*Vector2(.9,.65)
		var start=book.pos
		stick._input(event)
		assert(app.world.analog.x>.82 and app.world.analog.y>0)
		app.world._process(.12)
		assert(book.pos.distance_to(start)>26)
		event.pressed=false
		stick._input(event)
		assert(app.world.analog==Vector2.ZERO)
		book.pos=start
		await process_frame
	await create_timer(1.8).timeout
	assert(app.world.life.caller==0)
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(ProjectSettings.globalize_path("user://captures/touch.png"))
	app.prompt.pressed.emit()
	assert(app.screen=="dialog" and app.speaker==0)
	book.save(3)
	assert(book.read_save(book.path(3)).controlSize==2)
	print("3 STICK SIZES + DIAGONAL + RELEASE + REPLY + SAVE PASS")
	app.hud()
	app.set_process(false)
	book.hero.guide=0
	book.hero.time=1033
	book.enter(17,true,Vector2(540,430))
	app.show_world()
	var world=app.world
	world.life.next_call=INF
	assert(world.objects[0]==app.decor.DOOR.get_center())
	assert(world._prop_hit(0,app.decor.MARK))
	for x in [250,358]:assert(not world._prop_hit(0,Vector2(x,231)))
	world.point_to(Vector2(306,194))
	assert(book.hero.guide==1 and app.screen=="dialog")
	app.hud()
	for y in [148,245,355]:
		world.point_to(Vector2(306,y))
		assert(app.screen=="menu" and app.back_action==app.hud)
		app.hud()
	book.pos=Vector2(308,421)
	app.update_hud()
	assert(app.decor.by_locker() and "17" in app.prompt.text)
	app.prompt.pressed.emit()
	assert(app.screen=="menu")
	print("LOCKER 17 TOUCH + GUIDE + NEARBY PASS")
	root.get_node("Music").silence()
	await create_timer(.25).timeout
	quit()
