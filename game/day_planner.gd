extends RefCounted
var app
var pending:Dictionary
var attempted:Dictionary
var retry_after=0
var retries=0
var viewed_page=0
var viewed_person=-1
var _list_offset=0
var list_view:WeakRef

func setup(owner):
	app=owner
	Relay.planned.connect(_result)

func update():
	if not app.playing:return
	Book.Daily.prepare()
	var d=Book.hero.daily
	if not app._use_relay or d.online or not pending.is_empty():return
	if not is_same(d,attempted):
		attempted=d
		retries=0
		retry_after=0
	if retries>=2 or Time.get_ticks_msec()<retry_after:return
	retries+=1
	retry_after=Time.get_ticks_msec()+60000
	pending=d
	if not Relay.plan(Book.Daily.PROMPT,Book.Daily.payload()):pending={}

func _result(text:String):
	var previous=pending
	pending={}
	if not app.playing or not app._use_relay or not is_same(previous,Book.hero.daily):return
	if not text.is_empty() and Book.Daily.apply(text):
		app.world.schedule.refresh()
		Book.save()
	var current=list_view.get_ref() if list_view else null
	if current and current.is_inside_tree():
		_show(viewed_person,_offset())

func badge() -> String:
	if not app._use_relay:return Book.pick("本地模式","Local")
	if Book.hero.daily.online:return Book.pick("今日安排由 AI 决定","AI plan received")
	if not pending.is_empty():return Book.pick("AI 正在安排今天","Planning online")
	return Book.pick("本地日程生效中","Local schedule active")

func open(page:int=0):
	update()
	Book.Daily.prepare()
	viewed_page=clampi(page,0,5)
	_list_offset=0
	_show(-1)

func _offset() -> int:
	var view=list_view.get_ref() if list_view else null
	return view.get_parent().scroll_vertical if view and view.is_inside_tree() else 0

func _detail(i:int):
	_list_offset=_offset()
	_show(i)

func _return_to_list():
	_show(-1,_list_offset)

func _hearts(i:int):
	app.hearts_view.open(i,_show.bind(-1,_offset()))

# 列表和详情在同一面板中切换。更新计划时只重建当前视图，不打断地图或心意页。
func _show(i:int,offset:int=-1):
	viewed_person=i
	var title=Book.pick("大家在做什么","Around town") if i<0 else Book.Feelings.label(i)+Book.pick("的行程"," · Today's route")
	title+="    %d/%d  %s    ·    "%[Book.today.month,Book.today.num,Book.clock(Book.hero.time)]+badge()
	var stack=app.panel(title,app.phone if i<0 else _return_to_list,1184,676)
	list_view=weakref(stack)
	stack.add_theme_constant_override("separation",8)
	var scroll:ScrollContainer=stack.get_parent()
	var fixed=app.column(scroll.get_parent())
	scroll.get_parent().move_child(fixed,scroll.get_index())
	fixed.add_theme_constant_override("separation",6)
	if i<0:_roster(fixed,stack)
	else:_timeline(fixed,stack,i)
	if offset>0 or i>=0 and offset<0:
		# 等字形换行与滚动范围确定后再定位，返回时恢复原来的阅读位置。
		await stack.get_tree().process_frame
		if not is_instance_valid(stack) or not stack.is_inside_tree():return
		if offset>0:scroll.scroll_vertical=offset
		else:
			var current=stack.get_node_or_null("CurrentStop")
			if current:scroll.scroll_vertical=maxi(0,int(current.position.y)-48)

func _place(i:int,now:Dictionary) -> String:
	var place=Book.place(now.area)
	if now.room==-4:return place+Book.pick(" · 在车上"," · On board")
	if now.room==-3:
		return Book.Visits.address(i)+Book.pick(" · 不便前往"," · No visits") if i<85 else place
	if now.room>=0:return place+Book.pick(" · %s 班教室"," · Class %s")%app.School.CLASSES[now.room]
	if now.room==-2:return place+Book.pick(" · 户外"," · Outside")
	if now.area==17:return place+Book.pick(" · 储物柜走廊"," · Locker hall")
	if i>=85:return place
	return place+Book.pick(" · 室内"," · Inside")

