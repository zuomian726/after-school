extends RefCounted

const Pixels=preload("res://game/corner_shop_pixels.gd")

# Stable gift IDs. Each shelf runs from sweets to curios in the same order.
const SHELVES=[["零钱零食铺","Pocket picks"],["怪趣杂货","Oddities"],["工资限定","Payday specials"]]
const TASTES=[["甜食","Sweets"],["运动","Sports"],["手作","Art"],["音乐","Music"],["花草","Plants"],["怪玩具","Pranks"]]
const GOODS=[
	["枫糖棒","Maple pop",1,"最后一口藏着一粒盐。","A grain of salt hides in the last bite."],
	["幸运球带","Lucky band",3,"内侧绣着一颗歪歪的小星。","A crooked star stitched inside."],
	["云朵橡皮","Cloud eraser",2,"擦下来的碎屑像一场小雪。","Leaves a tiny snowstorm on the page."],
	["铁皮口笛","Tin whistle",4,"只会吹出放学铃的前三个音。","Plays the first three notes of the school bell."],
	["薄荷种子","Mint seeds",2,"纸袋背面印了窗台种植图。","A windowsill garden guide on the back."],
	["假牙软糖","Fang chews",3,"笑一下，露出两颗葡萄味尖牙。","Smile to show two grape-flavored fangs."],
	["倒走布丁","Time flan",9,"翻过来，焦糖钟就倒着走。","Flip it and the caramel clock ticks backwards."],
	["弹簧篮球","Bounce ball",16,"弹起来会发出鸭子叫声。","Quacks on every bounce."],
	["隐形墨水","Ghost ink",12,"写完的字在台灯下才肯露面。","The letters only come out under a desk lamp."],
	["青蛙卡带","Frog tape",18,"正面是蛙鸣，背面是雨声。","Frogs on side A, rain on side B."],
	["瞌睡仙人掌","Nap cactus",15,"太阳一落山就垂下两只耳朵。","Both ears droop at sunset."],
	["尖叫土豆","Yell spud",21,"捏一下，它替你喊放假了。","Squeeze it to hear “School’s out!”"],
	["月球蛋糕","Moon cake",96,"每一座环形山都填满海盐奶油。","Salted cream in every crater."],
	["九号金鞋","Gold kicks",150,"鞋底刻着老球馆的木地板纹。","The old gym floor is etched into the soles."],
	["极光相机","Sky camera",240,"照片边缘会浮出一圈极光。","A ribbon of northern lights frames each print."],
	["星轨唱机","Star player",320,"唱针沿着银河走完一整圈。","The needle traces the Milky Way."],
	["瓶中四季","Season jar",180,"小树每天换四次叶子。","The tiny tree changes leaves four times a day."],
	["外星猫钟","Alien clock",420,"每天清晨用外星语喵三声。","Meows three times in Martian at dawn."]
]
const CLASS_TASTES=[
	[0,5],[1,4],[0,3],[4,5],[2,0],[2,3],[1,2],[2,5],[5,4],[1,0],
	[4,3],[0,5],[2,1],[3,0],[1,5],[4,2],[1,3],[2,0],[4,5],[3,1],
	[3,4],[2,3],[5,1],[2,4],[4,0]]
const JOB_LIKES=[4,3,2,0,5,0,3,2,1,5,2,1]
const KIN_TASTES=[[1,5],[0,3],[5,4]]

var _owner:WeakRef
var app:
	get:return _owner.get_ref()

func setup(owner):
	_owner=weakref(owner)

static func fresh() -> Dictionary:
	var stock=[]
	stock.resize(GOODS.size())
	stock.fill(0)
	return {"stock":stock,"given":{},"offers":{}}

static func valid(v) -> bool:
	if not v is Dictionary or v.size()!=3 or not v.get("stock") is Array or v.stock.size()!=GOODS.size():return false
	for n in v.stock:
		if not n is int or n<0 or n>99:return false
	for field in ["given","offers"]:
		var first=25 if field=="given" else 0
		if not v.get(field) is Dictionary or v[field].size()>88-first:return false
		for key in v[field]:
			if not key is String or not key.is_valid_int() or str(int(key))!=key or int(key) not in range(first,88):return false
			if not v[field][key] is int or v[field][key]<0 or v[field][key]>100000:return false
	return true

