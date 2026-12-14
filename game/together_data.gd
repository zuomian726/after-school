extends RefCounted

const GROUPS=[[1,5],[0,17],[19,21,18]]
const DAYS=[[0,1,2,4],[1,2,4,6],[2,4,5,8]]
const TITLES=[["第十个球","The Tenth Shot"],["湖边的秘密基地","A Hideout by the Lake"],["无人参加的演出","Playing to Empty Seats"]]
const JOBS=[
	[["数着没进的球","Counting misses"],["重画跑位图","Sketching plays"],["合练传球","Running a passing drill"],["争最后一球","Playing for the last shot"]],
	[["翻看湖边旧照","Looking through old prints"],["辨认相片背面的门牌","Reading an old address"],["拼装窗板","Fitting shutters"],["等木屋开门","Opening the cabin"]],
	[["在礼堂试音","Checking the sound"],["找失踪的海报","Tracing a missing poster"],["合灯光和鼓点","Rehearsing with lights"],["在礼堂演出","Playing a live set"]]]
const OPEN=900
const CLOSE=1110
const PROJECT=[-1,2,6]

static func fresh(day:int) -> Dictionary:
	var stories=[]
	for i in 3:
		stories.append({"stage":0,"outcome":0,"score":0,"intent":0,"leaked":false,"healed":false,"late":false,"lead":false,"played":false,"called":-1})
	return {"start":day,"stories":stories,"sites":[0,0,0,0,0,0,0,0],"skills":[0,0,0,0,0,0],
		"album":[],"build":load("res://game/together_sites.gd").fresh(),"trained":[-1,-1,-1,-1,-1,-1],"spent":-1,"encore":-1}

static func _num(x,lo:int,hi:int) -> bool:
	return x is int and x>=lo and x<=hi

static func valid(t,day) -> bool:
	if not t is Dictionary or not day is int or not _num(t.get("start"),0,day):return false
	for k in ["spent","encore"]:
		if not _num(t.get(k),-1,day):return false
	for spec in [["sites",8,0,2],["skills",6,0,12],["trained",6,-1,day]]:
		var a=t.get(spec[0])
		if not a is Array or a.size()!=spec[1]:return false
		for n in a:
			if not _num(n,spec[2],spec[3]):return false
	if not t.get("stories") is Array or t.stories.size()!=3:return false
	for s in t.stories:
		if not s is Dictionary:return false
		for k in ["stage","outcome","score","intent"]:
			if not _num(s.get(k),0,{"score":3,"intent":2}.get(k,4)):return false
		for k in ["leaked","healed","late","lead","played"]:
			if not s.get(k) is bool:return false
		if not _num(s.get("called",-1),-1,day):return false
		if (s.stage==4)!=(s.outcome>0):return false
		if s.healed and not s.leaked:return false
	if not t.get("album") is Array or t.album.size()>120:return false
	for e in t.album:
		if not e is Array or e.size()!=4 or not _num(e[0],0,day) or not _num(e[1],0,2):return false
		if not _num(e[2],0,7 if e[1]==1 else 2) or not _num(e[3],0 if e[1]==2 else 1,[4,2,3][e[1]]):return false
	return load("res://game/together_sites.gd").valid(t.get("build"))

static func phase(i:int,day:int,minute:int) -> int:
	var delta=day-Book.hero.together.start
	if delta>DAYS[i][3] or delta==DAYS[i][3] and minute>=CLOSE:return 5
	for j in [3,2,1,0]:
		if delta>DAYS[i][j] or delta==DAYS[i][j] and minute>=OPEN:return j+1
	return 0

static func sync():
	var t=Book.hero.together
	for i in 3:
		var s=t.stories[i]
		if s.stage==4:continue
		if phase(i,Book.hero.day,int(Book.hero.time))<5:continue
		# An unattended event leaves evidence, never player credit. Preserve the
		# date of the actual show even when the player slept through the week.
		s.stage=4
		s.outcome=4
		t.album.append([t.start+DAYS[i][3],0,i,4])
		if i>0:t.sites[PROJECT[i]]=maxi(1,t.sites[PROJECT[i]])

static func area(i:int) -> int:
	return [18,12,17][i]

static func indoor(i:int) -> bool:
	return i!=1 or Book.today.weather in [2,3,5]

static func gathering(index:int,minute:float) -> Array:
	if minute<OPEN or minute>=CLOSE:return []
	for i in 3:
		var j=GROUPS[i].find(index)
		if j<0:continue
		var t=Book.hero.together
		var step=phase(i,Book.hero.day,int(minute))
		var s=t.stories[i]
		var invited=s.get("called",-1)==Book.hero.day
		if step<1 or s.outcome in [1,2,3]:return []
		if not invited and (step>4 or s.stage==4 or (Book.hero.day-t.start) not in DAYS[i]):return []
		var job=JOBS[i][clampi(step-1,0,3)]
		if invited:
			job=[["给新人演示战术","Coaching rookies"],["补上另一扇窗","Repairing shutters"],["补录现场","Recording the set"]][i] if s.outcome==4 else JOBS[i][mini(s.stage,3)]
		var p=[[Vector2(490,438),Vector2(717,459)],[Vector2(782,441),Vector2(886,484)],[Vector2(493,471),Vector2(813,455),Vector2(624,508)]][i][j]
		return [CLOSE,area(i),-1 if indoor(i) else -2,5 if i==0 else 7,p,job[0],job[1]]
	return []

static func learn(skill:int,amount:int=1):
	var t=Book.hero.together
	t.skills[skill]=clampi(t.skills[skill]+amount,0,12)

static func daily(skill:int):
	var t=Book.hero.together
	if t.trained[skill]==Book.hero.day:return
	t.trained[skill]=Book.hero.day
	learn(skill)
