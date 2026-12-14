extends RefCounted

# Stable house numbers, independent of the language, date and daily route.
const STREETS={
	22:["纸船巷","Paperboat Lane"],
	23:["红枫路","Red Maple Rd"],
	24:["车站南街","Depot St"],
	25:["橱窗里","Lantern Mews"],
	31:["钟楼街","Clocktower St"],
	19:["湖畔路","Lakeside Rd"]
}
const QUIET=1380
const NOTES=[
	["我来过啦，下次一起喝杯茶吧。","I stopped by. Tea together next time?"],
	["今天路过你家，想跟你说声谢谢。","I came by to say thanks today."],
]
const REPLIES=[
	["看见你留的纸条了。今天特意多摆了一只杯子。","I found your note. I set out an extra cup today."],
	["谢谢你的纸条。我把它夹进了最喜欢的那本书。","Thanks for the note. I tucked it inside my favorite book."]
]

static func district(index:int) -> int:
	if index<0 or index>=85:return -1
	if index==0:return 22
	if index%5==0:return 23
	if index%5==3:return 22
	return [24,25,31,19][index%4]

static func address(index:int) -> String:
	var area=district(index)
	if area<0:return ""
	var street=Book.word(STREETS[area])
	var block=Book.place(area)
	if area in [22,23] and index!=0:block=Book.pick("%s附近","Near %s")%block
	if Book.locale==0:return "%s · %s%d号"%[block,street,index+1]
	return "%s · %d %s"%[block,index+1,street]

# Optional entries are [last greeting day, last note day, note choice].
# A note is read on the next successful knock, including later the same day.
static func valid_mail(mail) -> bool:
	if not mail is Dictionary or mail.size()>85:return false
	for key in mail:
		if not key is String or key.length()>2 or not key.is_valid_int():return false
		if str(int(key))!=key or district(int(key))<0:return false
		var item=mail[key]
		if not item is Array or item.size()!=3:return false
		for day in item.slice(0,2):
			if not day is int or day< -1 or day>100000:return false
		if not item[2] is int or item[2]< -1 or item[2]>=NOTES.size():return false
		if item[2]>=0 and item[1]<0:return false
	return true

static func card(index:int) -> Array:
	return Book.hero.visits.get("mail",{}).get(str(index),[-1,-1,-1])

static func write(index:int,item:Array):
	var state=Book.hero.visits
	if not state.has("mail"):state.mail={}
	state.mail[str(index)]=item

static func greet(index:int) -> String:
	var h=Book.hero
	var item=card(index)
	var reply=""
	if item[2]>=0:
		reply=Book.word(REPLIES[item[2]])
		Book.remember(index,reply)
		item[2]=-1
	if item[0]!=h.day:
		item[0]=int(h.day)
		Book.Feelings.spent(index,10,Book.Feelings.HELLO)
		if index<25:
			h.met[index]=true
			h.hearts[index]+=1
		elif h.residents[index-25]!=h.day:
			h.residents[index-25]=int(h.day)
			h.familiarity[index-25]+=1
	write(index,item)
	return reply

# Task 0 means a private home, including the extra stop for a booked visit.
# A district alone is insufficient: the host might be out on the same block.
static func closing(schedule,index:int) -> int:
	schedule.refresh()
	var state=schedule.current[index]
	if state.task!=0 or state.walking or Book.hero.time<420:return -1
	var end=mini(QUIET,floori(Book.hero.time+schedule.depart_in(index)))
	return end if end>Book.hero.time else -1

static func hours(schedule,index:int) -> String:
	var end=closing(schedule,index)
	if end>0:return Book.pick("在家至 ","Home until ")+Book.clock(end)
	if Book.hero.time>=QUIET:return Book.pick("已休息","Asleep")
	if Book.hero.house.visitors==[index,int(Book.hero.day)]:return Book.pick("正在你家做客","Visiting you")
	var plan=schedule.plans[index]
	var reserved=Book.hero.visits.plan==[index,int(Book.hero.day)]
	var slot=Book.Visits.window_for(plan) if reserved else []
	for stop in plan:
		if stop[2]==0 and stop[0]>Book.hero.time:
			var due=stop[0]
			if slot and slot[0]>Book.hero.time:due=mini(due,slot[0])
			return Book.pick("预计 %s 回家","Due home %s")%Book.clock(due)
	return Book.pick("外出中","Out")
