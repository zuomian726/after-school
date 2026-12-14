extends RefCounted

const Home=preload("res://game/home.gd")
const Gait=preload("res://game/gait.gd")
const Attention=preload("res://game/attention.gd")
const Greetings=preload("res://game/greetings.gd")
const Bonds=preload("res://game/bonds.gd")
const School=preload("res://game/school.gd")
const FAMILY=[
 [Vector2(657,485),Vector2(815,503),Vector2(942,458),Vector2(794,504)],
 [Vector2(391,388),Vector2(454,401),Vector2(368,510),Vector2(301,536)],
 [Vector2(494,563),Vector2(901,544),Vector2(1069,509),Vector2(840,562)]
]
const ACTIVITIES=[
 ["翻页","Reading"],["记笔记","Taking notes"],["打招呼","Waving"],["听音乐","Listening"],["练球","Dribbling"],["发呆","Daydreaming"],["捧着杯子","Sipping"],["检查清单","Checking the list"],["找人","Looking for you"],["伸懒腰","Stretching"],["小跑","Jogging"],["吃点心","Snacking"]
]
const HABITS=[
 [2,0,5],[4,10,9],[2,11,10],[0,5,1],[5,0,9],[10,4,7],[4,3,2],[7,1,9],[2,9,3],[10,2,4],
 [9,3,10],[11,7,6],[7,10,1],[5,9,7],[6,0,7],[9,10,5],[3,10,9],[5,1,0],[7,1,3],[3,9,2],
 [2,7,6],[1,5,0],[3,6,0],[1,7,10],[5,0,3]
]
const TASKS=[[5,9],[5,2],[1,0,7,2],[6,11],[4,10,9],[2,7,1],[7,6,2],[9,5],[1,0],[5,11],[2,3,11],[11,2],[10],[6,11],[0,1],[1,5],[3,2]]
const SIGNS=["…","♪","…","!","♡","!","?","…","zZ","★","?!","✦"]
# Independent routes on either side of the school stairs. A volunteer
# gets a job-specific path even when the other shift has not arrived yet.
const HALL_STOPS=[
	[Vector2(192,461),Vector2(370,519),Vector2(548,469),Vector2(298,439)],
	[Vector2(1022,486),Vector2(838,455),Vector2(726,550),Vector2(948,544)],
	[Vector2(473,563),Vector2(216,570),Vector2(158,455),Vector2(389,490)],
	[Vector2(846,592),Vector2(1107,555),Vector2(1062,451),Vector2(889,512)]
]
const ROUTES=[
 [Vector2(-50,6),Vector2(38,28),Vector2(92,-14),Vector2(18,-19)],
 [Vector2(-74,-12),Vector2(9,26),Vector2(65,15),Vector2(20,-34)],
 [Vector2(0,23),Vector2(85,0),Vector2(-7,-20),Vector2(-42,6)]
]
var actors={}
var emotions={}
var caller=-1
var caller_kind=""
var call_subject:Callable
var _caption=""
var _caption_minute=-1
var _caption_language=-1
var origin=Vector2.ZERO
var call_until=0.0
var next_call=0.0
var bubble=Rect2()
var seen={}
var clock=0.0
var day=-1
var owner:Dictionary
var scene_key=[]
var last_minute=-1.0
var pointer=Vector2.INF

func _scene() -> Array:
	return [Book.area,Book.inside,Book.hero.classroom,Book.hero.house.floor]

func clear():
	var here=_scene()
	if here!=scene_key or day!=Book.hero.day or not is_same(owner,Book.hero) or absf(Book.hero.time-last_minute)>2:
		actors.clear()
	scene_key=here
	caller=-1
	bubble=Rect2()
	next_call=maxf(next_call,clock+1.4)
	if day!=Book.hero.day or not is_same(owner,Book.hero):
		owner=Book.hero
		day=Book.hero.day
		next_call=clock+1.4
		seen.clear()
		emotions.clear()

func react(index:int,mood:int):
	emotions[index]=[mood,clock+3.8]
	if actors.has(index):
		var actor=actors[index]
		actor.pause=clock+1.6
		actor.talking=actor.pause
		# The dialogue panel stops world updates, so turn before it opens.
		actor.gait.reset()
		actor.walk=false
		actor.running=false
		actor.velocity=0.0
		actor.reason=&""
		_turn(actor,0,true,Book.pos)
	if caller==index:
		caller=-1
		bubble=Rect2()
	next_call=clock+8

