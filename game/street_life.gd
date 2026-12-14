extends RefCounted

const Wildlife=preload("res://game/wildlife.gd")
const Home=preload("res://game/home.gd")
const Neighbours=preload("res://game/neighbours.gd")
const Transfer=preload("res://game/transfer.gd")
const BOX=Vector2(1224,399)
const BUBBLER=Vector2(207,856)
const LIBRARY=Vector2(896,852)
const BENCH=Vector2(1048,876)
const POST=Vector2(303,526)
const BOUTIQUE=14
const STOP=15
const Coach=preload("res://game/school_bus.gd")
const DISPLAY_WINDOW=Vector2(392,253)
const NAMES=[
 ["拆行李","Unpack"],["接水","Fountain"],["漂流书屋","Book exchange"],["长椅","Bench"],
 ["住家门牌","House numbers"],["被风吹走的信","Lost letter"],["河畔小桥","Canal bridge"],["苹果摊","Apple stand"],
 ["校队侧门","Athletics gate"],["林间瀑布","Falls"]
]
const REQUESTS=[
 ["一角压着蒲公英的种子。","A dandelion seed is caught in one corner."],
 ["有一枚草莓味的邮票。边上还多贴了一枚，怕寄不到。","Two strawberry stamps. Someone wanted to be sure."],
 ["封口上画了两个人，只给一个人撑了伞。","Two people are drawn on the seal. Only one has an umbrella."],
 ["纸被湖水洇湿了，铅笔写的名字还在。","The envelope got wet by the lake. The pencilled name survived."],
 ["背面用胶带粘着一小片蓝色玻璃纸。","Blue cellophane is taped to the back."],
 ["信封薄得像是空的，里面只有一张底片。","Almost weightless. There is a single negative inside."],
 ["信封里传来沙沙的声音，像有人把整个秋天都装了进去。","The envelope rustles like an entire autumn."]
]
var app
var bank=preload("res://game/riverside.gd").new()
var intent=-1
var morning:Button
var hint:Button
var targets=[]
var letter_icon:Texture2D
var flag_icon:Texture2D
var props:Dictionary:
	get:return Book.hero.props

func mount(owner):
	app=owner
	intent=-1
	morning=null
	hint=null
	targets.clear()
	if Home.at_home():
		bank.drops_end=-1.0
		bank.effect_end=-1.0
		if Book.hero.house.floor==0:targets.append([0,BOX,Vector2(1136,421)])
		return
	if Book.inside:return
	letter_icon=app.ui_icons.texture("letter",3)
	flag_icon=app.ui_icons.texture("home",3)
	if Book.area==25:targets.append([BOUTIQUE,DISPLAY_WINDOW,Vector2(392,422)])
	if Neighbours.STREETS.has(Book.area):
		targets.append([4,POST,POST+Vector2(0,30)])
	if Coach.FEET.has(Book.area):
		targets.append([STOP,Coach.sign_point(Book.area),Coach.FEET[Book.area]])
		morning=app.action(app.ui,"",_bus)
		morning.position=Vector2(16,(226 if Book.area==24 else 166) if Book.area in [17,24] and Book.hero.guide<3 and not Book.hero.guideHidden else 104)
	targets.append([12,Wildlife.WHITE,Wildlife.WHITE+Vector2(-74,0)])
	targets.append([13,Wildlife.CACHE,Wildlife.CACHE])
	targets.append([10,bank.PLOT,Vector2(389,1193)])
	targets.append([11,bank.FISH,Vector2(686,1566)])
	targets.append([1,BUBBLER,BUBBLER+Vector2(0,156)])
	targets.append([2,LIBRARY,LIBRARY+Vector2(0,148)])
	targets.append([3,BENCH,BENCH+Vector2(0,132)])
	var x=300+(Book.hero.day*173+Book.area*71)%639
	targets.append([5,Vector2(x,1124),Vector2(x,1124)])
	for side in [-1,1]:
		var cell=app.world.avenue.LANES[app.world.avenue.lane_id(side)]
		var col=[720,557,425,949][cell]
		var offset=Vector2(1280*side+col,303)
		targets.append([6+cell,offset,offset+Vector2(0,148)])
	hint=app.action(app.ui,"",stroll)
	hint.add_theme_font_size_override("font_size",17)
	hint.position=Vector2(17,559)
	if app.touch_mode():hint.position=Vector2(241,644)
	refresh()

