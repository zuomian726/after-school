extends RefCounted

const Coach=preload("res://game/school_bus.gd")
const BIKE_PRICE=40
const CAR_PRICE=420
const EXAM_PRICE=12
const MODES=[["步行","Walk"],["滑板","Board"],["自行车","Bike"],["小汽车","Car"]]
const SPEEDS=[0.0,388.0,425.0,525.0]
# Stop IDs and departures. School buses are explicit trips, never a permanent speed buff.
const MORNING=[430,450,470,480]
const EVENING=[905,935,980,1035,1090]
var app
var road=preload("res://game/town_road.gd").new()
var state:Dictionary:
	get:return app.hero.town

func mode() -> int:
	if state.driving and state.car and state.licensed:return 3
	if app.hero.board:return 1
	if app.hero.ride==2:return 2
	return 0

func mode_name() -> String:
	return Book.word(MODES[mode()])

func speed() -> float:
	if Book.inside:return 0.0
	return SPEEDS[mode()]

func travel_minutes(origin:int,dest:int) -> int:
	if origin==dest:return 0
	var blocks=absi(origin%7-dest%7)+absi(floori(origin/7.0)-floori(dest/7.0))
	var rough=Book.today.weather in [3,5]
	match mode():
		1:return 3+blocks*2+int(rough)*3
		2:return 2+ceili(blocks*1.45)+int(rough)*2
		3:return 1+blocks+int(rough)
		_:return 4+blocks*3+int(rough)*3

func _owns(id:int) -> bool:
	match id:
		0:return true
		1:return app.hero.trails[1]>=3 or app.hero.board
		2:return app.hero.ride in [1,2]
		3:return state.car and state.licensed
		_:return false

func _select(id:int):
	if not _owns(id):return
	app.hero.board=id==1
	if app.hero.ride in [1,2]:app.hero.ride=2 if id==2 else 1
	state.driving=id==3

func _equip(id:int):
	_select(id)
	Book.save()
	garage()

func counter(row,area:int):
	if area==24:app.action(row,app.local("驾校 · 练车与驾考","Driving school"),school)
	else:app.action(row,app.local("车行 · 自行车 / 汽车","Bikes & cars"),dealer)

func stop(row):
	app.action(row,app.local("校车时刻表","School bus"),bus.bind(app.activities))

func garage():
	var body=app.panel(app.local("出行方式","Getting around")+"    /    "+mode_name(),app.bag,1008,622)
	app.text(body,app.local("室内自动步行，出门后恢复。地图远行按街区数计时，雷雨和雪天会慢一点。","Walk indoors and resume outside. Map trips depend on distance. Storms and snow slow travel."),20,app.TEAL,true)
	for i in MODES.size():
		var row=app.town.row(body)
		app.text(row,Book.word(MODES[i]),22,app.RED).custom_minimum_size.x=135
		if _owns(i):
			var minutes=[10,7,5,3][i]
			app.text(row,app.local("晴天跨两条街   %d 分钟","Two blocks in clear weather   %d min")%minutes,20,app.INK,true)
			app.action(row,app.local("已选用","Selected") if i==mode() else app.local("选用","Use"),_equip.bind(i),i==mode()).disabled=i==mode()
		elif i==1:app.text(row,app.local("完成寻物「轮子上的晚风」，从游戏厅开始。","Finish A breeze on wheels, starting at the Arcade."),20,app.TEAL,true)
		elif i==3 and not state.licensed:
			app.text(row,app.local("高三起，到校车站的驾校考证。","Take the test at the bus stop from junior year."),20,app.TEAL,true)
			app.action(row,Book.place(24),route.bind(24,garage))
		else:
			app.text(row,app.local("商业街车行","Main St Motors")+"   $%d"%(BIKE_PRICE if i==2 else CAR_PRICE),20,app.TEAL,true)
			app.action(row,Book.place(25),route.bind(25,garage))
	var links=app.flow(body)
	app.action(links,app.local("校车时刻表","School bus"),bus.bind(garage))
	app.action(links,app.local("储蓄罐","Savings tin"),app.town.market.savings)
	if state.licensed:app.text(body,app.local("枫木镇驾照","Maplewood license")+"   ·   "+app.hero.name,20,app.TEAL,true)
	var shortcuts=app.flow(body)
	for site in [23,17,24,25,31]:
		if site!=Book.area:app.action(shortcuts,Book.place(site),route.bind(site,garage))

