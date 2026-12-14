extends RefCounted

const SharedSocial=preload("res://game/together_social.gd")
const Data=preload("res://game/network_data.gd")
const School=preload("res://game/school.gd")
const FEED_TIMES=[420,472,School.ENDS[0]+3,671,728,School.ENDS[-1]+4,978,1125,1275]
const CLASS_TIMES=[426,School.ENDS[0]+1,School.STARTS[1]-30,School.ENDS[-1]+5,1150]
const CLUB_TIMES=[438,925,1165]
var app
var net:
	get:return app.network
var hero:Dictionary:
	get:return Book.hero

# [日期, 频道内固定编号, 原帖时间, 发起人, 接话人, 内容表, 题号, 选项, 回复时间]
# 用编号冻结已参与的讨论，避免换社、比赛和语言切换改写旧记录。
func _record(day:int,id:int) -> Array:
	for msg in net.state.posts:
		if msg[0]==day and msg[1]==id:return msg
	return []

func _channel(id:int) -> int:
	return floori(id/10.0)

func _name(channel:int) -> String:
	if channel==0:return app.local("动态","Feed")
	if channel==1:
		var group=app.School.CLASSES[app.School.group(-1)]
		return group+(app.local(" 班校友群"," alumni") if Book.today.grade==4 else app.local(" 班群"," class"))
	if channel==7:return app.local("我的动态","My post")
	return Book.word(app.db.clubs[channel-2])+app.local("交流区"," forum")

func _members() -> Array:
	var result=[]
	for who in 25:
		if app.School.group(who)==app.School.group(-1):result.append(who)
	return result

func _buddy(who:int,members:Array,seed_value:int) -> int:
	var best=-1
	var score=-1
	for other in members:
		if other==who:continue
		var weight=net.tie(who,other,true)+(seed_value*7+other*13)%5
		if weight>score:
			score=weight
			best=other
	return best

func _course(section:int,period:int) -> int:
	return app.School.subject(hero.day,section,period)

func _topic(channel:int,pos:int,who:int) -> int:
	var d=Book.today
	if channel==1:
		if d.school:
			# 两次下课后各讨论一次该班刚结束的课程，保留原来的五个帖子编号。
			if pos==0:return 24 if School.exam_day(hero.day)>=0 else 12+d.weather
			if pos==1:return _course(School.group(-1),0)
			if pos==2:return 23 if d.event>=0 else 8+d.season
			if pos==3:return _course(School.group(-1),1)
			return 18+d.grade
		if d.event>=0 and pos==3:return 23
		if pos==0:return 18+d.grade
		if pos==1:return 12+d.weather
		if pos==2:return 8+d.season
		return (int(hero.day)+pos*3)%8
	if pos==0:return 12+d.weather
	if pos==2 and d.school:return _course(app.School.group(who),0)
	if pos==3:return 8+d.season
	if pos==5 and d.event>=0:return 23
	if pos==8:return 18+d.grade
	return -1

func _team_topic(team:int,pos:int) -> int:
	var game_day=hero.matchDay[team]
	if pos==0 and game_day>=0 and hero.day-game_day==1 and hero.results[team]>0:
		return 10 if hero.results[team]==1 else 11
	if pos==1 and team>=2 and Book.today.weather in [3,5]:return 12
	if pos==2:return -1
	return team+5*((int(hero.day)+pos+Book.today.grade)%2)

func available(channel:int) -> Array:
	var messages=[]
	var times=FEED_TIMES if channel==0 else CLASS_TIMES if channel==1 else CLUB_TIMES
	var members=range(25) if channel==0 else _members() if channel==1 else app.db.teams[channel-2].players
	for pos in times.size():
		var at=times[pos]
		var id=channel*10+pos
		var old=_record(hero.day,id)
		if old:
			# 旧档已有回复的帖子按原发布时间展示，不因新铃点暂时消失。
			if hero.time>=old[2]:messages.append(old)
			continue
		if hero.time<at:continue
		# 16:18 的双人合作不能同时出现在故事现场。已经回复的旧帖保留原文。
		if channel==0 and pos==6 and hero.has("together"):
			var duo=Data.DUOS[int(hero.day)%25]
			if SharedSocial.Data.gathering(duo[0],at) or SharedSocial.Data.gathering(duo[1],at):continue
		var seed_value=int(hero.day)*7+pos*3+channel+Book.today.grade
		var who=members[(seed_value if channel<2 else seed_value+pos)%members.size()]
		if channel==0 and pos==6:who=Data.DUOS[int(hero.day)%25][0]
		var buddy=_buddy(who,members,seed_value)
		if channel==0 and pos==6:buddy=Data.DUOS[int(hero.day)%25][1]
		var topic=_topic(channel,pos,who) if channel<2 else _team_topic(channel-2,pos)
		var table=0 if channel<2 else 1
		if topic<0:
			table=2
			topic=who
		messages.append([int(hero.day),id,at,who,buddy,table,topic,-1,0])
	if channel==0:
		var mine=_record(hero.day,70)
		if mine:messages.append(mine)
	messages.sort_custom(func(a,b):return a[2]>b[2])
	return messages

