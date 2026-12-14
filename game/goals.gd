extends RefCounted

const Wall=preload("res://game/badge_wall.gd")
const School=preload("res://game/school.gd")
const PAGE=8
const GROUPS=[["学业","Study"],["朋友","Friends"],["社团","Sports"],["探索","Explore"],["生活","Life"],["共建","Together"]]
# Stable save order. Each row stores the target, pixel emblem, title and unlock condition.
const BADGES=[
	[1,0,"第一堂挑战","First round","完成课堂像素小游戏，获得至少 1 分加分。","Earn your first bonus point in a classroom minigame."],
	[5,1,"连堂好手","On a roll","一学期内靠课堂小游戏累计加分达到 5 分。","Earn 5 minigame points in one term."],
	[10,2,"满格加分","Max bonus","一学期内把小游戏加分攒满 10 分。","Fill all 10 minigame bonus points in one term."],
	[20,3,"笔记满页","Well read","累计学习值达到 20，上课和阅读都能积累。","Reach 20 study points through lessons and reading."],
	[1,4,"成绩揭晓","Report day","拿到第一份正式考试成绩。","Receive your first official exam grade."],
	[60,0,"稳稳过关","Pass mark","正式考试取得 60 分。","Score at least 60 on an exam."],
	[80,3,"渐入佳境","High marks","正式考试取得 80 分。","Score at least 80 on an exam."],
	[90,5,"九十分！","Honour roll","正式考试取得 90 分，达成学业目标。","Score 90 or more on an exam to reach your study goal."],

	[1,6,"有人等我","First friend","让一位家人以外的角色对你的好感达到 4。","Reach 4 hearts with someone outside the family."],
	[3,7,"凑一桌","Table for four","同时拥有 3 位好感达到 4 的朋友。","Have 3 friends at 4 hearts or more at the same time."],
	[10,5,"十人合照","Group photo","同时拥有 10 位好感达到 4 的朋友。","Have 10 friends at 4 hearts or more at the same time."],
	[3,8,"街坊熟脸","Local circle","与 3 位镇民同时达到 4 点好感。","Have 3 townsfolk at 4 hearts or more at once."],
	[7,6,"十分信赖","Deep trust","让一位朋友对你的好感达到 7。","Reach 7 hearts with a friend."],
	[3,9,"放学见","Meet after class","完成 3 次同学的放学邀约。","Complete 3 after-school invitations."],
	[3,8,"敲敲门","Door to door","到 3 位不同的朋友或邻居家里做客。","Visit the homes of 3 different people."],
	[1,0,"听到最后","All six chapters","读完一位同学的六章个人故事。","Finish all six chapters of a classmate’s story."],

	[1,10,"穿上队服","On the team","加入任意体育社团。","Join any sports club."],
	[1,11,"第一次上场","First play","参加一次运动训练或比赛。","Complete a practice session or a match."],
	[3,1,"跨项选手","All-rounder","在 3 种运动中练出专项能力。","Build skill in 3 different sports."],
	[5,10,"拿手项目","Specialist","任一运动的专项能力达到 5。","Raise any sports skill to 5."],
	[5,11,"常驻球场","Match regular","累计完成 5 场比赛。","Complete 5 matches."],
	[1,12,"首胜","First victory","赢得一场比赛。","Win a match."],
	[3,5,"胜利三次","Triple win","累计赢得 3 场比赛。","Win 3 matches in total."],
	[1,4,"全队的选择","Team decision","在教练处完成一次球队故事选择。","Make a team story choice with a coach."],

	[5,13,"探索起步","First steps","走访 5 个不同区域。","Visit 5 different districts."],
	[20,14,"熟门熟路","Town guide","走访 20 个不同区域。","Visit 20 different districts."],
	[1,15,"意外发现","First find","在地点互动中找到第一件手账收藏。","Find a souvenir for your journal at a location."],
	[15,5,"收藏夹","Treasure trove","在不同地点收集 15 件手账收藏。","Collect journal souvenirs from 15 places."],
	[1,13,"循迹而行","Trailblazer","完成一条探索路线的全部三步。","Complete all three steps of one trail."],
	[3,14,"远足达人","Wayfinder","完整走完 3 条探索路线。","Finish 3 different trails."],
	[3,16,"湖面涟漪","Gone fishing","钓到 3 种不同的鱼。","Catch 3 different kinds of fish."],
	[5,4,"追踪线索","Detective","在各地找到 5 条同学的故事线索。","Find 5 classmates’ story clues around town."],

	[3,8,"一家人","Family time","和爸爸、妈妈、妹妹各积累至少 1 点亲情。","Earn a family point with Dad, Mom and your sister."],
	[1,9,"说到做到","Promise kept","赴约完成一次家庭周末出游。","Keep a weekend outing promise with your family."],
	[3,17,"小领巾","New bandana","累计陪伴家里的宠物 3 天。","Spend time with the family pet on 3 days."],
	[1,18,"第一份工","First shift","完成一次小镇兼职。","Finish one part-time shift."],
	[3,18,"三份工牌","Three uniforms","尝试 3 种不同的兼职，各完成一班。","Finish shifts at 3 different jobs."],
	[3,7,"举手之劳","Good neighbour","完成 3 位镇民的小事。","Finish requests for 3 townsfolk."],
	[1,19,"节日留影","Festive memory","参加一次节日活动，留下节日记录。","Take part in a festival and record the occasion."],
	[1,10,"衣橱上新","New look","在衣帽店买一件新上衣、一个书包或一双鞋。","Buy a top, backpack or pair of shoes at the boutique."],

	[1,11,"第十个球","The tenth shot","亲自完成「第十个球」结局，错过也可补完后续。","Finish The Tenth Shot or play its follow-up if you missed it."],
	[1,8,"湖边的约定","Lake hideout","亲自完成「湖边的秘密基地」结局，或补完后续。","Finish A Hideout by the Lake or play its follow-up."],
	[1,19,"谢幕时分","Curtain call","亲自完成「无人参加的演出」结局，或补完后续。","Finish Playing to Empty Seats or play its follow-up."],
	[3,0,"三段回忆","Three stories","三个共同故事都亲自完成结局或补完后续。","Complete all 3 shared stories, including any missed follow-ups."],
	[1,20,"一起动手","Helping hands","共同建成第一处场地。","Complete your first community site."],
	[4,13,"半座小镇","Halfway there","共同建成 4 处不同的场地。","Finish 4 community sites."],
	[8,5,"我们的镇","Our town","共同建成全部 8 处场地，包括木屋和礼堂。","Finish all 8 sites, including the cabin and auditorium."],
	[1,17,"带你回家","Forever home","在公园救助角领养一只动物。","Adopt an animal at the park shelter."]
]

