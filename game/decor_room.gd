extends RefCounted

const Art=preload("res://game/decor_pixels.gd")
# Bilingual name, price, bilingual description.
const GOODS=[
	["松果软凳","Pine pouf",0,"缝了流苏的软凳。坐一会儿能恢复体力。","A tasseled seat. Rest here to recover energy."],
	["蘑菇灯","Mushroom lamp",0,"和窗灯一起亮，也可以设为入夜自动亮灯。","Shares the window lights’ switch and dusk timer."],
	["溪流鱼缸","Creek tank",28,"喂养满三天、七天，各会多一条鱼。","Grow your school of fish after three and seven feeds."],
	["桦木画架","Birch easel",16,"把相册里的照片装进框里，原作留在相册。","Frame an album picture without moving the original."],
	["四音收音机","Four-note radio",24,"转动旋钮，弹出每天不同的电台呼号。","Play a different station jingle each day."],
	["旧书推车","Book trolley",20,"书脊里夹着一篇连载，隔天再翻一页。","A serial in the binding. Turn a new page each day."],
	["折叠望远镜","Brass scope",39,"夜里记下四季星图，获得流星窗灯。","Log the night sky in four seasons for a comet garland."],
	["晚茶矮几","Tea table",21,"杯子总是温的。慢慢喝一杯，心情会好些。","A pot kept warm. Take a moment for tea."],
	["菱纹编毯","Diamond weave",14,"铺在旧圆毯中间，留住原来的手编镶边。","A woven accent inside the braided border."],
	["湖水编毯","Ripple weave",14,"从码头看过去，湖面也是这个花纹。","The pattern of the lake seen from the pier."],
	["糖珠窗灯","Drop lights",12,"沿着窗框挂一排小小的彩灯。","Hang little colored drops along the window."],
	["风铃窗灯","Bell lights",17,"风停了，灯下的小流苏还在晃。","Tiny tassels below a string of bells."],
	["流星窗灯","Comet lights",0,"在望远镜下集齐四季的夜空。","Record all four seasons with the scope."]
]
const LIGHT=[["熄灯","Off"],["黄昏自动亮","At dusk"],["常亮","Always on"]]
const PAGES=[
	["扉页写着「捡到这本书的人，请把它带到湖边」。页脚粘着细细的沙。","‘If you find this book, take it to the lake.’ A little sand sticks to the first page."],
	["第二页是一张船票。票背画了一只戴眼镜的小鸟。","A ferry ticket on page two. Someone drew a bird in glasses on the back."],
	["夹在中间的图书证上，小鸟换上了学士帽。名字那行空着。","On the library card the bird wears a graduation cap. The name is blank."],
	["末页有一行铅笔字「你把书读完，我就搭你的书包去看了整个小镇」。","A pencil line at the end reads ‘By the time you finish this book, I’ll have seen the whole town from your bag.’"]
]
const SKY=[
	["天鹅的翅膀贴着屋脊，风把红叶吹进了视野。","A swan dips a wing to the roof. A red leaf drifts into view."],
	["猎户腰间的三颗星，像妹妹缝歪了的三颗扣子。","Three stars on Orion’s belt, like the buttons my sister sewed on crooked."],
	["狮子的尾巴几乎碰到了新抽芽的树枝。","The lion’s tail nearly touches a budding branch."],
	["三颗亮星围出一座帐篷，萤火虫从下面穿过去。","Three bright stars make a tent. A firefly slips beneath it."]
]
var app
var d:
	get:return app.decor
var s:Dictionary:
	get:return app.hero.interiors
var draft=[]
var colors=[]
var mode=1
var slot=0
var preview:Control
var side:VBoxContainer
var cached_key=[]
var cached_entry:Array=[]
var cached_texture:Texture2D
var keys=[]
var melody=[]
var hint:Label

func _lit(setting:int) -> bool:
	return setting==2 or setting==1 and (app.hero.time>=1080 or app.hero.time<420)

func _photo_id(entry:Array) -> Array:
	return [entry[0],entry[1],int(entry[2]),entry[3],entry[4],entry[5].hash() if entry.size()==6 else 0]

func _entry() -> Array:
	if not s.photo.is_empty():
		for entry in app.hero.house.photos:
			if entry[0]!=s.photo[0] or entry[1]!=s.photo[1] or int(entry[2])!=s.photo[2] or entry[3]!=s.photo[3] or entry[4]!=s.photo[4]:continue
			if _photo_id(entry)==s.photo:return entry
	return []

