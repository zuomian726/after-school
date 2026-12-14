extends RefCounted

# This map reads the same schedule snapshot as the world. It never rolls
# another activity, or changes game time until the player chooses to travel.
const School=preload("res://game/school.gd")
const COUNT=88
const PAGE=5
const WIDTH=649
const INK=Color("462534")
const JADE=Color("11655f")
const WINE=Color("8e2b41")
var app
var body
var board
var left
var right
var field
var results
var snapshot=[]
var matches=[]
var page=0
var area=-1
var group=0
var selected=-1
var query=""
var expanded=false

class Districts extends Control:
	const Artwork=preload("res://game/scenery_map.gd")
	var picture:Texture2D
	var destination=-1
	var population=[]
	var avatar:Texture2D
	func setup(select:Callable):
		custom_minimum_size=Vector2(649,287)
		texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
		picture=load(Artwork.ATLAS_PATH)
		for i in 35:
			var hit=Artwork._hit(i)
			var button=Button.new()
			button.name="District%d"%i
			button.focus_mode=Control.FOCUS_NONE
			button.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
			button.tooltip_text=Book.place(i)
			button.accessibility_name=Book.place(i)
			button.position=hit.position*custom_minimum_size/Artwork.MAP
			button.size=hit.size*custom_minimum_size/Artwork.MAP
			for state in ["normal","pressed","hover","focus"]:
				button.add_theme_stylebox_override(state,StyleBoxEmpty.new())
			button.pressed.connect(select.bind(i))
			add_child(button)
	func _draw():
		draw_texture_rect(picture,Rect2(Vector2.ZERO,size),false)
		var font=get_theme_default_font()
		for i in 35:
			var hit=Artwork._hit(i)
			var zone=Rect2(hit.position*size/Artwork.MAP,hit.size*size/Artwork.MAP)
			if not Book.opened(i):draw_rect(zone,Color("2717325c"))
			var p=zone.get_center().round()
			if destination==i:continue
			if i>=population.size() or not population[i]:continue
			var count=str(population[i])
			draw_circle(p,13,Color("3f2430"))
			draw_circle(p,11,Color("ffe7a6") if i==Book.area else Color("fff9e8"))
			draw_string(font,p+Vector2(-13,6),count,HORIZONTAL_ALIGNMENT_CENTER,26,15,Color("442437"))
		if destination>=0:
			var hit=Artwork._hit(destination)
			var center=(hit.get_center()*size/Artwork.MAP).round()
			var rect=Rect2((hit.position*size/Artwork.MAP).round(),(hit.size*size/Artwork.MAP).round())
			draw_rect(rect.grow(-2),Color("ffe380"),false,3)
			var frame=Rect2(center-Vector2(23,23),Vector2(46,46))
			draw_rect(frame.grow(3),Color("452534"))
			draw_rect(frame,Color("ffc95a"))
			if avatar:draw_texture_rect(avatar,frame.grow(-2),false)
		draw_rect(Rect2(Vector2.ZERO,size),Color("462534"),false,2)

func setup(owner):
	app=owner
	Relay.planned.connect(_plan_returned,CONNECT_DEFERRED)

func _plan_returned(_text:String):
	if not is_instance_valid(body) or not body.is_inside_tree():return
	_read()
	_filter()
	if expanded:
		if selected>=0:_timeline()
		else:_browse()

func _h(parent:Node,gap:int=10):
	var row=HBoxContainer.new()
	parent.add_child(row)
	row.add_theme_constant_override("separation",gap)
	return row

func _v(parent:Node,gap:int=8):
	var v=VBoxContainer.new()
	parent.add_child(v)
	v.add_theme_constant_override("separation",gap)
	return v

func _wipe(parent:Node):
	for child in parent.get_children():
		parent.remove_child(child)
		child.queue_free()

func _button(parent:Node,label:String,action:Callable,primary=false):
	var b=app.action(parent,label,action,primary)
	b.add_theme_font_size_override("font_size",18)
	b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	return b

func _tag(parent:Node,label:String,pt:int,ink:Color):
	var t=app.text(parent,label,pt,ink)
	t.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	t.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	return t

func _portrait(i:int):
	return app.hearts_view._portrait(i,true,Book.Feelings.value(i))

func _read():
	app.world.schedule.refresh()
	snapshot.clear()
	for i in COUNT:
		var now=app.planner.person_now(i)
		now.title=Book.Feelings.label(i)
		now.where=_where(i,now)
		var names=Book.db.people[i].slice(0,2) if i<25 else [now.title] if i<85 else Book.Feelings.KIN[i-85]
		now.search=(" ".join(names)+" "+now.where+" "+Book.place(now.area)+" "+now.activity).to_lower()
		snapshot.append(now)

