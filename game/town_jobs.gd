extends RefCounted

const Shift=preload("res://game/town_shift.gd")
const SITES=[15,25,30,32,Shift.SITES[0],Shift.SITES[1]]
const STAFF=[27,25,30,28,40,37]
const ROLES=[["图书上架员","Library aide"],["花店店员","Florist"],["烘焙助手","Baker"],["餐厅收银员","Cashier"],
	["咖啡店调饮师","Café barista"],["便利店理货员","Mini-mart clerk"]]
const RANKS=[["见习","Trainee"],["熟手","Regular"],["资深","Senior"],["领班","Shift lead"]]
# Opens, closes, paid minutes, energy, guaranteed pay
const HOURS=[[540,1140,90,12,12],[540,1200,90,15,14],[420,1140,105,17,15],[600,1320,120,20,17],
	[600,1320,90,12,13],[540,1200,75,11,11]]
const TASKS=[
	["把还回来的书插进书架，编号从小排到大。","Find the gap for each return. The shelf runs from low to high."],
	["按花单挑花材，核对数量再扎成花束。","Count out each flower on the order slip and tie the bouquet."],
	["开炉后看准火候，在金色区间取出面包。","Start the oven. Take out each tray while the needle is in the gold zone."],
	["看小票算总价，再从钱箱里数出零钱。","Read the order, add it up and count out the change."],
	["照配方从左到右，依次把原料倒进杯子。","Pour the layers in recipe order, from left to right."],
	["先选商品再选袋。每袋最多三件，冷热分袋，易压品放最上层。","Pick an item, then a bag. Three per bag. Separate hot and cold. Soft items on top."]
]
const BUSY=[
	["雨雪天，阅览室坐满了人。","Wet day. Every reading chair is taken."],
	["节日预订排到了门口。","Festival orders are out the door."],
	["周末的野餐篮又不够用了。","Weekend rush. We’re out of picnic baskets again."],
	["晚餐高峰，靠窗一排都有人等。","Dinner rush. Even the window booths have a wait."],
	["放学铃刚响，书包把吧台下的挂钩都占满了。","After-school rush. Every hook under the counter has a backpack."],
	["晚班车快来了，凉亭前排起了队。","Evening bus rush. A line stretches past the gazebo."]
]
const PRAISE=[
	["你夹的书签还在。小读者一翻就找到了上次那页。","Your bookmark stayed put. A little reader found her page in one go."],
	["最后那束是给奶奶的。她连包装纸都舍不得扔。","That last bunch went to my gran. She even saved the paper."],
	["听见没？面包壳一裂，门口的孩子都笑了。","Hear that crust crackle? The kids by the door are grinning."],
	["刚刚穿球衣那桌，把你的名字写在了感谢卡上。","The table in team jerseys put your name on a thank-you note."],
	["三杯都没弄混！我把你这张配方卡贴到磨豆机旁了。","Three perfect drinks! Your recipe card goes up by the grinder."],
	["等车的孩子们说，你装的袋子骑车带回家也稳当。","The kids at the stop say your bags even survive a bike ride home."]
]
const RETURNING=[
	["上次那本书又被借走了。今天来了一车新书。","That book from your last shift is out again. A cart just came in."],
	["上次的丝带还有半卷。今天换个结试试？","Half a roll of ribbon left from last time. Try a different knot?"],
	["你上次那盘刚一出炉，好几个人就问你哪天还来。","As soon as your last tray came out, people asked when you’d be back."],
	["上回来过的那队人又坐满了靠窗的座位。","That team from your last shift is back at the window."],
	["老座位还空着。上回来画画的同学又带了新本子。","I saved the usual spot. Our artist brought a new sketchbook."],
	["上回搭车的几个孩子又来了。我多备了几只纸袋。","The bus crowd is back. I set aside a few spare bags."]
]
var app
var games=preload("res://game/town_games.gd").new()
var state:Dictionary:
	get:return app.town.job_state()

func setup(owner):
	app=owner
	games.setup(owner)

