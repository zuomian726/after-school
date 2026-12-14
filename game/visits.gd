extends RefCounted

const Neighbours=preload("res://game/neighbours.gd")
const Story=preload("res://game/visits_stories.gd")
const Room=preload("res://game/visits_room.gd")
const TALK=0
const DESK=1
const CHEST=2
const BED=3
const COST=[5,10,5,5]
const TRAVEL=5
const HEARTS=2

var app
var _guest=-1
var hero:Dictionary:
	get:return Book.hero

func setup(owner):
	app=owner

# plan = [student, day]. A saved invitation doubles as a return ticket until
# the end of that evening. The player's real address never changes.
static func fresh() -> Dictionary:
	return {"plan":[],"rooms":{}}

static func _in_range(value,low:int,high:int) -> bool:
	return value is int and value>=low and value<=high

static func valid(value) -> bool:
	if not value is Dictionary or value.size()!=(3 if value.has("mail") else 2):return false
	if not Neighbours.valid_mail(value.get("mail",{})):return false
	var plan=value.get("plan")
	if not plan is Array or plan.size() not in [0,2]:return false
	if plan and (not _in_range(plan[0],0,24) or not _in_range(plan[1],0,100000)):return false
	var rooms=value.get("rooms")
	if not rooms is Dictionary or rooms.size()>85:return false
	for key in rooms:
		if not key is String or key.length()>2 or not key.is_valid_int():return false
		if str(int(key))!=key or int(key)<0 or int(key)>=85:return false
		var record=rooms[key]
		if not record is Dictionary or record.size()!=4:return false
		if not _in_range(record.get("day"),0,100000):return false
		if not _in_range(record.get("count"),1,record.day+1):return false
		if not _in_range(record.get("done"),0,15) or not _in_range(record.get("story"),0,2):return false
		if record.done&4 and (record.story!=1 or (record.done&3)!=3):return false
		if record.story==1 and record.done&1 and not record.done&4:return false
		if record.story==2 and record.count<2:return false
	return true

func _state() -> Dictionary:
	if not hero.has("visits"):hero.visits=fresh()
	return hero.visits

func record(index:int) -> Dictionary:
	return _state().rooms.get(str(index),{"day":-1,"count":0,"done":0,"story":0})

func _stamp(day:int) -> String:
	var date=Book.calendar(day)
	return "%d/%d  "%[date.month,date.num]+app.School.weekday(day)

# Private trips take two minutes per block beyond dinner. The first
# overnight stop marks the student's neighborhood, never the player's.
static func _travel(a:int,b:int) -> int:
	return 2*(absi(a%7-b%7)+absi(floori(a/7.0)-floori(b/7.0)))

# Reads [minute, area, task] triples without rebuilding or changing a route.
# Dinner out (13) and family supper (0) both occur before the final rest.
static func window_for(plan:Array) -> Array:
	if plan.size()<3:return []
	var home=plan[0][1]
	for slot in range(1,plan.size()-1):
		var supper=plan[slot]
		if supper[0]<1080 or supper[2] not in [0,13]:continue
		var following=plan[slot+1]
		var start=supper[0]+20+_travel(supper[1],home)
		var end=following[0]
		if following[2]!=0:end-=5+_travel(home,following[1])
		return [start,end] if start+TRAVEL+COST[TALK]<=end else []
	return []

static func schedule_override(index:int,minute:float,plan:Array) -> Array:
	if index<0 or index>=25:return []
	var h=Book.hero
	if h.get("visits",{}).get("plan",[])!=[index,int(h.day)]:return []
	if h.house.visitors==[index,int(h.day)]:return []
	if Book.Bonds.walking(index) and minute<h.circle.walk[1]:return []
	var slot=window_for(plan)
	if not slot or minute<slot[0] or minute>=slot[1]:return []
	return [slot[1],plan[0][1],-1,0,Vector2(640,356),"在自己房间等你来做客","Expecting you at home"]

func _window(index:int) -> Array:
	return window_for(app.world.schedule.make_plan(index))