func _where(i:int,now:Dictionary) -> String:
	if i<85 and now.room==-3:return Book.Visits.address(i)
	var place=Book.place(now.area)
	if now.room==-4:return place+Book.pick("  ·  在车上","  ·  On board")
	if now.room==-3:return place
	if now.room>=0:return place+"  ·  "+School.CLASSES[now.room]+Book.pick(" 班"," class")
	if i>=85:return Book.pick("家里  ·  楼下客厅","Home  ·  Living room")
	if now.area==17:return place+Book.pick("  ·  走廊","  ·  Hallway") if now.room==-1 else place+Book.pick("  ·  校园","  ·  Grounds")
	return place+Book.pick("  ·  室内","  ·  Indoors") if now.room==-1 else place+Book.pick("  ·  户外","  ·  Outside")

func open():
	area=-1
	query=""
	page=0
	group=0
	selected=-1
	expanded=false
	app.planner.update()
	_read()
	body=app.panel(Book.pick("地图找人","Find people")+"    ·    "+Book.clock(Book.hero.time),_back,1220,682)
	body.name="PeopleMap"
	var split=_h(body,21)
	var pane=_v(split,10)
	pane.custom_minimum_size.x=WIDTH
	board=Districts.new()
	board.name="Neighborhood"
	pane.add_child(board)
	board.setup(_district)
	left=_v(pane,9)
	right=_v(split,10)
	right.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	_browse()

func _back():
	if expanded:_browse()
	else:app.town_map()

func _browse():
	expanded=false
	app.back_action=app.town_map
	_wipe(right)
	var top=_h(right,8)
	field=LineEdit.new()
	field.name="FindName"
	field.clear_button_enabled=true
	field.max_length=40
	field.text=query
	field.placeholder_text=Book.pick("搜名字、地点或活动","Search name, place or activity")
	field.custom_minimum_size.y=50
	field.add_theme_font_size_override("font_size",19)
	field.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	top.add_child(field)
	field.text_changed.connect(_search)
	field.text_submitted.connect(_submit_search)
	_button(top,Book.pick("重置","Reset"),_reset).size_flags_horizontal=Control.SIZE_SHRINK_END
	var filters=_h(right,6)
	for id in 4:
		var b=_button(filters,Book.word([["全部","All"],["学生","Students"],["镇民","Locals"],["家人","Family"]][id]),_category.bind(id),group==id)
		b.name="Group%d"%id
	results=_v(right,8)
	_filter()

func _reset():
	group=0
	page=0
	area=-1
	query=""
	_browse()

func _search(line:String):
	query=line
	page=0
	area=-1
	_filter()

func _submit_search(_line:String):
	if matches:_select(matches[0])

func _district(id:int):
	Music.fx()
	area=-1 if id==area else id
	group=0
	page=0
	query=""
	_browse()

func _category(id:int):
	group=id
	area=-1
	page=0
	_browse()

func _filter():
	matches.clear()
	var counts=[]
	counts.resize(35)
	counts.fill(0)
	var key=query.to_lower().strip_edges()
	for i in COUNT:
		if group==1 and (i>=85 or not School.is_student(i)):continue
		if group==2 and (i>=85 or School.is_student(i)):continue
		if group==3 and i<85:continue
		var now=snapshot[i]
		if key and not now.search.contains(key):continue
		counts[now.area]+=1
		if area<0 or area==now.area:matches.append(i)
	board.population=counts
	if selected not in matches:selected=matches.front() if matches else -1
	if selected>=0:page=matches.find(selected)/PAGE
	if not expanded:_rows()
	_detail()

func _rows():
	_wipe(results)
	var pages=maxi(1,ceili(matches.size()/float(PAGE)))
	page=clampi(page,0,pages-1)
	var title=Book.place(area) if area>=0 else Book.pick("全镇","Town")
	_tag(results,title+Book.pick("  ·  %d 人","  ·  %d people")%matches.size(),17,JADE)
	for n in range(page*PAGE,mini(matches.size(),(page+1)*PAGE)):
		var i=matches[n]
		var now=snapshot[i]
		var b=_button(results,"",_select.bind(i))
		b.name="Person%d"%i
		b.accessibility_name=now.title+"  "+now.where+"  "+now.activity
		b.custom_minimum_size.y=67
		var row=_h(b,10)
		row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		row.offset_left=11
		row.offset_right=-13
		row.offset_bottom=-3
		row.mouse_filter=Control.MOUSE_FILTER_IGNORE
		var picture=app.photo(row,_portrait(i),Vector2(51,51))
		picture.mouse_filter=Control.MOUSE_FILTER_IGNORE
		var name_tag=app.text(row,now.title,20,INK)
		name_tag.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
		var place=_tag(row,now.where,17,JADE)
		place.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
		place.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
		if selected==i:b.add_theme_stylebox_override("normal",app.skin(Color("ffe09c"),WINE))
	if matches.is_empty():
		app.text(results,Book.pick("没有匹配的人","No matches"),21,INK)
		return
	if pages==1:return
	var nav=_h(results)
	var prev=_button(nav,Book.pick("上一页","Prev"),_turn.bind(-1))
	prev.disabled=page==0
	var count=app.text(nav,"%d / %d"%[page+1,pages],19,INK)
	count.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	_button(nav,Book.pick("下一页","Next"),_turn.bind(1)).disabled=page+1>=pages