static func count(item:int) -> int:
	if item<0 or item>=GOODS.size() or not Book.hero.has("corner"):return 0
	return Book.hero.corner.stock[item]

static func tastes(who:int) -> Array:
	if who<25:return CLASS_TASTES[who]
	if who>=85:return KIN_TASTES[who-85]
	var role=(who-25)%12
	var liked=JOB_LIKES[role]
	var offset=1+(role+floori((who-25)/12.0))%5
	return [liked,(liked+offset)%6]

static func rating(who:int,item:int) -> int:
	var pair=tastes(who)
	return 3 if item%6==pair[0] else -2 if item%6==pair[1] else 1

static func given(who:int) -> bool:
	if who<25:return Book.hero.gifted[who]==Book.hero.day
	return Book.hero.get("corner",{}).get("given",{}).get(str(who),-1)==Book.hero.day

static func reply(who:int,item:int) -> String:
	var score=rating(who,item)
	if score<0:return Book.pick("谢谢你想着我，不过我不太喜欢%s。","Thanks for thinking of me, but I don’t like %s.")%Book.word(TASTES[item%6])
	if score==1:return Book.pick("给我的？我收好啦。","For me? I’ll keep it safe.")
	if who==85:return Book.pick("明天带去球馆，给小队员们瞧瞧！","I’ll show the team at the gym tomorrow!")
	if who==86:return Book.pick("来，分一半给你。我们一起尝。","Here, half for you. Let’s try it together.")
	if who==87:return Book.pick("嘘，今晚一起偷偷逗爸爸！","Shh! Let’s prank Dad tonight!")
	return Book.pick("你还记得我喜欢%s！我一直想要这个。","You remembered I love %s! I’ve wanted one for ages.")%Book.word(TASTES[item%6])

static func options(owner,stack,who:int,submit:Callable):
	var pair=tastes(who)
	owner.text(stack,Book.pick("便利店礼物  ·  喜欢 %s  /  不喜欢 %s","Corner gifts  ·  Likes %s  /  Dislikes %s")%[Book.word(TASTES[pair[0]]),Book.word(TASTES[pair[1]])],20,owner.TEAL,true)
	var row=owner.flow(stack)
	for item in GOODS.size():
		if count(item)<1:continue
		var score=rating(who,item)
		var mark=Book.pick("喜欢","Likes") if score==3 else Book.pick("不喜欢","Dislikes") if score<0 else Book.pick("一般","Neutral")
		owner.action(row,"%s ×%d · %s"%[Book.word(GOODS[item]),count(item),mark],submit.bind(item),score==3)
	if not row.get_child_count():owner.text(stack,Book.pick("去商业街的便利店挑件礼物吧。","Find gifts at the Main St corner shop."),19,owner.INK,true)

# Called after the conversation or family calendar has checked availability.
static func present(who:int,item:int,birthday:bool) -> String:
	if who not in range(88) or count(item)<1 or given(who):return ""
	var h=Book.hero
	var points=rating(who,item)
	if birthday and points>0:points*=2
	h.corner.stock[item]-=1
	if who<25:
		h.gifted[who]=int(h.day)
		h.lastGift[who]=-1 # The four original gift IDs index db.gifts directly.
		h.hearts[who]=maxi(0,h.hearts[who]+points)
		if birthday:
			h.birthdayGift[who]=-1
			if points>0:h.trust[who]+=1
	else:
		h.corner.given[str(who)]=int(h.day)
		var levels=h.familiarity if who<85 else h.family
		var slot=who-25 if who<85 else who-85
		levels[slot]=maxi(0,levels[slot]+points)
	var before=Book.Feelings.points(who)
	Book.Feelings.spent(who,points*5,Book.Feelings.GIFT if points>0 else Book.Feelings.DISTANCE)
	var delta=Book.Feelings.points(who)-before
	var receipt=Book.word(GOODS[item])+"  ♥ %+.1f"%(delta/10.0)
	Book.remember(who,(Book.pick("生日礼物 · ","Birthday gift · ") if birthday else Book.pick("礼物 · ","Gift · "))+receipt)
	return receipt

func open():
	_shelf(0)