func _texture(entry:Array) -> Texture2D:
	if entry.size()==6:
		var raw=Marshalls.base64_to_raw(entry[5])
		if raw.size()==172800:
			return ImageTexture.create_from_image(Image.create_from_data(320,180,false,Image.FORMAT_RGB8,raw))
	return Book.atlas(load("res://art/atlas.png"),entry[0]%7,floori(entry[0]/7.0),7,5,3)

func _picture() -> Texture2D:
	# Compare identity, not album length. Removing and replacing a shot can keep the size unchanged.
	if not s.photo.is_empty() and cached_key==s.photo:
		for entry in app.hero.house.photos:
			if is_same(entry,cached_entry):return cached_texture
	if s.photo.is_empty() and cached_key.is_empty():return null
	cached_key=s.photo.duplicate()
	cached_entry=_entry()
	cached_texture=null if cached_entry.is_empty() else _texture(cached_entry)
	return cached_texture

func paint(c,plan:Array,dyes:Array,setting:int,t:float,zoom:float=1.0):
	var lit=_lit(setting)
	var dark=clampf((app.hero.time-1030)/450.0,0,.52)+(.11 if not app.hero.house.light else 0.0)
	for i in [5,6,0,1,2,3,4]:
		var item=plan[i]
		if item<0:continue
		Art.piece(c,item,dyes[item],d.ANCHORS[i]*zoom,3.0*zoom,t,lit,s.fed,_picture() if item==3 else null,dark)
	if plan[6]>=0:Art.pull(c,d.SWITCH,zoom,lit)

func _item(id:int) -> String:
	return Book.word(GOODS[id]) if id>=0 else app.local("空位","Empty")

func _description(id:int) -> String:
	return GOODS[id][3+Book.locale]

func _art(tile:Control,id:int):
	var unit=2.6 if id<8 else 1.0 if id<10 else 1.6
	var anchor=Vector2(tile.size.x*.5,tile.size.y*.5+(33 if id<8 else 0))
	Art.piece(tile,id,s.dyes[id],anchor,unit,0,true,s.fed,_picture() if id==3 else null)

func _scene(view:Control,editing:bool):
	var zoom=view.size.x/1280.0
	view.draw_texture_rect(load("res://art/attic.png"),Rect2(Vector2.ZERO,view.size),false)
	var night=clampf((app.hero.time-1030)/450.0,0,.52)+(.11 if not app.hero.house.light else 0.0)
	view.draw_rect(Rect2(Vector2.ZERO,view.size),Color(.12,.08,.26,night))
	for i in app.hero.house.displays.size():
		var icon=app.Home.icon(app.hero.house.displays[i])
		view.draw_texture_rect(icon,Rect2(Vector2(193+i*55,172)*zoom,Vector2(47,47)*zoom),false)
	paint(view,draft if editing else s.plan,colors if editing else s.dyes,mode if editing else s.lighting,0,zoom)
	if not editing:return
	for i in 7:
		var center=_center(i)*zoom
		var tint=app.RED if slot==i else app.TEAL
		view.draw_circle(center,20,app.INK)
		view.draw_circle(center,18,tint)
		view.draw_string(app.theme.default_font,center+Vector2(-6,7),str(i+1),HORIZONTAL_ALIGNMENT_LEFT,-1,20,Color.WHITE)

func _center(i:int) -> Vector2:
	return d.ANCHORS[i]+Vector2(0,-38 if i<5 else 10 if i==6 else 0)

func _preview(parent,editing:bool):
	preview=d.canvas(parent,Vector2(736,414),_scene.bind(editing))
	preview.size_flags_horizontal=Control.SIZE_SHRINK_BEGIN
	preview.size_flags_vertical=Control.SIZE_SHRINK_BEGIN
	preview.mouse_filter=Control.MOUSE_FILTER_STOP
	preview.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
	preview.gui_input.connect(_touch.bind(editing))

func _touch(event,editing:bool):
	if not event is InputEventMouseButton or not event.pressed or event.button_index!=MOUSE_BUTTON_LEFT:return
	var p=event.position*1280.0/preview.size.x
	if p.distance_to(d.SWITCH)<32 and (editing or s.plan[6]>=0):
		preview.accept_event()
		if editing:_select(6)
		else:use_slot(6)
		return
	var nearest=-1
	var gap=60.0
	for i in 7:
		var distance=p.distance_to(_center(i))
		if distance<gap:
			gap=distance
			nearest=i
	if nearest<0:return
	preview.accept_event()
	if editing:_select(nearest)
	else:use_slot(nearest)

