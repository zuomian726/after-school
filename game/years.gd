extends RefCounted

const Story=preload("res://game/years_story.gd")
const Art=preload("res://game/years_art.gd")
const Album=preload("res://game/together_album.gd")
const EVIDENCE=[2,5,6]
const TRACKS=[[0,1,2,0],[1,2,0,2],[2,0,1,2]]
const LOG_LIMIT=36
var app
var hero:Dictionary:
	get:return Book.hero
var record:Dictionary:
	get:return Book.hero.years

func setup(owner):
	app=owner

# Numeric codes, never translated strings. The route itself is always hero.future.
# pages: [day, minute, choice, detail]; visits: [day, minute, event, choice, chapter].
static func fresh() -> Dictionary:
	return {"pages":[],"locker":[],"show":[],"exit":[],"ending":[],"visits":[],"tally":[0,0,0,0,0,0,0],"legacy":[]}

static func _tuple(row,maximums:Array) -> bool:
	if not row is Array or row.size()!=maximums.size():return false
	for i in row.size():
		if not row[i] is int or row[i]<0 or row[i]>maximums[i]:return false
	return true

static func _budget(detail:int) -> bool:
	var seats=floori(detail/100.0)
	var lights=floori(detail/10.0)%10
	var bins=detail%10
	return seats>=2 and lights>=1 and bins>=1 and seats*2+lights*3+bins==12

static func valid(value) -> bool:
	if not value is Dictionary:return false
	for key in fresh():
		if not value.get(key) is Array:return false
	if value.pages.size()>Story.PAGES.size() or value.visits.size()>LOG_LIMIT:return false
	if not _tuple(value.tally,[100001,100001,100001,100001,100001,100001,100001]):return false
	if value.legacy and (not _tuple(value.legacy,[9999,2,2]) or value.legacy[0]==0):return false
	if value.locker and not _tuple(value.locker,[100000,1439,7]):return false
	if value.show and not _tuple(value.show,[100000,1439,2,1]):return false
	if value.exit and (not _tuple(value.exit,[100000,1439,1]) or not value.locker or not value.show):return false
	if value.ending and not _tuple(value.ending,[100000,1439,2,12,25]):return false
	var last=-1
	for i in value.pages.size():
		var row=value.pages[i]
		if not _tuple(row,[100000,1439,Story.PAGES[i].size()-6,999]):return false
		if row[0]<last:return false
		last=row[0]
		match i:
			4:
				if not _budget(row[3]):return false
			8:
				if row[3]>3 or row[3]==row[2]+1:return false
			9:
				if row[3]>2:return false
			10:
				if row[3]!=0 or row[0]<=value.pages[9][0]:return false
				if row[2]==1 and value.pages[8][3]==0:return false
			_:
				if row[3]!=0:return false
	last=-1
	for visit in value.visits:
		if not _tuple(visit,[100000,1439,6,1,2]) or visit[0]<=last:return false
		if visit[2]!=0 and visit[4]!=0:return false
		last=visit[0]
	return true

func _panel(title:String,back:Callable,height=656) -> VBoxContainer:
	return app.panel(title,back,1092,height)

func _line(stack:Node,line:String,size=21,color=Color("462534")):
	app.text(stack,line,size,color,true)

func _hint(stack:Node,line:String):
	_line(stack,line,19,app.TEAL)

func _key(row:Node,line:String,callback:Callable,number:int,primary=false) -> Button:
	var button=app.action(row,line,callback,primary)
	var key=InputEventKey.new()
	key.keycode=KEY_1+number
	button.shortcut=Shortcut.new()
	button.shortcut.events=[key]
	button.custom_minimum_size.y=54
	return button

func _stamp(day:int) -> String:
	var d=Book.calendar(day)
	return "%d/%02d/%02d  %s"%[d.year,d.month,d.num,app.School.weekday(day)]

func _route(index:int) -> String:
	if index not in [0,1,2]:return Book.pick("未定","Undecided")
	return Book.word(Book.db.pathways[index])

func _level(page:int) -> int:
	return floori(page/3.0)

func _grade(index:int) -> String:
	return Book.word(Book.db.grades[index])

func _date(year:int,month:int,num:int) -> int:
	var date={"year":Book.calendar(0).year+year+int(month<9),"month":month,"day":num,"hour":0,"minute":0,"second":0}
	return roundi((Time.get_unix_time_from_datetime_dict(date)-Book.START)/86400.0)

func _unlock(page:int) -> int:
	var scene=Story.PAGES[page]
	var day=_date(_level(page),scene[0],scene[1])
	if page==10 and record.pages.size()>=10:day=maxi(day,record.pages[9][0]+1)
	return day

func _choice(i:int) -> int:
	return record.pages[i][2] if i<record.pages.size() else -1

func _answer(i:int) -> String:
	if i>=record.pages.size():return ""
	return Book.word(Story.PAGES[i][5+_choice(i)][0])

func _intention() -> int:
	if record.pages.size()>=10:return record.pages[9][3]
	return _choice(8)

func _backup() -> int:
	if record.pages.size()<9:return -1
	var second=record.pages[8][3]-1
	if second==_intention():return _choice(8)
	return second

func _accepted() -> int:
	match _choice(10):
		0:return _intention()
		1:return _backup()
	return -1

func _pending() -> bool:
	return Book.today.grade==4 and hero.future<0

func _back() -> Callable:
	return graduate if _pending() else Callable(app,"hud")

func _advance(minutes:float) -> bool:
	Book.advance(minutes)
	var interrupted=app.School.process_time()
	var saved=Book.save()
	app.world.queue_redraw()
	if interrupted or hero.school.pending>=0:
		app.hud()
		return false
	if not saved:
		app.info(Book.pick("存档失败","Save failed"),Book.pick("进度仍在本次游戏中。请在设置里重试存档。","Progress remains in this session. Retry in Settings."),_back())
		return false
	return true

func _skip(day:int):
	if day<=hero.day or day>100000:return
	var target=mini(day,Book.db.graduation) if Book.today.grade<4 else day
	var stack=_panel(_stamp(target),open,340)
	_line(stack,Book.pick("快进 %d 天。没上的课会记缺席，没赴的约也会错过。","Skip %d days? Unattended classes count as absences and plans may be missed.")%(target-hero.day),22,app.RED)
	if target!=day:_hint(stack,Book.pick("先在毕业日停下。","The calendar will stop at graduation first."))
	app.action(stack,Book.pick("确认快进","Confirm skip"),Callable(app,"sleep_until").bind(target))

func _wait(target:int,back:Callable):
	if hero.time>=target or target>1438:return
	var stack=_panel(Book.pick("等到 ","Wait until ")+Book.clock(target),back,320)
	_line(stack,Book.pick("等待期间未上的课会记缺席，约定也可能错过。","Waiting can cost you classes and appointments."),22,app.RED)
	app.action(stack,Book.pick("确定等待","Wait"),func():
		if target>hero.time and _advance(target-hero.time):back.call())

