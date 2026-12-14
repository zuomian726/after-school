extends RefCounted

const SharedSocial=preload("res://game/together_social.gd")
const Gathering=SharedSocial.Data
const School=preload("res://game/school.gd")
const Bonds=preload("res://game/bonds.gd")
const DayPlan=preload("res://game/routes_day.gd")
const Paths=preload("res://game/routes_path.gd")

# plans 仍是节庆和其他模块使用的 [分钟, 区域, 任务]。双语文案与路线只在内存中。
var plans:Array=[]
var current:Array=[]
var cached_day=-1
var owner:Dictionary
var moment=-1

var _routes=[]
var _stops=[]
var _rooms=[]
var _points=[]
var _legs=[]
var _cursors=[]
var _context=[]
var _overrides=[]
var _daily_key=[]
var _daily_slots=[]
var _home_index=-1
var _home_walk_end=0
var _paths
var _day

func _triples(entries:Array) -> Array:
	var result=[]
	for entry in entries:result.append([entry[0],entry[1],entry[2]])
	return result

func make_plan(index:int) -> Array:
	if index<0 or index>=85:return []
	refresh()
	return plans[index].duplicate(true)

# -2 户外，-1 室内，0–4 本班教室。以停靠时刻判定，路上不会重新抽取班级。
func room_for(index:int,area:int,task:int) -> int:
	return _room(index,area,task,Book.hero.time)

func _room(index:int,area:int,task:int,at:float) -> int:
	if task==DayPlan.SCHOOL_RIDE:return -4
	if task in [1,12]:return -2
	if area==17 and task==2:return School.group(index)
	if area==17 and Book.today.school and School.is_student(index):
		if task==3:
			if at==School.ENDS[0]:return School.group(index)
			match DayPlan.lunch_seat(index):
				0:return School.group(index)
				1:return -1
				_:return -2
		if task==5 and at<926:
			if Book.hero.day==0 and index<5 and at<=445:return -2
			match DayPlan.hall_pass(index,at):
				1:return -1
				2:return -2
			return School.group(index)
	if area==17 and task==6 and index>=25 and (index-25)%12==1:return -2
	if task==10:return -1 if DayPlan.booth_duty(index) else -2
	if task==6 and at>950 and Book.today.event>=0 and area==Book.db.events[Book.today.event][2] and DayPlan.booth_duty(index):return -1
	if task==6 and area in [7,9,12,19,24,31]:return -2
	if task==13 and area in [19,31]:return -2
	if task in [0,6,8,9,11,13,14]:return -1
	if area in [0,14,15,16,18,22,25,26,29,30,32,33]:return -1
	return -2

func _wet() -> bool:
	return Book.today.weather in [2,3,5]

# 晚饭后回家待客的时段来自 Visits。插入实际停靠点，让下一段从家门出发，
# 而不是在拜访结束时跳回原先从餐厅去电影院的半路上。
func _home_stop(index:int,entries:Array):
	var slot=Book.Visits.window_for(plans[index])
	if not slot:return
	var start=maxi(slot[0],_home_walk_end)
	var host=Book.Visits.schedule_override(index,start,plans[index])
	if not host:return
	var at=entries.size()-1
	while entries[at-1][0]>=start:at-=1
	if entries[at][0]>slot[1]:
		entries.insert(at,[slot[1],host[1],0,"准备出门看晚场电影","Get ready for the late movie",-1])
	entries.insert(at,[start,host[1],host[3],host[5],host[6],-1])