func _evening(index:int) -> String:
	var plan=app.world.schedule.make_plan(index)
	for i in range(1,plan.size()-1):
		var supper=plan[i]
		if supper[0]<1080 or supper[2] not in [0,13]:continue
		var text=Book.clock(supper[0])+"  "
		text+=Book.pick("在家吃晚餐","Dinner at home") if supper[2]==0 else Book.pick("晚餐 · ","Dinner at ")+Book.place(supper[1])
		if plan[i+1][2]==9:text+="    "+Book.clock(plan[i+1][0])+Book.pick("  去看电影","  Movie")
		return text
	return ""

func _hours(window:Array) -> String:
	if not window:return Book.pick("今晚不在家","Away tonight")
	return Book.clock(window[0])+" – "+Book.clock(window[1])

func _cost(index:int) -> int:
	return 0 if record(index).day==hero.day else TRAVEL

func _expired() -> bool:
	var plan=_state().plan
	if not plan or plan[1]>hero.day:return false
	if plan[1]<hero.day:return true
	var window=_window(plan[0])
	return not window or _too_late(plan[0],window[1])

func _too_late(index:int,end:int) -> bool:
	return hero.time+TRAVEL+COST[TALK]>end if _cost(index) else hero.time>=end

func _relationship(index:int) -> String:
	if not hero.met[index] or Book.Feelings.value(index)<HEARTS:
		return Book.pick("先认识彼此，好感达到 2 再约。聊天或送喜欢的礼物可以增进感情。","Meet first and reach 2 hearts by chatting or giving a favorite gift.")
	var bond=hero.circle.people.get(str(index),{})
	if bond.get("late",-1)>=0 or bond.get("split",-1)>=0 and not bond.get("reunited",0):
		return Book.pick("有件事还没说开。先在对话里聊聊那天。","Let’s talk about what happened first. Choose Talk it over in chat.")
	return ""

func _tonight(index:int) -> String:
	var visitors=hero.house.visitors
	if visitors==[index,int(hero.day)]:return Book.pick("今天已经来你家做客了，改天再来我家吧。","I’m visiting your place today. Let’s do mine another day.")
	var window=_window(index)
	if not window or _too_late(index,window[1]):
		return Book.pick("今晚已经太迟了，明天再约吧。","Too late for tonight. How about tomorrow?")
	return ""

func _blocked(index:int) -> String:
	var why=_relationship(index)
	if why:return why
	why=_tonight(index)
	if why:return why
	if hero.get("school",{}).get("pending",-1)>=0:
		return Book.pick("老师在等你，先去见老师。","See the teacher first.")
	if Book.today.school and hero.time<app.School.ENDS[-1]:
		return Book.pick("预约已记下。放学后再从「今天」出发。","You’re on the list. Open Today after school to leave.")
	if hero.circle.walk and hero.circle.walk[1]>hero.time:
		return Book.pick("先结束这次同行，再去做客。","Finish walking together first.")
	var meeting=hero.circle.meeting
	if meeting and meeting[1]==hero.day and hero.time<=Book.Bonds.END:
		return Book.pick("今天还有约，先赴约或提前告诉对方。","Keep or cancel today’s earlier meeting first.")
	return ""

func _button(parent:Node,label:String,callback:Callable,primary=false):
	# Detached menu buttons can still emit during this frame or after loading.
	var owner_state=hero
	return app.action(parent,label,func():
		if is_instance_valid(parent) and parent.is_inside_tree() and is_same(owner_state,hero):
			callback.call()
	,primary)

func offer(stack:Node,index:int):
	if district(index)<0:return
	if index>=25:
		_button(stack,Book.pick("拜访住家","Visit home"),door.bind(index))
		return
	var plan=_state().plan
	var booked=plan and plan[0]==index and not _expired()
	var label=Book.pick("去你家做客","Visit your room")
	if booked:label=Book.pick("拜访约定","Visit plans")+"  "+_stamp(plan[1])
	_button(stack,label,open.bind(index),booked)