func home():
	if not d.bedroom():return
	var body=app.panel(app.local("阁楼卧室","Attic bedroom")+"    /    $%d"%app.hero.money,app.hud,1208,666)
	var row=d.row(body,20)
	_preview(row,false)
	var menu=app.column(row)
	app.text(menu,app.local("已摆放 %d 件   ·   拥有 %d 件","%d placed   ·   %d owned")%[7-s.plan.count(-1),s.owned.size()],21,app.TEAL,true)
	app.action(menu,app.local("布置家具","Arrange furniture"),edit.bind(0),true)
	app.action(menu,app.local("家具店","Furniture shop"),shop)
	app.action(menu,app.local("灯光与窗饰","Lighting"),lights)
	app.action(menu,app.local("保存或套用布置","Save or load layouts"),layouts)
	app.action(menu,app.local("照片墙","Photo wall"),app.decorate)
	if Book.today.grade==4:app.action(menu,app.local("校友箱 · 17 号柜","Alumni box · Locker 17"),d.locker)
	app.text(body,app.local("点预览里的家具或下面的名称使用。旧家具、花盆和照片墙保留原位。","Tap a piece in the preview or its name below. The existing furniture, plant and photo wall stay in place."),19,app.TEAL,true)
	var tabs=app.flow(body)
	for i in 7:
		if s.plan[i]>=0:app.action(tabs,_item(s.plan[i]),use_slot.bind(i))

func edit(index:int=0,item:int=-1):
	if not d.bedroom():return
	draft=s.plan.duplicate()
	colors=s.dyes.duplicate()
	mode=s.lighting
	slot=index
	if item>=0:_assign(item)
	var body=app.panel(app.local("布置预览 · 返回会放弃本次调整","Layout preview · Back discards edits"),home,1214,690)
	var row=d.row(body,16)
	var left=app.column(row)
	_preview(left,true)
	var nav=app.flow(left)
	app.action(nav,app.local("上个位置","Previous"),_step.bind(-1))
	app.action(nav,app.local("下个位置","Next"),_step.bind(1))
	app.action(nav,app.local("还原预览","Reset preview"),_reset)
	app.action(nav,app.local("摆好 · 5 分钟","Apply · 5 min"),_commit,true)
	app.text(left,app.local("点编号换位置。已有摆件会互换，空出的物品收入仓库。","Pick a number to change spots. Placed pieces swap. Displaced items return to storage."),18,app.TEAL,true)
	side=app.column(row)
	side.custom_minimum_size.x=365
	_controls()

func _controls():
	for child in side.get_children():
		side.remove_child(child)
		child.queue_free()
	preview.queue_redraw()
	var item=draft[slot]
	app.text(side,"%d   %s    /    %s"%[slot+1,Book.word(d.SLOTS[slot]),_item(item)],21,app.RED,true)
	if item>=0:
		var swatches=app.flow(side)
		for j in 4:
			var button=app.action(swatches,"◆",_tint.bind(j),colors[item]==j)
			button.custom_minimum_size.x=62
			button.tooltip_text=Book.word(Art.PAINT[j])
			button.add_theme_color_override("font_color",Art.RAMPS[j][2] if colors[item]==j else Art.RAMPS[j][0])
	var list=app.flow(side)
	for id in s.owned:
		if not d.fits(id,slot):continue
		var prior=draft.find(id)
		var label=_item(id)+("  ·  "+str(prior+1) if prior>=0 else "")
		app.action(list,label,_place.bind(id),id==item)
	app.action(list,app.local("收起","Store"),_place.bind(-1)).disabled=item<0
	app.text(side,app.local("没有想要的款式？返回后可以到家具店选购。","Find more pieces in the shop after leaving the editor."),18,app.TEAL,true)

func _select(i:int):
	slot=i
	_controls()

func _step(amount:int):
	_select(posmod(slot+amount,7))

func _tint(i:int):
	if draft[slot]<0:return
	colors[draft[slot]]=i
	_controls()

func _assign(item:int):
	if not d.fits(item,slot) or (item>=0 and item not in s.owned):return
	var prior=draft.find(item) if item>=0 else -1
	if prior>=0:draft[prior]=draft[slot]
	draft[slot]=item

func _place(item:int):
	_assign(item)
	_controls()

