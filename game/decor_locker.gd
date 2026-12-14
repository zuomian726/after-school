extends RefCounted

const Art=preload("res://game/decor_pixels.gd")
const PRICES=[12,26]
const PANTRY=[5,6,12]
const STICKER_HINTS=[
	["随柜附赠","Included"],["随柜附赠","Included"],
	["喂鱼三天","Feed fish on 3 days"],["回信一次","Post a reply"],["记录一季星空","Log one season"],
	["回信三次","Post 3 replies"],["拆开一个时间盒","Open a capsule"],["完成毕业典礼","Graduate"]
]
var app
var d:
	get:return app.decor
var s:Dictionary:
	get:return app.hero.interiors

func used() -> int:
	var total=s.sealed.size()
	for n in s.stock:total+=n
	return total

func _cap() -> int:
	return d.CAPACITY[s.level]

func _ready_count() -> int:
	var count=0
	for c in s.sealed:
		if app.hero.day>=c[2]:count+=1
	return count

func _paint(tile:Control):
	var origin=Vector2((tile.size.x-104)*.5,8)
	Art.door(tile,Rect2(origin,Vector2(104,416)),s.door,s.stickers,d.post.unread()>0,0)

func home():
	if not d.accessible():return
	var title=app.local("校友箱 · 17 号柜","Alumni box · Locker 17") if Book.today.grade==4 else app.local("蓝色储物柜 · 17 号","Locker 17")
	var body=app.panel(title+"    /    $%d"%app.hero.money,app.hud,958,612)
	var strip=d.row(body,28)
	d.canvas(strip,Vector2(168,437),_paint)
	var menu=app.column(strip)
	app.text(menu,app.local("已放 %d / %d 件    ·    封存 %d / 3 件","%d / %d stored    ·    %d / 3 sealed")%[used(),_cap(),s.sealed.size()],23,app.RED,true)
	var fresh=d.post.unread()
	app.action(menu,app.local("收信与回信","Letters")+"   ·   "+app.local("未读 %d","Unread %d")%fresh,d.post.inbox,fresh>0)
	app.action(menu,app.local("存放和取出","Store & retrieve"),inventory)
	app.action(menu,app.local("时间盒","Time capsules")+"   ·   "+app.local("可开启 %d","Ready %d")%_ready_count(),capsules,_ready_count()>0)
	app.action(menu,app.local("柜门配色与贴纸","Paint & stickers"),style)
	if s.level<2:app.action(menu,app.local("加装隔板","Add a shelf")+"   $%d"%PRICES[s.level],upgrade)
	if Book.today.grade==4:app.text(menu,app.local("钥匙留给了你。回校或在阁楼都能打开同一只校友箱。","Keep your key. This box opens both at school and in the attic."),19,app.TEAL,true)
	else:app.text(menu,app.local("把一件礼物封给未来的自己吧。毕业后可以从卧室取回柜里的物品。","Seal a gift for your future self. After graduation, your things are also available in your bedroom."),19,app.TEAL,true)

func upgrade():
	if s.level>=2:return
	var body=app.panel(app.local("加装一层隔板","Fit another shelf"),home,834,345)
	app.text(body,app.local("容量从 %d 件增加到 %d 件，已有物品和时间盒都会保留。","Capacity increases from %d to %d. All contents and capsules stay in place.")%[_cap(),d.CAPACITY[s.level+1]],21,app.TEAL,true)
	var cost=PRICES[s.level]
	app.action(body,app.local("安装 · 10 分钟","Install · 10 min")+"   $%d"%cost,_upgrade.bind(s.level),true).disabled=app.hero.money<cost or app.hero.time+10>1439

func _upgrade(level:int):
	if not d.accessible() or s.level!=level or level>=2 or app.hero.time+10>1439:return
	var cost=PRICES[level]
	if app.hero.money<cost:return
	app.hero.money-=cost
	s.level+=1
	if d.finish(10):home()