func route(site:int,back:Callable):
	if site==Book.area:
		app.activities()
		return
	var body=app.panel(Book.place(site),back,751,358)
	var line=app.town.row(body)
	app.town.site(line,site)
	if not Book.opened(site):
		var gate=Book.milestones[Book.tier(site)]
		app.text(line,app.local("第 %d 天起，走访 %d 处后开放。","From day %d after visiting %d locations.")%gate,21,app.TEAL,true)
		return
	var minutes=travel_minutes(Book.area,site)
	var message=app.local("预计 %d 分钟","Est. %d min")%minutes
	if not Book.inside and absi(Book.area-site) in [1,7]:message=app.local("邻近街区","Nearby block")
	app.text(line,"%s    /    %s    ·    %s"%[Book.place(Book.area),mode_name(),message],22,app.TEAL,true)
	app.action(body,app.local("出发","Go")+"   →   "+Book.place(site),app.change_area.bind(site),true)

func _sales_open() -> bool:
	return app.hero.time>=540 and app.hero.time+10<=1200

func dealer():
	if Book.area!=25:return
	var body=app.panel(app.local("商业街车行","Main St Motors")+"   /   $%d"%app.hero.money,app.activities,965,554)
	app.text(body,app.local("营业 09:00 – 20:00   ·   办理交车 10 分钟","Open 09:00 – 20:00   ·   Allow 10 min for pickup"),20,app.TEAL,true)
	for i in [2,3]:
		var card=app.town.card(body)
		var row=app.town.row(card)
		app.town.Wheels.preview(row,i)
		var cost=BIKE_PRICE if i==2 else CAR_PRICE
		var label=app.local("薄荷绿 · 七速自行车","Mint seven-speed") if i==2 else app.local("樱桃红 · 二手小汽车","Cherry hatchback")
		app.text(row,label+"   $%d"%cost,22,app.RED,true)
		if _owns(i):app.action(row,app.local("已拥有 · 管理","Owned · Manage"),garage)
		elif i==3 and not state.licensed:app.action(row,app.local("需要驾照 · 去驾校","License needed · School"),route.bind(24,dealer))
		else:app.action(row,app.local("办理交车","Buy & ride"),_purchase.bind(i)).disabled=not _sales_open() or app.hero.money<cost
		app.text(card,app.local("户外骑行，晴天跨两条街 5 分钟。","Ride outside. Two blocks take 5 min in clear weather.") if i==2 else app.local("户外驾驶，晴天跨两条街 3 分钟。","Drive outside. Two blocks take 3 min in clear weather."),19,app.INK,true)
	app.action(body,app.local("查看储蓄","Savings")+"   $%d"%state.savings,app.town.market.savings)

func _purchase(id:int):
	if Book.area!=25 or id not in [2,3] or _owns(id) or not _sales_open():return
	if id==3 and not state.licensed:return
	if not app.town.pay(BIKE_PRICE if id==2 else CAR_PRICE):return
	if id==2:app.hero.ride=1
	else:state.car=true
	_select(id)
	if app.town.finish(10):garage()

func _exam_block() -> String:
	if state.licensed:return app.local("驾照已经到手。可以去商业街车行看车了。","Licensed! Visit Main St Motors to pick a car.")
	if Book.today.grade<2:return app.local("高三开放正式考试。现在就能免费试开。","Test from junior year. Practice for free now.")
	if app.hero.day==state.test_day:return app.local("今天考过了，明天再试。","One test per day. Try again tomorrow.")
	if app.hero.time<540 or app.hero.time+45>1140:return app.local("请在 09:00 – 18:15 之间开始考试。","Start between 09:00 and 18:15.")
	if Book.today.school and app.hero.time<900:return app.local("上学日放学后再来。","Come back after school.")
	if app.hero.money<EXAM_PRICE or app.hero.energy<8:return app.local("考试需要 $12 和 8 体力。","You need $12 and 8 energy.")
	return ""

