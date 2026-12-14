extends RefCounted

const School=preload("res://game/school.gd")
const Home=preload("res://game/home.gd")
const SKIES=["sun","cloud","rain","rain","cloud","snow"]
const COCOA=Color("482839")
const INK=Color("382237")
const PAPER=Color("fff1ce")
const HONEY=Color("ffcb73")
const JADE=Color("23655d")
const CARMINE=Color("982840")
const SAND=Color("f0c584")
var icons
var app
var run_toggle:Button
var stamp:Label
var time:Label
var heart:Control
var stamina:Control
var smile:Control
var money:Label
var alert:Label
var signal_badge:PanelContainer
var reminder:Button
var lesson:Button
var lesson_stage=-1
var prev=-1
var page=0
var mode=0
var contacts:VBoxContainer
var hero:Dictionary:
	get:return Book.hero

func setup(owner):
	app=owner
	icons=app.ui_icons

func _icon(parent,key:String,pos:Vector2,scale:int=2):
	var dim=14*scale
	var tile=app.photo(parent,icons.texture(key,scale),Vector2(dim,dim))
	tile.position=pos
	tile.mouse_filter=Control.MOUSE_FILTER_IGNORE
	return tile

func _label(parent,content:String,pos:Vector2,pt:int,color:Color=INK):
	var tag=app.text(parent,content,pt,color)
	tag.position=pos
	return tag

func _style(color:Color,border:Color=INK,pad:int=8,radius:int=7):
	var skin=app.skin(color,border)
	skin.set_content_margin_all(pad)
	skin.set_corner_radius_all(radius)
	skin.shadow_size=0
	skin.shadow_offset.y=3
	skin.border_width_bottom=5
	return skin

func _button(parent,words:String,callback:Callable,primary=false):
	var btn=app.action(parent,words,callback,primary)
	btn.add_theme_font_size_override("font_size",18)
	btn.add_theme_stylebox_override("normal",_style(CARMINE if primary else PAPER))
	btn.add_theme_stylebox_override("hover",_style(Color("bc4652") if primary else HONEY))
	btn.add_theme_stylebox_override("pressed",_style(Color("eeb36a")))
	return btn

func _gauge(button,left:int,key:String,color:Color) -> Control:
	_icon(button,key,Vector2(left,40))
	var trough=app.rect(button,Vector2(left+33,46),Vector2(55,16),COCOA)
	var bar=app.rect(trough,Vector2(2,2),Vector2(51,12),color)
	var shine=app.rect(bar,Vector2.ZERO,Vector2(0,3),color.lightened(.35))
	shine.set_anchor(SIDE_RIGHT,1.0)
	for i in range(1,5):app.rect(trough,Vector2(1+10*i,2),Vector2(1,12),Color("48283988"))
	return bar

func toggle_run():
	app.world.run_lock=not app.world.run_lock
	Book.option("run_lock",app.world.run_lock)
	_run_text()

func _run_text():
	if not is_instance_valid(run_toggle):return
	run_toggle.text=Book.pick("跑步","Run") if app.world.run_lock else Book.pick("走路","Walk")
	run_toggle.tooltip_text=Book.pick("切换走路和跑步","Toggle running") if app.touch_mode() else Book.pick("R 切换走跑，按住 Shift 也能跑。","R to toggle, or hold Shift to run.")
	run_toggle.modulate=Color("ffdf85") if app.world.run_lock else Color.WHITE

