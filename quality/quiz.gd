extends SceneTree

var book
var music
var app
var quiz
var failures:=0

func _initialize():
	if "--demo-test" not in OS.get_cmdline_user_args():
		quit(1)
		return
	call_deferred("run")

func check(ok:bool,reason:String):
	if ok:return
	failures+=1
	if failures<=10:push_error(reason)

func leave():
	app.clear("menu")

func click(id:String):
	var b=app.panel_root.find_child(id,true,false)
	check(b is Button and not b.disabled,"Missing action "+id)
	if b is Button and not b.disabled:b.pressed.emit()

func choose(group:int,idx:int):
	for b in quiz.buttons[group]:
		if b.get_meta("answer")==idx:
			b.pressed.emit()
			return
	check(false,"Missing option")

func layout(label:String):
	await process_frame
	await process_frame
	for b in app.panel_root.find_children("*","Button",true,false):
		var box=b.get_global_rect()
		check(box.end.x<=1280 and box.end.y<=720 and box.size.y>=48,label+" clipped "+b.text+" "+str(box))

func run():
	book=root.get_node("Book")
	music=root.get_node("Music")
	book.typeface=load("res://art/NotoSansCJKsc-Medium.otf")
	book.reset()
	app=load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	app.set_process(false)
	app._use_relay=false
	quiz=app.quiz
	var seen=[]
	for card in quiz.Cards.CARDS:
		check(card[3][0] not in seen and card[1] in range(3),"Duplicate or invalid card")
		seen.append(card[3][0])
		for locale in 2:
			for group in [4,6]:
				for i in 3:
					check(quiz.identify(card[group][i][locale],card[group])==i,"Exact label "+str([card[0],group,i,locale]))
					check(card[7][i][locale].length()>0,"Missing reaction")
	check(seen.size()>=12,"Need twelve situations")
	var secret=quiz.Cards.CARDS[1]
	check(quiz.identify("我猜是她的姥姥呀",secret[4])==0,"Chinese intent")
	check(quiz.identify("I would keep this private.",secret[6])==0,"English intent")
	check(quiz.identify("我不会把照片发到班群",secret[6])==-1,"Negation")
	check(quiz.identify("我会替她保密，不发到班群",secret[6])==0,"Explicit privacy")
	check(quiz.identify("I would not post it",secret[6])==-1,"English negation")
	check(quiz.identify("grandma or mom",secret[4])==-1,"Ambiguous")
	check(quiz.identify("someone",quiz.Cards.CARDS[3][4])==-1,"Word boundary")
	for locale in 2:
		book.locale=locale
		for day in 12:
			book.reset()
			book.hero.day=day
			book.today=book.calendar(day)
			app.School.sync_day()
			book.hero.props["other"]=17
			quiz.open(leave)
			var who:int=quiz.card[0]
			var before=book.Feelings.points(who)
			var song=music._game_song
			check(song>=0 and music._game_owner==app.panel_root,"Theme ownership")
			check(quiz.submit.disabled and quiz.buttons[1].size()==3,"Default choices")
			await layout("question "+str(day))
			if day==0:
				click("Motion")
				check(not quiz.stage.is_processing() and not quiz.runner.is_processing(),"Pause")
				click("Motion")
				choose(0,0)
				var old=quiz.revision
				leave()
				quiz._commit(old)
				check(book.hero.props=={"other":17} and music._game_song==-1,"Free exit")
				quiz.open(leave)
			var fact=1 if day==3 else 0
			var way=day%3
			if day==1:
				click("Type")
				await layout("input")
				quiz.fields[0].text=["我猜是姥姥","I think it was her grandmother"][locale]
				quiz.fields[1].text=["这个我不清楚","no idea"][locale]
				click("Review")
				check(quiz.selected==[0,-1] and quiz.fields.size()==2 and not quiz._done() and book.Feelings.points(who)==before,"Unknown answer")
				quiz.fields[1].text=["我会说照片褪色了","The colors seem faded"][locale]
				click("Review")
				check(quiz.selected==[0,1] and not quiz._done(),"Recognize before commit")
			else:
				choose(0,fact)
				choose(1,way)
			var old_submit=quiz.submit
			click("Confirm")
			old_submit.pressed.emit()
			var change=3 if day==3 else [10,0,-10][way]
			check(book.Feelings.points(who)==before+change,"Heart change / repeat tap")
			check(quiz._done() and music._game_song!=song,"Receipt music")
			await layout("receipt "+str(day))
			check(book.hero.props.other==17,"Unrelated props")
			for k in book.hero.props:
				check(k=="other" or (k.begins_with("quiz_") and book.hero.props[k] is int and book.hero.props[k]>=0),"Save keys")
			if day==0:
				var saved=book.read_save(book.path(0))
				check(not saved.is_empty(),"Round trip")
				if saved:book.restore(saved)
			quiz.open(leave)
			check(quiz._done() and quiz.selected==[fact,way] and book.Feelings.points(who)==before+change,"Replay")
			click("Done")
			check(music._game_song==-1,"Restore music")
	book.hero.day+=1
	quiz.open(leave)
	check(not quiz._done(),"Next day")
	var npc=quiz.card[0]
	book.Feelings.change(npc,-1,15,book.Feelings.HELP)
	choose(0,0)
	choose(1,0)
	click("Confirm")
	check(book.hero.props.quiz_after-book.hero.props.quiz_before==1,"Clamped result")
	leave()
	music.silence()
	await create_timer(.3).timeout
	if failures==0:print("QUIZ PASS")
	quit(0 if failures==0 else 1)