func school():
	if Book.area!=24:return
	var body=app.panel(app.local("校车站 · 枫木驾校","Bus stop · Maplewood Driving School"),app.activities,943,540)
	var slip=app.town.card(body)
	app.text(slip,app.local("路考   /   每天一次   ·   $12   ·   45 分钟   ·   体力 −8","Road test   /   Once per day   ·   $12   ·   45 min   ·   −8 energy"),22,app.RED,true)
	app.text(slip,app.local("在小镇模型上开车，按 A、B、P 的次序停稳。碰到路障或停错地方扣一次，累计三次就要重考。","Drive on the model town. Stop at A, B and P in order. A blocked move or wrong stop is a fault. Three faults end the test."),21,app.INK,true)
	app.text(slip,app.local("营业 09:00 – 19:00。高三起可考试，按成绩单结算费用和时间。","Open 09:00 – 19:00. Juniors and up. Time and fee apply when the test ends."),19,app.TEAL,true)
	var reason=_exam_block()
	if not reason.is_empty():app.text(body,reason,20,app.RED,true)
	var row=app.flow(body)
	app.action(row,app.local("免费练车","Free practice"),_test.bind(true))
	if state.licensed:app.action(row,app.local("商业街车行","Main St Motors"),route.bind(25,school),true)
	else:app.action(row,app.local("正式路考","Road test"),_test.bind(false),true).disabled=not reason.is_empty()

func _test(practice:bool):
	if Book.area!=24 or not practice and not _exam_block().is_empty():return
	road.start(app,practice)

func test_result(passed:bool,practice:bool):
	if Book.area!=24:return
	var outcome=app.local("三站全部停稳！","All three stops reached!") if passed else app.local("三次失误。留意下一站和路障。","Three faults. Watch the next stop and the barriers.")
	if practice:
		app.info(app.local("练习结束","End of practice"),outcome,school)
		return
	if not _exam_block().is_empty() or not app.town.pay(EXAM_PRICE):return
	state.test_day=int(app.hero.day)
	state.licensed=passed
	app.hero.energy-=8
	if app.town.finish(45):
		var title=app.local("拿到驾照了！","License earned!") if passed else app.local("明天再来","Try again tomorrow")
		app.info(title,outcome+"   −$%d"%EXAM_PRICE,school)

# [departure, destination, journey minutes], including waiting time only on boarding.
func departures(origin:int) -> Array:
	var runs=[]
	if not Book.today.school or Book.today.grade>=4:return runs
	if origin in [23,24]:
		for departure in MORNING:
			runs.append([departure+(3 if origin==24 else 0),17,4 if origin==24 else 7])
	if origin==17:
		for departure in EVENING:
			runs.append([departure,24,4])
			runs.append([departure,23,7])
	elif origin==24:
		for departure in EVENING:runs.append([departure+4,23,3])
	return runs

func at_stop() -> bool:
	return Coach.near(Book.area)

func _reason() -> String:
	if Book.today.grade>=4:return Book.pick("毕业后请自行出行。","No school bus after graduation.")
	if not Book.today.school:return Book.pick("今天不上课，校车停运。","No classes or buses today.")
	return Book.pick("今天的末班车已开走。","The last bus has left for today.")

func _next(origin:int,after:int=-1) -> Array:
	for run in departures(origin):
		if run[0]<=after or run[0]<int(app.hero.time) or not Book.opened(run[1]):continue
		if origin==17 and run[1]==24 and Book.opened(23):continue
		return run
	return []

func _button(row:Control,text:String,callback:Callable,primary=false) -> Button:
	var day=app.hero.day
	var hero=app.hero
	var source=Book.area
	var button=app.action(row,text,func():
		if not is_instance_valid(row) or not row.is_inside_tree():return
		if is_same(hero,Book.hero) and day==hero.day and source==Book.area:callback.call()
	,primary)
	button.focus_mode=Control.FOCUS_ALL
	button.custom_minimum_size.y=54
	return button

func _hours(times:Array,offset:int) -> String:
	var labels=PackedStringArray()
	for departure in times:labels.append(Book.clock(departure+offset))
	return "    ".join(labels)