func agenda(stack:Node):
	var row=app.flow(stack)
	var plan=_state().plan
	_button(row,Book.pick("串门手账","Home visits")+"  %d/85"%_state().rooms.size(),_directory)
	if not plan:
		app.text(row,Book.pick("同学好感达 2 可预约。也可以去街区敲门，拜访镇上的居民。","Book with classmates at 2 hearts or knock on a neighbor’s door."),18,app.TEAL,true)
		return
	var expired=_expired()
	var when=_stamp(plan[1])
	if expired:when=Book.pick("已过期 · 重新约","Expired · Rebook")
	elif plan[1]==hero.day:when=_hours(_window(plan[0]))
	else:when+="  "+Book.pick("晚饭后","after dinner")
	_button(row,Book.person(plan[0])+"  ·  "+when,open.bind(plan[0]),not expired)

func _directory():
	var stack=app.panel(Book.pick("串门手账","Home visits")+"    %d / 85"%_state().rooms.size(),Callable(app,"hud"),1000,636)
	app.text(stack,Book.pick("选街道查看所有住户。到当地户外敲门，主人不在可以留言。下方可预约同学，回到「今天」查看或改约。","Choose a street to see its residents. Knock outdoors or leave a note. Book classmates below and manage invitations in Today."),20,app.TEAL,true)
	var blocks=app.flow(stack)
	for area in Neighbours.STREETS:
		_button(blocks,Book.word(Neighbours.STREETS[area]),street.bind(area))
	for met in [true,false]:
		for index in 25:
			if hero.met[index]!=met:continue
			var page=record(index)
			var row=app.flow(stack)
			_button(row,Book.person(index)+"   ♥ %d"%Book.Feelings.value(index),open.bind(index),_state().plan==[index,int(hero.day)])
			var title=Story.line(index,Story.TITLE) if met else Book.pick("还没认识","Yet to meet")
			if page.count:
				title+=Book.pick("    ·    到访 %d 次","    ·    %d visits")%page.count
				title+="    "+Book.pick(["一起找纪念物","还有下文","故事已收好"][page.story],["Find a keepsake","More next visit","Story complete"][page.story])
			app.text(row,title,20,app.TEAL,true)

func open(index:int):
	if district(index)<0:return
	if index>=25:
		door(index)
		return
	var stack=app.panel(Book.person(index)+"   ·   "+Book.pick("去同学家","Home visit")+"      "+_stamp(hero.day)+"   "+Book.clock(hero.time),Callable(app,"hud"),1024,650)
	var row=HBoxContainer.new()
	row.add_theme_constant_override("separation",18)
	stack.add_child(row)
	var why=_relationship(index)
	app.photo(row,app.Face.portrait(index,1 if not why else 7),Vector2(148,148))
	var side=app.column(row)
	app.text(side,Story.line(index,Story.TITLE)+"     ♥ %d    "%Book.Feelings.value(index)+Book.pick("信任 ","Trust ")+str(int(hero.trust[index])),23,app.RED,true)
	app.text(side,why if why else Story.line(index,Story.INVITE),22,app.INK,true)
	var plan=_state().plan
	var window=_window(index)
	app.text(side,address(index)+"    "+_evening(index),18,app.INK,true)
	app.text(side,Book.pick("今晚拜访时段  ","Visiting hours  ")+_hours(window),19,app.TEAL,true)
	var expired=_expired()
	if plan and not expired and plan[0]!=index:
		app.text(stack,Book.pick("已有一张邀请。想换人，请先取消原约定。","You have an invitation. Cancel it before changing hosts."),20,app.RED,true)
		_button(app.flow(stack),Book.person(plan[0])+"  ·  "+_stamp(plan[1]),open.bind(plan[0]))
	elif plan and not expired:
		app.text(stack,Book.pick("已约好  ","Reserved  ")+_stamp(plan[1])+"   ·   "+(_hours(window) if plan[1]==hero.day else Book.pick("晚饭后，当天看具体时间","After dinner. Check back that day for hours.")),21,app.RED,true)
		if plan[1]==hero.day:
			var block=_blocked(index)
			if block:app.text(stack,block,20,app.TEAL,true)
			else:
				var go=Book.pick("步行前往","Walk to ")+Book.place(district(index))
				_button(app.flow(stack),go,_enter.bind(index),true)
				app.text(stack,Book.pick("到门口后可等到约定时间，首次进屋用时 5 分钟。","Wait at the door if early. Allow 5 minutes for your first visit."),18,app.TEAL,true)
		_button(app.flow(stack),Book.pick("结束今天的拜访","End today’s visit") if record(index).day==hero.day and plan[1]==hero.day else Book.pick("取消预约","Cancel visit"),_cancel.bind(index))
	elif not why:
		if expired:app.text(stack,Book.pick("上次邀请已过期，可以重新约。","The last invitation expired. You can book again."),19,app.RED,true)
		var today_reason=_tonight(index)
		if today_reason:app.text(stack,today_reason,20,app.TEAL,true)
		var choices=app.flow(stack)
		if not today_reason:_button(choices,Book.pick("约今晚","Book tonight")+"   "+_hours(window),_book.bind(index,int(hero.day)),true)
		if hero.day<100000:_button(choices,Book.pick("约明天晚饭后","Tomorrow after dinner"),_book.bind(index,int(hero.day)+1))
	var page=record(index)
	var links=app.flow(stack)
	_button(links,Book.pick("串门手账","All visits"),_directory)
	if _local(index):_button(links,Book.pick("敲门","Knock"),door.bind(index))
	if page.story:_button(links,Book.pick("重读  ·  ","Recall  ·  ")+Story.line(index,Story.OBJECT),_recall.bind(index))

