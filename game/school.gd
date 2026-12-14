extends RefCounted

const COURSES=[
 ["文学","English","Miller"],["数学","Math","Chen"],["生物","Biology","Garcia"],["美国史","History","Baker"],
 ["体育","PE","Reed"],["美术","Art","Rivera"],["音乐","Music","Jones"],["地理","Geography","Taylor"]
]
const STARTS=[495,810]
const ENDS=[585,900]
const PASS=60
const EXAMS=[[10,26],[12,15],[3,9],[5,24]]
const CLASSES=["A","B","C","D","E"]
const WEEKDAYS=[["周一","Mon"],["周二","Tue"],["周三","Wed"],["周四","Thu"],["周五","Fri"],["周六","Sat"],["周日","Sun"]]
const ROOMS=[["文学教室","English room"],["数学教室","Math room"],["实验室","Science lab"],["历史教室","History room"],["篮球馆","Gym"],["美术教室","Art studio"],["音乐教室","Music room"],["地理教室","Geography room"]]
const PATROL=[17,24,15,18,25,19]
const INTEREST=[
 ["给故事改个结尾","Rewrite the ending"],["上台演算","Work at the board"],["画观察笔记","Draw field notes"],["辩论史料","Debate sources"],
 ["示范热身","Lead warm-ups"],["分享速写","Share a sketch"],["试奏一段","Play a phrase"],["标注等高线","Trace contours"]
]

static func group(index:int) -> int:
	if index>=25:return (6*floori((index-25)/12.0)+(index-25)%12+4)%5
	return int(Book.hero.get("group",0)) if index<0 else (index*3+floori(index/5.0))%5

static func is_student(index:int) -> bool:
	return index<25 or (index-25)%12>=6

static func roster(section:int) -> Array:
	var students=[]
	for index in 85:
		if is_student(index) and group(index)==section:students.append(index)
	return students

static func course_at(day:int,section:int,minute:float) -> int:
	var period=period_at(minute)
	return subject(day,section,period) if period>=0 and Book.calendar(day).school else -1

static func destination(course:int) -> int:
	return 18 if course==4 else 17

static func next_period() -> int:
	if not Book.today.school:return -1
	for period in STARTS.size():
		if Book.hero.time<ENDS[period] and Book.hero.school.marked[period]==0:return period
	return -1

static func weekday(day:int) -> String:
	return Book.word(WEEKDAYS[day%7])

static func exam_day(day:int) -> int:
	var date=Book.calendar(day)
	var testing=exam(date)
	if not date.school or testing<0:return -1
	for prior in range(1,date.num-EXAMS[testing][1]+1):
		if Book.calendar(day-prior).school:return -1
	return testing

static func subject(day:int,section:int,period:int) -> int:
	return (period*3+section+day%7*5+floori(day/7.0)%2)%8

static func period_at(minute:float) -> int:
	for period in STARTS.size():
		if minute>=STARTS[period] and minute<ENDS[period]:return period
	return -1

static func exam(day:Dictionary) -> int:
	for index in EXAMS.size():
		if day.month==EXAMS[index][0] and day.num>=EXAMS[index][1] and day.num<EXAMS[index][1]+3:
			return index
	return -1

static func default_record():
	return {"date":-1,"marked":[0,0],"pending":-1,"checks":[],"meetings":0,"periods":0,"effort":0,"term":-1,"grades":{},"retakes":{},"advice":0,"fault":false}

static func migrate_six(value:Dictionary):
	# Collapse today's slots only. Historical points, subject debts and
	# archived grades still describe the lessons that were actually taken.
	var r=value.school
	var old=r.marked
	r.marked=[0,0]
	for p in old.size():
		var slot=int(p>=3)
		if old[p]!=0 and (r.marked[slot]==0 or old[p]>r.marked[slot]):r.marked[slot]=old[p]
	var checks=[]
	for p in r.checks:
		var slot=int(p>=3)
		if slot not in checks:checks.append(slot)
	r.checks=checks
	if r.pending>=0:
		var p=r.pending
		r.pending=int(p>=3)
		if r.marked[r.pending]!=-1:r.pending=-1
		else:
			r.pending_course=subject(r.date,value.get("group",0),p)
			if r.pending not in checks:checks.append(r.pending)
	if value.has("agenda"):
		var a=value.agenda
		if a.appointment.size():a.appointment[2]=int(a.appointment[2]>=3)
		if a.last_bell>=0:a.last_bell=floori(a.last_bell/6.0)*STARTS.size()+int(a.last_bell%6>=3)

