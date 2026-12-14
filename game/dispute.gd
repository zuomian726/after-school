extends RefCounted

const School=preload("res://game/school.gd")
const Court=preload("res://game/dispute_court.gd")
const Field=preload("res://game/dispute_field.gd")
const Attitude=preload("res://game/disposition.gd")
var app
var field
var admitted:Dictionary
var stable=0
var state:Dictionary
var who=-1
var challenged=false
var page:Control
var court:Control
var ballots=[]

static func fresh() -> Dictionary:
	return {"hp":100,"last":-5,"last_pair":-5,"pending":{}}

static func _student(i:int) -> bool:
	return i>=0 and i<85 and School.is_student(i)

static func valid(v) -> bool:
	if not v is Dictionary or v.size()!=4 or not v.get("pending") is Dictionary:return false
	if not v.get("hp") is int or v.hp<0 or v.hp>100:return false
	for key in ["last","last_pair"]:
		if not v.get(key) is int or v[key]< -5 or v[key]>100000:return false
	var p=v.pending
	if p.is_empty():return true
	if p.size()!=6 or v.last<0 or not p.get("challenged") is bool:return false
	for key in ["who","rounds","wins","loss","statement"]:
		if not p.get(key) is int:return false
	if p.rounds not in [1,2,3] or p.wins<0 or p.wins>mini(2,p.rounds) or p.rounds-p.wins>2:return false
	return _student(p.who) and p.loss>0 and p.loss<=16 and p.statement in [-1,0,1,2]

func setup(host):
	app=host

func can_start(i:int) -> bool:
	var h=Book.hero
	if not _student(i) or h.school.pending>=0 or h.classroom>=0:return false
	if h.dispute.hp<=0 or not h.dispute.pending.is_empty():return false
	# 与 Feelings.change 共用每日扣分限额。没有可扣的分数时不开放交手。
	var edge=h.feelings.get(Book.Feelings._key(i,-1),[])
	return Book.Feelings.points(i)>-100 and (not edge or edge[1]!=h.day or edge[4]<24)

func draw(world):
	if is_instance_valid(field) and field.is_inside_tree():field.markers(world)

func _admit():
	if is_same(admitted,Book.hero):return
	admitted=Book.hero
	app.clinic.admit()

func tick():
	var h=Book.hero
	if app.screen!="world" or not app.playing or not h.has("dispute"):return
	if h.dispute.hp<=0:
		_admit()
		return
	if admitted:admitted={}
	# 中途关闭游戏后只续评理，绝不重扣或再打一场。
	var p=h.dispute.pending
	if p:
		state=h
		who=p.who
		challenged=p.challenged
		_hearing()
		return
	if is_instance_valid(field) and field.is_inside_tree():return
	if h.time<435 or h.time>1140 or (h.day==0 and h.time<900):return
	stable+=1
	if stable<6:return
	stable=0
	if _free_time():_scan()

func _free_time() -> bool:
	# 课间、午休和放学路上都能碰见同学。小镇片段的提示开关不控制追逐。
	var w=app.world
	var h=Book.hero
	if not w.active or w.busy or w.avenue.crossing or app.has_node("DoorTransition"):return false
	if h.school.pending>=0 or h.classroom>=0 or app.Home.at_home():return false
	if app.encounters.offer>=0 or w.life.caller>=0 or w.commute.speaker>=0 or w.commute.guided:return false
	if app.street_life.intent>=0 or app.town.transit.at_stop():return false
	if Book.today.school:
		if School.period_at(h.time)>=0:return false
		for bell in School.STARTS:
			if h.time<bell and h.time>=bell-8:return false
	return true

func _rowdy(i:int) -> bool:
	return i in Attitude.TROUBLE and not Attitude.challenged(i) and Attitude.kind(i)!=Attitude.RESPECT

