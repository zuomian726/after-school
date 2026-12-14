extends RefCounted

const School=preload("res://game/school.gd")
const Transfer=preload("res://game/transfer.gd")
const Projects=preload("res://game/build_projects.gd")
const LIMIT=8
enum {BALL, CABIN, STAGE, INVITE, TUTOR, MATCH, SCHOOL, BUILD, MOVE}
enum {PENDING, EXPLAIN, CHALLENGE, SILENT}
const LABELS=[["待回应","Open"],["已澄清","Explained"],["已对质","Challenged"],["暂时沉默","No reply"]]
const FLINCH=[
	["一看见你，手里的笔帽啪嗒掉了。","A pen cap clatters to the floor at the sight of you.",
	"你、你什么时候来的？我说的是……算了，我去捡一下。","H-how long have you been here? I was just… I should pick that up."],
	["把手机往袖口一藏，眼神左右乱飘。","A phone slips up a sleeve. Eyes dart from side to side.",
	"谁说的？呃，谁……我记不清了。你别去问啊。","Who told me? Uh, who… I forget. Don’t go asking around."],
	["咳了一声，突然拔高了嗓门。","A short cough, then a voice much too loud.",
	"我又没说我亲眼见过！你、你干吗这么看我？","I never said I saw it myself! Wh-why are you looking at me like that?"]]
var app

func setup(owner):
	app=owner

# A lead is [speaker, topic, day of the real event, detail]. No invented
# statement is written into the album, journal, friendships or chat memory.
static func fresh() -> Dictionary:
	return {"day":-1,"next":0,"auto":true,"lead":[],"log":[]}

static func _num(x,lo:int,hi:int) -> bool:
	return x is int and x>=lo and x<=hi

static func _valid_lead(a,day:int) -> bool:
	if not a is Array or a.size()!=4 or not _num(a[0],0,84) or not School.is_student(a[0]):return false
	if not _num(a[1],BALL,MOVE) or not _num(a[2],-1,day):return false
	if a[1]==SCHOOL:return a[2]==-1 and _num(a[3],0,0)
	if a[1]==MATCH:return a[2]==-1 and _num(a[3],1,1000000)
	return a[2]>=0 and _num(a[3],0,[3,3,3,24,0,0,0,7,0][a[1]])

static func valid(state) -> bool:
	if not state is Dictionary or not _num(state.get("day"),-1,1000000):return false
	if not _num(state.get("next"),0,state.day+6) or not state.get("auto") is bool:return false
	if not state.get("log") is Array or state.log.size()>LIMIT or not state.get("lead") is Array:return false
	if state.lead and (state.next>state.day or not _valid_lead(state.lead,state.day)):return false
	var last=-1
	for r in state.log:
		if not r is Dictionary or not _num(r.get("day"),last+1,state.day):return false
		if not _valid_lead(r.get("lead"),r.day) or not _num(r.get("ear"),0,84):return false
		if r.ear==r.lead[0] or not School.is_student(r.ear):return false
		if not _num(r.get("loss"),0,6) or not _num(r.get("choice"),PENDING,SILENT):return false
		if not _num(r.get("answered"),-1,state.day) or not r.get("checked") is bool or not r.get("caught") is bool:return false
		if (r.answered<0)!=(r.choice==PENDING) or (r.answered>=0 and r.answered<r.day):return false
		if not r.get("follow") is bool or (r.follow and (r.choice==PENDING or r.answered>=state.day)):return false
		last=r.day
	return last<0 or (state.next>last and (not state.lead or last<state.day))

static func _eligible(i:int) -> bool:
	var h=Book.hero
	if not School.is_student(i) or Book.Feelings.value(i)>=0 or h.partner==i:return false
	if i<25:
		var bond=h.circle.people.get(str(i),{})
		if h.platonic[i] or h.chapter[i]>=2 or h.hearts[i]>=3 or bond.get("friends",0)>0:return false
		if Transfer.Disposition.kind(i)==Transfer.Disposition.RESPECT:return false
	elif h.familiarity[i-25]>=3 or h.favors[i-25]==2:return false
	return Transfer.stage(i)!=Transfer.FRIEND and not Transfer.kept(i)

