extends RefCounted

# 每天只为用到的街区对寻路。路径不依赖帧数，读档、定位跳时和正常走时共用同一条线。
const OPENING=[Vector2(706,409),Vector2(935,342),Vector2(431,405),Vector2(621,590),Vector2(292,377)]
const DIRECTIONS=[-7,1,7,-1]
var _paths={}
var _open=[]

func _init():
	for area in 35:
		_open.append(Book.tier(area)==0 or Book.opened(area))

func _route(origin:int,destination:int) -> Array:
	var key=origin*35+destination
	if _paths.has(key):return _paths[key]
	var queue=[origin]
	var parent={origin:-1}
	var cursor=0
	# 等长路径优先经过商街和球馆，避免上班、赴节庆的人借道校门。
	var via_gate={}
	var depth={origin:0}
	while cursor<queue.size():
		var here=queue[cursor]
		cursor+=1
		for step in DIRECTIONS:
			var area=here+step
			if area<0 or area>=35 or not _open[area]:continue
			if absi(step)==1 and absi(here%7-area%7)>1:continue
			if parent.has(area):
				if via_gate.has(area) and area!=17 and not via_gate.has(here) and via_gate[area]==depth[here]+1:
					parent[area]=here
					via_gate.erase(area)
				continue
			parent[area]=here
			depth[area]=depth[here]+1
			if area==17 or via_gate.has(here):via_gate[area]=depth[area]
			queue.append(area)
		if parent.has(destination) and depth[here]>=depth[destination]:break
	# 老存档中的特殊约定可能指向尚未开放的街区；不让它破坏其余人的路线。
	if not parent.has(destination):return []
	var path=[]
	var at=destination
	while at!=-1:
		path.push_front(at)
		at=parent[at]
	_paths[key]=path
	return path

# 走南侧校车道、北面球场或东西侧廊就近进楼，避免每条路线都横穿同一条走廊。
func _school_door(index:int,entries:Array,i:int) -> Vector2:
	var previous=entries[i-1][1] if i>0 else 17
	var following=entries[i+1][1] if i+1<entries.size() else 17
	var edge=17
	if previous!=17:
		var path=_route(previous,17)
		if path.size()>1:edge=path[-2]
	elif following!=17:
		var path=_route(17,following)
		if path.size()>1:edge=path[1]
	var lane=(index+int(Book.hero.day))%5
	match edge:
		24:return Vector2(580+lane*30,330+lane*9)
		10:return Vector2(580+lane*30,367)
		18:return Vector2(1070+lane*20,305)
		_:return Vector2(205+lane*28,305)

# 外场志愿者在来路接待，散场前换到返程一侧收节目单。全程仍是任务 10。
func _booth(index:int,entries:Array,i:int) -> Vector2:
	var area=entries[i][1]
	if area==17:
		var door=_school_door(index,entries,i)
		return Vector2(door.x,295+index%5*7)
	var start=entries[i][2]==10
	var other=entries[i-1][1] if start else entries[i+1][1]
	if other==area:return Vector2(260+index%6*150,396+index%3*80)
	var path=_route(other,area) if start else _route(area,other)
	if path.size()<2:return Vector2(640,420)
	var edge=_edge(area,path[-2] if start else path[1],(index+int(Book.hero.day))%5)
	return edge.move_toward(Vector2(640,490),90+index%4*25)

func anchor(index:int,entries:Array,i:int,room:int) -> Vector2:
	var stop=entries[i]
	var area=stop[1]
	if area==24 and stop[2]==1:
		return preload("res://game/school_bus.gd").FEET[24]+Vector2(-108 if index%2==0 else 110,-3-index%3*13)
	if area==23 and index==9 and Book.hero.day==0 and stop[2]==1:return Vector2(1030,498)
	if area==17 and Book.hero.day==0 and index<5 and stop[0]<=445:return OPENING[index]
	if room==-2 and (stop[2]==10 or (i>0 and entries[i-1][2]==10)):return _booth(index,entries,i)
	if area==17 and room!=-2:return _school_door(index,entries,i)
	if area==18 and room!=-2 and ((i>0 and entries[i-1][1]==17) or (i+1<entries.size() and entries[i+1][1]==17)):
		return Vector2(128,365)
	if room!=-2:
		# 室内由 World 排座；路段从这栋楼的门口衔接。
		return Vector2(640,356)
	var peer=stop[5]
	var slot=mini(index,peer) if peer>=0 else index
	var shift=135 if peer>=0 and peer<index else 0
	if area==17:
		return Vector2(235+slot%4*119+shift,337+floori(slot/4.0)%3*93)
	# 成对散步的朋友走同一条小路；每个工作日换一批人经过林荫道。
	if stop[2] not in [2,10,12] and Book.today.weather not in [2,3,5]:
		match (slot+int(Book.hero.day))%6:
			0:return Vector2(242+slot*83%700+shift,1046+slot%3*51)
			2:return Vector2(-410+slot*89%286+shift,459+slot%4*39)
			4:return Vector2(1370+slot*73%271+shift,448+slot%4*43)
	return Vector2(148+slot%7*137+shift,389+floori(slot/7.0)%3*90)

