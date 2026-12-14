extends RefCounted

const NAVY=Color("191633")
const GOLD=Color("ffcf46")
const MILK=Color("fff6dc")
const CYAN=Color("49dce5")
const CORAL=Color("ff8266")
const PALETTE=[GOLD,CORAL,CYAN,Color("8ade9b"),Color("f9a9cb"),Color("cbb1ff")]
# Nine pixels across, one row per integer. Book, spark, star, pencil, paper,
# cup, heart, speech, house, clock, shirt, ball, flag, map, compass, gem,
# fish, paw, case, music and hammer. Each seal has its own ribbon & pips.
const MOTIFS=[
	[0,198,313,273,273,273,313,198,0],
	[16,16,84,56,511,56,84,16,16],
	[16,56,56,511,254,124,108,238,130],
	[6,15,30,60,120,240,224,192,256],
	[252,262,258,506,258,378,258,378,510],
	[124,511,365,365,254,56,16,56,124],
	[0,198,495,511,511,254,124,56,16],
	[0,254,257,257,341,257,254,96,64],
	[16,56,124,254,511,238,238,238,238],
	[124,146,273,273,281,261,257,130,124],
	[198,495,511,511,124,124,124,124,124],
	[124,146,313,341,511,341,313,146,124],
	[510,341,426,341,510,256,256,256,256],
	[67,181,301,357,301,291,301,362,132],
	[124,130,263,269,313,353,449,130,124],
	[0,254,170,341,511,254,108,56,16],
	[0,16,316,510,507,510,316,16,0],
	[68,238,238,257,313,381,124,254,238],
	[56,68,511,257,511,273,257,257,511],
	[63,63,33,33,33,39,231,231,192],
	[48,120,252,222,143,39,115,224,192]
]

class Meter extends Control:
	var ratio:float
	var tint:Color
	var track:Color
	func _draw():
		draw_rect(Rect2(Vector2.ZERO,size),track)
		draw_rect(Rect2(0,0,roundf(size.x*ratio),size.y),tint)
		for i in range(1,10):
			draw_rect(Rect2(roundf(i*size.x/10),0,2,size.y),track)

var _icons={}
var app
var holder:VBoxContainer
var groups:Array
var badges:Array
var counts:Array

func _icon(kind:int,group:int,earned:bool,tier:int=0) -> ImageTexture:
	var key=Vector4i(kind,group,int(earned),tier)
	if _icons.has(key):return _icons[key]
	var image=Image.create(32,32,false,Image.FORMAT_RGBA8)
	var ink=NAVY if earned else Color("605467")
	var tint:Color=PALETTE[group] if earned else Color("d5c7b8")
	var light=MILK if earned else Color("f6ecda")
	var shadow=tint.darkened(.37) if earned else Color("ae9e99")
	# Split tails under a bevelled, double-struck enamel rim.
	for y in range(21,32):
		for x in range(5,15):
			var edge=31-absi(10-x)
			if y<=edge:
				var color=ink if x in [5,14] or y==edge else shadow if x in [6,7] else tint
				image.set_pixel(x,y,color)
				image.set_pixel(31-x,y,color)
	for y in 27:
		var inset=maxi(0,7-mini(y,26-y))
		for x in range(2+inset,30-inset):
			var depth=mini(mini(x-2,29-x),mini(y,26-y))
			depth=mini(depth,mini(x-2,29-x)+mini(y,26-y)-7)
			var color=tint
			if depth<2:color=ink
			elif depth<4:color=light if x+y<29 else shadow
			elif depth==4:color=shadow
			image.set_pixel(x,y,color)
	for y in 9:
		for x in 9:
			if MOTIFS[kind][y]&(256>>x):
				image.fill_rect(Rect2i(7+x*2,5+y*2,2,2),ink)
	for n in tier:
		image.fill_rect(Rect2i(15-2*(tier-1)+4*n,23,2,2),light)
	if earned:
		for p in [Vector2i(4,3),Vector2i(28,20)]:
			image.fill_rect(Rect2i(p.x-2,p.y,5,1),GOLD)
			image.fill_rect(Rect2i(p.x,p.y-2,1,5),GOLD)
			image.set_pixelv(p,MILK)
	else:
		# A small brass clasp distinguishes locked badges even without colour.
		image.fill_rect(Rect2i(22,20,7,6),ink)
		image.fill_rect(Rect2i(24,22,3,3),light)
		image.fill_rect(Rect2i(20,24,11,8),ink)
		image.fill_rect(Rect2i(21,25,9,6),Color("ffe5ac"))
		image.fill_rect(Rect2i(25,26,2,4),ink)
	_icons[key]=ImageTexture.create_from_image(image)
	return _icons[key]