static func _facts() -> Array:
	var h=Book.hero
	var facts=[]
	for e in h.together.album:
		# Only a played challenge or a completed build. Outcome 4 can be
		# recorded while the player is absent and is never evidence of play.
		if e[1]==2:facts.append([e[2],e[0],e[3]])
		elif e[1]==1:facts.append([BUILD,e[0],e[2]])
	for i in 25:
		var day=h.field.done[i]
		if day>=0 and day<=h.day:facts.append([INVITE,day,i])
	if _num(h.agenda.tutored,0,h.day):facts.append([TUTOR,h.agenda.tutored,0])
	if h.wins>0:facts.append([MATCH,-1,h.wins])
	if facts.is_empty():
		if h.get("transfer_day",-1)>=0:facts.append([MOVE,h.transfer_day,0])
		elif 17 in h.visited:facts.append([SCHOOL,-1,0])
	return facts

static func sync():
	var h=Book.hero
	if not h.has("rumors"):h.rumors=fresh()
	var s=h.rumors
	if s.day==h.day:return
	s.day=h.day
	s.lead=[]
	for r in s.log:
		if r.choice==PENDING or r.follow or r.answered>=s.day:continue
		r.follow=true
		if r.choice==CHALLENGE and r.loss>0:
			Book.Feelings.change(r.ear,-1,r.loss,Book.Feelings.REPAIR)
	if s.next>s.day:return
	var facts=_facts()
	if facts.is_empty():return
	var previous=s.log.back().lead if s.log else []
	var best=-1
	for i in 85:
		if not _eligible(i):continue
		var score=(1000 if Book.Feelings.value(i)<=-5 else 0)+(120 if i<25 else 0)+(i*37+h.day*23)%83
		if previous and previous[0]==i:score-=100
		if score>best:
			best=score
			s.lead=[i]
	if not s.lead:return
	# Prefer recent events, cycling away from the last subject where possible.
	if previous and facts.size()>1:facts.erase(previous.slice(1))
	facts.sort_custom(func(a,b):return a[1]>b[1])
	s.lead.append_array(facts.front())

func _listener(who:int,nearby:bool) -> int:
	var w=app.world
	var best=-INF
	var ear=-1
	for i in 85:
		if i==who or not School.is_student(i) or Book.Feelings.value(i)<=-5:continue
		var score=Book.Feelings.value(who,i)*10+(30 if Transfer.seen(i) else 0)+(15 if i<25 else 0)
		if nearby and i in w.neighbors and w.life.actors.has(i):
			var distance=w.person_pos(who).distance_to(w.person_pos(i))
			if distance<232 and w.schedule.current[i].task not in [2,12]:score+=500-distance
		if score>best:
			ear=i
			best=score
	return ear

func _hear(caught:bool) -> Dictionary:
	var s=Book.hero.rumors
	if s.day!=Book.hero.day or not s.lead or not _eligible(s.lead[0]):return {}
	var who=s.lead[0]
	var ear=_listener(who,caught)
	if ear<0:return {}
	var before=Book.Feelings.points(ear,-1)
	var impact=2 if Book.Feelings.value(ear)>=2 else 6
	Book.Feelings.change(ear,-1,-impact,Book.Feelings.ARGUE)
	var r={"day":s.day,"lead":s.lead,"ear":ear,"loss":before-Book.Feelings.points(ear,-1),
		"caught":caught,"checked":false,"choice":PENDING,"answered":-1,"follow":false}
	s.log.append(r)
	if s.log.size()>LIMIT:s.log.pop_front()
	s.lead=[]
	s.next=s.day+(2 if Book.Feelings.value(who)<=-5 else 3)
	return r

# Opening a passing hint must never change the listener's opinion.
func invite():
	if not tick(true):return
	var box=app.panel(Book.pick("有人提到了你","You hear your name"),app.hud,710,250,true)
	app.text(box,Book.pick("要凑近听听吗？有人可能会误会你。","Listen in? A classmate might get the wrong idea about you."),22,app.INK,true)
	var row=app.flow(box)
	app.action(row,Book.pick("凑近听听","Listen in"),_listen.bind(box,Book.hero,Book.hero.rumors.lead.duplicate()),true)
	app.action(row,Book.pick("略过","Pass"),app.hud)

