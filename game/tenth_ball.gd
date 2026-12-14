extends RefCounted

# The host owns the calendar, rewards and persistence. A possession exists
# only for the lifetime of this panel.
const Court = preload("res://game/tenth_court.gd")
enum Phase { PLAN, RUN, SET, FLIGHT, REVIEW }
const MASON = 0
const ME = 1
const ETHAN = 2
const PASS = 1
const SHOOT = 2
const START = [Vector2(186,318),Vector2(93,202),Vector2(186,89)]
const COL = [403,664,891]
const ROW = [92,204,316]
const RIM = Vector2(1046,153)
const WINDOW = [0.0,.27,.73]
const GUARD = [1,0,2]
const BOARD_Y = 63
const HEIGHT = 388
const WIDTH = 1152

var host
var view
var done_cb:Callable
var back_cb:Callable
var session = 0
var active = false
var help = 0
var phase = Phase.PLAN
var round_id = 0
var results = []
var picks = []
var lanes = [-1,-1,-1]
var selected = MASON
var drag = -1
var pointer = Vector2.INF
var destination = Vector2.INF
var runner = START[ME]
var mason = START[MASON]
var ethan = START[ETHAN]
var defense = Vector2.ZERO
var marker = Vector2.ZERO
var gate = 0
var age = 0.0
var live = 0.0
var timer = 0.0
var steps = [0.0,0.0,0.0]
var running = [false,false,false]
var keys = {}
var last_action = PASS
var made = false
var release = 0.0
var ball_time = 0.0
var note = ""
var tip_until = 0.0
var dribble = 0.0
var dash = 0.0
var rest = 0.0
var relay_time = 0.0
var linked = false
var records = []
var sparks = 0.0

func start(app,done:Callable,back:Callable,bonus:int):
	session+=1
	active=false
	host=app
	done_cb=done
	back_cb=back
	help=clampi(bonus,0,2)
	host.clear("menu",cancel.bind(session))
	host.rect(host.ui,Vector2.ZERO,Vector2(1280,720),Color("20192ec9"))
	var frame=host.box_at(Vector2(44,20),Vector2(1192,680))
	var border=host.skin(Color("191633"),Color("ffcf46"))
	border.set_corner_radius_all(0)
	border.set_content_margin_all(20)
	border.set_border_width_all(5)
	frame.add_theme_stylebox_override("panel",border)
	view=Court.new()
	view.name="TenthCourt"
	view.game=self
	view.custom_minimum_size=Vector2(WIDTH,640)
	frame.add_child(view)
	Music.arcade(frame,1)
	view.tree_exiting.connect(_detach.bind(session),CONNECT_ONE_SHOT)
	active=true
	age=0.0
	_restart()

func _detach(id:int):
	if id!=session:return
	active=false
	keys.clear()
	done_cb=Callable()
	back_cb=Callable()
	view=null
	host=null

func cancel(id:int):
	if not active or session!=id:return
	var callback=back_cb
	_close()
	if callback.is_valid():callback.call()

func _close():
	active=false
	if is_instance_valid(view) and view.is_inside_tree():
		host.clear("menu",Callable())
	_detach(session)

func _submit():
	if phase!=Phase.REVIEW or results.size()!=3 or not active:return
	var callback=done_cb
	var score=results.count(true)
	var choice=picks.back()
	_close()
	if callback.is_valid():callback.call(score,choice)

func t(zh:String,en:String) -> String:
	return host.local(zh,en)

func player_name(id:int) -> String:
	return [Book.person(5),t("我","Me"),Book.person(1)][id]

func _restart():
	round_id=0
	results=[]
	picks=[]
	records=[]
	_plan()

func _change(next:int):
	phase=next
	keys.clear()
	destination=Vector2.INF
	drag=-1
	pointer=Vector2.INF
	tip_until=0
	view.reset_input()
	view.actions()
	view.queue_redraw()

func _plan(keep:bool=false):
	if not keep:lanes=[-1,-1,-1]
	selected=MASON
	gate=0
	timer=0
	live=0
	ball_time=0
	dribble=0
	dash=0
	rest=0
	relay_time=0
	linked=false
	sparks=0
	steps=[0.0,0.0,0.0]
	running=[false,false,false]
	runner=START[ME]
	mason=START[MASON]
	ethan=START[ETHAN]
	defense=Vector2(482,ROW[GUARD[round_id]])
	marker=Vector2(810,ROW[GUARD[round_id]])
	_change(Phase.PLAN)
	Music.cue(&"chalk")