func _recall(index:int):
	var stack=app.panel(Book.person(index)+"   ·   "+Story.line(index,Story.OBJECT),open.bind(index),890,444)
	app.text(stack,Story.line(index,Story.STORY),23,app.INK,true)
	app.text(stack,Story.line(index,Story.RETURN) if record(index).story==2 else Book.pick("改天再来聊聊，会有下文。","Come chat another evening to hear what happened."),22,app.TEAL,true)

func _save_menu(index:int):
	if Book.save():open(index)
	else:app.info(Book.pick("未能存档","Save failed"),Book.pick("改动只保留在本次游戏中。请检查存储空间。","Changes are in memory only. Check your storage."),open.bind(index))

func _book(index:int,day:int):
	if index<0 or index>=25:return
	var data=_state()
	if data.plan and not _expired() or _relationship(index):return
	if day not in [int(hero.day),int(hero.day)+1] or day>100000:return
	if day==hero.day and _tonight(index):return
	data.plan=[index,day]
	_save_menu(index)

func _cancel(index:int):
	var plan=_state().plan
	if not plan or plan[0]!=index:return
	_state().plan=[]
	_save_menu(index)

func _enter(index:int):
	if app.screen!="menu" or _state().plan!=[index,int(hero.day)] or _blocked(index):return
	if _expired():return
	var street=district(index)
	var doorstep=app.wayfinder.LANE if street==22 else app.street_life.POST+Vector2(0,30)
	app.wayfinder.to_point(street,-2,doorstep,Book.pick("拜访","Visit ")+Book.person(index),_arrive.bind(index))

func _arrive(index:int):
	if not _local(index) or _state().plan!=[index,int(hero.day)]:return
	if _blocked(index) or _expired():
		open(index)
		return
	var window=_window(index)
	_start_room(index,window[1],maxf(0,window[0]-hero.time)+_cost(index))

func _start_room(index:int,closing:int,minutes:float):
	if _cost(index):
		var page=record(index)
		page.day=int(hero.day)
		page.count+=1
		page.done=0
		_state().rooms[str(index)]=page
		Book.remember(index,_stamp(hero.day)+"  ·  "+Story.line(index,Story.TITLE))
	Book.advance(minutes)
	app.School.process_time()
	var saved=Book.save()
	if hero.school.pending>=0:
		app.hud()
		return
	_guest=index
	var room=Room.new()
	room.setup(app,self,index,closing,saved)

func active(index:int) -> bool:
	return app.screen=="visit_room" and _guest==index and record(index).day==hero.day

func label(index:int,spot:int) -> String:
	match spot:
		TALK:return Book.pick("和%s聊聊","Talk to %s")%Book.person(index)
		DESK:return Story.line(index,Story.ACTIVITY)
		CHEST:return Story.line(index,Story.OBJECT)
		_:return Book.pick("靠着床沿歇一歇","Rest by the bed")