func _compile(index:int):
	var entries=_routes[index].duplicate(true)
	plans[index]=_triples(entries)
	if index==_home_index:_home_stop(index,entries)
	# 已约好见面的同学从放学处出发。保留原计划，取消或履约后能直接恢复。
	var booked=Bonds.meeting_today(index) and Book.hero.time<=Bonds.END
	if booked:
		var drop=entries.size()-1
		while entries[drop][0]>School.ENDS[-1]:drop-=1
		var resume=entries[drop]
		while drop+1<entries.size() and entries[drop+1][0]<=Bonds.END:
			resume=entries.pop_at(drop+1)
		if drop+1==entries.size() or entries[drop+1][0]>Bonds.END+1:
			resume=resume.duplicate()
			resume[0]=Bonds.END+1
			entries.insert(drop+1,resume)
		entries.insert(drop+1,[Bonds.START,Book.hero.circle.meeting[2],7,"在约好的地方等你","Waiting for you at the meeting spot",-1])
	var rooms=[]
	var points=[]
	var legs=[]
	for i in entries.size():
		var entry=entries[i]
		var meeting=entry[0]==Bonds.START and booked
		var room=-2 if meeting else _room(index,entry[1],entry[2],entry[0])
		rooms.append(room)
		var point=_paths.anchor(index,entries,i,room)
		points.append(Vector2(746,465) if meeting else point)
		if i>0:
			var prior=entries[i-1]
			var indoors=prior[1]==entry[1] and (room!=-2 or rooms[i-1]!=-2)
			var waiting=booked and prior[0]==Bonds.START
			legs.append([] if indoors or waiting else _paths.build_leg(index,prior,entry,points[i-1],points[i]))
	legs.append([])
	_stops[index]=entries
	_rooms[index]=rooms
	_points[index]=points
	_legs[index]=legs
	_cursors[index]=0

func _rebuild(context:Array):
	owner=Book.hero
	cached_day=Book.hero.day
	moment=-1
	_context=context
	_daily_key=[]
	for table in [plans,_stops,_rooms,_points,_legs,_cursors]:table.resize(85)
	_day=DayPlan.new()
	_paths=Paths.new()
	_routes.clear()
	for index in 85:_routes.append(_day.build(index))
	_reserve()
	for index in 85:_compile(index)

# Schedule flexible errands around real commitments. A full room changes
# the plan before anyone sets out. Never discard visible people at draw time.
func _reserve():
	var load_by_time={}
	var choices=[]
	for n in 85:
		var index=(n*23+cached_day*11)%85
		var entries=_routes[index]
		for pos in entries.size()-1:
			var stop=entries[pos]
			var at=stop[0]
			var area=stop[1]
			var task=stop[2]
			if area not in [15,16,18,24,25,26,30,31,32,33] or at>=1080 or task==0:continue
			var room=_room(index,area,task,at)
			if room< -2:continue
			var slots=[]
			for segment in range(at/15,ceili(entries[pos+1][0]/15.0)):
				slots.append((area*2+room+2)*100+segment)
			var free_time=not Book.today.school or at>920
			var optional=free_time and stop[5]<0 and task in [4,5,6,7,8,9,14,15,16]
			if optional and (School.is_student(index) or at>=1030 or _day._off_duty(index)) and not (pos+1<entries.size() and entries[pos+1][2]==10):
				choices.append([index,pos,slots])
			else:
				for key in slots:load_by_time[key]=load_by_time.get(key,0)+1
	for item in choices:
		var index=item[0]
		var pos=item[1]
		var busy=false
		for key in item[2]:
			if load_by_time.get(key,0)>=6:
				busy=true
				break
		if busy:
			var entry=_routes[index][pos]
			var home=DayPlan.Profiles.at_home(index)
			if _routes[index][pos-1][2]==0 or _routes[index][pos+1][2]==0:
				home=[home[0],0,"在家整理明天要带的东西","Pack for tomorrow at home"]
			_routes[index][pos]=[entry[0],home[0],home[1],home[2],home[3],-1]
		else:
			for key in item[2]:load_by_time[key]=load_by_time.get(key,0)+1

func _cursor(index:int,minute:float) -> int:
	var list=_stops[index]
	var i=_cursors[index]
	while i>0 and list[i][0]>minute:i-=1
	while i+1<list.size() and list[i+1][0]<=minute:i+=1
	return i

func _normal(index:int,minute:float) -> Dictionary:
	var i=_cursor(index,minute)
	if minute==Book.hero.time:_cursors[index]=i
	var list=_stops[index]
	var stop=list[i]
	var after=list[i+1] if i+1<list.size() else [1440,stop[1]]
	var state={"area":stop[1],"room":_rooms[index][i],"task":stop[2],"pos":_points[index][i],
		"walking":false,"next":after[1],"when":after[0]}
	var leg=_legs[index][i]
	if leg and minute>=leg[0]:Paths.walk(leg,minute,state)
	elif stop[2]==10 and state.room==-2 and i+1<list.size() and _rooms[index][i+1]==-2:
		var fraction=(minute-stop[0])/(after[0]-stop[0])
		state.pos=state.pos.lerp(_points[index][i+1],smoothstep(0.15,0.85,fraction))
	return state