func _scan():
	var h=Book.hero
	var w=app.world
	# 固定每天的抽签，反复过门、读档不会提高遭遇率。
	var roll=posmod(hash([h.encounters.seed,h.day,731]),100)
	var chase=h.day-h.dispute.last>=4 and roll<30
	var pair=h.day-h.dispute.last_pair>=3 and roll>=30 and roll<56
	if not chase and not pair:return
	var nearby=[]
	for i in w.neighbors:
		if not _student(i) or not w.life.actors.has(i):continue
		if Book.Bonds.walking(i) or Book.Bonds.waiting_for(i):continue
		var plan=w.schedule.current[i]
		if plan.task in [0,1,2,9] or plan.get("shuttle",false) or plan.get("gathering",false):continue
		if w.schedule.depart_in(i)<3 or w.life.actors[i].pos.distance_to(Book.pos)>350:continue
		# 已经降到好感下限的敌人仍会主动找事。玩家还手单独检查扣分额度。
		if chase and (Attitude.enemy(i) or (_rowdy(i) and Book.Feelings.points(i)<=0)):
			_begin(i,-1)
			return
		if plan.task!=12:nearby.append(i)
	if pair:
		for i in nearby:
			for j in nearby:
				if i==j or w.person_pos(i).distance_to(w.person_pos(j))>260:continue
				var relation=Book.Feelings.points(i,j)
				if relation<=-10 or (relation<=0 and _rowdy(i)):
					_begin(i,j)
					return

func _begin(i:int,j:int):
	var h=Book.hero
	if j<0:h.dispute.last=h.day
	else:h.dispute.last_pair=h.day
	field=Field.new()
	app.ui.add_child(field)
	if j<0:field.caught.connect(_caught,CONNECT_ONE_SHOT)
	field.setup(app,i,j)

func _caught(i:int):
	var h=Book.hero
	if h.dispute.hp<=0 or h.dispute.pending:return
	h.dispute.hp=maxi(0,h.dispute.hp-Field.DAMAGE)
	Music.fx(1)
	Book.remember(i,"%d/%d  "%[Book.today.month,Book.today.num]+Book.pick("无故出言挑衅，追上来推了我一把。","Insulted me out of nowhere, chased me down and shoved me."))
	if h.dispute.hp==0:
		_admit()
		return
	_open(i,true)

func start(i:int):
	if can_start(i):_open(i,false)

func _open(i:int,provoked:bool):
	stable=0
	state=Book.hero
	who=i
	challenged=provoked
	ballots.clear()
	var title=Book.person(i)+Book.pick("  ·  争执","  ·  A dispute")
	if provoked:title=Book.person(i)+Book.pick("  ·  被追上了  −%d 血","  ·  Caught  −%d HP")%Field.DAMAGE+_health()
	page=app.panel(title,app.hud,1020,416,true)
	if provoked:Music.arcade(page,2,8)
	var row=app.town.row(page)
	app.photo(row,app.Face.portrait(i,5),Vector2(157,157))
	var copy=app.column(row)
	var line=Book.pick("你们撞在一起，画稿散了一地。你拦住对方，对方说：“你也没看路啊！”","Sketches scatter as you collide. You block the way. “You weren’t looking either!”")
	var warning=Book.pick("动手必降好感，失手扣 20 血。老师和五位同学会来评理。走开无惩罚。","Shoving costs friendship. Each miss costs 20 HP. A teacher and five classmates will hear the case. Leave freely.")
	var fight=can_start(i)
	if provoked:
		line=Book.pick("你只是路过。对方突然骂你，又追上来推了你一把。","You were just passing by. They insulted you out of nowhere, chased you down and shoved you.")
		warning=Book.pick("你没有动手，好感未变。还手会降低好感，每次失手再扣 20 血。","You haven’t fought back. Friendship is unchanged. Shoving back costs friendship, and each miss costs another 20 HP.") if fight else Book.pick("你没有动手，好感未变。先离开这里。","You haven’t fought back. Friendship is unchanged. Get clear of the area.")
	app.text(copy,line,24,app.INK,true)
	app.text(copy,warning,21,app.RED,true)
	var actions=app.town.row(page)
	_button(actions,"DisputeLeave",Book.pick("走开","Walk away"),app.hud,true)
	if fight:_button(actions,"DisputePlay",Book.pick("准备还手","Stand your ground") if provoked else Book.pick("对峙 · 试试身手","Face off"),_play)

func _button(parent,key:String,title:String,action:Callable,primary=false):
	var b=app.action(parent,title,_press.bind(page,action),primary)
	b.name=key
	b.custom_minimum_size.y=66
	b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	return b

func _press(source,action:Callable):
	if is_instance_valid(source) and source==page and source.is_inside_tree() and is_same(state,Book.hero):
		action.call()

