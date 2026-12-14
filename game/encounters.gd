extends RefCounted

# IDs follow the printed order. Append only, because saves store row numbers.
const VOLUMES=[
	preload("res://game/moments_a.gd"),
	preload("res://game/moments_b.gd"),
	preload("res://game/moments_c.gd"),
	preload("res://game/moments_d.gd"),
	preload("res://game/moments_e.gd"),
	preload("res://game/moments_f.gd"),
	preload("res://game/moments_home.gd"),
]
const TOTAL=500
const SITE_START=380
const FAMILY_START=485
const GATES=["any","am","pm","late","off","classday","wet","friend","cold"]
const School=preload("res://game/school.gd")
var app
var rows=[]
var by_owner={}
var token:Button
var offer=-1
var owner:Dictionary
var start=Vector2.ZERO
var origin=[]
var expires=0.0
var stable=0
var last_scene=[]

static func fresh() -> Dictionary:
	var rng=RandomNumberGenerator.new()
	rng.randomize()
	return {"seed":rng.randi_range(1,2147483646),"last":-8,"seen":[]}

static func valid(data,day) -> bool:
	if not data is Dictionary or not day is int:return false
	if not data.get("seed") is int or data.seed<1 or data.seed>2147483646:return false
	if not data.get("last") is int or data.last< -8 or data.last>day:return false
	if not data.get("seen") is Array or data.seen.size()>TOTAL:return false
	var used={}
	var previous=-1
	for entry in data.seen:
		if not entry is Array or entry.size()!=3:return false
		for n in entry:
			if not n is int:return false
		if entry[0]<0 or entry[0]>=TOTAL or used.has(entry[0]):return false
		if entry[1]<=previous or entry[1]>data.last or entry[2] not in range(35):return false
		used[entry[0]]=true
		previous=entry[1]
	return true

func setup(host):
	app=host
	for volume in VOLUMES:
		for entry in volume.ROWS:
			var id=rows.size()
			var key=entry[0]+(100 if is_site(id) else 0)
			if key not in by_owner:by_owner[key]=[]
			by_owner[key].append(id)
			rows.append(entry)

static func is_site(id:int) -> bool:
	return id>=SITE_START and id<FAMILY_START

func fits(row:Array) -> bool:
	var h=Book.hero
	match row[1]:
		"am":return h.time<660
		"pm":return h.time>=840
		"late":return h.time>=1080
		"wet":return Book.today.weather in [2,3,5]
		"off":return not Book.today.school
		"classday":return Book.today.school
		"cold":return Book.Feelings.value(row[0])<=0
		"friend":return Book.Feelings.value(row[0])>=2
	return row[1]=="any"

func _near(i:int) -> bool:
	var w=app.world
	if i>=100:return not Book.inside and i==100+Book.area
	if not w.life.actors.has(i) or w.person_pos(i).distance_to(Book.pos)>215:return false
	if i>=85:return i-85 in w.relatives()
	if i not in w.neighbors or w.schedule.depart_in(i)<4:return false
	var state=w.schedule.current[i]
	return state.task not in [0,1,2,9,12] and not state.get("gathering",false) and not Book.Bonds.waiting_for(i)

func enabled() -> bool:
	return Book.settings.get_value("options","moment_hints",true)

func toggle():
	Book.option("moment_hints",not enabled())
	_clear()
	app.options()

func _quiet() -> bool:
	if not enabled():return false
	var w=app.world
	var h=Book.hero
	if app.screen!="world" or not app.playing or not w.active or w.busy or w.avenue.crossing:return false
	if w.life.caller>=0 or w.commute.speaker>=0 or w.commute.guided or app.street_life.intent>=0:return false
	if app.has_node("DoorTransition") or h.school.pending>=0 or h.classroom>=0:return false
	if h.time>=1350 or h.day==0 or app.town.transit.at_stop():return false
	if Book.today.school:
		if School.period_at(h.time)>=0:return false
		for bell in School.STARTS:
			if h.time<bell and h.time>=bell-8:return false
	return true

func _roll() -> int:
	var h=Book.hero
	var d=h.encounters
	# A single save-specific draw for each day. Opening menus or walking
	# back and forth won't increase the chance of having an event that day.
	var roll=hash([d.seed,h.day,31])%100
	if h.day-d.last<2 or roll>=58:return -1
	var window=hash([d.seed,h.day,72])%4
	var first=[421,667,905,1050][window] if Book.today.school else [445,551,765,950][window]
	if h.time<first:return -1
	var ids=[]
	for i in app.world.life.actors:
		if _near(i):ids.append(i)
	if not Book.inside:ids.append(100+Book.area)
	if not ids:return -1
	ids.sort()
	var used={}
	for item in d.seen:used[item[0]]=true
	var best=-1
	var highest=-1
	for i in ids:
		for id in by_owner.get(i,[]):
			if used.has(id) or not fits(rows[id]):continue
			var rank=hash([d.seed,h.day,id,Book.area])%10000
			if rank>highest:
				best=id
				highest=rank
	return best

