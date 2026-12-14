extends SceneTree

var b
var app
var w
var rumors
var service

func _initialize():
	if "--demo-test" not in OS.get_cmdline_user_args():
		quit(2)
		return
	call_deferred("run")

func _press(label:String) -> bool:
	for button in app.ui.find_children("*","Button",true,false):
		if button.text==label:
			button.pressed.emit()
			return true
	return false

func _prepare():
	b.reset()
	app.School.sync_day()
	b.hero.rumors=service.fresh()
	b.hero.together.album.append([0,2,0,2])
	b.Feelings.change(8,-1,-24,b.Feelings.ARGUE)
	service.sync()

func _data() -> bool:
	b.reset()
	app.School.sync_day()
	b.hero.erase("rumors")
	b.hero.together.album.append([0,0,1,4])
	service.sync()
	var s=b.hero.rumors
	if not service.valid(s) or not s.lead or s.lead[1]!=service.SCHOOL:return false
	if b.Feelings.value(s.lead[0])>=0:return false
	var original=s.duplicate(true)
	service.sync()
	if original!=s:return false
	b.hero.platonic[s.lead[0]]=true
	if rumors._hear(false) or s.log:return false
	for i in 25:b.hero.chapter[i]=2
	b.hero.familiarity.fill(4)
	b.hero.rumors=service.fresh()
	service.sync()
	if b.hero.rumors.lead:return false
	for broken in [null,[],{"day":0},{"day":-2},false]:
		if service.valid(broken):return false
	_prepare()
	s=b.hero.rumors
	if s.lead!=[8,service.BALL,0,2]:return false
	var bad=s.duplicate(true)
	bad.lead[1]=500
	if service.valid(bad):return false
	b.hero.rumors=service.fresh()
	b.hero.together.album.clear()
	b.hero.field.done[2]=0
	service.sync()
	return b.hero.rumors.lead==[8,service.INVITE,0,2]

func _encounter() -> bool:
	_prepare()
	var h=b.hero
	var s=h.rumors
	var who=s.lead[0]
	var found=false
	for minute in [460,478,675,693,723,905,942,977,1022,1070,1114,1156,1190]:
		h.time=minute
		w.schedule.refresh()
		var state=w.schedule.current[who]
		if state.room not in [-1,-2] or state.task in [0,2,12] or w.schedule.depart_in(who)<3:continue
		if state.get("gathering",false) or state.get("daily",false):continue
		b.enter(state.area,state.room==-1,state.pos)
		w.load_area()
		if who in w.life.actors:
			found=true
			break
	if not found:return false
	app.clear("world")
	w.active=true
	w.life.caller=-1
	w.commute.speaker=-1
	b.pos=w.person_pos(who)+Vector2(500,0)
	if rumors.tick():return false
	b.pos=w.person_pos(who)+Vector2(65,0)
	app.screen="dialog"
	if rumors.tick():return false
	app.screen="world"
	w.life.caller=3
	if rumors.tick():return false
	w.life.caller=-1
	s.auto=false
	if rumors.tick():return false
	s.auto=true
	var album=h.together.duplicate(true)
	var time=h.time
	var notes=h.notes.duplicate(true)
	var before=[]
	for i in 85:before.append(b.Feelings.points(i,-1))
	if not rumors.tick(true) or app.screen!="world" or s.log or h.notes!=notes:return false
	for i in 85:
		if before[i]!=b.Feelings.points(i,-1):return false
	rumors.invite()
	if not _press("略过") or app.screen!="world" or s.log or h.notes!=notes:return false
	for i in 85:
		if before[i]!=b.Feelings.points(i,-1):return false
	rumors.invite()
	if not _press("凑近听听") or app.screen!="dialog" or s.log.size()!=1:return false
	var r=s.log[0]
	if not r.caught or not service.valid(s) or r.loss<=0 or r.ear==who:return false
	if b.Feelings.points(r.ear,-1)!=before[r.ear]-r.loss:return false
	if rumors.tick() or s.log.size()!=1:return false
	var face=app.ui.find_child("RumorFace",true,false)
	if not face or face.mood!=3:return false
	await create_timer(.55).timeout
	if face.mood not in [10,6,5]:return false
	if not _press("查原始记录") or not r.checked or not _press("拿记录澄清"):return false
	if b.Feelings.points(r.ear,-1)!=before[r.ear] or r.choice!=service.EXPLAIN:return false
	rumors._respond(r,service.CHALLENGE,app.hud)
	if r.choice!=service.EXPLAIN or h.together!=album or h.time!=time or h.notes!=notes:return false
	var parsed=b.parse_save(b.snapshot())
	if not parsed or parsed.get("rumors")!=s or not service.valid(parsed.rumors):return false
	var invalid=s.duplicate(true)
	invalid.log[0].ear=who
	if service.valid(invalid):return false
	b.restore(parsed)
	service.sync()
	if b.hero.rumors!=s or b.Feelings.points(r.ear,-1)!=before[r.ear]:return false
	s=b.hero.rumors
	r=s.log[0]
	b.rest(1)
	service.sync()
	return r.follow and not s.lead and service.valid(s)

func _phone() -> bool:
	b.locale=1
	for choice in [service.CHALLENGE,service.SILENT]:
		_prepare()
		var s=b.hero.rumors
		rumors.open(app.hud)
		if not _press("Hints · On") or s.auto or s.log:return false
		if not _press("Ask around") or s.log.size()!=1:return false
		var r=s.log[0]
		if r.caught or not _press("Stay quiet" if choice==service.SILENT else "Demand a correction"):return false
		if r.choice!=choice or not service.valid(s):return false
		var after=b.Feelings.points(r.ear,-1)
		b.rest(1)
		service.sync()
		if not r.follow or s.lead or not service.valid(s):return false
		if choice==service.CHALLENGE:
			if b.Feelings.points(r.ear,-1)!=after+r.loss or s.next!=5:return false
		else:
			if b.Feelings.points(r.ear,-1)!=after:return false
			rumors._detail(r,app.hud)
			if not _press("Check records") or not _press("Show evidence"):return false
			if r.choice!=service.EXPLAIN or b.Feelings.points(r.ear,-1)!=after+r.loss:return false
		var state=s.duplicate(true)
		service.sync()
		if state!=s or not service.valid(s):return false
	return true

func _calendar() -> bool:
	_prepare()
	var count=0
	for day in 40:
		if day>0:b.rest(day)
		service.sync()
		var s=b.hero.rumors
		if not service.valid(s):return false
		if s.lead:
			if day<s.next:return false
			var entry=rumors._hear(false)
			if not entry or rumors._hear(false):return false
			count+=1
		if not service.valid(s) or s.log.size()>service.LIMIT:return false
	return count>service.LIMIT and count<=20 and b.hero.rumors.log.size()==service.LIMIT

func run():
	b=root.get_node("Book")
	b.reset()
	b.typeface=load("res://art/NotoSansCJKsc-Medium.otf")
	app=load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	app.set_process(false)
	w=app.world
	w.set_process(false)
	service=load("res://game/rumors.gd")
	rumors=app.rumors
	b.locale=0
	for check in [_data,_encounter,_phone,_calendar]:
		if not await check.call():
			push_error("Rumors failed "+str(check))
			quit(1)
			return
	print("RUMORS PASS")
	root.get_node("Music").silence()
	await create_timer(.24).timeout
	quit()
