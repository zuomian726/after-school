extends SceneTree

var app
var book
var game
var rules

# 真实医务室会主动保存。此处只验证交接契约，不运行保存、休养或时钟逻辑。
class ClinicProbe:
	var calls=0
	func admit():calls+=1

func _initialize():
	if "--demo-test" not in OS.get_cmdline_user_args():
		quit(1)
		return
	run.call_deferred()

func tap(key:String):
	var b=app.ui.find_child(key,true,false)
	assert(b and b.is_visible_in_tree() and not b.disabled,key)
	b.pressed.emit()

func layout():
	await process_frame
	await process_frame
	var bounds=Rect2(0,0,1280,720)
	assert(bounds.encloses(app.panel_root.get_global_rect()),str(app.panel_root.get_global_rect()))
	for button in app.panel_root.find_children("*","Button",true,false):
		if not button.is_visible_in_tree():continue
		assert(bounds.encloses(button.get_global_rect()),str(button.name,button.get_global_rect()))
		assert(button.size.y>=49)
	var scroll=game.page.get_parent()
	assert(game.page.size.x<=scroll.size.x+1 and game.page.size.y<=scroll.size.y+1,str(game.page.size,scroll.size))

func play(locale:int,i:int):
	book.locale=locale
	var before=book.Feelings.points(i)
	var health=book.hero.dispute.hp
	var music=root.get_node("Music")
	game.start(i)
	await layout()
	tap("DisputeLeave")
	assert(book.Feelings.points(i)==before and app.screen=="world")
	game.start(i)
	tap("DisputePlay")
	app.back_action.call()
	assert(book.Feelings.points(i)==before and app.screen=="world")
	game.start(i)
	tap("DisputePlay")
	await layout()
	var board=game.court
	board.clock=board.ZONES[0]/0.72
	tap("Shove")
	tap("Shove")
	assert(music._game_owner==board and music._game_song==music.Score.RUSH)
	assert(board.step==1 and board.hit)
	assert(book.Feelings.points(i)==before-16 and not game.can_start(i))
	board.flash=0
	tap("Shove")
	assert(board.step==2 and not board.hit)
	assert(book.hero.dispute.hp==health-20)
	board.flash=0
	board.clock=board.ZONES[2]/1.02
	tap("Shove")
	assert(board.hit and book.hero.dispute.pending.wins==2)
	tap("Stop")
	assert(music._game_owner==null)
	await layout()
	tap("Statement"+str(locale))
	await layout()
	var saved=book.parse_save(book.snapshot())
	assert(saved and rules.valid(saved.dispute))
	var bad=saved.dispute.duplicate(true)
	bad.pending.who=25
	assert(not rules.valid(bad))
	if book.get_script().get_script_constant_map().has("Dispute"):
		var invalid=saved.duplicate(true)
		invalid.dispute=bad
		assert(not book.parse_save(JSON.stringify(invalid)))
	if locale==1:
		book.restore(saved)
		app.hud()
		game.tick()
		assert(app.screen=="menu")
	var mood=book.hero.mood
	var old=game.page.get_node("Reply"+str(1+locale))
	old.pressed.emit()
	old.pressed.emit()
	await layout()
	assert(book.hero.dispute.pending.is_empty() and book.Feelings.points(i)==before-16)
	assert(game.ballots.size()==5 and book.hero.notes[str(i)].size()==1)
	var voters=[]
	var yes=0
	for vote in game.ballots:
		assert(vote.who!=i and vote.who not in voters and vote.who in app.School.roster(app.School.group(-1)))
		assert(vote.yes==(vote.merit+vote.trust>0))
		voters.append(vote.who)
		if vote.yes:yes+=1
	assert((yes>=3)==(locale==0))
	assert(book.hero.mood==mood-(1 if yes>=3 else 4))
	tap("DisputeDone")
	assert(app.screen=="world" and rules.valid(book.parse_save(book.snapshot()).dispute))
	print("HEARING ",locale," · ",yes,"/5 · ",voters)
	return true