func mood_of(index:int) -> int:
	if emotions.has(index) and emotions[index][1]>clock:return emotions[index][0]
	return -1

func location(index:int) -> Vector2:
	return actors[index].pos

func hour_key(index:int) -> String:
	var morning_end=School.ENDS[0] if index<85 and Book.today.school and School.is_student(index) else 665
	return "%d:%d"%[index,0 if Book.hero.time<morning_end else 1 if Book.hero.time<School.ENDS[-1] else 2 if Book.hero.time<1080 else 3]

func update(world,delta:float):
	clock+=delta
	last_minute=Book.hero.time
	pointer=world.get_local_mouse_position() if world.active else Vector2.INF
	var present=world.neighbors.duplicate()
	for relative in world.relatives():present.append(85+relative)
	if caller not in present or clock>call_until or (caller>=0 and actors.has(caller) and (location(caller).distance_to(Book.pos)>478 or origin.distance_to(Book.pos)>290)):
		caller=-1
		bubble=Rect2()
	for index in actors.keys():
		if index not in present:actors.erase(index)
	if caller in present:
		present.erase(caller)
		present.push_front(caller)
	var occupied=[Book.pos]
	for index in present:
		animate(world,index,delta,occupied)
		occupied.append(location(index))
	if caller<0 and clock>=next_call and Book.hero.school.pending<0:
		next_call=clock+1.25
		var best=0.0
		for index in present:
			var important=(index==85 and Book.hero.school.fault) or (index==0 and Book.hero.guide==1) or Bonds.waiting_for(index)
			if Bonds.walking(index):continue
			# Let most passersby keep going. Only a few neighbors have
			# something to say today, even if the player re-enters repeatedly.
			if not important and (index*19+day*23)%11>=3:continue
			if index==0 and Book.hero.guide==0 and Book.hero.day==0:continue
			var slot_key=str(index)
			if Bonds.waiting_for(index) and Book.hero.calls.has(slot_key) and Book.hero.calls[slot_key][2]!="planned":
				Book.hero.calls.erase(slot_key)
				seen.erase(hour_key(index))
			if seen.has(hour_key(index)) or Book.hero.calls.has(slot_key):continue
			if Book.hero.invitations.get(str(index),-1)==Book.hero.day and not important:continue
			if index<85 and (world.schedule.current[index].task in [2,9,12] or world.schedule.depart_in(index)<5):continue
			if index<25 and Book.hero.talked[index]==Book.hero.day and not important:continue
			if index>=25 and index<85 and Book.hero.residents[index-25]==Book.hero.day:continue
			if index>=85 and Book.hero.last_family[index-85]==Book.hero.day and not (index==85 and Book.hero.school.fault):continue
			var distance=location(index).distance_to(Book.pos)
			if distance>(367 if Book.inside else 279):continue
			var strength=395-distance
			if index<25:
				strength+=45
				if Bonds.waiting_for(index):strength+=650
				if Book.hero.chapter[index]==2 or Book.hero.gifted[index]==Book.hero.day-1 and Book.hero.day>0:strength+=160
				if index==0 and Book.hero.guide==1:strength+=400
			elif index>=85:
				strength+=66
				if index==85 and Book.hero.school.fault:strength+=550
			if strength>best:
				best=strength
				caller=index
		if caller>=0:
			seen[hour_key(caller)]=true
			origin=Book.pos
			caller_kind=""
			_caption_minute=-1
			if caller<85:
				caller_kind=Greetings.topic(caller,world.schedule.current[caller].task)
				Book.hero.calls[str(caller)]=[int(Book.hero.time),Book.area,caller_kind]
			call_until=clock+9.6
			next_call=clock+54+caller%23
			Music.fx(1)

# Deterministic right of way. Test neighbouring lanes in screen space, including
# through traffic, before choosing the nearest unobstructed foothold.
const LANES=[Vector2(1,0),Vector2(-1,0),Vector2(0,1),Vector2(0,-1),
	Vector2(.81,.8),Vector2(-.81,.8),Vector2(.81,-.8),Vector2(-.81,-.8),
	Vector2(1.8,0),Vector2(-1.8,0),Vector2(0,1.8),Vector2(0,-1.8),
	Vector2(1.72,1),Vector2(-1.72,1),Vector2(1.72,-1),Vector2(-1.72,-1),
	Vector2(2.6,0),Vector2(-2.6,0),Vector2(1,1.9),Vector2(-1,1.9)]
