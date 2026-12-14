extends RefCounted

const Shift=preload("res://game/town_shift.gd")

# Stock IDs 0–3 are the same gift counters as the social menu.
# Each shop also sells its own portable meal. Times include the five-minute checkout.
const STORES={
	25:[540,1260,0], 30:[420,1140,1], 32:[600,1320,2],
	26:[720,1320,3], 31:[480,1200,4], 33:[660,1260,5]
}
# Name, price, energy, mood
const FOOD=[
	["柚子冰茶","Citrus iced tea",4,10,9],
	["枫糖面包卷","Maple bun",5,24,4],
	["双层芝士堡","Double cheeseburger",9,44,6],
	["焦糖爆米花","Caramel corn",6,12,20],
	["南瓜浓汤","Pumpkin soup",7,32,9],
	["星星汽水","Star soda",5,16,12]
]
# Name, price, coat dye, accessory. Matching set bonuses use the same index as the job.
const SETS=[
	["旧书店 · 蓝莓发夹","Blueberry clips",26,2,1],
	["小苍兰 · 常青发带","Evergreen band",28,0,2],
	["暖烤炉 · 蜂蜜针织帽","Honey beanie",32,3,3],
	["公路餐厅 · 红莓发带","Cranberry band",30,1,2]
]

var app
var fitting=preload("res://game/boutique.gd").new()
var state:Dictionary:
	get:return app.hero.town

func servings() -> int:
	var total=0
	for amount in state.food:total+=amount
	return total

func counter(row,area:int):
	var open=_open(area)
	app.action(row,app.local("逛店","Shop") if open else app.local("查看橱窗","Window shop"),shop.bind(area),open)

func _open(area:int) -> bool:
	return app.hero.time>=STORES[area][0] and app.hero.time+5<=STORES[area][1]

func _discount() -> int:
	return int(state.rep>=10)

func _price(item:int) -> int:
	if item<4:return (3 if item==0 else 5)-_discount()
	if item<10:return FOOD[item-4][2]-_discount()
	return SETS[item-10][2]-5*_discount()

func _count(item:int) -> int:
	if item==0:return app.hero.gifts
	if item<4:return app.hero.presents[item-1]
	if item<10:return state.food[item-4]
	return int(state.clothes[item-10])

func _name(item:int) -> String:
	if item<4:return Book.word(app.db.gifts[item])
	return Book.word(FOOD[item-4] if item<10 else SETS[item-10])

func _stock(area:int) -> Array:
	var stock=[STORES[area][2]+4]
	if area in [25,30,32]:stock.append(0)
	if area==25:stock.append_array([1,2,3,10,11,12,13])
	return stock

func _effects(i:int) -> String:
	return app.local("体力 +%d   心情 +%d","Energy +%d   Mood +%d")%[FOOD[i][3],FOOD[i][4]]

func _perk(i:int) -> String:
	var roles=Book.word(app.town.jobs.ROLES[i])
	if i==2:roles+=app.local(" / 咖啡店"," / Café")
	if i==3:roles+=app.local(" / 便利店"," / Mini-mart")
	return roles+app.local(" · 穿着上班 +$2"," · matching shift +$2")

func matches(job:int) -> bool:
	var set_id=2 if job==Shift.CAFE else 3 if job==Shift.MART else job
	return worn()==set_id

