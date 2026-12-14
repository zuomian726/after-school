extends SceneTree
var b
var app
var daily
var f
var relay
var requested:=0

func _initialize():
	if "--demo-test" not in OS.get_cmdline_user_args():
		quit(1)
		return
	call_deferred("run")

func fake(channel:int,body:String,result:Callable):
	assert(channel==relay.PLAN)
	requested+=1
	var packet=JSON.parse_string(JSON.parse_string(body).messages[1].content)
	assert(packet.pairs.size()==45)
	var reply=[]
	for pair in packet.pairs:
		var a=int(pair[0])
		reply.append([a,9 if a>=85 else 1,5,-3,2,-2])
	result.call(JSON.stringify({"choices":[{"message":{"content":JSON.stringify(reply)}}]}))

func start():
	b.reset()
	b.move_in()
	app.School.sync_day()

func run():
	b=root.get_node("Book")
	relay=root.get_node("Relay")
	daily=load("res://game/daily.gd")
	f=load("res://game/feelings.gd")
	app=load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	app.set_process(false)
	start()
	var total=0
	for i in range(-1,88):
		for j in range(-1,88):
			if i==j:continue
			assert(abs(f.value(i,j))<=10)
			assert(f.reason(i,j).length()>0)
			total+=1
	assert(total==7832)
	assert(f.value(1,5)!=f.value(5,1))
	var start_points=f.points(11)
	f.spoken(11,"我在听")
	var p=f.points(11)
	assert(p>start_points)
	f.spoken(11,"我在听")
	assert(p==f.points(11))
	for i in 10:
		b.rest(i+1)
		f.spoken(8,"你真笨")
	assert(f.value(8)==-10 and f.status(8)==b.pick("敌人","Enemies"))
	for i in 12:
		b.rest(11+i)
		f.change(11,-1,15,f.HELP)
	assert(f.value(11)==10 and b.hero.partner==11)
	assert(f.partner(11)==-1 and f.value(-1,11)>=8)
	b.hero.platonic[4]=true
	for i in 8:
		b.rest(23+i)
		f.change(4,-1,13,f.TEAM)
		f.change(0,17,12,f.ACTIVITY)
		f.change(17,0,12,f.TEAM)
	assert(f.partner(4)==-2)
	assert(f.partner(0)==17 and f.partner(17)==0)
	for i in 10:
		b.rest(31+i)
		f.change(0,17,-18,f.ARGUE)
	assert(f.value(0,17)<=-5 and f.partner(17)==-2)
	assert(b.parse_save(b.snapshot()))
	start()
	b.hero.friendOnly=true
	for day in range(1,10):
		b.rest(day)
		f.change(1,-1,15,f.ACTIVITY)
		f.change(1,5,15,f.TEAM)
		f.change(5,1,15,f.TEAM)
	assert(f.partner(1)==-2 and b.hero.partner==-1)
	start()
	b.hero.platonic[4]=true
	for day in range(1,9):
		b.rest(day)
		f.change(4,-1,15,f.ACTIVITY)
		f.change(86,-1,15,f.ACTIVITY)
	assert(f.value(4)==10 and b.hero.partner==-1)
	b.rest(88)
	assert(f.points(4)<100 and f.value(4)>=8)
	start()
	var old=b.parse_save(b.snapshot())
	old.erase("feelings")
	old.erase("peer_pairs")
	old.erase("daily")
	old.hearts[2]=18
	b.restore(old)
	assert(f.value(2)==10)
	assert(relay.configure("https://example.invalid/v1","demo","test-session"))
	relay._mock_send=fake
	app.playing=true
	app.planner.update()
	for i in 4:await process_frame
	assert(b.hero.daily.ready and b.hero.daily.online and requested==1)
	var payload=daily.payload().to_utf8_buffer().size()
	assert(payload<=14000)
	assert(daily.valid(b.hero.daily,b.hero.day))
	var earliest=b.hero.daily.rows[0][0]
	assert(daily.gathering(0,earliest)[1]==19)
	var who=-1
	for a in 85:
		if b.hero.daily.rows[a][2]!=a:
			who=a
			break
	var other=b.hero.daily.rows[who][2]
	var initial=f.points(who,other)
	var opposite=f.points(other,who)
	b.advance(890)
	assert(f.points(who,other)==initial+5 and f.points(other,who)==opposite-3)
	var snap=b.parse_save(b.snapshot())
	assert(snap)
	b.restore(snap)
	app.planner.update()
	b.advance(2)
	assert(requested==1 and f.points(who,other)==initial+5)
	var corrupt=b.parse_save(b.snapshot())
	corrupt.daily.rows[1][1]=60
	assert(b.parse_save(JSON.stringify(corrupt)).is_empty())
	corrupt=b.parse_save(b.snapshot())
	corrupt.feelings["-1"]=[999,0]
	assert(b.parse_save(JSON.stringify(corrupt)).is_empty())
	b.rest(1)
	relay.disable()
	app.planner.update()
	assert(requested==1 and not b.hero.daily.online)
	assert(not daily.apply("[]"))
	assert(not daily.apply('{"ignored":1}'))
	assert(b.parse_save(b.snapshot()))
	print("DAILY PASS 7832 directed edges, player + peer thresholds, mock AI, offline, payload bytes ",payload)
	root.get_node("Music").silence()
	app.queue_free()
	await create_timer(.32).timeout
	quit()
