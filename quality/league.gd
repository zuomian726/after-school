extends SceneTree
const Travel=preload("res://quality/travel.gd")
var book
var app
func _initialize():
	if "--demo-test" not in OS.get_cmdline_user_args():
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://captures"))
	call_deferred("verify")
func shot(label:String):
	await create_timer(.42).timeout
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(ProjectSettings.globalize_path("user://captures/"+label+".png"))

func verify():
	assert("--demo-test" in OS.get_cmdline_user_args())
	book=root.get_node("Book")
	book.locale=0
	book.reset()
	app=load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	app.playing=true
	book.hero.welcome=true
	book.hero.visited=range(35)
	app.school_start()
	for sport in 5:
		book.rest(735+sport)
		app.School.sync_day()
		book.hero.time=903
		book.hero.club=sport
		book.hero.skills[sport]=12
		Travel.street(app,book.db.venues[sport])
		app.squad(sport)
		if sport==0:await shot("coach")
		app.team_decision(sport,sport%2)
		assert(book.hero.teamChoice[sport]==1+sport%2)
		var slot=app.season_index(sport)
		for mode in range(1,4):
			book.hero.specialty[sport]=mode%3
			app.play(sport,mode,true)
			if mode!=3:
				var court=app.ui.get_child(0)
				court.active=true
				for tick in 1800:
					if not court.is_inside_tree():break
					if tick%10==0:court.act(0)
					court._process(.1)
			assert(book.hero.league[slot]==mode)
			assert(app.screen=="dialog")
			await process_frame
		if sport==0:
			await shot("recap")
			for rank in range(1,4):
				app.squad(0)
				for button in app.ui.find_children("*","Button",true,false):
					if button.text.begins_with("申请") and not button.disabled:button.pressed.emit()
				assert(book.hero.position[0]==rank)
		app.play(sport,3,true)
		assert(book.hero.league[slot]==3)
		var who=book.db.teams[sport].players[0]
		assert(not book.hero.notes[str(who)].is_empty())
		app.settle_match(0,7,sport,1,false)
		book.rest(book.hero.day+1)
		assert(app.Greetings.topic(who,4)=="lost")
		app.School.sync_day()
	assert(book.hero.position[0]==3 and book.hero.skills[0]>=15)
	book.rest(book.db.graduation)
	book.hero.future=0
	app.School.sync_day()
	book.hero.club=0
	Travel.street(app,18)
	app.play(0,3,true)
	assert(book.hero.league[20]==1)
	book.save(3)
	var again=book.read_save(book.path(3))
	assert(again.league[20]==1 and again.position[0]==3)
	app.chat(25)
	await shot("florist")
	print("FIVE LEAGUES + 15 FIXTURES + RECAP + ALUMNI + SAVE PASS")
	root.get_node("Music").silence()
	await create_timer(.25).timeout
	quit()