func _hours(stack:Node,start:int,end:int,minutes:int,back:Callable) -> bool:
	_hint(stack,"%s – %s    ·    %d "%[Book.clock(start),Book.clock(end),minutes]+Book.pick("分钟","min")+"    ·    "+Book.pick("现在 ","Now ")+Book.clock(hero.time))
	if hero.time<start:
		app.action(app.flow(stack),Book.pick("等到 ","Wait until ")+Book.clock(start),_wait.bind(start,back))
		return false
	if hero.time+minutes>end:
		_line(stack,Book.pick("今天来不及了，换一天再来吧。","Not enough time left today. Try another day."))
		return false
	return true

func _travel(area:int,room:bool,back:Callable):
	app.wayfinder.go(area,-1 if room else -2,-1,back)

func _school_link(stack:Node,back:Callable) -> bool:
	if Book.area==17 and Book.inside and hero.classroom<0:return true
	app.action(app.flow(stack),Book.pick("走进教学楼","Enter the school hall"),_travel.bind(17,true,back),true)
	return false

func _senior() -> bool:
	return hero.day>=_date(3,5,18)

func _next_label() -> String:
	var page=record.pages.size()
	if page==12:return Book.pick("十二页都已写完","All twelve pages complete")
	var day=_unlock(page)
	return (_stamp(day)+"   ·   " if day>hero.day else "")+Book.word(Story.PAGES[page][3])

func agenda(stack:Node):
	var row=app.flow(stack)
	if Book.today.grade==4:
		app.action(row,Book.pick("毕业日","Graduation") if _pending() else Book.pick("校友日历","Alumni calendar"),open,true)
		if not _pending():app.text(row,_today_note(),18,app.TEAL)
		return
	app.action(row,Book.pick("我的四年","My four years"),open)
	if _senior() and not record.locker:app.action(row,Book.pick("整理十七号柜","Clear locker 17"),_locker,true)
	app.text(row,_next_label(),18,app.TEAL)

func open():
	if _pending():graduate()
	elif Book.today.grade==4:_calendar()
	else:_book()

func _book(tab=-1):
	if tab<0:tab=mini(3,Book.today.grade)
	var stack=_panel(Book.pick("我的四年","My four years")+"    %02d / 12    ·    "%record.pages.size()+_stamp(hero.day),open if Book.today.grade==4 else Callable(app,"hud"))
	var tabs=app.flow(stack)
	for i in 4:app.action(tabs,_grade(i),_book.bind(i),i==tab)
	app.action(tabs,Book.pick("梦想与申请","Plans & letters"),_letters)
	if Book.today.grade>=3:app.action(tabs,Book.pick("找人签名","Signatures"),_signatures)
	if _senior():app.action(tabs,Book.pick("十七号柜","Locker 17"),_locker)
	Art.strip(stack,0,tab)
	_hint(stack,_year_stats(tab))
	for i in range(tab*3,tab*3+3):
		var scene=Story.PAGES[i]
		var done=i<record.pages.size()
		var day=record.pages[i][0] if done else _unlock(i)
		var d=Book.calendar(day)
		var line=app.flow(stack)
		app.text(line,"%02d/%02d "%[d.month,d.num],20,app.TEAL).custom_minimum_size.x=83
		app.action(line,("✓  " if done else "")+Book.word(scene[3]),_page.bind(i),not done and i==record.pages.size() and day<=hero.day)
		if done:app.text(line,_answer(i),19,app.TEAL)
		else:app.text(line,"%d "%scene[2]+Book.pick("分钟","min"),19,app.TEAL)
	if record.pages.size()<12 and _level(record.pages.size())!=tab:
		app.action(stack,Book.pick("接着写  ·  ","Continue  ·  ")+_next_label(),_page.bind(record.pages.size()),true)
	if Book.today.grade==3:
		app.action(app.flow(stack),Book.pick("毕业日  ·  ","Graduation  ·  ")+_stamp(Book.db.graduation),_skip.bind(Book.db.graduation))
	_hint(stack,Book.pick("放学后或休息日翻开。漏掉的页可以依次补写，毕业选择始终开放。","Write after school or on days off. Catch up on missed pages in order. All graduation paths stay open."))

func _year_stats(grade:int) -> String:
	var scores=hero.school.grades
	var last=[]
	for n in 4:
		var code=str(grade*4+n)
		if scores.has(code):last.append(str(scores[code]))
	var line=Book.pick("考试","Exams")+"  "+("／".join(last) if last else "—")
	var games=0
	for sport in 5:games+=int(hero.league[grade*5+sport])
	var days=0
	for code in hero.holidays:
		if Book.calendar(floori(code/2.0)).grade==grade:days+=1
	return line+Book.pick("    ·    联赛 %d 场    ·    节日 %d 次","    ·    League games %d    ·    Festivals %d")%[games,days]

func _letters():
	var stack=_panel(Book.pick("梦想与申请","Plans & letters"),_book)
	for step in [1,8,9,10]:
		var done=record.pages.size()>step
		var line=app.flow(stack)
		app.action(line,Book.word(Story.PAGES[step][3]),_page.bind(step))
		if not done:
			app.text(line,_stamp(_unlock(step)),19,app.TEAL)
			continue
		var note=_answer(step)
		if step==8:
			note=_route(_choice(8))
			if record.pages[8][3]:note+="   /   "+_route(record.pages[8][3]-1)
		if step==9:note=_route(_intention())+"   /   "+_answer(EVIDENCE[_choice(9)])
		if step==10:note+="   /   "+_route(_accepted())
		app.text(line,note,20,app.TEAL)
	if _choice(10)>=0:_line(stack,_letter(),22,app.RED)
	if hero.future in [0,1,2]:_hint(stack,Book.pick("毕业时的选择","Graduation choice")+"   ·   "+_route(hero.future))
	_hint(stack,Book.pick("回信和毕业去向可以不同。社区球队也需要播音员和记录员。","Your final choice can differ from your reply. The town league welcomes announcers and scorekeepers too."))

func _letter() -> String:
	var route=_intention()
	var fitting=_choice(EVIDENCE[_choice(9)])==route
	return _route(route)+"   ·   "+Book.word(Story.LETTERS[route][0 if fitting else 1])

func _context(i:int) -> String:
	match i:
		1:return _answer(0)
		2,6:return Book.pick("信封里的愿望","Inside the envelope")+"   ·   "+_answer(1)
		3:return Book.word(Story.PAGES[0][5+_choice(0)][1])
		4:return Book.pick("上次印出了","Last issue")+"   ·   "+_answer(2)
		5:return Book.word(Story.PAGES[4][5+_choice(4)][1])
		7:return _answer(6)+"   ·   "+Book.word(Story.PAGES[6][5+_choice(6)][1])
		8:return Book.pick("第一次写下的愿望","First wish")+"   ·   "+_answer(1)
		9:return Book.pick("铅笔稿","Pencil draft")+"   ·   "+_route(_choice(8))
		10:return _letter()
		11:
			var line=Book.pick("高一的记号","First-year mark")+"   ·   "+_answer(0)
			if hero.matches>0:line+=Book.pick("    /    %d 场比赛的哨声","    /    Whistles from %d games")%int(hero.matches)
			return line
	return ""