func _gap(at:Vector2,used:Array,space:Vector2) -> float:
	var gap=1.0
	for occupied in used:
		var dx=absf(at.x-occupied.x)
		if dx>=space.x:continue
		var dy=absf(at.y-occupied.y)
		if dy>=space.y:continue
		var distance=dx*dx/(space.x*space.x)+dy*dy/(space.y*space.y)
		gap=minf(gap,distance)
	return gap

func _separate(world,index:int,dest:Vector2,used:Array,origin:Vector2) -> Vector2:
	var tall=world.actor_height(dest)
	var space=Vector2(tall*.69,tall*.84)
	var best=dest
	var gap=_gap(dest,used,space)
	if gap>=1:return dest
	var side=1 if origin.x>dest.x or (is_equal_approx(origin.x,dest.x) and index%2) else -1
	var score=gap*3
	for lane in LANES:
		var alt=world.restrict(dest+Vector2(side*lane.x*space.x,lane.y*space.y))
		var free=_gap(alt,used,space)
		var rank=free*3-.0011*alt.distance_to(origin)-.025*lane.length()
		if rank>score:
			score=rank
			best=alt
			if free>=1 and lane.length()>1.1:break
	return best

# Aim for a free spot, then avoid anyone crossing the path before we get there.
func _pass(old:Vector2,step:Vector2,used:Array,tall:float,index:int) -> Vector2:
	var budget=step.length()
	if budget<.01:return old
	var space=Vector2(tall*.56,tall*.78)
	var actor=actors[index]
	for at in used:
		var away=(old-at)/space
		var distance=away.length_squared()
		if distance>1.26 or step.dot(away)>=0:continue
		var normal=away.normalized()
		var tangent=normal.orthogonal()
		# Commit to one side of the obstruction instead of alternating
		# tangents as the two centres cross on successive frames.
		var sign_side=signf(tangent.dot(step))
		if actor.steer_until>clock and actor.obstacle.distance_squared_to(at)<48*48:
			sign_side=actor.steer
		elif absf(tangent.dot(step))<budget*.08:
			sign_side=-1 if index%2==0 else 1
		actor.steer=sign_side
		actor.obstacle=at
		actor.steer_until=clock+.24
		var weight=1-smoothstep(.95,1.26,distance)
		var steer=tangent*sign_side+normal*clampf(1-distance,0,1)
		step=step.lerp(steer.normalized()*budget,weight)
	return old+step

# 速度单位为世界像素/秒。读书、练习、同行和赶路各有上限。
func _speed(index:int,task:int,following:bool,distance:float) -> float:
	if following:return lerpf(104,149,smoothstep(65,245,distance))
	if task==12:return 90.0+(index*7)%5
	if index==caller:return 73.0
	if index>=85:return [50.0,55.0,60.0][index-85]
	var pace=34.0+(index*7)%13
	if task==4:pace+=12
	elif task in [8,9,14]:pace-=4
	if index<25 and 10 in HABITS[index]:pace+=4
	if index>=25:
		var role=(index-25)%12
		if role in [0,2,7,10]:pace-=2
		elif role in [6,8,11]:pace+=3
	return minf(75.0,pace*1.45)

func _rest(index:int,task:int,act:int,step:int) -> float:
	var seconds=4.0+((index*11+step*7+Book.hero.day)%19)*.21
	if task==4:return seconds*.46
	if index<85 and Book.hero.classroom<0 and task not in [2,8,9,13,14]:
		if Book.inside and Book.area==17:
			return (1.2+posmod(index*11+step*7+Book.hero.day,15)*.14)*Attention.dwell(index,act)
		if task in [6,7,10]:return seconds*.53*Attention.dwell(index,act)
	if act in [0,1,3,5,6,7,11]:seconds+=2.6
	return seconds*Attention.dwell(index,act)*(.98 if act in [0,1,7] else .86)

