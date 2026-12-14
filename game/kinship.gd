extends RefCounted

const Stories=preload("res://game/kinship_stories.gd")
const Pixels=preload("res://game/kinship_pixels.gd")
const Playfield=preload("res://game/seminar_art.gd")

# Fixed IDs in the save. 0..14 are personal chapters, 15..17 are birthdays.
const GIFT=15
const CornerGifts=preload("res://game/corner_shop.gd")
const MONTH=18
const LIGHTS=19
const SHOP=20
const TRIP=21
const GAME=22
const LESSON=23
const PET=24
const LOG_LIMIT=72
const COSTS=[4,6,5]
const TIMES=[20,35,75,105,45,25,15]
const TITLES=[
 ["窗台圣诞灯","Window lights"],["全家采购","Family shopping"],["周末出游","Family outing"],
 ["沙发看球夜","Game night"],["教妹妹打球","Coach Sis"],["陪伴宠物","Pet time"]
]
const CHOICES=[
 [[["暖金星星","Amber stars"],["你把第一颗灯挂在低枝上，妹妹坐在地毯上指挥你调整角度。","You hang the first light low. Your sister directs from the rug."]],
  [["蓝白雪花","Blue snowflakes"],["爸爸隔着窗户往里看，说小松树在下雪。妈妈关了大灯，雪落在大家的袖子上。","Dad looks in from outside. ‘It’s snowing on the fir.’ Mom dims the room. Blue snow lands on your sleeves."]]],
 [[["烤派用的苹果和牛奶","Apples and milk"],["妈妈教我挑苹果，轻轻转一下就下来的最甜。爸爸把牛奶夹在两袋苹果中间。","Mom taught me the sweetest apples twist right off. Dad wedged the milk between two bags of apples."]],
  [["两本空白手账","Two blank notebooks"],["一本给妹妹，一本归你。回家的车上，她隔着过道跟你交换了扉页。","One notebook each. On the ride home your sister leans across the aisle to trade title pages."]],
  [["一家人的腕带","Matching wristbands"],["爸爸坚持要试戴粉色。妹妹把四只手腕叠起来，给这支队起名叫『晚饭前回家』。","Dad insists on pink. Your sister stacks four wrists together and calls the team ‘Home Before Dinner’."]]],
 [[["湖畔公园野餐","Lake Park picnic"],["爸爸铺桌布，妈妈把四只杯子摆成菱形。妹妹说这座球场只准用苹果传球。","Dad spreads a cloth. Mom sets out four cups in a diamond. Your sister declares it an apples-only ballpark."]],
  [["电影院看日场","Cinema matinee"],["灯暗下来，妈妈摸索着把爆米花传给你。片尾响起时，爸爸还在给妹妹小声解释开头。","Mom passes popcorn in the dark. Over the credits, Dad is still whispering to your sister about the opening scene."]],
  [["图书馆躲雨","Library shelter"],["四把伞在门口排成一排。你们各找一本书，拼出一首只有四行的诗。","Four umbrellas by the door. One book each, four titles and suddenly you have a poem."]],
  [["码头看船","Count boats at the pier"],["妹妹数船，爸爸数倒影，妈妈负责把两种答案都写在一张车票上。","Your sister counts boats, Dad counts reflections. Mom writes both answers on the same bus ticket."]]],
 [[["和爸爸慢放战术","Replay with Dad"],["爸爸用三个杯垫摆出刚才的跑位。暂停了六次，你们终于看清那个没碰到球的人让出了多少空间。","Dad maps the run with three coasters. Six pauses later you spot how much space the player off the ball created."]],
  [["跟妹妹当解说","Call it with Sis"],["妹妹把遥控器当话筒。妈妈打翻了一颗花生，她也把那段滚动的路线播完了。","Your sister calls the action into the remote. Mom drops a peanut and she narrates its entire journey."]]],
 [[["再练一次","Try again"],["没关系，先停下来看看对方。你再示范一次，我明天接着练。","Let’s stop and watch the defender first. Show me once more and we’ll try again tomorrow."]],
  [["读对一球","One good read"],["我终于看见那条空路了！下次我要早点抬头。","I finally saw the opening! Next time I’ll look up sooner."]],
  [["读对两球","Two good reads"],["我把刚才犹豫的那一球画下来了。吃完饭再看一遍。","I drew the one that made me hesitate. Let’s look after dinner."]],
  [["三球全中","Three good reads"],["三次都猜到了！明天换我站在你那边，你来防我。","Three in a row! Tomorrow we switch sides and you can guard me."]]],
 [[["追毛线球","Chase the yarn"],["小猫蹲得低低的，一扑，把线球拍回你脚下。","Your cat crouches low and bats the yarn right back to your feet."]],
  [["一起晒毯子","Share a blanket"],["小猫用爪子把毯子揉出一个窝，特地在中间给你留了一只手的位置。","Your cat kneads a nest in the blanket, leaving a hand-sized hollow just for you."]],
  [["叼回弹力球","Fetch a ball"],["小狗把球叼到你跟前，又往后退了三步，尾巴扫倒了一只拖鞋。","Your dog brings the ball back, takes three steps back and sweeps a slipper over with one wag."]],
  [["一起梳毛","Brush together"],["刷到脖子时，小狗主动转了个身。梳下来的毛能给它再做一条小尾巴。","At the neck your dog turns around for you. Enough fluff for a second little tail."]]]
]
var app
var hero:Dictionary:
	get:return Book.hero
var state:Dictionary:
	get:return Book.hero.kinship

func setup(owner):
	app=owner

static func fresh() -> Dictionary:
	return {"records":[],"plan":[],"skill":0,"care":0,"kept":0,"ribbon":0}

static func _day(value) -> bool:
	return value is int and value>=0 and value<=100000

static func _options(kind:int) -> int:
	if kind<GIFT:return 2
	if kind<MONTH:return 5+CornerGifts.GOODS.size()
	return [2,2,3,4,30,4,4][kind-MONTH]

static func valid(value) -> bool:
	if not value is Dictionary or not value.get("records") is Array or not value.get("plan") is Array:return false
	if not value.get("ribbon") is int or value.ribbon not in [0,1]:return false
	if value.records.size()>LOG_LIMIT or value.plan.size() not in [0,2]:return false
	if value.plan and (not _day(value.plan[0]) or value.plan[0]%7<5 or not value.plan[1] is int or value.plan[1] not in [SHOP,TRIP]):return false
	for field in ["skill","care","kept"]:
		if not value.get(field) is int or value[field]<0 or value[field]>(300003 if field=="skill" else 100001):return false
	var counts=[0,0,0]
	var latest=-1
	for row in value.records:
		if not row is Array or row.size()!=4:return false
		for item in row:
			if not item is int:return false
		var kind=row[0]
		if kind<0 or kind>PET or not _day(row[1]) or row[1]<latest or row[2]<0 or row[2]>=1440:return false
		if row[3]<0 or row[3]>=_options(kind):return false
		latest=row[1]
		if kind<GIFT:
			var who=floori(kind/5.0)
			if counts[who]!=kind%5:return false
			counts[who]+=1
	return true