func _later(index:int) -> bool:
	var page=record(index)
	return page.story==1 and (page.done&(1<<CHEST))==0

func response(index:int,spot:int) -> String:
	var page=record(index)
	match spot:
		TALK:
			if page.story==2:return Story.line(index,Story.RETURN)
			return Story.line(index,Story.CHAT)
		DESK:return Story.line(index,Story.RESULT)
		CHEST:return Story.line(index,Story.STORY)
		_:
			if Book.today.weather==5:return Book.pick("把被角往这边拽一点。窗外的脚印快被雪填平了。","Pull the quilt closer. The snow’s filling in the footprints outside.")
			if Book.today.weather in [2,3]:return Book.pick("靠垫分你一个。听，大雨小雨打在窗台上，声音还不一样。","Take a cushion. Listen to the different notes the rain plays on the sill.")
			if hero.time>=1200:return Book.pick("关掉小灯，能看到街对面一扇扇窗户亮起来。","With the reading light off you can see windows lighting up across the street.")
			return Book.pick("被子上还有晒过的味道。我们坐了一会儿，谁也没急着说话。","The quilt still smells of sunshine. For a while neither of us needed to speak.")

func prompt(index:int,spot:int,closing:int) -> Dictionary:
	var page=record(index)
	if page.done&(1<<spot) or (spot==CHEST and page.story):
		return {"line":response(index,spot),"button":"","note":Book.pick("已记下  ·  重看不耗时","Remembered  ·  Free to reread")}
	if spot==CHEST and (page.done&3)!=3:
		var hint=Book.pick("先来和我说说话吧。","Come talk with me first.") if not page.done&1 else Book.pick("先一起试试书桌上的东西吧。","Let’s try the activity on my desk first.")
		return {"line":hint,"button":"","note":Book.pick("和主人一起打开","Open with your host")}
	if hero.time+COST[spot]>closing:
		return {"line":Book.pick("快到出门或休息的时间了。这件事留给下次吧。","I’m about to head out or turn in. Let’s save this for next time."),"button":"","note":Book.clock(closing)}
	var lines=[Story.line(index,Story.INVITE),Book.pick("桌上已经准备好了。一起试试？","Everything’s ready on the desk. Want to try?"),Book.pick("我想把它的故事讲给你听。","I’d like to tell you the story behind it."),Book.pick("坐一会儿吧，给你挪点地方。","Stay a minute. I’ll make room.")]
	var buttons=[Book.pick("聊聊今天","Chat"),Book.pick("一起试试","Try together"),Book.pick("一起打开","Open together"),Book.pick("歇一歇","Rest")]
	var notes=[Book.pick("信任 +1","Trust +1"),Book.pick("默契 +1","Bond +1"),Book.pick("好感 +1","Heart +1"),Book.pick("体力 +5，上限 100","Energy +5, max 100")]
	if index>=25:
		for i in 3:notes[i]=Book.pick("熟悉度 +1","Familiarity +1")
	if spot==TALK and _later(index):
		lines[0]=Book.pick("还记得上次给你看的东西吗？后来啊……","Remember what I showed you? Something happened…")
		buttons[0]=Book.pick("听听下文","Listen")
		if index<25:notes[0]+=Book.pick("  成长 +1","  Growth +1")
	return {"line":lines[spot],"button":buttons[spot],"note":str(COST[spot])+Book.pick(" 分钟  ·  "," min  ·  ")+notes[spot]}

func interact(index:int,spot:int,closing:int) -> Dictionary:
	if spot not in range(4) or not active(index) or prompt(index,spot,closing).button.is_empty():return {}
	var page=record(index)
	page.done|=1<<spot
	if index>=25 and spot!=BED:hero.familiarity[index-25]+=1
	match spot:
		TALK:
			if index<25:hero.trust[index]+=1
			if _later(index):
				page.story=2
				if index<25:hero.growth[index]+=1
				Book.remember(index,Story.line(index,Story.RETURN))
		DESK:
			if index<25:hero.bond[index]+=1
		CHEST:
			page.story=1
			Book.Feelings.spent(index)
			if index<25:hero.hearts[index]+=1
			Book.remember(index,Story.line(index,Story.OBJECT)+"  ·  "+Story.line(index,Story.STORY))
		BED:hero.energy=mini(100,hero.energy+5)
	Book.advance(COST[spot])
	app.School.process_time()
	return {"saved":Book.save()}

