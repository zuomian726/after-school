extends SceneTree
const Travel=preload("res://quality/travel.gd")
var app
var b
var music
var world
var heard={}
var failures=0
func _initialize():
	if "--demo-test" not in OS.get_cmdline_user_args():
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://captures"))
	call_deferred("run")
func capture(label:String,seconds=.54):
	await create_timer(seconds).timeout
	await RenderingServer.frame_post_draw
	var frame=root.get_texture().get_image()
	assert(frame.save_png(ProjectSettings.globalize_path("user://captures/merged-"+label+".png"))==OK)
	for child in music.get_children():
		if child is AudioStreamPlayer and child.playing and child.volume_linear>.00001:heard[music.theme_id]=true
	print("shot ",label)
	if label.begins_with("phone"):
		print("PHONE BOUNDS ",app.panel_root.get_global_rect())
		assert(app.panel_root.get_global_rect().end.y<=716)
	for btn in app.ui.find_children("*","Button",true,false):
		if not btn.is_visible_in_tree():continue
		var r=btn.get_global_rect()
		if r.position.x< -1 or r.end.x>1282:
			print("OVERFLOW ",label," ",btn.text," ",r)
			failures+=1
func show(day:int,minute:int,area:int,inside=false,floor_id=0):
	b.rest(day)
	b.hero.time=minute
	b.enter(area,inside,Vector2(634,557) if inside else Vector2(573,471))
	if area==23 and inside:b.hero.house.floor=floor_id
	app.School.sync_day()
	app.show_world()
func run():
	assert("--demo-test" in OS.get_cmdline_user_args())
	b=root.get_node("Book")
	b.locale=0
	b.reset()
	music=root.get_node("Music")
	app=load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	world=app.world
	app.playing=true
	b.hero.welcome=true
	b.hero.guide=3
	b.hero.visited=range(35)
	b.hero.hearts.fill(7)
	b.Feelings.migrate()
	b.hero.met.fill(true)
	for page in 3:
		app.clear("test")
		app.background.hide()
		app.effects.mode="off"
		for who in range(9*page,mini(25,9*(page+1))):
			for mood in 12:
				var tile=app.photo(app.ui,app.Face.portrait(who,mood),Vector2(78,78))
				tile.position=Vector2(68+96*mood,(who%9)*80)
		await capture("faces%d"%page,.07)
	# Season previews have their own timeline. Restore before the September run
	# so that dated memories and reports cannot refer to a future day.
	var autumn=b.parse_save(b.snapshot())
	assert(autumn)
	show(131,478,17)
	await capture("snow")
	show(206,538,17,true)
	b.hero.classroom=0
	app.show_world()
	await capture("spring")
	show(280,1118,12)
	await capture("summer")
	show(286,1030,25)
	b.today.weather=2
	world.scenery.day=-1
	b.hero.ride=2
	await capture("rain")
	b.restore(autumn)
	b.hero.ride=1
	show(24,430,23,true)
	await capture("room")
	app.decor.room()
	await capture("decorate")
	app.kinship.open()
	await capture("home")
	b.hero.pet=0
	show(25,446,23,true,1)
	await capture("cat")
	b.hero.pet=1
	show(26,467,23,true,1)
	await capture("dog")
	show(27,749,17,true)
	await capture("hall")
	app.decor.locker()
	await capture("box")
	show(28,938,17)
	app.network.open()
	await capture("network")
	app.network.tasks()
	await capture("tasks")
	app.agenda()
	await capture("agenda")
	app.phone()
	await capture("phone")
	app.years.open()
	await capture("years")
	app.places.journal()
	await capture("town")
	app.bag()
	await capture("bag")
	app.chat(9)
	await capture("chat")
	app.outing(9)
	await capture("plan")
	app.plan_meeting(9)
	app.confession(9)
	await capture("confess")
	app.partner(9,1)
	show(29,950,17)
	Travel.locate(app,9)
	assert(b.area==app.Moments[9][0] and not b.inside and b.Bonds.waiting_for(9))
	await capture("arrive",1.7)
	app.hangout(9,-1,true)
	assert(b.Bonds.walking(9) and b.Bonds.stats(9).gift==1 and b.hero.circle.meeting.is_empty())
	await capture("day")
	app.hud()
	world.target=Vector2(740,550)
	await capture("go")
	app.history(9)
	await capture("history")
	show(54,982,26)
	app.festivals.open()
	await capture("festival")
	for i in 20:
		Travel.street(app,[26,25,18,17,10,11][i%6])
		await process_frame
	await capture("travel")
	b.locale=1
	app.chat(2)
	await capture("english")
	app.phone()
	await capture("phone-en")
	b.locale=0
	b.save(3)
	var val=b.read_save(b.path(3))
	assert(val)
	b.restore(val)
	assert(b.hero.partner==9 and b.Bonds.stats(9).gift==1)
	show(b.db.graduation,1000,17)
	await capture("graduate")
	print("AUDIO ACTIVE ",heard," SAMPLES ",music.samples.size()," OVERFLOWS ",failures)
	print("MERGED COMPLETE")
	app.title()
	music.silence()
	await create_timer(.55).timeout
	quit()