func _last(kind:int) -> Array:
	for i in range(state.records.size()-1,-1,-1):
		if state.records[i][0]==kind:return state.records[i]
	return []

func _remember(kind:int,choice:int):
	# Keep each relative's entire story and the latest occurrence of every activity.
	var logbook=state.records
	logbook.append([kind,int(hero.day),int(hero.time),choice])
	if logbook.size()<=LOG_LIMIT:return
	var seen={}
	var remove=-1
	for i in range(logbook.size()-1,-1,-1):
		var key=logbook[i][0]
		if seen.has(key):remove=i
		seen[key]=true
	if remove>=0:logbook.remove_at(remove)

func _name(who:int) -> String:
	return Book.word(app.KIN[who])

func _birthday(who:int) -> bool:
	return Stories.BIRTHDAYS[who]==[Book.today.month,Book.today.num]

func _birthday_today() -> int:
	for who in 3:
		if _birthday(who):return who
	return -1

func _same_year(row:Array) -> bool:
	return not row.is_empty() and Book.calendar(row[1]).year==Book.today.year

func _done(kind:int) -> bool:
	var row=_last(kind)
	if kind<GIFT:return not row.is_empty()
	if kind<MONTH or kind==LIGHTS:return _same_year(row)
	if kind==MONTH:return _same_year(row) and Book.calendar(row[1]).month==Book.today.month
	return not row.is_empty() and row[1]==hero.day

func _chapter(who:int) -> int:
	for i in 5:
		if not _done(who*5+i):return i
	return 5

func _story(kind:int) -> Array:
	return Stories.PAGES[floori(kind/5.0)][kind%5]

func _season(day:int) -> Array:
	return Stories.MONTHS[Book.calendar(day).month-1]

func _speaker(kind:int,day:int) -> int:
	if kind<GIFT:return floori(kind/5.0)
	if kind<MONTH:return kind-GIFT
	if kind==MONTH:return _season(day)[0]
	return [2,1,2,0,2,-1][kind-LIGHTS]

func _title(kind:int,day:int) -> String:
	if kind<GIFT:return Book.word(_story(kind)[0])
	if kind<MONTH:return _name(kind-GIFT)+Book.pick("的生日","’s birthday")
	if kind==MONTH:return Book.word(_season(day)[1])
	return Book.word(TITLES[kind-LIGHTS])

func _choice(kind:int,choice:int,day:int) -> String:
	if kind<GIFT:return Book.word(_story(kind)[2+choice][0])
	if kind<MONTH and choice>=5:return Book.word(CornerGifts.GOODS[choice-5])
	if kind<MONTH:return Book.word(Book.db.gifts[choice]) if choice<4 else Book.pick("手绘生日卡","Handmade card")
	if kind==MONTH:return Book.word(_season(day)[3+choice][0])
	if kind==GAME:
		return Book.word(Book.db.clubs[floori(choice/6.0)])+" · "+Book.word(CHOICES[GAME-LIGHTS][choice%2][0])
	return Book.word(CHOICES[kind-LIGHTS][choice][0])

func _reply(row:Array,later=false) -> String:
	var kind=row[0]
	var choice=row[3]
	if kind<GIFT:
		var scene=Book.word(_story(kind)[2+choice][2 if later else 1])
		if not later and kind%5==4:
			var origin=_last(kind-4)
			if origin:scene+="\n"+Book.word(Stories.RETURNS[_speaker(kind,row[1])][origin[3]])
		return scene
	if kind<MONTH and choice>=5:return CornerGifts.reply(85+kind-GIFT,choice-5)
	if kind<MONTH:return Book.word(Stories.THANKS[kind-GIFT][choice])
	if kind==MONTH:return Book.word(_season(row[1])[3+choice][1])
	if kind==GAME:
		var match_result=floori((choice%6)/2.0)
		var lead=Book.word([["",""],["你赢的那场，又播到终场了。","Your win, right down to the buzzer. "],["输球的录像没有被快进。","Nobody fast-forwards through your loss. "]][match_result])
		return lead+Book.word(CHOICES[GAME-LIGHTS][choice%2][1])
	return Book.word(CHOICES[kind-LIGHTS][choice][1])

func _stamp(day:int) -> String:
	var date=Book.calendar(day)
	return "%d/%02d/%02d  %s"%[date.year,date.month,date.num,app.School.weekday(day)]

func _family_time(kind:int) -> Array:
	# Earliest afternoon and bedtime, matching World.relatives(). Morning is separate.
	var weekend=hero.day%7>=5
	var dad=420 if weekend else 1050
	var mom=420 if hero.day%7==6 else 930
	var sis=940 if Book.today.school else 420
	if kind==PET:return [420,1220]
	if kind in [SHOP,TRIP]:return [maxi(540,mom),1080]
	if kind==GAME:return [1080,1215]
	if kind==LESSON:return [maxi(540,sis),1215]
	if kind in [MONTH,LIGHTS]:return [maxi(dad,maxi(mom,sis)),1215]
	return [[dad,1320],[mom,1320],[sis,1215]][_speaker(kind,hero.day)]

func _windows(kind:int) -> Array:
	var slot=_family_time(kind)
	var slots=[]
	if kind<=LIGHTS:
		var end=[475,455,480][_speaker(kind,hero.day)] if kind<MONTH else 455
		if slot[0]>end:slots.append([420,end])
	if Book.today.school and slot[0]<900:
		if slot[0]<=495:slots.append([slot[0],495])
		slot=[900,slot[1]]
	slots.append(slot)
	return slots

func _duration(kind:int) -> int:
	if kind<GIFT:return 20
	if kind<MONTH:return 15
	return TIMES[kind-MONTH]

func _current_window(kind:int) -> Array:
	for slot in _windows(kind):
		if hero.time+_duration(kind)<=slot[1]:return slot
	return []

func _timing(kind:int) -> String:
	var windows=PackedStringArray()
	for slot in _windows(kind):
		windows.append(Book.clock(slot[0])+"–"+Book.clock(slot[1]))
	return " / ".join(windows)+"  ·  "+str(_duration(kind))+Book.pick(" 分钟"," min")

func _time_hint(kind:int) -> String:
	return Book.pick("今天的空档","Today’s hours")+"   "+_timing(kind)

