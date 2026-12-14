extends RefCounted

const Data=preload("res://game/network_data.gd")
const TYPES=[["传闻","Rumors"],["寻物","Trails"],["镇民","Locals"],["邀约","Invites"],["联赛","League"],["朋友","Friends"]]
const STATUS=[["进行中","Active"],["可开始","Available"],["已完成","Completed"],["已结束","Closed"]]

var app
var net:
	get:return app.network
var hero:Dictionary:
	get:return Book.hero

# 追踪只保存类别和稳定编号。地点、状态及下一步直接读取各玩法的真实进度。
func item(kind:int,id:int) -> Dictionary:
	var t={"key":[kind,id],"label":"","hint":"","site":-1,"status":0,"amount":""}
	match kind:
		0:
			var stage=absi(net.state.leads[id])
			var lead=Data.LEADS[id]
			t.label=Book.word(lead[0])
			t.status=1 if stage==0 else 2 if stage==4 else 0
			t.amount=str(clampi(stage-1,0,2))+" / 2"
			if stage<3:
				t.site=lead[maxi(stage,1)]
				t.hint=app.local("前往现场查证","Check on site")
			elif stage==3:t.hint=app.local("证据齐了，发布核实结果","Ready to publish")
			else:t.hint=Book.word(lead[5])
		1:
			var step=hero.trails[id]
			var entry=app.TRAILS[id]
			t.label=Book.word(entry[0])
			var complete=step==3 and (id!=0 or app.Home.has("lily"))
			t.status=2 if complete else 1 if step==0 else 0
			t.amount=str(step)+" / 3"
			if complete:t.hint=Book.word(entry[4])
			else:
				t.site=entry[step+1][0] if step<3 else 22
				var prop=entry[step+1][1] if step<3 else 1
				t.hint=Book.word(app.world.PROPS[app.world.ROOMS[t.site]][prop])
		2:
			var step=hero.favors[id]
			t.label=Book.person(25+id)
			t.status=2 if step==2 else 0 if step==1 else 3
			if step==1:t.site=app.People.Resident.place(id+25)
			if step>0:t.hint=app.People.Resident.line(id+25,step-1)
		3:
			var done=hero.field.done[id]
			var accepted=id in hero.field.invites
			t.label=Book.person(id)+"  ·  "+Book.word(app.CARDS[app.INVITES[id][1]])
			t.status=0 if accepted else 2 if done>=0 else 3
			if t.status==0:
				t.site=app.INVITES[id][0]
				t.hint=app.local("上课日 15:00 后，休息日全天，最晚 21:30。","From 15:00 on school days, all day otherwise. Arrive by 21:30.")
			elif done>=0:
				var date=Book.calendar(done)
				t.hint=app.local("上次完成于 ","Last completed ")+str(date.year)+"/"+str(date.month)+"/"+str(date.num)
		4:
			var grade=floori(id/5.0)
			var team=id%5
			t.label=Book.word(app.db.grades[grade])+"  ·  "+Book.word(app.db.clubs[team])
			t.amount=str(hero.league[id])+" / 3"
			t.status=2 if hero.league[id]>=3 else 3 if grade!=Book.today.grade else 0 if hero.club==team else 1
			if t.status<=1:t.site=app.db.venues[team]
			t.hint=app.local("本季 %d 胜","Season wins %d")%hero.medals[id]
			if t.status==1:t.hint+=app.local("  ·  需正式入社","  ·  Join the team first")
		5:
			var chapter=hero.chapter[id]
			t.label=Book.person(id)
			t.amount=str(chapter)+" / 6"
			t.status=2 if chapter==6 else 0 if chapter>0 else 3
			if chapter==6:t.hint=app.local("六章已全部完成","All six chapters complete")
			elif hero.storyDay[id]==hero.day:t.hint=app.local("明天再聊","Talk again tomorrow")
			elif chapter==5 and Book.today.grade<4:t.hint=app.local("毕业后再见","Meet again after graduation")
			elif chapter==1 and id not in hero.clues:
				t.site=app.db.stories[id][0]
				t.hint=app.local("寻找已知线索","Look for the clue")
			elif chapter==2 or chapter==5 and hero.promise[id]==2:
				t.site=app.db.stories[id][0]
				t.hint=app.local("去约好的地点","Visit the meeting place")
			else:t.hint=app.local("在人物对话中继续个人故事","Continue via the personal story in chat")
	return t

