extends SceneTree

var book
var app
var world
var attention

func _initialize():
	if "--demo-test" not in OS.get_cmdline_user_args():
		quit(2)
		return
	call_deferred("run")

func visit(minute:int,room:int=-1):
	book.hero.time=minute
	book.enter(17,true,Vector2(627,550))
	book.hero.classroom=room
	app.School.sync_day()
	world.load_area()
	world.life.next_call=INF

# Recorded at 9/7 17:13 before the schedule changes. Keep the crowd
# reproducible even as the number of actual visitors changes.
const CROWD=[
	[4,7,131,424],[7,9,298,456],[16,3,464,424],[19,2,631,456],[22,0,798,424],
	[29,1,1009,466],[31,2,1131,424],[34,2,131,537],[37,6,298,505],[41,1,509,659],
	[46,2,631,505],[49,6,798,537],[52,7,964,505],[61,6,1131,537],[64,7,131,586],
	[65,1,342,659],[67,2,464,586],[76,7,631,618],[77,1,948,659],[79,2,964,618],[82,2,1131,586]
]

func crowd() -> bool:
	visit(1033)
	var hall={"objects":world.objects,"neighbors":[],"life":{"actors":{},"clock":0.0}}
	for sample in CROWD:
		var id=sample[0]
		hall.neighbors.append(id)
		hall.life.actors[id]={"pos":Vector2(sample[2],sample[3]),"step":(id+1)%4,
			"task":6 if id in [4,29,41,52,65,77] else 10,"act":sample[1],"until":2.2,
			"gait":preload("res://game/gait.gd").new(id),"walk":false,"following":false}
	var counts=[0,0,0,0]
	for id in hall.neighbors:
		var a=hall.life.actors[id]
		var face=attention.focus(hall,id,a,a.act,true)
		if face not in range(4):return false
		counts[face]+=1
		# A passer-by, even at touching distance, cannot pull a stationary
		# person's attention away from their own activity.
		for side in [Vector2.LEFT,Vector2.UP,Vector2.RIGHT,Vector2.DOWN]:
			book.pos=a.pos+side*32
			if attention.focus(hall,id,a,a.act,true)!=face:return false
		for act in [0,1,6,11]:
			if attention.focus(hall,id,a,act,true)==1:return false
	print("FOCUS crowd [front, back, right, left] ",counts)
	if counts[1]>4 or counts[0]<2 or counts[0]>12 or mini(counts[2],counts[3])<2:return false
	var clerk=hall.life.actors[4]
	# 保持人群原位，单独到 17 号柜前验证驻足朝向。
	clerk.pos=Vector2(app.decor.DOOR.get_center().x,424)
	if attention.focus(hall,4,clerk,7,true)!=1:return false
	clerk.until=8.0
	if attention.focus(hall,4,clerk,7,true)==1:return false
	clerk.until=2.2
	clerk.pos.y=610
	if attention.focus(hall,4,clerk,7,true)==1:return false
	clerk.pos=Vector2(500,455)
	hall.neighbors=[4,7]
	hall.life.actors[7].pos=Vector2(647,468)
	if attention.focus(hall,4,clerk,2,true)!=2:return false
	hall.life.actors[7].pos.x=358
	if attention.focus(hall,4,clerk,2,true)!=3:return false
	clerk.spot=Vector2(700,455)
	clerk.until=-1.0
	return attention.focus(hall,4,clerk,7,true)==2

func hallway() -> bool:
	book.Daily.prepare()
	visit(1033)
	var counts=[0,0,0,0]
	for id in world.neighbors:
		counts[world.life.actors[id].gait.facing]+=1
	print("FOCUS 9/7 17:13 [front, back, right, left] ",counts)
	var still=0
	var back=0
	var side=0
	var settled={}
	for frame in 600:
		world.life.update(world,1.0/30)
		for id in world.neighbors:
			var a=world.life.actors[id]
			if a.walk or a.gait.hold>0 or a.partner>=0 or a.talking>world.life.clock:
				settled.erase(id)
				continue
			if settled.has(id) and settled[id][0]==a.step and settled[id][1]!=a.gait.facing:return false
			settled[id]=[a.step,a.gait.facing]
			still+=1
			if a.gait.facing==1:back+=1
			if a.gait.facing>=2:side+=1
	print("FOCUS settled samples ",still," rear ",back," side ",side)
	return still<30 or (back*2<still and side>0)

func lesson() -> bool:
	visit(520,0)
	if world.neighbors.is_empty():return false
	var who=world.neighbors[0]
	var actor=world.life.actors[who]
	for id in world.neighbors:
		if world.life.actors[id].gait.facing!=1:return false
	book.pos=actor.pos+Vector2(-62,0)
	world.life.update(world,.1)
	if actor.gait.facing!=1:return false
	world.life.react(who,1)
	if actor.gait.facing!=3:return false
	for frame in 75:world.life.update(world,1.0/30)
	return actor.gait.facing==1

func run():
	book=root.get_node("Book")
	book.reset()
	book.move_in()
	book.hero.welcome=true
	book.typeface=load("res://art/NotoSansCJKsc-Medium.otf")
	app=load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	app.set_process(false)
	world=app.world
	world.active=false
	attention=load("res://game/attention.gd")
	var passed=true
	for check in [crowd,hallway,lesson]:
		if not check.call():
			push_error("Focus check failed "+str(check))
			passed=false
	root.get_node("Music").silence()
	await create_timer(.3).timeout
	app.queue_free()
	await process_frame
	await process_frame
	if passed:print("FOCUS PASS")
	quit(0 if passed else 1)
