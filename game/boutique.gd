extends RefCounted

const Avatar=preload("res://game/avatar.gd")
const Collection=preload("res://game/avatar_collection.gd")
const CATEGORIES=["garment","pack","shoes"]
const LABELS=[["上衣","Tops"],["书包","Bags"],["鞋子","Shoes"]]
# The IDs here are the IDs in look and wardrobe, not shop stock numbers.
const BASICS={
	"garment":[
		["校园款","School classic",0],
		["连帽衫","Hoodie",0],
		["学院针织背心","Varsity knit vest",0],
		["棒球夹克","Baseball jacket",0],
		["牛仔外套","Denim jacket",26],
		["条纹衫","Striped shirt",18],
		["长风衣","Long trench coat",36]
	],
	"pack":[
		["不背书包","No bag",0],
		["蜂蜜色帆布包","Honey canvas bag",12],
		["海军蓝双肩包","Navy backpack",19],
		["草莓红书包","Strawberry schoolbag",24]
	],
	"shoes":[
		["校园原款","School shoes",0],
		["高帮红白鞋","Red & white high-tops",14],
		["蓝白跑鞋","Blue & white runners",18],
		["棕色短靴","Brown ankle boots",23]
	]
}

var CATALOG=BASICS.duplicate(true)
var owned_only=false
var app

func _init():
	for id in range(Collection.FIRST,Collection.COUNT):
		CATALOG.garment.append(Collection.item(id))
var market:
	get:return app.town.market
var hero:Dictionary:
	get:return app.hero

func open(owner,return_to:Callable):
	app=owner
	owned_only=false
	_show("garment",hero.look.get("garment",0),"",return_to)

func _owned(category:String,id:int) -> bool:
	return id in hero.wardrobe[category]

func _wearing(category:String,id:int) -> bool:
	if category=="garment" and (hero.town.wear>=0 or hero.house.outfit!=0):return false
	return hero.look.get(category,0)==id

func _tab(category:String):
	owned_only=false
	_show(category,0 if category=="garment" else hero.look.get(category,0))

func _button(row:Node,label:String,cb:Callable,primary:bool=false) -> Button:
	var owner=hero
	return app.action(row,label,func():
		if is_instance_valid(row) and row.is_inside_tree() and is_same(owner,hero):
			cb.call()
	,primary)

# Only render a copy. Save, quick-save, world draw and wardrobe always see
# the real outfit, even if the fitting room is closed by a different menu.
func _preview(category:String,id:int) -> Dictionary:
	var look=market.casual_look() if category=="garment" else hero.look.duplicate()
	look[category]=id
	return look

func _model(viewport:SubViewport,category:String,id:int,slot:int=-1):
	var painter=Avatar.new()
	if slot>=0:
		painter.thumbnail=true
		painter.position=Vector2((slot%5)*144-18,floori(slot/5.0)*256)
	viewport.add_child(painter)
	painter.setup()
	painter.change()
	painter.look=_preview(category,id)
	painter.pack=int(painter.look.get("pack",0))
	painter.dye.set_shader_parameter("shoes",int(painter.look.get("shoes",0)))
	if category=="garment":
		painter.outfit=0
		painter.garment=id
		painter.coat=Avatar.dress(painter.dye,id,Color(app.db.coats[painter.look.coat]))
		painter.dye.set_shader_parameter("cap",painter.look.extra==3)

