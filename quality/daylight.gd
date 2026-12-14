extends SceneTree

var app
var book
var palette

func _initialize():
	if "--demo-test" not in OS.get_cmdline_user_args():
		quit(1)
		return
	call_deferred("run")

func sample(area:int,inside:bool,minute:int,kind:int,room:int=-1):
	book.enter(area,inside,Vector2(637,509))
	book.hero.time=minute
	book.today.weather=kind
	if room==62:book.hero.classroom=0
	if room==61:book.hero.house.floor=1
	app.School.sync_day()
	app.world.scenery.reset()
	app.show_world()
	app.world.active=false
	app.world.queue_redraw()
	await process_frame
	await process_frame
	assert(app.world.scenery.air==(not inside or app.world.scenery.room in [5,6,7,14]))
	assert(app.world.scenery.active.material.get_shader_parameter("sky")==app.world.scenery.climate)
	assert(app.world.scenery.active.material.get_shader_parameter("sun") is Vector4)
	assert(app.world.modulate==Color.WHITE and app.ui.modulate==Color.WHITE)

func capture(label:String):
	if DisplayServer.get_name()=="headless":return
	await create_timer(0.4).timeout
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://daylight_"+label+".png")

func run():
	book=root.get_node("Book")
	palette=load("res://game/scenery_palette.gd")
	for month in [1,4,7,10]:
		for kind in 6:
			var previous:Vector4=palette.daylight(month,14,0,kind)
			for minute in range(1,1441):
				var current:Vector4=palette.daylight(month,14,minute,kind)
				assert(previous.distance_to(current)<0.032)
				assert(current.x>=0 and current.x<=1)
				if minute==720:assert(current.x==0.0)
				if minute==1380:assert(current.x==1.0)
				previous=current
	book.reset()
	app=load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	app.playing=true
	book.rest(5)
	if DisplayServer.get_name()=="headless":
		for area in 35:
			book.hero.day=[5,110,221,307][area%4]
			book.today=book.calendar(book.hero.day)
			await sample(area,false,[420,750,1120,1365][area%4],area%6)
			await sample(area,true,[420,750,1120,1365][(area+2)%4],(area+3)%6)
	book.rest(5)
	for minute in [420,750,1110,1365]:
		await sample(26,false,minute,0)
		assert(palette.outdoor_modulate().a==1.0)
		await capture(str(minute))
	app.world.active=true
	book.hero.time=720
	app.world.queue_redraw()
	await process_frame
	await process_frame
	assert(app.world.scenery.climate.x>0.0 and app.world.scenery.climate.x<1.0)
	app.world.position=Vector2(-135,68)
	book.hero.trails[4]=3
	await sample(15,false,1365,3)
	await capture("rain")
	app.world.position=Vector2.ZERO
	book.rest(110)
	await sample(17,false,1320,5)
	await capture("snow")
	for room in [60,61,62]:
		book.hero.house.light=room!=60
		await sample(17 if room==62 else 23,true,1350,5,room)
		await capture(str(room))
	var visit=load("res://game/visits_room.gd").new()
	book.hero.visits.plan=[1,int(book.hero.day)]
	var page=app.visits.record(1)
	page.day=book.hero.day
	book.hero.visits.rooms["1"]=page
	if "_guest" in app.visits:app.visits.set("_guest",1)
	visit.setup(app,app.visits,1,1439,true)
	assert(visit._live())
	await process_frame
	await process_frame
	assert(visit.view.draw.get_connections().size()>=2)
	await capture("visit")
	app.clear("done")
	root.get_node("Music").silence()
	await create_timer(0.3).timeout
	print("DAYLIGHT PASS ",DisplayServer.get_name())
	quit()