func _turn(dir:int):
	page+=dir
	_select(matches[page*PAGE])

func _select(i:int):
	selected=i
	if not expanded:_rows()
	_detail()

func _detail():
	_wipe(left)
	board.destination=snapshot[selected].area if selected>=0 else area
	board.avatar=_portrait(selected) if selected>=0 else null
	board.queue_redraw()
	if selected<0:
		app.text(left,Book.pick("点地图看附近的人，或换个名字试试。","Tap a district or try a different name."),19,JADE,true)
		return
	var now=snapshot[selected]
	var row=_h(left,14)
	app.photo(row,_portrait(selected),Vector2(106,106))
	var info=_v(row,2)
	info.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	_tag(info,now.title,25,WINE)
	_tag(info,now.where,19,JADE)
	app.text(info,now.activity,19,INK,true)
	var nav=_h(left,12)
	_button(nav,Book.pick("返回名单","People") if expanded else Book.pick("全天行程","Full day"),_browse if expanded else _timeline).name="Timeline"
	if selected>=85 and now.room!=-3:
		_button(nav,Book.pick("回家","Go home"),_go.bind(selected),true).name="GoFind"
	elif now.room==-3:
		if selected<85:_button(nav,Book.pick("发消息","Message"),app.chat.bind(selected,"",-1,true),true)
		else:_button(nav,Book.pick("家庭日历","Family calendar"),app.kinship.open)
	else:
		var label=Book.pick("去找","Find ")+now.title
		if now.room==-4:label=Book.pick("等下车","Meet on arrival")
		elif not Book.opened(now.area):label=Book.pick("查看开放条件","Unlock details")
		_button(nav,label,_go.bind(selected),true).name="GoFind"
	var next=_next(selected)
	if next and not expanded:app.text(left,Book.pick("接下来  ","Next  ")+Book.clock(next[0])+"  ·  "+Book.place(next[1]),17,JADE,true)

func _next(i:int) -> Array:
	for step in app.planner.person_day(i):
		if step[0]>Book.hero.time:return step
	return []

func _go(i:int):
	app.locate(i)

func _timeline():
	if selected<0:return
	expanded=true
	app.back_action=_browse
	_wipe(right)
	var entries=app.planner.person_day(selected)
	_tag(right,snapshot[selected].title+Book.pick("的今天","’s day"),23,WINE)
	var scroll=ScrollContainer.new()
	scroll.name="TimelineScroll"
	scroll.custom_minimum_size.y=493
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	right.add_child(scroll)
	var rows=_v(scroll,7)
	rows.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	for n in entries.size():
		var e=entries[n]
		var active=e[0]<=Book.hero.time and (n+1==entries.size() or entries[n+1][0]>Book.hero.time)
		var box=PanelContainer.new()
		var style=app.skin(Color("ffe2a5") if active else Color("fff8e7"),WINE if active else Color("d4b589"))
		style.shadow_size=0
		style.shadow_offset=Vector2.ZERO
		style.set_border_width_all(2)
		box.add_theme_stylebox_override("panel",style)
		rows.add_child(box)
		var content=_v(box,1)
		var text=Book.clock(e[0])+"   "+Book.place(e[1])
		_tag(content,text,19,WINE if active else JADE)
		app.text(content,snapshot[selected].activity if active else e[2],17,INK,true)
		if active:
			box.name="Now"
			_center.call_deferred(scroll,box)
	_detail()

func _center(scroll,card):
	if not is_instance_valid(scroll) or not scroll.is_inside_tree():return
	await app.get_tree().process_frame
	if is_instance_valid(scroll) and scroll.is_inside_tree() and is_instance_valid(card):
		scroll.scroll_vertical=maxi(0,roundi(card.position.y-160))