func clinic():
	var h=book.hero
	h.dispute.hp=7
	var before_calls=app.clinic.calls
	game.start(15)
	tap("DisputePlay")
	game.court.clock=0
	tap("Shove")
	assert(h.dispute.hp==0 and not game.can_start(0))
	app.hud()
	for n in 4:game.tick()
	assert(app.clinic.calls==before_calls+1 and rules.valid(h.dispute))
	var saved=book.parse_save(book.snapshot())
	assert(saved and saved.dispute.pending.rounds==1)
	var before=book.Feelings.points(15)
	h.dispute.hp=100
	game.tick()
	assert(app.screen=="menu")
	tap("Statement2")
	tap("Reply1")
	tap("DisputeDone")
	assert(book.Feelings.points(15)==before and h.dispute.pending.is_empty())
	print("CLINIC STUB CALLED ONCE · HEARING RESUMED")
	return true

func roll_for(pair:bool):
	for n in range(1,10000):
		var draw=posmod(hash([n,book.hero.day,731]),100)
		if (pair and draw>=30 and draw<56) or (not pair and draw<30):
			book.hero.encounters.seed=n
			return
	assert(false)

func street():
	var h=book.hero
	h.day=8
	h.time=970
	book.today=book.calendar(h.day)
	app.School.sync_day()
	book.enter(31,false,Vector2(470,512))
	world_fixture()
	var w=app.world
	w.life.next_call=INF
	w.life.caller=-1
	w.neighbors=[12,15]
	for i in w.neighbors:
		var s=w.schedule.current[i]
		s.area=book.area
		s.room=-2
		s.shuttle=false
		s.task=5
		s.gathering=false
		s.walking=true
		s.leave_at=1040
		s.when=1040
		w.life.animate(w,i,.05,[])
		w.life.actors[i].pos=book.pos+Vector2(260 if i==12 else 90,0)
	var initial=h.feelings.duplicate(true)
	roll_for(false)
	for n in 20:game.tick()
	assert(is_instance_valid(game.field) and game.field.first==12 and game.field.other==-1)
	var event=game.field
	var music=root.get_node("Music")
	assert(music._game_owner==event and music._game_song==music.Score.RUSH)
	event.set_process(false)
	w.queue_redraw()
	await process_frame
	var origin=book.pos
	for n in 24:
		book.pos=w.restrict(book.pos+Vector2.LEFT*w.RUN_SPEED*.05)
		event._process(.05)
		if event.is_queued_for_deletion():break
	assert(event.is_queued_for_deletion() and app.screen=="world" and h.feelings==initial and h.dispute.hp==100)
	book.pos=origin
	await process_frame
	assert(music._game_owner==null)
	for n in 60:game.tick()
	assert(not is_instance_valid(game.field))
	game._begin(12,-1)
	tap("DisputeEvade")
	await process_frame
	assert(h.feelings==initial and h.dispute.hp==100 and music._game_owner==null)
	game._begin(12,-1)
	event=game.field
	var start=w.person_pos(12)
	for n in 22:event._process(.05)
	assert(w.person_pos(12).distance_to(book.pos)<start.distance_to(book.pos))
	assert(h.dispute.hp==100)
	for n in 48:
		if event.is_queued_for_deletion():break
		event._process(.05)
	assert(game.challenged and app.screen=="dialog")
	assert(h.dispute.hp==85 and h.feelings==initial and h.dispute.pending.is_empty())
	event.caught.emit(12)
	assert(h.dispute.hp==85)
	await layout()
	tap("DisputeLeave")
	await process_frame
	assert(h.feelings==initial and h.dispute.hp==85 and music._game_owner==null)
	roll_for(true)
	w.life.actors[12].pos=book.pos+Vector2(260,0)
	for n in 22:game.tick()
	event=game.field
	assert(is_instance_valid(event) and event.other==15)
	event.set_process(false)
	var a=book.Feelings.points(12,15)
	var b=book.Feelings.points(15,12)
	for n in 22:event._process(.05)
	assert(event.clash>0 and root.get_node("Music")._game_owner==event)
	w.queue_redraw()
	await process_frame
	var jury=[]
	for vote in event.hearing.voters:
		assert(vote[0] not in [12,15] and vote[0] not in jury)
		jury.append(vote[0])
	assert(jury.size()==5)
	for n in 150:
		if event.is_queued_for_deletion():break
		event._process(.05)
	await process_frame
	assert(book.Feelings.points(12,15)==a-12 and book.Feelings.points(15,12)==b-12)
	assert(h.notes.has("12") and h.notes.has("15") and h.dispute.hp==85)
	assert(root.get_node("Music")._game_owner==null and app.screen=="world")
	# 非天生好斗的同学只在敌对时追人，离开现场不得把追逐带进新画面。
	h.dispute.last=-5
	roll_for(false)
	w.neighbors=[15]
	for n in 20:game.tick()
	assert(not is_instance_valid(game.field))
	h.feelings[book.Feelings._key(15,-1)]=[-55,h.day,book.Feelings.ARGUE,0,0,0]
	for n in 20:game.tick()
	assert(is_instance_valid(game.field) and game.field.first==15 and game.field.other==-1)
	app.hud()
	await process_frame
	assert(not is_instance_valid(game.field) and h.dispute.pending.is_empty())
	# 好感到底且今日扣分已满的敌人依然会追击，挨打不产生还手记录。
	h.dispute.last=-5
	h.dispute.hp=10
	h.feelings[book.Feelings._key(15,-1)]=[-100,h.day,book.Feelings.ARGUE,0,24,0]
	initial=h.feelings.duplicate(true)
	assert(not game.can_start(15))
	for n in 20:game.tick()
	event=game.field
	assert(is_instance_valid(event) and event.first==15)
	var before_calls=app.clinic.calls
	for n in 60:
		if event.is_queued_for_deletion():break
		event._process(.05)
	for n in 4:game.tick()
	assert(h.dispute.hp==0 and app.clinic.calls==before_calls+1 and h.feelings==initial)
	assert(h.dispute.pending.is_empty() and rules.valid(h.dispute))
	h.dispute.hp=100
	await process_frame
	print("CHASE · ESCAPE · CONTACT · NPC PAIR PASS")
	return true

