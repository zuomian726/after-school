extends SceneTree
var sent=[]
func _initialize():
	if "--demo-test" not in OS.get_cmdline_user_args():
		quit(1)
		return
	call_deferred("_run")

func _mock(channel:int,body:String,finish:Callable):
	if channel!=0:return
	sent.append([channel,JSON.parse_string(JSON.parse_string(body).messages[1].content),finish])

func _run():
	var book=root.get_node("Book")
	var relay=root.get_node("Relay")
	book.reset()
	book.settings.clear()
	var app=load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	app.set_process(false)
	book.move_in()
	app.playing=true
	app.school_start()
	assert(relay.configure("https://example.invalid/v1","demo","test-session"))
	relay._mock_send=_mock
	for i in 3:
		app.family_dialog(i,"Test",false)
		var field=app.ui.find_child("Message",true,false)
		var buttons=field.get_parent().get_parent().get_child(field.get_parent().get_index()-1)
		assert(buttons.get_child_count()==2)
		field.text="Draft"
		buttons.get_child(0).pressed.emit()
		var reply="这里有你喜欢的点心。"
		assert(not field.editable and sent.size()==i+1)
		assert(sent.back()[1].message==buttons.get_child(0).text)
		assert(sent.back()[1].character.name==book.word(app.KIN[i]))
		if i==2:
			app.hud()
			await process_frame
		sent.back()[2].call(JSON.stringify({"choices":[{"message":{"content":reply if i!=1 else ""}}]}))
		relay._process(0)
		if i==2:continue
		assert(field.editable and field.text=="Draft")
		var is_ai=false
		for label in app.ui.find_children("*","Label",true,false):
			if label.text==reply:is_ai=true
		assert(is_ai==(i==0))
		assert(book.hero.notes["family:%d"%(i+85)].size()==1)
	relay.disable()
	app.family_dialog(0,"Test",false)
	var before=sent.size()
	var field=app.ui.find_child("Message",true,false)
	field.text="今天好累"
	field.text_submitted.emit(field.text)
	assert(sent.size()==before and field.editable and book.hero.notes["family:85"][0]=="今天好累")
	assert(book.parse_save(book.snapshot()))
	print("KIN CHAT PASS")
	quit()