func _where() -> String:
	if not app.Home.at_home():return Book.pick("先回家，再到楼下客厅。","Head home and go downstairs.")
	if not hero.house.floor:return Book.pick("家人在楼下客厅碰面。","Meet in the downstairs living room.")
	return ""

func _blocked(kind:int) -> String:
	if _done(kind):return Book.pick("已经记在家庭相簿里了。","Already in the family journal.")
	if kind<GIFT:
		if kind%5>Book.today.grade:return Book.word(Book.db.grades[kind%5])+Book.pick("再翻到这一页。"," · Come back for this chapter.")
		if kind%5!=_chapter(_speaker(kind,hero.day)):return Book.pick("先读上一页。","Finish the previous chapter first.")
		if kind%5 and _last(kind-1)[1]==hero.day:return Book.pick("明天再接着聊。","Let’s pick this up tomorrow.")
	elif kind<MONTH and not _birthday(kind-GIFT):return Book.pick("等生日当天拆礼物。","Open gifts on their birthday.")
	if kind==LIGHTS and Book.today.month!=12:return Book.pick("十二月来布置窗台。","Decorate in December.")
	if kind==MONTH and Book.today.month==12 and Book.today.num<24:return Book.pick("12 月 24 日开始拆袜子里的纸条。","Open the stocking from Dec 24.")
	if kind in [SHOP,TRIP]:
		if hero.day%7<5:return Book.pick("周六或周日再出发。","Set out on Saturday or Sunday.")
		if _done(SHOP) or _done(TRIP):return Book.pick("今天全家已经出过门了。","One family outing a day.")
		if state.plan and state.plan[0]==hero.day and state.plan[1]!=kind:return Book.pick("今天另有安排，请先去周末计划取消约定。","Cancel today’s other plan on the weekend page first.")
	if not app.Home.at_home() or (kind!=PET and not hero.house.floor):return _where()
	var window=_current_window(kind)
	if not window or hero.time<window[0]:return _time_hint(kind)
	if kind!=PET:
		var people=app.world.relatives()
		if kind in [MONTH,LIGHTS,SHOP,TRIP,GAME]:
			if people.size()!=3:return Book.pick("等大家都回到客厅。","Wait for everyone in the living room.")
		elif _speaker(kind,hero.day) not in people:return Book.pick("等家人回来再聊。","Wait until they get home.")
	if kind in [SHOP,TRIP,LESSON] and hero.energy<_effort(kind):return Book.pick("先休息一下，至少需要 %d 体力。","Rest first. You need %d energy.")%_effort(kind)
	return ""

func _effort(kind:int) -> int:
	return 8 if kind==TRIP else 4 if kind in [SHOP,LESSON] else 0

func _note(stack:Node,line:String,size=20,color=Color("23665f")):
	app.text(stack,line,size,color,true)

func _panel(title:String,back:Callable) -> VBoxContainer:
	return app.panel(title,back,1080,650)

func _button(row:Node,kind:int,highlight=false):
	var label=_title(kind,hero.day)
	if _done(kind):label="✓  "+label
	app.action(row,label,_show.bind(kind),highlight and not _done(kind))

func _navigate(row:Node):
	if app.Home.at_home():
		if not hero.house.floor:app.action(row,Book.pick("下楼","Downstairs"),Callable(app,"home_floor").bind(1),true)
	elif Book.area==23:app.action(row,Book.pick("进屋","Go inside"),Callable(app,"use_object").bind(0),true)
	else:app.action(row,Book.pick("回家","Home"),Callable(app,"change_area").bind(23),true)

func _missed() -> bool:
	if not state.plan:return false
	var day=state.plan[0]
	return day<hero.day or (day==hero.day and hero.time+_duration(state.plan[1])>1080)

func _plan_line() -> String:
	var plan=state.plan
	if not plan:return ""
	var prefix=Book.pick("约好","Planned")
	if _missed():prefix=Book.pick("错过了，来改约吧","Missed · reschedule")
	elif plan[0]==hero.day:prefix=Book.pick("今天见","Today")
	return "%s  ·  %s  %s  ·  %s"%[prefix,_stamp(plan[0]),"15:30" if plan[0]%7==5 else "09:00",_title(plan[1],plan[0])]

func _headline() -> String:
	var who=_birthday_today()
	if who>=0 and not _done(GIFT+who):return _title(GIFT+who,hero.day)+Book.pick("  ·  客厅送礼","  ·  Gifts downstairs")
	if state.plan:return _plan_line()
	for i in range(1,8):
		var date=Book.calendar(hero.day+i)
		for relative in 3:
			if [date.month,date.num]==Stories.BIRTHDAYS[relative]:
				return "%02d/%02d  ·  "%[date.month,date.num]+_title(GIFT+relative,hero.day+i)
	if Book.today.month==12 and not _done(LIGHTS):return Book.pick("叫上妹妹，一起给窗台挂圣诞灯。","Hang Christmas lights with Sis.")
	if hero.day%7>=5 and not _done(SHOP) and not _done(TRIP):
		return Book.pick("全家出门","Family outing")+"   "+_timing(TRIP)
	if not _done(MONTH) and not (Book.today.month==12 and Book.today.num<24):
		return _title(MONTH,hero.day)+"   ·   "+_timing(MONTH)
	if not _done(GAME):return _title(GAME,hero.day)+"   ·   "+_timing(GAME)
	return Book.pick("相簿里多了一页。","There’s a new page in the family journal.")

func agenda(stack:Node):
	var row=app.flow(stack)
	app.action(row,Book.pick("家庭日历","Family calendar"),open,_birthday_today()>=0 or (state.plan.size()>0 and state.plan[0]==hero.day))
	app.text(row,_headline(),19,app.TEAL)