func world_fixture():
	# 仅加载区域与行人。主循环、开场事件、自动保存和真实医务室均不参与测试。
	book.Daily.prepare()
	app.clear("world")
	app.world.load_area()
	app.world.active=true
	app.world.show()

func scheduled_contact():
	# 只移动主角去找真实在场的学生，不改 NPC 名单、行动、位置和日程。
	book.reset()
	book.move_in()
	book.locale=0
	var h=book.hero
	h.welcome=true
	h.guide=3
	h.encounters.seed=3124
	var w=app.world
	w.life.next_call=w.life.clock
	var initial=h.feelings.duplicate(true)
	for day in range(1,24):
		if posmod(hash([h.encounters.seed,day,731]),100)>=30:continue
		h.day=day
		book.today=book.calendar(day)
		app.School.sync_day()
		book.Daily.prepare()
		for minute in [915,945,975,1005,685,715,750,775,465,1050]:
			h.time=minute
			w.schedule.refresh()
			for i in rules.Attitude.TROUBLE:
				var s=w.schedule.current[i]
				if s.room not in [-1,-2] or s.task==0 or not book.opened(s.area):continue
				book.enter(s.area,s.room==-1,Vector2(635,520))
				world_fixture()
				if not w.life.actors.has(i):continue
				var at=w.person_pos(i)
				book.pos=w.restrict(at+Vector2(210 if at.x<640 else -210,0))
				if at.distance_to(book.pos)>350:continue
				for frame in 100:
					h.time+=.025
					w.update_people()
					w.life.update(w,.05)
					if frame%3==2:
						game.tick()
						app.encounters.tick()
					if is_instance_valid(game.field) and game.field.is_inside_tree():
						game.field._process(.05)
					if app.screen!="world":break
				if app.screen=="dialog":
					assert(game.challenged and h.dispute.hp==85 and h.feelings==initial)
					print("SCHEDULE CONTACT · day ",day," · ",book.clock(minute)," · ",book.place(book.area)," · ",book.person(game.who)," · 100 → 85 HP")
					return true
				await process_frame
	push_error("No reachable chase in real schedule")
	return false

