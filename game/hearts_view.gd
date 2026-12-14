extends RefCounted

const Meter=preload("res://game/heart_meter.gd")
const PLAYER=-1
const LAST=87
const PAGE_SIZE=12
const TABS=[["全部","All"],["伙伴","Peers"],["镇民","Locals"],["家人","Family"]]
const SORTS=[["名单顺序","Roster"],["好感从高到低","Highest first"],["好感从低到高","Lowest first"]]
const BLUE=Color("345689")
const MUTED=Color("76554c")
const HONEY=Color("ffdc91")
const SHEET=Color("fff9e6")

var app
var source:int
var target:int
var group:int
var order:int
var page:int
var visible_ids:Array[int]=[]
var icons:Dictionary={}
var body:VBoxContainer
var details:HBoxContainer
var search:LineEdit
var tabs:Array[Button]=[]
var tiles:Array[Button]=[]
var me:Button
var sort_key:Button
var swap_key:Button
var roster_title:Label
var no_results:Label
var previous:Button
var following:Button
var counter:Label

func setup(owner):
	app=owner
	for mood in [-1,0,1]:icons[mood]=Meter.icon(mood)

func _name(who:int) -> String:
	var title:String=Book.Feelings.label(who)
	if who==PLAYER:return Book.pick("我","Me")+" · "+title
	return title

func _signed(value:int) -> String:
	return "%+d"%value if value!=0 else "0"

func _partner_line(who:int) -> String:
	# Only the player and the 25 classmates participate in the dating system.
	# A partner ID of -1 means the player, not an empty slot.
	if who>=25 or Book.hero.friendOnly:return ""
	var other:int=Book.Feelings.partner(who)
	if other== -2:return Book.pick("暂无交往对象","Single")
	return Book.pick("交往对象   ","Dating   ")+_name(other)

func _fit(label:Label,width:float,pt:int):
	var font:=label.get_theme_font("font")
	while pt>15 and font.get_string_size(label.text,HORIZONTAL_ALIGNMENT_LEFT,-1,pt).x>width:
		pt-=1
	label.add_theme_font_size_override("font_size",pt)
	label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal=Control.SIZE_EXPAND_FILL

func _ink(value:int) -> Color:
	return app.RED if value>0 else BLUE if value<0 else MUTED

func _category(who:int) -> int:
	if who==PLAYER:return 0
	return 1 if who<25 else 2 if who<85 else 3

func _heading(a:int,b:int) -> String:
	return _name(a)+"  →  "+_name(b)

func _focus(b:Button):
	b.focus_mode=Control.FOCUS_ALL
	var frame:=StyleBoxFlat.new()
	frame.draw_center=false
	frame.set_corner_radius_all(8)
	frame.set_border_width_all(3)
	frame.border_color=Color("167d81")
	frame.set_expand_margin_all(2)
	b.add_theme_stylebox_override("focus",frame)

# The caller keeps its original navigation and determines what Back restores.
func link(parent:Node,who:int,back:Callable) -> Button:
	var b:Button=app.action(parent,Book.pick("心意","Hearts"),open.bind(who,back))
	b.name="HeartLink%d"%who
	b.custom_minimum_size=Vector2(0,44)
	b.add_theme_font_size_override("font_size",17)
	b.add_theme_constant_override("h_separation",6)
	_focus(b)
	if who<PLAYER or who>LAST:
		b.disabled=true
		return b
	var value:int=Book.Feelings.value(who,PLAYER) if who!=PLAYER else 0
	b.icon=icons[signi(value)]
	b.tooltip_text=Book.pick("查看心意","View feelings")
	if who!=PLAYER:b.tooltip_text+="   ·   "+_heading(who,PLAYER)+"   "+_signed(value)+"   "+Book.Feelings.status(who,PLAYER)
	b.accessibility_name=b.tooltip_text
	return b

func _row(parent:Node,gap:int=10) -> HBoxContainer:
	var row:=HBoxContainer.new()
	row.add_theme_constant_override("separation",gap)
	parent.add_child(row)
	return row

func _button(parent:Node,id:String,title:String,callback:Callable,hotkey:int=0) -> Button:
	var b:Button=app.action(parent,title,callback)
	b.name=id
	b.add_theme_font_size_override("font_size",18)
	b.custom_minimum_size.y=51
	_focus(b)
	if hotkey:
		var event:=InputEventKey.new()
		event.keycode=hotkey
		b.shortcut=Shortcut.new()
		b.shortcut.events=[event]
		b.tooltip_text=title+"   ·   "+OS.get_keycode_string(hotkey)
	return b