func _picture(parent:Control,texture:Texture2D,pixels:int):
	var picture=TextureRect.new()
	picture.texture=texture
	picture.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	picture.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.custom_minimum_size=Vector2(pixels,pixels)
	picture.mouse_filter=Control.MOUSE_FILTER_IGNORE
	parent.add_child(picture)

func _meter(parent:Control,current:int,total:int,color:Color,dark=false):
	var bar=Meter.new()
	bar.custom_minimum_size.y=9
	bar.mouse_filter=Control.MOUSE_FILTER_IGNORE
	bar.ratio=clampf(float(current)/total,0,1)
	bar.tint=color
	bar.track=Color("494364") if dark else Color("dfd1b8")
	parent.add_child(bar)

func _row(parent:Control,gap:int=10) -> HBoxContainer:
	var row=HBoxContainer.new()
	row.add_theme_constant_override("separation",gap)
	row.mouse_filter=Control.MOUSE_FILTER_IGNORE
	parent.add_child(row)
	return row

func _inside(button:Button,height:int) -> HBoxContainer:
	button.custom_minimum_size=Vector2(0,height)
	button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var row=_row(button)
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.offset_left=11
	row.offset_right=-12
	return row

func _column(parent:Control) -> VBoxContainer:
	var col=app.column(parent)
	col.add_theme_constant_override("separation",3)
	col.alignment=BoxContainer.ALIGNMENT_CENTER
	col.mouse_filter=Control.MOUSE_FILTER_IGNORE
	return col

func _line(parent:Control,value:String,pt:int,color:Color) -> Label:
	var label=app.text(parent,value,pt,color)
	label.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	return label

func _action(parent:Control,caption:String,callback:Callable,primary=false) -> Button:
	var button=app.action(parent,caption,callback,primary)
	button.focus_mode=Control.FOCUS_ALL
	var focus=app.skin(Color.TRANSPARENT,Color("e97530"))
	focus.shadow_size=0
	focus.set_border_width_all(4)
	button.add_theme_stylebox_override("focus",focus)
	return button

func _stats(parent:Control,slot:int,icon:int,heading:String,target:String,score:String,note:String,value:int,goal:int,callback:Callable):
	var button=_action(parent,"",callback)
	var g=Book.hero.goals
	var achieved=[g.dates[7]>=0,g.peak>=10,value>=goal][slot]
	if achieved:heading+="  ✓"
	button.name=["StudyGoal","FriendsGoal","BadgeGoal"][slot]
	button.accessibility_name="  ".join([heading,score,note,target])
	var accent:Color=PALETTE[slot]
	for state in ["normal","hover","pressed"]:
		var style=app.skin(NAVY if state=="normal" else Color("393457"),NAVY if state=="normal" else accent)
		style.set_corner_radius_all(6)
		button.add_theme_stylebox_override(state,style)
	var row=_inside(button,142)
	_picture(row,_icon(icon,slot,true),96)
	var col=_column(row)
	var top=_row(col)
	_line(top,heading,21,accent)
	app.text(top,target+"  ›",17,MILK)
	_line(col,score,25,MILK)
	_meter(col,value,goal,accent,true)
	_line(col,note,16,MILK)

func draw_page(owner,stack:VBoxContainer,tabs:Array,items:Array,values:Array,selected:int,actions:Array,choose:Callable,play:Callable):
	app=owner
	groups=tabs
	badges=items
	counts=values
	stack.add_theme_constant_override("separation",10)
	stack.get_parent().follow_focus=true
	var top=_row(stack,12)
	var g=Book.hero.goals
	var earned=items.size()-g.dates.count(-1)
	var best=str(counts[7]) if counts[4] else "—"
	var forecast=app.School.projected()
	var grade=Book.pick("预估 %d 分","Forecast %d")%forecast
	var report=Book.pick("实考最高 %s   ·   游戏 +%d/10","Best %s   ·   Games +%d/10")%[best,counts[0]]
	_stats(top,0,0,Book.pick("学习好","Study"),Book.pick("课表","Classes"),grade+" / 90",report,forecast,90,actions[0])
	_stats(top,1,6,Book.pick("朋友多","Friends"),Book.pick("好感","Hearts"),Book.pick("%d / 10 人","%d / 10 friends")%counts[8],
		Book.pick("最高 %d 人 · 好感 ≥4，家人除外","Peak %d · 4+ hearts, no family")%g.peak,counts[8],10,actions[1])
	var latest=Book.pick("点击下方徽章查看条件","Pick a badge for its goal")
	if earned>0:latest=Book.pick("最近获得  ","Latest  ")+Book.word(items[g.dates.rfind(g.dates.max())].slice(2,4))
	if earned==items.size():latest=Book.pick("全徽章达成！","Collection complete!")
	_stats(top,2,5,Book.pick("解锁成就","Badges"),Book.pick("手机","Phone"),Book.pick("%d / %d 枚","%d / %d earned")%[earned,items.size()],
		latest,earned,items.size(),actions[2])
	holder=app.column(stack)
	holder.add_theme_constant_override("separation",10)
	refresh(selected,choose,play)