func _line(msg:Array,part:int) -> String:
	var id=msg[6]
	var day=Book.calendar(msg[0])
	if msg[5]==3:return _self_line(msg,part)
	if msg[5]==2:
		if msg[1]==6 and part==0:
			var duo=Data.DUOS[msg[0]%25]
			return Book.person(duo[0])+" + "+Book.person(duo[1])+"    "+duo[2+app.lang]
		if msg[1]==6 and part==1:return app.local("我把今天这一段也记下来了。","I saved today’s bit too.")
		if part<2:return Data.PEOPLE[id][2+part*2+app.lang]
		match part:
			2:return app.local("做一期双人专栏","Make a joint feature")
			3:return app.local("给它取个标题","Give it a title")
			4:return app.local("我们俩各写了一半，署名按名字首字母排。","We each wrote half. Both names on it, alphabetically.")
			_:return app.local("标题就用「%s的小发现」。我已经贴到页首了。","“A find by %s” is at the top of the page now.")%Book.person(msg[3])
	var parts=(Data.THREADS if msg[5]==0 else Data.TEAMS)[id][app.lang].split("|")
	var line=parts[part]
	if part==0 and msg[5]==0:
		if id==23 and day.event>=0:line=app.db.events[day.event][3+app.lang]+"  ·  "+line
		elif id<8:line=Book.word(app.School.COURSES[id])+"  ·  "+line
		elif id==24:line=app.local("考试日  ·  ","Exam day  ·  ")+line
	return line

func _self_line(msg:Array,part:int) -> String:
	var topic=msg[6]
	if topic<8:
		var course=Book.word(app.School.COURSES[topic])
		if part==0:return app.local("今天的%s笔记整理好了。我留了一栏给不同的解法。","My %s notes are ready. I left a column for other approaches.")%course
		return app.local("可以加一张小插图吗？","Room for a sketch?") if part==1 else app.local("我补了一张图，刚好填满那栏。","Added the sketch. It fits perfectly.")
	if topic<13:
		var team=Book.word(app.db.clubs[topic-8])
		if part==0:return app.local("想收集大家第一次练%s时学会的动作。","Collecting the first moves everyone learned in %s.")%team
		return app.local("我还记得第一次热身的顺序。","I remember my first warmup.") if part==1 else app.local("最实用的那个动作其实是放松肩膀。","The most useful move was relaxing my shoulders.")
	if topic<31:
		if part==0:return app.db.events[topic-13][3+app.lang]+app.local("  ·  今天的票根我收好了。","  ·  I’m keeping today’s ticket.")
		return app.local("票根上有没有日期？","Is the date printed on it?") if part==1 else app.local("把日期描深一点，下次翻到就能认出来。","Trace the date before it fades.")
	if topic<37:
		if part==0:return Book.word(app.db.skies[topic-31])+app.local("  ·  想给今天挑一首走路听的歌。","  ·  Looking for a walking song for today.")
		return app.local("路过钟楼时，试试跟着钟声数拍子。","Count along with the tower bell.") if part==1 else app.local("我试了试，四拍正好跨过一块地砖。","I tried it. Four beats to a paving stone.")
	if part==0:return app.local("好久没画过校门了，凭记忆画了一版。","Drew the school gate from memory after all this time.")
	return app.local("侧门的树也在吗？","Did you get the tree?") if part==1 else app.local("我在空白处添了校车站。","I added the bus stop in the margin.")