func _page(i:int):
	if i<0 or i>=12:return
	var scene=Story.PAGES[i]
	var grade=_level(i)
	var stack=_panel(_grade(grade)+"    /    "+Book.word(scene[3]),_book.bind(grade))
	if i<record.pages.size():
		var row=record.pages[i]
		_hint(stack,_stamp(row[0])+"   "+Book.clock(row[1])+"    ·    "+_answer(i))
		Art.strip(stack,0,grade)
		_line(stack,Book.word(scene[4]))
		_line(stack,Book.word(scene[5+row[2]][1]),23,app.RED)
		match i:
			4:_hint(stack,Book.pick("座椅 %d  ·  灯 %d  ·  书箱 %d","Seats %d  ·  Lamps %d  ·  Book boxes %d")%[floori(row[3]/100.0),floori(row[3]/10.0)%10,row[3]%10])
			8:if row[3]:_hint(stack,Book.pick("备选","Backup")+"   ·   "+_route(row[3]-1))
			9:_hint(stack,_route(row[3])+"   ·   "+_answer(EVIDENCE[row[2]]))
			10:_hint(stack,_letter())
		var nav=app.flow(stack)
		if i<11:app.action(nav,Book.pick("下一页","Next page"),_page.bind(i+1),true)
		else:app.action(nav,Book.pick("毕业日","Graduation") if Book.today.grade==4 else Book.pick("整理储物柜","Clear the locker"),graduate if Book.today.grade==4 else _locker,true)
		if i in [8,9,10]:app.action(nav,Book.pick("梦想与申请","Plans & letters"),_letters)
		return
	if i!=record.pages.size():
		_line(stack,Book.pick("前面的页还是空的，可以从这里接着写。","Earlier pages are blank. Continue here."),23)
		app.action(stack,_next_label(),_page.bind(record.pages.size()),true)
		return
	var unlock=_unlock(i)
	if hero.day<unlock:
		_line(stack,Book.pick("这一页从 %s 开始。","This page opens on %s.")%_stamp(unlock),23)
		if i==10:_hint(stack,Book.pick("给回信留一晚时间。","Allow at least one night for a reply."))
		app.action(app.flow(stack),Book.pick("快进到这天","Skip to this day"),_skip.bind(unlock))
		return
	if Book.today.grade>grade:
		_hint(stack,Book.pick("补写旧页，按今天的日期记录。已经选定的毕业去向不变。","Write a retrospective dated today. Your graduation choice stays intact."))
	if not _hours(stack,900 if Book.today.school else 480,1290,scene[2],_page.bind(i)):return
	var lead=_context(i)
	if lead:_line(stack,lead,20,app.RED)
	_line(stack,Book.word(scene[4]),23)
	match i:
		0:_timetable(stack)
		3:_route_quiz(stack)
		4:_arrange(stack)
		7:_interview(stack)
		8,9:
			var row=app.flow(stack)
			for route in 3:_key(row,_route(route),_application.bind(i,route),route,route==_choice(8))
		10:
			var row=app.flow(stack)
			for answer in 3:
				if answer==1 and _backup()<0:continue
				var label=Book.word(scene[5+answer][0])
				if answer!=2:label+="  ·  "+_route(_intention() if answer==0 else _backup())
				app.action(row,label,_write.bind(i,answer),answer==0)
		_:
			if i==11:Art.strip(stack,2,0)
			_decide(stack,i)

func _decide(stack:Node,i:int,detail=0):
	var answers=app.flow(stack)
	var scene=Story.PAGES[i]
	for n in range(scene.size()-5):
		_key(answers,Book.word(scene[5+n][0]),_write.bind(i,n,detail),n,n==0)

func _write(i:int,choice:int,detail=0):
	if i!=record.pages.size() or i<0 or i>=12 or hero.day<_unlock(i):return
	var minutes=Story.PAGES[i][2]
	if hero.time<(900 if Book.today.school else 480) or hero.time+minutes>1290:return
	var proposed=record.duplicate(true)
	proposed.pages.append([int(hero.day),int(hero.time),choice,detail])
	if not valid(proposed):return
	record.pages.append(proposed.pages.back())
	hero.mood=mini(100,hero.mood+5)
	if not _advance(minutes):return
	Music.chime(1)
	_page(i)

func _quiz(stack:Node,i:int,prompt:String,answers:Array,correct:int,hint:String):
	_line(stack,prompt,22,app.TEAL)
	var feedback=app.text(stack,Book.pick("选对就可以落笔。试错不会扣时间。","Find the answer to write your page. Retry freely."),19,app.INK,true)
	var row=app.flow(stack)
	for n in answers.size():
		_key(row,answers[n],func():
			if n!=correct:
				feedback.text=hint
				feedback.add_theme_color_override("font_color",app.RED)
				return
			row.hide()
			for button in row.get_children():button.disabled=true
			feedback.text=Book.pick("对了，写下你的决定吧。","That’s it. Write your choice.")
			Music.chime(3)
			_decide(stack,i),n)

func _timetable(stack:Node):
	var section=app.School.group(-1)
	var target=section%app.School.STARTS.size()
	var subjects=[]
	for period in app.School.STARTS.size():
		var course=app.School.subject(0,section,period)
		subjects.append(Book.word(app.School.COURSES[course]))
	_hint(stack,Book.pick("入学第一天 · %s 班","First day · Class %s")%app.School.CLASSES[section])
	var row=app.flow(stack)
	for n in subjects.size():
		app.text(row,Book.clock(app.School.STARTS[n])+"   "+subjects[n],20,app.INK).custom_minimum_size.x=235
	var options=subjects.duplicate()
	options.sort()
	_quiz(stack,0,Book.pick("%s 响铃时，该上哪门课？","Which class starts at %s?")%Book.clock(app.School.STARTS[target]),options,options.find(subjects[target]),Book.pick("再看一眼左边的开课时间。","Check the start time beside the subject."))

func _route_quiz(stack:Node):
	var line=app.flow(stack)
	var sheet=load("res://art/atlas.png")
	for place in [15,16,17,18]:
		var side=app.column(line)
		app.photo(side,Book.atlas(sheet,place%7,floori(place/7.0),7,5,3),Vector2(149,83))
		app.text(side,Book.place(place),18,app.TEAL)
	_quiz(stack,3,Book.pick("从高中沿街向左走到图书馆，会经过哪里？","Heading left from school to the library, what do you pass?"),[Book.place(18),Book.place(16),Book.place(15)],1,Book.pick("找高中和图书馆中间的场馆。","Look between school and the library."))

