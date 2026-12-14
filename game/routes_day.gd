extends RefCounted

const School=preload("res://game/school.gd")
const Profiles=preload("res://game/routes_profiles.gd")
const Meetups=preload("res://game/routes_meetups.gd")

const Transit=preload("res://game/town_transit.gd")
const SCHOOL_RIDE=17
const PREP=[
 ["认教室门牌，给课本贴姓名条","Find classrooms and label textbooks"],
 ["帮新生对照课表找教室","Help newcomers read their timetables"],
 ["把选修课的笔记借给同学","Share elective notes with classmates"],
 ["把储物柜里的资料分给低年级","Pass locker supplies to younger students"]
]
const GRADE_PROJECTS=[
 [15,8,"查镇史作业要用的旧地图","Find a historical map for a town report"],
 [25,6,"帮社团义卖清点捐来的唱片","Count records donated for the club sale"],
 [15,8,"整理升学资料和选修课笔记","Organize college research and elective notes"],
 [26,6,"给毕业放映整理四年的片段","Edit four years of clips for the senior screening"]
]
const CHORES=[
 [30,6,"把出炉的面包分袋，给晚班留一份","Bag fresh bread and save some for the late shift"],
 [25,6,"把纸箱拆平送去回收","Flatten cartons for recycling"],
 [15,6,"把还书车推回各自的书架","Wheel returns back to their shelves"],
 [16,6,"收好散落的护膝，清点球袋","Collect knee pads and count kit bags"],
 [32,6,"擦净靠窗的桌子，补齐餐巾","Wipe window tables and refill napkins"],
 [26,6,"给周末场折节目单","Fold programs for weekend shows"],
 [18,6,"给公用球打气，擦干长凳","Pump up shared balls and dry the benches"],
 [33,6,"整理双人机的手柄和线缆","Untangle the co-op controllers"]
]
const SEASONAL=[
 [7,6,"给刚摘下的苹果分级装箱","Grade and pack the apple harvest"],
 [25,6,"替街坊收集捐出的保暖衣物","Collect donated winter coats"],
 [19,6,"给花坛换上新苗","Transplant spring seedlings"],
 [12,6,"清理湖畔的野餐废纸","Pick up paper after lakeside picnics"]
]
const WEATHER_HELP=[
 [31,6,"帮广场摊主支遮阳棚","Put up a sunshade at the market"],
 [19,6,"趁阴天给步道补上指示牌","Put up trail signs under cloud cover"],
 [25,6,"给进门的客人递伞袋","Hand out umbrella bags by the entrance"],
 [15,6,"把临窗书车挪到干燥处","Move book carts away from stormy windows"],
 [24,6,"擦净雾蒙蒙的站牌玻璃","Wipe mist off the bus timetable"],
 [30,6,"给刚进门的街坊分热可可","Serve hot cocoa to neighbors out of the snow"]
]
const SCHOOL_LUNCH=[
 [17,3,"留在班里吃便当，交换家里的小菜","Swap lunchbox sides in homeroom"],
 [17,3,"和邻班同学在走廊的长桌拼桌","Share the hall table with another class"],
 [17,3,"到校院树荫下吃午餐","Have lunch in the schoolyard shade"],
 [10,3,"在球场边分一盒水果","Share fruit by the soccer field"],
 [24,3,"和走读同学在车站长椅吃三明治","Share sandwiches at the bus stop"]
]
const LUNCH=[
 [17,3,"和同班同学交换便当里的小菜","Trade lunchbox sides with classmates"],
 [30,3,"买半条面包，留一半当点心","Split a loaf between lunch and snack time"],
 [32,3,"拼一桌吃汉堡和薯条","Share a booth and a basket of fries"],
 [19,3,"到公园长椅上吃三明治","Eat a sandwich on a park bench"],
 [31,3,"在广场台阶上拆午餐袋","Unpack a lunch bag on the square"],
 [16,3,"在训练馆的休息区吃便当","Eat a packed lunch in the gym lounge"],
 [18,3,"在看台边吃完午餐再收球","Have lunch in the stands before cleanup"]
]
# 湖面、广场和公园的大型活动另有船屋或凉亭里的志愿岗位。
const BOOTHS={
	6:["在凉亭登记交换的礼物","Log gift swaps at the gazebo"],
	8:["在凉亭供应热可可","Serve hot cocoa at the gazebo"],
	10:["在船屋分野餐篮和风筝","Hand out picnic baskets and kites in the boathouse"],
	11:["在凉亭后台帮乐手调音","Help tune instruments behind the gazebo stage"],
	15:["在船屋发放野餐垫","Give out picnic blankets in the boathouse"],
	16:["在凉亭整理露营星图","Prepare camp star charts at the gazebo"]
}
const SUPPER=[
 [30,13,"喝一碗配烤面包的热汤","Have soup with toasted bread"],
 [32,13,"在靠窗的卡座吃晚餐","Take the window booth for dinner"],
 [31,13,"到广场餐车买一份晚餐","Get dinner from a food truck"],
 [19,13,"在湖边铺开野餐垫吃晚餐","Share a picnic dinner by the lake"]
]

