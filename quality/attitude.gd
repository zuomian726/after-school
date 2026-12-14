extends SceneTree

var app
var book
var stance
var transfer

func _initialize():
	if "--demo-test" not in OS.get_cmdline_user_args():
		quit(1)
		return
	call_deferred("run")

func send(line:String):
	app.input.text=line
	app.input.text_submitted.emit(line)
	assert(not app.input.text and not app._pending_chat)
	return app.speech.text

func run():
	book=root.get_node("Book")
	book.typeface=load("res://art/NotoSansCJKsc-Medium.otf")
	transfer=load("res://game/transfer.gd")
	stance=transfer.Disposition
	book.reset()
	app=load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	app.set_process(false)
	app._use_relay=false
	assert(transfer.stage(8)==transfer.OFF and stance.kind(15)==stance.OFF)
	for locale in 2:
		book.reset()
		book.move_in()
		book.locale=locale
		app.School.sync_day()
		var h=book.hero
		var initial=[]
		for i in 25:initial.append(stance.kind(i))
		assert(initial.count(stance.KIND)==7 and initial.count(stance.MEAN)==3)
		assert(initial.count(stance.COLD)==2 and initial.count(stance.NEUTRAL)==13)
		for gender in 3:
			h.gender=gender
			h.look.skin=gender
			h.look.style=gender
			for i in 25:assert(initial[i]==stance.kind(i))
		h.mood=55
		h.energy=42
		var before=book.snapshot()
		for i in 25:
			transfer.opening(i)
			transfer.context(i,0)
			transfer.opinion(i)
		assert(book.snapshot()==before)
		var why=book.pick("为什么讨厌我？","Why do you dislike me?")
		var hello=book.pick("你好","Hello")
		var stop=book.pick("别再这样，改回来","Stop it. Fix it.")
		app.chat(11,"",-1,true)
		send(hello)
		assert(h.energy==42 and not stance.occurred(11))
		app.chat(11)
		assert(h.energy==42)
		send(hello)
		assert(h.energy==48 and stance.occurred(11))
		send(hello)
		assert(h.energy==48)
		app.chat(15)
		assert(stance.label(15) in app._chat_detail.text)
		assert(book.pick("讨厌","dislike") in send(why))
		h.gifts=3
		app.Home.add(6,1)
		for i in [10,15,8,12,18]:
			var hearts=h.hearts[i]
			app.give(i,0)
			app.give_handmade(i,6)
			assert(h.gifts==3 and app.Home.count(6)==1 and h.gifted[i]==-1 and h.hearts[i]==hearts)
			h.trust[i]=9
			assert(transfer.stage(i)==transfer.GUARDED)
		app.chat(8)
		var v=h.mood
		send(hello)
		assert(h.mood==v-4 and h.rival[8]==1 and stance.can_object(8))
		assert(app._incident_note.visible and app._protest.visible)
		var context=app._dialogue_context({"who":8,"activity":app.world.schedule.current[8],"gesture":0,"branch":{}})
		assert(context.transfer.incident and context.transfer.attitude==stance.label(8))
		app.input.text=hello
		app._protest.pressed.emit()
		assert(app.input.text==hello and not app._protest.visible)
		assert(stance.kind(8)==stance.RESPECT and h.respect[8]==1)
		send(stop)
		assert(h.respect[8]==1 and h.mood==v-4)
		app.chat(12)
		send(hello)
		assert(h.energy==44 and stance.can_object(12))
		send(stop)
		assert(stance.challenged(12) and stance.kind(12)==stance.MEAN)
		h.field.done[12]=int(h.day)
		assert(stance.kind(12)==stance.RESPECT)
		h.field.done[15]=int(h.day)
		assert(stance.kind(15)==stance.RESPECT and not stance.wary(15))
		app.chat(18)
		send(hello)
		assert(stance.can_object(18) and h.mood==v-9)
		h.together.stories[2].played=true
		assert(stance.kind(18)==stance.RESPECT)
		h.together.stories[0].leaked=true
		assert(stance.wary(5))
		h.together.stories[0].healed=true
		assert(stance.kind(5)==stance.RESPECT)
		h.together.stories[0].stage=4
		h.together.stories[0].outcome=3
		h.together.album.append([h.day,0,0,3])
		assert(stance.kind(1)==stance.COLD)
		app.chat(10)
		send(stop)
		assert(stance.kind(10)==stance.COLD)
		app.chat(6)
		send(book.pick("闭嘴","Shut up"))
		assert(stance.kind(6)==stance.HURT and not stance.occurred(6))
		send(book.pick("对不起","Sorry"))
		assert(stance.kind(6)==stance.KIND)
		var saved=book.parse_save(book.snapshot())
		assert(saved and h.partner==-1)
		book.restore(saved)
		h=book.hero
		assert(stance.occurred(8) and stance.challenged(8) and stance.kind(8)==stance.RESPECT)
		book.rest(h.day+1)
		app.School.sync_day()
		h.field.done[1]=int(h.day)
		assert(stance.kind(1)==stance.RESPECT)
		app.chat(8)
		var mood=h.mood
		send(hello)
		assert(h.mood==mood and h.rival[8]==1 and h.partner==-1)
		await process_frame
	assert(root.get_node("Relay").requests==0)
	app.queue_free()
	root.get_node("Music").silence()
	await create_timer(.45).timeout
	print("ATTITUDE PASS")
	quit()