func open():
	var stack=_panel(Book.pick("冰箱上的家庭日历","Family calendar")+"    ·    "+_stamp(hero.day)+"   "+Book.clock(hero.time),Callable(app,"hud"))
	var nav=app.flow(stack)
	_navigate(nav)
	app.action(nav,Book.pick("周末计划","Weekend plans"),_weekends)
	app.action(nav,Book.pick("生日提醒","Birthdays"),_birthdays)
	app.action(nav,Book.pick("家庭相簿","Family journal"),_journal)
	app.text(nav,"$%d   ·   "%int(hero.money)+Book.pick("体力 ","Energy ")+str(int(hero.energy)),20,app.TEAL)
	_note(stack,_headline(),22,app.RED)
	var cards=HBoxContainer.new()
	cards.add_theme_constant_override("separation",14)
	stack.add_child(cards)
	for who in 3:
		var card=PanelContainer.new()
		card.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		card.add_theme_stylebox_override("panel",app.skin(Color("ffdf9b") if _birthday(who) else Color("fff9e5"),Color("9f6649")))
		cards.add_child(card)
		var side=app.column(card)
		var face=HBoxContainer.new()
		side.add_child(face)
		app.photo(face,app.staff_portrait(12+who),Vector2(96,97))
		var brief=app.column(face)
		var page=_chapter(who)
		app.text(brief,_name(who)+"   ·   %d / 5"%page,22,app.RED)
		app.text(brief,Book.pick("生日  %02d/%02d","Birthday  %02d/%02d")%Stories.BIRTHDAYS[who],18,app.TEAL)
		var link=app.action(side,_title(who*5+page,hero.day) if page<5 else Book.pick("读完的五封信","All five chapters"),_personal.bind(who),page<5 and page<=Book.today.grade)
		link.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		link.custom_minimum_size.y=58
		if _birthday(who):_button(side,GIFT+who,true)
		else:
			var available=who in app.world.relatives()
			var status=Book.pick("在客厅","Downstairs") if available else _timing(who*5).split("  ·")[0]
			app.text(side,status,17,app.TEAL)
	var family=app.flow(stack)
	if Book.today.month==12:_button(family,LIGHTS,true)
	_button(family,MONTH,true)
	_button(family,GAME)
	_button(family,LESSON)
	_button(family,PET)
	if hero.day%7>=5:
		var weekend=app.flow(stack)
		_button(weekend,SHOP)
		_button(weekend,TRIP)
	_note(stack,_where() if _where() else Book.pick("活动结束前，参与的家人都要有空。点卡片查看时间。","Everyone taking part needs to be free until the end. Pick a card to see times."),18)

func _personal(who:int):
	var page=_chapter(who)
	if page>=5:_journal(who)
	else:_show(who*5+page)

func _echo(who:int) -> String:
	if _birthday(who) and not _done(GIFT+who):
		return Book.word([["生日蜡烛先别点。让我换下这双球鞋。","Hold the candles. Let me get these sneakers off."],["今天谁都别进厨房给我洗烤盘。好吧，可以洗一个。","Nobody’s doing my birthday dishes. Well… maybe just one tray."],["我从早上就在悄悄练习许愿了。","I’ve been practicing my wish all morning."]][who])
	if who==2 and _missed():return Book.pick("没等到你。我留了两张空白车票，改约哪天？","You didn’t make it. I kept two blank tickets. Can we pick another day?")
	if state.plan and state.plan[0]==hero.day:
		if who==1 and state.plan[1]==SHOP:return Book.pick("我把购物清单夹进钱包了，出门时记得带上布袋。","The shopping list is in my wallet. Remember our cloth bags when we go.")
		if who==0 and state.plan[1]==TRIP:return Book.pick("车票在我这。咱们要赶在晚饭前回来。","I’ve got the tickets. Let’s be back by dinner.")
	for i in range(state.records.size()-1,-1,-1):
		var row=state.records[i]
		var kind=row[0]
		if kind<GIFT and _speaker(kind,row[1])==who:return _reply(row,true)
		if hero.day-row[1]>6:continue
		if kind==GIFT+who or (kind in [MONTH,LESSON] and _speaker(kind,row[1])==who):return _reply(row,true)
		if kind==GAME and who==0:
			return Book.pick("看球用的杯垫我还没收。再走一遍战术？","I left the coasters out. Run that play again?") if row[3]%2==0 else Book.pick("我把你和妹妹的解说录下来了，片头是妈妈笑的声音。","I recorded your commentary. Mom’s laugh opens the show.")
		if kind==SHOP and who==1:
			return Book.word([["买来的苹果还没削，家里就有派的香味了。","Those apples smell like pie already."],["妹妹把两本手账的扉页裱起来了。","Your sister framed those two title pages."],["全家都戴上腕带，连吃饭都像赛前热身。","With our matching wristbands even dinner feels like a warm-up."]][row[3]])
		if kind==TRIP and who==2:
			return Book.word([["苹果球场下回再大一点，给你也留个位置。","Next time our apple ballpark will have room for you."],["那部电影的结尾，这下该轮到我给爸爸讲了。","My turn to explain the ending to Dad."],["我还记得我们用四本书拼的诗。","I still know our four-book poem."],["我决定给码头上每条船的倒影取个名字。","I’m naming every boat’s reflection at the pier."]][row[3]])
		if kind==LIGHTS and who==2:return Book.pick("那串金星星刚好照到我的作业本。","Those amber stars shine right on my homework.") if row[3]==0 else Book.pick("你看，蓝雪花都落进爸爸的杯子里了。","Look, your blue snowflakes are in Dad’s mug.")
	return ""

# The original dialogue (including school calls and the three hidden clues) stays first.
func conversation(side:Node,who:int,secret:bool):
	if not secret:
		var echo=_echo(who)
		if not echo.is_empty():_note(side,echo,20)
	var row=app.flow(side)
	if _birthday(who) and not _done(GIFT+who):_button(row,GIFT+who,true)
	elif _chapter(who)<5:app.action(row,_title(who*5+_chapter(who),hero.day),_personal.bind(who))
	if not _birthday(who) and not CornerGifts.given(85+who):
		app.action(row,Book.pick("送礼","Gift"),_family_gifts.bind(who))
	if who==2 and _missed():app.action(row,Book.pick("换个周末","Reschedule"),_weekends,true)
	if who==2:_button(row,LESSON)
	elif who==0:_button(row,GAME)
	else:app.action(row,Book.pick("周末采购","Weekend shopping"),_weekends)
	app.action(row,Book.pick("家庭日历","Family calendar"),open)

func _journal(who=-1):
	var stack=_panel(Book.pick("家庭相簿","Family journal"),open)
	var tabs=app.flow(stack)
	app.action(tabs,Book.pick("全部","All"),_journal,who==-1)
	for index in 3:app.action(tabs,_name(index),_journal.bind(index),who==index)
	_note(stack,Book.pick("守约出游 %d 次   ·   妹妹读球 %d 次   ·   陪伴宠物 %d 天","Weekend plans kept %d    ·    Sis’s good reads %d    ·    Pet days %d")%[state.kept,state.skill,state.care])
	var count=0
	for i in range(state.records.size()-1,-1,-1):
		var row=state.records[i]
		if who>=0 and who!=_speaker(row[0],row[1]) and row[0] not in [MONTH,LIGHTS,SHOP,TRIP,GAME]:continue
		var line=_stamp(row[1])+"   "+Book.clock(row[2])+"    /    "+_title(row[0],row[1])+"    ·    "+_choice(row[0],row[3],row[1])
		var entry=app.action(stack,line,_recall.bind(row,who))
		entry.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		count+=1
	if not count:_note(stack,Book.pick("一起度过的时光，会在这里留下日期和一句话。","Spend some time together to leave a dated note here."))