# 次条回复不会出现在课中或深夜。未打开手机的日子也照常流逝。
func _due(msg:Array,later=false) -> int:
	var day=msg[0]
	var minute=msg[8]+18+(msg[3]*3+msg[4])%28
	if later or minute>1305:
		day+=1
		minute=(668 if later else 425)+msg[4]%17
	if Book.calendar(day).school:
		var period=app.School.period_at(minute)
		if period>=0:minute=School.ENDS[period]+2
	return day*1440+minute

func _now() -> int:
	return int(hero.day)*1440+int(hero.time)

func _stamp(t:int) -> String:
	var day=floori(t/1440.0)
	if day==hero.day:return Book.clock(t%1440)
	var d=Book.calendar(day)
	return "%d/%02d/%02d  "%[d.year,d.month,d.num]+Book.clock(t%1440)

func _today_count() -> int:
	var count=0
	for msg in net.state.posts:
		if msg[0]==hero.day and msg[5]!=3:count+=1
	return count

func _tabs(stack,channel:int):
	var tabs=app.flow(stack)
	app.action(tabs,_name(0),net.open,channel==0)
	app.action(tabs,_name(1),timeline.bind(1),channel==1)
	app.action(tabs,app.local("社团群","Clubs"),clubs,channel>=2)
	app.action(tabs,app.local("传闻","Rumors"),net.ledger.rumors)
	app.action(tabs,app.local("任务","Tasks"),net.tasks)
	app.action(tabs,app.local("同学录","Directory"),net.directory)
	app.action(tabs,net.rep_name(),net.reputation_page)
	if channel==0:
		var links=app.flow(stack)
		if not _record(hero.day,70):app.action(links,app.local("发动态","Post"),compose)
		app.action(links,app.local("回复与后续","Replies & updates"),archive)
		app.text(links,app.local("今日声望回复 %d / 3","Replies earning reputation today %d / 3")%mini(_today_count(),3),18,app.TEAL)

# 实时近况直接读共同经历，避免挤占普通动态的帖子编号、回复次数和声望。
func _shared_updates(stack):
	var stories=app.get("together")
	if not stories:return
	for i in SharedSocial.CAST.size():
		var line=SharedSocial.update(i)
		if not line:continue
		var author=SharedSocial.author(i)
		var row=net.row(net.card(stack,Color("e4f1e2")))
		net._picture(row,author,70)
		var body=app.column(row)
		body.add_theme_constant_override("separation",4)
		app.text(body,Book.person(author)+"   ·   "+Book.word(SharedSocial.TITLES[i]),18,app.TEAL,true)
		app.text(body,line,20,app.INK,true)
		var label=app.local("回顾","Revisit") if SharedSocial.state(i).outcome else app.local("看故事","Story")
		app.action(row,label,stories.open_story.bind(i)).size_flags_vertical=Control.SIZE_SHRINK_CENTER

func timeline(channel:int,page:int=0):
	var stack=net.panel(_name(channel)+"   /   "+Book.dateline(),app.phone if channel==0 else net.open if channel==1 else clubs)
	_tabs(stack,channel)
	if channel==0 and page==0:
		_shared_updates(stack)
		net.ledger.latest(stack)
	if channel>=2:
		var team=channel-2
		var slot=Book.today.grade*5+team
		var title=app.local("本队队员","Member") if hero.club==team else app.local("公开讨论 · 可旁听和回复","Open discussion · visitors welcome")
		title+=app.local("    本季 %d 场 · %d 胜","    This season · %d games, %d wins")%[hero.league[slot],hero.medals[slot]]
		if hero.matchDay[team]==hero.day:
			title+=app.local("    今日最近一场胜利","    Latest today · Win") if hero.results[team]==1 else app.local("    今日最近一场失利","    Latest today · Loss")
		app.text(stack,title,19,app.TEAL,true)
	var messages=available(channel)
	if not messages:app.text(stack,app.local("还没有新消息。","No updates yet."),21,app.TEAL)
	for msg in messages.slice(page*3,page*3+3):
		_preview(stack,msg,timeline.bind(channel,page))
	_pager(stack,messages.size(),page,func(p):timeline(channel,p),3)

func _pager(stack,total:int,page:int,callback:Callable,span:int):
	if total<=span:return
	var links=app.flow(stack)
	if page>0:app.action(links,app.local("较新","Newer"),_page.bind(callback,page-1))
	app.text(links,"%d / %d"%[page+1,ceili(float(total)/span)],19,app.TEAL)
	if (page+1)*span<total:app.action(links,app.local("更早","Older"),_page.bind(callback,page+1))