func shop(area:int,notice:String=""):
	if area!=Book.area or not STORES.has(area):return
	var stock=STORES[area]
	var body=app.panel(Book.place(area)+"   /   "+app.local("今日货架","On the shelf")+"   $%d"%app.hero.money,app.activities,1040,635)
	var top=app.town.row(body)
	app.town.site(top,area)
	var details=app.column(top)
	var times="%s – %s    ·    %s"%[Book.clock(stock[0]),Book.clock(stock[1]),Book.clock(app.hero.time)]
	var hours=app.local("结账 5 分钟","5 min to check out") if _open(area) else app.local("暂停结账","Checkout closed")
	app.text(details,times+"    "+hours,21,app.TEAL,true)
	app.text(details,app.local("熟客价已生效，食品和礼物省 $1，工作装省 $5。","Local prices applied. Save $1 on food and gifts, $5 on work outfits.") if _discount() else app.local("声望达到 10，食品和礼物减 $1，工作装减 $5。","At 10 reputation, save $1 on food and gifts, $5 on work outfits."),19,app.INK,true)
	if not notice.is_empty():app.text(body,notice,21,app.RED,true)
	var lines=app.flow(body)
	app.action(lines,app.local("随身餐袋","Snacks")+" × %d"%servings(),pantry)
	var job=Shift.at_site(area)
	if job>=0:app.town.jobs.counter(lines,job)
	if area==25:
		app.action(lines,app.local("衣帽店 · 试穿","Boutique · Try on"),dressing_room.bind(shop.bind(25)),true)
		app.action(lines,app.local("工作装","Work outfits"),closet)
	app.text(body,app.local("食品可以带走，随时从背包取用。","Take food to go. Eat it from your bag."),18,app.TEAL,true)
	for item in _stock(area):
		var row=app.town.row(body)
		var label=_name(item)
		if item>=10:label="◆  "+label
		var name_tag=app.text(row,label,21)
		name_tag.custom_minimum_size.x=247
		if item>=10:name_tag.add_theme_color_override("font_color",Color(app.db.coats[SETS[item-10][3]]).darkened(.28))
		var benefit=app.local("可以送人","Gift") if item else app.local("送礼或恢复 15 体力","Gift or +15 energy")
		if item>=10:benefit=_perk(item-10)
		elif item>=4:benefit=_effects(item-4)
		app.text(row,benefit,18,app.TEAL,true)
		var owned=_count(item)
		if item>=10 and owned:
			app.action(row,app.local("穿上","Wear"),_wear.bind(item-10))
		else:
			if item<10:app.text(row,"× %d"%owned,20)
			var cost=_price(item)
			var buy=app.action(row,app.local("购买","Buy")+"  $%d"%cost,_buy.bind(area,item))
			buy.disabled=not _open(area) or app.hero.money<cost or owned>=99
			buy.custom_minimum_size.x=134

func _buy(area:int,item:int):
	if Book.area!=area or not STORES.has(area) or item not in _stock(area) or not _open(area):return
	var limit=1 if item>=10 else 99
	if _count(item)>=limit or not app.town.pay(_price(item)):return
	if item==0:app.hero.gifts+=1
	elif item<4:app.hero.presents[item-1]+=1
	elif item<10:state.food[item-4]+=1
	else:state.clothes[item-10]=true
	if app.town.finish(5):
		shop(area,app.local("已买下 %s   −$%d","Purchased %s   −$%d")%[_name(item),_price(item)])

func pantry(notice:String=""):
	var body=app.panel(app.local("随身餐袋","Snack bag"),app.bag,964,585)
	app.text(body,app.local("体力 %d / 100     心情 %d / 100     ·     用餐 5 分钟","Energy %d / 100     Mood %d / 100     ·     5 min to eat")%[app.hero.energy,app.hero.mood],22,app.TEAL,true)
	if not notice.is_empty():app.text(body,notice,20,app.RED,true)
	if servings()==0:app.text(body,app.local("带份点心去上课吧。点店名查看路程。","Pack a snack before class. Tap a shop to check the trip."),20,app.INK,true)
	for area in STORES:
		var i=STORES[area][2]
		var line=app.town.row(body)
		var count=state.food[i]
		app.text(line,"%s × %d"%[Book.word(FOOD[i]),count],21).custom_minimum_size.x=258
		app.text(line,_effects(i),19,app.TEAL,true)
		if count>0:
			app.action(line,app.local("吃一份","Eat one"),_eat.bind(i),true).disabled=app.hero.time+5>1439 or (app.hero.energy>=100 and app.hero.mood>=100)
		else:
			app.action(line,Book.place(area),app.town.transit.route.bind(area,pantry))

func _eat(i:int):
	if state.food[i]<1 or app.hero.time+5>1439 or (app.hero.energy>=100 and app.hero.mood>=100):return
	state.food[i]-=1
	app.hero.energy=mini(100,app.hero.energy+FOOD[i][3])
	app.hero.mood=mini(100,app.hero.mood+FOOD[i][4])
	if app.town.finish(5):pantry(app.local("刚吃了","Finished")+" · "+Book.word(FOOD[i]))

# Home's wardrobe can override the look. Don't award tips or overwrite a newer home outfit.
func worn() -> int:
	var i=state.wear
	if i<0 or app.hero.house.outfit!=0:return -1
	if app.hero.look.coat!=SETS[i][3] or app.hero.look.extra!=SETS[i][4]:return -1
	return i

func boutique():
	dressing_room(app.wardrobe if app.Home.at_home() else app.bag)

func dressing_room(back:Callable):
	fitting.open(app,back)

