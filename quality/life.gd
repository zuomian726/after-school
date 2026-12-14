extends SceneTree

const Travel=preload("res://quality/travel.gd")

var app
var book
var world
var school

func _initialize():
	if "--demo-test" not in OS.get_cmdline_user_args():
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://captures"))
	call_deferred("run")

func shot(label:String):
	await create_timer(.44).timeout
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(ProjectSettings.globalize_path("user://captures/"+label+".png"))
	print("shot ",label)

func tap(label:String):
	for button in app.ui.find_children("*","Button",true,false):
		if button.text==label and not button.disabled:
			button.pressed.emit()
			return
	print("Missing: ",label)
	assert(false)

func try_puzzle(kind:int):
	var state=app.puzzle
	assert(state.kind==kind)
	var order=[]
	if kind in [0,3]:
		for value in 4:order.append(state.cards.find(value))
	elif kind==1:
		for first in 6:
			for second in range(first+1,7):
				for third in range(second+1,8):
					if state.cards[first]+state.cards[second]+state.cards[third]==state.sum:order=[first,second,third]
	elif kind in [2,5]:
		for value in 4:order.append_array([state.cards.find(value),state.cards.rfind(value)])
	else:
		while state.busy:await process_frame
		order=state.answer.duplicate()
	for choice in order:
		app.game_buttons[choice].pressed.emit()
		await process_frame
	assert(state.won,"Puzzle did not finish "+str(kind))

func run():
	assert("--demo-test" in OS.get_cmdline_user_args())
	book=root.get_node("Book")
	book.locale=0
	book.reset()
	school=load("res://game/school.gd")
	school.sync_day()
	app=load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	world=app.world
	app.enroll()
	tap("长发")
	tap("眼镜")
	tap("发夹")
	await shot("newlook")
	app.playing=true
	book.hero.guide=1
	book.hero.welcome=true
	app.school_start()
	await create_timer(2.1).timeout
	assert(world.life.caller>=0)
	await shot("callout")
	var who=world.life.caller
	var bubble=world.life.bubble
	assert(bubble.size.x>0)
	world.point_to(bubble.get_center())
	assert(app.screen=="dialog" and app.speaker==who)
	assert(book.hero.invitations[str(who)]==0)
	await shot("called")
	tap("看到了。龙还住在那儿吗？")
	assert(book.hero.guide==2 and book.hero.trust[0]>0)
	await shot("dragon")
	app.hud()
	assert(world.life.caller==-1)
	await shot("reaction")
	var first=world.person_pos(who)
	var moved=0.0
	var acts={}
	for tick in 240:
		book.advance(.11)
		world._process(.055)
		if world.life.actors.has(who):
			var actor=world.life.actors[who]
			moved=maxf(moved,first.distance_to(actor.pos))
			acts[actor.act]=true
			assert(world.life.caller!=who)
	print("room movement ",moved," activities ",acts)
	assert(moved>10)
	var restored=book.read_save(book.path(0))
	assert(restored.invitations.has(str(who)))
	app.restore_game(restored)
	book.hero.time=497
	app.classroom(0)
	assert(app.wayfinder.walking and app.wayfinder.manual.area==17 and app.wayfinder.manual.room==0)
	Travel.arrive(app)
	assert(book.area==17 and book.inside and book.hero.classroom==0)
	await shot("activeclass")
	assert(world.neighbors.size()==11)
	app.classes()
	tap("动手 · 给故事改个结尾")
	tap("课堂挑战")
	for kind in 8:
		if kind:app.open_challenge(kind)
		if kind in [0,1,5,6]:await shot("puzzle"+str(kind))
		await try_puzzle(kind)
		assert(book.hero.field.lessons[kind]==book.hero.day)
	print("ALL CLASS CHALLENGES PASS")
	book.hero.time=918
	app.after_school()
	await shot("invites")
	var contact=book.hero.field.invites[0]
	Travel.street(app,app.INVITES[contact][0])
	app.meet_up(contact)
	assert(app.puzzle.who==contact and book.area==app.INVITES[contact][0])
	await try_puzzle(app.INVITES[contact][1])
	assert(book.hero.field.done[contact]==book.hero.day and book.hero.field.total==1)
	app.meet_up(contact)
	assert(book.hero.field.total==1)
	print("AFTER SCHOOL PASS")
	book.rest(12)
	book.hero.visited=range(35)
	school.sync_day()
	for trail in 5:
		for step in 3:
			var stage=app.TRAILS[trail][step+1]
			Travel.street(app,stage[0])
			app.use_object(0)
			assert(book.area==stage[0] and book.inside)
			app.use_object(stage[1])
			tap("✦  "+book.word(stage[2]))
			assert(book.hero.trails[trail]==step+1)
	Travel.street(app,22)
	app.use_object(0)
	app.use_object(1)
	tap("拧动抽屉密码盘")
	var digits=[]
	for button in app.ui.find_children("*","Button",true,false):
		if button.text=="0":digits.append(button)
	assert(digits.size()==4)
	for index in 4:
		for tick in [0,9,1,2][index]:digits[index].pressed.emit()
	await shot("combination")
	tap("试试看")
	assert(book.hero.hearts[0]>=2 and "lily" in book.hero.house.seen)
	Travel.street(app,13)
	app.use_object(0)
	app.use_object(2)
	tap("抛竿")
	await shot("fishing")
	while absf(app.reel-app.reel_goal)>11:await process_frame
	tap("收竿")
	assert(book.hero.fish.max()==1)
	app.trail_notes()
	await shot("trails")
	book.save(3)
	var save=book.read_save(book.path(3))
	assert(save.trails==[3,3,3,3,3] and save.fish.max()==1)
	print("TREASURE TRAILS + FISHING PASS")
	book.hero.time=1097
	Travel.street(app,23)
	app.use_object(0)
	app.home_floor(1)
	await create_timer(2.0).timeout
	await shot("evening")
	book.locale=1
	app.hud()
	await shot("newenglish")
	root.get_node("Music").silence()
	await create_timer(.45).timeout
	quit()