# IDs 0–3 use the social inventory, 4–6 the home pantry, 7–12 the six town meals.
func _town_ok() -> bool:
	return app.hero.has("town") and app.get("town")!=null

func _item(i:int) -> String:
	if i<4:return Book.word(app.db.gifts[i])
	if i<7:return app.Home.name_of(PANTRY[i-4])
	if _town_ok():return Book.word(app.town.market.FOOD[i-7])
	return app.local("外带食品","Takeaway")+" "+str(i-6)

func _bag(i:int) -> int:
	if i==0:return int(app.hero.gifts)
	if i<4:return int(app.hero.presents[i-1])
	if i<7:return app.Home.count(PANTRY[i-4])
	return app.hero.town.food[i-7] if _town_ok() else 0

func _carry(i:int,delta:int):
	if i==0:app.hero.gifts+=delta
	elif i<4:app.hero.presents[i-1]+=delta
	elif i<7:app.Home.add(PANTRY[i-4],delta)
	else:app.hero.town.food[i-7]+=delta

func _limit(i:int) -> int:
	if i>=7:return 99 if _town_ok() else 0
	return 1000000

func inventory(tab:int=0):
	if not d.accessible():return
	var body=app.panel(app.local("收纳","Storage")+"    %d / %d"%[used(),_cap()],home,1002,629)
	var row=app.flow(body)
	for i in 3:
		if i==2 and not _town_ok():continue
		app.action(row,app.local(["礼物","家常点心","小镇餐袋"][i],["Gifts","From home","Takeaway"][i]),inventory.bind(i),tab==i)
	app.action(row,app.local("时间盒","Capsules"),capsules)
	app.text(body,app.local("存放会从背包移走。封存的物品占一格，开盒后放回柜内。","Deposits leave your bag. Sealed items still use a space and return to storage when opened."),19,app.TEAL,true)
	for i in [range(4),range(4,7),range(7,13)][tab]:
		var line=d.row(body,10)
		var n=_bag(i)
		var stored=s.stock[i]
		app.text(line,_item(i),21,app.RED,true)
		app.text(line,app.local("包 %d   柜 %d","Bag %d   Here %d")%[n,stored],18,app.TEAL).custom_minimum_size.x=161
		var max_in=maxi(0,mini(_cap()-used(),n))
		var max_out=maxi(0,mini(stored,_limit(i)-n))
		var amounts=[1,max_in,-1,-max_out]
		for index in 4:
			var amount=amounts[index]
			var label=app.local("存 %d","Put %d") if index<2 else app.local("取 %d","Take %d")
			var button=app.action(line,label%absi(amount),_move.bind(i,amount,tab))
			button.disabled=(max_in if index<2 else max_out)<(1 if index%2==0 else 2)
			if button.disabled and index%2==1:button.text=app.local("批量存","Bulk in") if index==1 else app.local("批量取","Bulk out")
			button.custom_minimum_size.x=98

func _move(i:int,amount:int,tab:int):
	if not d.accessible() or i not in range(13) or amount==0 or i>=7 and not _town_ok():return
	var n=_bag(i)
	if amount>0 and (amount>n or amount+used()>_cap()):return
	if amount<0 and (-amount>s.stock[i] or n-amount>_limit(i)):return
	_carry(i,-amount)
	s.stock[i]+=amount
	if d.finish(0):inventory(tab)