func _frame(tint:Color,edge:Color,pad:int) -> StyleBoxFlat:
	var style:StyleBoxFlat=app.skin(tint,edge)
	style.set_content_margin_all(pad)
	style.set_border_width_all(2)
	style.shadow_color=Color("61344236")
	style.shadow_offset=Vector2(0,3)
	return style

func _portrait(who:int,small:bool=false,value:int=0) -> Texture2D:
	if who==PLAYER:
		# Match the player's actual dyed hair, hat and glasses on the student card.
		var avatar:AtlasTexture=app.world.hero_texture(0,0)
		var head:=AtlasTexture.new()
		head.atlas=avatar.atlas
		head.region=Rect2(avatar.region.position+Vector2(36,1),Vector2(108,108))
		head.filter_clip=true
		return head
	if who>=85:return app.staff_portrait(12+who-85)
	if small and who<25:
		return Book.atlas(load("res://art/portraits.png"),who%5,floori(who/5.0),5,5,2)
	return app.Face.portrait(who,1 if value>0 else 6 if value<0 else 0)

func _live() -> bool:
	return is_instance_valid(body) and body.is_inside_tree()

func open(who:int,back:Callable):
	if who<PLAYER or who>LAST:return
	source=who
	target=PLAYER if who!=PLAYER else 0
	group=0
	order=0
	page=0
	body=app.panel(Book.pick("角色心意","Feelings"),back if back.is_valid() else Callable(app,"hud"),1232,688)
	body.name="HeartsView"
	body.add_theme_constant_override("separation",10)
	details=_row(body,16)
	details.name="Directions"
	_toolbar()
	_roster()
	_navigation()
	_show_pair()
	_filter(true)
	if not DisplayServer.is_touchscreen_available():_focus_target()

func _toolbar():
	var row:=_row(body,9)
	swap_key=_button(row,"Swap",Book.pick("交换视角","Swap sides"),_swap,KEY_F2)
	swap_key.icon=app.ui_icons.texture("people",1)
	swap_key.add_theme_constant_override("h_separation",8)
	me=_button(row,"Player",Book.pick("看我","Me"),_player)
	tabs.clear()
	for i in TABS.size():
		var tab:=_button(row,"Group%d"%i,Book.word(TABS[i]),_group.bind(i))
		tab.custom_minimum_size.x=81
		tabs.append(tab)
	sort_key=_button(row,"Sort",Book.word(SORTS[0]),_sort)
	sort_key.custom_minimum_size.x=168
	search=LineEdit.new()
	search.name="FindPerson"
	search.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	search.custom_minimum_size=Vector2(200,51)
	search.placeholder_text=Book.pick("查找姓名","Find by name")
	search.accessibility_name=search.placeholder_text
	search.add_theme_font_size_override("font_size",18)
	search.add_theme_stylebox_override("focus",_frame(SHEET,app.TEAL,12))
	search.clear_button_enabled=true
	search.max_length=30
	row.add_child(search)
	search.text_changed.connect(_changed)
	search.text_submitted.connect(_submit)

func _roster():
	var header:=_row(body)
	roster_title=app.text(header,"",19,app.TEAL)
	roster_title.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	roster_title.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	var legend=[[-1,Book.pick("−10 最讨厌","−10 Dislikes most")],[-1,Book.pick("−5 敌人","−5 Enemies")],[0,Book.pick("0 中立","0 Neutral")]]
	if not Book.hero.friendOnly:legend.append([1,Book.pick("同学互达 +8 可交往","Peers can date at mutual +8")])
	legend.append([1,Book.pick("+10 满级","+10 Maximum")])
	for pair in legend:
		var icon:=TextureRect.new()
		icon.texture=icons[pair[0]]
		icon.stretch_mode=TextureRect.STRETCH_KEEP_CENTERED
		icon.mouse_filter=Control.MOUSE_FILTER_IGNORE
		header.add_child(icon)
		app.text(header,pair[1],16,_ink(pair[0]))
	var grid:=GridContainer.new()
	grid.name="Roster"
	grid.columns=4
	grid.add_theme_constant_override("h_separation",12)
	grid.add_theme_constant_override("v_separation",10)
	grid.custom_minimum_size.y=206
	body.add_child(grid)
	tiles.clear()
	for slot in PAGE_SIZE:
		var b:=_button(grid,"Person%d"%slot,"",_pick.bind(slot))
		b.custom_minimum_size=Vector2(249,62)
		b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		b.alignment=HORIZONTAL_ALIGNMENT_LEFT
		b.icon_alignment=HORIZONTAL_ALIGNMENT_LEFT
		b.expand_icon=true
		b.clip_text=true
		b.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
		b.add_theme_constant_override("icon_max_width",43)
		b.add_theme_constant_override("h_separation",12)
		b.draw.connect(_badge.bind(b))
		tiles.append(b)
	no_results=app.text(grid,Book.pick("没有找到，试试其他名字。","No match. Try another name."),18,MUTED,true)
	no_results.custom_minimum_size=Vector2(260,62)
	no_results.hide()