# Queued clicks can outlive a panel or a loaded character.
func _button(row,label:String,callback:Callable,primary=false) -> Button:
	var owner=app.hero
	return app.action(row,label,func():
		if is_instance_valid(row) and row.is_inside_tree() and is_same(owner,app.hero):
			callback.call()
	,primary)

func counter(row,job:int):
	_button(row,app.local("兼职","Shift")+" · "+Book.word(ROLES[job]),desk.bind(job),_block(job).is_empty())

func _rank(job:int) -> int:
	if state.career==job and Book.today.grade==4:return 3
	return int(state.stars[job]>=4)+int(state.stars[job]>=10)

func _cost(job:int) -> int:
	return HOURS[job][3]+(6 if _rank(job)==3 else 0)

func _duration(job:int) -> int:
	return HOURS[job][2]+(60 if _rank(job)==3 else 0)

func _base(job:int) -> int:
	return HOURS[job][4]+[0,4,9,23][_rank(job)]

func _rush(job:int) -> bool:
	match job:
		0:return Book.today.weather in [2,3,5]
		1:return Book.today.event>=0
		2:return app.hero.day%7>=5
		Shift.CAFE:return Book.today.school and Shift.current(job,app.hero.day,app.hero.time)==930
		Shift.MART:return Shift.current(job,app.hero.day,app.hero.time)==1020
		_:return app.hero.time>=1020

func _opening(job:int,day:int) -> int:
	return 900 if Book.calendar(day).school else HOURS[job][0]

func _closed(job:int,day:int) -> bool:
	return job==0 and day%7==6

func _hours(job:int) -> String:
	if _closed(job,app.hero.day):return app.local("周日休馆","Closed Sunday")
	if job>=Shift.CAFE:return app.local("到岗 ","Start ")+Shift.hours(job,app.hero.day)
	return "%s – %s"%[Book.clock(_opening(job,app.hero.day)),Book.clock(HOURS[job][1])]

func _date(day:int) -> String:
	var d=Book.calendar(day)
	return "%d/%02d/%02d  %s"%[d.year,d.month,d.num,app.School.weekday(day)]

func _current_booking() -> bool:
	var b=state.booking
	return not b.is_empty() and (b[1]>app.hero.day or b[1]==app.hero.day and app.hero.time<b[2]+31)

func _reserved(job:int) -> bool:
	var b=state.booking
	return _current_booking() and b[0]==job and b[1]==app.hero.day and app.hero.time>=b[2]

func booking_note() -> String:
	if state.booking.is_empty():return ""
	var b=state.booking
	var status=app.local("排班","Booked") if _current_booking() else app.local("已错过排班","Missed shift")
	return "%s  ·  %s  %s – %s  /  %s"%[status,_date(b[1]),Book.clock(b[2]),Book.clock(b[2]+30),Book.word(ROLES[b[0]])]

func _next(job:int,slot_index:int=0) -> Array:
	var day=int(app.hero.day)+1
	if _closed(job,day):day+=1
	if day>100000:return []
	if job>=Shift.CAFE:
		var slots=Shift.slots(job,day)
		if slot_index not in range(slots.size()):return []
		return [job,day,slots[slot_index]]
	var minute=930 if Book.calendar(day).school else maxi(600,HOURS[job][0])
	return [job,day,minute]

func _book(job:int,back:Callable,slot_index:int=0):
	if _current_booking():return
	var slot=_next(job,slot_index)
	if slot.is_empty():return
	state.booking=slot
	if app.town.finish(0):back.call()

func _cancel(back:Callable):
	if state.booking.is_empty():return
	state.booking=[]
	if app.town.finish(0):back.call()