func _play():
	var title=Book.pick("无故挑衅  ·  三局两胜","Called out  ·  Best of three") if challenged else Book.pick("纸页纷飞  ·  三局两胜","Loose Leaves  ·  Best of three")
	page=app.panel(title,Callable(),1064,602)
	app.back_action=_press.bind(page,_stop)
	app.text(page,Book.pick("左边是你。白线进入金色区时点「推一把」。第一次推就会降低好感。","You’re on the left. Tap Shove when the white line enters gold. The first shove costs friendship."),21,app.INK,true)
	court=Court.new()
	court.personalize(app.world,who)
	page.add_child(court)
	Music.arcade(court,2,4)
	app.text(page,Book.pick("你  0  ·  0  ","You  0  ·  0  ")+Book.person(who)+_health(),23,app.TEAL).name="Score"
	var row=app.town.row(page)
	row.name="Moves"
	_button(row,"Shove",Book.pick("推一把","Shove"),_push,true)
	_button(row,"Stop",Book.pick("走开","Walk away"),_stop)

func _health() -> String:
	return Book.pick("    血量 %d/100","    HP %d/100")%state.dispute.hp

func _push():
	if court.done or court.flash>0 or state.dispute.hp<=0:return
	if court.step==0:
		if not can_start(who):
			app.hud()
			return
		admitted={}
		var before=Book.Feelings.points(who)
		Book.Feelings.spent(who,-16,Book.Feelings.ARGUE)
		state.dispute.last=state.day
		state.dispute.pending={"who":who,"challenged":challenged,"rounds":0,"wins":0,"loss":before-Book.Feelings.points(who),"statement":-1}
	var p=state.dispute.pending
	var hit=court.push()
	p.rounds+=1
	if hit:p.wins+=1
	else:state.dispute.hp=maxi(0,state.dispute.hp-20)
	court.health=state.dispute.hp
	Music.arcade(court,2,4*p.rounds)
	Music.fx(1)
	if state.dispute.hp==0:
		court.done=true
		_admit()
		return
	var score=Book.pick("你  %d  ·  %d  ","You  %d  ·  %d  ")%[p.wins,p.rounds-p.wins]+Book.person(who)
	var reaction=Book.pick("站稳了！","Held your ground!") if hit else Book.pick("退了一步","Pushed back")
	page.get_node("Score").text=score+"     "+reaction+_health()+Book.pick("    好感 −%d","    Friendship −%d")%p.loss
	page.get_node("Moves/Stop").text=Book.pick("撤离 · 找老师评理","Withdraw · See teacher") if challenged else Book.pick("停手，找老师","Stop and see teacher")
	if p.wins==2 or p.rounds-p.wins==2:
		court.done=true
		page.get_node("Moves/Shove").hide()
		page.get_node("Moves/Stop").text=Book.pick("老师赶来 · 双方陈述","Teacher steps in · Give statements")

func _stop():
	if state.dispute.hp<=0:return
	if court.step==0:app.hud()
	else:_hearing()

const STATEMENTS=[
	["我们撞在一起，画稿先落地。后来我推了人。","We collided. The sketches fell first. Then I shoved."],
	["我只想捡画，绝对没动手。","I only tried to pick up the sketches. I never shoved."],
	["我当时很生气，没等对方说完就动了手。","I was angry. I shoved before hearing the whole story."]
]
const REPLIES=[
	["画上有我的鞋印，肯定是你故意把我往画上推。","My shoe print is on the page. You must have pushed me onto it on purpose."],
	["你说没动手？刚才大家都看见了！","No shove? Everyone saw it happen!"],
	["我也生气。你知道我画那张画花了多久吗？","I was angry too. Do you know how long that sketch took?"]
]
const ANSWERS=[
	["鞋印不能证明故意。请问问在场的人。","A print alone can’t prove intent. Ask the witnesses."],
	["是我推的，对不起。我来帮忙修补画稿。","I shoved. I’m sorry. I’ll help restore the sketch."],
	["谁让你挡路？我用不着解释。","You were in my way. I owe you no explanation."]
]
const CHASE_STATEMENTS=[
	["我只是路过。对方骂我，追上来先推我，我才还手。","I was walking by. They insulted me, chased me and shoved first. I pushed back."],
	["我挨了推，一直都没还手。","They shoved me. I never pushed back."],
	["我听见骂声就生气了，挨了一下也推了回去。","The insult made me angry. When I got shoved, I shoved back."]
]
const CHASE_REPLIES=[
	["我是先骂了你，可你怎么证明是我先推的？","I called you names first. Can you prove I shoved first too?"],
	["你明明推回来了，旁边的人都看到了。","You pushed right back. The people nearby saw it."],
	["我只是想逗你玩。你为什么也推我？","I was just teasing. Why did you push me back?"]
]
const CHASE_ANSWERS=[
	["请问问路过的同学，谁一直在追，谁先动的手。","Ask the witnesses who was chasing and who shoved first."],
	["我为还手道歉，也请对方停止辱骂和追赶。","I’m sorry I pushed back. Please stop the insults and chasing."],
	["被骂了就该推回去，我没什么好解释的。","Insult me and I’ll push back. I owe no explanation."]
]