# Schedule positions move very slowly at the relaxed clock settings.
# Walk a short, committed stretch, pause, then pick up the next stretch.
# Do not alter scheduled locations, building changes or departure times.
func _route_target(actor,state,anchor:Vector2,index:int,remaining:float,arriving:bool) -> Vector2:
	var end:Vector2=state.get("walk_end",anchor)
	if arriving:
		actor.leg_goal=Vector2.INF
		return anchor+actor.lane*smoothstep(0,9,remaining)
	if actor.leg_end!=end or not actor.leg_goal.is_finite() or anchor.distance_to(end)<=actor.leg_goal.distance_to(end)+5:
		actor.leg_end=end
		var length=65.0+(index*17)%29
		actor.leg_goal=anchor.move_toward(end,length)
		actor.leg_lane=actor.lane*smoothstep(0,9,remaining)
		if actor.leg_goal==end:actor.leg_lane=Vector2.ZERO
	return actor.leg_goal+actor.leg_lane

# Run only with a reason. Pauses, short final steps and tight quarters
# cancel a burst; a separate cooldown prevents continually restarting it.
func _pace(world,index:int,actor,act:int,distance:float,gap:float,delta:float) -> float:
	var task:int=actor.task
	var base=_speed(index,task,actor.following,distance)
	var reason=&""
	if index!=caller and index<85 and Book.hero.classroom<0 and gap>12:
		if actor.following:
			if distance>(136 if actor.running else 198):
				reason=&"catch_up"
		elif actor.running and actor.sprint_end>clock:
			reason=actor.reason
		elif clock>=actor.recover and gap>=61:
			if task==4 and act==10 and Book.area in [8,9,16,17,19]:
				reason=&"drill"
			elif not Book.inside:
				if Book.today.school and School.is_student(index) and task in [1,5,12]:
					for bell in School.STARTS:
						if Book.hero.time<bell and Book.hero.time>=bell-7:
							reason=&"bell"
							break
				if task==7 and act==10 and Book.area in [8,9,10,11,19]:
					reason=&"jog"
	if reason!=&"" and not actor.running:
		actor.sprint_end=clock+.68+(index*11+actor.step)%8*.085
		actor.recover=actor.sprint_end+2.3+(index%4)*.38
	actor.reason=reason
	actor.running=reason!=&""
	var wanted=base
	if reason==&"catch_up":
		# Keep pace on the same sidewalk. A halted player is approached at
		# ordinary companion speed so a follower never overshoots or snaps.
		if world.moving and not Book.inside:
			wanted=world.RUN_SPEED if world.running else world.WALK_SPEED
	elif actor.running:
		wanted=75.0 if Book.inside else 148.0+(index*7)%29
	if gap<22 and not actor.following:wanted=minf(wanted,maxf(28.0,gap*5.0))
	var acceleration=630.0 if actor.following else 480.0
	actor.velocity=move_toward(actor.velocity,wanted,acceleration*delta)
	return actor.velocity

# 一个目的地只选一次，抵达后才开始算停留时间。人群进出不改变已选的座位。
func _spot(world,index:int,task:int,anchor:Vector2,step:int,seed:int,occupied:Array,old:Vector2) -> Vector2:
	if Book.hero.classroom>=0:return anchor
	var target=anchor
	if index>=85:
		target=FAMILY[index-85][step]
	elif Book.inside and Book.area==17 and task in [5,6,7,10]:
		var path=(index+Book.hero.day)%4
		if task==10:
			path=0 if world.schedule.DayPlan.festival_rank(index)/3==1 else 1
		target=HALL_STOPS[path][step]+Vector2((seed*5)%53-26,(seed*13)%29-14)
	elif task not in [2,9,12,13]:
		var spread=1.44 if task==4 else 1.25 if task in [6,10] else .68 if task in [8,14,15,16] else 1.10
		target+=ROUTES[seed%3][step]*spread
	if Book.inside:target=target.clamp(Vector2(93,369),Vector2(1180,612))
	else:target=world.restrict(target)
	return _separate(world,index,target,occupied,old)