var date:Dictionary
var day:int
var week:int
var weekday:int
var wet:bool
var pairs:Dictionary
var stops:Array

func _init():
	date=Book.today
	day=int(Book.hero.day)
	week=floori(day/7.0)
	weekday=day%7
	wet=date.weather in [2,3,5]
	pairs=Meetups.today(wet)

func _add(at:int,entry:Array):
	# 用整数时间保留两种文案，手机切换语言时无需重新排程。
	stops.append([at,entry[0],entry[1],entry[2],entry[3],entry[4] if entry.size()>4 else -1])

# 25 名主角同学和每组 6 名镇民学生连续编号，55 个到校时刻各用一次。
# 步长与 55 互质；每天换一轮，避免某个班每次都搭最早一班车。
static func student_order(index:int) -> int:
	if index<25:return index
	return 25+floori((index-25)/12.0)*6+(index-25)%12-6

static func lunch_seat(index:int) -> int:
	var rank=(student_order(index)*9+Book.hero.day*3+Book.today.grade)%55
	if rank<28:return 0
	if rank<31:return 1
	if rank<43 and Book.today.weather in [2,3,5]:return 0
	if rank<35:return 2
	if rank<40:return 3
	if rank<43:return 4
	return 5 if rank<49 else 6

func _lunch(index:int,school:bool) -> Array:
	if school:
		var seat=lunch_seat(index)
		return SCHOOL_LUNCH[seat] if seat<5 else LUNCH[seat]
	# Keep lunch near a shift, or take it home. Don't send every wet-day
	# outing to the same two counters.
	var rank=(index*23+day*7+week*3)%85
	if rank>=20 or (wet and rank>=10):
		return [Book.Visits.district(index),0,"回家热午饭，歇一会儿","Warm up lunch and rest at home"]
	return LUNCH[1+rank%(2 if wet else 4)]

func _chore(index:int) -> Array:
	# 同一工作只由小组轮值，阴天的路标和春季花坛不会占满整个公园。
	var turn=(index*13+day*7)%85
	if turn<4:return WEATHER_HELP[date.weather]
	var seasonal=SEASONAL[date.season]
	if not wet and turn<8 and Book.opened(seasonal[0]):return seasonal
	return CHORES[(index+weekday+date.grade+week)%CHORES.size()]