func _block(item:int) -> String:
	if Book.area!=25 or item not in range(GOODS.size()):return Book.pick("请到商业街","Visit Main St")
	var h=Book.hero
	var price=GOODS[item][2]
	if h.time<540 or h.time+5>1260:return Book.pick("暂停结账","Till closed")
	if count(item)>=99:return Book.pick("已满","Bag full")
	if item>=12 and h.town.earned<price:return Book.pick("工资还差 $%d","Earn $%d more")%(price-h.town.earned)
	if h.money<price:return Book.pick("现金还差 $%d","Need $%d more")%(price-h.money)
	if h.town.spent+price>1000000000:return Book.pick("消费已达上限","Spending limit reached")
	return ""

func _buy(item:int,panel:Control):
	if not is_instance_valid(panel) or panel!=app.panel_root or not panel.is_inside_tree() or _block(item):return
	if not app.town.pay(GOODS[item][2]):return
	if not Book.hero.has("corner"):Book.hero.corner=fresh()
	Book.hero.corner.stock[item]+=1
	if app.town.finish(5):_shelf(item,Book.pick("已装入礼物袋","Added to gift bag"))

func _shelf(selected:int,notice:String=""):
	if Book.area!=25:return
	var h=Book.hero
	var title=Book.pick("商业街 · 便利店","Main St · Corner shop")+"    $%d    "%h.money+Book.clock(h.time)
	var body=app.panel(title,app.activities,1152,674)
	var tabs=app.flow(body)
	for i in 3:
		app.action(tabs,Book.word(SHELVES[i]),_shelf.bind(i*6),selected in range(i*6,i*6+6))
	app.action(tabs,Book.pick("礼物袋","Gift bag"),_bag.bind(_shelf.bind(selected)))
	app.action(tabs,Book.pick("兼职表","Jobs"),app.town.jobs.board.bind(_shelf.bind(selected)))
	var rack=Pixels.new()
	rack.name="CornerShelf"
	rack.custom_minimum_size.y=220
	body.add_child(rack)
	var row=app.town.row(rack,8)
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.offset_left=12
	row.offset_right=-12
	row.offset_top=33
	row.offset_bottom=-32
	var start=selected-selected%6
	for item in range(start,start+6):
		var label="%s\n$%d  ·  ×%d"%[Book.word(GOODS[item]),GOODS[item][2],count(item)]
		var btn=app.action(row,label,_shelf.bind(item),selected==item)
		btn.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		btn.add_theme_font_size_override("font_size",18)
		btn.icon=Pixels.icon(item,8)
		btn.vertical_icon_alignment=VERTICAL_ALIGNMENT_TOP
		btn.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var info=app.town.card(body)
	var line=app.town.row(info)
	var details=app.column(line)
	var product=GOODS[selected]
	var caption="%s   ·   %s    ×%d    %s"%[Book.word(product),Book.word(TASTES[selected%6]),count(selected),notice]
	app.text(details,caption,22,app.RED,true)
	app.text(details,product[3+Book.locale],20,app.INK,true)
	var reason=_block(selected)
	var buy=app.action(line,reason if reason else Book.pick("买一件","Buy one")+"  $%d"%product[2],_buy.bind(selected,app.panel_root),reason.is_empty())
	buy.custom_minimum_size.x=194
	buy.disabled=not reason.is_empty()
	app.text(body,Book.pick("09:00–21:00  ·  结账 5 分钟  ·  见面送礼，每人每天一件。","09:00–21:00  ·  Checkout takes 5 min  ·  Give one gift per person per day in person."),19,app.TEAL,true)
	app.text(body,Book.pick("累计工资 $%d。去花店或广场便利店打工，累计工资达到标价后可用现金购买限定品。","Wages earned $%d. Work at the florist or Square mini-mart. Earn the sticker price to unlock a special, then pay in cash.")%h.town.earned,19,app.INK,true)

func bag():
	_bag(app.bag)

