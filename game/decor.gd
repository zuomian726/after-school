extends RefCounted

const Art=preload("res://game/decor_pixels.gd")
const CAPACITY=[8,16,28]
# Fifth door in the school hall, between the metal rails and above the kick plate.
const DOOR=Rect2(280,139,52,232)
const MARK=Vector2(DOOR.position.x+DOOR.size.x*.5,108)
const SWITCH=Vector2(673,322)
const ANCHORS=[Vector2(365,322),Vector2(616,322),Vector2(215,607),Vector2(948,456),Vector2(1130,449),Vector2(557,587),Vector2(497,56)]
const SLOTS=[["窗下左侧","Window left"],["窗下右侧","Window right"],["床尾","Bedside"],["书桌前","Desk side"],["衣柜前","Closet side"],["地毯","Rug"],["窗灯","Window lights"]]
var app
var studio=preload("res://game/decor_room.gd").new()
var cabinet=preload("res://game/decor_locker.gd").new()
var post=preload("res://game/decor_post.gd").new()
var state:Dictionary:
	get:return app.hero.interiors

# Item numbers, shelf indices and letter indices are persistent IDs.
static func fresh() -> Dictionary:
	return {
		"owned":[0,1], "plan":[1,-1,0,-1,-1,-1,-1],
		"dyes":[1,0,2,3,0,1,2,3,0,2,3,1,2], "presets":[[],[]], "lighting":1,
		"photo":[], "used":[-1,-1,-1,-1,-1,-1,-1,-1],
		"fed":0, "pages":0, "sky":[-1,-1,-1,-1],
		"door":0, "stickers":[0,-1], "level":0,
		"stock":[0,0,0,0,0,0,0,0,0,0,0,0,0], "sealed":[], "opened":[],
		"mail":[[-1,-1,-1,-1],[-1,-1,-1,-1],[-1,-1,-1,-1],[-1,-1,-1,-1],
			[-1,-1,-1,-1],[-1,-1,-1,-1],[-1,-1,-1,-1],[-1,-1,-1,-1],[-1,-1,-1,-1]]
	}

static func fits(item:int,slot:int) -> bool:
	return slot>=0 and slot<7 and (item==-1 or (item>=0 and item<8 and slot<5) or (item in [8,9] and slot==5) or (item in [10,11,12] and slot==6))

static func _int_ok(v,low:int,high:int) -> bool:
	return v is int and v>=low and v<=high

static func _list_ok(list,n:int,low:int,high:int) -> bool:
	if not list is Array or list.size()!=n:return false
	for v in list:
		if not _int_ok(v,low,high):return false
	return true

static func _plan_ok(plan,owned:Array) -> bool:
	if not _list_ok(plan,7,-1,12):return false
	for slot in 7:
		var item=plan[slot]
		if not fits(item,slot):return false
		if item!=-1 and (item not in owned or plan.count(item)!=1):return false
	return true

static func _capsule_ok(c) -> bool:
	# Item, sealed date, unlock date, study, wins, personal note.
	return c is Array and c.size()==6 and _int_ok(c[0],0,12) and _int_ok(c[1],0,99999) and _int_ok(c[2],c[1]+1,100000) and _int_ok(c[3],0,1000000000) and _int_ok(c[4],0,1000000000) and c[5] is String and c[5].length()<=96

static func valid(value) -> bool:
	if not value is Dictionary:return false
	var defaults=fresh()
	for key in defaults:
		if typeof(value.get(key))!=typeof(defaults[key]):return false
	var owned=value.owned
	if owned.size()>13 or 0 not in owned or 1 not in owned:return false
	for id in owned:
		if not _int_ok(id,0,12) or owned.count(id)>1:return false
	if not _plan_ok(value.plan,owned) or not _list_ok(value.dyes,13,0,3):return false
	if not _int_ok(value.lighting,0,2) or value.presets.size()!=2:return false
	for p in value.presets:
		if not p is Array:return false
		if p.is_empty():continue
		if p.size()!=3 or not _plan_ok(p[0],owned) or not _list_ok(p[1],13,0,3) or not _int_ok(p[2],0,2):return false
	var f=value.photo
	if not f.is_empty():
		if f.size()!=6 or not _int_ok(f[0],0,34) or not _int_ok(f[1],0,100000) or not _int_ok(f[2],0,1440) or not _int_ok(f[3],-1,24) or not f[4] is bool or not _int_ok(f[5],0,4294967295):return false
	if not _list_ok(value.used,8,-1,100000) or not _list_ok(value.sky,4,-1,100000):return false
	if not _int_ok(value.fed,0,100001) or not _int_ok(value.pages,0,100001):return false
	if not _int_ok(value.door,0,3) or not _list_ok(value.stickers,2,-1,7):return false
	if value.stickers[0]>=0 and value.stickers[0]==value.stickers[1]:return false
	if not _int_ok(value.level,0,2) or not _list_ok(value.stock,13,0,28):return false
	if value.sealed.size()>3 or value.opened.size()>12:return false
	var total=value.sealed.size()
	for n in value.stock:total+=n
	if total>CAPACITY[value.level]:return false
	for c in value.sealed+value.opened:
		if not _capsule_ok(c):return false
	if value.mail.size()!=9:return false
	for m in value.mail:
		# Opened, reply option, posted, follow-up read.
		if not _list_ok(m,4,-1,100000) or m[1]>1:return false
		if (m[1]==-1)!=(m[2]==-1):return false
		if m[2]!=-1 and (m[0]<0 or m[2]<m[0]):return false
		if m[3]!=-1 and (m[2]<0 or m[3]<m[2]+2):return false
	return true

