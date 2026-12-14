extends RefCounted

const Data=preload("res://game/network_data.gd")
const Stream=preload("res://game/network_stream.gd")
const Ledger=preload("res://game/network_tasks.gd")
const MILESTONES=[5,14,30,55]
const RANKS=[["新面孔","New face"],["熟面孔","Familiar face"],["好帮手","Helping hand"],["可靠的伙伴","Trusted peer"],["枫木联络员","Maplewood liaison"]]

var app
var stream=Stream.new()
var ledger=Ledger.new()
var hero:Dictionary:
	get:return Book.hero
var state:Dictionary:
	get:
		if not hero.has("network"):hero.network=fresh()
		return hero.network

func setup(owner):
	app=owner
	stream.app=owner
	ledger.app=owner

# 只存数字、短数组和无向边。没有对 App 或人物资料的引用。
static func fresh() -> Dictionary:
	return {"posts":[],"news":[],"links":{},"help":0,"craft":0,"leads":[0,0,0,0,0,0,0,0,0,0,0,0],"pin":[],"claimed":0}

static func bounded(x,low:int,high:int) -> bool:
	return x is int and x>=low and x<=high

static func valid(value) -> bool:
	if not value is Dictionary or value.size()!=8:return false
	for key in ["help","craft"]:
		if not bounded(value.get(key),0,1000000):return false
	if not bounded(value.get("claimed"),0,MILESTONES.size()):return false
	if not value.get("leads") is Array or value.leads.size()!=Data.LEADS.size():return false
	for stage in value.leads:
		if not bounded(stage,-4,4):return false
	if not value.get("news") is Array or value.news.size()>Data.LEADS.size()*2:return false
	var coverage={}
	for item in value.news:
		if not item is Array or item.size()!=4:return false
		if not bounded(item[0],0,100000) or not bounded(item[1],0,1439):return false
		if not bounded(item[2],0,Data.LEADS.size()-1) or not bounded(item[3],0,2):return false
		var prior=coverage.get(item[2],-1)
		if prior!=(0 if item[3]==2 else -1):return false
		coverage[item[2]]=item[3]
	for i in value.leads.size():
		var stage=value.leads[i]
		var expected=2 if stage==-4 else 1 if stage==4 else 0 if stage<0 else -1
		if coverage.get(i,-1)!=expected:return false
	var pin=value.get("pin")
	if not pin is Array or pin.size() not in [0,2]:return false
	if pin and (not bounded(pin[0],0,5) or not bounded(pin[1],0,[11,4,59,24,24,24][pin[0]])):return false
	if not value.get("links") is Dictionary or value.links.size()>300:return false
	for key in value.links:
		if not key is String or not key.is_valid_int() or str(int(key))!=key:return false
		var id=int(key)
		if id<0 or id>=625 or floori(id/25.0)>=id%25 or not bounded(value.links[key],1,3000030):return false
	if not value.get("posts") is Array or value.posts.size()>96:return false
	var seen={}
	for row in value.posts:
		if not row is Array or row.size()!=9:return false
		for i in 9:
			if not bounded(row[i],0,[100000,70,1439,24,24,3,38,1,1439][i]):return false
		if row[3]==row[4] or row[2]>row[8]:return false
		if row[6]>=[Data.THREADS.size(),Data.TEAMS.size(),Data.PEOPLE.size(),38][row[5]]:return false
		if (row[1]==70)!=(row[5]==3):return false
		var id=row[0]*100+row[1]
		if seen.has(id):return false
		seen[id]=true
	return true

func open():
	stream.timeline(0)

func tasks():
	ledger.show_list()

func agenda(stack):
	ledger.agenda(stack)

func card(parent,tint=Color("fff9e4")):
	var box=PanelContainer.new()
	box.add_theme_stylebox_override("panel",app.skin(tint,Color("97644a")))
	parent.add_child(box)
	var inside=app.column(box)
	inside.add_theme_constant_override("separation",6)
	return inside

func row(parent,gap:int=15):
	var line=HBoxContainer.new()
	line.add_theme_constant_override("separation",gap)
	parent.add_child(line)
	return line

func panel(title:String,back:Callable):
	var stack=app.panel(title,back,1110,660)
	stack.add_theme_constant_override("separation",10)
	return stack

func save(minutes:int=0) -> bool:
	if minutes>0:
		Book.advance(minutes)
		app.School.process_time()
	if not Book.save():
		app.info(app.local("存档未写入","Save failed"),app.local("本次操作仍保留在游戏中，请尝试手动存档。","Your changes are in memory. Try a manual save."),app.hud)
		return false
	if minutes>0 and (hero.school.pending>=0 or hero.time>=1439):
		app.hud()
		return false
	return true

func can_spend(minutes:int) -> bool:
	return hero.time+minutes<=1439 and hero.get("school",{}).get("pending",-1)<0

func _edge(a:int,b:int) -> String:
	return str(mini(a,b)*25+maxi(a,b))

