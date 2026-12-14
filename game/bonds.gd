extends RefCounted

const Moments=preload("res://game/moments.gd")
const START=930
const END=1110
const ACTIVITIES=[
 ["放纸船","Paper boats"],["借一本书","Choose a book"],["投几次篮","Shoot hoops"],["回家吃晚餐","Dinner at home"],["给彼此写信","Letters"],["庆祝纪念日","Anniversary"],["毕业舞会","Prom"],["一起上学","Walk to school"],["回家看看","Come home"],["每周通话","Sunday calls"],["假期重聚","Meet on breaks"],["并肩训练","Practice together"],["节日同行","Celebrate together"]
]
const LOG=[
 ["约好了见面","Made plans"],["如约见面","Met as promised"],["提前说了改期","Gave notice"],["没能赴约","Missed the meeting"],["谈开了","Worked it out"],["一起度过的时光","Time together"],["约定做朋友","Chose friendship"],["开始交往","Started dating"],["决定再想想","Asked for time"],["告别这段恋爱","Ended the relationship"],["重新成为朋友","Reconnected as friends"],["交换纪念品","Exchanged keepsakes"],["谈起毕业后的生活","Life after graduation"]
]
const LIMITS={"last":100000,"late":100000,"split":100000,"friends":100000,"dates":100000,"together":100000,"last_kind":12,"gift":1,"family":1,"prom":1,"future":2,"resolved":100000,"routines":100000,"companions":100000,"anniversary":100000,"reunited":1,"holiday":100000,"confidence":10}

static func fresh():
	return {"meeting":[],"walk":[],"people":{},"log":[]}

static func validate(data) -> bool:
	if not data is Dictionary or not data.get("people") is Dictionary:return false
	for id in data.people:
		if not id is String or not id.is_valid_int() or int(id) not in range(25):return false
		var stats=data.people[id]
		if not stats is Dictionary:return false
		for field in stats:
			if not LIMITS.has(field) or not stats[field] is int or stats[field]<-1 or stats[field]>LIMITS[field]:return false
	for field in ["meeting","walk","log"]:
		if not data.get(field) is Array:return false
	if data.log.size()>96:return false
	for row in data.log:
		if not row is Array or row.size()!=4:return false
		if not row[0] is int or row[0]<0 or row[0]>100000 or row[1] not in range(25) or row[2] not in range(LOG.size()) or row[3] not in range(35):return false
	if data.meeting:
		var date=data.meeting
		if date.size()!=3 or date[0] not in range(25) or not date[1] is int or date[1]<0 or date[1]>100000 or date[2] not in range(35):return false
	if data.walk:
		var walk=data.walk
		if walk.size()!=4 or walk[0] not in range(25) or not walk[1] is int or walk[1] not in range(0,1441) or walk[2] not in range(35) or walk[3] not in range(-2,5):return false
	return true

static func stats(index:int) -> Dictionary:
	var people=Book.hero.circle.people
	var key=str(index)
	if not people.has(key):people[key]={}
	var record=people[key]
	if record.size()!=LIMITS.size():
		for field in LIMITS:
			if not record.has(field):record[field]=-1 if field in ["last","late","split","last_kind","anniversary","holiday"] else 0
	return record

static func log_event(who:int,code:int,area:int):
	if code in [1,4,5,10,11,12]:Book.Feelings.spent(who,7,Book.Feelings.REPAIR if code==4 else Book.Feelings.ACTIVITY)
	if code==3:Book.Feelings.change(who,-1,-12,Book.Feelings.MISS)
	if code==7:Book.Feelings.accepted(who)
	var entries=Book.hero.circle.log
	entries.append([int(Book.hero.day),who,code,area])
	if entries.size()>96:entries.pop_front()
	var date=Book.today
	Book.remember(who,"%d/%d  ·  "%[date.month,date.num]+Book.word(LOG[code])+"  ·  "+Book.place(area))

static func active(index:int) -> bool:
	return Book.hero.partner==index and not Book.hero.friendOnly and not Book.hero.platonic[index]

static func can_confess(index:int) -> bool:
	var h=Book.hero
	return index>=0 and index<25 and not h.friendOnly and h.partner==-1 and h.peer_pairs[index]<0 and Book.Feelings.value(index)>=6 and not h.platonic[index] and h.defer[index]<=h.day and stats(index).late<0

static func anniversary(index:int) -> bool:
	var h=Book.hero
	if not active(index) or h.datingSince<0 or h.day<=h.datingSince:return false
	var start=Book.calendar(h.datingSince)
	return Book.today.month==start.month and Book.today.num==start.num and stats(index).anniversary!=h.day

static func meeting_today(index:int) -> bool:
	var slot=Book.hero.circle.meeting
	return slot.size()==3 and slot[0]==index and slot[1]==Book.hero.day

static func waiting_for(index:int) -> bool:
	return meeting_today(index) and Book.hero.time>=START and Book.hero.time<=END

static func walking(index:int) -> bool:
	var party=Book.hero.circle.walk
	return party.size()==4 and party[0]==index and party[1]>Book.hero.time

static func join(index:int,minutes:int):
	var room=Book.hero.classroom if Book.inside else -2
	Book.hero.circle.walk=[index,mini(1440,int(Book.hero.time)+minutes),Book.area,room]

static func clear_offer(index:int):
	Book.hero.calls.erase(str(index))

static func update_clock(day:int,minute:float):
	var h=Book.hero
	var c=h.circle
	if c.walk and (day!=h.day or minute>=c.walk[1]):c.walk=[]
	var slot=c.meeting
	if not slot or day<slot[1] or day==slot[1] and minute<=END:return
	var index=slot[0]
	var record=stats(index)
	record.late=slot[1]
	h.trust[index]=maxi(0,h.trust[index]-1)
	log_event(index,3,slot[2])
	c.log[-1][0]=slot[1]
	c.meeting=[]
	clear_offer(index)

static func follow_up(index:int) -> Array:
	var data=stats(index)
	if data.late>=0:return [Book.pick("那天我在那儿等到天黑。后来一直在猜，你是忘了，还是路上出了什么事？","I waited until dark. Did it slip your mind, or did something happen on the way?"),6]
	if data.split>=0 and not data.reunited:return [Book.pick("要不要一起走到车站？如果你也准备好了，我想从朋友重新开始。","Walk to the bus stop? If you’re ready, I’d like to start over as friends."),7]
	if waiting_for(index):return [Book.pick("你来了！我在这边。","You made it! Over here."),11]
	if data.last>=0 and data.last==Book.hero.day-1:
		if data.last_kind==-1:return [Book.pick("昨天那件事，我还记着呢。","Still thinking about yesterday.")+" "+Book.word(Moments.MOMENTS[index][6]),1]
		return [Book.pick("昨天的「","Yesterday’s “")+Book.word(ACTIVITIES[data.last_kind])+Book.pick("」，我写进日记了。","” made it into my journal."),4 if active(index) else 1]
	return []