func _school(index:int):
	var section=School.group(index)
	var student=student_order(index)
	var opening=day==0 and index<5
	var order=(student*17+day*7+week*11+date.grade*3)%55
	var arrival=437+index*2 if opening else 433+order
	var commute=(student*23+day*13+week*2)%55
	if not opening:
		if index==9 and day==0 and Book.hero.has("transfer_day"):
			_add(415,[23,1,"在枫木街等队友上学","Wait for a teammate on Maple Street"])
		elif commute<8:
			# Two neighbors per departure. A passenger is actually aboard
			# between the two stops and cannot be found waiting on the curb.
			var bus=Transit.MORNING[commute%4]+3
			_add(bus-3-student%6,[24,1,"在站牌等 "+Book.clock(bus)+" 的校车","Wait at the sign for the "+Book.clock(bus)+" school bus"])
			_add(bus,[24,SCHOOL_RIDE,"坐校车去枫木高中","Ride the school bus to Maplewood High"])
			arrival=bus+4
		elif commute in range(8,13):
			_add(arrival-24-student%8,[30,7,"取早餐和午餐的三明治","Pick up breakfast and a lunch sandwich"])
	var prep=PREP[date.grade]
	_add(arrival,[17,5,"在校门口迎接新同学" if opening else prep[0],"Welcome new students at the gate" if opening else prep[1]])
	if opening:_add(490-index*5,[17,5,"进校收好书包，准备第一节课","Stow bags before the first bell"])
	elif School.subject(day,section,0)==4 and hall_pass(index,488)==1:
		_add(488,[17,5,"从东侧走廊取体育袋","Collect a gym bag in the east hall"])
	for period in School.STARTS.size():
		var course=School.subject(day,section,period)
		var room=School.destination(course)
		var subject=School.COURSES[course]
		var label=School.CLASSES[section]
		_add(School.STARTS[period],[room,4 if course==4 else 2,
			"%s 班 · %s课 · %s 老师"%[label,subject[0],subject[2]],
			"Class %s · %s with %s"%[label,subject[1],subject[2]]])
		var end=School.ENDS[period]
		if period==School.STARTS.size()-1:
			_add(end,[room,5,"放学收拾书包，轮流值日","Pack up and take a turn on cleanup"])
			continue
		var following=School.destination(School.subject(day,section,period+1))
		if course==4:_add(end,[room,5,"收球换鞋，准备回教室","Put equipment away and change shoes"])
		else:_add(end,[room,5,"课间补水，整理课堂笔记","Refill water and sort class notes"])
		_add(end+10+(student+day)%8,[17,5,"课间自习，和同学核对练习","Study break and compare answers with classmates"])
		_add(680+(student*13+day*5)%22,_lunch(index,true))
		var back=School.STARTS[period+1]-32+(student*7+day*3)%25
		if following==18:_add(back,[18,5,"午饭后换鞋，准备体育课","Change shoes for afternoon PE"])
		else:_add(back,[17,5,"收好午餐袋，摊开下午的课本","Put lunch away and open the afternoon textbook"])

func _off_duty(index:int) -> bool:
	return weekday==(5+floori((index-25)/12.0))%7

func _morning(index:int,delay:int,interest:Array,project:Array):
	var student=School.is_student(index)
	if student and date.school:
		_school(index)
		return
	if not student and not _off_duty(index):
		var role=(index-25)%12
		var shift=[462,425,506,450,431,422][role]+delay
		_add(shift,_duty(index,0))
		_add(589+delay,Profiles.work(index,1))
		_add(695+delay,_lunch(index,false))
		_add(788+delay,_duty(index,2))
		return
	var working=student and date.grade==4 and weekday<5
	var start=498+delay*2 if working else 526+delay*3
	if weekday==6 and index==12:start=610 # 卡特把星期天早晨留给自己。
	if working:_add(start,project)
	elif (index*31+day*13)%7<3:_add(start,Profiles.at_home(index))
	elif weekday==5:_add(start,_chore(index))
	else:_add(start,interest)
	_add(670+(index*17+day*3)%87,_lunch(index,false))
	if working:
		# 青年球员和学徒回原场地交接，保留各人自己的职业方向。
		if project[1]==4:_add(796+delay,[project[0],6,"给联赛新人示范一组热身","Lead warm-ups for new league players"])
		elif project[1]==8:_add(796+delay,[15,8,"整理上午的实习笔记，写周报","Write up field notes for a weekly report"])
		else:_add(796+delay,[project[0],6,"整理上午的工作记录，和下一班交接","Log the morning’s work and brief the next shift"])
	elif stops[1][2]!=0 and (index*13+day*3)%5<3:_add(796+delay,Profiles.at_home(index))
	elif weekday==5:_add(796+delay,interest)
	elif student:_add(796+delay,project)
	else:_add(796+delay,_chore(index))

