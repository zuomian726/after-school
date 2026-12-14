extends SceneTree

var book
var relay
var sent=[]
var answers=[]
var plans=[]

const SAMPLE="demo-session-key"

func _enable():
	assert(relay.configure("https://example.invalid/v1/chat/completions","demo",SAMPLE))
	assert(relay.base_url=="https://example.invalid/v1" and relay.is_enabled())

func _packet(value):
	return JSON.stringify({"choices":[{"message":{"content":value}}]})

func _initialize():
	if "--demo-test" not in OS.get_cmdline_user_args():
		quit(1)
		return
	call_deferred("_run")

func _mock(channel:int,body:String,complete:Callable):
	var data=JSON.parse_string(body)
	assert(data.model=="demo" and data.messages.size()==2 and SAMPLE not in body)
	assert(data.messages[0].role=="system" and data.messages[1].role=="user")
	data.instruction=data.messages[0].content
	data.input=data.messages[1].content
	sent.append([channel,data,complete])

func _reply(value):
	sent.back()[2].call(_packet(value))
	relay._process(0.0)

func _run():
	book=root.get_node("Book")
	relay=root.get_node("Relay")
	book.reset()
	book.settings.clear()
	assert(not relay.plan("daily","[]") and not relay.request(2,"demo",{}))
	relay.answered.connect(func(i,r,q):answers.append([i,r,q]))
	relay.planned.connect(func(t):plans.append(t))
	relay._mock_send=_mock
	relay.disable()
	assert(not relay.plan("daily","[]") and not relay.request(2,"offline",{}))
	assert(sent.is_empty() and plans.is_empty())
	book.settings.clear()

	book.option("ai_dialogue",true)
	assert(not relay.is_enabled() and not relay.request(2,"old preference",{}))
	for url in ["http://example.invalid","https://a:b@example.invalid","https://invalid/../api","https://example.invalid?key=bad","https://example.invalid:68000","https://example.invalid/#secret","https://x\n.invalid","file:///bad","https://.."]:
		assert(not relay.configure(url,"demo",SAMPLE))
	assert(not relay.configure("https://example.invalid/v1","",SAMPLE))
	assert(not relay.configure("https://example.invalid/v1","demo","header\r\ninjection"))
	_enable()
	# Bound the plan before JSON escaping. The escaped body exceeds 16 kB.
	var payload="枫".repeat(2000)+"\"".repeat(8000)
	assert(not relay.plan("daily",payload+"a"))
	assert(relay.plan("daily",payload))
	assert(sent.size()==1 and sent[0][1].instruction=="daily" and sent[0][1].input==payload)
	assert(not relay.plan("busy","[]"))
	book.hero.name="PrivateName"
	var context={"name":"Mia","player":"PrivateName","recent":"offline-only","memories":["offline-only"],"last_line":"offline-only","shared_conversations":["offline-only"],"expected_response":"offline-only","feelings":{"example":["PrivateName"]}}
	assert(relay.request(3,"你好",context))
	assert("PrivateName" not in sent[1][1].input and "offline-only" not in sent[1][1].input)
	assert(context.feelings.example[0]=="PrivateName")
	assert(not relay.request(3,"duplicate",{}))
	assert(JSON.parse_string(sent[1][1].input).message=="你好")
	var first_plan=sent[0][2]
	var stale_chat=sent[1][2]
	relay._active[relay.CHAT].deadline=0
	relay._process(0.0)
	assert(answers==[[3,"","你好"]] and plans.is_empty())
	assert(relay.request(3,"你好",{}))
	stale_chat.call(_packet("obsolete"))
	first_plan.call(_packet("春".repeat(3800)+"!"))
	relay._process(0.0)
	assert(answers.size()==1 and plans==["春".repeat(3800)])
	_reply("晴".repeat(241))
	assert(answers.back()==[3,"晴".repeat(240),"你好"])
	assert(relay.is_enabled())

	assert(relay.request(1,"still chatting",{}))
	var live_chat=sent.back()[2]
	assert(relay.plan("daily","[]"))
	var late_plan=sent.back()[2]
	relay._active[relay.PLAN].deadline=0
	relay._process(0.0)
	assert(plans.size()==2 and plans.back()=="" and answers.size()==2)
	assert(relay.plan("tomorrow","[1]"))
	late_plan.call(_packet("stale"))
	live_chat.call(_packet("ok"))
	relay._process(0.0)
	assert(answers.back()==[1,"ok","still chatting"] and plans.size()==2)
	_reply("new plan")
	assert(plans.size()==3 and plans.back()=="new plan")

	for line in ["","{broken","[]",'{"choices":[]}',_packet(null),_packet(1),_packet("  "),_packet(SAMPLE)]:
		assert(relay.plan("test","[]"))
		var before=plans.size()
		sent.back()[2].call(line)
		relay._process(0.0)
		assert(plans.size()==before+1 and plans.back()=="")
	assert(relay.plan("daily","[]") and relay.request(5,"in flight",{}))
	relay.disable()
	_reply("ignore")
	assert(answers.back()==[5,"","in flight"] and plans.back()=="")
	var count=sent.size()
	assert(not relay.plan("daily","[]") and not relay.request(5,"private",{}))
	assert(sent.size()==count)
	_enable()
	assert(relay.plan("daily","[]") and relay.request(5,"old game",{}))
	var previous=answers.size()
	var n=plans.size()
	book.reset()
	_reply("wrong save")
	assert(answers.size()==previous and plans.size()==n+1 and plans.back()=="")
	relay.budget=0
	assert(not relay.plan("daily","[]") and not relay.request(3,"capped",{}))
	relay.budget=60
	assert(relay.request(3,"hello",{}) and relay.plan("daily","[42]"))
	# Reconfiguring the provider cancels BOTH channels, and late responses
	# cannot be replayed into a new session.
	var previous_pair=sent.slice(-2)
	_enable()
	assert(not relay._active[0] and not relay._active[1])
	for packet in previous_pair:packet[2].call(_packet("stale"))
	assert(relay.request(3,"Privacy check",{}))
	_reply("fresh")
	assert(answers.back()==[3,"fresh","Privacy check"])
	relay._mock_send=Callable()
	assert(_chat_ui())
	assert(relay.requests==0)
	root.get_node("Music").silence()
	await create_timer(.3).timeout
	print("RELAY RECOVERY PASS")
	quit()

func _chat_ui() -> bool:
	book.settings.clear()
	book.locale=0
	var app=load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	app.set_process(false)
	app.School.sync_day()
	app.chat(84)
	relay._mock_send=_mock
	app.input.text="今天好吗？"
	app.input.get_meta("send_button").pressed.emit()
	assert(not app.input.editable and app._pending_chat)
	relay._active[relay.CHAT].deadline=0
	relay._process(0.0)
	assert(app.input.editable and app._pending_chat.is_empty() and "下条重试联网" in app.typing.text)
	assert("今天好吗？" in book.hero.recollections[84] and app._use_relay)
	app.input.text="明天呢？"
	app.input.text_submitted.emit(app.input.text)
	_reply("1|我明天去湖边。")
	assert(app.input.editable and app.speech.text=="我明天去湖边。" and "联网 AI" in app._said.text)
	app._use_relay=false
	var count=sent.size()
	app.input.text="只在本机"
	app.input.text_submitted.emit(app.input.text)
	assert(sent.size()==count and "本地回复" in app._said.text)
	relay._mock_send=Callable()
	app.title()
	return true