func _recall(row:Array,who:int):
	var stack=_panel(_title(row[0],row[1]),_journal.bind(who))
	_note(stack,_stamp(row[1])+"   "+Book.clock(row[2])+"    ·    "+_choice(row[0],row[3],row[1]),23,app.RED)
	_scene(stack,_speaker(row[0],row[1]),_reply(row))
	if row[0]<GIFT:_note(stack,_reply(row,true),22)
	app.action(app.flow(stack),Book.pick("回到今天","Back to today"),open)

func _scene(stack:Node,who:int,line:String):
	var row=HBoxContainer.new()
	row.add_theme_constant_override("separation",18)
	stack.add_child(row)
	if who>=0:app.photo(row,app.staff_portrait(12+who),Vector2(152,158),line)
	var body=app.column(row)
	if who>=0:app.text(body,_name(who),21,app.RED)
	_note(body,line,23,app.INK)

func _skip(day:int):
	var target=mini(Book.db.graduation,day) if hero.day<Book.db.graduation else day
	var stack=app.panel(_stamp(target),open,864,358)
	_note(stack,Book.pick("快进 %d 天，未上的课会记缺席，约定也可能错过。","Skip %d days? Unattended classes count as absences and plans may be missed.")%(target-hero.day),23,app.RED)
	if target!=day:_note(stack,Book.pick("先停在毕业典礼当天。","You’ll stop for graduation first."))
	app.action(stack,Book.pick("确认快进","Confirm skip"),Callable(app,"sleep_until").bind(target))

func _birthdays():
	var stack=_panel(Book.pick("生日提醒","Birthdays"),open)
	_note(stack,Book.pick("每年生日当天，在客厅亲手交给家人。商业街能买到礼物，也可以自己画卡片。","Give a present downstairs on their birthday each year. Shop on Main St or draw a card."))
	for who in 3:
		var day=int(hero.day)
		while day<100000:
			var date=Book.calendar(day)
			if [date.month,date.num]==Stories.BIRTHDAYS[who] and (day!=hero.day or not _done(GIFT+who)):break
			day+=1
		var row=app.flow(stack)
		app.text(row,_title(GIFT+who,hero.day)+"   ·   "+_stamp(day),22,app.INK)
		if day==hero.day:_button(row,GIFT+who,true)
		elif day<100000:app.action(row,Book.pick("快进","Skip to"),_skip.bind(day))
		var gift=_last(GIFT+who)
		if gift:_note(stack,Book.pick("上次的礼物","Last gift")+"    "+_choice(gift[0],gift[3],gift[1])+"   /   "+_reply(gift),18)

func _weekends():
	var stack=_panel(Book.pick("周末计划","Weekend plans"),open)
	_note(stack,Book.pick("周六妈妈关店后 15:30，周日早饭后 09:00，客厅集合。18:00 前回家。一天只能选一趟。","Meet downstairs after Mom closes on Sat at 15:30, or after breakfast on Sun at 09:00. One trip per day, back by 18:00."))
	if state.plan:
		_note(stack,_plan_line(),22,app.RED)
		var links=app.flow(stack)
		if state.plan[0]==hero.day and not _missed():_button(links,state.plan[1],true)
		elif state.plan[0]>hero.day:app.action(links,Book.pick("快进","Skip to"),_skip.bind(state.plan[0]))
		app.action(links,Book.pick("清除约定","Clear plan"),_plan.bind(-1,-1))
		if not _missed():_note(stack,Book.pick("换日期前，先告诉家人取消原来的约定。","Clear the existing plan before picking another date."),18)
	for offset in 15:
		var day=int(hero.day)+offset
		if day>100000 or day%7<5:continue
		var date=Book.calendar(day)
		var row=app.flow(stack)
		app.text(row,_stamp(day)+"   "+Book.word(Book.db.skies[date.weather]),20,app.TEAL).custom_minimum_size.x=310
		if offset==0:
			if (state.plan and state.plan[0]==day):continue
			for kind in [SHOP,TRIP]:_button(row,kind)
		elif not state.plan or _missed():
			for kind in [SHOP,TRIP]:
				app.action(row,Book.pick("约","Plan ")+_title(kind,day),_plan.bind(day,kind))

func _plan(day:int,kind:int):
	if day<0:state.plan=[]
	elif day>hero.day and day<=mini(hero.day+14,100000) and day%7>=5 and kind in [SHOP,TRIP] and (not state.plan or _missed()):
		state.plan=[day,kind]
	else:return
	Book.save()
	_weekends()