func _block(job:int) -> String:
	var h=app.hero
	if h.work==h.day:return app.local("今天已领过工资，每天只能上一班。","Already clocked out today. One paid shift per day.")
	if _closed(job,h.day):return _hours(job)
	if Book.today.school and h.time<900:return app.local("上学日 15:00 放学后才排班。","School days start after the 15:00 bell.")
	if h.time<_opening(job,h.day):return app.local("未开门","Not open yet")
	if h.time+_duration(job)>HOURS[job][1]:return app.local("离打烊已不够一班。","Too late to finish before closing.")
	if h.energy<_cost(job):return app.local("体力不足，先休息或吃点东西。","Low energy. Rest or have a snack first.")
	if _current_booking() and state.booking[1]==h.day:
		if state.booking[0]!=job:return app.local("今天已约了别处，改班前先取消预约。","Booked elsewhere today. Cancel there before changing shifts.")
		if not _reserved(job):return app.local("预约还没到点。可以等候，或取消后另选班次。","Early for your slot. Wait here or cancel to change shifts.")
	if job>=Shift.CAFE and Shift.current(job,h.day,h.time)<0:
		if Shift.next_slot(job,h.day,h.time)<0:return app.local("今天的班次都已结束，可预约明天。","No more shifts today. Book tomorrow instead.")
		return app.local("还没到下一班，可以在这里等候。","The next shift starts later. You can wait here.")
	return ""

func _booking_bar(body,back:Callable):
	if state.booking.is_empty():return
	var row=app.town.row(body)
	app.text(row,booking_note(),19,app.TEAL,true)
	_button(row,app.local("取消排班","Cancel slot") if _current_booking() else app.local("知道了","Dismiss"),_cancel.bind(back))

func _book_button(row,job:int,back:Callable,slot_index:int=0):
	if _current_booking():return
	var slot=_next(job,slot_index)
	if slot.is_empty():return
	var d=Book.calendar(slot[1])
	_button(row,app.local("预约","Book")+"  %d/%d  %s"%[d.month,d.num,Book.clock(slot[2])],_book.bind(job,back,slot_index))

func board(back:Callable):
	var body=app.panel(app.local("小镇兼职 · 六个岗位","Part-time jobs · 6 openings")+"    ★ %d   /   $%d"%[state.rep,state.earned],back,1080,660)
	var refresh=board.bind(back)
	app.text(body,app.local("每天一班。预约后半小时内到岗，多领 $4。错过会自动让出班次。","One shift a day. Clock in within 30 min of your slot for $4 extra. Late slots are released."),20,app.TEAL,true)
	_booking_bar(body,refresh)
	var tabs=app.flow(body)
	app.action(tabs,app.local("工资单","Pay slips"),history.bind(refresh))
	app.action(tabs,app.local("工作装","Work outfits"),app.town.market.closet)
	app.action(tabs,app.local("衣帽店","Boutique"),app.town.market.dressing_room.bind(refresh))
	app.action(tabs,app.local("储蓄罐","Savings tin"),app.town.market.savings)
	app.action(tabs,app.local("毕业后 · 职业选择","Alumni careers"),careers.bind(refresh),Book.today.grade==4)
	for job in SITES.size():
		var site=SITES[job]
		var line=app.town.row(body)
		app.town.site(line,site)
		var summary=app.column(line)
		app.text(summary,"%s  ·  %s   %s"%[Book.word(ROLES[job]),Book.word(RANKS[_rank(job)]),_hours(job)],21,app.RED,true)
		if job>=Shift.CAFE:app.text(summary,Book.word(Shift.LOCATIONS[job-Shift.CAFE]),18,app.TEAL,true)
		app.text(summary,app.local("完成 %d 班   ★ %d    底薪 $%d   %d 分钟","%d shifts   ★ %d    Base $%d   %d min")%[state.shifts[job],state.stars[job],_base(job),_duration(job)],19,app.INK,true)
		if Book.area==site:app.action(line,app.local("到岗","Clock in"),desk.bind(job),true)
		else:app.action(line,Book.place(site),app.town.transit.route.bind(site,refresh))
		_book_button(line,job,refresh)

