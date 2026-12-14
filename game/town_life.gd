extends RefCounted

const Wheels=preload("res://game/town_wheels.gd")
const Shift=preload("res://game/town_shift.gd")

# Persistent data belongs to Book.hero. Panels and unfinished games live only in the UI.
var app
var jobs = preload("res://game/town_jobs.gd").new()
var market = preload("res://game/town_market.gd").new()
var transit = preload("res://game/town_transit.gd").new()

static func fresh() -> Dictionary:
	return {
		"rep":0, "earned":0, "spent":0, "savings":0, "auto_save":false,
		"shifts":[0,0,0,0,0,0], "stars":[0,0,0,0,0,0], "history":[], "booking":[],
		"regulars":Shift.fresh(),
		"career":-1, "lead_days":0,
		"food":[0,0,0,0,0,0], "clothes":[false,false,false,false],
		"wear":-1, "casual":[],
		"licensed":false, "car":false, "driving":false, "test_day":-1, "rides":0
	}

static func _between(value, low:int, high:int) -> bool:
	return value is int and value>=low and value<=high

static func _tuple_valid(value, limits:Array) -> bool:
	if not value is Array or value.size()!=limits.size():return false
	for i in limits.size():
		if not _between(value[i],0,limits[i]):return false
	return true

static func valid(value) -> bool:
	if not value is Dictionary:return false
	var defaults=fresh()
	for key in defaults:
		if key=="regulars" and not value.has(key):continue
		if typeof(value.get(key))!=typeof(defaults[key]):return false
	for key in ["earned","spent","savings","rides"]:
		if not _between(value[key],0,1000000000):return false
	if not _between(value.rep,0,100) or not _between(value.test_day,-1,100000):return false
	if value.driving and not value.car or value.car and not value.licensed:return false
	if not _tuple_valid(value.food,[99,99,99,99,99,99]):return false
	if not _between(value.wear,-1,3) or value.clothes.size()!=4:return false
	for owned in value.clothes:
		if not owned is bool:return false
	if value.wear>=0:
		if not value.clothes[value.wear] or not _tuple_valid(value.casual,[5,3,3]):return false
	elif not value.casual.is_empty():return false
	# Keep all four legacy IDs, including reservations, promotions and old slips.
	var count=value.shifts.size()
	if count not in [4,6] or value.stars.size()!=count:return false
	if not Shift.valid(value.get("regulars",{})):return false
	if count==4 and not value.get("regulars",{}).is_empty():return false
	for i in count:
		if not _between(value.shifts[i],0,100001) or not _between(value.stars[i],0,300003):return false
		if value.stars[i]>value.shifts[i]*3:return false
	if not _between(value.career,-1,count-1) or not _between(value.lead_days,0,100001):return false
	if value.career>=Shift.CAFE and (value.rep<8 or value.stars[value.career]<10):return false
	if value.booking:
		if not _tuple_valid(value.booking,[count-1,100000,1439]):return false
		if value.booking[0]>=Shift.CAFE and value.booking[2] not in Shift.slots(value.booking[0],value.booking[1]):return false
	if value.history.size()>12:return false
	for shift in value.history:
		# Day, start time, job, successful orders, gross pay, reserved slot.
		if not _tuple_valid(shift,[100000,1439,count-1,3,1000,1]):return false
	return true

func setup(owner):
	app=owner
	jobs.setup(owner)
	market.app=owner
	transit.app=owner

# Book.restore replaces hero after setup. Upgrade on first use of the current
# save, never while inspecting a slot in the save-file picker.
func job_state() -> Dictionary:
	var state=app.hero.town
	if state.shifts.size()==4:
		state.shifts.append_array([0,0])
		state.stars.append_array([0,0])
	if not state.has("regulars"):state.regulars=Shift.fresh()
	return state

func prop_actions(stack:Node,area:int,index:int):
	if not Book.inside or area!=Book.area:return
	var job=Shift.at_site(area)
	if job<0 or index!=2 or stack.has_meta("town_shift"):return
	stack.set_meta("town_shift",job)
	var line=app.flow(stack)
	jobs.counter(line,job)
	stack.move_child(line,0)

func activities(stack):
	var area=Book.area
	if area not in jobs.SITES and area not in [17,23,24,26,33]:return
	var row=app.flow(stack)
	if market.STORES.has(area):market.counter(row,area)
	if area==25:app.action(row,app.local("衣帽店","Boutique"),market.dressing_room.bind(app.activities),true)
	for id in jobs.SITES.size():
		if jobs.SITES[id]==area:jobs.counter(row,id)
	if area in [24,25]:transit.counter(row,area)
	if area in [17,23,24]:transit.stop(row)
	if area==31:app.action(row,app.local("小镇招聘栏","Job board"),jobs.board.bind(app.activities))

func bag(stack):
	var row=app.flow(stack)
	app.action(row,app.local("出行","Travel")+" · "+transit.mode_name(),transit.garage)
	app.action(row,app.local("随身餐袋","Snacks")+" × %d"%market.servings(),market.pantry)
	app.action(row,app.local("穿搭","Outfits"),market.dressing_room.bind(app.bag))
	app.action(row,app.local("兼职","Jobs")+" · ★ %d"%app.hero.town.rep,jobs.board.bind(app.bag))
	app.action(row,app.local("储蓄罐","Savings")+" $%d"%app.hero.town.savings,market.savings)
	var note=jobs.booking_note()
	if not note.is_empty():app.text(stack,note,19,app.TEAL,true)

func travel_minutes(origin:int,dest:int) -> int:
	return transit.travel_minutes(origin,dest)

func speed() -> float:
	return transit.speed()

# Optional first line in World.draw_player(): if get_parent().town.draw_ride(self):return
func draw_ride(world) -> bool:
	return Wheels.draw_ride(world,transit.mode())

# Called after applying the transaction. A pending school encounter replaces the menu.
func finish(minutes:float) -> bool:
	Book.advance(minutes)
	app.School.process_time()
	if not Book.save():
		app.info(app.local("存档失败","Save failed"),app.local("进度仍在本次游戏中。请检查存储空间再保存。","Progress is in memory. Check available storage and save again."),app.hud)
		return false
	if app.hero.school.pending>=0 or app.hero.time>=1439:
		app.hud()
		return false
	return true

func pay(cost:int) -> bool:
	if cost<0 or app.hero.money<cost:return false
	app.hero.money-=cost
	app.hero.town.spent+=cost
	return true

func card(parent, tint=Color("ffe3a8")) -> VBoxContainer:
	var piece=PanelContainer.new()
	piece.add_theme_stylebox_override("panel",app.skin(tint))
	parent.add_child(piece)
	return app.column(piece)

func row(parent, gap:int=16) -> HBoxContainer:
	var line=HBoxContainer.new()
	line.add_theme_constant_override("separation",gap)
	parent.add_child(line)
	return line

func site(parent, area:int):
	var tile=Book.atlas(load("res://art/atlas.png"),area%7,floori(area/7.0),7,5,3)
	app.photo(parent,tile,Vector2(134,88)).mouse_filter=Control.MOUSE_FILTER_IGNORE

# Keyboard shortcuts mirror the large touch targets inside the mini-games.
func hotkey(button:Button,key:int) -> Button:
	var press=InputEventKey.new()
	press.keycode=key
	button.shortcut=Shortcut.new()
	button.shortcut.events=[press]
	button.custom_minimum_size.y=57
	return button