func _listen(box,state:Dictionary,lead:Array):
	if not is_instance_valid(box) or not box.is_inside_tree() or not is_same(Book.hero,state):return
	app.hud()
	if state.rumors.lead==lead:tick()

func tick(preview_only:bool=false) -> bool:
	if app.screen!="world" or not app.world.active:return false
	sync()
	var h=Book.hero
	var s=h.rumors
	if not s.auto or not s.lead or h.classroom>=0 or h.school.pending>=0:return false
	var w=app.world
	if w.busy or w.avenue.crossing or w.life.caller>=0 or w.commute.speaker>=0 or w.commute.guided:return false
	if app.has_node("DoorTransition") or app.street_life.intent>=0 or h.time>=1435:return false
	if h.day==0 and h.has("transfer_day") and not h.welcome:return false
	if Book.today.school:
		if School.period_at(h.time)>=0:return false
		for bell in School.STARTS:
			if h.time<bell and h.time>=bell-3:return false
	var who=s.lead[0]
	if who not in w.neighbors or not w.life.actors.has(who):return false
	var a=w.life.actors[who]
	if a.talking>w.life.clock or a.following or Book.pos.distance_to(a.pos)>210:return false
	if Book.area==17 and not Book.inside and not w.paths.clear_segment(Book.pos,a.pos):return false
	var slot=w.schedule.current[who]
	if slot.area!=Book.area or slot.room!=(-1 if Book.inside else -2):return false
	if slot.task in [0,2,12] or slot.get("gathering",false) or slot.get("daily",false):return false
	if w.schedule.depart_in(who)<3 or Book.Bonds.waiting_for(who):return false
	if preview_only:return true
	var r=_hear(true)
	if not r:return false
	w.life.react(who,10)
	w.queue_redraw()
	Music.fx(1)
	_detail(r,app.hud,true)
	return true

func _date(day:int) -> String:
	var date=Book.calendar(day)
	return "%d/%d"%[date.month,date.num]

func _claim(a:Array) -> String:
	var name=Book.hero.name
	match a[1]:
		BALL:return Book.pick("%s把队友的名字从战术板上擦了，想独占最后一球！","%s erased the others’ names from the play board to hog the last shot!")%name
		CABIN:return Book.pick("%s把木屋钥匙藏起来了，说只有自己能进。","%s hid the cabin key and said nobody else could go in.")%name
		STAGE:return Book.pick("那晚麦克风没声？%s偷偷把线拔了，怕别人抢风头。","The mic went quiet? %s unplugged it so nobody else could shine.")%name
		INVITE:return Book.pick("%s约了%s，故意躲在一旁看人家白等。","%s made plans with %s, then hid nearby to watch them wait.")%[name,Book.person(a[3])]
		TUTOR:return Book.pick("%s去补课就是为了偷看下一次测验的答案。","%s went to tutoring to peek at the answers to the next quiz.")%name
		MATCH:return Book.pick("%s赢的那场，赛前偷偷改了记分牌。","That match %s won? The score was rigged before it even started.")%name
		SCHOOL:return Book.pick("%s在校门口把值日表撕了，说不想扫地。","%s tore up the duty list by the gate to get out of sweeping.")%name
		BUILD:return Book.pick("%s把「%s」的捐款拿去买零食了。","%s spent the donations for %s on snacks.")%[name,Book.word(Projects.TITLES[a[3]])]
		_:return Book.pick("%s转来是因为在原来的学校偷了全班的班费。","%s only transferred here after stealing the class fund at the old school.")%name