func refresh():
	if not app or app.screen!="world":return
	if is_instance_valid(morning):
		if not Home.at_home():
			var next=-1
			for run in app.town.transit.departures(Book.area):
				if run[0]>=int(Book.hero.time):
					next=run[0]
					break
			morning.visible=next>=0 and (next<900 or Book.hero.time>=900)
			morning.text=Book.pick("校车  ","Bus  ")+Book.clock(maxi(0,next))+"  ›"
	if is_instance_valid(hint):
		hint.text=Book.pick("散步  ·  林荫道","Greenway") if carried()<0 else Book.pick("送信给 ","Mail for ")+Book.person(carried())
		hint.visible=not (app.touch_mode() and Book.pos.y>1140 and Book.hero.controlSize==2)

func _morning():
	if not Home.at_home():return
	if not Book.hero.house.floor:
		if Book.hero.day==0 and not props.has("unpacked"):_open(0)
		else:app.home_floor(1)
	elif not Home.today("breakfast"):app.breakfast()
	else:app.leave_room()

func _bus():
	if not Book.inside and Coach.FEET.has(Book.area) and not Coach.near(Book.area):
		approach(STOP)
	else:app.town.transit.bus(app.hud)

func carried() -> int:
	var who=int(props.get("misdelivered",-1))
	return who if who in range(25) else -1

func _shown(id:int) -> bool:
	if id==STOP:return not Book.inside and Coach.FEET.has(Book.area)
	if id==BOUTIQUE:return not Book.inside and Book.area==25
	if id in [12,13]:return Wildlife.mystery()==id-11
	if id==0:return not props.has("unpacked")
	if id==5:return carried()<0 and props.get("delivered",-1)!=Book.hero.day
	return true

func _nearest() -> int:
	var dist=124.0
	var best=-1
	for t in targets:
		if not _shown(t[0]):continue
		var gap=t[2].distance_to(Book.pos)
		if gap<dist and (t[0]!=STOP or Coach.near(Book.area)):
			dist=gap
			best=t[0]
	return best

func nearest() -> String:
	var id=_nearest()
	return "" if id<0 else label(id)

func use_nearest() -> bool:
	var id=_nearest()
	if id<0:return false
	_open(id)
	return true

func label(id:int) -> String:
	if id==STOP:return Book.pick("校车站","Bus stop")
	if id==BOUTIQUE:return Book.pick("衣帽店","Boutique")
	if id in [12,13]:return Book.pick("白鸟","White bird") if id==12 else Book.pick("松动的石板","Loose stone")
	return bank.name_of(id) if id>=10 else Book.word(NAMES[id])

func approach(id:int):
	if app.screen!="world":app.hud()
	if app.screen!="world":return
	for t in targets:
		if t[0]==id:
			app.world.walk_outside(t[2])
			intent=id
			return

func arrived():
	if intent<0:return
	var id=intent
	intent=-1
	for t in targets:
		if t[0]==id and Book.pos.distance_to(t[2])<96:
			_open(id)
			return

func tap(point:Vector2) -> bool:
	for t in targets:
		if not _shown(t[0]):continue
		if t[0]==STOP:
			if not Rect2(t[1]-Vector2(69,84),Vector2(138,176)).has_point(point):continue
			_bus()
			return true
		if t[1].distance_to(point)<(52 if t[0]==0 else 62):
			if t[0]!=0 and Book.pos.distance_to(t[2])>124:approach(t[0])
			else:_open(t[0])
			return true
	return false

func draw_box(w):
	if Book.hero.house.floor==0 and _shown(0):
		w.sparkle(BOX+Vector2(-6,-13),.89+.1*sin(w.elapsed*3.6))
		w.nameplate(BOX-Vector2(18,45),Book.pick("行李","Boxes"),true)