func capsules():
	if not d.accessible():return
	var body=app.panel(app.local("时间盒","Time capsules")+"    %d / 3"%s.sealed.size(),home,982,612)
	var nav=app.flow(body)
	app.action(nav,app.local("挑一件封存","Seal an item"),choose,true).disabled=s.sealed.size()>=3 or used()==s.sealed.size()
	app.action(nav,app.local("整理柜子","Storage"),inventory)
	app.action(nav,app.local("拆封记录","Opened boxes")+"   %d"%s.opened.size(),archive)
	app.text(body,app.local("先把物品存进柜里，再选一个未来的日期。到期前不能取出，日历快进也不会弄丢。","Deposit an item first, then choose a date. It stays sealed until then, even if you skip days."),20,app.TEAL,true)
	for index in s.sealed.size():
		var c=s.sealed[index]
		var ready=app.hero.day>=c[2]
		var card=d.card(body)
		var row=d.row(card)
		app.text(row,_item(c[0])+"   ·   "+d.date(c[1])+"   →   "+d.date(c[2]),20,app.INK,true)
		var label=app.local("开盒","Open") if ready else app.local("还有 %d 天","%d days left")%(c[2]-app.hero.day)
		app.action(row,label,_unseal.bind(index,c),ready).disabled=not ready

func choose():
	var body=app.panel(app.local("送给未来的自己","For your future self"),capsules,880,502)
	app.text(body,app.local("每个时间盒装一件。物品留在柜里，保存到你选的那天。","Pick one stored item to keep sealed until your chosen day."),20,app.TEAL,true)
	var row=app.flow(body)
	for i in s.stock.size():
		if s.stock[i]:app.action(row,_item(i)+"  ×%d"%s.stock[i],_write.bind(i))

func _write(i:int):
	var body=app.panel(_item(i)+"   /   "+app.local("写给以后的我","Dear future me"),choose,966,560)
	app.text(body,app.local("写一句话，或留空。开盒时能看到今天的学习和胜场记录。","Write a line or leave it blank. You’ll also see today’s study and win totals when you open it."),20,app.TEAL,true)
	var note=LineEdit.new()
	note.max_length=96
	note.placeholder_text=app.local("今天最想记住的一刻…","One moment to remember…")
	note.custom_minimum_size.y=58
	body.add_child(note)
	var row=app.flow(body)
	var day=int(app.hero.day)
	var later=app.db.graduation if day<app.db.graduation else day+365
	var dates=[]
	for target in [day+7,day+30,later]:
		if target>100000 or target in dates:continue
		dates.append(target)
		var period=app.local("毕业日","Graduation") if target==app.db.graduation else app.local("%d 天后","In %d days")%(target-day)
		app.action(row,period+"  ·  "+d.date(target),_confirm.bind(i,target,note))
	app.text(body,app.local("封存需要 5 分钟。确认前可以返回。","Sealing takes 5 min. Back out before confirming."),19,app.TEAL,true)

func _confirm(i:int,date:int,note:LineEdit):
	var message=note.text.strip_edges()
	var body=app.panel(app.local("确认封存","Seal this box?"),choose,804,413)
	app.text(body,_item(i)+"    →    "+d.date(date),22,app.RED,true)
	if not message.is_empty():app.text(body,message,20,app.INK,true)
	app.action(body,app.local("封好，到期再开 · 5 分钟","Seal until this date · 5 min"),_seal.bind(i,date,message),true).disabled=app.hero.time+5>1439

func _seal(i:int,date:int,message:String):
	if not d.accessible() or s.sealed.size()>=3 or s.stock[i]<1 or app.hero.time+5>1439:return
	if date<=app.hero.day or date>100000:return
	var c=[i,int(app.hero.day),date,clampi(int(app.hero.study),0,1000000000),clampi(int(app.hero.wins),0,1000000000),message.left(96)]
	s.stock[i]-=1
	s.sealed.append(c)
	if d.finish(5):capsules()