func setup(owner):
	app=owner
	studio.app=owner
	cabinet.app=owner
	post.app=owner

func bedroom() -> bool:
	return Book.area==23 and Book.inside and app.hero.house.floor==0

func hall() -> bool:
	return Book.area==17 and Book.inside and app.hero.classroom<0

func by_locker() -> bool:
	return hall() and Book.pos.distance_to(app.world.restrict(DOOR.get_center()))<105

func open_locker():
	if app.hero.guide==0:app.use_object(0)
	else:locker()

func accessible() -> bool:
	return hall() or (bedroom() and Book.today.grade==4)

func room():
	if bedroom():studio.home()

func locker():
	if not accessible():return
	# Also support opening the door directly, before the old prop panel was visited.
	if hall() and app.hero.guide==0:
		app.hero.guide=1
		app.world.life.seen.erase(app.world.life.hour_key(0))
		app.hero.calls.erase("0")
	# Clear the old flag in the same save that credits the cookie.
	var previous=app.hero.get("locker",0)
	if previous in [1,true] and cabinet.used()<CAPACITY[state.level]:
		state.stock[0]+=1
		app.hero.locker=0
	if finish(0):cabinet.home()

func draw(world):
	if not Book.inside:return
	if bedroom():
		studio.paint(world,state.plan,state.dyes,state.lighting,world.elapsed)
	elif hall():
		Art.hall_locker(world,DOOR,state.door,state.stickers,post.unread()>0,world.elapsed)

func tap(world,point:Vector2) -> bool:
	if not Book.inside or not world.active:return false
	if not bedroom():return false
	# Leave pets, friends, home clues and the walkable middle of the rug alone.
	if point.distance_to(world.companion.point-Vector2(0,38))<46:return false
	for who in world.neighbors:
		var foot=world.person_pos(who)
		var height=world.actor_height(foot)
		if Rect2(foot-Vector2(height*.31,height),Vector2(height*.62,height+7)).has_point(point):return false
	if state.plan[6]>=0 and Rect2(SWITCH-Vector2(24,17),Vector2(48,47)).has_point(point):
		studio.use_slot(6)
		return true
	for i in 7:
		if state.plan[i]<0:continue
		var p=ANCHORS[i]
		var rect=Rect2(p-Vector2(52,78),Vector2(104,82))
		if i==5:rect=Rect2(p+Vector2(117,-25),Vector2(57,56))
		elif i==6:rect=Rect2(p-Vector2(99,14),Vector2(198,42))
		if rect.has_point(point):
			studio.use_slot(i)
			return true
	return false

func finish(minutes:int) -> bool:
	if minutes>0:
		Book.advance(minutes)
		app.School.process_time()
	app.world.queue_redraw()
	if not Book.save():
		app.info(app.local("保存失败","Save failed"),app.local("改动还在内存中，请先检查磁盘空间并手动存档。","Changes are in memory. Check free space and make a manual save."),app.hud)
		return false
	if minutes>0 and (app.hero.school.pending>=0 or app.hero.time>=1439):
		app.hud()
		return false
	return true

func date(day:int) -> String:
	var d=Book.calendar(day)
	return "%d/%02d/%02d"%[d.year,d.month,d.num]

func row(parent,gap:int=16) -> HBoxContainer:
	var strip=HBoxContainer.new()
	strip.add_theme_constant_override("separation",gap)
	parent.add_child(strip)
	return strip

func card(parent,color=Color("ffe4ac")) -> VBoxContainer:
	var frame=PanelContainer.new()
	frame.add_theme_stylebox_override("panel",app.skin(color))
	parent.add_child(frame)
	return app.column(frame)

func canvas(parent,span:Vector2,paint:Callable) -> Control:
	var tile=Control.new()
	tile.custom_minimum_size=span
	tile.mouse_filter=Control.MOUSE_FILTER_IGNORE
	tile.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	parent.add_child(tile)
	tile.draw.connect(paint.bind(tile))
	return tile
