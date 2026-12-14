extends SceneTree

# 在独立副本中运行 --headless --script quality/stroll.gd -- --demo-test
var book
var app
var world
var samples=0
var longest={}
var seen={}
var stops=0

func _initialize():
	if "--demo-test" not in OS.get_cmdline_user_args():
		quit(2)
		return
	call_deferred("run")

func visit(day:int,minute:float,area:int,inside:bool):
	book.hero.day=day
	book.today=book.calendar(day)
	book.hero.time=minute
	app.School.sync_day()
	book.enter(area,inside,Vector2(635,436))
	if area==23:book.hero.house.floor=1
	world.load_area()
	world.life.next_call=INF

func walk(seconds:int,fps:int):
	var dt=1.0/fps
	for frame in seconds*fps:
		var previous={}
		for i in world.life.actors:previous[i]=world.person_pos(i)
		book.advance(dt*2)
		world.update_people()
		world.life.update(world,dt)
		for i in world.life.actors:
			if not previous.has(i):continue
			var a=world.life.actors[i]
			var speed=previous[i].distance_to(a.pos)*fps
			var group="family" if i>=85 else "companion" if book.Bonds.walking(i) else "route" if a.task==12 else "local"
			var limit={"family":60,"route":94,"local":75,"companion":149}[group]
			assert(speed<limit+.1,"speed or teleport %s %s %s"%[group,i,speed])
			longest[group]=maxf(longest.get(group,0),speed)
			assert(a.gait.facing in range(4))
			if speed<.01:stops+=1
			seen[i]=true
			samples+=1

func run():
	book=root.get_node("Book")
	book.reset()
	app=load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	world=app.world
	visit(0,460,17,false)
	for i in 5:assert(i in world.neighbors)
	# 走近时留出点击时间，重新打开同一地点不重置站位。
	var start=world.person_pos(0)
	book.pos=start+Vector2(95,0)
	walk(1,60)
	assert(start.distance_to(world.person_pos(0))<1 and not world.life.actors[0].walk)
	world.load_area()
	assert(world.person_pos(0).is_equal_approx(start))
	world.life.next_call=INF
	walk(11,30)
	visit(5,1090,23,true)
	walk(48,20)
	for i in [85,86,87]:assert(seen.has(i))
	for area in [17,18,24,25,30,31,32]:
		for indoors in [true,false]:
			visit(3,927,area,indoors)
			walk(23,20)
	visit(4,980,31,false)
	book.Bonds.join(7,45)
	world.load_area()
	world.life.next_call=INF
	book.pos=Vector2(90,436)
	walk(5,60)
	assert(world.person_pos(7).distance_to(book.pos)<190)
	var held=world.person_pos(7)
	walk(1,30)
	assert(world.person_pos(7).distance_to(held)<1)
	for key in ["route","companion","local","family"]:assert(longest.get(key,0)>15)
	assert(stops>samples*.15)
	print("STROLL PASS samples=",samples," stationary=",stops," people=",seen.size()," maxima=",longest)
	root.get_node("Music").silence()
	await create_timer(.24).timeout
	quit()