# A hall pass belongs to a student and a bell, never to the current
# number of people on screen. All arrivals share one pre-class rotation.
static func hall_pass(index:int,at:float) -> int:
	var bell=0
	for end in School.ENDS:
		if at>=end:bell+=1
	var rank=(student_order(index)*13+Book.hero.day*7+bell*19)%55
	if rank<4:return 1
	if rank<6 and Book.today.weather not in [2,3,5]:return 2
	return 0

func _duty(index:int,phase:int) -> Array:
	var job=(index-25)%12
	var shift=(floori((index-25)/12.0)+day+week+phase)%5
	if job==1 and phase==2 and date.school and shift!=0:
		return Profiles.work(index,1) if shift==1 else Profiles.SHUTTLE[phase]
	if job==4 and phase in [0,3] and shift!=0:
		# One caretaker has the school keys. The rest look after local venues.
		return [
			[18,6,"检查看台边的折叠椅","Check the folding seats in the stands"],
			[16,6,"替排球馆清点球网和立柱","Check the nets and posts in the volleyball gym"],
			[24,6,"检查站台照明，记下要换的灯泡","Check the lamps at the bus stop"],
			[31,6,"检查广场长椅，扶正活动路牌","Check the benches and straighten signs in the square"]
		][shift-1]
	return Profiles.work(index,phase)

# Only the volunteers whose turn it is leave their personal routines.
# Rotate without replacement, with a familiar face at the first school gate.
static func festival_rank(index:int) -> int:
	var event=Book.today.event
	if event<0:return -1
	if index==0:return 0
	var campus=Book.db.events[event][2] in [16,17,18]
	if campus and not School.is_student(index):return -1
	var pool=54 if campus else 84
	var order=student_order(index) if campus else index
	var ticket=1+posmod((order-1)*(13 if campus else 17)+event*13+Book.today.grade*23,pool)
	return ticket if ticket<(18 if campus else 24) else -1

static func booth_duty(index:int) -> bool:
	var ticket=festival_rank(index)
	return ticket>=0 and ticket/3 in [1,3]

func _festival(index:int,delay:int,interest:Array,project:Array):
	var event=Book.db.events[date.event]
	var rank=festival_rank(index)
	var wave=rank%3
	# Stagger small crews and visitors. Two indoor roles per campus shift.
	var arrival=926+wave*85+(rank/3)*3
	var inside=booth_duty(index)
	var option=5+2*((index+date.grade+week)%2)
	if wave>0:
		var before=interest if wave==1 else project
		if stops[-1][3]==before[2]:before=_chore(index)
		_add(938+delay,before)
	if wave>0 and inside:
		_add(arrival-8,[event[2],6,"在入口清点节目单，和上一班交接","Count programs and relieve the previous crew"])
	var activity=[event[option],event[option+1]]
	if inside:
		activity=BOOTHS.get(date.event,["在接待处帮来宾指路","Help guests find their way at reception"])
		if event[2]==17:
			activity=["从储物柜取校园地图，发给新同学","Collect campus maps from the lockers and hand them out"] if rank/3==1 else ["在公告栏和楼梯间给新同学指路","Guide new students between the noticeboard and stairs"]
	_add(arrival,[event[2],10,event[3]+" · "+activity[0],event[4]+" · "+activity[1]])
	# No second shift in the same room. Their personal interest or home is next.
	var next=project if wave==1 else interest
	if next[0]==event[2] or next[2]==stops[-2][3]:next=_chore(index)
	if wave==2 or next[0]==event[2]:
		next=[Book.Visits.district(index),0,"收好纪念品，回家吃饭","Pack up souvenirs and go home for supper"]
	var leave=arrival+57+(rank*7+day)%13
	_add(leave,[event[2],7,"离开会场，和朋友道别","Leave the venue and wave goodbye"])
	_add(leave+27+(rank*5)%17,next)