func history(back:Callable):
	var body=app.panel(app.local("最近十二张工资单","Last 12 pay slips"),back,964,605)
	app.text(body,app.local("声望 %d / 100    累计工资 $%d    领班 %d 班","Reputation %d / 100    Total pay $%d    Lead shifts %d")%[state.rep,state.earned,state.lead_days],22,app.TEAL,true)
	if state.history.is_empty():app.text(body,app.local("第一份工资单会留在这里。","Your first pay slip will go here."),21)
	for entry in state.history:
		var job=entry[2]
		var line="%s   %s   /   %s   ·   %s    ★ %d/3    +$%d"%[_date(entry[0]),Book.clock(entry[1]),Book.person(STAFF[job]),Book.word(ROLES[job]),entry[3],entry[4]]
		if entry[5]:line+="   "+app.local("守约","On time")
		app.text(body,line,20,app.INK,true)

func careers(back:Callable):
	var body=app.panel(app.local("毕业后 · 留一把店里的钥匙","Alumni · Keys to the shop"),back,1000,600)
	app.text(body,app.local("毕业后，有 8 点声望且单项积满 10 颗星，就能当该店领班。可随时换岗，经验保留。","After graduation, earn 8 reputation and 10 stars in one job to lead there. Switching keeps your experience."),21,app.TEAL,true)
	app.text(body,app.local("领班班次多 60 分钟、多耗 6 体力，比资深底薪多 $14。每带满五班另得 $15。","Lead shifts take 60 min and 6 energy extra. Earn $14 over senior pay and $15 every fifth lead shift."),20,app.INK,true)
	app.text(body,app.local("声望 %d   /   领班 %d 班","Reputation %d   /   Lead shifts %d")%[state.rep,state.lead_days],22,app.RED)
	for i in SITES.size():
		var row=app.town.row(body)
		app.text(row,"%s     ★ %d / 10"%[Book.word(ROLES[i]),state.stars[i]],21,app.INK,true)
		if state.career==i:_button(row,app.local("卸任领班","Step down"),_promote.bind(-1,back),true)
		else:_button(row,app.local("接下钥匙","Take the keys"),_promote.bind(i,back)).disabled=not _eligible(i)

func _eligible(job:int) -> bool:
	return Book.today.grade==4 and state.rep>=8 and state.stars[job]>=10

func _promote(job:int,back:Callable):
	if job not in range(-1,SITES.size()):return
	if job==state.career or job>=0 and not _eligible(job):return
	state.career=job
	if app.town.finish(0):careers(back)