func hud():
	app.world.run_lock=Book.settings.get_value("options","run_lock",false)==true
	run_toggle=_button(app.ui,"",toggle_run)
	run_toggle.name="RunToggle"
	run_toggle.position=Vector2(419,17)
	run_toggle.custom_minimum_size=Vector2(74,56)
	_run_text()
	prev=-1
	var info=_button(app.ui,"",app.activities)
	app.hud_clock=info
	# Keep the entire strip above the north arrow and the moving door signs.
	info.position=Vector2(16,7)
	info.size=Vector2(394,76)
	info.tooltip_text=Book.pick("查看地点活动","Local activities")
	_icon(info,SKIES[Book.today.weather],Vector2(9,6))
	stamp=_label(info,"",Vector2(43,7),18)
	stamp.size=Vector2(264,26)
	stamp.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	time=_label(info,"",Vector2(311,3),25,CARMINE)
	app.rect(info,Vector2(9,36),Vector2(376,2),SAND)
	heart=_gauge(info,9,"heart",Color("e75057"))
	heart.name="HP"
	stamina=_gauge(info,100,"energy",Color("eeae37"))
	smile=_gauge(info,192,"smile",Color("63b29a"))
	_icon(info,"coin",Vector2(284,40))
	money=_label(info,"",Vector2(314,41),18)
	var controls=[
		["map","地图","Map",app.town_map,"M"],["bag","背包","Bag",app.bag,"Tab"],
		["phone","手机","Phone",app.phone,"P"],["book","课表","Class",app.classes,""],
		["calendar","今天","Today",app.agenda,""],["people","结伴","Join",app.together.hub,"J"],["gear","设置","Settings",app.options,"Esc"]]
	for i in controls.size():
		var item=controls[i]
		var btn=_button(app.ui,"",item[3])
		btn.position=Vector2(862+i*58,17)
		btn.custom_minimum_size=Vector2(54,56)
		btn.icon=icons.texture(item[0])
		btn.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER
		btn.accessibility_name=item[1+Book.locale]
		btn.tooltip_text=btn.accessibility_name+(" · "+item[4] if item[4] and not app.touch_mode() else "")
		if i==5:btn.name="Together"
		if i==2:
			app.phone_button=btn
			signal_badge=PanelContainer.new()
			signal_badge.add_theme_stylebox_override("panel",_style(CARMINE,INK,4,9))
			signal_badge.position=Vector2(26,-12)
			signal_badge.custom_minimum_size=Vector2(30,29)
			signal_badge.mouse_filter=Control.MOUSE_FILTER_IGNORE
			btn.add_child(signal_badge)
			alert=app.text(signal_badge,"",15,PAPER)
			alert.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	reminder=_button(app.ui,"",_upcoming,true)
	reminder.add_theme_font_size_override("font_size",16)
	reminder.custom_minimum_size=Vector2(344,48)
	reminder.clip_text=true
	reminder.hide()
	lesson=_button(app.ui,"",app.classes)
	lesson.name="ClassNotice"
	lesson.icon=icons.texture("bell")
	lesson.add_theme_constant_override("h_separation",10)
	lesson.position=Vector2(505,19)
	lesson.custom_minimum_size=Vector2(344,52)
	lesson_stage=-1
	lesson.hide()

func _lesson_notice():
	var period=School.next_period()
	lesson.visible=period>=0
	if period<0:return
	var subject=School.subject(hero.day,School.group(-1),period)
	var course=Book.word(School.COURSES[subject])
	var remaining=School.STARTS[period]-int(hero.time)
	var stage=2 if remaining<=0 else 1 if remaining<=10 else 0
	var start=Book.clock(School.STARTS[period])
	var end=Book.clock(School.ENDS[period])
	if stage!=lesson_stage:
		lesson_stage=stage
		var tint=[PAPER,HONEY,CARMINE][stage]
		lesson.add_theme_stylebox_override("normal",_style(tint,INK,6))
		lesson.add_theme_stylebox_override("hover",_style(Color("b74052") if stage==2 else Color("ffdd97"),INK,6))
		lesson.add_theme_stylebox_override("pressed",_style(SAND,INK,6))
		for key in ["font_color","font_hover_color"]:
			lesson.add_theme_color_override(key,PAPER if stage==2 else INK)
		lesson.tooltip_text="%s – %s   %s · %s"%[start,end,Book.word(School.ROOMS[subject]),School.COURSES[subject][2]]
	var status=Book.pick("还有 %d 分钟","in %d min")%remaining if remaining>0 else Book.pick("正在上课","now")
	lesson.text="%s  %s  ·  %s   ›"%[start,course,status]
	# Day + period survives a HUD rebuild, a room change and a save/load.
	var bell_id=int(hero.day)*School.STARTS.size()+period
	if remaining>0 and remaining<=5 and hero.agenda.last_bell!=bell_id:
		hero.agenda.last_bell=bell_id
		Music.chime(2)
		lesson.pivot_offset=lesson.custom_minimum_size*.5
		var pop=lesson.create_tween()
		pop.tween_property(lesson,"scale",Vector2(1.04,1.04),.14)
		pop.tween_property(lesson,"scale",Vector2.ONE,.26)