func draw(w):
	if not app:return
	bank.draw(w,w.scenery.Palette.outdoor_modulate(w.scenery.climate),Rect2(-w.position,Vector2(1280,720)))
	for t in targets:
		var p:Vector2=t[1]
		if not Rect2(-w.position-Vector2(95,100),Vector2(1470,920)).has_point(p):continue
		var id=t[0]
		if id in [12,13,STOP] or not _shown(id):continue
		if id==BOUTIQUE:
			w.nameplate(p-Vector2(0,60),label(id),true)
			w.sparkle(p+Vector2(52,-6),.7+.2*sin(w.elapsed*2))
			continue
		if id==4:
			w.draw_rect(Rect2(p+Vector2(-5,10),Vector2(10,36)),Color("54283a"))
			w.draw_rect(Rect2(p+Vector2(-3,14),Vector2(4,28)),Color("d98437"))
			w.draw_texture(flag_icon,p-Vector2(21,21))
		elif id==5:
			w.draw_texture(letter_icon,p-Vector2(21,21)+Vector2(0,roundf(4*sin(w.elapsed*2))))
		else:w.sparkle(p,.8+.2*sin(w.elapsed*2+id))
		if id in [4,5,10,11] or Book.pos.distance_to(t[2])<205:
			w.nameplate(p-Vector2(0,88 if id==10 else 31),label(id),true)

func stroll():
	var stack=app.panel(Book.pick("林荫道  ·  小镇来信","Greenway  ·  Town letters"),app.hud,920,457)
	app.text(stack,Book.pick("点方向牌就能沿街走，推摇杆可随时接管。穿过路灯去石泉接水、浇花，再往南到木桥喂锦鲤。","Tap an arrow to walk. Steer to take over. South of the lamps, fill your can, water flowers or feed koi by the bridge."),21,app.INK,true)
	var row=app.flow(stack)
	app.action(row,Book.pick("沿小路散步","Walk to the park"),_path,true)
	app.action(row,Book.pick("桥边喂鱼","Feed koi"),approach.bind(11))
	app.action(row,Book.pick("住家门牌","House numbers"),app.visits.street.bind(Book.area))
	if Book.area in [17,23,24]:app.action(row,Book.pick("坐校车","Bus"),_bus)
	if props.get("white_bird",0)==1:
		app.text(stack,Book.pick("旧车票  ·  校车站南边，数第三块松动的石板。","Old ticket  ·  Third loose stone south of the bus stop."),20,app.RED,true)
	if carried()>=0:
		_letter(stack,carried())
	elif _shown(5):
		app.text(stack,Book.pick("风刚卷走了邮差的一封信。去林荫道的石板路上找找吧。","A letter blew out of the mailbag. Look along the stone path."),21,app.TEAL,true)
	else:app.text(stack,Book.pick("今天的信已经送到了。","Today's letter made it home."),21,app.TEAL,true)

func _path():
	app.hud()
	app.world.walk_outside(Vector2(640,1100))

func _letter(stack,who:int):
	app.text(stack,Book.person(who)+"   ·   "+app.visits.address(who),21,app.RED,true)
	app.text(stack,Book.pick("亲手交还，或者从住家门牌找到信箱。","Hand it back in person or use the mailbox at the address."),20,app.TEAL,true)
	var row=app.flow(stack)
	app.action(row,Book.pick("找本人","Find them"),app.locate.bind(who))
	if Book.area==app.visits.district(who):app.action(row,Book.pick("去门口","Front door"),app.visits.door.bind(who))
	else:app.action(row,Book.pick("去这个街区","Go to their block"),app.change_area.bind(app.visits.district(who)))

func deliver(index:int,handed:bool):
	if carried()!=index or (not handed and (Book.inside or Book.area!=app.visits.district(index))):return
	props.erase("misdelivered")
	props.delivered=int(Book.hero.day)
	props.letters=props.get("letters",0)+1
	Transfer.record(index,Transfer.HELP)
	Book.hero.hearts[index]+=1
	Book.remember(index,Book.pick("我丢在林荫道的信，是你送回来的。","You returned my lost letter from the greenway."))
	Book.save()
	Music.chime(0)
	if handed:
		app.chat(index,Book.pick("连封口都没碰……谢谢。","Still sealed… Thanks.")+" "+Transfer.phrase(index,2),7)
	else:app.info(Book.person(index),Book.pick("信落进箱底。你从门口捡起一片枫叶，夹进了手账。","The envelope lands with a soft thud. You press a maple leaf into your journal."),app.hud)