func _arrange(stack:Node):
	_hint(stack,Book.pick("每把椅子 2 枚，每盏灯 3 枚，每只书箱 1 枚。至少两把椅子、一盏灯、一只箱子，正好用光 12 枚。","Seats cost 2, lamps 3 and book boxes 1. Spend all 12 on at least two seats, one lamp and one box."))
	var total=app.text(stack,"",22,app.RED)
	var adjust=app.flow(stack)
	var values=[0,0,0]
	var labels=[]
	var ready=app.action(stack,Book.pick("确定布置","Set up the room"),Callable())
	ready.pressed.connect(func():
		var code=values[0]*100+values[1]*10+values[2]
		if not _budget(code):return
		adjust.hide()
		ready.hide()
		_decide(stack,4,code))
	ready.disabled=true
	var refresh=func():
		var left=12-2*values[0]-3*values[1]-values[2]
		total.text=Book.pick("剩余 %d 枚","Tokens left %d")%left
		for index in labels.size():labels[index].text=Book.word([["椅子","Seats"],["灯","Lamps"],["书箱","Boxes"]][index])+" × "+str(values[index])
		ready.disabled=left!=0 or values[0]<2 or values[1]<1 or values[2]<1
	for index in 3:
		var group=HBoxContainer.new()
		group.add_theme_constant_override("separation",8)
		adjust.add_child(group)
		app.action(group,"−",func():
			values[index]=maxi(0,values[index]-1)
			refresh.call()).custom_minimum_size.x=57
		var label=app.text(group,"",20,app.TEAL)
		label.custom_minimum_size.x=118
		label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		labels.append(label)
		app.action(group,"+",func():
			var left=12-2*values[0]-3*values[1]-values[2]
			if left>=[2,3,1][index]:values[index]+=1
			refresh.call()).custom_minimum_size.x=57
	refresh.call()

func _interview(stack:Node):
	var role=_choice(6)
	var exercises=[
		[["两支温度计读数差两度。第一步呢？","The thermometers differ by two degrees. First step?"],[["直接取平均","Average them"],["先核对刻度","Check calibration"],["删掉较低的","Drop the lower"]],1,["先确认仪器读数是否可信。","First check that both instruments can be trusted."]],
		[["球员的名字有两种读音，赛前怎么准备？","A name has two pronunciations. Before going on air?"],[["询问本人","Ask the player"],["选短的","Use the shorter one"],["照上次念","Repeat last time"]],0,["让名字的主人决定。","Let its owner decide."]],
		[["码头 16:00 闭馆，广场 17:00，车站 18:00。离得一样远，先去哪？","Pier closes at 16:00, square at 17:00, station at 18:00. Same distance. Which first?"],[["车站","Station"],["广场","Square"],["码头","Pier"]],2,["先送最早关门的地方。","Go by closing time."]]
	][role]
	var answers=[]
	for word in exercises[1]:answers.append(Book.word(word))
	_quiz(stack,7,Book.word(exercises[0]),answers,exercises[2],Book.word(exercises[3]))

func _application(i:int,route:int):
	var stack=_panel(Book.word(Story.PAGES[i][3])+"   ·   "+_route(route),_page.bind(i))
	if i==8:
		_line(stack,Book.pick("第一志愿已写好。还要填一所备选吗？","First choice penciled in. Add a backup?"))
		var row=app.flow(stack)
		for n in 3:
			if n!=route:app.action(row,_route(n),_write.bind(i,route,n+1))
		app.action(row,Book.pick("只填第一志愿","First choice only"),_write.bind(i,route,0))
		return
	_line(stack,Book.pick("挑一份附件寄出。选材会改变收到的回信。","Choose an enclosure to send. The reply depends on what you send."),22)
	for n in 3:
		var evidence=EVIDENCE[n]
		var label=Book.word(Story.PAGES[i][5+n][0])+"    /    "+_answer(evidence)
		app.action(stack,label,_write.bind(i,n,route))

# Meeting someone here only writes the existing signature flag, never a relationship.
func _present(who:int) -> bool:
	if Book.today.grade<3 or who<0 or who>=25:return false
	if hero.signatures[who] or not hero.met[who]:return false
	var visible=app.world.schedule.visible_people(Book.area)
	return who in visible and app.world.schedule.current[who].task not in [0,2,12]

func _signatures():
	var stack=_panel(Book.pick("纪念册签名","Yearbook signatures")+"    %d / 25"%hero.signatures.count(true),graduate if _pending() else _book)
	_hint(stack,Book.pick("高四起可以找认识的同学当面签名。上课、赶路或休息时先等等。空白的页可以一直留着。","From senior year, collect signatures in person from classmates you know. Wait through lessons, travel or sleep. Blank pages are fine."))
	app.world.schedule.refresh()
	var signed=PackedStringArray()
	var unsigned=[]
	for i in 25:
		if hero.signatures[i]:signed.append(Book.person(i))
		elif hero.met[i]:unsigned.append(i)
	if signed.size():_line(stack,"    ·    ".join(signed),20,app.RED)
	for who in unsigned:
		var now=app.world.schedule.current[who]
		var row=app.flow(stack)
		app.text(row,Book.person(who),20,app.INK).custom_minimum_size.x=178
		app.text(row,Book.place(now.area)+"    ·    "+Book.word(Book.db.tasks[now.task]),19,app.TEAL).custom_minimum_size.x=340
		if _present(who):
			app.action(row,Book.pick("请签名","Ask to sign"),_sign.bind(who),true)
		elif not _pending() and now.task not in [0,2,12]:
			app.action(row,Book.pick("去找对方","Find them"),Callable(app,"locate").bind(who))
	if unsigned.is_empty():_line(stack,Book.pick("认识的同学都签过了，剩下的空白也可以留给明年。","No outstanding signatures from people you’ve met. Save the blank pages for later."))
	if _pending():app.action(app.flow(stack),Book.pick("回到典礼","Back to the ceremony"),graduate)

func _sign(who:int):
	if not _present(who):return
	hero.signatures[who]=true
	if not _advance(0):return
	var stack=_panel(Book.person(who),_signatures,344)
	_line(stack,Book.word(preload("res://game/moments.gd").MOMENTS[who][6]),23)
	app.action(app.flow(stack),Book.pick("继续收集","Keep collecting"),_signatures)

func _retrospective() -> bool:
	return hero.day>Book.db.graduation

func _locker(mask=0):
	if not _senior():return
	var stack=_panel(Book.pick("十七号柜  ·  最后一次整理","Locker 17  ·  Clearing out"),graduate if Book.today.grade==4 else _book)
	Art.strip(stack,1,3)
	if record.locker:
		_hint(stack,_stamp(record.locker[0])+"   "+Book.clock(record.locker[1]))
		for n in 3:
			var keep=(record.locker[2] & (1<<n))!=0
			var item=Story.KEEPSAKES[n]
			_line(stack,Book.word(item[0])+"    /    "+Book.word(item[1 if keep else 2]),20)
		if Book.today.grade==4:app.action(app.flow(stack),Book.pick("去礼堂","To the auditorium"),_performance,true)
		return
	if _retrospective():_hint(stack,Book.pick("补记毕业日，这次回忆不改变当前位置和背包。","Reconstruct graduation day without changing your location or inventory."))
	else:
		if not _hours(stack,900 if Book.today.school else 420,1320,15,_locker):return
		if not _school_link(stack,_locker):return
	_line(stack,Book.pick("挑出要带走的东西。没选的留给下一个打开柜门的人。","Pick what to take. Leave the rest for the next person to open the door."),21)
	var row=app.flow(stack)
	for n in 3:
		var keep=(mask & (1<<n))!=0
		app.action(row,("✓  " if keep else "")+Book.word(Story.KEEPSAKES[n][0]),_locker.bind(mask^(1<<n)),keep)
	if _choice(0)>=0:_hint(stack,Book.pick("高一画下的记号还在","Your first-year mark is still there")+"    ·    "+_answer(0))
	var cookie=hero.get("locker",0)==1 and not _retrospective()
	var buttons=app.flow(stack)
	app.action(buttons,Book.pick("关上柜门并取回曲奇","Close and retrieve cookie") if cookie else Book.pick("关上柜门","Close the locker"),_pack.bind(mask),true)
	app.action(buttons,Book.pick("签名页","Signature page"),_signatures)