func _reset():
	draft=s.plan.duplicate()
	colors=s.dyes.duplicate()
	mode=s.lighting
	_controls()

func _commit():
	if not d.bedroom():return
	if draft==s.plan and colors==s.dyes and mode==s.lighting:
		home()
		return
	if app.hero.time+5>1439:
		app.info(app.local("有点晚了","Too late"),app.local("明天再搬家具吧。","Move furniture tomorrow."),home)
		return
	s.plan=draft.duplicate()
	s.dyes=colors.duplicate()
	s.lighting=mode
	if d.finish(5):home()

func layouts():
	var body=app.panel(app.local("两套房间布置","Two room layouts"),home,940,589)
	app.text(body,app.local("保存位置、配色和灯光。套用时仍可先调整，确认后才搬动家具。","Save placement, colors and lighting. Loading opens a preview so you can make changes before applying."),20,app.TEAL,true)
	for i in 2:
		var card=d.card(body)
		var line=d.row(card)
		var plan=s.presets[i]
		var saved=not plan.is_empty()
		app.text(line,["A","B"][i],25,app.RED)
		app.action(line,app.local("覆盖保存","Replace") if saved else app.local("保存当前","Save current"),_store_layout.bind(i,saved))
		app.action(line,app.local("预览并套用","Load preview"),_restore_layout.bind(i),true).disabled=not saved
		if saved:
			var names=[]
			for id in plan[0]:
				if id>=0:names.append(_item(id))
			app.text(card," · ".join(names) if names else app.local("全部收起","All in storage"),19,app.INK,true)

func _store_layout(i:int,confirm:bool):
	if confirm:
		var page=app.panel(app.local("覆盖这套布置？","Replace this layout?"),layouts,705,282)
		app.action(page,app.local("保存当前布置","Save current layout"),_store_layout.bind(i,false),true)
		return
	s.presets[i]=[s.plan.duplicate(),s.dyes.duplicate(),s.lighting]
	if d.finish(0):layouts()

func _restore_layout(i:int):
	var plan=s.presets[i]
	if plan.is_empty():return
	edit()
	draft=plan[0].duplicate()
	colors=plan[1].duplicate()
	mode=plan[2]
	_controls()

func shop(group:int=0):
	if not d.bedroom():return
	var body=app.panel(app.local("木匠的送货册","The carpenter’s catalog")+"     $%d"%app.hero.money,home,1000,665)
	var nav=app.flow(body)
	for i in 3:
		app.action(nav,app.local(["日常摆件","兴趣角","织物与灯饰"][i],["Everyday","Hobbies","Rugs & lights"][i]),shop.bind(i),i==group)
	app.text(body,app.local("每款一件，送到卧室需 5 分钟，购买后可随时换色。","One per design. Delivery takes 5 min. Recolor owned pieces for free."),19,app.TEAL,true)
	for id in [range(4),range(4,8),range(8,13)][group]:
		var row=d.row(body)
		d.canvas(row,Vector2(125,86),_art.bind(id))
		var details=app.column(row)
		app.text(details,_item(id),21,app.RED)
		app.text(details,_description(id),19,app.INK,true)
		if id in s.owned:
			app.action(row,app.local("布置","Place"),_preview_piece.bind(id))
		elif id==12:app.text(row,app.local("观星","Sky log")+" %d/4"%(4-s.sky.count(-1)),19,app.TEAL)
		else:
			var cost=GOODS[id][2]
			app.action(row,app.local("购买","Buy")+" $%d"%cost,_buy.bind(id),true).disabled=app.hero.money<cost or app.hero.time+5>1439

func _preview_piece(id:int):
	var pos=s.plan.find(id)
	if pos<0:pos=5 if id in [8,9] else 6 if id>=10 else clampi(s.plan.find(-1),0,4)
	edit(pos,id)

func _buy(id:int):
	if not d.bedroom() or id<2 or id>=12 or id in s.owned or app.hero.time+5>1439:return
	var cost=GOODS[id][2]
	if app.hero.money<cost:return
	app.hero.money-=cost
	s.owned.append(id)
	if d.finish(5):_preview_piece(id)

