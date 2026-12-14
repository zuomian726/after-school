extends RefCounted

const ITEMS=[
 ["红绳铜钥匙","Brass key","锁孔旁的刻痕和钥匙齿很像。","Its teeth match the scratches by a small lock."],
 ["褪色的合照","Faded snapshot","靠在一起的两辆自行车。照片背面粘着半张球票。","Two bikes lean together. Half a ticket is stuck to the back."],
 ["九号球衣","No. 9 jersey","袖口缝着一个小小的家字。带给爸爸看看。","The word home is stitched into the cuff. Show Dad."],
 ["蓝色磁带","Blue cassette","标签写着「最后一节」。楼下有台能放它的收音机。","Marked ‘Last quarter’. Try the tape deck downstairs."],
 ["手写食谱","Handwritten recipe","苹果切薄片，拌进牛奶和肉桂。烤箱要提前预热。","Slice the apple thinly. Add milk and cinnamon, then bake."],
 ["脆苹果","Crisp apple","从厨房带走的点心。吃掉恢复 8 点体力，或留着烤派。","Eat for 8 energy or save it for a pie."],
 ["肉桂苹果派","Apple pie","边缘烤得微焦。吃掉恢复 30 点体力，也可以分给朋友。","Crisp at the edges. Eat for 30 energy or share it."],
 ["葵花种子","Sunflower seeds","有点皱，或许还发得出芽。试试窗边的花盆。","A little wrinkled. Try the pot by the window."],
 ["第一朵向日葵","Sunflower","自己种的花。压进相框，或带去送人。","Grown at home. Frame it or give it to a friend."],
 ["小小纸船","Paper boat","船底有两行铅笔字。莉莉可能记得这场比赛。","Two lines of pencil on the hull. Lily might remember the race."],
 ["星形枫叶","Star maple leaf","透过叶脉看太阳，连指尖都是红色的。可以做书签。","Sunlight turns your fingers red through it. A good bookmark."],
 ["银星别针","Silver star pin","背后的划痕组成了两颗小星星。去衣柜试戴。","Two tiny stars scratched on the back. Try it on at the wardrobe."],
 ["玻璃瓶牛奶","Milk","瓶盖上有今天的日期。做派用得上。","A little glass bottle. Just enough for a pie."],
 ["巧克力曲奇","Cookie","装在背包的点心袋里。","Packed in the snack pocket."],
 ["旧胶片相机","Film camera","还有几张空白底片。打开手机相册记录眼前的景色。","Some film left. Open the phone album to capture this view."],
 ["铁皮盒","Tin box","拼起几个散落的夏天，才够装满它。","Room for the pieces of several summers."]
]
const LABELS=[
 ["床铺","Bed"],["书桌","Desk"],["照片墙","Photos"],["木箱","Chest"],["阁楼窗","Window"],["花盆","Planter"],["书架","Bookshelf"],["衣柜","Wardrobe"],["黑胶唱片","Vinyl"],["下楼","Downstairs"],
 ["冰箱","Fridge"],["烤箱","Oven"],["餐桌","Table"],["壁炉","Fireplace"],["沙发","Sofa"],["收音机","Radio"],["食盆","Pet bowl"],["上楼","Upstairs"],["水池","Sink"]
]
const FLAGS=["key","chest","photo","jersey","tape","heard","dad","recipe","pie","mom","seed","bloom","boat","leaf","pin","frame","camera","lake","sister","lily","tin","letter","show","bookmark"]
const DAILY=["fridge","breakfast","cookie","pet","water","window","cooked","sofa","table","song","books","fire","photo","bowl","nap","bakery"]
const REGIONS=[
 Rect2(9,153,202,282),Rect2(693,121,145,228),Rect2(32,54,235,99),Rect2(17,435,181,100),Rect2(331,28,357,227),
 Rect2(221,162,108,165),Rect2(950,32,144,322),Rect2(1095,57,177,268),Rect2(838,147,109,110),Rect2(),
 Rect2(28,64,119,228),Rect2(150,156,111,126),Rect2(72,303,267,175),Rect2(541,85,251,211),Rect2(805,138,240,176),
 Rect2(1046,146,113,111),Rect2(1057,275,94,77),Rect2(1159,25,121,322),Rect2(328,134,199,159)
]
const MARKS=[
 Vector2(103,330),Vector2(765,227),Vector2(140,106),Vector2(106,481),Vector2(511,151),Vector2(300,274),Vector2(1008,172),Vector2(1185,203),Vector2(896,205),Vector2.ZERO,
 Vector2(90,175),Vector2(207,217),Vector2(202,376),Vector2(671,193),Vector2(927,237),Vector2(1112,211),Vector2(1100,315),Vector2(1226,158),Vector2(431,205)
]
const FEET=[
 Vector2(233,397),Vector2(774,382),Vector2(258,343),Vector2(147,558),Vector2(498,322),
 Vector2(337,345),Vector2(1005,383),Vector2(1139,415),Vector2(876,373),Vector2.ZERO,
 Vector2(85,311),Vector2(343,324),Vector2(255,507),Vector2(684,344),Vector2(925,361),
 Vector2(1076,376),Vector2(1094,386),Vector2(1207,399),Vector2(433,330)
]

static func spots() -> Array:
	return range(10,19) if Book.hero.house.floor else range(9)

static func hover(point:Vector2) -> int:
	for index in spots():
		if REGIONS[index].has_point(point):return index
	return -1

static func nearest() -> int:
	if not at_home():return -1
	var best=-1
	var distance=138.0
	for index in spots():
		var foot=FEET[index]
		var gap=Book.pos.distance_to(foot)
		if gap<distance:
			distance=gap
			best=index
	return best

