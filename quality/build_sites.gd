extends SceneTree

var app
var b
var s
var a
var h

func _initialize():
	if "--demo-test" not in OS.get_cmdline_user_args():
		quit(1)
		return
	call_deferred("run")

func _go(i:int,time:int=960):
	b.enter(s.AREAS[i],i in [0,3,6],Vector2(620,470))
	h.time=time
	h.energy=100
	s.open(i)
	a=load("res://game/build_activities.gd").new()
	a.app=app
	a.site=s

func _date(day:int):
	h.day=day
	b.today=b.calendar(day)
	app.School.sync_day()

func _render():
	await process_frame
	await process_frame
	for btn in app.ui.find_children("*","Button",true,false):
		var r=btn.get_global_rect()
		assert(r.position.x>=-1 and r.end.x<=1281,btn.text)

func _shot(label:String):
	if "--site-shots" not in OS.get_cmdline_user_args() or DisplayServer.get_name()=="headless":return
	await create_timer(.22).timeout
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png("user://"+label+".png")==OK)

func _press_suffix(label:String):
	for btn in app.ui.find_children("*","Button",true,false):
		if btn.text.ends_with(label) and not btn.disabled:
			btn.pressed.emit()
			return
	assert(false,label)

func run():
	b=root.get_node("Book")
	b.reset()
	app=load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	app.playing=true
	app.set_process(false)
	h=b.hero
	_date(5)
	app.world.load_area()
	s=load("res://game/together_sites.gd").new()
	s.setup(app)
	assert(s.valid(s.fresh()) and not s.valid({}))
	for bad in [{"days":[]},{"adopt":2},{"style":[0,0,2,0,0,0,0,0]},{"best":4},{"care":true},{"sales":-1},{"name":1}]:
		var state=s.fresh()
		state.merge(bad,true)
		assert(not s.valid(state))
	var data=h.together
	for i in [0,1,3,4,5,7]:
		b.locale=i%2
		_go(i)
		assert(data.sites[i]==0)
		h.energy=0
		s._select(i,2,2)
		assert(data.sites[i]==0)
		h.energy=100
		s._work(i,0)
		await _render()
		if i==4:await _shot("build")
		_rhythm(app.ui.find_child("RushLane",true,false))
		_press_suffix(s.P.WORK[i][1][2+b.locale])
		assert(h.time==960 and data.sites[i]==0)
		for n in 3:_press_suffix(s.P.WORK[i][n][2+b.locale])
		assert(data.sites[i]==1 and h.time==980 and h.energy==96)
		assert(b.read_save(b.path(0)).together.sites[i]==1)
		var money=h.money
		h.money=0
		s._finish(i,2)
		assert(data.sites[i]==1 and h.time==980)
		h.money=money
		var choice=1+i%2
		_press_suffix(b.word(s.P.PLANS[i][choice-1]))
		s._finish(i,choice)
		assert(data.sites[i]==2 and data.build.style[i]==choice)
		assert(h.money==money-(8 if choice==2 else 0) and h.energy==93)
		assert(h.time==(995 if choice==2 else 1015))
		var count=0
		for e in data.album:
			if e[1]==1 and e[2]==i and e[3]==choice:count+=1
		assert(count==1)
		if i==4:assert(h.familiarity[0]==1)
		await _render()
	for i in [2,6]:
		_go(i)
		assert(data.sites[i]!=2)
		data.sites[i]=2
	for lang in 2:
		b.locale=lang
		for i in 8:
			_go(i)
			await _render()
	_go(1)
	a._visit(1,21,0)
	a._visit(1,21,0)
	assert(h.time==980 and h.trust[21]==1)
	_go(2)
	a._visit(2,0,1)
	assert(h.time==995 and data.skills[5]>0)
	_go(3)
	a._publish(1)
	assert(h.time==960)
	a._publish(0)
	a._publish(0)
	assert(h.time==975 and not a._ready_for(3))
	_go(4)
	var cash=h.money
	a._buy(2)
	assert(h.money==cash-7 and h.study>=2)
	a._order(0,0)
	for j in 3:_press_suffix(b.word(s.P.GOODS[a._request(j)]))
	assert(h.work==5 and h.money==cash+10 and data.build.best==3)
	assert(data.build.sales==3 and a._shift_block()!="")
	_go(7)
	var pet=h.pet
	a._adopt(1)
	a._adopt(2)
	assert(h.pet!=pet and data.build.name==1)
	a._care()
	a._care()
	assert(data.build.care==1)
	a._switch_pet()
	assert(h.pet==pet)
	_go(6)
	a._lights(0)
	for j in 3:a._light(j,a._cue(j))
	assert(not a._ready_for(6))
	_go(5)
	a._play(5,1)
	assert(app.screen=="menu")
	a._wait()
	assert(h.time==1080)
	for i in [0,5]:
		_go(i,1100)
		a._play(i,1)
		assert(app.screen=="match")
		for node in app.ui.get_children():
			if node.has_signal("complete"):
				node.emit_signal("complete",2,3)
				break
		assert(data.build.days[i]==5 and h.time==1175)
	_date(7)
	_go(3)
	assert(a._ready_for(3))
	a._publish(0)
	_date(370)
	_go(6)
	assert(a._ready_for(6))
	assert(s.valid(data.build) and not b.parse_save(b.snapshot()).is_empty())
	await _shifts()
	app.playing=false
	root.get_node("Music").silence()
	app.queue_free()
	await create_timer(.2).timeout
	print("BUILD SITES PASS")
	quit()