var app
var _back:Callable
var _selected=0
var _wall=Wall.new()

func setup(owner):
	app=owner

static func fresh() -> Dictionary:
	var dates=[]
	dates.resize(BADGES.size())
	dates.fill(-1)
	return {"peak":0,"dates":dates}

static func valid(state) -> bool:
	if not state is Dictionary or state.size()!=2:return false
	if not state.get("peak") is int or state.peak<0 or state.peak>85:return false
	if not state.get("dates") is Array or state.dates.size()!=BADGES.size():return false
	for day in state.dates:
		if not day is int or day< -1 or day>100000:return false
	return true

static func _positive(items:Array) -> int:
	return items.size()-items.count(0)

# Only called on save/day changes, opening the page or requesting the summary.
# All partial progress is derived from the actual game records.
static func _measure() -> Array:
	var h=Book.hero
	var grades=h.get("school",{}).get("grades",{})
	var high=0
	for grade in grades.values():high=maxi(high,grade)
	var bonus=School.bonus()
	var friends=0
	var locals=0
	var closest=0
	for i in 85:
		var points=Book.Feelings.value(i)
		closest=maxi(closest,points)
		if points>=4:
			friends+=1
			if i>=25:locals+=1
	var shared=h.together if h.has("together") else Book.Together.fresh(h.day)
	var stories=[]
	for story in shared.stories:
		stories.append(int(story.outcome in [1,2,3] or story.late))
	var sites=shared.sites.count(2)
	var clothes=0
	for key in Book.STARTING_CLOTHES:
		clothes+=h.wardrobe[key].size()-Book.STARTING_CLOTHES[key].size()
	var done=h.trails.count(3)
	return [
		bonus,bonus,bonus,h.study,grades.size(),high,high,high,
		friends,friends,friends,locals,closest,h.field.total,h.visits.rooms.size(),h.chapter.count(6),
		int(h.club>=0),int(h.skills.max()),_positive(h.skills),int(h.skills.max()),h.matches,h.wins,h.wins,_positive(h.teamChoice),
		h.visited.size(),h.visited.size(),h.found.size(),h.found.size(),done,done,_positive(h.fish),h.clues.size(),
		_positive(h.family),h.kinship.kept,h.kinship.care,_positive(h.town.shifts),_positive(h.town.shifts),h.favors.count(2),h.festivals.pages.size(),clothes,
		stories[0],stories[1],stories[2],stories.count(1),sites,sites,sites,int(shared.build.adopt>=0)
	]

static func _record() -> Array:
	var h=Book.hero
	if not h.has("goals"):h.goals=fresh()
	var counts=_measure()
	h.goals.peak=maxi(h.goals.peak,counts[8])
	for i in BADGES.size():
		if h.goals.dates[i]<0 and counts[i]>=BADGES[i][0]:
			h.goals.dates[i]=int(h.day)
	return counts

static func sync():
	_record()

func summary() -> String:
	var counts=_record()
	var g=Book.hero.goals
	var score=Book.pick("最高成绩 %d","Best grade %d")%counts[7] if counts[4] else Book.pick("预估成绩 %d","Projected grade %d")%School.projected()
	return score+Book.pick("（目标 90）  ·  朋友 %d 人（最高 %d）  ·  成就 %d/%d"," (goal 90)  ·  Friends %d (peak %d)  ·  Badges %d/%d")%[counts[8],g.peak,BADGES.size()-g.dates.count(-1),BADGES.size()]

func open(back:Callable):
	_back=back
	_selected=0
	_show()

func _show():
	var counts=_record()
	var stack=app.panel(Book.pick("我的三大目标   /   徽章墙","My three goals   /   Badge wall"),_back,1192,682)
	stack.name="Goals"
	var actions=[app.classes,app.hearts_view.open.bind(0,_show),app.phone]
	_wall.draw_page(app,stack,GROUPS,BADGES,counts,_selected,actions,_choose,_play)

func _choose(index:int):
	_selected=index
	_wall.refresh(index,_choose,_play)

func _play():
	var page=floori(_selected/float(PAGE))
	match page:
		0:app.classes()
		1:
			if _selected==13:app.after_school()
			else:app.hearts_view.open(0,_show)
		2,3:app.town_map()
		4:
			match _selected:
				32,33,34:app.kinship.open()
				35,36:app.town.jobs.board(_show)
				37:app.town_requests()
				39:app.town.market.dressing_room(_show)
				_:app.phone()
		5:app.together.hub()