func _beside(world,actor,following:bool) -> Vector2:
	var gap=world.actor_height(Book.pos)*(.80 if following else .74)+6
	var distance=actor.pos.distance_to(Book.pos)
	if distance>gap*.48 and distance<gap+12:return actor.pos
	if actor.side==0:actor.side=1 if actor.pos.x>=Book.pos.x else -1
	var target=world.restrict(Book.pos+Vector2(actor.side*gap,10 if following else -12))
	if absf(target.x-Book.pos.x)<gap*.52:
		var other=world.restrict(Book.pos+Vector2(-actor.side*gap,0))
		if other.distance_to(Book.pos)>target.distance_to(Book.pos)+gap*.25:
			actor.side=-actor.side
			target=other
	# 已在身旁时不追逐摇杆的细微抖动。
	return actor.pos if actor.pos.distance_to(target)<12 else target

func _advance(world,index:int,actor,target:Vector2,speed:float,delta:float,occupied:Array,leaving:bool):
	var old:Vector2=actor.pos
	if not Book.inside and (old.y>657 or target.y>657) and (old.y<988 or target.y<988):
		# 跟随或赴约时先对准树篱的缺口，避免卡在花圃前。
		if old.y<=657 and target.y>657 and absf(old.x-640)>44:target=Vector2(640,628)
		elif old.y>=988 and target.y<988 and absf(old.x-640)>44:target=Vector2(640,1015)
		elif old.y>657 and old.y<988 and target.y<=657:target=Vector2(640,628)
		elif old.y>657 and old.y<988 and target.y>=988:target=Vector2(640,1015)
	var yard=not Book.inside and Book.area==17 and old.x>=20 and old.x<=1260 and target.x>=20 and target.x<=1260 and maxf(old.y,target.y)<=661
	if yard:
		target=world.paths.nearest(target)
		if not world.paths.clear_segment(old,target):
			if actor.via==Vector2.INF or old.distance_to(actor.via)<1 or actor.goal.distance_to(target)>48:
				var path=world.paths.route(old,target)
				actor.via=path[0] if path.size() else target
				actor.goal=target
			target=actor.via
		else:actor.via=Vector2.INF
	var budget=speed*delta
	var next=old.move_toward(target,budget)
	if (not Book.inside or (Book.hero.classroom<0 and not Home.at_home())) and index!=caller and not leaving:
		next=_pass(old,next-old,occupied,world.actor_height(old),index)
		if Book.inside:next=world.restrict(next)
	if yard:next=world.paths.slide(old,next)
	elif not Book.inside or Home.at_home():next=world.restrict(next)
	actor.pos=old.move_toward(next,budget)