func _page(callback:Callable,page:int):
	callback.call(page)

func _preview(stack,msg:Array,back:Callable):
	var mine=msg[5]==3
	var tint=Color("d5eadd") if mine else Color("fff8df")
	var box=net.row(net.card(stack,tint))
	if not mine:net._picture(box,msg[3],79)
	var body=app.column(box)
	body.add_theme_constant_override("separation",4)
	var head=(hero.name if mine else Book.person(msg[3]))+"   ·   "+_stamp(msg[0]*1440+msg[2])
	if msg[7]>=0:
		if _due(msg)<=_now():head+=app.local("   ·   有后续","   ·   Follow-up")
		elif not mine:head+=app.local("   ·   已回复","   ·   Replied")
	app.text(body,head,18,app.TEAL,true)
	app.text(body,_line(msg,0),20,app.INK,true)
	var button=app.action(box,app.local("查看","Open") if msg[7]>=0 else app.local("接话","Reply"),discuss.bind(msg,back))
	button.size_flags_vertical=Control.SIZE_SHRINK_CENTER

func _bubble(stack,who:int,time:int,line:String,back:Callable):
	var mine=who<0
	var row=net.row(stack,10)
	if mine:
		var pad=Control.new()
		pad.custom_minimum_size.x=92
		row.add_child(pad)
	else:net._picture(row,who,65)
	var body=net.card(row,Color("cde9da") if mine else Color("fff9e4"))
	body.get_parent().size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var name=hero.name if mine else Book.person(who)
	app.text(body,name+"    "+_stamp(time),17,app.TEAL,true)
	app.text(body,line,20,app.INK,true)
	if not mine:app.action(row,app.local("名片","Profile"),net._profile.bind(who,back)).size_flags_vertical=Control.SIZE_SHRINK_CENTER

func discuss(msg:Array,back:Callable):
	var channel=_channel(msg[1])
	var stack=net.panel(_name(channel)+"   ·   "+Book.clock(hero.time),back)
	var base=msg[0]*1440
	var again=discuss.bind(msg,back)
	if msg[5]==3:
		_bubble(stack,-1,base+msg[2],_line(msg,0),again)
		for i in 2:
			var due=_due(msg,i==1)
			if due<=_now():_bubble(stack,msg[3+i],due,_line(msg,i+1),again)
			else:
				app.text(stack,app.local("发出去了。回信会留在这里。","Posted. Replies will appear here."),19,app.TEAL,true)
				break
		return
	_bubble(stack,msg[3],base+msg[2],_line(msg,0),again)
	if _now()>=base+msg[2]+2:_bubble(stack,msg[4],base+msg[2]+2,_line(msg,1),again)
	if msg[7]>=0:
		_bubble(stack,-1,base+msg[8],_line(msg,msg[7]+2),again)
		if _due(msg)<=_now():
			_bubble(stack,msg[4] if msg[7]==0 else msg[3],_due(msg),_line(msg,msg[7]+4),again)
		else:app.text(stack,app.local("已发送。等大家有空时，再来「回复与后续」看看。","Sent. Check Replies & updates when people have a break."),19,app.TEAL,true)
		var receipt=app.local("两位同学的交情加深了","The two classmates worked together") if not msg[7] else app.local("你的建议被记下了","Your suggestion was noted")
		app.text(stack,receipt,18,app.TEAL,true)
		return
	if msg[0]!=hero.day:return
	var quick=app.flow(stack)
	for choice in 2:
		var button=app.action(quick,_line(msg,choice+2),_reply.bind(msg,choice,back),choice==0)
		button.disabled=not net.can_spend(3)
	var line=app.local("回复用时 3 分钟。左边促成合作，右边分享点子。","Reply · 3 min. Left builds a partnership. Right shares an idea.")
	if not net.can_spend(3):line=app.local("现在无法回复。","Replies are closed for now.")
	elif _today_count()>=3:line+=app.local(" 今日声望已满。"," Daily reply points earned.")
	app.text(stack,line,19,app.TEAL,true)

func _append(msg:Array):
	net.state.posts.append(msg)
	if net.state.posts.size()>96:net.state.posts.pop_front()