func _unlocked(id:int) -> bool:
	return id<2 or id<mini(Data.LEADS.size(),2+floori(hero.day/3.0)) or net.state.leads[id]!=0

func _all() -> Array:
	var entries=[]
	for i in Data.LEADS.size():
		if _unlocked(i):entries.append(item(0,i))
	for i in 5:entries.append(item(1,i))
	for i in 60:
		if hero.favors[i]>0:entries.append(item(2,i))
	for i in 25:
		if i in hero.field.invites or hero.field.done[i]>=0:entries.append(item(3,i))
		if hero.league[i]>0 or i==Book.today.grade*5+hero.club and hero.club>=0:entries.append(item(4,i))
		if hero.chapter[i]>0:entries.append(item(5,i))
	var pin=net.state.pin
	if pin:
		for i in entries.size():
			if entries[i].key==pin:
				entries.push_front(entries.pop_at(i))
				return entries
		entries.push_front(item(pin[0],pin[1]))
	return entries

func _pin(key:Array,back:Callable):
	var old=net.state.pin
	var t=item(key[0],key[1])
	if old!=key and t.status>1:return
	net.state.pin=[] if old==key else key.duplicate()
	if net.save():back.call()

func _pin_button(row,t:Dictionary,back:Callable):
	var selected=net.state.pin==t.key
	if selected or t.status<=1:
		var label=app.local("取消追踪","Unpin") if selected else app.local("追踪","Track") if not net.state.pin else app.local("改追这项","Track this")
		app.action(row,label,_pin.bind(t.key,back),selected)

func _go(t:Dictionary,row,back:Callable):
	var kind=t.key[0]
	var id=t.key[1]
	if t.site>=0 and Book.area!=t.site:app.action(row,"→ "+Book.place(t.site),app.change_area.bind(t.site))
	match kind:
		0:app.action(row,app.local("查看线索","Evidence"),investigate.bind(id,back),t.status==0 and (t.site==Book.area or t.site==-1))
		1:app.action(row,app.local("寻物笔记","Trail notes"),app.trail_notes)
		2:app.action(row,app.local("镇上的小事","Local stories"),app.town_requests)
		3:app.action(row,app.local("放学邀约","Invitations"),app.after_school)
		4:
			if Book.area==t.site:app.action(row,app.local("球队活动","Team"),app.activities)
			elif t.status>1:app.action(row,app.local("纪念册","Yearbook"),app.yearbook)
		5:app.action(row,app.local("同学名片","Profile"),net._profile.bind(id,back))

func _task_card(stack,t,back):
	var box=net.card(stack,Color("ffe1aa") if net.state.pin==t.key else Color("fff9e4"))
	var label=Book.word(TYPES[t.key[0]])+"   ·   "+t.label+"    "+t.amount
	app.text(box,label,21,app.RED,true)
	if t.hint:
		var where=Book.place(t.site)+"   /   " if t.site>=0 else ""
		app.text(box,where+t.hint,19,app.INK,true)
	var row=app.flow(box)
	_pin_button(row,t,back)
	_go(t,row,back)

func agenda(stack):
	var pin=net.state.pin
	if not pin:return
	var t=item(pin[0],pin[1])
	var row=app.flow(stack)
	var label=Book.word(STATUS[t.status])+"  ·  "+t.label+"   "+t.amount
	if t.site>=0:label+="   ·   "+Book.place(t.site)
	app.action(row,label,tracked,true)

func tracked():
	var pin=net.state.pin
	if not pin:
		app.agenda()
		return
	var t=item(pin[0],pin[1])
	var stack=net.panel(app.local("追踪中","Tracking")+"   /   "+Book.word(STATUS[t.status]),app.agenda)
	_task_card(stack,t,app.agenda)
	app.action(app.flow(stack),app.local("任务清单","All tasks"),net.tasks)

