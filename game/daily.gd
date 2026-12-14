extends RefCounted

# A daily plan adds a free-time scene to the regular school/work timetable.
# Row = start minute, activity, peer, opinion of peer, opinion of player, status.
# Both directions are independent. Status 0 planned, 1 happened, 2 preempted.
const F=preload("res://game/feelings.gd")
const Together=preload("res://game/together_data.gd")
const DURATION=35
const PLACES=[15,19,18,25,26,30,31,33,32]
const TASK=[14,7,4,15,9,13,16,5,13]
const TITLES=[
	["在图书馆交换书摘","Trading book notes"],["去公园散步","Walking through the park"],
	["在球馆练挡拆","Running a pick and roll"],["在街角画速写","Sketching storefronts"],
	["看一场电影","Catching a movie"],["挑明天的面包","Choosing breakfast rolls"],
	["在广场排练","Rehearsing in the square"],["在街机厅挑战纪录","Chasing a high score"],
	["在餐馆吃晚饭","Eating at the diner"],["翻家庭相册","Looking through family photos"],
	["试做新口味面包","Trying a new bread recipe"],["在客厅看球赛","Watching a game at home"]]
const PROMPT="""Decide independently whether each Maplewood pair wants company or would rather stick to their own routines. Ordinary quiet days are common. Choose activities based on personality, weather, peers, events and past opinions. Allow friction, reconciliation and asymmetric bonds. No romance. Numeric player sentiment is not consent. Input pairs [pairID,[actorID,role,heartsToOther,heartsToPlayer,lastPlayerEvent],[actor...]]. LastPlayerEvent is a compact game event or none. Output ONLY a JSON array. One [pairID,activity,deltaAtoB,deltaBtoA,deltaAtoPlayer,deltaBtoPlayer] per input pair. Deltas integer tenths of a heart -5..5, prefer 0 unless warranted. Never change opinions of the player without recent evidence. Choose 0 library,1 park,2 hoops,3 sketch,4 cinema,5 bakery,6 music,7 arcade,8 diner. For family IDs 85-87 use only 9 family album,10 baking,11 watching sports. For ANY pair use 12 to leave their own schedules alone without a meetup or any opinion change. Prefer this when busy, distant or disinterested. Never create a quest. A solo actor is its own pair and has no peer deltas. Respond with all pairs, no prose."""
const ROLES=["Dad, former player","Mom, baker","Younger sister, playful"]
static func fresh() -> Dictionary:
	return {"day":-1,"ready":false,"revision":0,"online":false,"rows":[]}

static func valid(d,day) -> bool:
	if not d is Dictionary or not d.get("ready") is bool or not d.get("online") is bool:return false
	if not d.get("revision") is int or d.revision<0 or d.revision>10000000:return false
	if not d.get("day") is int or not d.get("rows") is Array:return false
	if not d.ready:return d.rows.is_empty() and d.day==-1
	if d.day!=day or d.rows.size()!=88:return false
	for i in 88:
		var r=d.rows[i]
		if not r is Array or r.size()!=6:return false
		for j in 6:
			if not r[j] is int or r[j]<[900,0,0,-5,-5,0][j] or r[j]>[1270,11,87,5,5,2][j]:return false
		if (i>=85)!=(r[1]>=9) or (i>=85)!=(r[2]>=85):return false
	for i in 88:
		var r=d.rows[i]
		var other=d.rows[r[2]]
		if other[2]!=i or other[0]!=r[0] or other[1]!=r[1] or other[5]!=r[5]:return false
	return true

static func _indoor(kind:int) -> bool:
	return kind not in [1,3,6] or Book.today.weather in [2,3,5]

static func _base(i:int) -> String:
	if i>=85:return ROLES[i-85]
	if i<25:return Book.db.voices[i][1].left(46)
	var j=(i-25)%12
	return (Book.db.jobs[j][1]+", "+Book.db.residentTraits[j][1]).left(52)

static func _evidence(i:int) -> String:
	var row=Book.hero.feelings.get(F._key(i,-1),[])
	if not row or Book.hero.day-row[1]>1:return "none"
	return F.WHY[row[2]][1]

static func _actor(i:int,b:int) -> Array:
	return [i,_base(i),F.value(i,b),F.value(i),_evidence(i)]