func lights():
	var body=app.panel(app.local("卧室灯光","Bedroom lighting"),home,950,565)
	app.text(body,app.local("蘑菇灯、鱼缸和窗灯共用开关。自动模式在 18:00 亮灯，07:00 熄灯。挂好窗灯后也可以点窗台下的拉钮。","Lamp, aquarium and garland share a switch. Auto mode runs from 18:00 to 07:00. Once a garland is hung, tap its pull below the sill."),20,app.TEAL,true)
	var options=app.flow(body)
	for i in 3:app.action(options,Book.word(LIGHT[i]),_light.bind(i),i==s.lighting)
	app.action(body,app.local("关掉书桌灯","Switch desk lamp off") if app.hero.house.light else app.local("打开书桌灯","Switch desk lamp on"),_light.bind(-1))
	app.action(body,app.local("更换窗灯和配色","Choose a garland and color"),edit.bind(6))
	app.action(body,app.local("去家具店选灯","Shop for lights"),shop.bind(2))
	app.action(body,app.local("看看房间","See room"),app.hud,true)

func _light(value:int):
	if value<0:app.hero.house.light=not app.hero.house.light
	else:s.lighting=value
	if d.finish(0):lights()

const ACTIONS=[
	["靠一会儿","Rest"],["",""],["投喂","Feed fish"],["",""],["试试旋律","Play jingle"],["读一页","Read a page"],["观星","Stargaze"],["泡杯茶","Brew tea"]
]
const MINUTES=[15,0,5,0,10,15,20,10]

func use_slot(i:int):
	if not d.bedroom():return
	var id=s.plan[i]
	if id<0:
		edit(i)
		return
	var body=app.panel(_item(id)+"    /    "+Book.word(d.SLOTS[i]),app.hud,929,515)
	var strip=d.row(body)
	d.canvas(strip,Vector2(145,100),_art.bind(id))
	app.text(strip,_description(id),22,app.TEAL,true)
	var row=app.flow(body)
	if id in [1,2,10,11,12]:app.action(row,app.local("灯光","Lighting"),lights)
	if id==3:
		var image=_entry()
		if not image.is_empty():app.text(body,_caption(image),19,app.TEAL,true)
		elif not s.photo.is_empty():app.text(body,app.local("原照已从相册移除，可以另选一张。","The original has left the album. Choose another photo."),19,app.TEAL,true)
		app.action(row,app.local("挑一张照片","Choose a photo"),frames,true)
	if id==2:app.text(body,app.local("喂养 %d 天   ·   小鱼 %d 条","Fed on %d days   ·   %d fish")%[s.fed,1+int(s.fed>=3)+int(s.fed>=7)],20)
	if id==5:app.text(body,app.local("读到第 %d 页","Read through page %d")%s.pages,19,app.TEAL)
	if id==6:app.action(row,app.local("四季星图","Sky journal")+"   %d/4"%(4-s.sky.count(-1)),sky)
	if id in [0,2,4,5,6,7]:
		var reason=_blocked(id)
		var actions=app.flow(body)
		var trigger=_radio if id==4 else _daily.bind(id)
		app.action(actions,Book.word(ACTIONS[id])+"   ·   %d "%MINUTES[id]+app.local("分钟","min"),trigger,true).disabled=not reason.is_empty()
		if not reason.is_empty():app.text(body,reason,19,app.RED,true)
	app.action(row,app.local("移位或收起","Move or store"),edit.bind(i))
	app.action(row,app.local("卧室布置","Room"),home)

func _blocked(id:int) -> String:
	if s.used[id]==app.hero.day:return app.local("今天做过了，明天再来吧。","Done for today. Come back tomorrow.")
	if app.hero.time+MINUTES[id]>1439:return app.local("今晚时间不够了。","Too late tonight.")
	if id==6:
		if app.hero.time<1080:return app.local("18:00 以后再看夜空。","Try after 18:00.")
		if Book.today.weather in [2,3,5]:return app.local("雨雪挡住了星空，换个晴夜吧。","Rain or snow hides the stars. Try another night.")
	return ""