# Read the underlying everyday colors without mutating the character on preview.
func casual_look() -> Dictionary:
	var look=app.hero.look.duplicate()
	var i=state.wear
	if i>=0 and state.casual.size()>=3:
		if look.coat==SETS[i][3]:look.coat=state.casual[0]
		if look.extra==SETS[i][4]:look.extra=state.casual[1]
	return look

func closet():
	var body=app.panel(app.local("我的工作装","Work outfits"),app.bag,1020,604)
	var row=app.town.row(body,24)
	app.photo(row,app.world.hero_texture(0,0),Vector2(229,318))
	var side=app.column(row)
	var selected=worn()
	app.text(side,app.local("买下的搭配可以反复换穿。商业街出售四套工作装。","Main St sells four work outfits. Change into any set you own."),20,app.TEAL,true)
	for i in SETS.size():
		var line=app.town.row(side)
		var words=app.column(line)
		app.text(words,Book.word(SETS[i]),21,Color(app.db.coats[SETS[i][3]]).darkened(.28))
		app.text(words,_perk(i),18,app.TEAL,true)
		if state.clothes[i]:
			app.action(line,app.local("已穿","Wearing") if selected==i else app.local("换上","Wear"),_wear.bind(i),selected==i)
		else:
			app.action(line,app.local("未购买","Not owned")+"  $%d"%_price(i+10),app.town.transit.route.bind(25,closet))
	if selected>=0:app.action(side,app.local("换回原来那套","Restore previous outfit"),_wear.bind(-1))
	app.action(body,app.local("日常穿搭 · 上衣、书包和鞋","Everyday tops, bags and shoes"),dressing_room.bind(closet))
	if Book.area==25:app.action(body,app.local("回商业街选购","Shop on Main St"),shop.bind(25))

func _wear(i:int):
	var hero=app.hero
	if i< -1 or i>=SETS.size():return
	if i<0:
		if worn()<0:return
		hero.look.merge(casual_look(),true)
		hero.house.outfit=state.casual[2]
		state.casual=[]
	else:
		if not state.clothes[i]:return
		if worn()<0:
			var everyday=casual_look()
			state.casual=[everyday.coat,everyday.extra,hero.house.outfit]
		hero.look.coat=SETS[i][3]
		hero.look.extra=SETS[i][4]
		hero.house.outfit=0
	state.wear=i
	Book.save()
	app.world.queue_redraw()
	closet()

func savings():
	var body=app.panel(app.local("零钱罐","Savings tin"),app.bag,904,538)
	var slip=app.town.card(body)
	app.text(slip,app.local("身上 $%d    /    已存 $%d","Cash $%d    /    Saved $%d")%[app.hero.money,state.savings],27,app.RED,true)
	app.text(slip,app.local("累计工资 $%d    本地商店与驾校支出 $%d","Wages to date $%d    Town shops & driving school $%d")%[state.earned,state.spent],20,app.INK,true)
	var row=app.flow(body)
	for amount in [10,50]:
		app.action(row,app.local("存入","Save")+" $%d"%amount,_transfer.bind(amount)).disabled=app.hero.money<amount or state.savings+amount>1000000000
		app.action(row,app.local("取出","Take")+" $%d"%amount,_transfer.bind(-amount)).disabled=state.savings<amount
	app.action(row,app.local("全部取出","Take all"),_transfer.bind(-state.savings)).disabled=state.savings==0
	app.action(body,("✓  " if state.auto_save else "○  ")+app.local("每次发薪自动存入四分之一（向下取整）","Save a quarter of each paycheck (rounded down)"),_toggle_saving,state.auto_save)
	if not state.car:
		var cost=app.town.transit.CAR_PRICE
		app.text(body,app.local("存车款   $%d / $%d    ·    买车前记得先取钱。","Car fund   $%d / $%d    ·    Withdraw before buying.")%[mini(cost,state.savings),cost],21,app.TEAL,true)
		var bar=ProgressBar.new()
		bar.max_value=cost
		bar.value=mini(cost,state.savings)
		bar.custom_minimum_size.y=26
		bar.show_percentage=false
		bar.add_theme_stylebox_override("background",app.skin(Color("f5d492")))
		bar.add_theme_stylebox_override("fill",app.skin(app.TEAL))
		body.add_child(bar)

func _toggle_saving():
	state.auto_save=not state.auto_save
	Book.save()
	savings()

func _transfer(amount:int):
	if app.hero.money<amount or state.savings+amount<0 or state.savings+amount>1000000000:return
	app.hero.money-=amount
	state.savings+=amount
	Book.save()
	savings()
