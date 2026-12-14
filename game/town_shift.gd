extends RefCounted

const CAFE=4
const MART=5
const SITES=[32,31]
const LOCATIONS=[["汉堡店吧台 · 枫叶咖啡店","Maple Café · Diner counter"],["广场凉亭旁 · 便利店","Mini-mart · Square gazebo"]]
# Clock in within 30 minutes. All three arrivals are inside the paid shift,
# including the last possible clock-in. Times do not advance between orders.
const SLOTS=[[600,930,1080],[540,945,1020]]
const ARRIVALS=[[35,55,80],[35,50,70]]
const GUESTS=[[23,3,21],[16,7,19]]
const GREETINGS=[
	[
		["离校报截稿只差一段。杯套借我记个标题！","One paragraph to deadline. Can I write a headline on the sleeve?"],
		["靠窗那张桌子留给我吧，今天的诗就差最后一行。","Save me the window seat. My poem needs one last line."],
		["先别搅，我想把杯子里每一层的颜色画下来。","Don’t stir it yet. I want to paint the colors layer by layer."]
	],
	[
		["帮我分成两袋吧。妈妈开完末班车，正好分她一袋。","Two bags, please. One for Mom when she finishes the late bus."],
		["队里野餐，麻烦分给两个人拎。别让面包变成煎饼啦。","Team picnic. Two of us can carry it. Let’s keep the bread fluffy."],
		["录音棚只有一张小桌子，等会儿我直接从袋子里分给大家。","Tiny studio table. I’ll pass these around straight from the bags."]
	]
]
# Each character remembers the actual product and the outcome of their own
# previous order, even after the twelve-pay-slip list rolls over.
const AGAIN=[
	[
		["上次的%s陪我赶完了头版。今天换个标题，也换个口味。","Your %s got me through the front page. New headline, new drink."],
		["上次那杯%s的杯印，刚好给诗画了个句号。","The ring from your %s was a perfect period for my poem."],
		["上回那杯%s的色卡我还留着呢，今天再添一张。","I kept the color swatch from your %s. Let’s add another."]
	],
	[
		["上次的%s一路没洒。妈妈把纸袋折成了一辆小巴士。","The %s made it home intact. Mom folded the bag into a tiny bus."],
		["那份%s分得刚好，排球队连袋子都拿去装护膝了。","Your %s was split just right. We reused the bags for knee pads."],
		["上次的%s没压坏。开袋的沙沙声被我录成了前奏。","Nothing got squashed in the %s. The bag rustle became our intro."]
	]
]
const RETRY=[
	[
		["上次那杯%s重做时，我正好改完标题。今天来试试一遍过？","I fixed my headline during the %s remake. First try today?"],
		["上回重做%s时多等的几分钟，让我想到了下一句。","Waiting for the second try at that %s gave me a line of verse."],
		["上回那杯%s的分层画错了两次。我们一起再练一张吧。","I painted the layers of that %s wrong twice, too. Another try?"]
	],
	[
		["上回的%s临时换了袋子，差点错过末班车。今天我早来了。","We repacked the %s and I almost missed the bus. I came early today."],
		["上回的%s重新分过袋，我在清单上补写了『先装重的』。","After repacking the %s I added ‘heavy first’ to my checklist."],
		["上回重新装%s的声音，像鼓手在找节拍。今天听你的。","Repacking that %s sounded like a drummer finding the beat. Your turn."]
	]
]

# Ingredient IDs are the numbered keys on the pump rail.
const INGREDIENTS=[["咖啡","Coffee"],["鲜奶","Milk"],["枫糖","Maple"],["冰块","Ice"],["奶泡","Foam"]]
const DRINKS=[
	["白云拿铁","cloud latte",[0,1,4]],
	["冰牛奶咖啡","iced latte",[3,1,0]],
	["枫糖奶咖","maple coffee",[2,0,1]],
	["雪顶冰咖啡","iced foam coffee",[3,0,1,4]],
	["金秋拿铁","autumn latte",[2,1,0,4]],
	["枫糖冰拿铁","iced maple latte",[2,3,1,0,4]]
]
enum { NEUTRAL, COLD, HOT, SOFT }
const GOODS=[
	["冻莓","Berries",COLD],["冰棒","Ice pop",COLD],["热汤","Soup",HOT],
	["烤薯","Hot yam",HOT],["鸡蛋","Eggs",SOFT],["软面包","Roll",SOFT],
	["果汁","Juice",NEUTRAL],["燕麦","Oats",NEUTRAL]
]
const TAGS=[["常温","Dry"],["冷","Cold"],["热","Hot"],["易压","Soft"]]
# Every set fits in two three-item bags with delicate items loaded last.
const PACKS=[
	["车站早餐包","breakfast kit",[0,2,5,6]],
	["排球队加餐","team snack pack",[1,3,5,7]],
	["排练便当","rehearsal lunch",[4,0,2,6]],
	["双人晚餐","dinner for two",[0,2,4,5,7]],
	["周末野餐包","picnic pack",[0,1,3,5,6]],
	["夜场分享包","late show box",[0,1,2,3,4,5]]
]

