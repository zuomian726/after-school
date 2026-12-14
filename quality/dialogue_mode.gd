extends SceneTree
var app
var book
var relay

func _initialize():
	if "--demo-test" not in OS.get_cmdline_user_args():
		quit(1)
		return
	call_deferred("run")

func button(label:String):
	for b in app.ui.find_children("*","Button",true,false):
		if b.text==label:return b
	assert(false,label)

func control(id:String):
	var view=app.ui.find_child(id,true,false)
	assert(view,id)
	return view

func check_provider():
	var sample="session-only-"+str(Time.get_ticks_usec())
	control("ApiOpen").pressed.emit()
	await process_frame
	await process_frame
	var body=control("ApiSettings")
	assert(body.size.x<=body.get_parent().size.x and body.size.y<=body.get_parent().size.y)
	var key=control("ApiKey")
	var url=control("ApiBase")
	assert(key.secret and key.text.is_empty())
	assert(url.text==relay.DEFAULT_BASE_URL and control("ApiModel").text==relay.DEFAULT_MODEL)
	control("ApiEnable").pressed.emit()
	assert(not relay.is_enabled() and "HTTPS" in control("ApiStatus").text)
	key.text=sample
	url.text="http://example.invalid/v1"
	url.text_changed.emit(url.text)
	assert(key.text.is_empty())
	key.text=sample
	control("ApiEnable").pressed.emit()
	assert(not relay.is_enabled())
	app.back_action.call()
	assert(key.text.is_empty() and not relay.is_enabled())

	# Fixtures are never sent. In demo mode no transport is installed.
	control("ApiOpen").pressed.emit()
	key=control("ApiKey")
	control("ApiBase").text="https://example.invalid/v1"
	control("ApiModel").text="demo-model"
	key.text=sample
	control("ApiEnable").pressed.emit()
	assert(app._use_relay and key.text.is_empty() and relay.model=="demo-model")
	for data in [book.settings.encode_to_text(),book.snapshot()]:
		assert(sample not in data and "example.invalid" not in data and "demo-model" not in data)
	control("ApiOpen").pressed.emit()
	assert(control("ApiKey").text.is_empty())
	assert(control("ApiBase").text==relay.base_url and control("ApiModel").text==relay.model)
	app.back_action.call()
	assert(app._use_relay)
	button(book.pick("本地模式","Local mode")).pressed.emit()
	assert(not app._use_relay and relay.base_url==relay.DEFAULT_BASE_URL and relay.model==relay.DEFAULT_MODEL)

func run():
	book=root.get_node("Book")
	relay=root.get_node("Relay")
	book.reset()
	book.locale=0
	app=load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	app.set_process(false)
	app.School.sync_day()
	assert(not app._use_relay)
	# The previous version stored a boolean, never sufficient to opt in.
	book.option("ai_dialogue",true)
	app._use_relay=true
	assert(not app._use_relay)
	for locale in 2:
		book.locale=locale
		app.options()
		button(book.pick("本地模式  ✓","Local mode  ✓"))
		await check_provider()
	book.locale=0
	app.playing=true
	app.options()
	button("本地模式  ✓")
	app.chat(1)
	app.send_message("我喜欢蜂蜜面包")
	assert("本地" in app.typing.text and "联网" not in app.typing.text)
	app.options()
	button("AI 模式…").pressed.emit()
	control("ApiKey").text="demo-only"
	control("ApiEnable").pressed.emit()
	assert(app._use_relay)
	app.chat(1)
	app.send_message("你还记得我喜欢什么吗？")
	assert("蜂蜜面包" in app.speech.text and "本地" in app.typing.text)
	button("切回本地并清除密钥").pressed.emit()
	assert(not app._use_relay and "联网" not in app.typing.text)
	print("DIALOGUE DEFAULT + SESSION ONLY + MEMORY + OFFLINE FALLBACK PASS")
	book.reset()
	book.move_in()
	app.School.sync_day()
	app.world.schedule.refresh()
	for locale in 2:
		book.locale=locale
		var details={}
		var lines={}
		for i in 85:
			app.chat(i,"",-1,true)
			var activity=app.world.schedule.current[i]
			var t={"who":i,"activity":activity,"gesture":0,"branch":{}}
			var data=app._dialogue_context(t)
			assert(data.delivery and not data.delivery in details)
			details[data.delivery]=true
			assert(data.routine and data.has("next_plan"))
			var q=book.pick("今天过得怎么样？","How was your day?")
			var answer=app.LocalChat.reply(app.voices,i,q,"",activity)
			assert(not lines.has(answer[0]))
			lines[answer[0]]=true
			if i<25:
				var more=book.pick("后来呢？","And then?")
				book.hero.trust[i]=0
				var distant=app.LocalChat.reply(app.voices,i,more,answer[0],activity)
				book.hero.trust[i]=2
				var close=app.LocalChat.reply(app.voices,i,more,answer[0],activity)
				assert(distant[0]!=close[0] and answer[0]!=close[0])
			var next=app.LocalChat.reply(app.voices,i,book.pick("接下来去哪？","Where to next?"),"",activity)
			assert(data.next_plan[0] in next[0] and data.next_plan[1] in next[0])
			if i%8==0:await process_frame
		assert(lines.size()==85 and details.size()==85)
	assert(relay.requests==0)
	print("DIALOGUE MODE PASS 85 x 2 DISTINCT VOICES + 25 x 2 TRUST FOLLOW-UPS + NEXT STOPS")
	app.title()
	root.get_node("Music").silence()
	await create_timer(.3).timeout
	quit()