func _timetable(back:Callable):
	var body=app.panel(Book.pick("黄线校车","Yellow school bus"),back,990,570)
	var stop=Book.area
	var service=Book.today.school and Book.today.grade<4
	if not service:app.text(body,_reason(),21,app.RED,true)
	for homeward in [false,true]:
		var box=app.town.card(body,Color("f7d795") if not homeward else Color("d9ecda"))
		app.text(box,Book.pick("放学    高中  →  校车站 +4  →  我家 +7","PM    School  →  Bus stop +4  →  Home +7") if homeward else Book.pick("上学    我家  →  校车站 +3  →  高中 +7","AM    Home  →  Bus stop +3  →  School +7"),21,app.INK,true)
		var offset=4 if homeward else 3
		var times=EVENING if homeward else MORNING
		app.text(box,Book.pick("始发      ","First stop    ")+_hours(times,0),19,app.TEAL,true)
		app.text(box,Book.pick("校车站   ","Bus stop     ")+_hours(times,offset),19,app.TEAL,true)
	var links=app.flow(body)
	if Coach.FEET.has(stop) and not at_stop() and service:
		if Book.inside:_button(links,Book.pick("先到室外","Go outside"),app.leave_room,true)
		else:_button(links,Book.pick("走到站牌","Walk to stop"),app.street_life._bus,true)
	for site in [23,24,17]:
		if site!=stop:_button(links,Book.place(site),route.bind(site,bus.bind(back)))
	app.text(body,Book.pick("上学日免费  ·  已乘坐 %d 次","Free on school days  ·  %d rides")%state.rides,18,app.TEAL)

func bus(back:Callable):
	if not at_stop():
		_timetable(back)
		return
	var origin=Book.area
	var run=_next(origin)
	app.clear("menu",back)
	app.world.queue_redraw()
	var panel=app.box_at(Vector2(72,536),Vector2(1136,162))
	panel.name="BusStop"
	var body=app.column(panel)
	body.add_theme_constant_override("separation",7)
	var top=app.town.row(body)
	var now=int(app.hero.time)
	app.text(top,Book.pick("黄线校车  ","School bus  ")+Book.clock(now),22,app.RED)
	if run:
		var destination=Book.place(run[1])
		var head=Book.pick("%s 发车     →     %s  %s","%s departs     →     %s  %s")%[Book.clock(run[0]),destination,Book.clock(run[0]+run[2])]
		app.text(top,head,22,app.TEAL,true)
	else:app.text(top,_reason(),21,app.TEAL,true)
	var row=app.town.row(body,12)
	if run:
		if run[0]>now:
			var caption=Book.pick("等下一班","Wait for next bus")
			if run[0]>=900 and now<900:caption=Book.pick("等到放学（会缺课）","Wait until dismissal (skip classes)")
			_button(row,caption,_wait.bind(origin,run),true).name="BusWait"
		else:
			_button(row,Book.pick("上车","Board"),_board.bind(origin,run),true).name="BusBoard"
			if origin==17 and Book.opened(24):
				_button(row,Book.pick("在校车站下","Get off at Bus Stop"),_board.bind(17,[run[0],24,4]))
			var later=_next(origin,run[0])
			if later and later[1]==run[1]:
				_button(row,Book.pick("等到 ","Wait for ")+Book.clock(later[0]),_wait.bind(origin,later))
	_button(row,Book.pick("时刻表","Timetable"),_timetable.bind(bus.bind(back)))
	_button(row,Book.pick("离开","Leave"),app.hud)
	app.text(row,Book.pick("本站  ","Stop  ")+Book.place(origin),18,app.INK,true)

func _valid_run(origin:int,run:Array) -> bool:
	return Coach.near(origin) and run in departures(origin) and Book.opened(run[1])

func _wait(origin:int,run:Array):
	if app.screen=="bus" or not _valid_run(origin,run) or int(app.hero.time)>=run[0]:return
	if not app.town.finish(run[0]-app.hero.time):return
	Coach.new().play(app,false,bus.bind(app.hud))

func _board(origin:int,run:Array):
	if app.screen=="bus" or not _valid_run(origin,run) or int(app.hero.time)!=run[0]:return
	Coach.new().play(app,true,_arrive.bind(app.hero,app.hero.day,origin,run))

func _arrive(owner:Dictionary,day:int,origin:int,run:Array):
	if not is_same(owner,Book.hero) or app.hero.day!=day or not _valid_run(origin,run) or int(app.hero.time)!=run[0]:
		app.hud()
		return
	_select(0)
	state.rides+=1
	Book.advance(run[0]+run[2]-app.hero.time)
	Book.enter(run[1],false,Coach.FEET[run[1]])
	app.School.process_time()
	Book.save()
	app.show_world()