static func _pair(a:int,b:int,n:int):
	var h=Book.hero
	var seed=posmod(11*a+7*b+h.day*23+int(h.day/7),101)
	var first=1120+(n%5)*24
	if not Book.today.school and n%2==0:first=925+n%7*20
	if a>=85:first=1140
	var kind=seed%9
	if a>=85:kind=9+seed%3
	elif Book.today.weather in [2,3,5] and kind in [1,3,6]:kind=(seed%2)*4
	elif a in [1,5,6] or b in [1,5,6]:kind=2 if seed%2 else kind
	elif a in [19,21,18] or b in [19,21,18]:kind=6 if seed%2 else 3
	var r=h.daily.rows
	for who in [a,b]:
		var peer=b if who==a else a
		var fond=F.value(who,peer)
		var delta=0 if who==peer else clampi((seed+who)%7-2+signi(fond),-5,5)
		r[who]=[first,kind,peer,delta,0,0]

# Reserve a table / practice space once as the day is written. If two
# pairs already share a venue, prefer another time. Keep both partners in
# sync, respect activities already underway and never re-roll on map open.
static func _space_out(rows:Array,after:float):
	var bookings={}
	var pending=[]
	for i in 85:
		var r=rows[i]
		if i>r[2]:continue
		if r[1] not in bookings:bookings[r[1]]=[]
		if r[0]<=after or r[5]!=0:bookings[r[1]].append(r[0])
		else:pending.append(i)
	for i in pending:
		var r=rows[i]
		var taken=bookings[r[1]]
		var start=r[0]
		var best=INF
		var choices=[start]
		for m in range(1110+(i*7+Book.hero.day)%8,1271,8):
			if m>after:choices.append(m)
		for m in choices:
			var overlap=0
			var same=0
			for at in taken:
				if absi(m-at)<DURATION:overlap+=1
				if absi(m-at)<5:same+=1
			var cost=maxi(0,overlap-1)*600+same*24+absi(m-r[0])
			if cost<best:
				start=m
				best=cost
			if cost==0:break
		r[0]=start
		rows[r[2]][0]=start
		taken.append(start)

static func prepare():
	var h=Book.hero
	if h.daily.ready and h.daily.day==h.day:return
	h.daily=fresh()
	var d=h.daily
	d.day=h.day
	d.rows.resize(88)
	var waiting=range(85)
	var rng=RandomNumberGenerator.new()
	rng.seed=77231+int(h.day)*31+Book.today.grade
	# Deterministic local social choices favour existing connections without
	# always putting the same two people together. Never modify the global RNG.
	# Existing friends make plans on recurring days. Partners still spend
	# time with other people, and a falling out can change the next week.
	var meet_index=0
	for a in 25:
		var b=F.partner(a)
		if b>a and (h.day+a)%3!=0 and a in waiting and b in waiting:
			waiting.erase(a)
			waiting.erase(b)
			_pair(a,b,meet_index)
			meet_index+=1
	for pair in F.Profiles.DUOS:
		var a=pair[0]
		var b=pair[1]
		if (h.day+a)%3==0 and a in waiting and b in waiting and F.value(a,b)>-5 and F.value(b,a)>-5:
			waiting.erase(a)
			waiting.erase(b)
			_pair(a,b,meet_index)
			meet_index+=1
	while waiting.size()>1:
		var a=waiting.pop_at(rng.randi_range(0,waiting.size()-1))
		var candidate=-1
		var best=-1000
		for b in waiting:
			var score=rng.randi_range(0,28)+F.value(a,b)*3+F.value(b,a)+int(a<25 and b<25)*6
			if score>best:
				best=score
				candidate=b
		waiting.erase(candidate)
		_pair(a,candidate,waiting.size()/2)
	_pair(waiting[0],waiting[0],42)
	var solo=85+h.day%3
	_pair(solo,solo,43)
	_pair(85+(h.day+1)%3,85+(h.day+2)%3,44)
	_space_out(d.rows,0)
	d.ready=true
	d.revision+=1

static func payload() -> String:
	var h=Book.hero
	var pairs=[]
	for a in 88:
		var b=h.daily.rows[a][2]
		if b<a:continue
		pairs.append([a,_actor(a,b),_actor(b,a)])
	var stories=[]
	for i in 3:
		var s=h.together.stories[i]
		stories.append([Together.TITLES[i][1],Together.GROUPS[i],s.stage,s.outcome,s.leaked,s.healed])
	return JSON.stringify({"day":h.day,"year":Book.today.grade,"weather":Book.db.skies[Book.today.weather][1],"festival":Book.today.event,"school":Book.today.school,"stories":stories,"pairs":pairs})