func _daily(id:int):
	if not d.bedroom() or id not in s.plan or not _blocked(id).is_empty():return
	s.used[id]=int(app.hero.day)
	var line=""
	var mood=4
	match id:
		0:
			app.hero.energy=mini(100,app.hero.energy+12)
			line=app.local("踩着软凳边的流苏发了会儿呆。体力 +12。","I traced the tassels with my toes. Energy +12.")
		2:
			s.fed+=1
			line=app.local("一粒饲料掉进石头缝，鱼尾巴一扇，又飘了上来。","A flake sank between the stones. A flick of a tail lifted it back up.")
			if s.fed in [3,7]:line=app.local("水草里钻出一条新生的小鱼！","A tiny new fish darted out of the plants!")
		4:
			Music.chime(3)
			line=app.local("最后一个音和窗外的自行车铃重叠了。","The last note rang out with a bicycle bell outside.")
			mood=10
		5:
			line=Book.word(PAGES[s.pages%PAGES.size()])
			s.pages+=1
			app.hero.study+=1
			line+=app.local("  学习 +1","  Study +1")
		6:
			var season=Book.today.season
			if s.sky[season]<0:s.sky[season]=int(app.hero.day)
			line=Book.word(SKY[season])
			if -1 not in s.sky and 12 not in s.owned:
				s.owned.append(12)
				line+=app.local("  四季集齐！流星窗灯已收入仓库。","  All four seasons! Comet lights added to storage.")
		7:
			mood=12
			line=app.local("热气散开时，杯底露出一只手绘小狐狸。","As the steam cleared, a little painted fox appeared in the cup.")
	app.hero.mood=mini(100,app.hero.mood+mood)
	if d.finish(MINUTES[id]):app.info(_item(id)+"    "+app.local("心情 +","Mood +")+str(mood),line,app.hud)

func sky():
	var body=app.panel(app.local("四季星图","The night sky"),home,920,538)
	for i in 4:
		var date=s.sky[i]
		app.text(body,Book.word(app.db.seasons[i])+"   /   "+(d.date(date) if date>=0 else app.local("还没记录","Not yet logged")),21,app.RED,true)
		if date>=0:app.text(body,Book.word(SKY[i]),19,app.TEAL,true)

func _radio():
	if not _blocked(4).is_empty():return
	var body=app.panel(app.local("把四个音接起来","Play four notes"),home,835,435)
	melody=[]
	keys=[]
	for j in 4:melody.append((int(app.hero.day)*(j+1)+j*j+Book.today.season)%4)
	var letters=[]
	for k in melody:letters.append(["Do","Mi","Sol","La"][k])
	app.text(body,"    →    ".join(letters),26,app.TEAL,true)
	var row=app.flow(body)
	for k in 4:
		var button=app.action(row,"%d  %s"%[k+1,["Do","Mi","Sol","La"][k]],_note.bind(k))
		var event=InputEventKey.new()
		event.keycode=KEY_1+k
		button.shortcut=Shortcut.new()
		button.shortcut.events=[event]
		button.custom_minimum_size=Vector2(143,71)
	hint=app.text(body,app.local("按 1 到 4 或点琴键，按顺序弹出旋律。","Use 1–4 or tap the keys in the order shown."),20,app.TEAL,true)

func _note(k:int):
	if keys.size()>=4 or not _blocked(4).is_empty():return
	Music.note([0,4,7,9][k],0,-16)
	if melody[keys.size()]!=k:
		keys=[]
		hint.text=app.local("差一点，再从头来。","Almost. Start again.")
		return
	keys.append(k)
	hint.text="♪  ".repeat(keys.size())
	if keys.size()==4:_daily(4)

func _caption(entry:Array) -> String:
	var who=Book.person(entry[3]) if entry[3]>=0 else app.hero.name
	var suffix=app.local("  ·  地点示意","  ·  Location preview") if entry.size()==5 else ""
	return "%s    %s    %s   ·   %s"%[d.date(entry[1]),Book.clock(entry[2]),Book.place(entry[0]),who]+suffix

func frames():
	var body=app.panel(app.local("画架 · 选取相册原照","Easel · Choose from album"),home,968,604)
	app.text(body,app.local("照片保留在相册。相册移除原照后，画架恢复风景画。","Photos stay in the album. Removing the original restores the landscape."),19,app.TEAL,true)
	var nav=app.flow(body)
	app.action(nav,app.local("打开相册","Album"),app.album)
	app.action(nav,app.local("换回风景画","Show landscape"),_frame.bind(-1))
	for i in range(app.hero.house.photos.size()-1,-1,-1):
		var entry=app.hero.house.photos[i]
		var row=d.row(body)
		app.photo(row,_texture(entry),Vector2(160,90))
		app.text(row,_caption(entry),19,app.INK,true)
		app.action(row,app.local("装框","Frame"),_frame.bind(i),s.photo==_photo_id(entry))

func _frame(index:int):
	if 3 not in s.plan or index>=app.hero.house.photos.size():return
	s.photo=[] if index<0 else _photo_id(app.hero.house.photos[index])
	if d.finish(0):use_slot(s.plan.find(3))