func show_list(status:int=-1,page:int=0):
	var groups=[[],[],[],[]]
	for t in _all():groups[t.status].append(t)
	if status<0:
		var pin=net.state.pin
		status=item(pin[0],pin[1]).status if pin else 0 if groups[0] else 1
	var stack=net.panel(app.local("任务清单","Tasks"),net.open)
	var tabs=app.flow(stack)
	for s in 4:
		app.action(tabs,Book.word(STATUS[s])+"  "+str(groups[s].size()),show_list.bind(s),s==status)
	app.action(tabs,app.local("校园传闻","Rumors"),rumors)
	var entries=groups[status]
	if entries.is_empty():
		app.text(stack,app.local("这一栏暂时没有记录。可追踪传闻和寻物，或保存放学邀约。","Nothing here yet. Track a rumor or trail, or keep an invitation."),20,app.TEAL,true)
		return
	page=mini(page,floori((entries.size()-1)/3.0))
	for t in entries.slice(page*3,page*3+3):
		_task_card(stack,t,show_list.bind(status,page))
	net.stream._pager(stack,entries.size(),page,func(p):show_list(status,p),3)

# 正数按原流程核实，负数记录未经核实便转发过。纠正后仍保留这段经历。
func latest(stack):
	var news=net.state.news
	if news and hero.day-news[-1][0]<=1:
		_article(stack,news[-1],net.open)

func _article(stack,record:Array,back:Callable):
	var id=record[2]
	var lead=Data.LEADS[id]
	var forwarded=record[3]==0
	var revised=forwarded and net.state.leads[id]==-4
	var label=app.local("未经核实","Unverified") if forwarded else app.local("核实报道","Verified") if record[3]==1 else app.local("公开更正","Correction")
	if revised:label=app.local("旧转发 · 已更正","Old share · corrected")
	var row=net.row(net.card(stack,Color("ffdfc3") if forwarded else Color("cde9da")))
	var body=app.column(row)
	body.add_theme_constant_override("separation",3)
	var stamp=net.stream._stamp(record[0]*1440+record[1])
	app.text(body,hero.name+"   ·   "+stamp+"    /    "+label,18,app.RED,true)
	app.text(body,Book.word(lead[0] if forwarded and not revised else lead[5]),20,app.INK,true)
	app.action(row,app.local("来源","Sources"),investigate.bind(id,back))

func _news(page:int=0):
	var stack=net.panel(app.local("校报动态","Press updates"),rumors)
	var entries=net.state.news.duplicate()
	entries.reverse()
	for news in entries.slice(page*4,page*4+4):_article(stack,news,_news.bind(page))
	net.stream._pager(stack,entries.size(),page,_news,4)

func rumors():
	var stack=net.panel(app.local("校园传闻  /  校报记者站","Rumors  /  Student press"),net.open)
	var stats=app.flow(stack)
	app.action(stats,app.local("任务清单","Tasks"),net.tasks)
	app.action(stats,net.rep_name(),net.reputation_page)
	if net.state.news:app.action(stats,app.local("校报动态","Press updates"),_news)
	app.text(stack,app.local("传闻未经核实。每隔三天增加一条，旧线索可以继续查。","These tips need checking. One new lead every three days while supplies last. Older leads stay open."),19,app.TEAL,true)
	for i in range(Data.LEADS.size()-1,-1,-1):
		if not _unlocked(i):continue
		var t=item(0,i)
		var flag=net.state.leads[i]
		var stamp=Book.word(STATUS[t.status])
		if flag<0:stamp=app.local("已更正","Corrected") if flag==-4 else app.local("待更正","Correction due")
		if flag==4:stamp=app.local("已核实","Verified")
		var caption=stamp+"   ·   "+t.label+"    "+t.amount
		app.action(stack,caption,investigate.bind(i,rumors),net.state.pin==t.key)

func _minutes() -> int:
	return 5 if net.reputation()>=14 else 10

