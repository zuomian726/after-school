extends Node
var app
func button(label:String) -> Button:
	for node in app.ui.find_children("*","Button",true,false):
		if node.text==label:return node
	return null

func send(message:String):
	app.input.text=message
	app.input.text_submitted.emit(message)
	assert(app.input.text=="")
	assert(app.input.has_focus())
	assert(not app.speech.text.is_empty())

func _ready():
	assert("--demo-test" in OS.get_cmdline_user_args())
	Book.reset()
	app=load("res://scenes/main.tscn").instantiate()
	add_child(app)
	app.School.sync_day()
	Book.locale=0
	app.chat(0)
	await get_tree().process_frame
	await get_tree().process_frame
	assert(app.input.has_focus() and not app.world.active)
	assert(button("发送").is_visible_in_tree() and not button("送礼").is_visible_in_tree())
	button("展开互动").pressed.emit()
	await get_tree().process_frame
	assert(button("送礼").is_visible_in_tree())
	button("收起互动").pressed.emit()
	app.input.text="我喜欢抹茶饼干"
	var key=InputEventKey.new()
	key.keycode=KEY_ENTER
	key.pressed=true
	get_viewport().push_input(key)
	await get_tree().process_frame
	assert(Book.hero.recollections[0].contains("我喜欢抹茶饼干"))
	assert(app.input.has_focus())
	var record=Book.hero.recollections[0]
	button("发送").pressed.emit()
	assert(record==Book.hero.recollections[0])
	var old=app.input
	app.chat(1,"",-1,true)
	old.text="串字"
	old.text_submitted.emit("串字")
	assert(Book.hero.recollections[1].is_empty())
	send("还记得我喜欢什么吗？")
	assert(not app.speech.text.contains("抹茶"))
	app.chat(0,"",-1,true)
	send("我喜欢什么？")
	assert(app.speech.text.contains("抹茶"))
	print("KEYBOARD + DOUBLE CLICK + PRIVATE MEMORY PASS")
	for lang in 2:
		Book.locale=lang
		var greetings={}
		for who in 85:
			app.chat(who,"",-1,lang==1)
			assert(app.input.has_focus() and app.input.is_visible_in_tree())
			var before=Book.hero.hearts[who] if who<25 else Book.hero.familiarity[who-25]
			send(Book.pick("你好","Hello"))
			greetings[app.speech.text]=true
			var incr=Book.hero.hearts[who] if who<25 else Book.hero.familiarity[who-25]
			assert(incr>=before)
			send(Book.pick("我喜欢布丁","I like pudding"))
			send(Book.pick("你还记得我喜欢什么吗？","What do I like?"))
			assert(app.speech.text.contains(Book.pick("布丁","pudding")))
			for q in ["你叫什么","你在哪里","我心情不好","我喜欢你","谢谢","你的爱好","上课","要我帮忙吗","好","我害怕考试","我想说个秘密","你觉得呢","然后呢","你在哪个班","放学","你的生日","晚安"]:
				var r=app.LocalChat.reply(app.voices,who,q,app.speech.text,app.world.schedule.current[who])
				assert(r[0] and r[1] in range(12))
			if who%10==0:await get_tree().process_frame
		print("LOCALE ",lang," 85 CHATS PASS, DISTINCT ",greetings.size())
		assert(greetings.size()==85)
	Book.locale=0
	app.chat(0)
	app.voices._ask(app.voices._ticket(0,false),0)
	var before_time=Book.hero.time
	send("我想寄给湖里的鱼！")
	assert(Book.hero.time==before_time+3 and app.voices.recall(0).size()==1)
	assert(app.speech.text.contains("铅笔"))
	Book.enter(23,true,Vector2(630,460))
	Book.advance(61)
	app.School.process_time()
	app.chat(0)
	app.voices._ask(app.voices._ticket(0,false),1)
	print("FOLLOW ",app.speech.text," pending ",Book.hero.school.pending," time ",Book.hero.time)
	send("邮局有印章吗？")
	assert(app.voices.recall(0).size()==2)
	Book.hero.calls["1"]=[int(Book.hero.time),17,"personal"]
	app.answer_invite(1,true)
	var ans=app.voices._question(1,0)
	assert(button("待会儿聊").is_visible_in_tree())
	send("我还没想好")
	button(ans[2]).pressed.emit()
	assert(app.voices.recall(1).size()==1)
	print("FREE INPUT BRANCH + FOLLOW-UP + INVITE RETAINED PASS")
	Book.locale=1
	var snapshot=Book.read_save(Book.path(0))
	assert(snapshot)
	var previous=Book.hero
	app._pending_chat={"state":previous,"who":84,"question":"abc"}
	Book.restore(snapshot)
	app.receive(84,"7|wrong save","abc")
	assert(not Book.hero.recollections[84].contains("wrong save"))
	app.chat(84)
	send("What do I like?")
	assert(app.speech.text.contains("pudding"))
	assert(Relay.configure("https://example.invalid/v1","demo","test-session"))
	send("Where are you?")
	assert(app.typing.text.contains("Local") and Relay.requests==0)
	var turn={"state":Book.hero,"who":84,"branch":{},"question":"test","editor":app.input.get_instance_id(),"day":Book.hero.day,"locale":1,"name":Book.person(84)}
	app._pending_chat=turn
	app.receive(0,"1|wrong","test")
	assert(app._pending_chat)
	app.chat(4)
	var original=app.speech.text
	app.receive(84,"1|specific response","test")
	assert(app.speech.text==original and Book.hero.recollections[84].contains("specific response"))
	app.receive(84,"1|duplicate","test")
	assert(not Book.hero.recollections[84].contains("duplicate"))
	print("SAVE + FALLBACK + LATE REPLY + NO NETWORK PASS")
	app.title()
	Music.silence()
	await get_tree().create_timer(.35).timeout
	get_tree().quit()