func _show(kind:int):
	var stack=_panel(_title(kind,hero.day)+"   ·   "+Book.clock(hero.time),open)
	if _done(kind):
		var row=_last(kind)
		_note(stack,_stamp(row[1])+"    ·    "+_choice(kind,row[3],row[1]),23,app.RED)
		_scene(stack,_speaker(kind,row[1]),_reply(row,true))
		app.action(app.flow(stack),Book.pick("家庭相簿","Family journal"),_journal)
		return
	var reason=_blocked(kind)
	if reason:
		_note(stack,reason,23,app.RED)
		var links=app.flow(stack)
		_navigate(links)
		var slot=_current_window(kind)
		if reason==_time_hint(kind) and slot and hero.time<slot[0]:
			app.action(links,Book.pick("等到 ","Wait until ")+Book.clock(slot[0]),_wait.bind(kind,slot[0]))
		if kind in [SHOP,TRIP]:app.action(links,Book.pick("周末计划","Weekend plans"),_weekends)
		if kind<GIFT:
			var previous=_chapter(_speaker(kind,hero.day))-1
			if previous>=0:_scene(stack,_speaker(kind,hero.day),_reply(_last(kind-kind%5+previous),true))
		return
	var status=_timing(kind)+"    ·    "+Book.pick("结束 ","Finish ")+Book.clock(hero.time+_duration(kind))
	if _effort(kind):status+=Book.pick("    体力 −","    Energy −")+str(_effort(kind))
	_note(stack,status)
	if kind<GIFT:
		var who=_speaker(kind,hero.day)
		if kind%5<Book.today.grade:
			_note(stack,Book.pick("一起回忆这一年的事","Looking back together")+"   ·   "+Book.word(Book.db.grades[kind%5]),19)
		if kind%5:_note(stack,_reply(_last(kind-1),true),20,app.RED)
		if kind%5==4 and hero.future in [0,1,2]:
			_note(stack,Book.pick("你的毕业去向","After graduation")+"   ·   "+Book.word(Book.db.pathways[hero.future]),18)
		_scene(stack,who,Book.word(_story(kind)[1]))
		_pair(stack,kind)
	elif kind<MONTH:_gifts(stack,kind)
	elif kind==MONTH:
		var scene=_season(hero.day)
		_scene(stack,scene[0],Book.word(scene[2]))
		_pair(stack,kind,0,["  + "+app.Home.name_of(Stories.STOCK[Book.today.month-1]),Book.pick("  体力 +8","  Energy +8")])
	elif kind==LIGHTS:
		_scene(stack,2,Book.pick("这盆小松树只比我的铅笔高一点。把灯挂到窗台上，回家的人隔着街就能看见。留到一月三号，好吗？","Our little fir is barely taller than a pencil. Let’s light the sill so we can spot home from across the street. Until January third?"))
		var previews=app.flow(stack)
		for style in 2:
			var side=app.column(previews)
			var sample=Control.new()
			sample.custom_minimum_size=Vector2(274,135)
			side.add_child(sample)
			sample.draw.connect(Pixels.preview.bind(sample,style))
			app.action(side,_choice(kind,style,hero.day),_commit.bind(kind,style),true)
	elif kind==SHOP:
		_scene(stack,1,Book.pick("我负责晚饭，你来挑一样额外的东西。妹妹推车，爸爸负责把车从零食区推出来。","I’ve got dinner covered. Pick one extra for the cart. Sis pushes, Dad steers us out of the candy aisle."))
		_note(stack,Book.pick("商业街往返  ·  零用钱 $","Main St round trip  ·  Pocket money $")+str(int(hero.money)))
		var row=app.flow(stack)
		for option in 3:
			var label=_choice(kind,option,hero.day)+"  $"+str(COSTS[option])
			app.action(row,label,_commit.bind(kind,option)).disabled=hero.money<COSTS[option]
		_note(stack,Book.pick("带回苹果 ×2 和牛奶 ×1，或给自己留下一本手账或一条腕带。","Take home two apples and milk, or keep one of the notebooks or wristbands."),18)
	elif kind==TRIP:_trips(stack)
	elif kind==GAME:_game(stack)
	elif kind==LESSON:
		var level=_rank()
		_scene(stack,2,Book.word([["我一看球就看不到人了。你帮我看三次，我来打，好不好？","When I watch the ball I lose track of people. Call three plays for me?"],["我会找空位了。这次先别告诉我，让我自己猜，再跟你对答案。","I can spot a gap! Let me guess, then we’ll compare."],["我把队里的三次进攻画下来了。你看，哪一球该自己来？","I drew three plays from practice. Which one should I take myself?"],["明天要带新人练，我来画防守。你来给他们讲怎么读球。","I’m coaching tomorrow. I’ll draw the defense, you teach them how to read it."]][level]))
		_note(stack,_rank_text())
		app.action(app.flow(stack),Book.pick("开始三球练习","Start three plays"),_drill.bind(0,0,""),true)
		app.arcade.decorate(stack,LESSON)
	elif kind==PET:
		var dog=bool(hero.pet)
		var line=Book.pick("小狗把鼻尖搭在你膝上，一只耳朵还朝着门口。","Your dog rests a chin on your knee, one ear cocked toward the door.") if dog else Book.pick("小猫打着呼噜，尾巴尖在你手背上打了个问号。","Your cat purrs, curling a question mark across your hand.")
		_note(stack,line,24,app.INK)
		if _last(PET):
			var last=_last(PET)
			_note(stack,Book.pick("上次一起","Last time")+"   ·   "+_choice(PET,last[3],last[1]))
		_note(stack,Book.pick("已陪伴 %d 天。三天后，它会系上你挑的颜色。","Days together %d. On day three your companion wears your choice of color.")%state.care)
		_pair(stack,kind,2 if dog else 0,[Book.pick("  ·  红","  ·  Red"),Book.pick("  ·  蓝","  ·  Blue")])

func _pair(stack:Node,kind:int,first=0,suffix=["",""]):
	var row=app.flow(stack)
	for n in 2:
		var label=_choice(kind,first+n,hero.day)+suffix[n]
		app.action(row,label,_commit.bind(kind,first+n),n==0)

func _wait(kind:int,target:int):
	var stack=app.panel(Book.pick("等到 ","Wait until ")+Book.clock(target),_show.bind(kind),805,328)
	_note(stack,Book.pick("这段时间没上的课会记缺席，也可能错过约定。","Waiting counts unattended classes as absences. You may also miss plans."),22,app.RED)
	app.action(stack,Book.pick("确认等待","Wait"),func():
		if target<=hero.time:return
		Book.advance(target-hero.time)
		var caught=app.School.process_time()
		Book.save()
		app.world.queue_redraw()
		if caught or hero.school.pending>=0:app.hud()
		else:_show(kind))

func _family_gifts(who:int):
	if who not in app.world.relatives() or _birthday(who):return
	var stack=_panel(_name(who),app.hud)
	CornerGifts.options(app,stack,85+who,_family_give.bind(who))

func _family_give(item:int,who:int):
	if who not in app.world.relatives() or _birthday(who):return
	var receipt=CornerGifts.present(85+who,item,false)
	if receipt:app.family_dialog(who,CornerGifts.reply(85+who,item)+"  "+receipt,false)

func _birthday_corner(item:int,kind:int):
	_commit(kind,5+item)

func _stock(option:int) -> int:
	return int(hero.gifts) if option==0 else int(hero.presents[option-1])

func _gifts(stack:Node,kind:int):
	var who=kind-GIFT
	_scene(stack,who,_echo(who))
	var last=_last(kind)
	if last:_note(stack,Book.pick("上个生日","Last birthday")+"   ·   "+_reply(last))
	_note(stack,Book.pick("选一件送出。手绘卡不消耗物品。","Pick one gift. Drawing a card uses no items."))
	var row=app.flow(stack)
	for i in 5:
		var label=_choice(kind,i,hero.day)
		if i<4:label+=" × "+str(_stock(i))
		app.action(row,label,_commit.bind(kind,i),i==4).disabled=i<4 and _stock(i)<1
	CornerGifts.options(app,stack,85+who,_birthday_corner.bind(kind))

func _routes() -> Array:
	return [2,1] if Book.today.weather in [2,3,4,5] else [0,3,1]