func _hearing():
	var p=state.dispute.pending
	var debate=p.statement>=0
	var statements=CHASE_STATEMENTS if challenged else STATEMENTS
	var replies=CHASE_REPLIES if challenged else REPLIES
	var answers=CHASE_ANSWERS if challenged else ANSWERS
	var title=Book.pick("评理  2 / 3  ·  回应质疑","Hearing  2 / 3  ·  Rebuttal") if debate else Book.pick("评理  1 / 3  ·  双方陈述","Hearing  1 / 3  ·  Statements")
	page=app.panel(title,Callable(),1100,641)
	var host=app.town.row(page)
	app.photo(host,app.staff_portrait(4),Vector2(96,96))
	var column=app.column(host)
	var teacher=Book.pick("里德老师  ·  两边都听完，再请五位同学独立投票。","Coach Reed  ·  Five classmates will vote after hearing both sides.")
	if debate:teacher=Book.pick("里德老师  ·  对方有疑问。你怎么回应？","Coach Reed  ·  How do you answer that objection?")
	app.text(column,teacher,23,app.RED,true)
	if debate:app.text(column,Book.pick("你刚才说　","Your statement  ")+Book.word(statements[p.statement]),20,app.TEAL,true)
	else:
		var result=Book.pick("提前停手","Stopped early")
		if p.wins==2:result=Book.pick("你站稳了","You held your ground")
		elif p.rounds-p.wins==2:result=Book.person(who)+Book.pick(" 站稳了"," held firm")
		app.text(column,result+"  %d ∶ %d"%[p.wins,p.rounds-p.wins]+Book.pick("    好感 −%d  ·  输赢不决定票数","    Friendship −%d  ·  The score won’t decide the vote")%p.loss,20,app.TEAL,true)
	var peer=app.town.row(page)
	app.photo(peer,app.Face.portrait(who,3 if debate else 2),Vector2(106,106))
	var line=Book.pick("我先骂了人，也追了过去。可我也被推了！","I called them names and chased them. But I got shoved too!") if challenged else Book.pick("我正要捡画，你拦住我还动手了。看，画上全是鞋印！","I went to pick up the sketches. You blocked me and shoved. Look at those shoe prints!")
	if debate:line=Book.word(replies[p.statement])
	app.text(peer,Book.person(who)+"    "+line,23,app.INK,true).size_flags_vertical=Control.SIZE_SHRINK_CENTER
	app.text(page,Book.pick("你的回应","Your reply") if debate else Book.pick("你的陈述","Your statement"),21,app.TEAL)
	for i in 3:
		var choice=Book.word(answers[i] if debate else statements[i])
		_button(page,("Reply" if debate else "Statement")+str(i),choice,_choose.bind(i))

func _choose(i:int):
	var p=state.dispute.pending
	if p.statement<0:
		p.statement=i
		_hearing()
		return
	_vote(i)