func _unseal(index:int,c:Array):
	if not d.accessible() or index not in range(s.sealed.size()) or not is_same(s.sealed[index],c) or c[2]>app.hero.day:return
	s.sealed.remove_at(index)
	s.stock[c[0]]+=1
	s.opened.push_front(c)
	if s.opened.size()>12:s.opened.pop_back()
	app.hero.mood=mini(100,app.hero.mood+5)
	if not d.finish(0):return
	var body=app.panel(app.local("那天的我","A note from my past self"),capsules,886,475)
	_memory(body,c)
	app.text(body,app.local("物品已回到柜里。心情 +5，沙漏贴纸可以用了。","Your item is back in storage. Mood +5. The hourglass sticker is yours."),20,app.TEAL,true)
	app.action(body,app.local("收纳","Storage"),inventory.bind(0 if c[0]<4 else 1 if c[0]<7 else 2))

func _memory(body,c:Array):
	var card=d.card(body)
	app.text(card,d.date(c[1])+"   /   "+_item(c[0])+"   ·   "+app.local("约定开启","Due")+"  "+d.date(c[2]),20,app.RED,true)
	if not c[5].is_empty():app.text(card,"“"+c[5]+"”",22,app.INK,true)
	app.text(card,app.local("学习  %d → %d    胜场  %d → %d","Study  %d → %d    Wins  %d → %d")%[c[3],app.hero.study,c[4],app.hero.wins],19,app.TEAL,true)

func archive():
	var body=app.panel(app.local("最近拆开的十二盒","Last twelve opened boxes"),capsules,984,591)
	if s.opened.is_empty():app.text(body,app.local("拆开第一个时间盒后，字条会留在这里。","Your first opened note will stay here."),21,app.TEAL,true)
	for c in s.opened:_memory(body,c)

func _allowed(id:int) -> bool:
	match id:
		2:return s.fed>=3
		3:return d.post.replies()>0
		4:return s.sky.count(-1)<4
		5:return d.post.replies()>=3
		6:return not s.opened.is_empty()
		7:return Book.today.grade==4
		_:return id in [-1,0,1]

func style(target:int=0):
	var body=app.panel(app.local("我的柜门","My locker door"),home,973,659)
	var line=d.row(body,26)
	d.canvas(line,Vector2(163,439),_paint)
	var menu=app.column(line)
	var paints=app.flow(menu)
	for color in 4:app.action(paints,Book.word(Art.PAINT[[2,1,0,3][color]]),_paint_door.bind(color,target),s.door==color)
	var options=app.flow(menu)
	for i in 2:app.action(options,app.local("上方","Upper") if i==0 else app.local("下方","Lower"),style.bind(i),target==i)
	app.action(options,app.local("揭下","Peel off"),_stick.bind(target,-1)).disabled=s.stickers[target]<0
	var grid=GridContainer.new()
	grid.columns=2
	grid.add_theme_constant_override("h_separation",12)
	grid.add_theme_constant_override("v_separation",9)
	menu.add_child(grid)
	for id in Art.MOTIFS.size():
		var strip=d.row(grid,9)
		d.canvas(strip,Vector2(45,51),_icon.bind(id))
		var label=Book.word(Art.MOTIFS[id]) if _allowed(id) else Book.word(STICKER_HINTS[id])
		var button=app.action(strip,label,_stick.bind(target,id),s.stickers[target]==id)
		button.add_theme_font_size_override("font_size",18)
		button.disabled=not _allowed(id)
	app.text(menu,app.local("先选上方或下方，再挑贴纸。灰色按钮显示解锁条件。","Choose upper or lower, then a sticker. Dimmed buttons show how to unlock them."),18,app.TEAL,true)

func _icon(tile:Control,id:int):
	tile.draw_set_transform(Vector2(0,3),0,Vector2(5,5))
	Art.patch(tile,id,0,0)
	tile.draw_set_transform(Vector2.ZERO)

func _paint_door(color:int,target:int):
	if not d.accessible():return
	s.door=color
	if d.finish(0):style(target)

func _stick(target:int,id:int):
	if not d.accessible() or not _allowed(id):return
	if id>=0 and s.stickers[1-target]==id:s.stickers[1-target]=s.stickers[target]
	s.stickers[target]=id
	if d.finish(0):style(target)