# Each cut has a featured colour, and all ten swatches stay available
# after selecting it. Ten front poses cost less than a second full atlas.
const PICKS=[[0,6,2,3,9,8,1,7,4,0],[9,6,2,1,0,8,5,6,4,3]]
func _lookbook(line:int,back:Callable,exit_to:Callable,swatch:int=0):
	var body=app.panel(Book.pick("搭配图鉴","Lookbook"),back,1116,668)
	var tabs=app.town.row(body,10)
	for i in 2:
		var name_tag=Book.pick("女装","Girls") if i==0 else Book.pick("男装","Boys")
		_button(tabs,name_tag+" 100",_lookbook.bind(i,back,exit_to,swatch),i==line).custom_minimum_size.x=146
	var space=Control.new()
	space.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	tabs.add_child(space)
	var batch=app.text(tabs,"%d / 10"%(swatch+1),19,app.TEAL)
	batch.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	_button(tabs,Book.pick("换组配色","Next colours"),_lookbook.bind(line,back,exit_to,(swatch+1)%10))
	var gallery=GridContainer.new()
	gallery.columns=5
	gallery.add_theme_constant_override("h_separation",10)
	gallery.add_theme_constant_override("v_separation",12)
	body.add_child(gallery)
	var strip=SubViewport.new()
	strip.name="OutfitLine"
	strip.size=Vector2i(720,512)
	strip.transparent_bg=true
	strip.disable_3d=true
	strip.canvas_item_default_texture_filter=Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	strip.render_target_update_mode=SubViewport.UPDATE_ONCE
	body.add_child(strip)
	for i in 10:
		var cut_index=line*10+i
		var id=Collection.FIRST+cut_index*10+(PICKS[line][i]+swatch*3)%10
		_model(strip,"garment",id,i)
		var tile=_button(gallery,"",_select_look.bind(id,exit_to))
		tile.name="Outfit"+str(cut_index)
		tile.accessibility_name=Book.word(Collection.CUTS[cut_index])
		tile.custom_minimum_size=Vector2(196,234)
		tile.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		var dyes=Collection.colors(id)
		var paper=Color("fffaed").lerp(dyes[0].lerp(dyes[2],.4),.13)
		tile.add_theme_stylebox_override("normal",app.skin(paper))
		tile.add_theme_stylebox_override("hover",app.skin(Color("ffe0a8"),app.RED))
		var label=app.text(tile,Book.word(Collection.CUTS[cut_index]),18,app.INK)
		label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		label.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
		label.offset_left=0
		label.offset_right=0
		label.offset_top=-36
		label.offset_bottom=-7
		var pose=app.photo(tile,Book.atlas(strip.get_texture(),i%5,floori(i/5.0),5,2),Vector2(110,194))
		pose.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		pose.mouse_filter=Control.MOUSE_FILTER_IGNORE
		pose.set_anchors_preset(Control.PRESET_CENTER_TOP)
		pose.offset_left=-55
		pose.offset_right=55
		pose.offset_top=4
		pose.offset_bottom=198

func _select_look(id:int,exit_to:Callable):
	owned_only=false
	_show("garment",id,"",exit_to)

func _mirror(parent:Node,category:String,id:int):
	var viewport=SubViewport.new()
	viewport.name="FittingMirror"
	viewport.size=Vector2i(720,1024)
	viewport.transparent_bg=true
	viewport.disable_3d=true
	viewport.canvas_item_default_texture_filter=Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	parent.add_child(viewport)
	_model(viewport,category,id)
	viewport.render_target_update_mode=SubViewport.UPDATE_ONCE
	# 共用站姿帧，按原像素显示。透明边缘交叠后占 380 px。
	var atlas=viewport.get_texture()
	var views=app.town.row(parent,-18)
	views.alignment=BoxContainer.ALIGNMENT_CENTER
	views.mouse_filter=Control.MOUSE_FILTER_IGNORE
	# 图集行、左裁、右裁。正面、侧面、背面的中轴为 60、200、322，给侧面马尾留空。
	for crop in [[0,30,22],[2,0,20],[1,20,32]]:
		var picture=Book.atlas(atlas,0,crop[0],4,4)
		picture.region=picture.region.grow_individual(-crop[1],0,-crop[2],0)
		var figure=app.photo(views,picture,picture.region.size)
		figure.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		figure.mouse_filter=Control.MOUSE_FILTER_IGNORE

func _line(first:int,only:bool=false):
	owned_only=only
	var current=int(hero.look.garment)
	var ids=_ids(first)
	_show("garment",current if current in ids else ids[0])

func _ids(first:int) -> Array:
	if not owned_only:return range(first,first+Collection.PER_LINE)
	var ids=[]
	for n in hero.wardrobe.garment:
		if n>=Collection.FIRST:ids.append(n)
	ids.sort()
	return ids