func desk(job:int):
	if job not in range(SITES.size()) or Book.area!=SITES[job]:return
	var refresh=desk.bind(job)
	var site=Book.word(Shift.LOCATIONS[job-Shift.CAFE]) if job>=Shift.CAFE else Book.place(Book.area)
	var body=app.panel(site+"   /   "+Book.word(ROLES[job])+"   "+Book.clock(app.hero.time),app.activities,1110,680)
	var line=app.town.row(body)
	app.town.site(line,Book.area)
	var details=app.column(line)
	var rank=_rank(job)
	app.text(details,"%s  ·  %s    ★ %d    /    %s"%[Book.person(STAFF[job]),Book.word(RANKS[rank]),state.stars[job],_hours(job)],22,app.RED,true)
	var greeting=app.local("第一天来？我把要做的事写在这儿了。","First day? I left the instructions here.") if not state.shifts[job] else Book.word(RETURNING[job])
	for slip in state.history:
		if slip[2]!=job:continue
		if slip[0]==app.hero.day:greeting=app.local("今天的工资结清啦，明天再来吧。","You're all paid up. See you tomorrow.")
		elif slip[3]<2:greeting=app.local("上回有点手忙脚乱。今天可以先练练，不着急。","A tricky shift last time. Try a practice round today. Take your time.")
		break
	app.text(details,"“"+greeting+"”",20,app.TEAL,true)
	var wait_for=_wait_time(job)
	if job>=Shift.CAFE:
		var start=Shift.current(job,app.hero.day,app.hero.time)
		if wait_for>0:start=wait_for
		if start<0:start=Shift.next_slot(job,app.hero.day,app.hero.time)
		if start>=0 and app.hero.work!=app.hero.day:
			app.text(details,app.local("%s 班来客  ","%s shift guests  ")%Book.clock(start)+Shift.roster(job,start),18,app.INK,true)
	var slip=app.town.card(body)
	app.text(slip,Book.word(TASKS[job]),22,app.INK,true)
	app.text(slip,app.local("%d 分钟   体力 −%d   底薪 $%d   ·   三单，每完成一单 +$2 和一颗星。","%d min   −%d energy   Base $%d   ·   Three orders. Each success pays $2 and a star.")%[_duration(job),_cost(job),_base(job)],20,app.INK,true)
	app.text(slip,app.local("4 星升熟手，10 星升资深。完成两单加 1 声望，全对加 2。","Regular at 4 stars, senior at 10. Two successes earn 1 reputation, three earn 2."),18,app.TEAL,true)
	if _rush(job):app.text(slip,Book.word(BUSY[job])+"   +$3",19,app.RED,true)
	if app.town.market.matches(job):app.text(slip,app.local("工作装加成","Outfit bonus")+"   +$2",19,app.RED)
	_booking_bar(body,refresh)
	var reason=_block(job)
	if not reason.is_empty():app.text(body,reason,20,app.RED,true)
	var choices=app.flow(body)
	var label=app.local("开始上班","Start shift")
	if _reserved(job):label+="  +$4"
	_button(choices,label,_begin.bind(job,false),true).disabled=not reason.is_empty()
	if wait_for>0:_button(choices,app.local("等到 ","Wait until ")+Book.clock(wait_for),_wait.bind(job,wait_for))
	_button(choices,app.local("练习 · 不计时薪","Practice · unpaid"),_begin.bind(job,true))
	app.action(choices,app.local("工作簿","Work log"),board.bind(refresh))
	if job>=Shift.CAFE and app.hero.day<100000 and not _current_booking():
		var slots=app.flow(body)
		for i in Shift.slots(job,app.hero.day+1).size():_book_button(slots,job,refresh,i)
	else:_book_button(choices,job,refresh)

func _wait_time(job:int) -> int:
	var h=app.hero
	if h.work==h.day or (Book.today.school and h.time<900):return -1
	var b=state.booking
	if _current_booking() and b[1]==h.day:
		return b[2] if b[0]==job and h.time<b[2] else -1
	if job>=Shift.CAFE and Shift.current(job,h.day,h.time)<0:
		return Shift.next_slot(job,h.day,h.time)
	return -1

func _can_wait(job:int) -> bool:
	return _wait_time(job)>0

func _wait(job:int,expected:int=-1):
	if Book.area!=SITES[job]:return
	var minute=_wait_time(job)
	if minute<0 or (expected>=0 and expected!=minute):return
	if app.town.finish(minute-app.hero.time):desk(job)

func _begin(job:int,practice:bool):
	if job not in range(SITES.size()) or SITES[job]!=Book.area or not practice and not _block(job).is_empty():return
	games.start(job,_rank(job),practice)

func _remember_guests(job:int,orders:Array) -> String:
	var start=Shift.current(job,app.hero.day,app.hero.time)
	var receipts=PackedStringArray()
	for i in orders.size():
		var who=Shift.guest(job,i)
		var minute=Shift.arrival(job,start,i)
		var ticket=orders[i]
		state.regulars[str(who)]=[int(app.hero.day),minute,ticket[0],ticket[1]]
		var result=app.local("一次完成","First try") if ticket[1] else app.local("重新准备","Tried again")
		Book.remember(who,"%s  %s · %s · %s · %s"%[_date(app.hero.day),Book.clock(minute),Book.word(ROLES[job]),Shift.product(job,ticket[0]),result])
		receipts.append("%s  %s  %s"%[Book.clock(minute),Book.person(who),"★" if ticket[1] else "–"])
	return "     ".join(receipts)

