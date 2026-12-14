extends SceneTree

const Gait = preload("res://game/gait.gd")
var Attention
var book
var app
var world
var life

func _initialize():
	if "--demo-test" not in OS.get_cmdline_user_args():
		quit(2)
		return
	call_deferred("run")

func visit(day:int,minute:int,area:int,inside:bool,room:int=-1):
	book.hero.day=day
	book.today=book.calendar(day)
	book.hero.time=minute
	app.School.sync_day()
	book.enter(area,inside,Vector2(627,550))
	book.hero.classroom=room
	if area==23:book.hero.house.floor=1
	world.load_area()
	life.next_call=INF

func tick(frames:int):
	for frame in frames:life.update(world,1.0/30.0)

func directions():
	for rate in [30,60,120]:
		for i in 4:
			var gait=Gait.new(33)
			var axis=[Vector2.DOWN,Vector2.UP,Vector2.RIGHT,Vector2.LEFT][i]
			assert(Attention.direction(axis*72,(i+1)%4)==i)
			for frame in rate:
				gait.advance(axis*62/rate,1.0/rate,129)
				gait.orient(1.0/rate,false)
			for frame in rate*4:
				gait.advance(Vector2.ZERO,1.0/rate,129)
				gait.orient(1.0/rate,false)
			assert(gait.facing==i and not gait.walking)
			gait.orient(0,true,(i+1)%4)
			assert(gait.facing==(i+1)%4)
			gait.orient(0,true)
			assert(gait.facing==0)
	return true

func classroom():
	visit(0,520,17,true,0)
	assert(world.neighbors.size()>=5)
	tick(42)
	for index in world.neighbors:
		var actor=life.actors[index]
		assert(actor.task==2 and actor.gait.facing==1)
		assert(actor.act in [0,1,7])
	var who=world.neighbors[0]
	var student=life.actors[who]
	book.pos=student.pos+Vector2(64,0)
	tick(40)
	assert(student.gait.facing==1)
	life.react(who,1)
	assert(student.gait.facing==2)
	tick(10)
	for index in world.neighbors:
		if index!=who:assert(life.actors[index].gait.facing==1)
	tick(60)
	assert(student.gait.facing==1)
	return true

func courtyard():
	visit(0,460,17,false)
	var poses={}
	for index in 5:
		var actor=life.actors[index]
		poses[actor.gait.facing]=true
	assert(poses.size()>=2)
	var actor=life.actors[1]
	var before=actor.gait.facing
	book.pos=actor.pos+Vector2(-57,0)
	tick(10)
	assert(actor.gait.facing==before and not actor.noticed)
	life.caller=1
	life.call_until=life.clock+3
	life.origin=book.pos
	book.pos=actor.pos+Vector2(-106,0)
	tick(12)
	assert(actor.gait.facing==3 and actor.act==8)
	life.caller=-1
	return true

func household():
	visit(5,1100,23,true)
	var times={}
	var habits={}
	for i in [85,86,87]:
		var actor=life.actors[i]
		assert(actor.gait.facing==Attention.focus(world,i,actor,actor.act,true))
		times[actor.until]=true
		habits[i]=[actor.act]
	assert(times.size()>1)
	for frame in 450:
		life.update(world,.1)
		for i in habits:
			var actor=life.actors[i]
			if actor.act not in habits[i]:habits[i].append(actor.act)
	for i in habits:assert(habits[i].size()>=2)
	return true

func residents():
	var rhythms={}
	var jobs={}
	for index in range(25,85):
		var routine=[]
		for step in 4:routine.append(Attention.activity(index,6,step,0,5))
		jobs[str(routine)]=true
		rhythms[Attention.dwell(index,0)]=true
	assert(jobs.size()>=10 and rhythms.size()>12)
	visit(3,927,31,false)
	for index in life.actors:
		assert(life.actors[index].gait.facing in range(4))
	return true

func meeting():
	# Find a real paired stop in today's plan rather than hardcoding names.
	for day in range(1,5):
		visit(day,966,17,false)
		for index in 85:
			var other=Attention.partner(world.schedule,index)
			if other<=index:continue
			var state=world.schedule.current[index]
			visit(day,966,state.area,state.room!=-2,state.room if state.room>=0 else -1)
			if not life.actors.has(index) or not life.actors.has(other):continue
			var a=life.actors[index]
			var b=life.actors[other]
			var offset=b.pos-a.pos
			if offset.length()>=265 or absf(absf(offset.x)-absf(offset.y))<40:continue
			tick(8)
			assert(a.partner==other and b.partner==index)
			assert(a.gait.facing==Attention.direction(offset,0))
			assert(b.gait.facing==Attention.direction(-offset,0))
			return true
	return false

func run():
	Attention=load("res://game/attention.gd")
	book=root.get_node("Book")
	book.reset()
	book.typeface=load("res://art/NotoSansCJKsc-Medium.otf")
	app=load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	app.set_process(false)
	world=app.world
	world.active=false
	life=world.life
	for test in [directions,classroom,courtyard,household,residents,meeting]:
		if not test.call():
			push_error("Attention check failed: "+str(test))
			quit(1)
			return
	root.get_node("Music").silence()
	await create_timer(.3).timeout
	app.queue_free()
	await process_frame
	await process_frame
	print("ATTENTION PASS")
	quit()