func _upcoming():
	if hero.circle.meeting:
		var index=hero.circle.meeting[0]
		if Book.Bonds.waiting_for(index):app.locate(index)
		else:app.outing(index)

func _place_reminder():
	if not reminder.visible:return
	# Share the bell slot after school. From 14:50 to 15:00 keep both
	# actions available, leaving room for a street entrance as it scrolls.
	reminder.position=lesson.position
	if not lesson.visible:return
	reminder.position=Vector2(920,83)
	for sign in app.world.passages.signs:
		if is_instance_valid(sign.button) and sign.button.visible and sign.button.get_rect().grow(6).intersects(reminder.get_rect()):
			reminder.position.y=sign.button.get_rect().end.y+27

func update():
	var missed=hero.calls.size()-int(hero.calls.has(str(app.world.life.caller)))
	if app.letters.has_new():missed+=1
	signal_badge.visible=missed>0
	alert.text=str(missed)
	heart.size.x=roundi(hero.dispute.hp*.51)
	heart.color=Color("c12a40") if hero.dispute.hp<=30 else Color("e75057")
	stamina.size.x=roundi(hero.energy*.51)
	smile.size.x=roundi(hero.mood*.51)
	app.hud_clock.tooltip_text=Book.pick("血量 %d  ·  体力 %d  ·  心情 %d","HP %d  ·  Energy %d  ·  Mood %d")%[hero.dispute.hp,hero.energy,hero.mood]
	money.text="$"+str(int(hero.money))
	if hero.money>99999:money.add_theme_font_size_override("font_size",15)
	if prev==int(hero.time):
		if lesson.visible and reminder.visible and not Book.inside:_place_reminder()
		return
	prev=int(hero.time)
	_lesson_notice()
	var place=Home.scene_name() if Home.at_home() else Book.place(Book.area)
	if hero.classroom>=0:place=Book.pick("教室 ","Class ")+School.CLASSES[hero.classroom]
	stamp.text="%s  ·  %d/%d  %s"%[place,Book.today.month,Book.today.num,School.weekday(hero.day)]
	stamp.add_theme_font_size_override("font_size",clampi(int(264.0*18.0/maxf(1.0,stamp.get_theme_font("font").get_string_size(stamp.text,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x)),13,18))
	time.text=Book.clock(hero.time)
	app.hud_clock.tooltip_text="%s · %s · %s"%[Book.word(Book.db.grades[Book.today.grade]),Book.word(Book.db.seasons[Book.today.season]),Book.word(Book.db.skies[Book.today.weather])]+Book.pick(" · 体力 %d   心情 %d  ·  地点活动"," · Energy %d   Mood %d  ·  Activities")%[hero.energy,hero.mood]
	var slot=hero.circle.meeting
	reminder.visible=slot.size()==3 and slot[1]==hero.day and hero.time>=890
	if reminder.visible:
		reminder.text=("15:30  " if hero.time<930 else "✦  ")+Book.person(slot[0])+" · "+Book.place(slot[2])
		reminder.tooltip_text=reminder.text
		_place_reminder()

func _plate(parent,w:int,h:int,tint:Color,border:Color,pad:int=6) -> PanelContainer:
	var panel=PanelContainer.new()
	panel.custom_minimum_size=Vector2(w,h)
	var box=_style(tint,border,pad)
	box.set_border_width_all(2)
	box.shadow_color=Color.TRANSPARENT
	panel.add_theme_stylebox_override("panel",box)
	parent.add_child(panel)
	return panel

func open():
	app.clear("menu",app.hud)
	app.rect(app.ui,Vector2.ZERO,Vector2(1280,720),Color("25172990"))
	var panel=app.box_at(Vector2(46,27),Vector2(1188,666))
	app.panel_root=panel
	panel.add_theme_stylebox_override("panel",_style(PAPER,INK,17,17))
	panel.create_tween().tween_property(panel,"position:y",23,.16).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	var spread=HBoxContainer.new()
	spread.add_theme_constant_override("separation",19)
	panel.add_child(spread)
	var left=_plate(spread,445,0,Color("5b3044"),INK,12)
	var rail=app.column(left)
	rail.add_theme_constant_override("separation",8)
	var title=HBoxContainer.new()
	rail.add_child(title)
	var heading=app.text(title,Book.pick("枫木校园","Maplewood"),27,PAPER)
	heading.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	app.text(title,School.weekday(hero.day)+"  "+Book.clock(hero.time),19,HONEY)
	var grid=GridContainer.new()
	grid.columns=3
	grid.add_theme_constant_override("h_separation",8)
	grid.add_theme_constant_override("v_separation",6)
	rail.add_child(grid)
	var choices=[
		["letter","留言","Inbox",app.missed_calls],["people","校园圈","Campus",app.network.open],["tasks","任务","Tasks",app.network.tasks],
		["home","家人","Family",app.kinship.open],["flag","放学邀约","Invites",app.after_school],["calendar","日历","Calendar",app.calendar],
		["map","地图","Map",app.town_map],["photo","相册","Photos",app.album],["search","线索本","Clues",app.hints],
		["star","四年成长册","Milestones",app.years.open],["book","纪念册","Yearbook",app.yearbook],["flower","小镇见闻","Town diary",app.places.journal],
		["star","成长目标","Goals",app.goals.open.bind(app.phone)],["letter","匿名评语","Letters",app.letters.open.bind(app.phone)],["people","校园传闻","Rumors",app.rumors.open.bind(app.phone)],
		["heart","镇上的小事","Requests",app.town_requests],["bag","入学引导","Guide",app.guide],["save","存档","Save",app.saves]]
	for item in choices:
		var unread=(item[1]=="留言" and hero.calls.size()>0) or (item[1]=="匿名评语" and app.letters.has_new())
		var btn=_button(grid,item[1+Book.locale]+((" "+str(hero.calls.size()) if item[1]=="留言" else " !") if unread else ""),item[3],unread)
		btn.icon=icons.texture(item[0],2)
		btn.vertical_icon_alignment=VERTICAL_ALIGNMENT_TOP
		btn.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER
		btn.custom_minimum_size=Vector2(132,79)
		btn.add_theme_constant_override("v_separation",1)
		for state in ["normal","pressed","hover"]:
			var style=btn.get_theme_stylebox(state)
			style.content_margin_top=4
			style.content_margin_bottom=5
		btn.add_theme_font_size_override("font_size",18)
	contacts=app.column(spread)
	contacts.add_theme_constant_override("separation",9)
	_build()

func _list() -> Array:
	var result=[]
	for i in 25:
		match mode:
			1:
				if not hero.met[i]:continue
			2:
				if not hero.calls.has(str(i)) and not Book.Bonds.meeting_today(i) and not Book.Bonds.walking(i):continue
			3:
				if hero.club<0 or i not in Book.db.teams[hero.club].players:continue
		result.append(i)
	return result

func _turn(next:int,group:int):
	page=next
	mode=group
	_build()

func _build():
	for child in contacts.get_children():
		contacts.remove_child(child)
		child.queue_free()
	var list=_list()
	var total=maxi(1,ceili(list.size()/5.0))
	page=clampi(page,0,total-1)
	var top=HBoxContainer.new()
	top.add_theme_constant_override("separation",10)
	contacts.add_child(top)
	var heading=app.text(top,Book.pick("通讯录","Contacts")+"   %d / 25"%hero.met.count(true),25,CARMINE)
	heading.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	_button(top,Book.pick("大家","Plans"),app.planner.open)
	app.hearts_view.link(top,-1,app.phone)
	_button(top,Book.pick("兼职","Jobs"),app.town.jobs.board.bind(app.phone),true)
	_button(top,Book.pick("穿搭","Outfits"),app.town.market.dressing_room.bind(app.phone))
	_button(top,Book.pick("返回","Back"),app.hud)
	var chips=HBoxContainer.new()
	chips.add_theme_constant_override("separation",8)
	contacts.add_child(chips)
	for i in 4:
		var label=Book.pick(["全校","已认识","今日联系","队友"][i],["All","Met","Today","Team"][i])
		var chip=_button(chips,label,_turn.bind(0,i),mode==i)
		chip.custom_minimum_size=Vector2(95 if i!=2 else 120,43)
	var fill=Control.new()
	fill.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	chips.add_child(fill)
	_button(chips,"‹",_turn.bind((page+total-1)%total,mode)).custom_minimum_size=Vector2(45,43)
	app.text(chips," %d / %d "%[page+1,total],17,JADE)
	_button(chips,"›",_turn.bind((page+1)%total,mode)).custom_minimum_size=Vector2(45,43)
	app.world.schedule.refresh()
	for offset in range(page*5,mini(list.size(),page*5+5)):_contact(list[offset])
	if list.is_empty():
		var content=Book.pick(["","和同学聊过天，就能在这里找到他们。","这里显示今天找过你的人和今天的约定。","加入社团后可以看到队友。"][mode],["","Talk to a classmate to add them here.","Calls and meetups for today appear here.","Join a club to see your teammates."][mode])
		app.text(contacts,content,20,JADE,true)
		if mode==2 and hero.calls.size()>0:_button(contacts,Book.pick("全部留言","Open inbox"),app.missed_calls,true)

func _contact(i:int):
	var now=app.world.schedule.current[i]
	var important=hero.calls.has(str(i))
	var box=_plate(contacts,0,91,Color("ffe1a0") if important else Color("fff8e6"),SAND,8)
	var line=HBoxContainer.new()
	line.add_theme_constant_override("separation",12)
	box.add_child(line)
	var image=app.photo(line,app.Face.portrait(i,1 if hero.met[i] else 0),Vector2(72,72))
	image.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var body=app.column(line)
	body.add_theme_constant_override("separation",3)
	body.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	var who=Book.person(i)+"   ♥ "+str(Book.Feelings.value(i))
	if important:who+="   ·   "+Book.pick("有留言","New")
	elif Book.Bonds.meeting_today(i):who+="   ·   "+Book.pick("今天见","Meet today")
	var name_tag=app.text(body,who,21,CARMINE)
	name_tag.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	var place=Book.place(now.area)
	if now.room>=0:place+=" "+School.CLASSES[now.room]
	var detail=Book.word(Book.db.tasks[now.task])+"  ·  "+place if now.task else Book.pick("休息中，发消息吧","Resting, leave a message")
	var status=app.text(body,detail,17,JADE)
	status.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	var opts=HBoxContainer.new()
	opts.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	opts.add_theme_constant_override("separation",8)
	line.add_child(opts)
	_button(opts,Book.pick("消息","Text"),app.answer_invite.bind(i,true) if important else app.chat.bind(i,"",-1,true),important)
	_button(opts,Book.pick("行程","Day"),itinerary.bind(i))
	_button(opts,Book.pick("去找","Find"),app.locate.bind(i)).disabled=now.task==0

func itinerary(i:int):
	var body=app.panel(Book.person(i)+"   ·   "+Book.dateline(),app.phone,962,642)
	var links=app.flow(body)
	_button(links,Book.pick("发消息","Message"),app.chat.bind(i,"",-1,true),true)
	if i<25:_button(links,Book.pick("同学档案","Profile"),app.network.profile.bind(i))
	_button(links,Book.pick("去找对方","Find"),app.locate.bind(i))
	if i<25 and hero.chapter[i]==2:_button(links,Book.pick("故事地点","Story site"),app.change_area.bind(int(Book.db.stories[i][0])))
	var address=app.flow(body)
	app.text(address,app.visits.address(i),19,JADE)
	_button(address,Book.pick("去家门口","Visit home"),app.visits.door.bind(i))
	app.plan_summary(body)
	var schedule=app.world.schedule
	schedule.refresh()
	var steps=schedule.itinerary(i)
	for n in steps.size():
		var entry=steps[n]
		var current=entry[0]<=hero.time and (n+1==steps.size() or steps[n+1][0]>hero.time)
		var line=HBoxContainer.new()
		line.add_theme_constant_override("separation",15)
		body.add_child(line)
		var ink=CARMINE if current else INK
		app.text(line,("◆  " if current else "     ")+Book.clock(entry[0]),20,ink).custom_minimum_size.x=104
		app.text(line,Book.place(entry[1]),20,JADE).custom_minimum_size.x=212
		app.text(line,entry[2] if entry[2] is String else Book.word(Book.db.tasks[entry[2]]),20,ink,true)
