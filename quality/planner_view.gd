extends SceneTree

var book
var app
var planner

func _initialize():
	if "--demo-test" not in OS.get_cmdline_user_args() or DisplayServer.get_name()!="headless":
		quit(1)
		return
	run.call_deferred()

func _control(id:String):
	var node=app.ui.find_child(id,true,false)
	assert(node and node.is_visible_in_tree(),id)
	return node

func _press(id:String):
	var button=_control(id)
	assert(button is Button and not button.disabled,id)
	button.pressed.emit()

func _layout():
	await process_frame
	await process_frame
	for button in app.panel_root.find_children("*","Button",true,false):
		if not button.is_visible_in_tree():continue
		var rect=button.get_global_rect()
		assert(rect.position.x>=0 and rect.end.x<=1281,str(button.name,rect))
		assert(rect.size.y>=42,str(button.name,rect))

func _check_roster():
	var schedule=app.world.schedule
	schedule.refresh()
	for page in 6:
		if page:_press("PlannerPage%d"%page)
		await _layout()
		for i in range(page*15,mini(88,page*15+15)):
			var now=planner.person_now(i)
			var steps=planner.person_day(i)
			assert(steps.size()>1)
			var previous=-1
			for step in steps:
				assert(step.size()==3 and step[0]>previous and step[1] in range(35))
				assert(step[2] is String and step[2].length()>0)
				previous=step[0]
			if i<85:
				var real=schedule.current[i]
				assert(now.area==real.area and now.room==(-3 if real.task==0 else real.room))
				assert(now.activity==schedule.description(i))
				assert(steps==schedule.itinerary(i))
			var summary=_control("PlannerNow%d"%i).text
			assert(now.activity in summary and book.place(now.area) in summary)
			assert(not app.ui.find_child("PlannerPlan%d"%i,true,false))
			assert(planner._plan(i) not in summary)
			assert(book.Feelings.status(i) in _control("PlannerHearts%d"%i).text)
			assert(_control("PlannerDay%d"%i) is Button)
			_press("PlannerDay%d"%i)
			var plan=_control("PlannerOriginalPlan").text
			assert(book.Daily.title(i) in plan and plan==planner._plan(i))
			assert(now.activity in _control("PlannerCurrent").text)
			if i<85:
				var find=_control("PlannerFind")
				assert(find.disabled==(now.room==-3))
				if now.room==-4:assert(find.text==book.pick("等下车","Wait for stop"))
			app.back_action.call()
			if i%5==4:await process_frame
		await _layout()
		var who=mini(page*15+14,87)
		var scroll=_control("PlannerRoster").get_parent()
		scroll.scroll_vertical=10000
		var y=scroll.scroll_vertical
		_press("PlannerDay%d"%who)
		await _layout()
		var list=_control("PlannerTimeline")
		var steps=planner.person_day(who)
		assert(list.get_child_count()==steps.size())
		for j in steps.size():assert(list.get_child(j).get_child(2).text==steps[j][2])
		assert(planner.person_now(who).activity in _control("PlannerCurrent").text)
		assert(_control("CurrentStop").get_global_rect().intersects(list.get_parent().get_global_rect()))
		if page==5:
			_press("HeartLink87")
			assert(app.hearts_view.source==87)
			app.back_action.call()
			assert(planner.viewed_person==87)
		app.back_action.call()
		await _layout()
		assert(planner.viewed_page==page and planner.viewed_person==-1)
		assert(abs(planner._offset()-y)<=1)
	_press("PlannerHearts85")
	assert(app.hearts_view.source==85)
	app.back_action.call()
	await _layout()
	assert(planner.viewed_page==5 and planner.viewed_person==-1)

func _on_board():
	var schedule=app.world.schedule
	for i in 85:
		for stop in schedule.plans[i]:
			if stop[2]!=schedule.DayPlan.SCHOOL_RIDE:continue
			book.hero.time=stop[0]
			var now=planner.person_now(i)
			assert(now.room==-4 and now.area==stop[1])
			var steps=planner.person_day(i)
			assert(steps[planner._current_step(steps)][2]==now.activity)
			planner.open(floori(i/15.0))
			var onboard=book.pick("在车上","On board")
			assert(onboard in _control("PlannerNow%d"%i).text)
			_press("PlannerDay%d"%i)
			await _layout()
			assert(onboard in _control("PlannerCurrent").text)
			var button=_control("PlannerFind")
			assert(not button.disabled and button.text==book.pick("等下车","Wait for stop"))
			var arrival=schedule.current[i].when
			var before=book.hero.time
			var to=schedule.current[i].next
			_press("PlannerFind")
			assert(app.wayfinder.walking and app.wayfinder.manual.area==to and book.hero.time==before)
			for step in 2100:
				if book.hero.time>=arrival:break
				app.world._process(.04)
				if step%4==0:app.wayfinder.update()
				if app.has_node("DoorTransition"):await create_timer(.4).timeout
			print("ON BOARD arrival ",[to,arrival,book.area,book.pos,book.hero.time])
			assert(book.area==to and book.hero.time>=arrival and planner.person_now(i).room!=-4)
			app.wayfinder.cancel()
			return
	assert(false,"Missing school bus passenger")

func _transitions():
	var h=book.hero
	var schedule=app.world.schedule
	for minute in [470,600,1033,1155,1175,1260,1380]:
		h.time=minute
		for i in 85:
			var now=planner.person_now(i)
			var steps=planner.person_day(i)
			var active=steps[planner._current_step(steps)]
			assert(active[1]==now.area and active[2]==now.activity,str(i," / ",minute))
			if now.room>=0:
				assert(now.area==17 and now.room==app.School.group(i))
			if schedule.current[i].task==0:assert(now.room==-3)
	# 约见和同行都是临时安排，切换时不能显示过时的位置。
	h.time=952
	h.circle.meeting=[1,h.day,19]
	assert(planner.person_now(1).area==19)
	h.circle.walk=[1,980,25,-2]
	var walking=planner.person_now(1)
	assert(walking.room==-2 and walking.area==25)
	var steps=planner.person_day(1)
	assert(steps[planner._current_step(steps)][2]==walking.activity)
	h.circle.walk=[]
	h.circle.meeting=[]
	h.time=1033
	schedule.refresh()