func _valid() -> bool:
	var w=app.world
	if offer<0 or not is_same(owner,Book.hero) or not _quiet():return false
	if origin!=[owner.day,Book.area,Book.inside] or Book.pos.distance_to(start)>230 or w.life.clock>expires:return false
	if offer==TOTAL:return app.rumors.tick(true)
	var row=rows[offer]
	return fits(row) and _near(row[0]+(100 if is_site(offer) else 0))

func tick():
	if offer>=0:
		if not is_instance_valid(token) or not token.is_inside_tree() or not _valid():_clear()
		return
	var scene=[Book.hero.day,Book.area,Book.inside]
	if scene!=last_scene or not _quiet():
		last_scene=scene
		stable=0
		return
	if Book.hero.day-Book.hero.encounters.last<2:return
	stable+=1
	if stable<15:return
	stable=9
	var id=TOTAL if app.rumors.tick(true) else _roll()
	if id<0:return
	offer=id
	owner=Book.hero
	origin=scene
	start=Book.pos
	expires=app.world.life.clock+13.0
	owner.encounters.last=owner.day
	token=app.action(app.ui,Book.pick("听听","Listen") if id==TOTAL else Book.pick("看看","Look"),peek)
	token.name="PassingMoment"
	token.icon=app.ui_icons.texture("star",2)
	token.tooltip_text=Book.pick("可略过","Optional")
	token.position=Vector2(1130,145)
	token.add_theme_font_size_override("font_size",18)

func _clear():
	offer=-1
	stable=0
	if is_instance_valid(token):
		token.hide()
		token.queue_free()
	token=null

func peek():
	if not _valid():
		_clear()
		return
	var id=offer
	_clear()
	if id==TOTAL:
		app.rumors.invite()
		return
	_card(id,false)

func _card(id:int,result:bool):
	var row=rows[id]
	var who=row[0]
	var title=Book.place(who) if is_site(id) else Book.Feelings.label(who)
	var box=app.panel(title,app.hud,790,293,true)
	box.name="SmallMoment"
	var line=app.town.row(box,20)
	if not is_site(id):app.photo(line,app.hearts_view._portrait(who,true,Book.Feelings.value(who)),Vector2(131,131))
	else:app.photo(line,app.ui_icons.texture("star",4),Vector2(76,76))
	var column=app.column(line)
	app.text(column,row[(6 if result else 2)+Book.locale],22,app.INK,true)
	var nav=app.town.row(column,10)
	if result:
		app.action(nav,Book.pick("继续","Continue"),app.hud,true)
	else:
		app.action(nav,row[4+Book.locale],_choose.bind(id,box,owner),true).name="JoinMoment"
		app.action(nav,Book.pick("略过","Pass"),app.hud).name="PassMoment"

func _choose(id:int,card,state:Dictionary):
	if not is_instance_valid(card) or not card.is_inside_tree() or not is_same(state,Book.hero):return
	var d=state.encounters
	if state.day!=d.last:return
	for item in d.seen:
		if item[0]==id or item[1]==state.day:return
	var row=rows[id]
	var who=row[0]
	d.seen.append([id,state.day,Book.area])
	match row[8]:
		1:state.mood=mini(100,state.mood+2)
		2:Book.Feelings.change(who,-1,3,Book.Feelings.ACTIVITY)
		3:Book.Feelings.change(who,-1,-2,Book.Feelings.ARGUE)
		4:state.energy=mini(100,state.energy+3)
		5:state.mood=maxi(0,state.mood-1)
	if not is_site(id):
		Book.remember(who,row[2+Book.locale]+" "+row[6+Book.locale])
		app.world.life.react(who,10 if row[8] in [3,5] else 1)
	Book.save()
	_card(id,true)

func journal():
	var box=app.panel(Book.pick("小镇片段","Glimpses"),app.agenda,884,589)
	var seen=Book.hero.encounters.seen
	for i in range(seen.size()-1,maxi(-1,seen.size()-21),-1):
		var event=seen[i]
		var date=Book.calendar(event[1])
		var row=rows[event[0]]
		var name=Book.place(event[2]) if is_site(event[0]) else Book.Feelings.label(row[0])
		app.text(box,"%d/%d    "%[date.month,date.num]+name,21,app.RED)
		app.text(box,row[2+Book.locale]+"  "+row[6+Book.locale],19,app.INK,true)