func slot(id:int,lane:int) -> Vector2:
	return Vector2(COL[id],ROW[lane])

func token(id:int) -> Vector2:
	if drag==id:return pointer
	return START[id] if lanes[id]<0 else slot(id,lanes[id])

func waypoint(which:int) -> Vector2:
	if which==1:return slot(ME,lanes[ME])
	var side=1 if lanes[MASON]<lanes[ME] or lanes[MASON]==0 else -1
	return slot(MASON,lanes[MASON])+Vector2(-19,side*48)

func screened() -> bool:
	return lanes[MASON]==GUARD[round_id]

func free_lane(action:int) -> bool:
	return lanes[ETHAN if action==PASS else ME]!=GUARD[round_id]

func spread() -> bool:
	return lanes[ME]!=lanes[ETHAN]

func window_size(action:int) -> float:
	# Both options remain viable even when the defenders read the plan.
	var radius=.066-round_id*.009+help*.023
	if screened():radius+=.027
	if free_lane(action):radius+=.033
	if spread():radius+=.018
	if linked:radius+=.017
	return radius

func period() -> float:
	return 3.25-.33*round_id+.42*help

func needle() -> float:
	return fposmod(timer/period(),1.0)

func in_window(action:int) -> bool:
	return absf(needle()-WINDOW[action])<=window_size(action)

func _tip(message:String):
	note=message
	tip_until=age+1.8

func choose(id:int):
	selected=id
	tip_until=0
	view.refresh_buttons()

func place(id:int,lane:int):
	if phase!=Phase.PLAN or id not in range(3) or lane not in range(3):return
	lanes[id]=lane
	selected=id
	tip_until=0
	Music.cue(&"chalk")
	view.refresh_buttons()
	view.queue_redraw()

func _row(y:float) -> int:
	return clampi(roundi((y-ROW[0])/112.0),0,2)

func press(point:Vector2):
	if phase==Phase.RUN:
		move_to(point)
		return
	if phase!=Phase.PLAN:return
	for i in 3:
		if point.distance_to(token(i))<=41:
			choose(i)
			drag=i
			pointer=point
			return
	# Each column belongs to one player. A single tap also works when
	# dragging is difficult, without requiring a second confirmation.
	for i in 3:
		if absf(point.x-COL[i])<=94:
			place(i,_row(point.y))
			return

func motion(point:Vector2):
	if phase==Phase.RUN:
		move_to(point)
	elif phase==Phase.PLAN and drag>=0:
		pointer=point.clamp(Vector2(22,31),Vector2(WIDTH-22,HEIGHT-22))

func lift(point:Vector2,canceled:bool=false):
	var id=drag
	drag=-1
	pointer=Vector2.INF
	if canceled or id<0 or phase!=Phase.PLAN:return
	if point.x>274 and point.x<WIDTH and point.y>=0 and point.y<=HEIGHT:
		place(id,_row(point.y))

func move_to(point:Vector2):
	if phase!=Phase.RUN:return
	var goal=waypoint(gate)
	destination=goal if point.distance_to(goal)<53 else point.clamp(Vector2(42,73),Vector2(963,355))

func _go():
	if -1 in lanes:
		choose(lanes.find(-1))
		_tip(t("还差一个落点。点亮每一列里的一个圆圈。","Pick one circle in each column before taking the floor."))
		return
	_change(Phase.RUN)
	Music.cue(&"squeak")