func retaliation():
	var h=book.hero
	var target=game.who
	var before=book.Feelings.points(target)
	await layout()
	tap("DisputePlay")
	assert(book.Feelings.points(target)==before and h.dispute.hp==85)
	game.court.clock=game.court.ZONES[0]/.72
	tap("Shove")
	assert(h.dispute.hp==85 and book.Feelings.points(target)==before-16)
	tap("Stop")
	await layout()
	book.locale=1
	game._hearing()
	await layout()
	tap("Statement0")
	await layout()
	var saved=book.parse_save(book.snapshot())
	assert(saved and saved.dispute.pending.challenged and saved.dispute.hp==85)
	book.restore(saved)
	h=book.hero
	book.locale=0
	world_fixture()
	game.tick()
	assert(h.dispute.hp==85 and book.Feelings.points(target)==before-16)
	await layout()
	tap("Reply0")
	await layout()
	assert(game.ballots.size()==5 and h.dispute.pending.is_empty())
	for label in game.page.find_children("*","Label",true,false):
		assert("画稿" not in label.text and "鞋印" not in label.text)
	assert("无故挑衅" in h.notes[str(target)].back())
	tap("DisputeDone")
	print("RETALIATION · SEPARATE HEARING PASS")
	return true

func limits():
	for value in [-1,101,"10",1.5,null]:
		var bad=rules.fresh()
		bad.hp=value
		assert(not rules.valid(bad))
	var f=book.Feelings
	var edge=f._key(2,-1)
	book.hero.feelings[edge]=[-100,book.hero.day,f.ARGUE,0,0,0]
	assert(not game.can_start(2))
	book.hero.feelings[edge]=[-32,book.hero.day,f.ARGUE,0,24,0]
	assert(not game.can_start(2))
	var p={"who":8,"statement":0,"challenged":false}
	assert(not game._ballot(2,p,0).yes)
	book.hero.feelings[edge]=[42,book.hero.day,f.HELLO,0,0,0]
	assert(game._ballot(2,p,0).yes)
	book.hero.feelings.erase(edge)
	return true

func run():
	create_timer(25).timeout.connect(func():quit(1))
	book=root.get_node("Book")
	book.reset()
	book.move_in()
	book.option("ai_dialogue",false)
	book.hero.welcome=true
	book.hero.guide=3
	book.hero.mood=80
	book.hero.time=960
	rules=load("res://game/dispute.gd")
	book.hero.dispute=rules.fresh()
	assert(rules.valid(book.hero.dispute) and not rules.valid({}) and not rules.valid(null))
	app=load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	app.set_process(false)
	app.world.set_process(false)
	app.clinic=ClinicProbe.new()
	app.playing=true
	app.School.sync_day()
	book.enter(17,false,Vector2(635,512))
	world_fixture()
	game=app.dispute
	for i in [-1,25,30,85,87,999]:assert(not game.can_start(i))
	for i in [0,24,31,84]:assert(game.can_start(i))
	if not limits() or not await play(0,8) or not await play(1,31) or not clinic() or not await street():
		quit(1)
		return
	if not await scheduled_contact() or not await retaliation():
		quit(1)
		return
	assert(root.get_node("Relay").requests==0)
	app.title()
	root.get_node("Music").silence()
	await create_timer(.35).timeout
	app.queue_free()
	await process_frame
	await process_frame
	print("DISPUTE PASS")
	quit()