static func apply(text:String) -> bool:
	var h=Book.hero
	var d=h.daily
	if not d.ready or d.online or d.day!=h.day or text.length()>7400:return false
	var batch=JSON.parse_string(text.strip_edges().trim_prefix("```json").trim_prefix("```").trim_suffix("```"))
	if not batch is Array or batch.size()!=45:return false
	var used={}
	var patch=d.rows.duplicate(true)
	for entry in batch:
		if not entry is Array or entry.size()!=6:return false
		for k in 6:
			var n=entry[k]
			if typeof(n) not in [TYPE_FLOAT,TYPE_INT] or not is_finite(n) or n!=floor(n):return false
			if n<[0,0,-5,-5,-5,-5][k] or n>[87,12,5,5,5,5][k]:return false
		var a=int(entry[0])
		var b=patch[a][2]
		if a>b or used.has(a) or (entry[1]!=12 and (a>=85)!=(entry[1]>=9)):return false
		used[a]=true
		if h.time>=patch[a][0] or patch[a][5]!=0:continue
		for j in (1 if a==b else 2):
			var who=[a,b][j]
			var row=patch[who]
			if entry[1]==12:
				# Same saved status as other preempted meetups. Family,
				# schedule, bonds and the phone all read this same flag.
				row[3]=0
				row[4]=0
				row[5]=2
				continue
			row[1]=int(entry[1])
			row[3]=0 if a==b else int(entry[j+2])
			row[4]=int(entry[j+4]) if _evidence(who)!="none" else 0
	_space_out(patch,h.time)
	d.rows=patch
	d.online=true
	d.revision+=1
	return true

static func slot(i:int) -> Array:
	var d=Book.hero.get("daily",{})
	if not d.get("ready",false) or d.day!=Book.hero.day or i not in range(88):return []
	var row=d.rows[i]
	return [] if row[5]==2 else [row[0],row[0]+DURATION]

static func title(i:int) -> String:
	var r=Book.hero.daily.rows[i]
	if r[5]==2:return Book.pick("按原来的安排活动","Keeping to the usual routine")
	var line=Book.word(TITLES[r[1]])
	if i==r[2] and r[1] in [0,2]:line=Book.pick("自己练习","Solo practice") if r[1]==2 else Book.pick("整理读书笔记","Sorting reading notes")
	if i!=r[2]:line+="  ·  "+F.label(r[2])
	return line

static func gathering(i:int,minute:float) -> Array:
	if i<0 or i>=85:return []
	var span=slot(i)
	if not span or minute<span[0] or minute>=span[1]:return []
	var r=Book.hero.daily.rows[i]
	if _blocked(i,r[0]) or _blocked(r[2],r[0]):return []
	var kind=r[1]
	var p=Vector2(283+(mini(i,r[2])%4)*169+(88 if i>r[2] else 0),457+(mini(i,r[2])%3)*37)
	var words=TITLES[kind].duplicate()
	for loc in 2:
		if r[2]!=i:words[loc]+=" · "+(Book.db.people[r[2]][loc] if r[2]<25 else Book.db.townsfolk[r[2]-25])
		elif kind in [0,2]:words[loc]=[["整理读书笔记","Sorting notes"],["自己练球","Solo practice"]][int(kind==2)][loc]
	return [span[1],PLACES[kind],-1 if _indoor(kind) else -2,TASK[kind],p,words[0],words[1]]

static func _blocked(i:int,at:int) -> bool:
	if i>=85:return false
	var h=Book.hero
	if h.house.visitors==[i,h.day] or Book.Bonds.walking(i):return true
	if Book.Bonds.meeting_today(i) and at<=Book.Bonds.END and at+DURATION>Book.Bonds.START:return true
	if Book.today.event>=0 and at<1110:return true
	return not Together.gathering(i,at).is_empty()

static func settle(before:float,until:float):
	var h=Book.hero
	var d=h.get("daily",{})
	if not d.get("ready",false) or d.day!=h.day or until<960:return
	for a in 88:
		var row=d.rows[a]
		var b=row[2]
		if a>b or row[5] or until<row[0]+DURATION:continue
		var skip=_blocked(a,row[0]) or _blocked(b,row[0])
		for i in (1 if a==b else 2):
			var who=[a,b][i]
			var r=d.rows[who]
			r[5]=2 if skip else 1
			if skip:continue
			if a!=b:F.change(who,r[2],r[3],F.ARGUE if r[3]<0 else F.TEAM)
			if r[4]:F.change(who,-1,r[4],F.ARGUE if r[4]<0 else F.ACTIVITY)
		d.revision+=1