func _pack(mask:int):
	if not _senior() or record.locker or mask not in range(8):return
	var recall=_retrospective()
	if not recall:
		if Book.area!=17 or not Book.inside or hero.classroom>=0:return
		if hero.time<(900 if Book.today.school else 420) or hero.time+15>1320:return
		if hero.get("locker",0)==1:
			hero.gifts+=1
			hero.locker=0
	record.locker=[int(hero.day),int(hero.time),mask]
	if _advance(0 if recall else 15):
		Music.chime(4)
		_locker()

# Rendering this screen must stay idempotent. Both hud() and sleep_until() may call it.
func graduate():
	if Book.today.grade!=4:
		_book()
		return
	var stack=_panel(Book.pick("毕业典礼  ·  给未来的你","Graduation · Dear future me"),Callable() if _pending() else _calendar,676)
	Art.strip(stack,3,maxi(0,_choice(11)))
	_line(stack,Book.pick("爸爸妈妈的信：「你从没欠我们一座奖杯。记得，周日的早餐永远有你的位置。」","Mom and Dad: “You never owed us a trophy. There’s always a seat for you at Sunday breakfast.”"),21)
	var row=app.flow(stack)
	app.action(row,("✓ " if record.locker else "")+Book.pick("十七号柜","Locker 17"),_locker,not record.locker)
	app.action(row,Book.pick("签名","Signatures")+"  %d/25"%hero.signatures.count(true),_signatures)
	app.action(row,("✓ " if record.show else "")+Book.pick("毕业演出","Finale"),_performance,record.locker.size()>0 and not record.show)
	app.action(row,("✓ " if record.exit else "")+Book.pick("最后一次放学","Last bell"),_farewell,record.show.size()>0 and not record.exit)
	app.action(row,Book.pick("成长册","Four years"),_book)
	if _pending():
		var hint=Book.pick("现在选择去向，或先完成告别。毕业后仍可回看，空白页不影响毕业。","Choose now or say goodbye first. You can revisit the ceremony. Blank pages don’t block graduation.")
		if _accepted()>=0:hint=Book.pick("已回复","Accepted")+"   ·   "+_route(_accepted())+"    /    "+hint
		_hint(stack,hint)
		var choices=app.flow(stack)
		for index in 3:
			# 只有确认去向并保存后才播放短片，重开典礼不会触发。
			_key(choices,Book.word(Book.db.pathways[index]),_choose_future.bind(index),index,index==_accepted())
	else:
		_hint(stack,Book.pick("已经选择","Your choice")+"    ·    "+_route(hero.future))
		app.action(app.flow(stack),_ending_title(),_ending,true)

func _performance(track=-1,notes=[]):
	if Book.today.grade!=4:return
	var stack=_panel(Book.pick("礼堂  ·  毕业演出","Auditorium  ·  Graduation show"),graduate)
	if record.show:
		Art.strip(stack,2,record.show[2])
		_line(stack,Book.word(Story.PAGES[11][5+record.show[2]][1]),23)
		_hint(stack,_stamp(record.show[0])+"   ·   "+(Book.pick("亲手指挥","Conducted") if record.show[3] else Book.pick("全班合奏","Class ensemble")))
		app.action(app.flow(stack),Book.pick("最后一次放学","Last bell"),_farewell,true)
		return
	if not _retrospective():
		if not _hours(stack,420,1380,25,_performance):return
		if not _school_link(stack,_performance):return
	if track<0:
		Art.strip(stack,2,maxi(_choice(11),0))
		_line(stack,Book.pick("你负责最后四拍。选一种声音，也可以交给全班合奏。","The last four beats are yours. Pick a sound or cue the whole ensemble."))
		if _choice(11)>=0:_hint(stack,Book.pick("排练曲目","Rehearsed")+"    ·    "+_answer(11))
		var row=app.flow(stack)
		for n in 3:_key(row,Book.word(Story.PAGES[11][5+n][0]),_performance.bind(n),n,n==_choice(11))
		return
	var names=[Book.pick("铃","Bell"),Book.pick("纸","Page"),Book.pick("步","Step")]
	var score=PackedStringArray()
	for n in 4:score.append(("✓ " if n<notes.size() else "")+names[TRACKS[track][n]])
	_line(stack,"     ·     ".join(score),28,app.RED)
	_hint(stack,Book.pick("照谱点四拍，或按 1、2、3。按错时停在原拍，跟上就好。","Follow the score by tapping or using 1, 2 and 3. A wrong note lets you retry the beat."))
	var keys=app.flow(stack)
	for n in 3:_key(keys,str(n+1)+"    "+names[n],_beat.bind(track,notes,n),n,n==TRACKS[track][notes.size()]).custom_minimum_size.x=173
	app.action(app.flow(stack),Book.pick("请全班合奏","Cue the ensemble"),_play.bind(track,false))

func _beat(track:int,notes:Array,n:int):
	if record.show or notes.size()>=4 or track not in range(3):return
	if n!=TRACKS[track][notes.size()]:
		Music.fx(2)
		return
	Music.chime([3,1,4][n])
	var played=notes+[n]
	if played.size()==4:_play(track,true)
	else:_performance(track,played)

func _play(track:int,manual:bool):
	if Book.today.grade!=4 or record.show or track not in range(3):return
	if not _retrospective() and (Book.area!=17 or not Book.inside or hero.time<420 or hero.time+25>1380):return
	record.show=[int(hero.day),int(hero.time),track,int(manual)]
	if _advance(0 if _retrospective() else 25):
		Music.chime(0)
		_performance()

func _farewell(step=0):
	if Book.today.grade!=4:return
	var stack=_panel(Book.pick("最后一次放学","The last bell"),graduate)
	if record.exit:
		Art.strip(stack,3,record.exit[2])
		_line(stack,Book.word(Story.ENCORE[record.exit[2]][1]),24)
		app.action(app.flow(stack),Book.pick("给未来的你","Dear future me") if _pending() else _ending_title(),graduate if _pending() else _ending,true)
		return
	if not record.locker or not record.show:
		_line(stack,Book.pick("离校前，把最后两件事做完吧。也可以直接回典礼选去向。","Finish up before walking out, or go back to graduation to choose your path."))
		var links=app.flow(stack)
		if not record.locker:app.action(links,Book.pick("整理十七号柜","Clear locker 17"),_locker,true)
		if not record.show:app.action(links,Book.pick("毕业演出","Graduation show"),_performance,true)
		return
	if not _retrospective():
		if not _hours(stack,420,1438,10,_farewell):return
		if not _school_link(stack,_farewell):return
	if step==0:
		Art.strip(stack,0,3)
		var mask=record.locker[2]
		var note=Book.pick("书包很轻。柜子里的东西正等着下一个人。","Your bag feels light. Everything waits for the next student.")
		if mask:
			for n in 3:
				if mask & (1<<n):
					note=Book.word(Story.KEEPSAKES[n][0])+"   ·   "+Book.word(Story.KEEPSAKES[n][1])
					break
		_line(stack,note,22)
		_hint(stack,Book.pick("讲台上只剩下粉笔灰。值日表里，你的名字不用再擦了。","Just chalk dust on the desk. There’s no need to erase your name from the duty list."))
		app.action(app.flow(stack),Book.pick("关窗，熄灯","Close windows and switch off"),_farewell.bind(1),true)
	else:
		_line(stack,Book.pick("推开门，走廊里的脚步声变成了树上的蝉鸣。你最后一次以学生的身份迈过门槛。","You push the door. Footsteps give way to cicadas. One last step across the threshold as a student."),24)
		var row=app.flow(stack)
		for i in 2:app.action(row,Book.word(Story.ENCORE[i][0])+"   ·   "+Book.pick("走出教学楼","Walk out"),_leave.bind(i),true)