static func district(index:int) -> int:
	return Neighbours.district(index)

static func address(index:int) -> String:
	return Neighbours.address(index)

func _local(index:int) -> bool:
	return not Book.inside and Book.area==district(index)

func street(area:int):
	if area<0 or area>=35:return
	var stack=app.panel(Book.place(area)+"   ·   "+Book.pick("住家门牌","House numbers")+"     "+Book.clock(hero.time),Callable(app,"hud"),1000,634)
	_state()
	if not Neighbours.STREETS.has(area):
		app.text(stack,Book.pick("这一区没有住家。翻翻串门手账，看看附近的街道吧。","No homes here. Check Home visits for nearby streets."),21,app.INK,true)
	else:
		var here=Book.area==area and not Book.inside
		if here and app.get("residential")!=null:
			_button(app.flow(stack),Book.pick("沿街走走","Walk down the street"),app.residential.open_street.bind(area),true)
		app.text(stack,Book.pick("点门牌敲门。外出时可以留张纸条，晚上十一点后请轻声。","Tap a number to knock. Leave a note if they’re out. Quiet hours start at 11 pm.") if here else Book.pick("到这个街区的户外才能敲门。","Head outdoors in this district to knock."),19,app.TEAL,true)
		for index in 85:
			if district(index)!=area:continue
			var row=app.flow(stack)
			var number=Book.pick("%d号","No. %d")%(index+1)
			var end=Neighbours.closing(app.world.schedule,index)
			var button=_button(row,number+"   "+Book.person(index),door.bind(index),here and end>0)
			button.custom_minimum_size.x=246
			var label=Book.word(Neighbours.STREETS[area])+"    ·    "+Neighbours.hours(app.world.schedule,index)
			if Neighbours.card(index)[2]>=0:label+=Book.pick("    已留言","    Note left")
			elif record(index).count:label+=Book.pick("    到访 %d 次","    %d visits")%record(index).count
			app.text(row,label,19,app.TEAL).vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	_button(app.flow(stack),Book.pick("串门手账","Home visits"),_directory)

func door(index:int,back:Callable=Callable()):
	if district(index)<0:return
	_state()
	var reply=""
	var saved=true
	if _local(index) and Neighbours.closing(app.world.schedule,index)>0:
		var card=Neighbours.card(index)
		if card[0]!=hero.day or card[2]>=0:
			reply=Neighbours.greet(index)
			saved=Book.save()
	_show_door(index,reply,saved,back)