func _plan(i:int) -> String:
	var r=Book.hero.daily.rows[i]
	var where=23 if i>=85 else Book.Daily.PLACES[r[1]]
	var state=Book.pick("自由活动","Free time")
	if r[5]==2:return Book.Daily.title(i)
	elif r[5]==1:state=Book.pick("已完成","Completed")
	return "%s  %s–%s   %s  ·  %s"%[state,Book.clock(r[0]),Book.clock(r[0]+Book.Daily.DURATION),Book.place(where),Book.Daily.title(i)]

func _roster(fixed:Node,stack:Node):
	stack.name="PlannerRoster"
	var nav=app.town.row(fixed,10)
	for p in 6:
		var label=["1 – 15","16 – 30","31 – 45","46 – 60","61 – 75",Book.pick("76 – 家人","76 – Family")][p]
		var b=app.action(nav,label,open.bind(p),viewed_page==p)
		b.name="PlannerPage%d"%p
		b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	app.hearts_view.link(nav,-1,open.bind(viewed_page))
	for i in range(viewed_page*15,mini(88,viewed_page*15+15)):
		var now=person_now(i)
		var row=app.town.row(stack,12)
		var name_tag=app.text(row,"%02d   %s"%[i+1,Book.Feelings.label(i)],20,app.RED)
		name_tag.custom_minimum_size.x=153
		name_tag.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
		var info=app.text(row,_place(i,now)+"   ·   "+now.activity,19,app.INK)
		info.name="PlannerNow%d"%i
		info.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		info.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
		info.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
		var day=app.action(row,Book.pick("行程","Day"),_detail.bind(i),true)
		day.name="PlannerDay%d"%i
		day.custom_minimum_size.x=91
		day.size_flags_vertical=Control.SIZE_SHRINK_CENTER
		day.accessibility_name=Book.Feelings.label(i)+" · "+day.text
		var marker=Book.Feelings.status(i)+"  %+d"%Book.Feelings.value(i)
		var hearts=app.action(row,marker,_hearts.bind(i))
		hearts.name="PlannerHearts%d"%i
		hearts.add_theme_font_size_override("font_size",18)
		hearts.custom_minimum_size.x=148
		hearts.size_flags_vertical=Control.SIZE_SHRINK_CENTER
		hearts.accessibility_name=Book.Feelings.label(i)+" · "+marker

func _timeline(fixed:Node,stack:Node,i:int):
	stack.name="PlannerTimeline"
	var now=person_now(i)
	var rows=person_day(i)
	var current=_current_step(rows)
	var head=app.town.row(fixed,12)
	var info=app.column(head)
	info.add_theme_constant_override("separation",3)
	app.text(info,Book.pick("现在   ","Now   ")+_place(i,now)+"   ·   "+now.activity,21,app.RED,true).name="PlannerCurrent"
	app.text(info,_plan(i),18,app.TEAL,true).name="PlannerOriginalPlan"
	if i<85:
		var label=Book.pick("等下车","Wait for stop") if now.room==-4 else Book.pick("去找","Find")
		var find_person=app.action(head,label,app.locate.bind(i),true)
		find_person.name="PlannerFind"
		find_person.disabled=now.room==-3
		find_person.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	else:
		var plan=Book.hero.kinship.plan
		if plan and plan[0]==Book.hero.day:app.text(info,app.kinship._plan_line(),18,app.TEAL,true)
	var hearts=app.hearts_view.link(head,i,_show.bind(i))
	hearts.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	for n in rows.size():
		var entry=rows[n]
		var active=n==current
		var row=app.town.row(stack,16)
		row.name="CurrentStop" if active else "PlannerStop%d"%n
		var color=app.RED if active else app.INK
		var stamp=("◆  " if active else "     ")+Book.clock(entry[0])
		app.text(row,stamp,19,color).custom_minimum_size.x=104
		app.text(row,Book.place(entry[1]),19,app.TEAL).custom_minimum_size.x=208
		app.text(row,entry[2],19,color,true)