func _sets(parent:Node,id:int):
	var first=Collection.FIRST+Collection.PER_LINE if Collection.cut(id)>=10 else Collection.FIRST
	var ids=_ids(first)
	var start=ids.find(id)
	if start<0:
		owned_only=false
		ids=_ids(first)
		start=ids.find(id)
	start-=start%10
	var pages=ceili(ids.size()/10.0)
	var pager=app.town.row(parent,8)
	_button(pager,"◀",_show.bind("garment",ids[posmod(start-10,pages*10)])).custom_minimum_size.x=62
	var title=Book.pick("我的套装","My sets") if owned_only else Book.word(Collection.CUTS[Collection.cut(id)])
	var caption=app.text(pager,title+"   %d / %d"%[1+floori(start/10.0),pages],20,app.TEAL)
	caption.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	caption.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	caption.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	_button(pager,"▶",_show.bind("garment",ids[(start+10)%(pages*10)])).custom_minimum_size.x=62
	var count=hero.wardrobe.garment.filter(func(n):return n>=Collection.FIRST).size()
	_button(pager,Book.pick("已购","Owned")+" %d"%count,_line.bind(first,true),owned_only).disabled=count==0
	var grid=GridContainer.new()
	grid.columns=2
	grid.add_theme_constant_override("h_separation",10)
	grid.add_theme_constant_override("v_separation",9)
	parent.add_child(grid)
	for index in range(start,mini(start+10,ids.size())):
		var n:int=ids[index]
		var item=CATALOG.garment[n]
		var label=Book.word(item) if owned_only else Book.word(Collection.DYES[(n-Collection.FIRST)%10])
		var status="$%d"%item[2]
		if _owned("garment",n):status="✓"
		if _wearing("garment",n):status=Book.pick("穿戴中","On")
		var btn=_button(grid,"      "+label+"  "+status,_show.bind("garment",n),id==n)
		btn.add_theme_font_size_override("font_size",17 if owned_only else 20)
		btn.alignment=HORIZONTAL_ALIGNMENT_LEFT
		btn.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		btn.custom_minimum_size.y=58
		var palette=Collection.colors(n)
		for k in 3:
			app.rect(btn,Vector2(12+k*7,16),Vector2(7,26),palette[k])