func _family():
	var h=book.hero
	book.enter(23,true,Vector2(640,540))
	h.house.floor=1
	for day in [0,5,6,106]:
		h.day=day
		book.today=book.calendar(day)
		book.Daily.prepare()
		if day==106:assert(not book.today.school and day%7<5)
		for i in range(85,88):
			var rows=planner.person_day(i)
			assert(rows.size()>=10)
			var last=-1
			var activities={}
			for row in rows:
				assert(row[0]>last and row.size()==3)
				last=row[0]
				h.time=last
				var current=planner.person_now(i)
				assert(current.area==row[1] and current.activity==row[2])
				if current.room==-1:activities[current.activity]=true
			assert(activities.size()>=6)
		for minute in [420,454,455,474,475,479,480,720,890,929,930,939,940,1033,1050,1140,1174,1175,1215,1319,1320]:
			h.time=minute
			var present=app.world.relatives()
			app.people_map._read()
			for i in range(85,88):
				var now=planner.person_now(i)
				var mapped=app.people_map.snapshot[i]
				assert(mapped.area==now.area and mapped.room==now.room and mapped.activity==now.activity)
				var steps=planner.person_day(i)
				var active=steps[planner._current_step(steps)]
				assert(active[1]==now.area and active[2]==now.activity)
				if minute==420 and i==85:assert(book.pick("早报","paper") in now.activity)
				if minute==420 and i==86:assert(book.pick("烤箱","Oven") in now.activity)
				if minute==890 and i==86 and day!=6:assert(book.pick("订单","orders") in now.activity)
				if minute==1175 and i==87:assert(book.pick("收音机","Radio") in now.activity)
				assert((now.room==-1)==present.has(i-85),str(day," ",minute," ",i))
				if now.room==-1:assert(now.area==23)
				else:assert(now.room==-3)
				if minute==1140:assert(now.activity==book.Daily.title(i))
				if day==0 and minute==480:
					assert(now.room==-3 and now.area==[25,30,17][i-85])
					if i==87:assert(book.pick("小学部","elementary") in now.activity)
		h.time=1140
		for i in range(85,88):
			h.daily.rows[i][5]=2
			assert(planner.person_now(i).activity!=book.Daily.title(i))
			assert(planner._plan(i)==book.pick("按原来的安排活动","Keeping to the usual routine"))
	h.day=0
	book.today=book.calendar(0)
	h.time=1033
	book.Daily.prepare()

func _incoming():
	# 直接注入本地构造的计划回调，不发请求。
	var d=book.hero.daily
	var before=book.Daily.title(84)
	var data=[]
	for i in 88:
		var r=d.rows[i]
		if i>r[2]:continue
		data.append([i,9 if i>=85 else (r[1]+1)%9,0,0,0,0])
	planner.pending=d
	assert(root.get_node("Relay").configure("https://example.invalid/v1","demo","test-session"))
	planner.open(5)
	_press("PlannerDay84")
	await _layout()
	var scroll=_control("PlannerTimeline").get_parent()
	scroll.scroll_vertical=65
	var y=scroll.scroll_vertical
	assert(book.pick("AI 正在安排今天","Planning online")==planner.badge())
	planner._result(JSON.stringify(data))
	await _layout()
	assert(d.online and planner.viewed_person==84 and planner.viewed_page==5)
	assert(book.Daily.title(84)!=before and book.Daily.title(84) in _control("PlannerOriginalPlan").text)
	assert(abs(planner._offset()-y)<=1)
	app.back_action.call()
	assert(planner.person_now(84).activity in _control("PlannerNow84").text)
	_press("PlannerDay84")
	assert(book.Daily.title(84) in _control("PlannerOriginalPlan").text)
	app.back_action.call()
	book.hero.time=1140
	for i in range(85,88):assert(planner.person_now(i).activity==book.Daily.title(i))
	app._use_relay=false

func run():
	book=root.get_node("Book")
	book.typeface=load("res://art/NotoSansCJKsc-Medium.otf")
	book.reset()
	book.option("ai_dialogue",false)
	app=load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	app.set_process(false)
	app.world.set_process(false)
	app.playing=true
	planner=app.planner
	for locale in 2:
		book.reset()
		book.move_in()
		book.hero.welcome=true
		book.locale=locale
		app.School.sync_day()
		book.hero.time=1033
		book.enter(17,true,Vector2(640,540))
		app.world.load_area()
		assert(book.today.month==9 and book.today.num==7 and book.clock(book.hero.time)=="17:13")
		app.phone()
		var opened=false
		for button in app.ui.find_children("*","Button",true,false):
			if button.text==book.pick("大家","Plans"):
				button.pressed.emit()
				opened=true
				break
		assert(opened)
		assert(planner._place(1,{"area":17,"room":-4})==book.place(17)+book.pick(" · 在车上"," · On board"))
		var saved=book.hero.duplicate(true)
		await _check_roster()
		assert(book.hero==saved)
		_transitions()
		await _on_board()
		_family()
		await _incoming()
		assert(planner.person_now(-1).is_empty() and planner.person_day(88).is_empty())
	assert(root.get_node("Relay").requests==0)
	app.title()
	root.get_node("Music").silence()
	await create_timer(.35).timeout
	print("PLANNER VIEW PASS")
	quit()