static func glints(index:int) -> bool:
	match index:
		0:return not has("key")
		1:return not has("letter") or has("leaf") and not has("bookmark")
		2:return has("chest") and not has("tape")
		3:return has("key") and not has("chest")
		4:return not has("leaf")
		5:return has("seed") and not has("bloom") and not today("water")
		6:return not has("recipe") or has("bookmark") and not has("camera")
		7:return has("pin") and not Book.hero.house.pin
		10:return not today("fridge")
		11:return has("recipe") and count(5)>0 and count(12)>0
		12:return not today("breakfast") and Book.hero.time<665
		13:return has("mom") and has("dad") and has("sister") and not has("tin")
		14:return not has("boat")
		15:return has("tape") and not has("heard")
		16:return not today("bowl")
	return index not in Book.hero.house.opened

static func fresh() -> Dictionary:
	var counts=[]
	counts.resize(ITEMS.size())
	counts.fill(0)
	return {"items":counts,"seen":[],"dates":{},"floor":0,"plant":0,"water":false,"light":true,"pin":false,"vinyl":false,"outfit":0,"photos":[],"visitors":[],"opened":[],"displays":[]}

static func valid(value) -> bool:
	if not value is Dictionary:return false
	for key in fresh():
		if typeof(value.get(key))!=typeof(fresh()[key]):return false
	if value.items.size()!=ITEMS.size() or value.floor not in [0,1] or value.plant not in range(4) or value.outfit not in range(4):return false
	for count in value.items:
		if not count is int or count<0 or count>1000000:return false
	for flag in value.seen:
		if flag not in FLAGS:return false
	for key in value.dates:
		if key not in DAILY or not value.dates[key] is int:return false
	for index in value.opened:
		if index not in range(LABELS.size()):return false
	for index in value.displays:
		if index not in range(ITEMS.size()):return false
	if value.visitors.size() not in [0,2]:return false
	if value.visitors.size() and (value.visitors[0] not in range(25) or not value.visitors[1] is int):return false
	if value.photos.size()>12 or value.displays.size()>3:return false
	for entry in value.photos:
		if not entry is Array or entry.size() not in [5,6]:return false
		if entry.size()==6 and (not entry[5] is String or entry[5].length()!=230400):return false
		if entry[0] not in range(35) or not entry[1] is int or typeof(entry[2]) not in [TYPE_INT,TYPE_FLOAT] or entry[3] not in range(-1,25) or not entry[4] is bool:return false
	return true

static func name_of(index:int) -> String:
	return Book.word(ITEMS[index])

static func has(flag:String) -> bool:
	return flag in Book.hero.house.seen

static func flag_once(flag:String) -> bool:
	if has(flag):return false
	Book.hero.house.seen.append(flag)
	return true

static func today(key:String) -> bool:
	return Book.hero.house.dates.get(key,-1)==Book.hero.day

static func stamp(key:String):
	Book.hero.house.dates[key]=int(Book.hero.day)

static func count(item:int) -> int:
	return Book.hero.gifts if item==13 else Book.hero.house.items[item]

static func add(item:int,amount:int=1):
	if item==13:Book.hero.gifts+=amount
	else:Book.hero.house.items[item]+=amount

static func gain(flag:String,item:int,amount:int=1) -> bool:
	if not flag_once(flag):return false
	add(item,amount)
	return true

static func at_home() -> bool:
	return Book.area==23 and Book.inside

static func icon(index:int) -> Texture2D:
	return Book.atlas(load("res://art/treasures.png"),index%4,floori(index/4.0),4,4,5)

static func scene_name() -> String:
	return Book.pick("楼下客厅","Kitchen") if Book.hero.house.floor else Book.pick("阁楼卧室","Attic")

static func unfurl() -> Array:
	var notes=[]
	if not has("key"):notes.append(["搬家时，床板底下响了一声。","Something rattled under the bed during the move."])
	elif not has("chest"):notes.append(["小小的钥匙，打不开大门。","A key too small for a front door."])
	elif not has("tape"):notes.append(["合照背面的另一半球票，会不会藏在另一张照片后面？","Could the other half of the ticket be behind another photo?"])
	elif not has("heard"):notes.append(["楼下有台旧机器，播放键上贴着一朵小花。","There’s a flower sticker on the play button downstairs."])
	elif not has("dad"):notes.append(["问问爸爸，终场时他在哪里。","Where was Dad at the final buzzer?"])
	if not has("recipe"):notes.append(["有本书的边角沾着肉桂粉。","One of the books smells like cinnamon."])
	elif not has("pie"):notes.append(["冰箱里有牛奶和苹果。看看烤箱还能不能用。","Milk and apples in the fridge. Is the oven working?"])
	elif not has("mom"):notes.append(["把第一块派留给妈妈。","Save Mom the first slice."])
	if has("seed") and not has("bloom"):notes.append(["种子需要三天的水，一天一次就好。","Water the seeds on three separate days."])
	if not has("boat"):notes.append(["妹妹说，有一艘船停在客厅里。","Your sister says there’s a boat in the living room."])
	if not has("camera") and has("recipe"):notes.append(["蓝皮书的书脊少了一片叶子。","The spine of the blue book is missing a leaf."])
	if has("boat") and not has("lake"):notes.append(["纸船底下写着「顺流而下」。和莉莉在枫木湖见。","‘Downstream’ on the hull. Find Lily at Maple Lake."])
	if has("lake") and not has("sister"):notes.append(["「船长」的字迹很像妹妹的。","The captain’s writing looks like your sister’s."])
	if has("dad") and has("mom") and has("sister") and not has("tin"):notes.append(["壁炉搁板上，三个名字下面有一道缝。","A seam under three names on the mantel."])
	return notes