func animate(world,index:int,delta:float,occupied:Array):
	var family=index>=85
	var state={} if family else world.schedule.current[index]
	var task=13 if family else state.task
	var seed=index*17+Book.hero.day*5+Book.today.season*3
	var following=not family and Bonds.walking(index)
	var anchor=FAMILY[index-85][0] if family else world.anchor_point(index)
	var arriving=not actors.has(index)
	if arriving:
		actors[index]={"pos":anchor,"face":1,"gait":Gait.new(index),"walk":false,"act":5,"mood":0,"sign":false,
			"beat":0.0,"blink":false,"side":0,"step":(seed+floori(Book.hero.time/31.0))%4,"task":-1,
			"station":anchor,"spot":anchor,"until":-1.0,"pause":0.0,"noticed":false,"via":Vector2.INF,"goal":anchor,
			"lane":Vector2.ZERO,"following":false,"stalled":0.0,
			"rest_face":-1,"refresh_focus":true,"talking":0.0,"partner":-1,"stop_end":-1,
			"running":false,"reason":&"","velocity":0.0,"sprint_end":0.0,"recover":0.0,
			"leg_end":Vector2.INF,"leg_goal":Vector2.INF,"leg_lane":Vector2.ZERO,
			"steer":0.0,"steer_until":0.0,"obstacle":Vector2.INF,"settled":false,"listen_until":0.0}
	var actor=actors[index]
	var stop_end=-1 if family else state.when
	var changed=actor.task!=task or actor.following!=following or actor.stop_end!=stop_end
	if Book.inside and not family and Book.hero.classroom<0:
		if changed:actor.station=anchor
		else:anchor=actor.station
	actor.following=following
	if changed or (actor.until>=0 and clock>=actor.until):
		if not changed:actor.step=(actor.step+1)%4
		actor.task=task
		actor.stop_end=stop_end
		actor.settled=false
		actor.stalled=0.0
		actor.refresh_focus=true
		actor.partner=-1 if family or following else Attention.partner(world.schedule,index)
		actor.until=-1.0
		actor.spot=anchor if task==12 or following else _spot(world,index,task,anchor,actor.step,seed,occupied,actor.pos)
		if changed:
			actor.pause=0.0
			actor.running=false
			actor.velocity=0.0
			actor.leg_goal=Vector2.INF
			actor.steer_until=0.0
			actor.listen_until=0.0
	var step=actor.step
	var habits=HABITS[index] if index<25 and task in [5,7,10,14] else TASKS[task]
	var behavior=habits[(step+seed)%habits.size()]
	behavior=Attention.activity(index,task,step,seed,behavior)
	var own_activity=behavior
	var target=actor.spot
	var remaining=100.0 if family else world.schedule.depart_in(index)
	var passing=task==12
	if passing or remaining<2.5:target=anchor
	if passing:
		if changed:
			var clear=_separate(world,index,anchor,occupied,anchor)
			actor.lane=(clear-anchor).limit_length(92)
		target=_route_target(actor,state,anchor,index,remaining,arriving)
	if following or index==caller:
		behavior=[2,5,3,9][step] if following else 8
		if Book.hero.classroom<0 and not passing and remaining>=3:
			target=_beside(world,actor,following)
	else:actor.side=0
	if not Book.inside:target=world.restrict(target)
	if arriving:
		actor.pos=target
		if Book.inside and Book.hero.classroom<0 and not family and not following and actor.partner<0 and task in [5,6,7,10] and remaining>=3:
			# When a door opens, catch different people at different phases
			# of their errands. They walk from there with their normal gait.
			var prior=_spot(world,index,task,anchor,(step+3)%4,seed,occupied,target)
			var progress=fposmod(Book.hero.time*.13+index*.381966,1.0)
			var start=prior.lerp(target,minf(1,progress*1.48))
			if _gap(start,occupied,Vector2(115,141))>=1:actor.pos=start
	var old:Vector2=actor.pos
	var distance=old.distance_to(Book.pos)
	var near=clampf(world.actor_height(old)*1.26,142,212)
	# 指针或触控落点擦过肩膀时，留出再次点按的时间；不代替玩家触发交谈。
	var height=world.size_for(index,old)
	var focus=Rect2(old-Vector2(height*.4,height+8),Vector2(height*.8,height+22))
	var aiming=focus.has_point(pointer) or focus.has_point(world.target)
	if distance>near+75 and not aiming:actor.noticed=false
	# 只有开学引导的莉莉会主动等玩家走近。点选其他人只短暂停脚，不打断手里的事。
	var welcome=index==0 and day==0 and Book.area==17 and Book.hero.time<490 and distance<near
	if not actor.noticed and (aiming or welcome) and not following and index!=caller and task!=2 and remaining>6:
		actor.noticed=true
		actor.pause=clock+(minf(.85,remaining*.07) if passing else 1.65 if welcome else .82)
	var talking=clock<actor.talking
	var paused=clock<actor.pause and remaining>3 and index!=caller and (not following or talking)
	if paused:target=old
	if talking:behavior=2
	var gap=old.distance_to(target)
	# Once planted, ignore sub-pixel target noise. Unlock on a real move.
	if gap>4.0:actor.settled=false
	elif gap<=1.0:actor.settled=true
	if delta>0 and not paused and not actor.settled:
		var speed=_pace(world,index,actor,own_activity,distance,gap,delta)
		_advance(world,index,actor,target,speed,delta,occupied,passing and remaining<5)
		# 同一落点被占用时就近停下，避免一直在两人之间来回找缝。
		if not passing and not following and index!=caller and Book.hero.classroom<0:
			var closer=old.distance_to(target)-actor.pos.distance_to(target)
			actor.stalled=actor.stalled+delta if closer<delta*4 else 0.0
			if actor.stalled>.65:
				actor.spot=actor.pos
				actor.stalled=0.0
	elif delta>0:
		actor.velocity=0.0
		actor.running=false
		actor.reason=&""
	if actor.until<0 and not passing and not following and index!=caller and actor.pos.distance_to(actor.spot)<2:
		actor.until=clock+_rest(index,task,own_activity,step)
	var gait:Gait=actor.gait
	gait.advance(actor.pos-old,delta,world.size_for(index,actor.pos),actor.running)
	actor.walk=gait.walking
	if actor.walk and actor.running:behavior=10
	if actor.walk:
		actor.refresh_focus=true
	elif actor.refresh_focus and (not paused or arriving) and index!=caller:
		var focus_dir=Attention.focus(world,index,actor,own_activity,arriving)
		if focus_dir>=0 or arriving or changed or gait.hold>0:
			actor.rest_face=focus_dir if focus_dir>=0 else gait.facing
		actor.refresh_focus=false
	var listener=Vector2.INF
	if talking or index==caller:
		listener=Book.pos
	elif actor.partner>=0 and not following and actors.has(actor.partner) and remaining>=5:
		var peer=actors[actor.partner]
		if peer.partner==index and peer.talking<=clock and actor.partner!=caller:
			var separation=peer.pos.distance_squared_to(actor.pos)
			if not peer.walk and separation<270*270:actor.listen_until=clock+.32
			if clock<actor.listen_until and separation<286*286:listener=peer.pos
	_turn(actor,delta,listener!=Vector2.INF,listener)
	actor.act=behavior
	actor.beat=.4 if talking else fposmod(clock+index*.71,5.5+index%4)
	actor.blink=fposmod(clock+index*.314,3.37+index%6*.17)<.14
	actor.mood=[7,7,1,1,9,7,0,6,11,8,9,1][behavior]
	actor.sign=gait.weight<=0 and actor.beat<1.18 and (index+step+Book.hero.day)%3==0
	if task==10:actor.mood=11
	if task==11:actor.mood=4
	if Book.hero.time>=1215:actor.mood=8
	var reaction=mood_of(index)
	if reaction>=0:
		actor.mood=reaction
		actor.sign=true