func _bag(back:Callable):
	var body=app.panel(Book.pick("便利店 · 礼物袋","Corner shop · Gift bag"),back,994,620)
	app.text(body,Book.pick("当面聊天时展开互动送礼，家人可在客厅收礼。喜欢的礼物增加好感，不喜欢的会扣好感。","Open More actions in person to give a gift. Give family gifts downstairs. Likes raise affection and dislikes lower it."),21,app.TEAL,true)
	var total=0
	for item in GOODS.size():
		if count(item)<1:continue
		total+=count(item)
		var row=app.town.row(body)
		app.photo(row,Pixels.icon(item,6),Vector2(60,60))
		app.text(row,"%s ×%d   ·   %s"%[Book.word(GOODS[item]),count(item),Book.word(TASTES[item%6])],21,app.INK,true)
		app.text(row,GOODS[item][3+Book.locale],18,app.TEAL,true)
	if total==0:app.text(body,Book.pick("礼物袋空空的。商业街有 $1 起的小礼物。","Your bag is empty. Main St gifts start at $1."),21,app.RED,true)
	if Book.area==25:app.action(body,Book.pick("去便利店","Shop for gifts"),open,true)
	else:app.action(body,Book.place(25),app.town.transit.route.bind(25,bag))

# Optional in-world gifts. Roll once per person and game day, never per frame.
var _offer:HBoxContainer
var _next_check=0
var _expires=0.0
var _giver=-1

func _near(who:int) -> bool:
	var w=app.world
	if not w.life.actors.has(who) or w.person_pos(who).distance_to(Book.pos)>165:return false
	if who>=85:return who-85 in w.relatives()
	return who in w.neighbors and not app.Attitude.wary(who) and w.schedule.current[who].task not in [0,1,2,9,12]

func _available() -> bool:
	return app.encounters.offer<0 and app.encounters._quiet()

func _dismiss():
	if is_instance_valid(_offer):
		_offer.hide()
		_offer.queue_free()
	_offer=null
	_giver=-1

func _live() -> bool:
	if not is_instance_valid(_offer) or not _offer.is_inside_tree() or not _available():return false
	if not is_same(_offer.get_meta("owner"),Book.hero) or Book.hero.corner.offers.get(str(_giver),-1)!=Book.hero.day:return false
	return app.world.life.clock<_expires and _near(_giver) and Book.Feelings.value(_giver)>=2

func _take(item:int,token:HBoxContainer):
	if token!=_offer or not _live() or count(item)>=99:return
	var who=_giver
	_dismiss()
	Book.hero.corner.stock[item]+=1
	var line=Book.pick("送给你","Gave you ")+Book.word(GOODS[item])
	Book.remember(who,line)
	app.world.life.react(who,11)
	if not Book.save():line+=Book.pick(" · 请重试存档"," · Retry saving")
	app.info(Book.Feelings.label(who)+"  ·  +1",line+"   ×%d"%count(item),app.hud)

func tick():
	if _giver>=0:
		if not _live():_dismiss()
		return
	_next_check+=1
	if _next_check<18:return
	_next_check=0
	if not _available():return
	var h=Book.hero
	var offers=h.corner.offers
	for day in offers.values():
		if h.day-day<3:return
	var people=app.world.neighbors.duplicate()
	for kin in app.world.relatives():people.append(85+kin)
	for who in people:
		if h.day-offers.get(str(who),-7)<7 or Book.Feelings.value(who)<2 or not _near(who):continue
		var last=h.gifted[who] if who<25 else h.corner.given.get(str(who),-1)
		var thanks=last>=0 and h.day-last in [1,2]
		var roll=posmod(hash([h.encounters.seed,int(h.day),who]),100)
		if roll>=(60 if thanks else 12):continue
		var item=tastes(who)[0]+(6 if thanks and roll<15 else 0)
		if count(item)>=99:continue
		offers[str(who)]=int(h.day)
		Book.save()
		_giver=who
		_expires=app.world.life.clock+14.0
		_offer=app.town.row(app.ui,10)
		_offer.name="CornerOffer"
		_offer.set_meta("owner",h)
		_offer.position=Vector2(324,147)
		var title=Book.Feelings.label(who)+(" · ")+Book.word(GOODS[item])
		title+=Book.pick(" · 收下回礼"," · Accept thanks") if thanks else Book.pick(" · 收下"," · Accept")
		var btn=app.action(_offer,title,_take.bind(item,_offer),true)
		btn.icon=Pixels.icon(item,4)
		app.action(_offer,Book.pick("婉拒","Pass"),_dismiss)
		return