func _proof(a:Array) -> String:
	var stamp=_date(a[2])+"  ·  " if a[2]>=0 else ""
	match a[1]:
		BALL,CABIN,STAGE:
			return stamp+Book.pick("相册里有《%s》的合作记录，得分 %d/3。","Your album records a team effort on %s, score %d/3.")%[Book.word(Book.Together.TITLES[a[1]]),a[3]]
		INVITE:return stamp+Book.pick("邀约记录显示你和%s如约见了面。","Your record confirms that you met %s as planned.")%Book.person(a[3])
		TUTOR:return stamp+Book.pick("补课簿上记着你补完了缺的功课。","Your tutor logged the work you made up.")
		MATCH:return Book.pick("当时的比赛记录共计 %d 胜。","Your match record at the time showed %d wins.")%a[3]
		SCHOOL:return Book.pick("足迹只记录了你去过学校。","Your travel log records a visit to school.")
		BUILD:return stamp+Book.pick("相册记着你帮忙完成了「%s」。","Your album shows you helped finish %s.")%Book.word(Projects.TITLES[a[3]])
		_:return stamp+Book.pick("这是你搬来小镇的日子，转学记录里没有这件事。","This was your moving day. Your transfer record says nothing of the sort.")

func _reply(r) -> String:
	var who=Book.person(r.lead[0])
	var ear=Book.person(r.ear)
	if r.follow:
		match r.choice:
			EXPLAIN:return ear+Book.pick("发来消息　「我跟大家说清楚了。下次先问你。」"," wrote, “I set the record straight. Next time I’ll ask you first.”")
			CHALLENGE:return ear+Book.pick("发来消息　「%s承认是编的，刚才来找我改口了。」"," wrote, “%s admitted making it up and took it back.”")%who
			SILENT:return ear+Book.pick("发来消息　「我没往外传。你什么时候想说都行。」"," wrote, “I kept it to myself. You can talk to me whenever you’re ready.”")
	match r.choice:
		EXPLAIN:return ear+Book.pick("松了口气。「我差点就信了。谢谢你告诉我。」"," sounds relieved. “I almost believed it. Thanks for telling me.”")
		CHALLENGE:return who+Book.pick("顿了一下。「好……我会去跟%s说，我没亲眼见过。」"," hesitates. “Fine… I’ll tell %s I didn’t see it happen.”")%ear
		SILENT:return Book.pick("你先没回应。%s还在犹豫，之后可以私下说清楚。","You let it pass. %s still has doubts. You can explain privately later.")%ear
		_:return Book.pick("听者是%s。可以先查记录，再决定要不要回应。","%s heard the story. You can check your records before replying.")%ear

func _current(r) -> bool:
	for entry in Book.hero.rumors.log:
		if is_same(entry,r):return true
	return false

func _respond(r,choice:int,back:Callable):
	if not _current(r) or choice not in [EXPLAIN,CHALLENGE,SILENT]:return
	if r.choice!=PENDING and not (r.choice==SILENT and choice==EXPLAIN):return
	var s=Book.hero.rumors
	r.choice=choice
	r.answered=Book.hero.day
	r.follow=false
	if choice==EXPLAIN:
		var repair=r.loss if r.checked else ceili(r.loss*.5)
		if repair:Book.Feelings.change(r.ear,-1,repair,Book.Feelings.REPAIR)
	elif choice==CHALLENGE:
		Book.Feelings.change(r.lead[0],-1,-3,Book.Feelings.BOUNDARY)
		s.next=maxi(s.next,r.answered+5)
		s.lead=[]
	_detail(r,back)

func _check(r,back:Callable):
	if not _current(r):return
	r.checked=true
	_detail(r,back)