func _show(category:String,id:int,notice:String="",return_to:Callable=Callable()):
	var back=return_to if return_to.is_valid() else app.back_action
	var resume=_show.bind(category,id,"",back)
	var here=Book.area==25
	var shopping=here and market._open(25)
	var title=Book.pick("商业街衣帽店","Main St Boutique") if here else Book.pick("随身衣橱","My wardrobe")
	var body=app.panel(title+"    ·    $%d    ·    "%hero.money+Book.clock(hero.time),back,1116,668 if category=="garment" else 594)
	var row=app.town.row(body,24)
	var left=app.town.card(row,Color("ffe4b2"))
	left.custom_minimum_size.x=382
	var right=app.column(row)
	right.add_theme_constant_override("separation",7)
	var tabs=app.flow(right)
	var suits=category=="garment" and id>=Collection.FIRST
	for line in 2:
		var first=Collection.FIRST+line*Collection.PER_LINE
		var label=Book.pick("女装","Girls") if line==0 else Book.pick("男装","Boys")
		_button(tabs,label+" 100",_line.bind(first),suits and not owned_only and id>=first and id<first+Collection.PER_LINE)
	for i in CATEGORIES.size():
		var kind=CATEGORIES[i]
		_button(tabs,Book.word(LABELS[i]),_tab.bind(kind),kind==category and not suits)
	_button(tabs,Book.pick("工作装","Work outfits"),market.closet)
	tabs.add_theme_constant_override("h_separation",7)
	for tab in tabs.get_children():tab.add_theme_font_size_override("font_size",18)
	if suits:_sets(right,id)
	for item in (0 if suits else BASICS[category].size()):
		var entry=CATALOG[category][item]
		var line=app.town.row(right,10)
		var pick=_button(line,Book.word(entry),_show.bind(category,item),id==item)
		pick.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		pick.alignment=HORIZONTAL_ALIGNMENT_LEFT
		var status="$%d"%entry[2]
		if _owned(category,item):status=Book.pick("已拥有","Owned")
		if _wearing(category,item):status=Book.pick("穿戴中","Wearing")
		var tag=app.text(line,status,19,app.TEAL)
		tag.custom_minimum_size.x=105
		tag.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
		tag.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
	var links=app.flow(right)
	_button(links,Book.pick("找兼职","Find a job"),app.town.jobs.board.bind(resume))
	if here:_button(links,Book.pick("商店货架","Shop shelves"),market.shop.bind(25))
	else:_button(links,Book.pick("去商业街","Go to Main St"),app.town.transit.route.bind(25,resume))
	_button(links,Book.pick("储蓄罐","Savings"),market.savings)
	var owned=_owned(category,id)
	var equipped=_wearing(category,id)
	var item=CATALOG[category][id]
	var label=Book.pick("试穿","Try on") if not equipped else Book.pick("当前","On now")
	var heading=app.text(left,label+"  ·  "+Book.word(item),22,app.RED,true)
	heading.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	_mirror(left,category,id)
	var section=int(Collection.cut(id)>=10) if suits else clampi(hero.gender,0,1)
	_button(left,Book.pick("搭配图鉴","Lookbook"),_lookbook.bind(section,resume,back))
	var cost=item[2]
	var hint=Book.pick("仅试穿不会扣钱或改变穿搭。","Trying on is free. Your outfit stays unchanged.")
	var action=Book.pick("穿上","Wear")
	if category=="pack":action=Book.pick("背上","Equip") if id else Book.pick("取下书包","Remove bag")
	if equipped:action=Book.pick("已穿戴","Wearing")
	if suits:
		hint=Book.pick("整套更换上下装，保留书包和鞋。","Changes top and bottom. Keeps your bag and shoes.")
	elif category=="garment" and (hero.town.wear>=0 or hero.house.outfit!=0):
		hint=Book.pick("换上日常上衣会脱下套装，保留书包和鞋。","Changing tops removes the outfit and keeps your bag and shoes.")
	if not owned:
		action=Book.pick("买下并穿戴","Buy & wear")+"   $%d"%cost
		if not here:hint=Book.pick("到商业街衣帽店购买，营业时间 09:00–21:00。","Buy on Main St, open 09:00–21:00.")
		elif not shopping:hint=Book.pick("结账已暂停。营业时间 09:00–21:00，结账需 5 分钟。","Checkout closed. Open 09:00–21:00. Allow 5 minutes.")
		elif hero.money<cost:hint=Book.pick("还差 $%d。点「找兼职」看看今天的排班。","Short by $%d. Find a job to earn more.")%(cost-hero.money)
		else:hint=Book.pick("结账需 5 分钟。买下后可随时换穿。","Checkout takes 5 minutes. Wear it again anytime.")
	_button(left,action,_apply.bind(category,id,not owned),true).disabled=equipped or not owned and (not shopping or hero.money<cost)
	app.text(left,notice if notice else hint,18,app.TEAL,true)

func _apply(category:String,id:int,buy:bool):
	if not CATALOG.has(category) or id not in range(CATALOG[category].size()):return
	if _wearing(category,id):return
	var owned=_owned(category,id)
	if (buy and owned) or (not buy and not owned):return
	var item=CATALOG[category][id]
	var cost=item[2]
	if buy:
		if Book.area!=25 or not market._open(25) or cost<=0:return
		if hero.town.spent>1000000000-cost or not app.town.pay(cost):return
		hero.wardrobe[category].append(id)
	if category=="garment":
		hero.look.merge(_preview(category,id),true)
		hero.town.wear=-1
		hero.town.casual=[]
		hero.house.outfit=0
	else:
		hero.look[category]=id
	app.world.queue_redraw()
	var notice=Book.pick("已换好，离开衣橱后继续穿戴。","Outfit saved. You’re ready to go.")
	if buy:
		if not app.town.finish(5):return
		notice=Book.pick("已购买并穿戴，花费 $%d。","Purchased and equipped for $%d.")%cost
	elif not Book.save():
		notice=Book.pick("保存失败，换装仅在本次游戏有效。","Save failed. This change is in memory only.")
	_show(category,id,notice)
