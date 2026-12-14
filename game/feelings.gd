extends RefCounted

# One unit is 1/10 of a heart. Only changed, directed edges go into saves.
const Transfer=preload("res://game/transfer.gd")
const Profiles=preload("res://game/network_data.gd")
const Count=88
const KIN=[["爸爸","Dad"],["妈妈","Mom"],["妹妹","Sister"]]
enum {HELLO,LISTEN,HELP,INSULT,APOLOGY,KINDNESS,ACTIVITY,GIFT,MISS,SECRET,TEAM,ARGUE,PREVIOUS,DISTANCE,REPAIR,BOUNDARY}
const WHY=[
	["最近聊过天","Recent conversation"],["愿意耐心听完","Patient listening"],["伸手帮忙","Offering help"],
	["说了伤人的话","Hurtful words"],["认真道了歉","An apology"],["真诚的鼓励","Encouragement"],
	["一起度过了一段时间","Spent time together"],["记得我喜欢什么","A thoughtful gift"],["约好了却没来","A missed promise"],
	["私下的事被说了出去","Broken confidence"],["配合得很默契","Good teamwork"],["意见不合","A disagreement"],
	["过去一起做过的事","Shared history"],["最近有些疏远","Time apart"],["试着把误会说开","Making amends"],
	["把界限说清楚了","Set a boundary"]]

static func label(index:int) -> String:
	if index==-1:return Book.hero.name
	if index in range(85,88):return Book.word(KIN[index-85])
	return Book.person(index) if index in range(85) else "—"

static func _key(a:int,b:int) -> String:
	return str((a+1)*89+b+1)

static func valid(edges,day) -> bool:
	if not day is int or not edges is Dictionary or edges.size()>7832:return false
	for k in edges:
		if not k is String or not k.is_valid_int() or str(int(k))!=k or int(k)<1 or int(k)>7920 or int(k)%89==int(k)/89:return false
		var r=edges[k]
		if not r is Array or r.size()!=6:return false
		for i in 6:
			if not r[i] is int or r[i]<[-100,0,0,0,0,0][i] or r[i]>[100,day,WHY.size()-1,16,24,65535][i]:return false
	return true

static func _initial(a:int,b:int) -> int:
	if a==b:return 0
	if a==-1:return 60 if b>=85 else 0
	if b==-1:
		if a>=85:return [65,75,55][a-85]
		if a<25:
			var kind=Transfer.Disposition.initial(a)
			if kind==1:return 20 if a==0 else 10
			if kind==2:return -20
			if kind==3:return -30
			return 0
		return 10 if a%9==0 else -10 if a%11==0 else 0
	if a>=85 and b>=85:return 80 if b==87 else 70
	if a==1 and b==5:return -10
	if a==5 and b==1:return 20
	if a in [19,21] and b==18:return -20
	if a<25 and b<25:
		for pair in Profiles.DUOS:
			if pair[0]==a and pair[1]==b:return 30
			if pair[1]==a and pair[0]==b:return 20
		for squad in Book.db.teams:
			if a in squad.players and b in squad.players:return 10
	if a>=25 and a<85 and b>=25 and b<85 and a%12==b%12:return 10
	return 0

static func _aged(r:Array,day:int) -> int:
	# Close ties persist. A stretch of silence softens anger and cools new friendships.
	var ticks=mini(20,maxi(0,int((day-r[1])/12.0))*2)
	if abs(r[0])>=70:ticks/=2
	return int(move_toward(r[0],0,ticks))

static func points(a:int,b:int=-1) -> int:
	if a==b:return 0
	var r=Book.hero.get("feelings",{}).get(_key(a,b),[])
	return _aged(r,Book.hero.day) if r else _initial(a,b)

static func value(source:int,target:int=-1) -> int:
	return clampi(int(points(source,target)/10.0),-10,10)

static func reason(a:int,b:int=-1) -> String:
	var r=Book.hero.get("feelings",{}).get(_key(a,b),[])
	if r:
		var c=Book.calendar(r[1])
		var detail=Book.word(WHY[r[2]])
		if _aged(r,Book.hero.day)!=r[0]:detail+=" · "+Book.word(WHY[DISTANCE])
		return "%d/%d  "%[c.month,c.num]+detail
	if b==-1 and a<25 and a>=0 and Transfer.Disposition.active(a):
		var text=Transfer.Disposition.reason(a)
		if text:return text
	if a==b:return "—"
	if (a>=85 or a==-1) and (b>=85 or b==-1):return Book.pick("一起生活的家人","Family at home")
	if _initial(a,b)<0:return Book.pick("有点合不来","A difficult start")
	if _initial(a,b)>0:return Book.pick("本来就有些亲近","Already on good terms")
	return Book.pick("彼此还在了解中","Still getting acquainted")