func command(id:String,stamp:int):
	if not active or stamp!=session:return
	match id:
		"back":cancel(stamp)
		"mason","me","ethan":
			if phase==Phase.PLAN:choose(["mason","me","ethan"].find(id))
		"reset":
			if phase==Phase.PLAN:_plan()
		"go":
			if phase==Phase.PLAN:_go()
		"board":
			if phase in [Phase.RUN,Phase.SET]:_plan(true)
		"dash":
			if phase==Phase.RUN and rest<=0:
				dash=.28
				rest=.95
				Music.cue(&"squeak")
		"pass","shoot":
			if phase==Phase.RUN:
				_tip(t("先跑进两个圆圈，站稳后再出球。","Run through both rings before releasing the ball."))
			elif phase==Phase.SET:_release(PASS if id=="pass" else SHOOT)
		"next":
			if phase==Phase.REVIEW and round_id<2:
				round_id+=1
				_plan()
		"retry":
			if phase==Phase.REVIEW:
				results.pop_back()
				picks.pop_back()
				records.pop_back()
				_plan(true)
		"again":
			if phase==Phase.REVIEW:_restart()
		"submit":_submit()

func key(code:int,down:bool,echo:bool=false) -> bool:
	if not active:return false
	if not down:
		keys.erase(code)
		return false
	if echo:return false
	if code==KEY_ESCAPE:
		cancel(session)
		return true
	if phase==Phase.PLAN:
		match code:
			KEY_1,KEY_2,KEY_3:choose(code-KEY_1)
			KEY_LEFT,KEY_A:choose((selected+2)%3)
			KEY_RIGHT,KEY_D,KEY_TAB:choose((selected+1)%3)
			KEY_UP,KEY_W,KEY_DOWN,KEY_S:
				var amount=1 if code in [KEY_DOWN,KEY_S] else -1
				place(selected,1 if lanes[selected]<0 else (lanes[selected]+amount+3)%3)
			KEY_ENTER,KEY_KP_ENTER:_go()
			KEY_R:_plan()
			_:return false
	elif phase in [Phase.RUN,Phase.SET]:
		match code:
			KEY_W,KEY_A,KEY_S,KEY_D,KEY_UP,KEY_LEFT,KEY_DOWN,KEY_RIGHT:
				keys[code]=true
				destination=Vector2.INF
			KEY_SHIFT:command("dash",session)
			KEY_E:command("pass",session)
			KEY_SPACE:command("shoot",session)
			KEY_R:command("board",session)
			_:return false
	elif phase==Phase.REVIEW:
		match code:
			KEY_ENTER,KEY_KP_ENTER:command("next" if round_id<2 else "submit",session)
			KEY_R:command("retry",session)
			_:return false
	else:return false
	return true

func _axis(a:int,b:int) -> int:
	return int(keys.has(a) or keys.has(b))

func _run(dt:float):
	var axis=Vector2(_axis(KEY_RIGHT,KEY_D)-_axis(KEY_LEFT,KEY_A),_axis(KEY_DOWN,KEY_S)-_axis(KEY_UP,KEY_W))
	var next=runner
	var speed=505.0 if dash>0 else 290.0
	if axis.length_squared()>0:next+=axis.normalized()*speed*dt
	elif destination!=Vector2.INF:next=runner.move_toward(destination,speed*dt)
	next=next.clamp(Vector2(42,73),Vector2(963,355))
	# A swipe can cross a ring between frames.
	var goal=waypoint(gate)
	var contact=runner if runner==next else Geometry2D.get_closest_point_to_segment(goal,runner,next)
	runner=next
	if contact.distance_to(goal)<=32+help*6:
		gate+=1
		sparks=.31
		Music.cue(&"squeak")
		if gate==2:
			linked=relay_time>0
			dash=0
			timer=0.0
			_change(Phase.SET)
			Music.fx(4)
		else:
			tip_until=0.0
			relay_time=1.72+.35*help
			Music.note(4,0,-13)

func _move_team(dt:float):
	var screen=slot(MASON,lanes[MASON])
	mason=mason.move_toward(screen,270*dt)
	var cut=slot(ETHAN,lanes[ETHAN])
	var demand=0.0
	if phase==Phase.SET:
		demand=1.0-smoothstep(.0,.31,absf(needle()-WINDOW[PASS]))
	elif gate==0:
		cut=Vector2(571,lerpf(195,cut.y,.6))
	cut.x-=55*(1.0-demand)
	cut.y=lerpf(cut.y,204,demand*.28)
	ethan=ethan.move_toward(cut,307*dt)
	var watch=Vector2(482,ROW[GUARD[round_id]])
	if gate>0:
		watch=runner+Vector2(56,6)
		if screened():watch=screen+Vector2(58,0)
		if phase==Phase.SET:
			var gap=1.0-smoothstep(.0,.28,absf(needle()-WINDOW[SHOOT]))
			watch=watch.lerp(runner+Vector2(79,-12),.72-gap*.58) if screened() else watch+Vector2(gap*66,0)
	defense=defense.move_toward(watch,245*dt)
	var cover=Vector2(810,ROW[GUARD[round_id]])
	if gate>0:cover=ethan+Vector2(-61,-(ethan.y-204)*.23+51*demand+20)
	marker=marker.move_toward(cover,256*dt)