func _leave(choice:int):
	if Book.today.grade!=4 or record.exit or not record.show or not record.locker or choice not in [0,1]:return
	if not _retrospective():
		if Book.area!=17 or not Book.inside or hero.time<420 or hero.time+10>1438:return
		Book.enter(17,false,Vector2(638,417))
		app.world.load_area()
	record.exit=[int(hero.day),int(hero.time),choice]
	if _advance(0 if _retrospective() else 10):
		Music.chime(4)
		_farewell()

func _choose_future(index:int):
	if not _pending() or index not in [0,1,2]:return
	var variant=2
	if _choice(1)>=0:variant=0 if _choice(1)==index else 1
	hero.future=index
	record.ending=[int(hero.day),int(hero.time),variant,record.pages.size(),hero.signatures.count(true)]
	if _advance(0):Album.play(app,Callable(app,"yearbook"))

func shared_album(back:Callable):
	Album.open(app,back)

func _ending_text() -> Array:
	var variant=record.ending[2] if record.ending else 2
	return Story.ENDINGS[hero.future][variant]

func _ending_title() -> String:
	return Book.word(_ending_text()[0])

func _ending():
	if hero.future not in [0,1,2]:return
	var stack=_panel(_route(hero.future)+"    ·    "+_ending_title(),Callable(app,"yearbook"))
	Art.strip(stack,3,hero.future)
	_hint(stack,app.goals.summary())
	_line(stack,Book.word(_ending_text()[1]),24)
	if record.ending:
		var row=record.ending
		_hint(stack,_stamp(row[0])+Book.pick("    ·    当时写过 %d 页，收集 %d 个签名。","    ·    At the time, %d pages and %d signatures.")%[row[3],row[4]])
		if row[3]>1:_line(stack,Book.pick("拆开高一的信","Your first-year letter")+"    ·    "+_answer(1),20,app.RED)
		if row[3]>10:_line(stack,Book.pick("寄出的答复","Your reply")+"    ·    "+_answer(10),20,app.TEAL)
	if record.exit:_line(stack,Book.word(Story.ENCORE[record.exit[2]][1]),19)
	var row=app.flow(stack)
	app.action(row,Book.pick("校友日历","Alumni calendar"),_calendar,true)
	app.action(row,Book.pick("回到小镇","Back to town"),Callable(app,"hud"))
	app.action(row,Book.pick("下一周目","New cycle"),_legacy)

func yearbook(stack:Node):
	_hint(stack,app.goals.summary())
	var memories=app.flow(stack)
	app.action(memories,Book.pick("成长目标","Goals"),app.goals.open.bind(app.yearbook))
	app.action(memories,Book.pick("匿名评语","Anonymous notes"),app.letters.open.bind(app.yearbook))
	var back=Callable(app,"yearbook")
	app.action(memories,Book.pick("共同纪念册","Our album"),shared_album.bind(back))
	if _alum() and not Album.pages(app).is_empty():
		app.action(memories,Book.pick("重放毕业短片","Replay graduation"),Album.play.bind(app,back))
	var row=app.flow(stack)
	app.action(row,Book.pick("四年成长册","Four school years")+"   %d/12"%record.pages.size(),_book)
	if Book.today.grade>=3:app.action(row,Book.pick("签名","Signatures")+"   %d/25"%hero.signatures.count(true),_signatures)
	if Book.today.grade==4:
		app.action(row,Book.pick("毕业日","Graduation"),graduate)
		if hero.future in [0,1,2]:
			app.action(row,Book.pick("结局","Ending")+"  ·  "+_ending_title(),_ending,true)
			_line(stack,Book.word(_ending_text()[1]),20,app.TEAL)
			var alumni_row=app.flow(stack)
			app.action(alumni_row,Book.pick("校友日历","Alumni calendar"),_calendar)
			app.action(alumni_row,Book.pick("下一周目","New cycle"),_legacy)
			app.action(alumni_row,Book.pick("回到小镇","Back to town"),Callable(app,"hud"))
	if FileAccess.file_exists(_cycle_path(4)):
		app.action(app.flow(stack),Book.pick("历届存档","Cycle archives"),_archives)
	if record.legacy:
		_hint(stack,Book.pick("第 %d 周目    ·    上一次的去向","Cycle %d    ·    Previous path")%(record.legacy[0]+1)+"    "+_route(record.legacy[1]))

func _alum() -> bool:
	return Book.today.grade==4 and hero.future in [0,1,2]

func _events() -> Array:
	return [4+int(hero.future),0,3,2,1]

func _previous(kind:int) -> Array:
	for i in range(record.visits.size()-1,-1,-1):
		if record.visits[i][2]==kind:return record.visits[i]
	return []

func _event_text(kind:int,chapter:int) -> Array:
	if kind!=0 or chapter==0:return Story.ALUMNI[kind]
	return [Story.ALUMNI[0][0]]+Story.MENTOR[chapter-1]

func _event_title(kind:int) -> String:
	return Book.word(Story.ALUMNI[kind][0])

func _winter(d:Dictionary) -> bool:
	return d.month==12 and d.num>=22 or d.month==1 and d.num<=3

func _summer(d:Dictionary) -> bool:
	return d.month==6 and d.num>=8 or d.month in [7,8] or d.month==9 and d.num<7

func _available(kind:int,day:int) -> bool:
	if not _alum() or day<hero.day or day>100000 or kind not in _events():return false
	if day==hero.get("alumniDay",-1) or (record.visits and day<=record.visits.back()[0]):return false
	var d=Book.calendar(day)
	if kind==1:return _winter(d)
	if kind==2:return _summer(d)
	if kind==3:return day%7>=5
	if kind==0:return day%7<5 and not _winter(d) and not _summer(d) and not (d.month==3 and d.num in range(15,22)) and d.event!=4
	return day%7 in [1,3,5]