func _edge(area:int,other:int,lane:int) -> Vector2:
	var direction=other-area
	if absi(direction)==7:
		return Vector2(580+lane*30,640 if direction>0 else 278 if area==17 else 339)
	return Vector2(-640 if direction<0 else 1920,413+lane*42)

func _line(segments:Array,area:int,a:Vector2,b:Vector2):
	var length=a.distance_to(b)
	if length<0.1:return
	var start=0.0 if segments.is_empty() else segments[-1][0]
	segments.append([start+length,area,a,b])

func _street(segments:Array,area:int,a:Vector2,b:Vector2):
	if area!=17 and (a.y>=988)!=(b.y>=988):
		var near=Vector2(640,1015 if a.y>=988 else 628)
		var far=Vector2(640,1015 if b.y>=988 else 628)
		_line(segments,area,a,near)
		_line(segments,area,near,far)
		_line(segments,area,far,b)
		return
	if area!=17 or (a.x>=570 and a.x<=710 and b.x>=570 and b.x<=710):
		_line(segments,area,a,b)
		return
	# 校园横向通道在长椅北侧；南北通道穿过桌子和售货机之间。
	var first=Vector2(a.x,305)
	var last=Vector2(b.x,305)
	_line(segments,area,a,first)
	_line(segments,area,first,last)
	_line(segments,area,last,b)

func build_leg(index:int,here:Array,there:Array,from:Vector2,to:Vector2) -> Array:
	if here[2] in [2,10,17] or (here[1]==there[1] and from==to):return []
	var path=_route(here[1],there[1])
	var lane=(index+int(Book.hero.day))%5
	var segments=[]
	var point=from
	for i in path.size():
		var area=path[i]
		var end=to if i==path.size()-1 else _edge(area,path[i+1],lane)
		_street(segments,area,point,end)
		if i+1<path.size():point=_edge(path[i+1],area,lane)
	if segments.is_empty():return []
	var length=segments[-1][0]
	# 依照游戏内分钟分配路程，按各人的习惯错开出发。
	# At the default 0.5 game minutes per second, a 62 px/s walker
	# covers 124 px/min. Do not route people through town for hours.
	var pace=112+(index*13)%31
	if Book.today.weather in [2,3,5]:pace-=8
	# 短课间只能使用两次铃声之间的时间，不能为赶路提前下课。
	var available=there[0]-here[0]
	var stay=1
	if here[5]>=0:stay=42 # 合作结束后才动身，16:05 发动态时双方都在现场。
	elif available>=60:stay=clampi(available-ceili(length/float(pace)),15,30)
	elif available>=30:stay=clampi(available-ceili(length/float(pace)),4,10)
	var span=mini(available-stay,maxi(3,ceili(length/pace)))
	if span<=0:return []
	# 路太远或课间太短时用接驳。先走至上车点，末段从下车点走向目的地。
	# 保留街区路径供查询；不会在途经的每条街生成一个追不上时钟的人。
	if (length/span>168 or span>20) and path.size()>1:
		span=mini(span,4+path.size()*2)
		var reach=minf(178,pace*span*.42)
		var first=segments.front()
		var last=segments.back()
		return [there[0]-span,pace,segments,[span,first[2].move_toward(first[3],reach),last[3].move_toward(last[2],reach)]]
	return [there[0]-span,length/span,segments]

static func walk(route:Array,minute:float,state:Dictionary):
	if route.size()>3:
		var ride=route[3]
		var elapsed=minute-route[0]
		var walk_time=minf(1.6,ride[0]*.32)
		var boarding=elapsed<ride[0]-walk_time
		var line=route[2].front() if boarding else route[2].back()
		var base=line[2] if boarding else line[3]
		var minutes=elapsed if boarding else ride[0]-elapsed
		state.area=line[1]
		state.pos=base.move_toward(ride[1 if boarding else 2],maxf(0,minutes)*route[1])
		state.room=-2
		state.task=12
		state.walking=true
		state.shuttle=true
		if boarding and elapsed>=walk_time:
			var portion=elapsed/ride[0]
			for segment in route[2]:
				if segment[0]>=portion*route[2].back()[0]:
					state.area=segment[1]
					break
			state.room=-4
			state.walking=false
		# Visual walkers may take a few steps ahead, but never past the
		# boarding stop, the next turn, or their destination.
		state.walk_end=ride[1] if boarding else base
		state.leave_at=route[0]+(walk_time if boarding else ride[0])
		return
	var distance=(minute-route[0])*route[1]
	var start=0.0
	for line in route[2]:
		if distance<line[0]:
			state.area=line[1]
			state.room=-2
			state.task=12
			state.pos=line[2].lerp(line[3],(distance-start)/(line[0]-start))
			state.walk_end=line[3]
			state.walking=true
			# 下一条街的边界比整段日程结束得早，过街前不要再停下来。
			for edge in route[2]:
				if edge[1]==line[1]:state.leave_at=route[0]+edge[0]/route[1]
			return
		start=line[0]
