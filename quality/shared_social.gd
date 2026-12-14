extends SceneTree

var app
var book
var data
var social

func _initialize():
	if "--demo-test" not in OS.get_cmdline_user_args():
		quit(1)
		return
	call_deferred("run")

func button(label:String):
	for node in app.ui.find_children("*","Button",true,false):
		if node.is_visible_in_tree() and node.text==label:return node
	return null

func check_schedule():
	var h=book.hero
	var clock=app.world.schedule
	h.day=2
	book.today=book.calendar(h.day)
	app.School.sync_day()
	for weather in [0,2]:
		book.today.weather=weather
		h.time=810
		clock.refresh()
		for i in social.MEMBERS:
			var slot=data.gathering(i,data.OPEN)
			assert(slot and clock.current[i].room!=null)
			assert(clock._special(i,810).is_empty())
			assert([data.OPEN,slot[1],slot[5+book.locale]] in clock.itinerary(i))
		h.time=data.OPEN+1
		clock.refresh()
		for i in social.MEMBERS:
			var slot=data.gathering(i,h.time)
			var now=clock.current[i]
			assert(now.gathering and [now.area,now.room,now.task,now.pos]==slot.slice(1,5))
			assert(clock.description(i)==slot[5+book.locale])
			var prior=-1
			for row in clock.itinerary(i):
				assert(row[0]>prior)
				prior=row[0]
	h.circle.meeting=[1,h.day,19]
	clock.refresh()
	assert(clock.current[1].when==app.Bonds.START)
	assert(clock.current[1].next==19)
	h.time=app.Bonds.START
	clock.refresh()
	assert(clock.current[1].area==19 and not clock.current[1].get("gathering",false))
	h.circle.walk=[1,990,25,-2]
	clock.refresh()
	assert(clock.current[1].area==25)
	h.circle.walk=[]
	h.circle.meeting=[]
	h.house.visitors=[1,h.day]
	clock.refresh()
	assert(clock.current[1].area==23)
	h.house.visitors=[]
	clock.refresh()
	assert(clock.current[1].gathering)
	var s=h.together.stories[0]
	s.stage=4
	s.outcome=1
	clock.refresh()
	assert(not clock.current[1].get("gathering",false))
	s.stage=0
	s.outcome=0
	h.time=data.CLOSE
	clock.refresh()
	assert(not clock.current[1].get("gathering",false))

func check_lessons():
	var h=book.hero
	for i in 3:
		var course=social.CLASSES[i]
		var tested=false
		for slot in 14*app.School.STARTS.size():
			var day=h.day+floori(slot/float(app.School.STARTS.size()))
			var period=slot%app.School.STARTS.size()
			if not book.calendar(day).school:continue
			if app.School.subject(day,app.School.group(-1),period)!=course:continue
			book.rest(day)
			app.School.sync_day()
			h.time=app.School.ENDS[period]
			tested=true
			var label=book.word(social.LEADS[i])
			h.school.marked[period]=0
			app.lesson_recap(course,period)
			assert(button(label)==null)
			h.school.marked[period]=1
			for active in [false,true]:
				if active:app.lesson_scene(course,period)
				else:app.lesson_recap(course,period)
				var link=button(label)
				assert(link!=null)
				link.pressed.emit()
				assert(h.together.stories[i].lead and app.back_action.is_valid())
				assert(button(book.pick("看放学后的约定","See plans after class"))!=null)
				assert(h.together.skills[5]==i+1)
				app.back_action.call()
				assert(button(label)!=null)
				link.pressed.emit()
				assert(button(label)!=null)
			break
		assert(tested)

func run():
	book=root.get_node("Book")
	book.typeface=load("res://art/NotoSansCJKsc-Medium.otf")
	social=load("res://game/together_social.gd")
	data=social.Data
	book.reset()
	app=load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	app.set_process(false)
	app._use_relay=false
	for locale in 2:
		book.reset()
		book.locale=locale
		var h=book.hero
		assert(social.memory(1).is_empty() and social.memory(4).is_empty())
		h.together.stories[1].lead=true
		assert(social.visible(1) and social.update(1).is_empty())
		assert(social.memory(17)[0]==book.word(social.CLASS_MEMORY[1]))
		h.together.stories[1].lead=false
		check_schedule()
		h.time=970
		app.world.schedule.refresh()
		var before=h.together.duplicate(true)
		for i in 3:
			var story=h.together.stories[i]
			story.stage=3
			story.score=2
			for who in social.CAST[i]:
				app.chat(who,"",-1,true)
				var title=book.word(social.TITLES[i])
				var entry=button(title)
				assert(entry!=null)
				entry.pressed.emit()
				var opened=false
				for heading in app.ui.find_children("*","Label",true,false):
					if heading.text.begins_with(title+"    /"):opened=true
				assert(opened)
				app.chat(who,"",-1,true)
				var context=app._dialogue_context({"who":who,"activity":app.world.schedule.current[who],"gesture":0,"branch":{}})
				assert(context.together.title==title and context.together.best_score==2)
				app.send_message(title+"?")
				assert("2/3" in app.speech.text and app._pending_chat.is_empty())
				for outcome in range(1,5):
					story.stage=4
					story.outcome=outcome
					var result=social.ask(who,title.to_lower(),"")
					assert(result and result[0]==book.word(social.ENDINGS[who][outcome-1]))
					story.late=true
					assert(social.memory(who)[0]!=result[0])
					story.late=false
				story.stage=3
				story.outcome=0
			story.stage=4
			story.outcome=4
			var absent=social.update(i)
			story.late=true
			assert(absent!=social.update(i))
		var ball=h.together.stories[0]
		ball.leaked=true
		assert(social.memory(5)[1]==6)
		ball.healed=true
		assert(social.memory(5)[1]==1)
		var posts=h.network.posts.duplicate(true)
		app.network.open()
		assert(posts==h.network.posts)
		for i in 3:
			var found=false
			for label in app.ui.find_children("*","Label",true,false):
				if label.text==social.update(i):found=true
			assert(found)
		h.together=before
		h.group=0
		check_lessons()
		await process_frame
	assert(root.get_node("Relay").requests==0)
	app.queue_free()
	root.get_node("Music").silence()
	await create_timer(.35).timeout
	print("SHARED SOCIAL PASS")
	quit()