func _detail(r,back:Callable,live:bool=false):
	var who=r.lead[0]
	var name=Book.person(who)
	var title=Book.pick("你刚好听见了","Caught in the act") if live else Book.pick("关于我的传言","What they said")
	var stack=app.panel(title+"   ·   "+_date(r.day),back,1100,610,live)
	var row=app.town.row(stack,22)
	var face=app.Face.new()
	var beat=(who+r.day+r.lead[1])%3
	var mood=[10,6,5][beat] if r.caught else 7
	if r.choice==CHALLENGE:mood=10 if r.follow else 6
	face.name="RumorFace"
	face.configure(who,3 if live else mood)
	row.add_child(face)
	if live:
		face.create_tween().tween_property(face,"mood",mood,0.0).set_delay(.44)
	var body=app.column(row)
	app.text(body,name+Book.pick("说的谎话","’s false claim"),21,app.RED,true)
	app.text(body,"“"+_claim(r.lead)+"”",24,app.INK,true)
	if r.caught:
		var hearer=Book.person(r.ear)
		var close=live and r.ear in app.world.neighbors and app.world.person_pos(who).distance_to(app.world.person_pos(r.ear))<232
		if live:
			var channel=Book.pick("正低声对%s说话。","Whispering to %s.") if close else Book.pick("正在给%s发语音。","Recording a voice message for %s.")
			app.text(body,channel%hearer,18,app.TEAL,true)
		app.text(body,FLINCH[beat][Book.locale],19,app.TEAL,true)
		app.text(body,"“"+FLINCH[beat][Book.locale+2]+"”",21,app.INK,true)
	else:
		app.text(body,Book.person(r.ear)+Book.pick("转述了这句话。「这是真的吗？」"," passed this on. “Is that true?”"),20,app.TEAL,true)
	app.text(stack,_reply(r),21,app.INK,true)
	if r.choice==PENDING and r.loss>0:
		app.text(stack,Book.pick("%s对你的好感下降了 %.1f 颗心。","%s lost %.1f hearts of trust in you.")%[Book.person(r.ear),r.loss*.1],18,app.RED,true)
	if r.checked:
		app.text(stack,Book.pick("真实记录　","Your record   ")+_proof(r.lead),20,app.TEAL,true)
	var actions=app.flow(stack)
	if not r.checked:app.action(actions,Book.pick("查原始记录","Check records"),_check.bind(r,back),true)
	if r.choice in [PENDING,SILENT]:
		var label=Book.pick("拿记录澄清","Show evidence") if r.checked else Book.pick("口头澄清","Explain")
		app.action(actions,label,_respond.bind(r,EXPLAIN,back),r.checked)
	if r.choice==PENDING:
		app.action(actions,Book.pick("要求对方更正","Demand a correction"),_respond.bind(r,CHALLENGE,back))
		app.action(actions,Book.pick("先不回应","Stay quiet"),_respond.bind(r,SILENT,back))
		app.text(stack,Book.pick("出示记录更有说服力。对质会让对方不快，但会让传言消停几天。返回可稍后用手机处理。","Evidence helps. A confrontation strains ties but quiets rumors for a few days. Go back to handle this later by phone."),17,app.TEAL,true)

func _toggle(back:Callable):
	var s=Book.hero.rumors
	s.auto=not s.auto
	open(back)

func _ask(back:Callable):
	var r=_hear(false)
	if r:_detail(r,open.bind(back))
	else:open(back)

func open(back:Callable):
	sync()
	var s=Book.hero.rumors
	var stack=app.panel(Book.pick("关于我的传言","Rumors about me"),back,1060,626)
	var row=app.flow(stack)
	var mode=Book.pick("偶遇提醒 · 开","Hints · On") if s.auto else Book.pick("偶遇提醒 · 关","Hints · Off")
	app.action(row,mode,_toggle.bind(back))
	if s.lead and _eligible(s.lead[0]):
		var who=s.lead[0]
		app.world.schedule.refresh()
		var slot=app.world.schedule.current[who]
		var place=Book.place(slot.area)+(" · "+Book.pick("室内","Indoors") if slot.room!=-2 else "")
		var hint=Book.pick("有人提到%s在议论你。现在的位置是%s。","Someone heard %s talking about you. Current location is %s.")%[Book.person(who),place]
		app.text(stack,hint,22,app.INK,true)
		app.text(stack,Book.pick("路过时点「听听」，也可以现在打听。听者可能误会你。","Tap Listen in passing, or ask now. The listener may get the wrong idea."),19,app.TEAL,true)
		app.action(stack,Book.pick("向同学打听","Ask around"),_ask.bind(back),true)
	else:app.text(stack,Book.pick("今天没有新线索。","No fresh leads today."),21,app.TEAL,true)
	if s.log:
		app.text(stack,Book.pick("最近听到的说法","Recent reports"),21,app.RED)
		for i in range(s.log.size()-1,-1,-1):
			var r=s.log[i]
			var label=_date(r.day)+"   "+Book.person(r.lead[0])+"   →   "+Book.person(r.ear)+"   ·   "+Book.word(LABELS[r.choice])
			if r.follow:label+=Book.pick("   ·   有回信","   ·   Reply")
			app.action(stack,label,_detail.bind(r,open.bind(back)),r.choice==PENDING)