func _turn(actor,delta:float,engaged:bool,listener:Vector2):
	var gait:Gait=actor.gait
	var facing=actor.rest_face
	if engaged:
		facing=Attention.direction(listener-actor.pos,gait.facing)
	gait.orient(delta,engaged,facing)
	if gait.facing>=2:
		actor.face=1 if gait.facing==2 else -1
	elif engaged and absf(listener.x-actor.pos.x)>8:
		actor.face=1 if actor.pos.x<listener.x else -1

func title(index:int) -> String:
	if index==85:return Book.pick("学校来电话了","School called") if Book.hero.school.fault else Book.pick("等一下！","Wait up!")
	if index==86:return Book.pick("烤箱那边…","About the oven…") if Book.hero.family[1]==0 else Book.pick("来听我说","Got a sec?")
	if index==87:return Book.pick("你猜我藏了什么","Guess what!")
	if not call_subject.is_valid():return Greetings.title(index,caller_kind)
	if _caption_minute!=int(Book.hero.time) or _caption_language!=Book.locale:
		_caption_minute=int(Book.hero.time)
		_caption_language=Book.locale
		_caption=call_subject.call(index,caller_kind)
	return _caption

func draw_sign(canvas,index:int,position:Vector2,scale_height:float):
	var actor=actors[index]
	var is_call=caller==index
	if not is_call and not actor.sign:return
	var symbol=title(index) if is_call else SIGNS[actor.mood]
	var width=canvas.font.get_string_size(symbol,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x+26
	var center=position-Vector2(0,scale_height+44+sin(clock*4)*3)
	var pan=canvas.position
	if not is_call and not Rect2(-pan,Vector2(1280,720)).has_point(position):return
	center.x=clampf(center.x,width/2+8-pan.x,1270-width/2-pan.x)
	center.y=maxf(center.y,111-pan.y)
	var area=Rect2(center-Vector2(width*.5,18),Vector2(width,36))
	var ink=Color("4a2337")
	var fill=Color("ffdc85") if is_call else Color("fff6db")
	canvas.draw_rect(area.grow(3),ink)
	canvas.draw_rect(area,fill)
	for offset in 4:
		canvas.draw_rect(Rect2(center+Vector2(-9+offset*2,19+offset*2),Vector2(18-offset*4,3)),ink)
		canvas.draw_rect(Rect2(center+Vector2(-6+offset*2,17+offset*2),Vector2(13-offset*3,2)),fill)
	canvas.draw_string(canvas.font,area.position+Vector2(13,25),symbol,HORIZONTAL_ALIGNMENT_LEFT,-1,18,ink if is_call else Color("a33745"))
	if is_call:bubble=area.grow(9)
