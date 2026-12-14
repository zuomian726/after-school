extends SceneTree

var book
var app
var board

func _initialize():
	if "--demo-test" not in OS.get_cmdline_user_args():
		quit(2)
		return
	call_deferred("run")

func tap(label:String) -> bool:
	for b in app.ui.find_children("*","Button",true,false):
		if b.text==label and not b.disabled:
			assert(b.custom_minimum_size.y>=49)
			b.pressed.emit()
			return true
	printerr("Missing button ",label)
	return false

func run():
	book=root.get_node("Book")
	# 在调用任何会自动保存的操作前核对测试槽与隔离目录。
	var sandbox=OS.get_environment("CLUB_TEST_HOME")
	if book.path(0)!="user://qa_maplewood_0.json" or (sandbox and not ProjectSettings.globalize_path(book.path(0)).begins_with(sandbox+"/")):
		printerr("Unsafe test slot or home")
		quit(2)
		return
	book.reset()
	app=load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	board=app.club_board
	assert(board.valid(board.fresh()) and not board.valid(null))
	for sport in 5:
		book.reset()
		book.locale=sport%2
		var h=book.hero
		h.welcome=true
		h.time=910
		app.School.sync_day()
		h.school.marked.fill(1)
		h.erase("club_board")
		book.enter(17,true,Vector2(410,444))
		app.world.load_area()
		app.use_object(1)
		assert(tap(book.pick("社团招新","Club sign-ups")))
		assert(tap(book.word(book.db.clubs[sport])))
		assert(tap(book.pick("报名入社","Join club")))
		assert(h.club==sport and book.area==17 and book.inside and book.pos==Vector2(410,444))
		var who=[0,16,17,19,31][sport]
		assert(not board.eligible(sport,who))
		if who<25:h.met[who]=true
		else:h.residents[who-25]=0
		assert(board.eligible(sport,who))
		assert(not board.eligible(sport,25) and not board.eligible(sport,1))
		assert(tap(book.pick("邀请新社员","Invite a student")))
		assert(tap(book.person(who)))
		assert(h.club_board.invite==[sport,who] and who not in board.roster(sport))
		await process_frame
		await process_frame
		for button in app.ui.find_children("*","Button",true,false):
			assert(button.size.y>=49 and button.global_position.x>=0 and button.global_position.x+button.size.x<=1280)
		board.finish(sport,who,0,0)
		assert(h.club_board.last==-1 and h.time==910)
		# 可选联测实际寻路启动。其余断言直接布置场馆场景，避免依赖行走耗时。
		if sport==0 and "--club-walk" in OS.get_cmdline_user_args():
			assert(tap("前往场馆"))
			if book.area!=17 or not app.wayfinder.walking or app.wayfinder.target_scene.is_empty():
				printerr("CLUB WALK FAILED · no route from school to venue")
				quit(1)
				return
			app.wayfinder.cancel()
			print("CLUB WALK START PASS")
		book.enter(book.db.venues[sport],false,Vector2(630,440))
		h.time=500
		board.finish(sport,who,0,0)
		assert(h.club_board.last==-1)
		h.time=910
		h.energy=7
		board.finish(sport,who,0,0)
		assert(h.club_board.last==-1 and h.energy==7)
		h.energy=100
		var before=app.School.projected()
		var a=book.Feelings.points(who)
		var b=book.Feelings.points(-1,who)
		board.open()
		assert(tap(book.pick("开始活动","Start session")))
		var card=board.Cards.SETS[sport][0]
		assert(tap(book.word(card[card[4]+1])))
		assert(h.school.marked==[1,1] and app.School.projected()==before+2 and h.study==1)
		assert(book.Feelings.points(who)>a and book.Feelings.points(-1,who)>b)
		assert(who in board.roster(sport) and h.club_board.invite.is_empty())
		assert(h.time==950 and h.energy==92 and board.valid(h.club_board))
		board.finish(sport,who,0,0)
		assert(h.energy==92 and h.skills[sport]==1)
		var bad=h.club_board.duplicate(true)
		bad.invite=[(sport+1)%5,who]
		assert(not board.valid(bad))
		bad.invite=[sport,25]
		assert(not board.valid(bad))
		var saved=book.parse_save(book.snapshot())
		assert(saved and saved.club_board==h.club_board)
		var malformed=saved.duplicate(true)
		malformed.club_board=bad
		assert(book.parse_save(JSON.stringify(malformed)).is_empty())
		book.restore(saved)
		book.rest(1)
		book.hero.time=910
		book.today.weather=0
		book.enter(book.db.venues[sport],false,Vector2(630,440))
		app.activities()
		assert(tap(book.pick("社团公告栏","Club board")))
		assert(board._partner(sport)==who)
		assert(tap(book.pick("另选搭档","Choose partner")))
		assert(tap(book.person(who)))
		assert(tap(book.word(board.Cards.SETS[sport][1][1])))
		assert(book.hero.club_board.rounds[sport]==2)
		var affinity=book.Feelings.points(who)
		app.settle_match(0,1,sport,0,false)
		assert(book.Feelings.points(who)>affinity)
		var bonus=app.School.bonus()
		app.settle_match(3,5,sport,1,true)
		assert(app.School.bonus()==bonus and book.hero.league[sport]==1)
		board.enroll((sport+1)%5)
		assert(book.hero.club==sport)
		book.enter(17,true,Vector2(500,440))
		board.enroll((sport+1)%5)
		assert(book.hero.club!=sport and who in board.roster(sport) and not board.eligible(book.hero.club,who))
		await process_frame
	book.reset()
	var exam=0
	while exam<200 and app.School.exam_day(exam)!=1:exam+=1
	assert(exam<200)
	book.rest(exam)
	book.hero.time=915
	app.School.process_time()
	book.hero.school.grades["1"]=41
	book.enter(17,true,Vector2(500,440))
	assert(app.School.retake("1"))
	assert(board.credit("数学",true)==2 and board.credit("数学",true)==0)
	assert(book.hero.school.grades["1"]==60 and book.hero.school.retakes["1"]==41)
	for subject in ["体育","地理","美术","音乐","生物"]:board.credit(subject,true)
	assert(app.School.bonus()==10)
	book.rest(book.db.graduation)
	assert(board.credit("体育",true)==0)
	assert(root.get_node("Relay").requests==0)
	var board_ref=weakref(board)
	board=null
	root.get_node("Music").silence()
	app.queue_free()
	await process_frame
	await create_timer(.35).timeout
	assert(board_ref.get_ref()==null)
	print("CLUB BOARD PASS · 5 teams / 2 locales / migration / roster / credit / affinity / save / cleanup")
	quit()