func _reply(msg:Array,choice:int,back:Callable):
	if choice not in [0,1] or msg[0]!=hero.day or msg[7]>=0 or not net.can_spend(3) or _record(msg[0],msg[1]):return
	if msg not in available(_channel(msg[1])):return
	var paid=_today_count()<3
	var row=msg.duplicate()
	row[7]=choice
	row[8]=int(hero.time)+3
	_append(row)
	var author=msg[3]
	var buddy=msg[4]
	if choice==0:
		net.connect_pair(author,buddy)
		if paid:
			net.state.help+=1
			hero.trust[buddy]+=1
	elif paid:
		net.state.craft+=1
		hero.respect[author]+=1
	if paid:
		var note="%d/%d   "%[Book.today.month,Book.today.num]+_name(_channel(msg[1]))+"   ·   "+_line(row,2+choice)
		Book.remember(author,note)
		if not choice:Book.remember(buddy,note)
	if net.save(3):discuss(row,back)

func clubs():
	var stack=net.panel(app.local("社团群  ·  公开交流","Club groups  ·  Open forums"),net.open)
	for sport in 5:
		var party=app.db.teams[sport].players
		var line=net.row(net.card(stack,Color("cde9da") if sport==hero.club else Color("fff8df")),10)
		for who in party:net._picture(line,who,61)
		var caption=Book.word(app.db.clubs[sport])
		if sport==hero.club:caption+="  ★"
		var button=app.action(line,caption,timeline.bind(2+sport),sport==hero.club)
		button.custom_minimum_size.x=172
		var posts=available(sport+2)
		if posts:
			var last=posts[0]
			var text=Book.clock(last[2])+"   "+Book.person(last[3])+"    "+_line(last,0)
			app.text(line,text,18,app.INK,true).vertical_alignment=VERTICAL_ALIGNMENT_CENTER

func archive(who:int=-1,page:int=0):
	var back=net.profile.bind(who) if who>=0 else net.open
	var stack=net.panel(app.local("回复与后续","Replies & updates"),back)
	var messages=[]
	for entry in net.state.posts:
		if who>=0:
			if entry[5]==3:
				if who==entry[3] and _due(entry)>_now() or who==entry[4] and _due(entry,true)>_now():continue
			if who!=entry[3] and who!=entry[4]:continue
		messages.append(entry)
	messages.reverse()
	if not messages:app.text(stack,app.local("还没有共同参与的讨论。","No discussions together yet."),21,app.TEAL,true)
	for msg in messages.slice(page*4,page*4+4):
		_preview(stack,msg,archive.bind(who,page))
	_pager(stack,messages.size(),page,func(p):archive(who,p),4)

func _subjects() -> Array:
	var choices=[31+int(Book.today.weather)]
	if Book.today.grade==4:choices.append(37)
	if Book.today.event>=0 and (hero.day*2 in hero.holidays or hero.day*2+1 in hero.holidays):choices.append(13+Book.today.event)
	if hero.club>=0:choices.append(8+int(hero.club))
	if Book.today.school and hero.has("school") and hero.school.date==hero.day:
		for p in School.STARTS.size():
			if hero.school.marked[p]>0:
				var subject=_course(app.School.group(-1),p)
				if subject not in choices:choices.append(subject)
	return choices

func compose():
	var stack=net.panel(app.local("发一条动态","Post an update"),net.open)
	app.text(stack,app.local("每天可发一条，写好用时 5 分钟。只在游戏中分享，点选即发布。","One in-game post per day. Tap to share. Writing takes 5 minutes."),20,app.TEAL,true)
	for topic in _subjects():
		var draft=[int(hero.day),70,0,0,1,3,topic,0,0]
		var row=net.row(net.card(stack))
		app.text(row,_self_line(draft,0),21,app.INK,true)
		app.action(row,app.local("发布","Share"),_publish.bind(draft),true).disabled=not net.can_spend(5) or not _record(hero.day,70).is_empty()

func _publish(draft:Array):
	if draft[0]!=hero.day or not net.can_spend(5) or _record(hero.day,70) or draft[6] not in _subjects():return
	var group=app.db.teams[draft[6]-8].players if draft[6] in range(8,13) else _members()
	var author=group[(int(hero.day)+draft[6])%group.size()]
	var msg=draft.duplicate()
	msg[3]=author
	msg[4]=_buddy(author,group,hero.day)
	msg[2]=int(hero.time)+5
	msg[8]=msg[2]
	_append(msg)
	if net.save(5):discuss(msg,net.open)