func _trips(stack:Node):
	_note(stack,Book.word(Book.db.skies[Book.today.weather])+"    ·    "+Book.pick("全家往返，路费由爸妈出。坏天气就去室内。","Round trip, parents cover fares. Indoor stops in bad weather."))
	var stops=HBoxContainer.new()
	stops.add_theme_constant_override("separation",16)
	stack.add_child(stops)
	for choice in _routes():
		var area=[19,26,15,13][choice]
		var side=app.column(stops)
		app.photo(side,Book.atlas(load("res://art/atlas.png"),area%7,floori(area/7.0),7,5,3),Vector2(230,151))
		app.action(side,_choice(TRIP,choice,hero.day),_commit.bind(TRIP,choice),true)
	_note(stack,Book.pick("厨柜里腾出了位置。野餐带回苹果，电影带回曲奇，图书馆带回牛奶，码头带回苹果。","Bring an apple back from a picnic or the pier, cookies from the movie, or milk from the library café."),18)

func _broadcast() -> int:
	var sport=int(hero.day)%5
	var latest=-1
	for i in 5:
		if hero.matchDay[i]>latest and hero.matchDay[i]<=hero.day and hero.results[i] in [1,2]:
			latest=int(hero.matchDay[i])
			sport=i
	if latest>=0 and hero.day-latest<=7:return sport*6+int(hero.results[sport])*2
	return int(hero.day)%5*6

func _game(stack:Node):
	var code=_broadcast()
	var sport=floori(code/6.0)
	var text=Book.word([["转播刚开场，沙发上已经摆好了四个杯垫。","The broadcast starts. Four coasters line the sofa."],["这场你赢了。能认出妹妹的加油声吗？","You won this one. Can you pick out your sister cheering?"],["这场你输了。要不要看看比分以外的东西？","You lost this one. Let’s look beyond the score." ]][floori((code%6)/2.0)])
	if code%6:text=_stamp(hero.matchDay[sport])+"   ·   "+text
	_note(stack,Book.word(Book.db.clubs[sport])+"   /   "+text,21,app.INK)
	var screen=Playfield.new()
	screen.setup_court(0,0,0,sport)
	stack.add_child(screen)
	var controls=app.flow(stack)
	var clap=app.action(controls,Book.pick("空格 · 加油！","Space · Cheer!"),screen.clap,true)
	app.town.hotkey(clap,KEY_SPACE)
	_note(controls,Book.pick("指针到黄区时加油，连续命中得高分。每拍一次。","Cheer in the gold zone. Once per beat. Chain hits to score."),18,app.INK)
	var speed=app.action(controls,Book.pick("慢速","Slow"),Callable())
	speed.pressed.connect(func():
		screen.slow=not screen.slow
		speed.text=Book.pick("正常速度","Normal") if screen.slow else Book.pick("慢速","Slow"))
	_note(stack,Book.word([["弱侧有人空切。妈妈按下暂停，问是谁把防守人引开的。","A weak-side cut. Mom pauses to see who drew the defender."],["二传背对球网，妹妹猜下一球会落在后排。","The setter turns away. Sis bets on the back row."],["边锋突然回撤，爸爸在沙发扶手上画出了空当。","A winger drops back. Dad traces the opening on the armrest."],["跑卫刚转身，妈妈先在毯子上点出了缺口。","Mom points to a gap on the blanket as the runner turns."],["底线的回球越打越深，妹妹已经往沙发后面退了。","Each return lands deeper. Sis has backed up behind the couch."]][sport]))
	_pair(stack,GAME,code,[Book.pick("  ·  亲近爸爸","  ·  Dad +1"),Book.pick("  ·  亲近妹妹","  ·  Sis +1")])
	app.arcade.decorate(stack,sport)

func _rank() -> int:
	return int(state.skill>=3)+int(state.skill>=8)+int(state.skill>=15)

func _rank_text() -> String:
	var title=Book.word([["初学","Rookie"],["轮换","Rotation"],["首发","Starter"],["小教练","Junior coach"]][_rank()])
	return title+Book.pick("    ·    累计读对 %d 球    ·    3 / 8 / 15 球晋级","    ·    %d good reads    ·    Advance at 3, 8 and 15")%state.skill

func _answer(turn:int) -> int:
	var day=int(hero.day)
	return (day+state.skill+turn*(1+floori(day/3.0)%2))%3

func _drill(turn:int,score:int,feedback:String,points:int=0,combo:int=0):
	var stack=_panel(Book.pick("客厅战术板","Living room playbook")+"    %d / 3"%(turn+1),_show.bind(LESSON))
	var correct=_answer(turn)
	var row=HBoxContainer.new()
	row.add_theme_constant_override("separation",24)
	stack.add_child(row)
	var board=Playfield.new()
	board.setup_court(correct,points,combo)
	board.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	row.add_child(board)
	var side=app.column(row)
	_note(side,Book.pick("金色持球的是妹妹，蓝色是队友，红色是防守。","Sis has the ball in gold. Blue is her teammate. Red marks defenders."),20)
	_note(side,Book.word([["两名防守一起扑来，队友在左侧举手。","Two defenders close in. A teammate waves on the left."],["队友被盯住，篮下没人，离篮筐还很远。","Her teammate is covered. The lane is empty and the hoop is far away."],["队友被盯住，内线站着高个。妹妹在熟悉的近投点，面前没人。","A tall player guards the rim. Her teammate is covered. Sis is open at her favorite short jumper."]][correct]),22,app.INK)
	_note(side,Book.pick("读对 %d 球","Good reads %d")%score,20,app.RED)
	if feedback:_note(stack,feedback,19)
	var answers=app.flow(stack)
	for option in 3:
		var label=Book.word([["传给队友","Pass"],["运球突破","Drive"],["原地投篮","Shoot"]][option])
		var button=app.action(answers,label,_launch.bind(board,turn,score,option))
		app.town.hotkey(button,KEY_1+option)
		button.custom_minimum_size.x=152
		button.accessibility_name=str(option+1)+"   "+label
	_note(answers,Book.pick("按 1 / 2 / 3 或点选，黄区加分。","Tap or use 1 / 2 / 3. Gold gives bonus points."),18,app.INK)
	_note(stack,Book.pick("三球结束后才结算。退出可以重新练习。","Time and energy are spent after all three plays. You can leave and retry."),18)

	app.arcade.decorate(stack,LESSON,combo)

# The throw belongs to this board. Closing it cancels the pending play.
func _launch(board,turn:int,score:int,option:int):
	if not is_instance_valid(board) or not board.is_inside_tree() or board.blocked or _blocked(LESSON):return
	board.blocked=true
	board.action=option
	board.strike(option==_answer(turn))
	Music.cue(&"ball")
	var play=board.create_tween()
	play.tween_interval(.46)
	play.tween_callback(_finish_throw.bind(board,turn,score,option,hero))

func _finish_throw(board,turn:int,score:int,option:int,owner:Dictionary):
	if not is_instance_valid(board) or not board.is_inside_tree() or not is_same(owner,hero):return
	_coach(turn,score,option,board.points,board.combo)