func _afternoon(index:int,delay:int,interest:Array,project:Array):
	var student=School.is_student(index)
	var turn=student_order(index) if student else index
	var first=939+(turn*11+day*7)%47
	var later=1044+delay
	var had_interest=not date.school and (date.grade<4 or weekday>=5)
	if not student:had_interest=_off_duty(index)
	if Meetups.birthday(index):
		_add(first,[30,11,"挑一块生日蛋糕，听朋友唱生日歌","Pick a birthday slice and listen to friends sing"])
	elif pairs.has(index):
		var pair=mini(index,pairs[index][4])
		_add(934+(pair*7+day)%19,pairs[index])
	elif not student:
		if not _off_duty(index):_add(first,project)
		else:_add(first,_chore(index))
	elif date.grade==4:
		_add(first,WEATHER_HELP[date.weather] if weekday in [1,3] and (index+day)%19==0 else _chore(index))
	elif weekday in [0,2,4] and date.school:
		_add(first,project)
	elif weekday==1 and date.school:
		match (student_order(index)+week)%7:
			0:_add(first,GRADE_PROJECTS[date.grade])
			1:_add(first,project)
			_:_add(first,_chore(index))
	elif date.school:
		_add(first,interest)
		had_interest=true
	elif weekday==5:_add(first,project)
	else:_add(first,_chore(index))
	# Each person keeps a quiet afternoon of their own. Paid shifts,
	# team meetings, birthday plans and scheduled school duties stay intact.
	var quiet=posmod((turn*19)+day*3+week,11)
	if quiet<4 and student and not pairs.has(index) and not Meetups.birthday(index) and (date.grade<4 or weekday>=5):
		stops.pop_back()
		_add(first,Profiles.at_home(index))
		had_interest=false
	elif quiet<8:
		# 只错开回住家的轮次。给搭档留足合作时间，晚饭前仍可串门。
		var arrival=1024+(index*17+day*7+week)%53
		_add(arrival,Profiles.at_home(index))
		return
	if not had_interest:
		if stops[-1][3]!=interest[2]:_add(later,interest)
		else:_add(later,_chore(index))
	elif date.school and student:
		_add(later,_chore(index))
	elif student and weekday==5:
		_add(later,_chore(index))
	else:
		var indoors=Profiles.interest(index,true)
		_add(later,indoors if indoors[2]!=interest[2] else CHORES[(index+week+3)%CHORES.size()])

func build(index:int) -> Array:
	stops=[]
	var home=Book.Visits.district(index)
	var delay=(index*11+week*3+weekday*5)%23
	var rest=[home,0,"在家休息","Rest at home"]
	if index!=0:
		rest=[home,0,"在"+Book.db.names[home][0]+"附近的家里休息","Rest at home near "+Book.db.names[home][1]]
	var interest=Profiles.interest(index,wet)
	var project
	if School.is_student(index):project=Profiles.project(index,wet)
	elif _off_duty(index):project=_chore(index)
	else:project=_duty(index,3)
	_add(0,rest)
	_morning(index,delay,interest,project)
	var holiday=date.event>=0 and Book.db.events[date.event][2]!=23 and festival_rank(index)>=0 and not Meetups.birthday(index)
	if holiday:
		# 莉莉在第一批，其他同学按当天值班表轮换。
		delay=index*11%23
		_festival(index,delay,interest,project)
	else:_afternoon(index,delay,interest,project)
	var supper=1230+delay if holiday else 1125+(index*19+day*11)%64
	# 同一街区的家庭不必去同一个餐车排队。周末轮换外出就餐的家庭。
	var dinner=(index*7+weekday*3+week+date.grade)%10
	if date.event in [4,7] or dinner<8 or (wet and dinner<9) or stops[-1][1]==home and stops[-1][2]==0:
		_add(supper,Profiles.family_supper(index))
	else:
		var table=floori(index/10.0)%2 if wet else (floori(index/10.0)+dinner+day)%4
		_add(supper,SUPPER[table])
		if not holiday and weekday in [4,5] and ((index+week)%4==0 or index==20 and weekday==4):
			_add(supper+71,[26,9,"赶周末晚场，留下电影票根","Catch a weekend movie and keep the stub"])
	_add(1308+delay,rest)
	return stops