func sport(who:int) -> int:
	for i in 5:
		if who in app.db.teams[i].players:return i
	return -1

# 自发合作在放学后更新。跳过日期也能还原同样的关系，不必为每个过去的游戏日写存档。
func last_collab(pair:int) -> int:
	var completed=int(hero.day)-int(hero.time<965)
	if completed<pair:return -1
	return completed-(completed-pair)%Data.DUOS.size()

func tie(a:int,b:int,at_dawn:bool=false) -> int:
	if a==b:return 0
	var points=int(state.links.get(_edge(a,b),0))
	# 选定当天发帖的搭档时还原晨间交情，避免新回复反过来更换已有发言人。
	if at_dawn and points:
		for post in state.posts:
			if post[0]==hero.day and post[7]==0 and post[5]!=3 and _edge(post[3],post[4])==_edge(a,b):
				points=maxi(0,points-1)
	points=mini(12,points)
	if app.School.group(a)==app.School.group(b):points+=1
	var team=sport(a)
	if team>=0 and b in app.db.teams[team].players:points+=3
	for i in Data.DUOS.size():
		var duo=Data.DUOS[i]
		if (a==duo[0] and b==duo[1]) or (a==duo[1] and b==duo[0]):
			var last=last_collab(i)
			if at_dawn and last==hero.day:last-=Data.DUOS.size()
			points+=2
			if last>=0:points+=mini(6,1+floori(last/float(Data.DUOS.size())))
			break
	return points

func connect_pair(a:int,b:int):
	var key=_edge(a,b)
	state.links[key]=mini(3000030,state.links.get(key,0)+1)

func friends(who:int) -> Array:
	var list=[]
	for i in 25:
		var score=tie(who,i)
		if score>0:list.append([i,score])
	list.sort_custom(func(a,b):return a[1]>b[1] if a[1]!=b[1] else a[0]<b[0])
	return list

func _relation(score:int) -> String:
	return app.local("老搭档","Close partners") if score>=7 else app.local("常来往","Good friends") if score>=3 else app.local("认识","Acquaintances")

func _picture(parent,who:int,size:int):
	app.photo(parent,app.Face.portrait(who,1),Vector2(size,size)).mouse_filter=Control.MOUSE_FILTER_IGNORE

func profile(index:int):
	if index<0 or index>=25:return
	_profile(index,open)

func _profile(index:int,back:Callable):
	var title=Book.person(index)+"   ·   "+app.School.CLASSES[app.School.group(index)]+app.local(" 班"," class")
	if Book.today.grade==4:title+="   ·   "+app.local("校友","Alumni")
	var stack=panel(title,back)
	var head=row(card(stack,Color("ffe4aa")))
	_picture(head,index,124)
	var side=app.column(head)
	side.add_theme_constant_override("separation",5)
	app.text(side,Book.word(Data.PEOPLE[index]),23,app.INK,true)
	app.world.schedule.refresh()
	var visit=app.world.schedule.current[index]
	var now=Book.word(app.db.tasks[visit.task])
	if visit.task not in [0,8,13] and visit.area not in [22,23]:now+="   ·   "+Book.place(visit.area)
	if visit.task==2 and Book.today.school:
		var course=app.School.course_at(hero.day,app.School.group(index),hero.time)
		if course>=0:now+="   ·   "+Book.word(app.School.COURSES[course])
	app.text(side,Book.clock(hero.time)+"    "+now,19,app.TEAL,true)
	var note=app.local("还没正式认识","Not introduced yet")
	if hero.met[index]:
		note=app.local("和我  ·  好感 %d   信任 %d","With me  ·  Friendship %d   Trust %d")%[Book.Feelings.value(index),hero.trust[index]]
		var gift=app.db.stories[index][3]
		if hero.lastGift[index]==gift or hero.birthdayGift[index]==gift:
			note+="    ·    "+app.local("喜欢","Likes ")+Book.word(app.db.gifts[gift])
	app.text(side,note,19,app.RED,true)
	var line=app.flow(stack)
	app.hearts_view.link(line,index,profile.bind(index))
	app.action(line,app.local("同学关系","Connections"),_friends_page.bind(index),true)
	app.action(line,app.local("公开互动","Public activity"),stream.archive.bind(index))
	app.action(line,app.local("同学录","Directory"),directory.bind(app.School.group(index)))
	app.visits.offer(line,index)
	var sport_id=sport(index)
	if sport_id>=0:app.action(line,Book.word(app.db.clubs[sport_id]),stream.timeline.bind(2+sport_id))
	app.text(stack,app.local("公开置顶","Pinned post"),19,app.TEAL)
	var note_box=card(stack)
	app.text(note_box,Data.PEOPLE[index][2+app.lang],21,app.INK,true)
	var posts=stream.available(0)
	for post in posts:
		if post[3]==index:
			app.action(app.flow(note_box),app.local("今天的动态","Today’s post"),stream.discuss.bind(post,profile.bind(index)))
			break
	var contacts=app.flow(stack)
	var links=friends(index)
	for pair in links.slice(0,4):
		app.action(contacts,Book.person(pair[0])+" · "+_relation(pair[1]),_profile.bind(pair[0],profile.bind(index)))