# Keep expensive schedule decisions cached, but evaluate the current
# segment at the render time so slow walkers do not stop between ticks.
func visual_point(index:int) -> Vector2:
	var state=current[index]
	if state.walking and state.task==12:
		var leg=_legs[index][_cursors[index]]
		if leg:
			var pose={"area":state.area,"pos":state.pos}
			Paths.walk(leg,Book.hero.time,pose)
			if pose.area==state.area:return pose.pos
	return state.pos

# 提前收好东西、走回集合点，临近出发时不再开启下一轮闲逛。
func depart_in(index:int) -> float:
	var state=current[index]
	if state.walking:return state.get("leave_at",state.when)-Book.hero.time
	var slot=_cursors[index]
	var leg=_legs[index][slot]
	if leg and not state.walking and state.when==_stops[index][slot+1][0]:
		return leg[0]-Book.hero.time
	return state.when-Book.hero.time

func _visiting(index:int) -> bool:
	var visits=Book.hero.house.visitors
	return visits.size()==2 and visits[0]==index and visits[1]==cached_day

func _host() -> int:
	var invitation=Book.hero.get("visits",{}).get("plan",[])
	if invitation.size()!=2 or invitation[1]!=Book.hero.day or invitation==Book.hero.house.visitors:return -1
	return invitation[0]

func _daily_ready() -> bool:
	var hero=Book.hero
	return hero.has("daily") and hero.daily.get("ready",false) and hero.daily.get("day",hero.day)==hero.day

func _story_slot(index:int,minute:float) -> Array:
	if index not in SharedSocial.MEMBERS or not Book.hero.has("together"):return []
	if Book.today.school and School.period_at(minute)>=0:return []
	return Gathering.gathering(index,minute)

func _daily_slot(index:int,minute:float) -> Array:
	if not _daily_ready() or index<0 or index>=85:return []
	var lesson=Book.today.school and School.is_student(index)
	if lesson and School.period_at(minute)>=0:return []
	var slot=Book.Daily.gathering(index,minute)
	if not slot or slot[0]<=minute:return []
	# 计划可能跨过上课、节庆、生日、约好的家访或共同剧情的开始时刻。
	var end=slot[0]
	if lesson:
		for start in School.STARTS:
			if minute<start:end=mini(end,start)
	if minute<Gathering.OPEN and end>Gathering.OPEN and _story_slot(index,Gathering.OPEN):end=Gathering.OPEN
	if index==_home_index:
		var home=Book.Visits.window_for(plans[index])
		if home:
			if minute>=home[0] and minute<home[1]:return []
			if minute<home[0]:end=mini(end,home[0])
	var stops=_stops[index]
	for i in range(_cursor(index,minute),stops.size()):
		var stop=stops[i]
		if stop[0]>=end:break
		if stop[2] in [2,10,11]:
			if stop[0]<=minute:return []
			end=stop[0]
	slot[0]=end
	return slot

func _special(index:int,minute:float) -> Array:
	# 同行优先于赴约和来访。邀请只记录日期，早晨受邀的学生上课时仍须回班。
	if index<0 or index>=85 or minute>=1440:return []
	if Bonds.walking(index) and minute>=floori(Book.hero.time) and minute<Book.hero.circle.walk[1]:
		var party=Book.hero.circle.walk
		return [party[1],party[2],party[3],7,Book.pos+Vector2(100,5),"和你结伴同行","Walking with you"]
	var waiting=Bonds.waiting_for(index)
	if minute!=Book.hero.time:
		waiting=Bonds.meeting_today(index) and minute>=Bonds.START and minute<=Bonds.END
	if waiting:
		return [Bonds.END+1,Book.hero.circle.meeting[2],-2,7,Vector2(746,465),"在约好的地方等你","Waiting for you at the meeting spot"]
	if _visiting(index) and minute>=floori(Book.hero.time):
		if Book.today.school and minute>=School.STARTS[0] and minute<School.ENDS[-1]:return []
		var end=School.STARTS[0] if Book.today.school and minute<School.STARTS[0] else 1440
		if Bonds.meeting_today(index) and minute<Bonds.START:end=mini(end,Bonds.START)
		return [end,23,-1,8,Vector2(846,554),"在你家做客","Visiting your home"]
	var slot=_story_slot(index,minute)
	if not slot:slot=_daily_slot(index,minute)
	if not slot:return []
	if Bonds.meeting_today(index) and minute<Bonds.START:slot[0]=mini(slot[0],Bonds.START)
	return slot