func _next_visit(kind:int) -> int:
	var first=int(hero.day)
	var last=_previous(kind)
	if last:
		# A mentoring session and a project recur weekly. Each break is one visit,
		# including a winter break split across December and the following January.
		if kind==1:
			var d=Book.calendar(last[0])
			first=maxi(first,last[0]+(35-d.num if d.month==12 else 4-d.num))
		elif kind==2:
			var end=Book.calendar(last[0])
			var date={"year":end.year,"month":9,"day":7,"hour":0,"minute":0,"second":0}
			first=maxi(first,roundi((Time.get_unix_time_from_datetime_dict(date)-Book.START)/86400.0))
		else:first=maxi(first,last[0]+7)
	var slot=Story.HOURS[kind]
	if hero.time+slot[3]>slot[2]:first=maxi(first,int(hero.day)+1)
	for day in range(first,mini(first+370,100001)):
		if _available(kind,day):return day
	return -1

func _today_note() -> String:
	for kind in _events():
		if _next_visit(kind)==hero.day:
			return _event_title(kind)+"    ·    "+Book.place(Story.HOURS[kind][0])+"    "+Book.clock(Story.HOURS[kind][1])
	return Book.pick("看看下次返校的日期。","See when to visit next.")

func alumni(stack:Node):
	if not _alum():return
	var row=app.flow(stack)
	app.action(row,Book.pick("校友活动","Alumni activities"),_calendar)
	for kind in _events():
		if Book.area==Story.HOURS[kind][0] and _next_visit(kind)==hero.day:
			app.action(row,_event_title(kind),_visit.bind(kind),true)

func _calendar():
	if not _alum():return
	var stack=_panel(_route(hero.future)+"    ·    "+_stamp(hero.day)+"    "+Book.clock(hero.time),Callable(app,"hud"))
	var tabs=app.flow(stack)
	app.action(tabs,Book.pick("四年成长册","Four years"),_book)
	app.action(tabs,Book.pick("毕业日","Graduation"),graduate)
	app.action(tabs,Book.pick("结局","Ending"),_ending)
	app.action(tabs,Book.pick("校友手账","Alumni journal"),_journal)
	app.action(tabs,Book.pick("下一周目","New cycle"),_legacy)
	_hint(stack,Book.pick("每天一项。带新生、聚会和去向实践相隔至少七天，同一寒暑假各参加一次。","One activity per day. Repeat mentoring, reunions and projects after seven days. One visit per school break."))
	for kind in _events():
		var day=_next_visit(kind)
		if day<0:continue
		var row=app.flow(stack)
		var slot=Story.HOURS[kind]
		var title=_event_title(kind)+"   × "+str(record.tally[kind])
		var button=app.action(row,title,_visit.bind(kind),day==hero.day)
		button.custom_minimum_size.x=322
		app.text(row,Book.place(slot[0])+"  "+Book.clock(slot[1])+"–"+Book.clock(slot[2]),18,app.TEAL).custom_minimum_size.x=285
		app.text(row,_stamp(day) if day!=hero.day else Book.pick("今天","Today"),18,app.INK)
	if record.visits:
		var last=record.visits.back()
		_hint(stack,_stamp(last[0])+"   ·   "+Book.word(_event_text(last[2],last[4])[last[3]+2][1]))

func _visit(kind:int):
	if not _alum() or kind not in _events():return
	var stack=_panel(_event_title(kind),_calendar)
	var day=_next_visit(kind)
	if day<0:return
	var slot=Story.HOURS[kind]
	var line=Book.place(slot[0])+"    ·    "+_stamp(day)
	_line(stack,line,22,app.RED)
	var last=_previous(kind)
	if last:
		_hint(stack,Book.pick("上一次","Last time")+"    ·    "+_stamp(last[0])+"    /    "+Book.word(_event_text(kind,last[4])[last[3]+2][1]))
	if day>hero.day:
		_hint(stack,Book.clock(slot[1])+"–"+Book.clock(slot[2])+"    ·    "+str(slot[3])+Book.pick(" 分钟"," min"))
		app.action(app.flow(stack),Book.pick("快进到这天","Skip to this day"),_skip.bind(day))
		return
	if Book.area!=slot[0]:
		app.action(app.flow(stack),Book.pick("前往 ","Go to ")+Book.place(slot[0]),_travel.bind(slot[0],false,_visit.bind(kind)),true)
		return
	if not _hours(stack,slot[1],slot[2],slot[3],_visit.bind(kind)):return
	var chapter=mini(2,record.tally[0]) if kind==0 else 0
	var page=_event_text(kind,chapter)
	if kind==0 and _choice(0)>=0:_hint(stack,Book.pick("想起自己的第一天","Your first day")+"    ·    "+_answer(0))
	if kind==3 and hero.signatures.count(true)>0:_hint(stack,Book.pick("你带来了有 %d 个签名的纪念册。","You brought a yearbook with %d signatures.")%hero.signatures.count(true))
	if kind==2 and Book.today.weather in [2,3,5]:
		_hint(stack,Book.pick("天气不好，课程移到湖边的有顶长廊。","The class moves to the covered lakeside walkway."))
	_line(stack,Book.word(page[1]),23)
	var choices=app.flow(stack)
	for n in 2:_key(choices,Book.word(page[2+n][0]),_attend.bind(kind,n),n)

func _attend(kind:int,choice:int):
	if not _alum() or kind not in _events() or choice not in [0,1] or _next_visit(kind)!=hero.day:return
	var slot=Story.HOURS[kind]
	if Book.area!=slot[0] or hero.time<slot[1] or hero.time+slot[3]>slot[2]:return
	var chapter=mini(2,record.tally[0]) if kind==0 else 0
	var note=[int(hero.day),int(hero.time),kind,choice,chapter]
	record.visits.append(note)
	if record.visits.size()>LOG_LIMIT:record.visits.pop_front()
	record.tally[kind]+=1
	hero.alumniDay=int(hero.day)
	hero.mood=mini(100,hero.mood+8)
	if not _advance(slot[3]):return
	Music.chime(3)
	var stack=_panel(_event_title(kind),_calendar,410)
	_line(stack,Book.word(_event_text(kind,chapter)[choice+2][1]),23)
	_hint(stack,_stamp(note[0])+"    "+Book.clock(note[1])+"–"+Book.clock(hero.time)+"    ·    "+Book.place(slot[0]))
	app.action(app.flow(stack),Book.pick("回到小镇","Back to town"),Callable(app,"hud"),true)

func _journal():
	var stack=_panel(Book.pick("校友手账","Alumni journal"),_calendar)
	_hint(stack,Book.pick("保留最近 %d 次的记录，累计次数显示在校友日历。","Last %d visits. Lifetime totals appear on your alumni calendar.")%LOG_LIMIT)
	for i in range(record.visits.size()-1,-1,-1):
		var note=record.visits[i]
		var page=_event_text(note[2],note[4])
		var branch=page[2+note[3]]
		_line(stack,_stamp(note[0])+"  "+Book.clock(note[1])+"    ·    "+Book.word(page[0])+"    /    "+Book.word(branch[0]),20,app.RED)
		_hint(stack,Book.word(branch[1]))

# Creation never loads a new game into Book. A detached instance uses the same reset
# and save format. Both destinations must still be unoccupied at confirmation time.
# Extra pairs have their own names, derived from the active save namespace
# so demo-test never mixes with a normal playthrough. IDs 1..3 are manual slots.
func _cycle_path(slot:int) -> String:
	if slot<=3:return Book.path(slot)
	return Book.path(0).get_basename()+"_years_%05d.json"%slot