static func fresh() -> Dictionary:
	return {}

static func valid(value) -> bool:
	if not value is Dictionary or value.size()>6:return false
	for key in value:
		if not key is String or key.length()>2 or not key.is_valid_int() or str(int(key))!=key:return false
		var who=int(key)
		if who not in GUESTS[0] and who not in GUESTS[1]:return false
		var record=value[key]
		if not record is Array or record.size()!=4:return false
		for n in record:
			if not n is int:return false
		var shop=0 if who in GUESTS[0] else 1
		var order=GUESTS[shop].find(who)
		if record[0]<0 or record[0]>100000 or record[1] not in range(1440):return false
		if record[1]-ARRIVALS[shop][order] not in slots(CAFE+shop,record[0]):return false
		if record[2]<0 or record[2]>=(DRINKS.size() if shop==0 else PACKS.size()):return false
		if record[3] not in [0,1]:return false
	return true

static func at_site(area:int) -> int:
	var i=SITES.find(area)
	return CAFE+i if i>=0 else -1

static func slots(job:int,day:int) -> Array:
	if job not in [CAFE,MART]:return []
	var starts=SLOTS[job-CAFE]
	return starts.slice(1) if Book.calendar(day).school else starts.duplicate()

static func current(job:int,day:int,time:float) -> int:
	for start in slots(job,day):
		if time>=start and time<start+31:return start
	return -1

static func next_slot(job:int,day:int,time:float) -> int:
	for start in slots(job,day):
		if time<start:return start
	return -1

static func hours(job:int,day:int) -> String:
	var lines=PackedStringArray()
	for start in slots(job,day):lines.append(Book.clock(start)+"–"+Book.clock(start+30))
	return "   /   ".join(lines)

static func guest(job:int,order:int) -> int:
	return GUESTS[job-CAFE][order]

static func arrival(job:int,start:int,order:int) -> int:
	return start+ARRIVALS[job-CAFE][order]

static func roster(job:int,start:int) -> String:
	var guests=PackedStringArray()
	for i in 3:
		guests.append(Book.clock(arrival(job,start,i))+"  "+Book.person(guest(job,i)))
	return "     ·     ".join(guests)

static func product(job:int,id:int) -> String:
	return Book.word(DRINKS[id] if job==CAFE else PACKS[id])

static func greeting(job:int,order:int,memory:Dictionary) -> String:
	var previous=memory.get(str(guest(job,order)),[])
	var shop=job-CAFE
	if not previous:return Book.word(GREETINGS[shop][order])
	var reply=AGAIN[shop][order] if previous[3] else RETRY[shop][order]
	return Book.word(reply)%product(job,previous[2])

static func request(job:int,order:int,rank:int,count:int,rng:RandomNumberGenerator,trial:bool) -> int:
	var choices=DRINKS.size() if job==CAFE else PACKS.size()
	if trial:return rng.randi_range(0,choices-1)
	# First shift introduces three simpler orders. Later shifts cycle through
	# the tougher tickets without rerolling on a failed attempt or reload.
	if count==0:return order
	return (order+count+mini(rank,2))%choices

static func pack_error(bags:Array) -> String:
	for i in 2:
		var label="A" if i==0 else "B"
		var tags=[]
		for item in bags[i]:
			var tag=GOODS[item][2]
			if SOFT in tags:return Book.pick("%s 袋有东西压在易压品上了。最后再放面包或鸡蛋。","Bag %s squashed a delicate item. Pack rolls or eggs last.")%label
			if (tag==COLD and HOT in tags) or (tag==HOT and COLD in tags):
				return Book.pick("%s 袋冷热混放了。把冷品和热食分开。","Bag %s mixed hot and cold. Keep them apart.")%label
			tags.append(tag)
	return ""