func investigate(id:int,back:Callable):
	if not _unlocked(id):return
	var t=item(0,id)
	var step=net.state.leads[id]
	var stage=absi(step)
	var lead=Data.LEADS[id]
	var stack=net.panel(t.label,back)
	var head=app.flow(stack)
	_pin_button(head,t,investigate.bind(id,back))
	app.action(head,app.local("全部任务","All tasks"),net.tasks)
	app.text(head,app.local("证据  ","Evidence  ")+t.amount,20,app.TEAL)
	if step<0 and stage<4:
		app.text(stack,app.local("你已经转发。可信度 −2，查完后可以更正。","You forwarded this. Credibility −2 until you publish a correction."),20,app.RED,true)
	for k in 2:
		if k+1>maxi(stage,1):break
		var box=net.card(stack)
		var place=Book.place(lead[k+1])
		app.text(box,("%d   ·   "%[k+1])+place,21,app.RED)
		if stage>k+1:
			app.text(box,Book.word(lead[3+k]),20,app.INK,true)
		else:
			var local_ops=app.flow(box)
			if stage==0:
				app.action(local_ops,app.local("接下调查","Take this lead"),_act.bind(id,step,0,back),true)
			elif Book.area==lead[k+1]:
				var cost=_minutes()
				app.action(local_ops,app.local("现场查证  ·  %d 分钟","Inspect  ·  %d min")%cost,_act.bind(id,step,1,back),true).disabled=not net.can_spend(cost)
			else:app.action(local_ops,"→ "+place,app.change_area.bind(lead[k+1]),true)
			if not Book.opened(lead[k+1]):
				var gate=Book.milestones[Book.tier(lead[k+1])]
				app.text(box,app.local("第 %d 天起，走访 %d 处后开放。","Opens from day %d after visiting %d locations.")%gate,18,app.TEAL,true)
	if stage<3 and step>=0:
		app.text(stack,app.local("直接转发会让错误的说法流传，可信度 −2。","Sharing before checking spreads a false claim and costs 2 credibility."),19,app.RED,true)
		app.action(app.flow(stack),app.local("仍要转发  ·  2 分钟","Forward anyway  ·  2 min"),_act.bind(id,step,2,back)).disabled=not net.can_spend(2)
	if stage>=3:
		var title=app.local("核实结果","Findings") if stage==3 else app.local("已公开更正","Correction posted") if step<0 else app.local("已发布","Published")
		app.text(stack,title+"   /   "+Book.word(lead[5]),22,app.TEAL,true)
		if stage==3:
			var caption=app.local("公开更正","Post correction") if step<0 else app.local("发布核实结果","Publish findings")
			app.action(app.flow(stack),caption+app.local("  ·  5 分钟","  ·  5 min"),_act.bind(id,step,3,back),true).disabled=not net.can_spend(5)
		else:app.text(stack,Book.person(23)+app.local("  ·  已经把两个来源都列在校报上了。","  ·  Both sources are in the paper now."),20,app.INK,true)
	if Book.today.school and hero.time<900 and stage<4:
		app.text(stack,app.local("往返和调查会占用时间，请留意课表。","Travel and reporting take time. Check your timetable."),18,app.RED,true)

func _act(id:int,expected:int,action:int,back:Callable):
	if net.state.leads[id]!=expected or not _unlocked(id):return
	var stage=absi(expected)
	var direction=-1 if expected<0 else 1
	var minutes=0
	var next=expected
	match action:
		0:
			if stage!=0:return
			next=1
		1:
			if stage not in [1,2] or Book.area!=Data.LEADS[id][stage] or not Book.opened(Book.area):return
			minutes=_minutes()
			next=direction*(stage+1)
		2:
			if expected<0 or stage>=3:return
			next=-maxi(1,stage)
			minutes=2
		3:
			if stage!=3:return
			next=direction*4
			minutes=5
		_:return
	if not net.can_spend(minutes):return
	net.state.leads[id]=next
	if action in [2,3]:
		var kind=0 if action==2 else 2 if next<0 else 1
		net.state.news.append([int(hero.day),int(hero.time)+minutes,id,kind])
	if not net.state.pin and stage==0:net.state.pin=[0,id]
	if action==3:
		hero.respect[23]+=1
		Book.remember(23,app.local("校报核实  ·  ","Fact check  ·  ")+Book.word(Data.LEADS[id][5]))
	if net.save(minutes):investigate(id,back)