func _show_door(index:int,reply:String="",saved:bool=true,back:Callable=Callable()):
	if not back.is_valid():back=street.bind(district(index))
	var stack=app.panel(Book.person(index)+"   ·   "+address(index),back,960,562)
	var row=HBoxContainer.new()
	row.add_theme_constant_override("separation",20)
	stack.add_child(row)
	app.photo(row,app.Face.portrait(index,1),Vector2(148,148))
	var side=app.column(row)
	var schedule=app.world.schedule
	var end=Neighbours.closing(schedule,index)
	var profile=Book.pick("好感 ","Hearts ")+str(Book.Feelings.value(index)) if index<25 else Book.word(Book.db.jobs[(index-25)%12])+Book.pick("   ·   熟悉度 ","   ·   Familiarity ")+str(hero.familiarity[index-25])
	app.text(side,profile+"    ·    "+Neighbours.hours(schedule,index),20,app.TEAL,true)
	var here=_local(index)
	var actions=app.flow(stack)
	var card=Neighbours.card(index)
	if here and app.street_life.carried()==index:
		_button(actions,Book.pick("投进信箱","Deliver letter"),app.street_life.deliver.bind(index,false),true)
	if not here:
		_button(actions,Book.pick("去这个街区","Go to block"),app.change_area.bind(district(index)),true)
		app.text(side,Book.pick("到%s的户外，找到门牌就可以敲门。","Find the house number outdoors in %s to knock.")%Book.place(district(index)),21,app.INK,true)
	elif end<=0:
		app.text(side,Book.pick("屋里的灯熄了，别吵醒他们。","Lights out. Let them sleep.") if hero.time>=Neighbours.QUIET else Book.pick("敲了两下，没人应门。","Two knocks. No answer."),22,app.INK,true)
		if card[2]>=0:
			app.text(side,Book.pick("已留纸条  ·  ","Note left  ·  ")+Book.word(Neighbours.NOTES[card[2]]),19,app.TEAL,true)
		elif card[1]!=hero.day:
			app.text(side,Book.pick("在门缝里留张纸条？","Slip a note under the door?"),20,app.TEAL,true)
			for i in Neighbours.NOTES.size():
				_button(actions,Book.word(Neighbours.NOTES[i]),_note.bind(index,i,back))
	else:
		app.text(side,reply if reply else Story.line(index,Story.CHAT),22,app.INK,true)
		if index>=25 and not reply:
			app.text(side,Story.line(index,Story.INVITE),19,app.TEAL,true)
		var reason=_walk_block(index,end)
		if reason:app.text(side,reason,19,app.RED,true)
		else:_button(actions,Book.pick("进屋做客","Come inside")+"  ·  "+Story.line(index,Story.TITLE),_walk_in.bind(index),true)
	if not saved:app.text(stack,Book.pick("保存失败，进度暂时只保留在内存里。","Save failed. Progress is in memory only."),19,app.RED,true)
	var page=record(index)
	if page.count:app.text(stack,Book.pick("到访 %d 次","Visits %d")%page.count+"   ·   "+Story.line(index,Story.TITLE),19,app.TEAL,true)
	var links=app.flow(stack)
	if index<25:_button(links,Book.pick("拜访预约","Visit plans"),open.bind(index))
	if page.story:_button(links,Book.pick("重读  ·  ","Recall  ·  ")+Story.line(index,Story.OBJECT),_recall.bind(index))
	_button(links,Book.pick("返回街道","Back to street"),back)

func _note(index:int,kind:int,back:Callable=Callable()):
	if not _local(index) or kind not in range(Neighbours.NOTES.size()):return
	if Neighbours.closing(app.world.schedule,index)>0:return
	var card=Neighbours.card(index)
	if card[1]==hero.day or card[2]>=0:return
	Neighbours.write(index,[card[0],int(hero.day),kind])
	Book.remember(index,_stamp(hero.day)+Book.pick("  留言  ","  Note  ")+Book.word(Neighbours.NOTES[kind]))
	_show_door(index,"",Book.save(),back)

func _walk_block(index:int,end:int) -> String:
	if end<hero.time+COST[TALK]:return Book.pick("马上要出门或休息了，改天再来吧。","Time to leave or turn in. Come another day.")
	if index<25:
		var reason=_relationship(index)
		if reason:return reason
	if hero.get("school",{}).get("pending",-1)>=0:return Book.pick("先去见老师。","See the teacher first.")
	if Book.today.school and hero.time>=app.School.STARTS[0] and hero.time<app.School.ENDS[-1]:
		return Book.pick("放学后再来吧。","Come back after school.")
	if hero.circle.walk and hero.circle.walk[1]>hero.time:return Book.pick("请先结束同行。","Finish your walk together first.")
	var meeting=hero.circle.meeting
	if meeting and meeting[1]==hero.day and hero.time<=Book.Bonds.END:
		return Book.pick("今天还有约，先赴约吧。","Keep your earlier meeting first.")
	var plan=_state().plan
	if plan and plan[0]!=index and plan[1]==hero.day and not _expired():
		return Book.pick("今晚已有拜访约定，先赴约或取消预约。","Keep or cancel tonight’s visit first.")
	return ""

func _walk_in(index:int):
	if app.screen!="menu" or not _local(index) or Neighbours.card(index)[0]!=hero.day:return
	var end=Neighbours.closing(app.world.schedule,index)
	if _walk_block(index,end):return
	_start_room(index,end,0)
