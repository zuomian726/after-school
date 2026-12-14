extends RefCounted

const NetworkData=preload("res://game/network_data.gd")

# 对应校园圈 DUOS 的 25 条合作记录。两人共用一个时段和地点，雨雪天换到室内。
const PROJECTS=[
 [19,15,"给老地图上的地点配照片","Match old map landmarks to photos"],
 [31,26,"一起研究滑板跟拍的镜头","Plan a skateboard tracking shot"],
 [10,18,"设计滑板和足球的绕桩路线","Design a slalom for wheels and a ball"],
 [10,15,"把传球的节奏写成短诗","Turn a passing rhythm into a poem"],
 [19,15,"给露珠小诗配插画","Illustrate a poem about dew"],
 [19,30,"给小动物的速写上色","Color animal sketches"],
 [9,16,"对练双打换位手势","Try doubles signals"],
 [9,16,"按风向整理界外球记录","Sort stray shots by wind direction"],
 [16,16,"给公用秒表编号","Number the loaner timers"],
 [16,16,"给热身动作配左右脚色卡","Color-code warm-up steps"],
 [16,16,"给练习球画表情","Draw faces on practice balls"],
 [32,32,"用瓶盖试打桌面排球","Play tabletop volleyball with bottle caps"],
 [33,33,"测试手势通关的双人游戏","Test a gesture-only co-op game"],
 [11,18,"给跑位配短口令","Write short route calls"],
 [15,15,"交换战术本找空当","Compare playbooks for open space"],
 [18,18,"把传切画成六格漫画","Draw a six-panel give-and-go"],
 [31,18,"轮流投篮和捡球","Trade shots and rebounds"],
 [30,30,"试做场边分享的柠檬饼干","Test lemon cookies for the sidelines"],
 [30,30,"给点心编加油动作","Make up a cheer for each pastry"],
 [31,16,"拿折椅敲出新舞步的拍子","Beat out a dance on folding chairs"],
 [25,25,"把铃声改编成吉他前奏","Turn a bell into a guitar intro"],
 [17,15,"核对公告栏的活动日期","Verify noticeboard dates"],
 [26,26,"逐帧核对一次出界判罚","Review a line call frame by frame"],
 [10,15,"画两边底线都能看清的座位图","Map seats with a view of both end lines"],
 [24,30,"标出沿途可以歇脚的长椅","Mark places to rest on the route"]
]

# 镇民跨职业互相搭把手，双方在同一处交接。
const NEIGHBORS=[
 [25,75,25,15,"挑适合压成书签的花","Choose flowers to press into bookmarks"],
 [26,69,13,32,"核对渡船和班车的接驳时间","Check ferry and shuttle connections"],
 [27,46,26,26,"在旧馆照片上找最后一排","Find the back row in old theater photos"],
 [28,78,7,30,"试配苹果派和咖啡","Pair apple pies with coffee"],
 [29,55,14,25,"替旧馆的回声找节拍","Find a beat in the old gym echoes"],
 [30,68,21,30,"清点农场送来的玉米","Count the farm’s corn delivery"],
 [31,77,26,26,"给会响的座椅贴标签","Tag squeaky theater seats"],
 [32,50,24,32,"录双语报站声","Record bilingual stop calls"],
 [33,74,8,18,"相互掐表跑最后一圈","Time each other’s last lap"],
 [34,82,15,15,"轮流给故事里的反派配音","Take turns voicing a storybook villain"],
 [35,73,5,25,"给黄花和灯塔拍一组合照","Pair yellow blooms with lighthouse photos"],
 [36,71,16,16,"给排球队拍新球鞋合照","Photograph the team’s new sneakers"],
 [37,59,19,25,"拍一组雏菊生长记录","Document the daisies’ growth"],
 [38,56,12,15,"比较两张水面倒影照片","Compare two reflection photos"],
 [39,80,15,15,"给新住户做借书地图","Map library services for newcomers"],
 [40,54,32,32,"给小说里的咖啡馆起名","Name a fictional café"],
 [41,72,18,18,"给记分牌试亮零号","Test the scoreboard’s zero"],
 [42,64,30,30,"在辫子面包上试花纹","Test designs on braided loaves"],
 [43,58,31,25,"给树的独白配节拍","Set a tree’s monologue to a beat"],
 [44,67,33,25,"把家乡民谣改成音游谱","Chart a folk tune for a rhythm game"],
 [45,83,1,15,"在照片上标出登山跑路线","Trace a hill run on summit photos"],
 [47,66,12,30,"给小鸭店章挑参考照片","Choose reference photos for a duck stamp"],
 [48,81,10,18,"对照训练记录检查球网","Check the net against practice notes"],
 [51,70,2,15,"给营地书箱选故事","Choose stories for the camp book box"],
 [52,79,34,32,"为海边咖啡车录一段招呼声","Record a jingle for a beach coffee cart"],
 [53,84,11,16,"给场边留言簿换防水封面","Waterproof the sideline notebook"],
 [57,62,27,32,"标出适合慢走的游园路线","Plan a gentle route through the park"],
 [60,63,25,15,"替散页琴谱查曲名","Identify loose pages of music"],
 [61,65,4,15,"把林间的方向标画上星图","Mark forest landmarks on a star chart"],
 [76,49,25,32,"用空纸箱搭一个猫窝","Build a cat bed from empty boxes"]
]

static func birthday(who:int) -> bool:
	if who>=25:return false
	var story=Book.db.stories[who]
	return story[1]==Book.today.month and story[2]==Book.today.num

static func _pair(pairs:Dictionary,a:int,b:int,row:Array,sheltered:bool):
	var place=row[1] if sheltered or not Book.opened(row[0]) else row[0]
	var task=5 if a<25 and Book.today.grade<4 else 7
	pairs[a]=[place,task,row[2],row[3],b]
	pairs[b]=[place,task,row[2],row[3],a]

static func today(sheltered:bool) -> Dictionary:
	var pairs={}
	if Book.today.event>=0:return pairs
	var day=int(Book.hero.day)
	# 16:05 校园圈发出的当天合作记录排在首位，其余选互不重叠的搭档。
	for offset in [0,5,10,15,20]:
		var id=(day+offset)%PROJECTS.size()
		var duo=NetworkData.DUOS[id]
		if not birthday(duo[0]) and not birthday(duo[1]):
			_pair(pairs,duo[0],duo[1],PROJECTS[id],sheltered)
	for i in NEIGHBORS.size():
		if (i+Book.today.grade+day%7)%4!=0:continue
		var duo=NEIGHBORS[i]
		_pair(pairs,duo[0],duo[1],duo.slice(2),sheltered)
	return pairs