static func sync_day():
	var hero=Book.hero
	if not hero.has("school"):hero.school=default_record()
	var record=hero.school
	if record.marked.size()==6:migrate_six(hero)
	if not record.has("retakes"):record.retakes={}
	if not record.has("reports"):record.reports={}
	if not record.has("arcade"):
		_reset_games(record)
	if not record.has("bonus_log"):record.bonus_log={}
	if not record.has("subjects"):clear_subjects(record)
	if record.date==hero.day:return
	if not hero.agenda.appointment.is_empty() and hero.agenda.appointment[0]<hero.day:
		hero.agenda.broken+=1
		hero.agenda.appointment=[]
		hero.school.fault=true
		Book.remember(85,Book.pick("答应了补课却没去。老师把练习纸寄回了家。","Missed the appointment. The teacher mailed a worksheet home."))
	record.date=hero.day
	record.marked=[0,0]
	record.checks=[]
	record.pending=-1
	record.erase("pending_course")
	var term=Book.today.grade*2+int(Book.today.month in [1,2,3,4,5,6,7,8])
	if term!=record.term:
		_reset_games(record)
		clear_subjects(record)
		record.term=term
		record.periods=0
		record.effort=0
		record.advice=0

static func clear_subjects(record:Dictionary):
	for key in ["subjects","participation","misses","recovered"]:
		record[key]=[0,0,0,0,0,0,0,0]

static func mark(period:int,level:int):
	var hero=Book.hero
	var record=hero.school
	if not Book.today.school or period not in range(STARTS.size()) or level not in range(3) or record.marked[period]!=0:return
	var course=subject(hero.day,group(-1),period)
	record.marked[period]=-1 if level==0 else level
	record.periods+=1
	record.subjects[course]+=1
	record.participation[course]+=level
	record.effort+=level
	if level==0:
		hero.missed+=1
		record.misses[course]+=1
	else:
		hero.study+=1
		hero.lesson=hero.day
		hero.energy=maxi(0,hero.energy-(active_cost() if level==2 else 1))

static func result(effort:int,count:int,advice:int) -> int:
	return mini(100,roundi(22+38*effort/float(maxi(1,count)))+mini(4,advice))

static func failed_final() -> String:
	var grades=Book.hero.school.grades
	for code in grades:
		if int(code)%2==1 and grades[code]<PASS:return code
	return ""

static func active_cost() -> int:
	return 4 if failed_final().is_empty() else 6

static func can_study() -> bool:
	return Book.area in [15,17] and Book.hero.time<=1379 and (not Book.today.school or Book.hero.time>=ENDS[-1])

static func retake(code:String) -> bool:
	sync_day()
	var r=Book.hero.school
	if not can_study() or not r.grades.has(code) or int(code)%2!=1 or r.grades[code]>=PASS:return false
	r.retakes[code]=r.grades[code]
	r.grades[code]=PASS
	Book.advance(60)
	process_time()
	return true

static func _reset_games(record:Dictionary):
	record.arcade=[0,0,0,0,0,0,0,0]
	record.arcade_day=[-1,-1,-1,-1,-1,-1,-1,-1]

static func bonus() -> int:
	var record=Book.hero.get("school",{})
	var total=0
	for amount in record.get("arcade",[]):total+=amount
	return mini(10,total)

static func projected() -> int:
	var record=Book.hero.get("school",default_record())
	return mini(100,result(record.effort,record.periods,record.advice)+bonus())

static func credit(course:int,clean:bool) -> int:
	sync_day()
	var r=Book.hero.school
	if course not in range(8) or r.arcade_day[course]==Book.hero.day or Book.today.grade>=4:return 0
	var before=bonus()
	r.arcade_day[course]=Book.hero.day
	r.arcade[course]=mini(10,r.arcade[course]+(2 if clean else 1))
	# The last class ends at the bell. Credit its exercise even if the
	# timetable already put today's report card into the book.
	var test=exam_day(Book.hero.day)
	if test>=0 and Book.hero.time>=ENDS[-1]:
		var key=str(Book.today.grade*4+test)
		if r.grades.has(key) and not r.retakes.has(key):
			r.grades[key]=projected()
			r.bonus_log[key]=bonus()
			r.reports[key]=report()
	return bonus()-before