func _navigation():
	var row:=_row(body,16)
	var hint:Label=app.text(row,Book.pick("点选头像查看双方心意。方向键选择，回车确认。","Pick a person to compare. Use arrow keys and Enter."),17,MUTED)
	hint.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	hint.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	previous=_button(row,"Previous",Book.pick("上一页","Previous"),_turn.bind(-1),KEY_PAGEUP)
	counter=app.text(row,"",20,app.INK)
	counter.custom_minimum_size.x=95
	counter.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	counter.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	following=_button(row,"Next",Book.pick("下一页","Next"),_turn.bind(1),KEY_PAGEDOWN)
	for b in [previous,following]:b.custom_minimum_size.x=138

func _card(a:int,b:int,tag:String):
	var value:int=Book.Feelings.value(a,b)
	var reason:String=Book.Feelings.reason(a,b)
	var card:=PanelContainer.new()
	card.name=tag
	card.custom_minimum_size=Vector2(0,194)
	card.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var edge:Color=app.RED if tag=="Outgoing" else app.TEAL
	card.add_theme_stylebox_override("panel",_frame(SHEET,edge,12))
	details.add_child(card)
	var row:=_row(card,15)
	var portrait:=PanelContainer.new()
	portrait.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	portrait.add_theme_stylebox_override("panel",_frame(Color("ffe5bf") if tag=="Outgoing" else Color("d9ede0"),edge,4))
	row.add_child(portrait)
	var picture:TextureRect=app.photo(portrait,_portrait(a,false,value),Vector2(115,120))
	picture.mouse_filter=Control.MOUSE_FILTER_IGNORE
	picture.accessibility_name=_name(a)
	var side:VBoxContainer=app.column(row)
	side.add_theme_constant_override("separation",3)
	side.alignment=BoxContainer.ALIGNMENT_CENTER
	var line:=_row(side,6)
	var direction:Label=app.text(line,_heading(a,b),22,app.INK)
	direction.name="Direction"
	_fit(direction,342,22)
	direction.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	var amount:Label=app.text(line,_signed(value),25,_ink(value))
	amount.name="Score"
	amount.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	var meter:=Meter.new()
	meter.name="Hearts"
	side.add_child(meter)
	meter.setup(value,icons)
	var attributes:=_row(side,10)
	var status:Label=app.text(attributes,Book.Feelings.status(a,b),19,_ink(value))
	status.name="Status"
	var partner:Label=app.text(attributes,_partner_line(a),17,app.TEAL)
	partner.name="Partner"
	partner.visible=not partner.text.is_empty()
	partner.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
	_fit(partner,306,17)
	var explanation:Label=app.text(side,reason,18,app.INK,true)
	explanation.name="Reason"
	card.accessibility_name=_heading(a,b)+"   "+amount.text+"   "+status.text+"   "+partner.text+"   "+reason
	card.set_meta("from_id",a)
	card.set_meta("to_id",b)

func _show_pair():
	for child in details.get_children():
		details.remove_child(child)
		child.queue_free()
	_card(source,target,"Outgoing")
	_card(target,source,"Incoming")
	swap_key.accessibility_name=Book.pick("交换视角，查看","Swap sides to see ")+_heading(target,source)
	me.disabled=source==PLAYER or target==PLAYER

func _badge(b:Button):
	if not b.has_meta("value"):return
	var score:int=b.get_meta("value")
	var y:=roundf(b.size.y*.5)
	b.draw_texture(icons[signi(score)],Vector2(b.size.x-80,y-22))
	b.draw_string(b.get_theme_font("font"),Vector2(b.size.x-54,y-4),_signed(score),HORIZONTAL_ALIGNMENT_RIGHT,41,19,_ink(score))
	b.draw_string(b.get_theme_font("font"),Vector2(b.size.x-88,y+19),b.get_meta("status"),HORIZONTAL_ALIGNMENT_CENTER,82,15,_ink(score))