func _ballot(judge:int,p:Dictionary,reply:int) -> Dictionary:
	# 每位同学独立考虑双方说法、是否愿意善后、自己对两人的信任差。
	var tie=Book.Feelings.points(judge)-Book.Feelings.points(judge,p.who)
	var trust=clampi(roundi(tie/15.0),-4,4)
	var facts=[1,-4,0][p.statement]
	var answer=[1 if p.statement==0 else -2,2,-3][reply]
	var weight=1 if judge%3==0 and reply==1 else -1 if judge%3==1 else 0
	var merit=facts+answer+weight-(0 if p.challenged else 1)
	var yes=merit+trust>0
	var reason=""
	if yes!=(merit>0):
		reason=Book.pick("我更信任你。","I trust you more.") if yes else Book.pick("我更信任对方。","I trust the other student more.")
	elif yes and p.challenged:
		reason=Book.pick("你认了还手，也要求停止追赶。","You owned up and asked them to stop.") if reply==1 else Book.pick("在场的人能说清谁先动手。","Witnesses can confirm who shoved first.")
	elif yes:
		reason=Book.pick("你愿意帮忙修好画稿。","You offered to repair the sketch.") if reply==1 else Book.pick("鞋印的确不能证明故意。","A print can’t prove intent.")
	elif p.statement==1:reason=Book.pick("你否认了大家看到的事。","You denied what people saw.")
	elif reply==2 and p.challenged:reason=Book.pick("挨骂也不能随便推人。","An insult doesn’t excuse shoving.")
	elif reply==2:reason=Book.pick("你把责任全推给了别人。","You blamed someone else for everything.")
	elif reply==1:reason=Book.pick("道歉了，也得为推人负责。","Even with an apology, the shove matters.")
	else:reason=Book.pick("我没听到你为推人道歉。","I didn’t hear an apology for shoving.")
	return {"who":judge,"yes":yes,"reason":reason,"trust":trust,"merit":merit}

func _vote(reply:int):
	var p=state.dispute.pending
	var pool=School.roster(School.group(-1))
	pool.erase(who)
	pool.shuffle()
	ballots.clear()
	var votes=0
	for judge in pool.slice(0,5):
		var ballot=_ballot(judge,p,reply)
		ballots.append(ballot)
		if ballot.yes:votes+=1
	var majority=votes>=3
	var cost=1 if majority else 4
	var before=state.mood
	state.mood=maxi(0,before-cost)
	var tally=Book.pick("支持你 %d  ·  支持对方 %d","For you %d  ·  For them %d")%[votes,5-votes]
	var outcome=Book.pick("里德老师请双方一起整理画稿。","Coach Reed had us sort the sketches together.") if majority else Book.pick("里德老师让我整理画稿并写下反思。","Coach Reed had me sort the sketches and write a reflection.")
	if challenged:
		outcome=Book.pick("里德老师要求对方道歉、停止追赶，也提醒你先求助。","Coach Reed asked them to apologize and stop chasing you. He urged you to seek help.") if majority else Book.pick("里德老师制止了辱骂和追赶，要求双方为推人写反思。","Coach Reed stopped the harassment and asked both of you to reflect on shoving.")
	var date=Book.today
	var topic=Book.pick("无故挑衅 · ","Harassment · ") if challenged else Book.pick("画稿争执 · ","Sketch dispute · ")
	var note="%d/%d  "%[date.month,date.num]+topic+tally+"  "+outcome
	if reply==1:note+=Book.pick(" 我为还手道了歉。"," I apologized for pushing back.") if challenged else Book.pick(" 我道了歉，帮忙补好了画。"," I apologized and helped mend the sketch.")
	Book.remember(who,note)
	state.dispute.pending={}
	app.world.life.react(who,7 if reply==1 else 2)
	page=app.panel(Book.pick("评理  3 / 3  ·  五人投票","Hearing  3 / 3  ·  Five votes"),Callable(),1100,674)
	app.text(page,tally,25,app.TEAL)
	for vote in ballots:
		var row=app.town.row(page)
		app.photo(row,app.hearts_view._portrait(vote.who,true),Vector2(51,51))
		var name_tag=app.text(row,Book.person(vote.who),20,app.INK)
		name_tag.custom_minimum_size.x=164
		var label=Book.pick("支持你","For you") if vote.yes else Book.pick("支持对方","For them")
		var side=app.text(row,label,20,app.TEAL if vote.yes else app.RED)
		side.custom_minimum_size.x=112
		app.text(row,vote.reason,20,app.INK,true)
		for child in row.get_children():child.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	app.text(page,outcome+Book.pick("  好感 −%d  ·  心情 −%d","  Friendship −%d  ·  Mood −%d")%[p.loss,before-state.mood],21,app.RED,true)
	_button(page,"DisputeDone",Book.pick("离开评理现场","Leave the hearing") if challenged else Book.pick("收好画稿 · 回去","Finish tidying up"),app.hud,true)
	app.back_action=_press.bind(page,app.hud)
