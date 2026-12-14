extends SceneTree
var app
var book

func _initialize():
	if "--demo-test" not in OS.get_cmdline_user_args():
		quit(1)
		return
	run.call_deferred()

func tap(key:String):
	var b=app.ui.find_child(key,true,false)
	assert(b and b.visible and not b.disabled,key)
	b.pressed.emit()

func run():
	book=root.get_node("Book")
	book.reset()
	book.option("ai_dialogue",false)
	book.hero.welcome=true
	book.hero.time=1035
	app=load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	app.playing=true
	app.set_process(false)
	app.world.set_process(false)
	app.School.sync_day()
	app.show_world()
	var h=book.hero
	var energy=h.energy
	var game=app.dispute
	h.dispute.hp=15
	game.start(15)
	tap("DisputePlay")
	game.court.clock=0
	tap("Shove")
	assert(book.area==17 and book.inside and book.pos==app.clinic.FEET)
	assert(h.dispute.hp==0 and not h.dispute.pending.is_empty() and h.time==1035)
	var saved=book.parse_save(book.snapshot())
	assert(saved and saved.dispute.hp==0)
	var before=book.Feelings.points(15)
	book.restore(saved)
	app.school_start()
	game.tick()
	assert(app.screen=="menu")
	tap("RestAtHome")
	h=book.hero
	assert(h.dispute.hp==100 and h.time==1095 and h.energy==energy)
	assert(book.area==23 and book.inside and h.house.floor==0 and book.pos.distance_to(app.Home.FEET[0])<5)
	game.tick()
	tap("Statement2")
	tap("Reply1")
	assert(game.ballots.size()==5)
	tap("DisputeDone")
	assert(book.Feelings.points(15)==before and h.dispute.pending.is_empty())
	assert(book.parse_save(book.snapshot()).dispute.hp==100)
	book.enter(17,true,app.clinic.FEET)
	h.dispute.hp=25
	app.show_world()
	app.interact()
	assert(app.clinic.chart.is_inside_tree())
	app.clinic._recover(false)
	assert(h.time==1115 and h.dispute.hp==60 and book.area==17)
	h.time=1425
	h.dispute.hp=0
	game.tick()
	tap("RestAtHome")
	assert(h.day==1 and h.time==45 and h.dispute.hp==100 and book.area==23)
	assert(not book.parse_save(book.snapshot()).is_empty())
	var peer=load("res://game/peer_hearing.gd").new()
	for locale in 2:
		book.locale=locale
		peer.hear(8,18)
		assert(peer.voters.size()==5 and peer.count in range(6))
		peer.listen(app)
		await process_frame
		await process_frame
		assert(Rect2(0,0,1280,720).encloses(app.panel_root.get_global_rect()))
		app.back_action.call()
	assert(root.get_node("Relay").requests==0)
	print("CLINIC PASS · admit · reload · 60 min home · no double cost · vote · nurse · midnight · peer jury")
	app._notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