func _empty(slot:int) -> bool:
	if slot<1:return false
	var path=_cycle_path(slot)
	return not FileAccess.file_exists(path) and not FileAccess.file_exists(path+".tmp")

func _pair_id() -> int:
	var slot=4
	while not _empty(slot) or not _empty(slot+1):slot+=2
	return slot

func _archives(first=-1):
	var stack=_panel(Book.pick("历届存档","Cycle archives"),Callable(app,"saves"))
	_hint(stack,Book.pick("每组保留毕业时的存档和新学期起点。读取后，后续进度写入日常自动档。","Each pair preserves graduation and a fresh start. After loading, progress goes to your regular autosave."))
	var latest=_pair_id()-2
	if first<0:first=latest
	for slot in range(first,maxi(3,first-10),-2):
		var row=app.flow(stack)
		app.text(row,"#%d"%floori((slot-2)/2.0),20,app.TEAL)
		for offset in 2:
			var entry=Book.read_save(_cycle_path(slot+offset))
			if not entry:continue
			var label=Book.pick("毕业","Graduate") if offset==0 else Book.pick("入学","Freshman")
			label+="   ·   "+entry.name+"   "+str(Book.calendar(entry.day).year)
			app.action(row,label,_confirm_load.bind(slot+offset))
	var pages=app.flow(stack)
	if first<latest:app.action(pages,Book.pick("较新","Newer"),_archives.bind(first+10))
	if first>=14:app.action(pages,Book.pick("较早","Older"),_archives.bind(first-10))

func _confirm_load(slot:int):
	var entry=Book.read_save(_cycle_path(slot))
	if not entry:return
	var stack=_panel(entry.name+"   ·   "+_stamp(entry.day),_archives,340)
	_line(stack,Book.pick("读取后会替换当前自动存档，历届存档和手动槽保持原样。","Loading replaces your current autosave. Archives and manual slots stay intact."),21,app.RED)
	app.action(stack,Book.pick("确认读取","Confirm load"),Callable(app,"restore_game").bind(entry))

func _free_slots() -> Array:
	var slots=[]
	for slot in range(1,4):
		if _empty(slot):slots.append(slot)
	return slots

func _bonuses() -> Array:
	return [Book.pick("车票钱","Travel money")+"  +$12",Book.pick("曲奇","Cookies")+"  +3",Book.pick("手账本","Notebooks")+"  +2"]

func _legacy():
	if not _alum():return
	var stack=_panel(Book.pick("下一周目  ·  留给新生的礼物","New cycle  ·  A freshman gift"),_calendar)
	_line(stack,Book.pick("保留姓名、外观、班级、宠物和友情模式。新学期从高一开始，新的人际关系和经历由你书写。","Keep your name, appearance, class, pet and friendship-mode setting. Start fresh in your first year."),22)
	var slots=_free_slots()
	if slots.size()<2:
		var first=_pair_id()
		slots=[first,first+1]
		_hint(stack,Book.pick("空手动槽不足，另建一组历届存档。可从纪念册读取，不改动现有存档。","Fewer than two manual slots are free. Create a separate archive pair in your yearbook without changing existing saves."))
	else:
		_hint(stack,Book.pick("只新建两个档案。#%d 备份当前毕业进度，#%d 存放新生档。创建后仍在原游戏，自动档不变。","Create two files. #%d backs up your graduate and #%d holds the freshman. You stay here and autosave is untouched.")%[slots[0],slots[1]])
	if FileAccess.file_exists(_cycle_path(4)):app.action(app.flow(stack),Book.pick("历届存档","Cycle archives"),_archives)
	var row=app.flow(stack)
	for i in 3:app.action(row,_bonuses()[i],_confirm_legacy.bind(slots[0],slots[1],i))

func _confirm_legacy(backup:int,slot:int,gift:int):
	var stack=_panel(Book.pick("确认新建两个存档","Create two new saves?"),_legacy,338)
	var label=Book.pick("毕业备份 #%d    /    新生 #%d","Graduate backup #%d    /    Freshman #%d")%[backup,slot]
	if backup>3:label=Book.pick("历届存档  ·  第 %d 组","Cycle archive  ·  Pair %d")%floori((backup-2)/2.0)
	_line(stack,label+"    ·    "+_bonuses()[gift])
	app.action(stack,Book.pick("新建并保留当前进度","Create and keep current progress"),_create_legacy.bind(backup,slot,gift),true)

func _create_legacy(backup:int,slot:int,gift:int):
	if not _alum() or gift not in range(3) or backup==slot:return
	if backup>3 and (backup!=_pair_id() or slot!=backup+1):return
	if backup<=3 and slot>3:return
	if not _empty(backup) or not _empty(slot):
		_legacy()
		return
	var error=Book.pick("无法完成新建。请检查存档管理，再次确认空槽。","Could not finish creating files. Check available slots in Saves.")
	if not Book.save(0,_cycle_path(backup)):
		app.info(Book.pick("备份失败","Backup failed"),error,_legacy)
		return
	var old=Book.read_save(_cycle_path(backup))
	if not old or old.get("future")!=hero.future or old.get("day")!=hero.day or old.get("years")!=record or not _empty(slot):
		app.info(Book.pick("未能核对毕业档","Could not verify backup"),error,Callable(app,"saves"))
		return
	var branch=Book.get_script().new()
	branch.db=Book.db
	branch.reset()
	branch.move_in()
	for field in ["name","pet","gender","friendOnly","group","controlSize"]:
		if hero.has(field):branch.hero[field]=hero[field]
	branch.hero.look=hero.look.duplicate(true)
	branch.hero.wardrobe=hero.wardrobe.duplicate(true)
	var cycle=record.legacy[0]+1 if record.legacy else 1
	branch.hero.years.legacy=[mini(cycle,9999),int(hero.future),gift]
	match gift:
		0:branch.hero.money+=12
		1:branch.hero.gifts+=3
		2:branch.hero.presents[1]+=2
	var created=_empty(slot) and branch.save(0,_cycle_path(slot))
	branch.free()
	var check=Book.read_save(_cycle_path(slot)) if created else {}
	if not check or check.get("day")!=0 or check.get("future")!=-1 or check.get("years",{}).get("legacy",[]).size()!=3:
		app.info(Book.pick("已保存毕业备份","Graduate backup created"),error,Callable(app,"saves"))
		return
	var stack=_panel(Book.pick("两个档案已核对","Both saves verified"),_calendar,337)
	if backup>3:_line(stack,Book.pick("两个档案都能在纪念册的「历届存档」中找到。","Both files are available under Cycle archives in your yearbook."))
	else:_line(stack,Book.pick("毕业备份在 #%d。需要开新周目时，从存档管理读取 #%d。","Your graduate is in #%d. Load #%d from Saves when you want to start the new cycle.")%[backup,slot])
	var row=app.flow(stack)
	app.action(row,Book.pick("继续校友生活","Keep playing as a graduate"),Callable(app,"hud"),true)
	if backup>3:app.action(row,Book.pick("历届存档","Cycle archives"),_archives)
	else:app.action(row,Book.pick("存档管理","Saves"),Callable(app,"saves"))