func _apply_special(index:int):
	var extra=_special(index,Book.hero.time)
	if extra.is_empty():return
	var end=extra[0]
	var later=_special(index,end)
	var next_area=later[1] if later else _normal(index,end).area
	current[index]={"area":extra[1],"room":extra[2],"task":extra[3],"pos":extra[4],"walking":false,
		"next":next_area,"when":end}
	if not _visiting(index) and not Bonds.waiting_for(index) and not Bonds.walking(index):
		if _story_slot(index,Book.hero.time):current[index].gathering=true
		else:current[index].daily=true

func refresh():
	var hero=Book.hero
	var minute=floori(hero.time*4)
	var date=Book.today
	var tier=3 if Book.opened(0) else 2 if Book.opened(1) else 1 if Book.opened(7) else 0
	var meeting=hero.circle.meeting
	if meeting and (meeting[1]!=hero.day or hero.time>Bonds.END):meeting=[]
	var context=[date.grade,date.season,date.weather,date.school,date.event,tier,meeting]
	var walk=hero.circle.walk
	var visits=hero.house.visitors
	var previous=_home_index
	_home_index=_host()
	var walk_end=walk[1] if walk and walk[0]==_home_index else 0
	var changed=previous!=_home_index or _home_walk_end!=walk_end
	_home_walk_end=walk_end
	if cached_day!=hero.day or not is_same(owner,hero) or context!=_context:
		_rebuild(context.duplicate(true))
	elif changed:
		# 改约只需重排涉及的住户。
		if previous>=0 and previous!=_home_index:_compile(previous)
		if _home_index>=0:_compile(_home_index)
		moment=-1
	# 结局可以在同一分钟内结算，立刻撤掉已经结束的聚会。
	var together=hero.get("together",{})
	var overrides=[walk,visits,Book.pos if walk else null,together.get("start",-1)]
	for story in together.get("stories",[]):overrides.append([story.stage,story.get("called",-1),story.get("outcome",0)])
	# 只在计划替换时扫描全体。当天任意时间都可能有新安排，不能套用剧情时间窗。
	var daily_key=[hero.day,hero.daily.revision if _daily_ready() else -1]
	if daily_key!=_daily_key:
		_daily_key=daily_key
		_daily_slots.clear()
		if _daily_ready():
			for index in 85:
				var span=Book.Daily.slot(index)
				if span:_daily_slots.append([index,span[0],span[1]])
	overrides.append(daily_key)
	if moment==minute and overrides==_overrides:return
	moment=minute
	_overrides=overrides.duplicate(true)
	current.clear()
	for index in plans.size():
		current.append(_normal(index,hero.time))
	var affected=[]
	for plan in [visits,meeting,walk]:
		if plan and plan[0] not in affected:affected.append(plan[0])
	if together and hero.time>=Gathering.OPEN and hero.time<Gathering.CLOSE:
		for index in SharedSocial.MEMBERS:
			if index not in affected:affected.append(index)
	for span in _daily_slots:
		if hero.time>=span[1] and hero.time<span[2] and span[0] not in affected:affected.append(span[0])
	for index in affected:_apply_special(index)

func _text(stop:Array) -> String:
	var label=stop[3+Book.locale]
	var peer=stop[5]
	if peer<0:return label
	var busy=not _story_slot(peer,stop[0]).is_empty()
	if not busy and _daily_ready():
		busy=not _daily_slot(peer,stop[0]).is_empty()
		if current[peer].get("daily",false) and _stops[peer][_cursors[peer]][0]==stop[0]:busy=true
	if busy or _visiting(peer) or (Bonds.meeting_today(peer) and Book.hero.time<=Bonds.END) or Bonds.walking(peer):
		return Book.pick("先独自准备 · ","Preparing solo · ")+label
	if Book.hero.time>=stop[0] and _stops[peer][_cursors[peer]][0]==stop[0] and current[peer].task==12:
		return Book.pick("整理合作记录 · ","Wrapping up · ")+label
	return Book.pick("和%s一起 · ","With %s · ")%Book.person(peer)+label

