extends SceneTree

var app
var book
var transit
var street
var coach

func _initialize():
	if "--demo-test" not in OS.get_cmdline_user_args():
		quit(1)
		return
	call_deferred("_run")

func _node(id:String):
	return app.ui.find_child(id,true,false)

func _spawn(area:int,minute:int):
	book.enter(area,false,coach.FEET[area])
	book.hero.time=minute
	app.show_world()

func _run():
	book=root.get_node("Book")
	book.reset()
	book.move_in()
	book.locale=0
	book.hero.name="Maple"
	app=load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	app.playing=true
	app.set_process(false)
	app.School.sync_day()
	transit=app.town.transit
	street=app.street_life
	coach=load("res://game/school_bus.gd")
	assert(transit.MORNING==[430,450,470,480] and transit.EVENING==[905,935,980,1035,1090])
	assert(transit.departures(24)[0]==[433,17,4] and transit.departures(24)[4]==[909,23,3])
	assert(transit.departures(23).back()[0]+7<app.School.STARTS[0])
	assert(transit.EVENING[0]>=app.School.ENDS.back())
	var h=book.hero
	h.time=430
	app.show_world()
	assert(not transit.at_stop())
	transit.bus(app.hud)
	assert(not _node("BusBoard") and not _node("BusWait"))
	transit._board(23,[430,17,7])
	assert(h.town.rides==0 and book.inside and app.screen!="bus")
	book.enter(23,false,app.world.passages.return_to(23))
	h.time=435
	app.show_world()
	assert(not transit.at_stop())
	transit._wait(23,[450,17,7])
	assert(h.time==435)
	assert(street.morning.text=="校车  07:30  ›")
	street.morning.pressed.emit()
	assert(street.intent==street.STOP)
	for frame in 180:
		if _node("BusWait"):break
		await process_frame
	assert(transit.at_stop() and _node("BusWait"))
	_node("BusWait").pressed.emit()
	assert(app.screen=="bus" and h.time==450 and h.town.rides==0)
	await create_timer(1.15).timeout
	assert(_node("BusBoard") and transit.at_stop())
	_node("BusBoard").pressed.emit()
	assert(app.screen=="bus")
	await create_timer(1.15).timeout
	assert(book.area==17 and h.time==457 and h.town.rides==1 and transit.at_stop())
	assert(app.screen=="dialog")
	h.welcome=true
	book.locale=1
	_spawn(17,905)
	assert(street.nearest()=="Bus stop")
	assert(street.use_nearest() and _node("BusBoard"))
	transit._board(17,[905,24,4])
	await create_timer(1.12).timeout
	assert(book.area==24 and h.time==909 and h.town.rides==2)
	assert(street.tap(coach.sign_point(24)) and _node("BusBoard"))
	var stale=_node("BusBoard")
	h.time=910
	stale.pressed.emit()
	assert(app.screen!="bus" and h.town.rides==2)
	transit.bus(app.hud)
	assert(_node("BusWait"))
	_node("BusWait").pressed.emit()
	await create_timer(1.12).timeout
	assert(h.time==939 and _node("BusBoard"))
	_node("BusBoard").pressed.emit()
	await create_timer(1.12).timeout
	assert(book.area==23 and h.time==942 and h.town.rides==3)
	_spawn(24,1095)
	transit.bus(app.hud)
	assert(not _node("BusWait") and not _node("BusBoard"))
	_spawn(24,433)
	transit.bus(app.hud)
	assert(_node("BusBoard"))
	book.pos=Vector2(200,502)
	_node("BusBoard").pressed.emit()
	assert(h.town.rides==3 and app.screen!="bus")
	book.rest(5)
	assert(not book.today.school)
	_spawn(23,430)
	transit.bus(app.hud)
	assert(transit.departures(23).is_empty() and not _node("BusBoard"))
	assert(book.parse_save(book.snapshot()) and root.get_node("Relay").requests==0)
	app.title()
	root.get_node("Music").silence()
	await create_timer(.3).timeout
	print("BUS STOP PASS")
	quit()