static func change(a:int,b:int,delta:int,why:int,mask:int=0):
	if a==b or delta==0 or a< -1 or b< -1 or a>=Count or b>=Count:return
	var h=Book.hero
	var k=_key(a,b)
	var r=h.feelings.get(k,[])
	var p=points(a,b)
	if not r or r[1]!=h.day:r=[p,h.day,why,0,0,0]
	if mask and r[5]&mask:return
	var side=3 if delta>0 else 4
	var step=mini(absi(delta),[16,24][side-3]-r[side])
	if step<=0:return
	r[0]=clampi(p+signi(delta)*step,-100,100)
	r[1]=h.day
	r[2]=why
	r[side]+=step
	r[5]|=mask
	h.feelings[k]=r
	_reconcile(a,b)

static func spent(who:int,delta:int=5,why:int=ACTIVITY):
	change(who,-1,delta,why)
	change(-1,who,signi(delta)*maxi(1,absi(delta)/2),why)

static func spoken(index:int,message:String):
	var q=message.strip_edges().to_lower().replace("’","'")
	if not q:return
	var intent=Transfer.intent(q)
	var effect=[2,5,6,-12,5][intent]
	if intent==HELLO:
		if Transfer.Disposition.objection(q):intent=BOUNDARY;effect=2
		elif Transfer._has(q,"谢谢你|多谢|辛苦啦|我支持你|你真棒|你可以的|我为你骄傲|thanks|thank you|proud of you|you can do it|well done"):
			intent=KINDNESS
			effect=5
		elif Transfer._has(q,"你是废物|我恨你|我讨厌你|你真蠢|你真没用|你很差劲|i despise you|you're useless|you suck|idiot") and not Transfer._has(q,"不讨厌你|don't hate|not an idiot"):
			intent=INSULT
			effect=-12
	if intent==APOLOGY and points(index)>=0:effect=1
	# One distinct gesture per day. No farming affection by repeating a message.
	change(index,-1,effect,intent,1<<intent)
	change(-1,index,signi(effect)*maxi(1,absi(effect)/2),intent,1<<intent)

static func migrate():
	var h=Book.hero
	for who in Count:
		var level:int=h.hearts[who] if who<25 else h.familiarity[who-25] if who<85 else h.family[who-85]
		if level==0:continue
		var score=clampi(level*10,-100,100)
		if who>=85:score=mini(100,score+_initial(who,-1))
		h.feelings[_key(who,-1)]=[score,h.day,PREVIOUS,0,0,0]

# Player partnerships reuse the existing dating/friendship routes. The other
# 25 peers keep a reciprocal index so one pupil cannot be in two couples.
static func partner(i:int) -> int:
	var h=Book.hero
	if h.friendOnly:return -2
	if i==-1:return h.partner if h.partner>=0 else -2
	if i not in range(25):return -2
	if h.partner==i:return -1
	var other=h.peer_pairs[i]
	return other if other>=0 else -2

static func pairs_valid(pairs,player) -> bool:
	if not pairs is Array or pairs.size()!=25:return false
	for i in 25:
		var j=pairs[i]
		if not j is int or j< -1 or j>24 or j==i:return false
		if j>=0 and (pairs[j]!=i or player==i):return false
	return true

static func status(a:int,b:int=-1) -> String:
	var grade=value(a,b)
	if grade<=-5:return Book.pick("敌人","Enemies")
	if partner(a)==b and a!=b:return Book.pick("恋人","Dating")
	if grade>=7:return Book.pick("挚友","Close")
	if grade>=2:return Book.pick("喜欢","Fond")
	if grade<=-2:return Book.pick("戒备","Wary")
	return Book.pick("普通","Neutral")

static func _reconcile(a:int,b:int):
	var h=Book.hero
	if a==b or a>=25 or b>=25:return
	if a==-1:return
	if value(a,b)<=-5:
		if b==-1 and h.partner==a:
			h.partner=-1
			h.datingSince=-1
			h.coupleStep=0
			var record=Book.Bonds.stats(a)
			record.split=int(h.day)
			record.confidence=0
			Book.Bonds.log_event(a,9,Book.area)
		elif b>=0 and h.peer_pairs[a]==b:
			h.peer_pairs[a]=-1
			h.peer_pairs[b]=-1
		return
	if h.friendOnly or value(a,b)<8 or partner(a)!=-2 or partner(b)!=-2:return
	if b==-1:
		if h.platonic[a] or h.defer[a]>h.day or h.circle.people.get(str(a),{}).get("late",-1)>=0:return
		h.partner=a
		h.coupleStep=0
		h.datingSince=h.day
		h.met[a]=true
		var record=Book.Bonds.stats(a)
		record.confidence=6
		Book.Bonds.clear_offer(a)
		Book.Bonds.log_event(a,7,Book.area)
	elif value(b,a)>=8:
		h.peer_pairs[a]=b
		h.peer_pairs[b]=a
		for who in [a,b]:
			Book.remember(who,Book.pick("开始交往 · ","Started dating · ")+label(h.peer_pairs[who]))

static func accepted(index:int):
	# An explicit, mutual yes on an existing confession also establishes 8 hearts.
	for k in [_key(index,-1),_key(-1,index)]:
		var r=Book.hero.feelings.get(k,[80,Book.hero.day,ACTIVITY,0,0,0])
		r[0]=maxi(80,r[0])
		r[1]=Book.hero.day
		Book.hero.feelings[k]=r