func description(index:int) -> String:
	if index<0 or index>=85:return ""
	refresh()
	var extra=_special(index,Book.hero.time)
	if extra:return extra[5+Book.locale]
	var state=current[index]
	if state.task==DayPlan.SCHOOL_RIDE:
		return Book.pick("坐校车去高中，%s 到站","School bus to Maplewood High · due %s")%Book.clock(state.when)
	if state.task==12:
		if state.room==-4:
			return Book.pick("乘接驳车去%s，%s 到达","Riding to %s · due %s")%[Book.place(state.next),Book.clock(state.when)]
		var at=_cursors[index]
		if state.get("shuttle",false):
			if state.area==state.next:
				return Book.pick("已在%s下车，步行至目的地 · %s","Off the shuttle at %s · due %s")%[Book.place(state.next),Book.clock(state.when)]
			return Book.pick("等接驳车去%s，预计 %s 到达","Shuttle to %s · due %s")%[Book.place(state.next),Book.clock(state.when)]
		if _stops[index][at][1]==state.next:
			return Book.pick("步行去下一个集合点 · ","Walking over · ")+_text(_stops[index][at+1])
		return Book.pick("去%s，预计 %s 到达","Heading to %s · due %s")%[Book.place(state.next),Book.clock(state.when)]
	return _text(_stops[index][_cursors[index]])

# 在返回的副本里叠加临时安排。存档中同行和来访没有开始时间，只从当前分钟起更新。
func _overlay(index:int,result:Array,extra:Array,start:int):
	while extra:
		var end=extra[0]
		if end<=start:return
		var cursor=0
		while cursor<result.size() and result[cursor][0]<start:cursor+=1
		while cursor<result.size() and result[cursor][0]<end:result.remove_at(cursor)
		result.insert(cursor,[start,extra[1],extra[5+Book.locale]])
		if end>=1440:return
		start=end
		extra=_special(index,start)
		if not extra and (cursor+1==result.size() or result[cursor+1][0]>start):
			var next=_stops[index][_cursor(index,start)]
			result.insert(cursor+1,[start,next[1],_text(next)])

func itinerary(index:int) -> Array:
	if index<0 or index>=85:return []
	refresh()
	var result=[]
	var stop_index=_cursors[index]
	for i in _stops[index].size():
		var stop=_stops[index][i]
		result.append([stop[0],stop[1],description(index) if i==stop_index and stop[2]==DayPlan.SCHOOL_RIDE else _text(stop)])
		# 只补充当前这段路，不让途经的每条街占满手机。
		if i==stop_index and current[index].task==12:
			result.append([_legs[index][i][0],current[index].area,description(index)])
	# 按起点顺序覆盖，跨过保护时段后从该时段的终点继续。
	var starts=[]
	if _daily_ready():
		var span=Book.Daily.slot(index)
		if span:
			starts.append(span[0])
			var resume=[Bonds.END+1,Gathering.CLOSE]
			if Book.today.school and School.is_student(index):resume.append_array(School.ENDS)
			if index==_home_index:
				var home=Book.Visits.window_for(plans[index])
				if home:resume.append(home[1])
			for i in range(1,_stops[index].size()):
				if _stops[index][i-1][2] in [2,10,11]:resume.append(_stops[index][i][0])
			for after in resume:
				if after>span[0] and after<span[1] and after not in starts:starts.append(after)
	if Book.hero.time<Gathering.CLOSE and _story_slot(index,Gathering.OPEN) and Gathering.OPEN not in starts:
		starts.append(Gathering.OPEN)
	starts.sort()
	for at in starts:
		var slot=_special(index,at)
		if slot:_overlay(index,result,slot,at)
	var extra=_special(index,Book.hero.time)
	if extra and not current[index].get("gathering",false) and not current[index].get("daily",false):
		var start=Bonds.START if Bonds.waiting_for(index) and not Bonds.walking(index) else floori(Book.hero.time)
		_overlay(index,result,extra,start)
	return result

func visible_people(area:int) -> Array:
	refresh()
	var people=[]
	for index in current.size():
		if current[index].area==area and current[index].task!=0 and current[index].room==(Book.hero.classroom if Book.inside else -2):people.append(index)
	return people