func _open(id:int):
	if not _shown(id):return
	if id==STOP:
		_bus()
		return
	if id==BOUTIQUE:
		app.town.market.dressing_room(app.hud)
		return
	if id in [12,13]:
		Wildlife.find_secret(app)
		return
	if id>=10:
		bank.act(app,id)
		return
	if id==4:
		app.visits.street(Book.area)
		return
	if id==1:
		if not Book.hero.house.water:
			Book.hero.house.water=true
			Music.fx(1)
			Book.save()
		var body=app.panel(Book.pick("石泉  ·  水壶已满","Fountain  ·  Full can"),app.hud,810,296,true)
		app.text(body,Book.pick("凉水顺着壶嘴滴到鞋面上。石板路对面的花箱里，有几株向日葵。","A cold drop lands on your shoe. There are sunflowers across the path."),22,app.INK,true)
		app.action(app.flow(body),Book.pick("去看花箱","Visit planter"),approach.bind(10),true)
		return
	var title=Book.word(NAMES[id])
	var stack=app.panel(title,app.hud,964,331,true)
	var message=[
		["妹妹把你的转学单折成了一只青蛙。「别瞪我，跳三步就到学校啦。」摊开一看，背面写着「17 号柜」。","Your sister folded your transfer slip into a frog. “Three hops to school!” Locker 17 is written on the back."],
		["拧开黄铜水龙头，水凉得手指发麻。水壶正好空着。","Cold spring water tingles on your fingers. Your watering can is empty."],
		["书页里夹着一张没写名字的便条。昨天有人折起了同一页。","An unsigned note marks the page someone dog-eared yesterday."],
		["木头还留着一点太阳的温度。","The wooden bench is still warm."],["",""],REQUESTS[Book.hero.day%7],
		["栏杆下的小鱼会跟着手影游。","Minnows follow your shadow along the railing."],
		["摊主把碰伤的苹果放在篮子里。「带回去烤，刚好。」","The vendor sets aside bruised apples. “Perfect for baking.”"],
		["训练场里传来一阵哨声。谁还没收队？","A whistle carries across the track. Who is still practicing?"],
		["水声很响。靠近一点，还能听见藏在落叶下的蛙鸣。","You hear frogs under the leaves between the rushes of the falls."]
	]
	app.text(stack,Book.word(message[id]),22,app.INK,true)
	var row=app.flow(stack)
	if id==0:
		props.unpacked=1
		Home.add(5)
		app.text(stack,Book.pick("书包里还有一颗苹果。楼下传来煎锅的声音。","You find an apple in your bag. A skillet sizzles downstairs."),19,app.TEAL,true)
		app.action(row,Book.pick("下楼","Downstairs"),app.home_floor.bind(1),true)
	elif id==5:
		props.misdelivered=(int(Book.hero.day)*7+1)%25
		_letter(stack,carried())
	elif id==8:
		app.action(row,Book.pick("去训练场","Visit the court"),app.change_area.bind(18),true)
	else:
		var label=Book.pick(["","装满水壶","读一章","坐一会儿","","","看鱼","带走苹果","", "听一会儿"][id],["","Refill","Read a chapter","Sit awhile","","","Watch fish","Take an apple","","Listen"][id])
		app.action(row,label,_rest.bind(id),true).disabled=props.get("trail"+str(id),-1)==Book.hero.day
	Book.save()

func _rest(id:int):
	var key="trail"+str(id)
	if props.get(key,-1)==Book.hero.day:return
	props[key]=int(Book.hero.day)
	if id==1:Book.hero.house.water=true
	elif id==7:Home.add(5)
	elif id==2:Book.hero.study+=1
	elif id==3:Book.hero.energy=mini(100,Book.hero.energy+10)
	else:Book.hero.mood=mini(100,Book.hero.mood+5)
	app.elapse(2 if id in [1,7] else 10)