static func report() -> Array:
	var record=Book.hero.school
	var sheet=[]
	for course in 8:
		var count=record.subjects[course]
		var total=record.participation[course]
		sheet.append([count,total,record.misses[course],record.recovered[course],mini(100,result(total,count,record.advice)+record.arcade[course]) if count>0 else -1])
	return sheet

static func tutor(course:int) -> bool:
	var hero=Book.hero
	var record=hero.school
	if not can_study() or course not in range(8) or record.misses[course]<=record.recovered[course]:return false
	record.recovered[course]+=1
	record.participation[course]+=1
	record.effort+=1
	record.advice+=1
	hero.missed=maxi(0,hero.missed-1)
	hero.study+=1
	hero.agenda.tutored=hero.day
	if not hero.agenda.appointment.is_empty() and hero.agenda.appointment[1]==course:
		hero.agenda.kept+=1
		hero.agenda.appointment=[]
		Book.remember(88+course,Book.pick("守约来补课，补上了一份课堂笔记。","You came back and finished the missing lesson."))
	return true

static func patrol(period:int) -> int:
	var shift=clampi(floori((Book.hero.time-STARTS[period]-18)/10.0),0,3)
	return PATROL[(period+int(Book.hero.day)+shift)%PATROL.size()]

static func catch_up(period:int=-1) -> bool:
	var record=Book.hero.school
	if period<0:period=int(record.pending)
	if period not in range(STARTS.size()) or not Book.today.school or record.date!=Book.hero.day:return false
	if period_at(Book.hero.time)!=period or Book.hero.time>ENDS[period]-8:return false
	if period not in record.checks or record.marked[period]!=-1:return false
	var course=record.get("pending_course",subject(Book.hero.day,group(-1),period))
	if record.misses[course]<=record.recovered[course] or record.subjects[course]<1 or record.periods<1:return false
	record.misses[course]-=1
	record.subjects[course]-=1
	record.periods-=1
	Book.hero.missed=maxi(0,Book.hero.missed-1)
	if Book.hero.agenda.appointment==[Book.hero.day,course,period]:Book.hero.agenda.appointment=[]
	record.marked[period]=0
	record.pending=-1
	record.erase("pending_course")
	return attend(period,1)

static func in_room(course:int) -> bool:
	return Book.inside and Book.area==destination(course) and (course==4 or Book.hero.classroom==group(-1))

static func process_time() -> bool:
	sync_day()
	var hero=Book.hero
	var record=hero.school
	if not Book.today.school:return false
	var encounter=false
	for period in STARTS.size():
		if hero.time>=ENDS[period] and record.marked[period]==0:
			mark(period,0)
		if hero.time>=STARTS[period]+18 and hero.time<ENDS[period] and record.marked[period]<1 and period not in record.checks and record.pending<0:
			var in_class=in_room(subject(hero.day,group(-1),period))
			if not in_class and Book.area in [17,patrol(period)]:
				record.checks.append(period)
				if record.marked[period]==0:mark(period,0)
				record.pending=period
				record.erase("pending_course")
				record.meetings+=1
				encounter=true
	if hero.time>=ENDS[-1] and exam(Book.today)>=0:
		var testing=exam_day(hero.day)
		if testing<0:return encounter
		var key=str(int(Book.today.grade)*4+testing)
		if not record.grades.has(key):
			record.grades[key]=projected()
			record.bonus_log[key]=bonus()
			record.reports[key]=report()
	return encounter

static func attend(period:int,level:int) -> bool:
	sync_day()
	var hero=Book.hero
	var record=hero.school
	if period not in range(STARTS.size()) or period!=next_period() or record.pending>=0 or level not in range(3):return false
	if level==2 and hero.energy<active_cost():return false
	Book.advance(maxf(0,STARTS[period]-hero.time))
	mark(period,level)
	if level==0:
		Book.advance(5)
	else:
		Book.advance(ENDS[period]-hero.time)
	process_time()
	return true
