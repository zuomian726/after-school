extends RefCounted
const Atlas=preload("res://game/scenery_map.gd")
const School=preload("res://game/school.gd")
const Home=preload("res://game/home.gd")
const Bus=preload("res://game/school_bus.gd")
const STORE=Vector2(983,466)
const LANE=Vector2(944,562)
var app
var w
var manual={}
var current={}
var walking=false
var task:Button
var owner:Dictionary
var day=-1
var trail=PackedVector2Array()
var target_scene=[]
var retries=0
var previous=Vector2.INF
var site:Button

func setup(host):
	app=host
	w=host.world

func _goal(area:int,room=-2,label="",feet=Vector2.INF,then=Callable(),who=-1) -> Dictionary:
	return {"area":area,"room":room,"label":label if label else Book.place(area),"feet":feet,"then":then,"who":who,"floor":1}

func _reset():
	manual={}
	current={}
	walking=false
	trail.clear()
	target_scene=[]
	retries=0

func cancel():
	if walking:
		w.route.clear()
		w.target=Vector2.INF
	_reset()

func go(area:int,room:int=-2,who:int=-1,then:Callable=Callable()):
	var label=Book.place(area)
	if room>=0:label=Book.pick("教室 ","Room ")+School.CLASSES[room]
	if who>=0:label=Book.pick("找","Find ")+Book.Feelings.label(who)
	var goal=_goal(area,room,label,Vector2.INF,then,who)
	if room==-4 and who in range(85):
		goal.area=w.schedule.current[who].next
		goal.room=-2
	_start(goal)

func to_point(area:int,room:int,point:Vector2,label:String,then:Callable):
	var goal=_goal(area,room,label,point,then)
	if area==23 and Home.at_home():goal.floor=Book.hero.house.floor
	_start(goal)

func bedroom(point:Vector2,label:String,then:Callable):
	var goal=_goal(23,-1,label,point,then)
	goal.floor=0
	_start(goal)

func _start(g:Dictionary):
	if not Book.opened(g.area):
		var gate=Book.milestones[Book.tier(g.area)]
		app.info(Book.place(g.area),Book.pick("第 %d 天起，走访 %d 处后开放。","From day %d after visiting %d places.")%gate,app.hud)
		return
	if Atlas.route(Book.area,g.area).is_empty():
		app.info(Book.place(g.area),Book.pick("沿路还有未开放的街区。","The connecting streets are still closed."),app.hud)
		return
	cancel()
	w.commute.cancel(w)
	app.street_life.intent=-1
	w.route.clear()
	w.target=Vector2.INF
	owner=Book.hero
	day=owner.day
	manual=g.duplicate()
	walking=true
	if app.screen!="world":app.hud()
	update()

func _destination():
	var h=Book.hero
	var t=h.time
	var p=School.next_period()
	if p>=0 and School.STARTS[p]-t<=45:
		var section=School.group(-1)
		var course=School.subject(h.day,section,p)
		var loc=School.destination(course)
		var msg=Book.pick("去","Go to ")+Book.word(School.ROOMS[course])
		if Book.area==loc and Book.inside and (loc!=17 or h.classroom==section):msg=Book.pick("开始上课","Attend class")
		return _goal(loc,section if loc==17 else -1,msg,Vector2.INF,app.classes)
	if t>=1230:
		var bedtime=_goal(23,-1,Book.pick("回家休息","Head home"),Vector2(233,397))
		bedtime.floor=0
		return bedtime
	if h.circle.meeting.size()==3 and h.circle.meeting[1]==h.day and t>=890 and t<1020:
		return _goal(h.circle.meeting[2],-2,Book.pick("赴约 · ","Meet ")+Book.person(h.circle.meeting[0]))
	if t<495 and Home.at_home() and Book.today.school:
		if not h.house.floor:
			var box=h.day==0 and not h.props.has("unpacked")
			var plan=_goal(23,-1,Book.pick("整理搬家箱","Unpack") if box else Book.pick("下楼","Downstairs"),Vector2(1136,421) if box else Vector2(1018,530),app.street_life._morning)
			plan.floor=0
			return plan
		if not Home.today("breakfast"):return _goal(23,-1,Book.pick("吃早餐","Breakfast"),Vector2(343,324),app.breakfast)
	if h.guide==0 and Book.today.school and t<900:
		return _goal(17,-1,Book.pick("领取 17 号柜","Claim locker 17"),Vector2(306,411),app.decor.open_locker)
	if h.guide==1 and Book.today.school and t<900:
		var lily=app.planner.person_now(0)
		if lily.room>=-2 and Book.opened(lily.area):return _goal(lily.area,lily.room,Book.pick("找莉莉","Find Lily"),Vector2.INF,Callable(),0)
	if t>=660 and t<775 and Book.today.grade<4:return _goal(32,-1,Book.pick("午餐 · 汉堡店","Lunch · Diner"))
	if t<900:
		if t<495 and Book.today.school:return _goal(17,-1,Book.pick("去上学","Head to school"))
		return _goal(15,-1,Book.pick("自由时间 · 图书馆","Free time · Library"))
	if t<1080 and Book.today.grade<4:
		if h.club>=0:
			return _goal(Book.db.venues[h.club],-1,Book.pick("训练 · ","Train · ")+Book.word(Book.db.clubs[h.club]),Vector2.INF,app.activities)
		return _goal(17,-1,Book.pick("社团招新 · 公告栏","Clubs · Notice board"),Vector2(1154,414),app.club_board.open)
	if t<1140:return _goal(25,-2,Book.pick("逛便利店","Corner shop"),STORE,app.corner.open)
	if t<1230:return _goal(22,-2,Book.pick("逛居民街","Visit the neighborhood"),LANE,app.residential.open)
	return _goal(23,-1,Book.pick("回家","Home"))