func settle(job:int,score:int,practice:bool):
	if job not in range(SITES.size()) or SITES[job]!=Book.area or score not in range(4):return
	var orders=[]
	if job>=Shift.CAFE:
		orders=games.claim(job,score,practice)
		if orders.size()!=3:return
	if practice:
		app.info(Book.word(ROLES[job])+"   ★ %d / 3"%score,app.local("练习结束，没有消耗时间或体力。","Practice complete. No time or energy spent."),desk.bind(job))
		return
	if not _block(job).is_empty():return
	var rank=_rank(job)
	var on_time=_reserved(job)
	var bonus=4*int(on_time)+3*int(_rush(job))+2*int(app.town.market.matches(job))
	var base=_base(job)
	var minutes=_duration(job)
	var energy=_cost(job)
	if rank==3:
		state.lead_days+=1
		if state.lead_days%5==0:bonus+=15
	var wage=base+score*2+bonus
	var saved=mini(1000000000-state.savings,floori(wage/4.0)) if state.auto_save else 0
	var rep_gain=mini(100-state.rep,maxi(0,score-1))
	var h=app.hero
	h.work=int(h.day)
	Book.Together.daily(2)
	h.money+=wage-saved
	h.energy-=energy
	h.mood=mini(100,h.mood+score*2)
	state.savings+=saved
	state.earned+=wage
	state.rep+=rep_gain
	state.shifts[job]+=1
	state.stars[job]+=score
	state.history.push_front([h.work,int(h.time),job,score,wage,int(on_time)])
	if state.history.size()>12:state.history.pop_back()
	if on_time or not _current_booking():state.booking=[]
	var who=STAFF[job]
	var remark=Book.word(PRAISE[job]) if score==3 else app.local("下回也一起收工吧。","Let's close up together next time.") if score==2 else app.local("剩下的我来。慢慢学，明天还会有新订单。","I'll take the rest. Tomorrow brings new orders.")
	if score>=2:h.familiarity[who-25]+=1
	Book.remember(who,"%s · %s   ★ %d/3   “%s”"%[_date(h.work),Book.word(ROLES[job]),score,remark])
	var guests=_remember_guests(job,orders) if orders else ""
	if not app.town.finish(minutes):return
	var body=app.panel(Book.word(ROLES[job])+"   /   "+app.local("交班","Clocked out")+"   "+Book.clock(h.time),app.hud,937,546)
	var receipt=app.town.card(body)
	app.text(receipt,app.local("本班 $%d   ·   ★ %d / 3   ·   声望 +%d","Pay $%d   ·   ★ %d / 3   ·   Reputation +%d")%[wage,score,rep_gain],26,app.RED,true)
	app.text(receipt,app.local("底薪 $%d   完成订单 $%d   补贴 $%d   存入 $%d","Base $%d   Orders $%d   Bonuses $%d   Saved $%d")%[base,score*2,bonus,saved],20,app.INK,true)
	if guests:app.text(receipt,guests,19,app.TEAL,true)
	if _rank(job)>rank:app.text(receipt,app.local("升职！下次底薪","Promoted! Next base pay")+"  $%d"%_base(job),22,app.TEAL)
	app.text(body,Book.person(who)+"    “"+remark+"”",22,app.TEAL,true)
	app.text(body,app.local("现有 $%d。去商业街衣帽店买上衣、书包和鞋，营业时间 09:00–21:00。","Cash $%d. Shop for tops, bags and shoes at the Main St boutique, 09:00–21:00.")%h.money,19,app.INK,true)
	var row=app.flow(body)
	app.action(row,app.local("下班","Leave"),app.hud,true)
	if Book.area==25:
		app.action(row,app.local("去衣帽店","Boutique"),app.town.market.dressing_room.bind(app.hud))
	else:
		app.action(row,app.local("去商业街","Main St"),app.town.transit.route.bind(25,app.hud))
	_book_button(row,job,desk.bind(job))
	app.action(row,app.local("看工资单","Pay slips"),history.bind(app.hud))