func _rhythm(lane):
	var was=lane.run.score
	var key=InputEventKey.new()
	key.pressed=true
	key.keycode=KEY_S
	lane._input(key)
	assert(lane.run.slow)
	lane.phase=lane.TARGET
	key.keycode=KEY_F
	lane._input(key)
	lane._input(key)
	assert(lane.hits==1 and lane.run.score==was+200)
	var touch=InputEventScreenTouch.new()
	touch.pressed=true
	touch.position=Vector2(270,34)
	lane.lock=false
	lane._gui_input(touch)
	assert(lane.hits==2 and lane.run.score==was+400)
	touch.position.x=lane.size.x-45
	lane._gui_input(touch)
	assert(not lane.run.slow)

func _pack(counter):
	var items=counter.recipe
	for mask in range(1<<items.size()):
		var bags=[[],[]]
		var order=[]
		for soft in [false,true]:
			for j in items.size():
				var tag=counter.Shift.GOODS[items[j]][2]
				if (tag==counter.Shift.SOFT)!=soft:continue
				var bag=(mask>>j)&1
				bags[bag].append(items[j])
				order.append([j,bag])
		if bags[0].size()>3 or bags[1].size()>3 or counter.Shift.pack_error(bags):continue
		for pair in order:
			counter.controls[pair[0]].pressed.emit()
			counter.bag_buttons[pair[1]].pressed.emit()
		counter.serve.pressed.emit()
		return
	assert(false,"No valid bag assignment")

func _answer(game):
	match game.job:
		0:game._insert(game.target)
		1:
			for id in 4:
				for n in game.amounts[id]:game._pick(id)
			game._send()
		2:
			game._oven()
			game.meter.value=game.meter.center
			game._oven()
		3:
			var due=game.target
			for id in [3,2,1,0]:
				var value=[1,2,5,10][id]
				while due>=value:
					game._pick(id)
					due-=value
			game._send()
		4:
			for id in game.counter.recipe:game.counter.controls[id].pressed.emit()
			game.counter.serve.pressed.emit()
		5:_pack(game.counter)

func _shifts():
	var jobs=app.town.jobs
	var game=jobs.games
	for id in 6:
		_date(378+id)
		h.energy=100
		h.time=945
		b.enter(jobs.SITES[id],true,Vector2(600,520))
		for practice in [true,false]:
			b.locale=int(practice)
			var cash=h.money
			var initial=h.time
			game.start(id,2 if practice else 0,practice)
			assert(game.active)
			for j in 3:
				await _render()
				if j==1 and id in [4,5]:await _shot("order-%d-%d"%[id,b.locale])
				_rhythm(game.lane)
				_answer(game)
				assert(game.answered and game.score==j+1 and game.run.combo==j+1)
				assert(game.lane.live==false and game.next.visible)
				var old=game.next
				old.pressed.emit()
				old.pressed.emit()
				assert(game.order==j+1)
			assert(not game.active and game.run.peak==3)
			assert(game.run.score==3000)
			if practice:assert(h.money==cash and h.time==initial)
			else:
				assert(h.money>cash and h.time>initial and h.town.history[0][3]==3)
				assert(not b.read_save(b.path(0)).is_empty())
	print("6 JOBS / 36 ORDERS / KEY + TOUCH / COMBOS OK")