# 地图与手机共用。-3 只标出大致位置，不能把玩家带到同名公共场景。
func person_now(i:int) -> Dictionary:
	if i<0 or i>=88:return {}
	if i<85:
		var schedule=app.world.schedule
		# description 内部会先刷新同一份 current。
		var activity=schedule.description(i)
		var now=schedule.current[i]
		return {"area":now.area,"room":-3 if now.task==0 else now.room,"activity":activity}
	var rows=_family_day(i)
	var entry=rows[_current_step(rows)]
	return {"area":entry[1],"room":entry[3],"activity":entry[2]}

func person_day(i:int) -> Array:
	if i<0 or i>=88:return []
	if i<85:
		var steps=app.world.schedule.itinerary(i)
		# 自由活动可能盖住原先的出发时刻。结束后人已经在路上，
		# 只修正这一段的展示，保留原时间线、其余停靠点和所有约定。
		var active=_current_step(steps)
		if active>=0 and app.world.schedule.current[i].task==12:
			var now=person_now(i)
			steps[active]=[steps[active][0],now.area,now.activity]
		return steps
	var rows=[]
	for entry in _family_day(i):rows.append(entry.slice(0,3))
	return rows

func _current_step(rows:Array) -> int:
	for n in range(rows.size()-1,-1,-1):
		if rows[n][0]<=Book.hero.time:return n
	return -1

# 第二列是每个人在 HOME_FOCUS 中的动作位。沿用家里的物件名称，
# 不用实时走动的动画帧推算行程，避免打开地图后活动随帧变化。
const Attention=preload("res://game/attention.gd")
const HOME_ROUTINES=[
	[
		[420,0,"喝咖啡看早报","Reading the paper over coffee"],
		[452,3,"听早间新闻","Listening to the morning news"],
		[490,2,"看周末体育版","Reading the weekend sports pages"],
		[593,0,"画篮球战术图","Sketching basketball plays"],
		[716,0,"吃午饭","Having lunch"],
		[766,2,"靠着抱枕打盹","Napping on a cushion"],
		[854,3,"听午后球赛转播","Listening to the afternoon game"],
		[965,1,"擦旧奖杯","Polishing an old trophy"],
		[1050,2,"翻篮球杂志","Leafing through a basketball magazine","看老队友的合照","Looking at old team photos"],
		[1090,0,"吃晚饭","Having dinner"],
		[1130,1,"捧着茶歇脚","Taking a tea break"],
		[1175,3,"听体育夜谈","Listening to sports talk"],
		[1250,2,"读球员传记","Reading a player's memoir"],
	],
	[
		[420,0,"烤早餐面包","Baking breakfast rolls","烤周末松饼","Baking weekend muffins"],
		[443,1,"洗早餐盘","Washing the breakfast plates"],
		[485,3,"抄新食谱","Copying a new recipe"],
		[583,0,"试烤苹果派","Testing an apple pie recipe"],
		[710,3,"吃午饭","Having lunch"],
		[753,1,"洗烤盘","Washing the baking trays"],
		[806,3,"看烘焙杂志","Reading a baking magazine"],
		[930,2,"清点晚饭食材","Checking ingredients for dinner"],
		[993,1,"洗菜备晚饭","Rinsing vegetables for dinner"],
		[1042,0,"烤蔬菜","Roasting vegetables"],
		[1090,3,"吃晚饭","Having dinner"],
		[1125,1,"收拾碗筷","Doing the dishes"],
		[1175,3,"记下明天的订单","Writing down tomorrow's orders"],
		[1243,2,"备好明早的面团","Setting dough aside for breakfast"],
		[1282,3,"喝杯热牛奶","Having warm milk"],
	],
	[
		[420,0,"吃吐司","Eating toast"],
		[447,2,"换一碗清水","Refilling the water bowl"],
		[465,0,"检查书包","Checking her schoolbag","折小纸船","Folding paper boats"],
		[530,1,"听儿童故事","Listening to a children's story"],
		[624,3,"窝着看漫画","Curled up with a comic"],
		[716,0,"吃午饭","Having lunch"],
		[760,0,"拼风景拼图","Working on a landscape puzzle"],
		[863,1,"跟着电台学唱歌","Singing along to the radio"],
		[940,0,"吃放学点心","Having an after-school snack","画四格漫画","Drawing a comic strip"],
		[976,0,"写作业","Doing homework","给漫画上色","Coloring the comic"],
		[1048,3,"读冒险小说","Reading an adventure story"],
		[1090,0,"吃晚饭","Having dinner"],
		[1120,2,"收拾撒出来的粮","Cleaning up spilled kibble"],
		[1175,1,"听睡前故事","Listening to a bedtime story"],
	]
]
const AWAY_ROUTINES=[
	[
		[475,"到办公室整理文件","Sorting files at work"],
		[555,"开项目会","In a project meeting"],
		[718,"午休吃便当","Eating a packed lunch"],
		[770,"核对业务报表","Checking reports"],
		[992,"整理明天的工作清单","Planning tomorrow's work"],
	],
	[
		[455,"在店里揉面","Kneading dough at the bakery"],
		[549,"给刚出炉的面包上架","Stocking fresh loaves"],
		[694,"在店里吃午饭","Having lunch at the bakery"],
		[735,"给预订的蛋糕裱花","Decorating cake orders"],
		[851,"在店里整理明天的订单","Sorting tomorrow's bakery orders"],
	],
	[
		[480,"在小学部晨读","Reading in the elementary wing"],
		[510,"在小学部上早课","In elementary morning classes"],
		[704,"在小学部吃午餐","Eating lunch in the elementary wing"],
		[763,"在小学部上课","In elementary afternoon classes"],
		[911,"在小学部整理书包","Packing up in the elementary wing"],
	]
]