func _date(day:int) -> String:
	var cal=Book.calendar(day)
	return "%04d/%02d/%02d"%[cal.year,cal.month,cal.num]

func _progress(index:int) -> String:
	var day=Book.hero.goals.dates[index]
	if day>=0:return Book.pick("获得  ","Won  ")+_date(day)
	return Book.pick("进度  %d / %d","Progress  %d / %d")%[counts[index],badges[index][0]]

func _tile(parent:GridContainer,index:int,group:int,selected:bool,choose:Callable):
	var badge=badges[index]
	var earned=Book.hero.goals.dates[index]>=0
	var title=badge[2+Book.locale]
	var button=_action(parent,"",choose.bind(index))
	button.name="Badge%d"%index
	button.accessibility_name=title+"  "+_progress(index)+"  "+badge[4+Book.locale]
	button.tooltip_text=badge[4+Book.locale]
	var panel=app.skin(Color("ffe39b") if selected else MILK if earned else Color("f4e7d1"),
		app.RED if selected else app.TEAL if earned else Color("bda790"))
	panel.set_corner_radius_all(5)
	button.add_theme_stylebox_override("normal",panel)
	var row=_inside(button,102)
	_picture(row,_icon(badge[1],group,earned,1+int(index%8/3.0)),64)
	var col=_column(row)
	_line(col,title,20,app.INK)
	_line(col,_progress(index),16,app.TEAL if earned else Color("725146"))
	_meter(col,badge[0] if earned else counts[index],badge[0],app.TEAL if earned else Color("c66340"))

func _destination(index:int) -> String:
	if index==13:return Book.pick("放学邀约","Invites")
	if index in [32,33,34]:return Book.pick("家人","Family")
	if index in [35,36]:return Book.pick("找兼职","Find jobs")
	if index==37:return Book.pick("镇上小事","Requests")
	if index==39:return Book.pick("衣帽店","Boutique")
	return Book.word([["去上课","Classes"],["查看好感","Hearts"],["球场地图","Town map"],["探索地图","Town map"],
		["打开手机","Phone"],["共同经历","Together"]][floori(index/8.0)])

func refresh(selected:int,choose:Callable,play:Callable):
	var focused=holder.get_viewport().gui_get_focus_owner()
	var restore_focus=focused!=null and holder.is_ancestor_of(focused)
	for child in holder.get_children():
		holder.remove_child(child)
		child.queue_free()
	var group=floori(selected/8.0)
	var tabs=_row(holder,8)
	for i in groups.size():
		var earned=8-Book.hero.goals.dates.slice(i*8,i*8+8).count(-1)
		var tab=_action(tabs,Book.word(groups[i])+"  %d/8"%earned,choose.bind(i*8),group==i)
		tab.name="Shelf%d"%i
		tab.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		tab.add_theme_font_size_override("font_size",18)
	var grid=GridContainer.new()
	grid.columns=4
	grid.add_theme_constant_override("h_separation",10)
	grid.add_theme_constant_override("v_separation",10)
	holder.add_child(grid)
	for j in 8:_tile(grid,group*8+j,group,group*8+j==selected,choose)
	if restore_focus:grid.get_child(selected%8).grab_focus()
	var sheet=PanelContainer.new()
	sheet.add_theme_stylebox_override("panel",app.skin(Color("fffaf0"),app.INK))
	sheet.custom_minimum_size.y=106
	holder.add_child(sheet)
	var detail=_row(sheet,14)
	var words=_column(detail)
	var item=badges[selected]
	var day=Book.hero.goals.dates[selected]
	var status=Book.pick("已解锁  ","Unlocked  ")+_date(day) if day>=0 else _progress(selected)
	_line(words,item[2+Book.locale]+"    ·    "+status,21,app.TEAL if day>=0 else app.RED)
	app.text(words,item[4+Book.locale],19,app.INK,true)
	var link=_action(detail,_destination(selected)+"  ›",play,true)
	link.name="GoalPlay"
	link.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	if group!=5:
		var together=_action(detail,Book.pick("共同经历","Together"),app.together.hub)
		together.size_flags_vertical=Control.SIZE_SHRINK_CENTER