func _press():
	if walking:
		cancel()
		update()
	elif current:_start(current)

func _side():
	if Book.area==25:to_point(25,-2,STORE,Book.pick("便利店","Corner shop"),app.corner.open)
	elif Book.area==22:to_point(22,-2,LANE,Book.pick("居民街","Neighborhood"),app.residential.open)

func mount():
	site=null
	task=app.action(app.ui,"",_press)
	task.name="WalkingTask"
	task.add_theme_font_size_override("font_size",17)
	task.custom_minimum_size=Vector2(212,48)
	task.clip_text=true
	if not Book.inside and Book.area in [22,25]:
		site=app.action(app.ui,Book.pick("便利店","Corner shop") if Book.area==25 else Book.pick("居民街","Neighborhood"),_side,true)
		site.name="LocalDoor"
		site.add_theme_font_size_override("font_size",18)
		site.custom_minimum_size=Vector2(116,46)
		follow()
	update(false)

func follow():
	if not is_instance_valid(site) or not site.is_inside_tree():return
	var anchor=STORE if Book.area==25 else LANE
	site.position=(anchor+w.avenue.shift-Vector2(58,182)).round()
	site.visible=site.position.x>=0 and site.position.x<1164 and site.position.y>=90 and site.position.y<600

# A step ends at the edge of a walkable block, on a doorstep or at the target.
func _step(g:Dictionary) -> Array:
	var here=Book.area
	var h=Book.hero
	if Book.inside:
		if h.classroom>=0 and (here!=g.area or h.classroom!=g.room):
			return [Vector2(1189,324),"exit"]
		if here==23 and not h.house.floor and (g.area!=23 or g.room==-2 or g.floor==1):
			return [Vector2(1018,530),"down"]
		if here!=g.area or g.room==-2:return [Vector2(652,603),"exit"]
		if here==23 and h.house.floor!=g.floor:return [Vector2(1148,405),"up"]
		if here==17 and g.room>=0 and h.classroom!=g.room:return [Vector2(953,431),"class"]
	elif here!=g.area:
		var route=Atlas.route(here,g.area)
		if route.size()<2:return []
		return [Vector2.INF,"block",route[1]]
	elif g.room!=-2:
		return [w.passages.return_to(here),"enter"]
	var feet=g.feet
	if g.get("bus",false):
		feet=Bus.FEET.get(here,w.passages.return_to(here))
	elif g.who>=0:
		feet=w.person_pos(g.who) if g.who>=85 or w.life.actors.has(g.who) else w.schedule.current[g.who].pos
	if not feet.is_finite():
		if Book.inside:return [Book.pos,"end"]
		feet=w.passages.return_to(here)
	return [w.restrict(feet),"end"]

func _plot(step:Array,move:bool):
	var original=w.target
	var old_route=w.route.duplicate()
	w.target=Vector2.INF
	w.route.clear()
	if step[1]=="block":w.walk_to_block(step[2])
	elif not Book.inside:w.walk_outside(step[0])
	elif Home.at_home() or Book.hero.classroom>=0:
		w.paths.prepare(2+int(Book.hero.house.floor) if Home.at_home() else 1,w)
		w.route=w.paths.route(Book.pos,step[0])
		w.follow_route()
	else:w.target=step[0]
	trail.clear()
	if w.target.is_finite():trail.append(w.target)
	trail.append_array(w.route)
	if not move:
		w.target=original
		w.route=old_route

func _next(step:Array):
	w.route.clear()
	w.target=Vector2.INF
	trail.clear()
	target_scene=[]
	retries=0
	match step[1]:
		"exit":app.leave_room()
		"down":app.home_floor(1)
		"up":app.home_floor(0)
		"enter":app.use_object(0)
		"class":app.classroom(current.room)
		"end":
			if current.get("bus",false):
				var wait=w.schedule.current[current.who].when-Book.hero.time
				if wait>0:
					Book.advance(wait)
					w.schedule.refresh()
					School.process_time()
					Book.save()
					if Book.hero.school.pending>=0:app.hud()
				return
			var callback=current.then
			_reset()
			if callback.is_valid():callback.call()

