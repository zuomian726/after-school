extends SceneTree

func _initialize():
	if "--demo-test" not in OS.get_cmdline_user_args():
		quit(1)
		return
	call_deferred("run")

func run():
	var book=root.get_node("Book")
	var transfer=load("res://game/transfer.gd")
	var greetings=load("res://game/greetings.gd")
	var school=load("res://game/school.gd")
	book.reset()
	var app=load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	app.set_process(false)
	school.sync_day()
	var h=book.hero
	h.erase("transfer_day")
	h.trust[0]=5
	assert(app.transfer_opening().is_empty())
	assert(transfer.context(0,0).is_empty())
	h.trust[0]=0
	h.transfer_day=0
	for locale in 2:
		book.locale=locale
		var first={}
		for i in 88:
			if i>=85 or not school.is_student(i):
				assert(transfer.opening(i).is_empty())
				continue
			for part in 4:assert(not transfer.phrase(i,part).is_empty())
			var line=transfer.opening(i)[0]
			assert(not first.has(line))
			first[line]=true
			assert(transfer.context(i,0).stage=="guarded")
			assert(greetings.exchange(i,"local" if i>=25 else "personal",[])[0]==line)
		assert(first.size()==55)
	print("TRANSFER 55 STUDENTS x 2 LANGUAGES + 33 EXEMPT PASS")
	book.locale=0
	app.chat(1)
	assert(app.speech.text==transfer.phrase(1,0))
	app.chat(1)
	assert(app.speech.text==transfer.phrase(1,1))
	app.send_message("你好")
	app.send_message("你还好吗？")
	assert(app.speech.text==transfer.phrase(1,2) and h.trust[1]==1)
	app.send_message("我在听")
	assert(h.trust[1]==1 and h.trust[2]==0)
	app.chat(2)
	app.respond(2,2)
	assert(h.trust[2]==1 and app.speech.text==transfer.phrase(2,2))
	book.locale=1
	app.chat(33)
	var tapped=false
	for button in app.ui.find_children("*","Button",true,false):
		if button.text=="Are you okay?":
			button.pressed.emit()
			tapped=true
			break
	assert(tapped and transfer.stage(33)==1)
	app.chat(31)
	app.send_message("Shut up")
	assert(transfer.context(31,0).hurt and not transfer.context(32,0).hurt)
	app.send_message("Sorry")
	app.send_message("Need help?")
	assert(transfer.stage(31)==1)
	var saved=book.parse_save(book.snapshot())
	assert(saved)
	book.restore(saved)
	h=book.hero
	assert(transfer.stage(31)==1)
	h.day+=1
	book.today=book.calendar(h.day)
	app.chat(31)
	app.send_message("Take your time")
	assert(transfer.stage(31)==2 and app.speech.text==transfer.phrase(31,3))
	h.field.done[3]=int(h.day)
	assert(transfer.kept(3) and transfer.stage(3)==2)
	h.favors[32-25]=2
	assert(transfer.stage(32)==2)
	h.circle.log.append([int(h.day),1,1,17])
	assert(transfer.stage(1)==2 and transfer.context(1,0).kept_promise)
	h.circle.people["1"].late=int(h.day)
	assert(transfer.stage(1)==0 and transfer.opening(1).is_empty())
	assert(root.get_node("Relay").requests==0)
	print("TRANSFER CARE + PRIVACY + TOUCH ACTION + PROMISE + SAVE PASS")
	quit()
