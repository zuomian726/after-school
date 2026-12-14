extends SceneTree

const Gait=preload("res://game/gait.gd")
var app
var b
var w

func _initialize():
	if "--demo-test" not in OS.get_cmdline_user_args():
		quit(2)
		return
	call_deferred("run")

func headings(fps:int) -> bool:
	var dt=1.0/fps
	var npc=Gait.new(6)
	var hero=Gait.new()
	var face=2
	for frame in fps:
		var speed=374 if frame>fps/3 else 242
		var step=Vector2(1,.96 if frame%2 else 1.05).normalized()*speed*dt
		hero.advance(step,dt,120,speed==374)
		face=hero.direction(face)
		if face!=2:return false
		npc.advance(Vector2.RIGHT*135*dt,dt,110,true)
		npc.orient(dt,false)
	if hero.run<.99 or npc.facing!=2:return false
	for frame in fps:
		npc.advance(Vector2(.7 if frame%2 else -.7,0),dt,110)
		npc.orient(dt,false)
		if npc.facing!=2:return false
	for frame in fps:
		npc.advance(Vector2.LEFT*95*dt,dt,110)
		npc.orient(dt,false)
	if npc.facing!=3:return false
	for frame in 2*fps:
		npc.advance(Vector2.ZERO,dt,110)
		npc.orient(dt,false)
		if npc.facing!=3 or (frame>fps and npc.weight>0):return false
	return not npc.walking and npc.run==0

func controls() -> bool:
	b.enter(31,false,Vector2(780.37,540))
	w.load_area()
	w.life.next_call=INF
	w.active=true
	if w.run_lock or w._foot_speed(true)!=w.RUN_SPEED:return false
	w.analog=Vector2(.86,0)
	for v in [.78,.81,.83,.74]:
		w.analog=Vector2(v,0)
		if w._foot_speed(false)!=w.RUN_SPEED:return false
	w.analog=Vector2(.70,0)
	if w._foot_speed(false)>=w.RUN_SPEED:return false
	w.analog=Vector2.ZERO
	w.target=Vector2(1570,540)
	var screen=b.pos.round()+w.position
	for frame in 240:
		w.run_lock=frame>=60
		w._process(1.0/120)
		var next=b.pos.round()+w.position
		if next.x>screen.x or next.y!=screen.y or w.running!=w.run_lock:return false
		screen=next
		if frame==59 and absf(b.pos.x-780.37-w.WALK_SPEED*.5)>.1:return false
	if absf(b.pos.x-780.37-w.WALK_SPEED*.5-w.RUN_SPEED*1.5)>.1:return false
	w.target=Vector2.INF
	var stop=b.pos
	for frame in 120:
		w._process(1.0/120)
		if b.pos!=stop or w.running or b.pos.round()+w.position!=screen or w.direction!=2:return false
	if w.gait.weight>0:return false
	var y=INF
	for frame in 1100:
		b.pos=Vector2(640,563.29+frame*.49)
		w.avenue.follow(w)
		var now=(b.pos.round()+w.position).y
		if now>y:return false
		y=now
	return true

func bursts() -> bool:
	b.hero.time=489
	b.enter(17,false,Vector2(920,592))
	w.load_area()
	var life=w.life
	life.caller=-1
	var a=life.actors[0]
	a.task=5
	var peak=0.0
	for frame in 120:
		life.clock+=1.0/60
		var speed=life._pace(w,0,a,5,300,128,1.0/60)
		peak=maxf(peak,speed)
		if frame==20 and a.reason!=&"bell":return false
	if peak<=94 or peak>=w.WALK_SPEED or a.running:return false
	a.following=true
	w.moving=true
	w.running=true
	for frame in 60:life._pace(w,0,a,5,300,128,1.0/60)
	if a.reason!=&"catch_up" or a.velocity>w.RUN_SPEED:return false
	life._pace(w,0,a,5,120,12,1.0/60)
	return not a.running

func run():
	b=root.get_node("Book")
	b.reset()
	b.typeface=load("res://art/NotoSansCJKsc-Medium.otf")
	app=load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	app.set_process(false)
	w=app.world
	w.set_process(false)
	app.School.sync_day()
	for test in [headings.bind(30),headings.bind(60),headings.bind(120),controls,bursts]:
		if not test.call():
			push_error("Running check failed "+str(test))
			quit(1)
			return
	print("RUNNING PASS")
	root.get_node("Music").silence()
	await create_timer(.24).timeout
	quit()