func update(advance=true):
	if app.screen!="world" or not is_instance_valid(task) or not task.is_inside_tree():return
	if not is_same(owner,Book.hero) or day!=Book.hero.day:
		cancel()
		owner=Book.hero
		day=owner.day
	var h=Book.hero
	current=manual if manual else _destination()
	if current.who>=0:
		var live=app.planner.person_now(current.who)
		if live.room==-3 or not Book.opened(live.area):
			cancel()
			task.hide()
			return
		current.area=live.area
		current.room=live.room
		current.floor=0 if live.area==23 and live.room==-1 and current.who<85 else 1
		current.bus=live.room==-4 and current.who<85
		if current.bus:
			current.area=w.schedule.current[current.who].next
			current.room=-2
	var step=_step(current)
	if not step:
		cancel()
		task.hide()
		return
	task.visible=not manual.is_empty() or not h.guideHidden
	var top_free=not app.dashboard.lesson.visible and not app.dashboard.reminder.visible
	task.position=Vector2(505,19) if top_free else Vector2(16,96)
	task.custom_minimum_size.x=344 if top_free else 226
	task.size.x=task.custom_minimum_size.x
	var home_button=app.street_life.morning
	if is_instance_valid(home_button) and home_button.is_inside_tree():
		home_button.position.y=156 if not top_free and task.visible else 98
	if is_instance_valid(w.commute.walker):w.commute.walker.hide()
	var next_name=current.label
	if walking:next_name=Book.pick("停下 · ","Stop · ")+next_name
	task.add_theme_font_size_override("font_size",clampi(int((task.custom_minimum_size.x-28)*17/maxf(1.0,task.get_theme_font("font").get_string_size(next_name+"  ›",HORIZONTAL_ALIGNMENT_LEFT,-1,17).x)),13,17))
	task.text=next_name+("" if walking else "  ›")
	task.tooltip_text=next_name
	if w.avenue.crossing or w.busy or w.commute.guided or app.street_life.intent>=0:return
	if not task.visible:
		trail.clear()
		return
	var scene=[Book.area,Book.inside,h.classroom,h.house.floor,step[1],current.area,current.room,current.who]
	var gap=Book.pos.distance_to(step[0])
	if step[1]!="block" and gap<=(90.0 if current.who>=0 and step[1]=="end" else 29.0):
		trail.clear()
		if walking and advance and not app.has_node("DoorTransition"):_next(step)
		return
	if walking:
		if target_scene!=scene or not w.target.is_finite() or (current.who>=0 and step[1]=="end" and w.target.distance_to(step[0])>90):
			if previous.distance_to(Book.pos)<1:retries+=1
			else:retries=0
			if retries>5:
				cancel()
				return
			_plot(step,true)
		else:
			trail=PackedVector2Array([w.target])
			trail.append_array(w.route)
	elif not w.target.is_finite() or target_scene!=scene:
		if target_scene!=scene or previous.distance_to(Book.pos)>14 or trail.is_empty() or current.who>=0:
			_plot(step,false)
	else:
		trail=PackedVector2Array([w.target])
		trail.append_array(w.route)
	previous=Book.pos
	target_scene=scene

func draw():
	if app.screen!="world" or not w.active:return
	if not Book.inside and Book.area in [22,25]:
		var anchor=STORE if Book.area==25 else LANE
		_sign(anchor,Book.area==25)
	if not trail or w.commute.guided or app.street_life.intent>=0:return
	var start=Book.pos
	var advance=27.0+fposmod(w.elapsed*28.0,25.0)
	var span=0.0
	for finish in trail:
		var length=start.distance_to(finish)
		if length>0.1:
			var heading=start.direction_to(finish)
			while advance<length:
				if span+advance>750:return
				var center=(start+heading*advance).round()
				var left=heading.orthogonal()*4.5
				var tip=center+heading*4
				var a=center+left-heading*3
				var b=center-left-heading*3
				for arm in [a,b]:w.draw_line(arm.round(),tip.round(),Color("612239e0"),6)
				for arm in [a,b]:w.draw_line(arm.round(),tip.round(),Color("ffdf79"),3)
				advance+=25
			advance-=length
			span+=length
		start=finish

func _sign(anchor:Vector2,shop:bool):
	var edge=Color("4b2733")
	var face=Color("287567") if shop else Color("a6493e")
	var p=anchor-Vector2(39,122)
	w.draw_rect(Rect2(anchor-Vector2(38,11),Vector2(78,10)),Color("4f293377"))
	for x in [7,61]:
		w.draw_rect(Rect2(p+Vector2(x,38),Vector2(11,78)),edge)
		w.draw_rect(Rect2(p+Vector2(x+2,38),Vector2(6,75)),Color("e1a158"))
	w.draw_rect(Rect2(p,Vector2(79,66)),edge)
	w.draw_rect(Rect2(p+Vector2(3,3),Vector2(73,59)),Color("ffe8b1"))
	w.draw_rect(Rect2(p+Vector2(6,6),Vector2(67,53)),face)
	w.draw_texture(app.ui_icons.texture("bag" if shop else "home",2),p+Vector2(23,16))