func directory(group:int=-1):
	if group<0:group=app.School.group(-1)
	var stack=panel(app.local("同学录","Directory"),open)
	var tabs=app.flow(stack)
	for i in 5:app.action(tabs,app.School.CLASSES[i]+app.local(" 班"," class"),directory.bind(i),group==i)
	for i in 25:
		if app.School.group(i)!=group:continue
		var line=row(stack)
		_picture(line,i,69)
		app.action(line,Book.person(i),_profile.bind(i,directory.bind(group))).custom_minimum_size.x=163
		app.text(line,Book.word(Data.PEOPLE[i]),20,app.INK,true).vertical_alignment=VERTICAL_ALIGNMENT_CENTER

func _friends_page(who:int):
	var stack=panel(Book.person(who)+"   /   "+app.local("同学关系","Connections"),profile.bind(who))
	app.text(stack,app.local("同班、同队和一起做过的事影响他们的交情。每天 16:05 更新一条同学合作记录。","Classes, teams and shared projects shape these friendships. A pair shares an update at 16:05 each day."),19,app.TEAL,true)
	for i in Data.DUOS.size():
		var duo=Data.DUOS[i]
		if who!=duo[0] and who!=duo[1]:continue
		var last=last_collab(i)
		if last<0:continue
		var date=Book.calendar(last)
		var partner=duo[1] if duo[0]==who else duo[0]
		app.text(card(stack),"%d/%02d/%02d    "%[date.year,date.month,date.num]+Book.person(who)+" + "+Book.person(partner)+"    "+duo[2+app.lang],20,app.INK,true)
	for pair in friends(who):
		var line=app.flow(stack)
		app.action(line,Book.person(pair[0]),_profile.bind(pair[0],_friends_page.bind(who))).custom_minimum_size.x=170
		var together=state.links.get(_edge(who,pair[0]),0)
		var label=_relation(pair[1])+"    "+str(pair[1])
		if together:label+=app.local("   ·   群里合作 %d 次","   ·   %d group projects")%together
		app.text(line,label,20,app.TEAL)

func _credibility() -> int:
	var score=0
	for step in state.leads:
		if step==4:score+=3
		elif step==-4:score+=1
		elif step<0:score-=2
	return score

func _service() -> int:
	return mini(12,hero.favors.count(2)+int(hero.field.total)+int(hero.wins)+floori(hero.study/30.0))

func reputation() -> int:
	return state.help+state.craft+_credibility()+_service()

func rank_id() -> int:
	var level=0
	for milestone in MILESTONES:
		if reputation()>=milestone:level+=1
	return level

func rep_name() -> String:
	return Book.word(RANKS[rank_id()])+"  "+str(reputation())

func reputation_page():
	var stack=panel(app.local("校园声望","Campus reputation")+"   /   "+rep_name(),open)
	var summary=card(stack,Color("cfe7d9"))
	app.text(summary,app.local("互助 %d     点子 %d     可信度 %+d     校园参与 %d","Help %d     Ideas %d     Credibility %+d     Participation %d")%[state.help,state.craft,_credibility(),_service()],22,app.TEAL,true)
	app.text(summary,app.local("每天前 3 条有效回复会增加声望。课堂累计、比赛胜利、邀约和镇民委托合计最多贡献 12 点。","Your first three replies each day earn reputation. Classes, wins, meetups and favors contribute up to 12 points."),19,app.INK,true)
	app.text(summary,app.local("核实后发布 +3，未经核实转发 −2，公开更正后这条改为 +1。声望达到 14 后，查证每站只需 5 分钟。","Verified reports earn 3. Forwarding a rumor costs 2. A public correction replaces that penalty with 1 point. At 14, checks take only 5 minutes per stop."),19,app.INK,true)
	for i in MILESTONES.size():
		var row_box=app.flow(stack)
		var item=[0,2,1,3][i]
		var label="%d   ·   "%MILESTONES[i]+Book.word(RANKS[i+1])+"   /   "+Book.word(app.db.gifts[item])
		var button=app.action(row_box,app.local("已领取","Claimed") if i<state.claimed else app.local("领取","Claim"),_claim.bind(i),i==state.claimed and i<rank_id())
		button.disabled=i!=state.claimed or i>=rank_id()
		app.text(row_box,label,21,app.INK)
	var ops=app.flow(stack)
	app.action(ops,app.local("传闻核实","Check rumors"),ledger.rumors)
	app.action(ops,app.local("我的互动","My activity"),stream.archive)

func _claim(i:int):
	if state.claimed!=i or rank_id()<=i:return
	var gift=[0,2,1,3][i]
	if gift==0:hero.gifts+=1
	else:hero.presents[gift-1]+=1
	state.claimed+=1
	if save():reputation_page()