func _release(action:int):
	last_action=action
	release=needle()
	made=in_window(action)
	ball_time=0.0
	running=[false,false,false]
	_change(Phase.FLIGHT)
	Music.cue(&"squeak")
	Music.note(7 if action==PASS else 12,1,-12)

func shot_duration() -> float:
	return 1.21 if last_action==PASS else .95

func tick(dt:float):
	if not active:return
	age+=dt
	sparks=maxf(0,sparks-dt)
	if phase==Phase.RUN:
		dash=maxf(0,dash-dt)
		rest=maxf(0,rest-dt)
		relay_time=maxf(0,relay_time-dt)
		view.refresh_buttons()
	if phase in [Phase.RUN,Phase.SET]:
		var before=[mason,runner,ethan]
		live+=dt
		if phase==Phase.RUN:_run(dt)
		else:
			var was_pass=in_window(PASS)
			var was_shot=in_window(SHOOT)
			timer+=dt
			if not was_pass and in_window(PASS):Music.note(4,0,-17)
			if not was_shot and in_window(SHOOT):Music.note(11,0,-17)
		_move_team(dt)
		var after=[mason,runner,ethan]
		for i in 3:
			var distance=before[i].distance_to(after[i])
			steps[i]+=distance*.084
			running[i]=distance>dt*3
		dribble+=dt*(2.1 if running[ME] else 1.45)
		if dribble>=1.0:
			dribble-=1.0
			Music.cue(&"ball")
		if phase==Phase.SET:view.refresh_buttons()
	elif phase==Phase.FLIGHT:
		var previous=ball_time
		ball_time+=dt
		if last_action==PASS and previous<.42 and ball_time>=.42:Music.cue(&"ball")
		if previous<shot_duration() and ball_time>=shot_duration():
			if made:Music.chime(0)
			else:Music.cue(&"ball")
		if ball_time>=shot_duration()+.48:
			var points=0
			if made:
				var perfect=absf(release-WINDOW[last_action])<.045
				points=100*(combo()+1)+(50 if linked else 0)+(50 if perfect else 0)
			records.append(points)
			results.append(made)
			picks.append(last_action)
			_change(Phase.REVIEW)

# Arcade points are local flair. Only made baskets leave this module.
func combo() -> int:
	var count=0
	for hit in results:count=count+1 if hit else 0
	return count

func points_total() -> int:
	var points=0
	for value in records:points+=value
	return points

func comments() -> String:
	if not made:
		var who=t("伊森","Ethan") if last_action==PASS else t("梅森","Mason")
		if release<WINDOW[last_action]:
			return who+t("  「早了半拍。等白线进色块再按，下一趟我还跑。」","  “A beat early. Wait for the white line to enter the band. I'll run it again.”")
		return who+t("  「慢了一步。白线每圈都会回来，不用追着出手。」","  “A little late. Let the line come around again. No need to rush it.”")
	if round_id==2:
		if last_action==PASS:return t("伊森  「十！你传过来之前，我居然没数自己投丢过几次。」","Ethan  “Ten! For once I wasn't counting all the ones I'd missed.”")
		return t("伊森  「第十球算你的。梅森，别擦掉那条线，我要抄在手上。」","Ethan  “Ten is yours. Mason, leave that line up. I'm copying it onto my hand.”")
	if last_action==PASS:return t("伊森  「我刚抬手，球就到了。梅森，你在板凳上到底画了几本？」","Ethan  “Right into my hands. Mason, how many notebooks have you filled on that bench?”")
	return t("梅森  「我往旁边挪半步，你就能看见篮筐。数学课那张图，管用吧？」","Mason  “I move half a step and you see the rim. That graph from math class worked!”")