func _coach(turn:int,score:int,option:int,points:int=0,combo:int=0):
	if _blocked(LESSON):return
	var correct=_answer(turn)
	var hit=option==correct
	var feedback=Book.pick("读对了！","Good read! ") if hit else Book.pick("再试试。","Try again. ")
	feedback+=Book.word([["被夹击就传给空位的队友。","Pass to the open player when trapped."],["离得远又有空当，先带球靠近篮筐。","An open lane is a chance to drive closer."],["篮下有人守，近距离空位可以直接投。","Take the open short jumper when the rim is guarded."]][correct])
	if turn<2:_drill(turn+1,score+int(hit),feedback,points,combo)
	else:
		feedback+=Book.pick("    得分 %06d   ·   连击 ×%d","    SCORE %06d   ·   COMBO ×%d")%[points,combo]
		_commit(LESSON,score+int(hit),feedback)

func _commit(kind:int,option:int,feedback=""):
	# Check again on activation, including inventory and the exact time left in the slot.
	if kind<0 or kind>PET or option<0 or option>=_options(kind) or _blocked(kind):return
	if kind==TRIP and option not in _routes():return
	if kind==GAME and option-option%2!=_broadcast():return
	if kind==PET and (option>=2)!=bool(hero.pet):return
	if kind==SHOP and hero.money<COSTS[option]:return
	if kind>=GIFT and kind<MONTH and option<4 and _stock(option)<1:return
	var who=_speaker(kind,hero.day)
	var members=[who]
	var extra=""
	var mood=hero.mood
	var energy=hero.energy
	var previous_rank=_rank()
	if kind in [MONTH,LIGHTS,SHOP,TRIP,GAME]:members=[0,1,2]
	if kind==PET:members=[]
	if kind>=GIFT and kind<MONTH and option>=5:
		extra=CornerGifts.present(85+who,option-5,true)
		if not extra:return
		members=[] # present() already applied the actual signed family score.
		app.world.life.react(85+who,10 if CornerGifts.rating(85+who,option-5)<0 else 11)
	elif kind>=GIFT and kind<MONTH and option<4:
		if option==0:hero.gifts-=1
		else:hero.presents[option-1]-=1
		extra="−1  "+_choice(kind,option,hero.day)
	elif kind==MONTH:
		if option==0:
			var item=Stories.STOCK[Book.today.month-1]
			app.Home.add(item)
			extra="+1  "+app.Home.name_of(item)
		else:hero.energy=mini(100,hero.energy+8)
	elif kind==SHOP:
		hero.money-=COSTS[option]
		extra="−$%d   "%COSTS[option]
		if option==0:
			app.Home.add(5,2)
			app.Home.add(12)
			extra+="+2 "+app.Home.name_of(5)+"   +1 "+app.Home.name_of(12)
		else:
			var present=2 if option==1 else 1
			hero.presents[present-1]+=1
			extra+="+1 "+Book.word(Book.db.gifts[present])
	elif kind==TRIP:
		var snack=[5,13,12,5][option]
		app.Home.add(snack)
		extra="+1  "+app.Home.name_of(snack)
	elif kind==LESSON:state.skill+=option
	elif kind==PET:
		state.care+=1
		state.ribbon=option%2
		hero.pets_day=int(hero.day)
		hero.energy=mini(100,hero.energy+5)
		app.world.companion.play_together(option%2==0)
		if state.care==3:extra=Book.pick("新领巾！","A new bandana!")
	if kind in [SHOP,TRIP] and state.plan and state.plan[0]==hero.day:
		state.kept+=1
		state.plan=[]
		extra+=Book.pick("   ·   如约出发","   ·   Plan kept")
	hero.energy=maxi(0,hero.energy-_effort(kind))
	hero.mood=mini(100,hero.mood+(12 if kind in [GAME,PET,LIGHTS,TRIP] else 7))
	for person in members:
		var gain=2 if kind>=GIFT and kind<MONTH else 1
		if kind==GAME and person==(0 if option%2==0 else 2):gain+=1
		hero.family[person]+=gain
		app.world.life.react(85+person,11 if gain>1 else 1)
	_remember(kind,option)
	var row=state.records.back()
	Book.advance(_duration(kind))
	var caught=app.School.process_time()
	var saved=Book.save()
	app.world.queue_redraw()
	if caught or hero.school.pending>=0:
		app.hud()
		return
	Music.chime(3 if kind in [PET,LESSON] else 1)
	var stack=_panel(_title(kind,row[1])+"    ·    "+Book.clock(row[2])+"–"+Book.clock(hero.time),open)
	_note(stack,_choice(kind,option,row[1]),23,app.RED)
	if feedback:_note(stack,feedback)
	_scene(stack,who,_reply(row))
	if kind==LESSON:_note(stack,(Book.pick("晋级！","Promoted! ") if previous_rank<_rank() else "")+_rank_text(),21,app.RED)
	if extra:_note(stack,extra)
	if not saved:_note(stack,Book.pick("自动存档失败，请在设置里重试。","Autosave failed. Retry in Settings."),20,app.RED)
	var stats=Book.pick("心情 %+d    体力 %+d","Mood %+d    Energy %+d")%[int(hero.mood-mood),int(hero.energy-energy)]
	for person in members:
		var bonus=kind>=GIFT and kind<MONTH or (kind==GAME and person==(0 if option%2==0 else 2))
		stats+="    "+_name(person)+(" +2" if bonus else " +1")
	_note(stack,stats,19)
	var links=app.flow(stack)
	app.action(links,Book.pick("回到家里","Back home"),Callable(app,"hud"),true)
	app.action(links,Book.pick("家庭日历","Family calendar"),open)
	if kind==SHOP and option==0:app.action(links,Book.pick("去烤箱看看","Check the oven"),Callable(app,"house_object").bind(11))

	if kind in [LESSON,GAME]:app.arcade.decorate(stack,kind)

# Called from World.draw_house, in 1280 × 720 house coordinates before sparkle labels.
func draw(canvas):
	if not app or not app.Home.at_home() or not hero.house.floor or not hero.has("kinship"):return
	if Book.today.month==12 or (Book.today.month==1 and Book.today.num<=3):
		var row=_last(LIGHTS)
		if row and Book.calendar(row[1]).year==Book.today.year-int(Book.today.month==1):
			Pixels.fir(canvas,Vector2(917,202),row[3],canvas.elapsed)
	var who=_birthday_today()
	if who>=0:Pixels.cake(canvas,Vector2(438,339),_done(GIFT+who),canvas.elapsed)

func sofa(row:Node):
	_button(row,GAME)

func pet_time(row:Node):
	_button(row,PET)