func _tile_style(b:Button,selected:bool):
	for state in ["normal","hover","pressed"]:
		var fill:Color=HONEY if selected else SHEET
		if state=="hover":fill=Color("ffe6af")
		if state=="pressed":fill=Color("f7c37e")
		var style:=_frame(fill,app.RED if selected else Color("b88563"),7)
		style.content_margin_left=10
		style.content_margin_right=86
		b.add_theme_stylebox_override(state,style)
	b.queue_redraw()

func _filter(reveal:bool=false):
	visible_ids.clear()
	var query:=search.text.strip_edges().to_lower()
	var scores:Dictionary={}
	for i in range(PLAYER,LAST+1):
		if i==source or (group>0 and _category(i)!=group):continue
		if query and not _name(i).to_lower().contains(query):continue
		visible_ids.append(i)
		if order:scores[i]=Book.Feelings.value(source,i)
	if order:
		visible_ids.sort_custom(func(a,b):
			if scores[a]==scores[b]:return a<b
			return scores[a]>scores[b] if order==1 else scores[a]<scores[b])
	page=0
	if reveal and visible_ids.has(target):page=floori(visible_ids.find(target)/float(PAGE_SIZE))
	_draw_page()

func _draw_page():
	var count:=visible_ids.size()
	var pages:=ceili(count/float(PAGE_SIZE))
	roster_title.text=Book.pick("%s 对大家的好感度   ·   %d 人","How %s feels about others   ·   %d people")%[_name(source),count]
	roster_title.tooltip_text=roster_title.text
	counter.text="%d / %d"%[page+1 if pages else 0,pages]
	previous.disabled=page==0
	following.disabled=page+1>=pages
	sort_key.text=Book.word(SORTS[order])
	sort_key.accessibility_name=Book.pick("排序方式，","Sorted by ")+sort_key.text
	no_results.visible=count==0
	for i in tabs.size():
		var btn:=tabs[i]
		var active:=i==group
		btn.add_theme_stylebox_override("normal",_frame(app.TEAL if active else app.PAPER,app.INK,10))
		btn.add_theme_stylebox_override("hover",_frame(app.TEAL if active else HONEY,app.INK,10))
		for key in ["font_color","font_hover_color"]:
			btn.add_theme_color_override(key,app.PAPER if active else app.INK)
	for i in PAGE_SIZE:
		var tile:=tiles[i]
		var at:=page*PAGE_SIZE+i
		tile.visible=at<count
		if not tile.visible:
			tile.icon=null
			continue
		var id:=visible_ids[at]
		var score:int=Book.Feelings.value(source,id)
		tile.set_meta("person",id)
		tile.set_meta("value",score)
		tile.text=_name(id)
		tile.icon=_portrait(id,true)
		var status:String=Book.Feelings.status(source,id)
		tile.set_meta("status",status)
		tile.tooltip_text=_heading(source,id)+"   "+_signed(score)+"   "+status
		tile.accessibility_name=tile.tooltip_text
		_tile_style(tile,id==target)

func _focus_target():
	var slot:=visible_ids.find(target)-page*PAGE_SIZE
	if slot>=0 and slot<PAGE_SIZE:tiles[slot].grab_focus()
	elif visible_ids:tiles[0].grab_focus()

func _pick(slot:int):
	var at:=page*PAGE_SIZE+slot
	if not _live() or at<0 or at>=visible_ids.size():return
	target=visible_ids[at]
	_show_pair()
	for tile in tiles:
		if tile.visible:_tile_style(tile,tile.get_meta("person")==target)

func _swap():
	if not _live():return
	var old:=source
	source=target
	target=old
	group=0
	search.clear()
	_show_pair()
	_filter(true)

func _player():
	if not _live() or source==PLAYER:return
	target=PLAYER
	group=0
	search.clear()
	_show_pair()
	_filter(true)

func _group(index:int):
	if not _live():return
	group=index
	search.clear()
	_filter()

func _sort():
	if not _live():return
	order=(order+1)%SORTS.size()
	_filter()

func _changed(_query:String):
	if _live():_filter()

func _submit(_query:String):
	if not _live() or visible_ids.is_empty():return
	_pick(0)
	tiles[0].grab_focus()

func _turn(delta:int):
	if not _live():return
	var to:=page+delta
	if to<0 or to*PAGE_SIZE>=visible_ids.size():return
	page=to
	_draw_page()
	tiles[0].grab_focus()