# 家庭日历决定能否在客厅见面。作息只细分已有时段，不额外安排出入。
func _family_day(i:int) -> Array:
	var who=i-85
	var windows=app.kinship._windows(who*5)
	var slot=Book.Daily.slot(i)
	var rest=Book.pick("在家休息 · 不便前往","Resting at home · Unavailable")
	var rows=[[0,23,rest,-3]]
	var free=Book.hero.day%7>=5 if who!=2 else not Book.today.school
	for n in windows.size():
		var start=windows[n][0]
		var end=windows[n][1]
		if n>0:
			var out=windows[n-1][1]
			var blocked=Book.pick(" · 不能进入"," · No entry") if who==2 else Book.pick(" · 不能前往"," · No visits")
			for task in AWAY_ROUTINES[who]:
				if task[0]>=out and task[0]<start:
					rows.append([task[0],[25,30,17][who],Book.pick(task[1],task[2])+blocked,-3])
		var has_plan=not slot.is_empty() and slot[0]>=start and slot[1]<=end
		var routine=HOME_ROUTINES[who]
		for j in routine.size():
			var task=routine[j]
			var at=maxi(start,task[0])
			var until=mini(end,routine[j+1][0]) if j+1<routine.size() else end
			if at>=until:continue
			var mark=Attention.HOME_FOCUS[who][task[1]]
			var label=Book.word(Attention.Home.LABELS[mark])
			var k=4 if free and task.size()>4 else 2
			var action=Book.pick(label+("上" if mark==14 else "旁")+task[k],task[k+1]+" · "+label)
			# Daily 可跨过作息分界。只插入一次，结束时接回那一刻的活动。
			if has_plan and slot[0]<until and slot[1]>at:
				if at<slot[0]:rows.append([at,23,action,-1])
				if at<=slot[0]:rows.append([slot[0],23,Book.Daily.title(i),-1])
				at=slot[1]
			if at<until:rows.append([at,23,action,-1])
	rows.append([windows[-1][1],23,rest,-3])
	return rows
