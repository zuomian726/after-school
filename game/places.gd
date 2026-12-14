extends RefCounted

# UI owns this instance. Draw after the scenery, before the actors. In
# World.point_to(), call tap just before assigning the ground destination.
# Book.reset: hero.places = Places.fresh(). Old saves may omit the field.
const Stories=preload("res://game/places_stories.gd")
const Pixels=preload("res://game/places_pixels.gd")
const FIRST_COST=5
const RETURN_COST=3
const WAIT=60
const HOME=23
const PAGE_SIZE=6

# Pixel centres in stage coordinates. The first column is outdoors. The
# second is on the other side of Enter, except the two ends of the home yard.
const SPOTS=[
	[Vector2(182,335),Vector2(160,306)], [Vector2(477,186),Vector2(895,291)],
	[Vector2(858,293),Vector2(472,309)], [Vector2(486,337),Vector2(152,278)],
	[Vector2(431,571),Vector2(1097,259)], [Vector2(258,348),Vector2(202,295)],
	[Vector2(415,316),Vector2(440,307)], [Vector2(318,395),Vector2(353,294)],
	[Vector2(354,402),Vector2(763,278)], [Vector2(390,396),Vector2(370,275)],
	[Vector2(786,376),Vector2(840,254)], [Vector2(321,391),Vector2(935,278)],
	[Vector2(480,261),Vector2(125,301)], [Vector2(337,354),Vector2(532,352)],
	[Vector2(307,364),Vector2(337,294)], [Vector2(786,365),Vector2(405,216)],
	[Vector2(382,397),Vector2(947,280)], [Vector2(286,571),Vector2(931,185)],
	[Vector2(354,329),Vector2(459,282)], [Vector2(378,392),Vector2(383,259)],
	[Vector2(313,342),Vector2(522,313)], [Vector2(709,385),Vector2(871,279)],
	[Vector2(314,384),Vector2(604,219)], [Vector2(912,177),Vector2(327,311)],
	[Vector2(783,299),Vector2(466,301)], [Vector2(898,331),Vector2(887,274)],
	[Vector2(315,316),Vector2(270,256)], [Vector2(790,366),Vector2(357,265)],
	[Vector2(466,396),Vector2(762,299)], [Vector2(323,412),Vector2(529,286)],
	[Vector2(317,306),Vector2(1043,283)], [Vector2(402,336),Vector2(901,225)],
	[Vector2(412,383),Vector2(806,249)], [Vector2(303,371),Vector2(778,284)],
	[Vector2(421,380),Vector2(404,342)]
]
var app
var art=Pixels.new()
var hero:Dictionary:
	get:return app.hero

func setup(owner):
	app=owner

# Keyed by canonical decimal site ID. A page is [day, minute, sky, choice]
# with [day, minute, sky] appended once on the return visit. No translated
# strings, Node references or dates derived from the device clock are saved.
static func fresh() -> Dictionary:
	return {"pages":{}}

static func _when(site:int,page:Array,day:int,minute:int,sky:int) -> bool:
	if page.size()!=4 or minute+RETURN_COST>1439:return false
	var rule:int=Stories.TALES[site][7]
	if day<page[0] or (day==page[0] and minute<page[1]+WAIT):return false
	match rule:
		Stories.MORNING:return day>page[0] and minute>=420 and minute<600
		Stories.LUNCH:return minute>=660 and minute<840
		Stories.AFTER:return minute>=900 and minute<1140
		Stories.NIGHT:return minute>=1110
		Stories.WET:return sky in [2,3,5] or minute>=1020
		Stories.BRIGHT:return sky==0 or (minute>=600 and minute<960)
		Stories.TOMORROW:return day>page[0]
	return true

static func valid(value) -> bool:
	if not value is Dictionary or value.size()!=1 or not value.get("pages") is Dictionary:return false
	if value.pages.size()>35:return false
	for key in value.pages:
		if not key is String or key.length()>2 or not key.is_valid_int():return false
		var site:=int(key)
		if site<0 or site>=35 or str(site)!=key:return false
		var page=value.pages[key]
		if not page is Array or page.size() not in [4,7]:return false
		for item in page:
			if not item is int:return false
		if page[3] not in [0,1] or page[1]+FIRST_COST>1439:return false
		for n in [0,4]:
			if n==page.size():break
			if page[n]<0 or page[n]>100000 or page[n+1]<0 or page[n+1]>1439 or page[n+2]<0 or page[n+2]>5:return false
		if page.size()==7 and not _when(site,page.slice(0,4),page[4],page[5],page[6]):return false
	return true

func _pages() -> Dictionary:
	return hero.places.pages if hero.has("places") else {}

func _page(site:int) -> Array:
	return _pages().get(str(site),[])

func _count() -> int:
	var done:=0
	for p in _pages().values():
		if p.size()==7:done+=1
	return done

func _ready_now(site:int) -> bool:
	return hero.time+RETURN_COST<=1439 and _when(site,_page(site),hero.day,int(hero.time),Book.today.weather)

func _present(site:int,part:int) -> bool:
	if site!=Book.area or hero.classroom>=0:return false
	if site==HOME:return not Book.inside and (part==0 or not _page(site).is_empty())
	return int(Book.inside)==part

func _live_part() -> int:
	return 1 if Book.inside or (Book.area==HOME and not _page(HOME).is_empty()) else 0

func _subject(site:int,part:int) -> String:
	return Book.word(Stories.TALES[site][part])

func _where(site:int,part:int) -> String:
	var pos:Vector2=SPOTS[site][part]
	var side:=Book.pick("门外","Outside") if part==0 else Book.pick("进门后","After entering")
	if site==HOME:side=Book.pick("院子","Yard")
	var col:=0 if pos.x<490 else 2 if pos.x>789 else 1
	var row:=0 if pos.y<285 else 2 if pos.y>430 else 1
	var direction:=row*3+col
	return side+" · "+Book.pick(["左上","上方","右上","左侧","中间","右侧","左下","下方","右下"][direction],
			["upper left","top","upper right","left","centre","right","lower left","bottom","lower right"][direction])

func _timing(site:int) -> String:
	var condition:int=Stories.TALES[site][7]
	var label:=Book.word(Stories.TIMES[condition])
	if condition not in [Stories.TOMORROW,Stories.MORNING]:
		label=Book.pick("初见一小时后，","An hour after your first visit, ")+label
	return label

func _hint(site:int) -> String:
	var p:=_page(site)
	if p.is_empty():return _where(site,0)+"  ·  "+_subject(site,0)
	if p.size()==7:return Book.pick("已收录","Filed")
	if _ready_now(site):return Book.pick("现在可以找","Ready now")+"  ·  "+_where(site,1)
	# Give a precise next opening, including days when weather shortens the wait.
	var rule:int=Stories.TALES[site][7]
	for day in [int(hero.day),int(hero.day)+1]:
		var weather:int=Book.today.weather if day==hero.day else Book.calendar(day).weather
		var m:int=maxi(420,ceili(hero.time)) if day==hero.day else 420
		if day==p[0]:m=maxi(m,p[1]+WAIT)
		match rule:
			Stories.LUNCH:m=maxi(m,660)
			Stories.AFTER:m=maxi(m,900)
			Stories.NIGHT:m=maxi(m,1110)
			Stories.WET:
				if weather not in [2,3,5]:m=maxi(m,1020)
			Stories.BRIGHT:
				if weather!=0:m=maxi(m,600)
		if _when(site,p,day,m,weather):
			return (Book.pick("今天","Today") if day==hero.day else Book.pick("明天","Tomorrow"))+" "+Book.clock(m)+"  ·  "+_where(site,1)
	return _timing(site)

func _blocked(world,point:Vector2) -> bool:
	if world.life.caller>=0 and world.life.bubble.has_point(point):return true
	for center in world.objects:
		if point.distance_to(center)<69:return true
	for id in world.neighbors:
		var foot:Vector2=world.person_pos(id)
		var h:float=world.actor_height(foot)
		if Rect2(foot-Vector2(h*.31,h),Vector2(h*.62,h+7)).has_point(point):return true
	return false

func draw(world):
	if not app or hero.classroom>=0 or (Book.inside and Book.area==HOME):return
	var site:int=Book.area
	var page:=_page(site)
	var branch:int=-1 if page.is_empty() else page[3]
	var t:float=world.elapsed
	var night:=smoothstep(1015.0,1210.0,hero.time) if not Book.inside else 0.0
	var cursor:Vector2=world.get_local_mouse_position()
	for part in 2:
		if not _present(site,part):continue
		var p:Vector2=SPOTS[site][part]
		var enabled:bool=page.is_empty() if not part else _ready_now(site)
		var hover:bool=world.active and Rect2(p-Vector2(32,32),Vector2(64,64)).has_point(cursor) and not _blocked(world,cursor)
		art.paint(world,p,site,part,branch,t,2,night)
		# One small glint per item. Amber for a new lead, mint when the reply
		# is ready. Nothing above the actor and speech layers.
		var phase:=fposmod((t+site*.31)*.53,1.0)
		if hover:
			for edge in [-1,1]:
				var x:float=p.x+edge*28
				world.draw_rect(Rect2(x,p.y-9,3,18),Color("fff9ce"))
				for d in [-1,1]:world.draw_line(Vector2(x,p.y+d*10),Vector2(x-edge*6,p.y+d*10),Color("fff9ce"),2)
		if (enabled or hover) and phase<.65:
			var k:=sin(phase*PI/.65)
			var glint:=p+Vector2(17,-21-roundf(5*phase))
			var color:=Color("98ffe1") if part else Color("ffdf69")
			world.draw_circle(glint,roundf(10*k),Color(color,.28*k))
			var arm:=roundi(6*k)
			world.draw_rect(Rect2(glint.x-arm,glint.y-1,2*arm+1,2),color)
			world.draw_rect(Rect2(glint.x-1,glint.y-arm,2,2*arm+1),Color(CREAM,k))

const CREAM=Color("fff8d9")

func tap(world,point:Vector2) -> bool:
	if not app or not world.active or world.busy:return false
	var site:int=Book.area
	for part in 2:
		if not _present(site,part):continue
		var p:Vector2=SPOTS[site][part]
		if not Rect2(p-Vector2(32,32),Vector2(64,64)).has_point(point):continue
		if _blocked(world,point):return false
		world.target=Vector2.INF
		Music.fx()
		_open(site,part)
		return true
	return false

func activities(stack):
	var row=app.flow(stack)
	var site:int=Book.area
	var part:=_live_part()
	if _present(site,part):
		var ready:=_ready_now(site) if part==1 else _page(site).is_empty()
		app.action(row,Book.pick("查看","Inspect")+" · "+_subject(site,part),_open.bind(site,part),ready)
	app.action(row,Book.pick("小物图鉴","Small wonders")+"  %d / 35"%_count(),journal)

func _line(parent,body:String,color:Color,pt:int=20):
	return app.text(parent,body,pt,color,true)

func _stamp(parent,site:int,part:int,branch:int,large:bool):
	var slot:=Control.new()
	slot.custom_minimum_size=Vector2(140,128) if large else Vector2(54,54)
	slot.mouse_filter=Control.MOUSE_FILTER_IGNORE
	parent.add_child(slot)
	slot.draw.connect(_paint_stamp.bind(slot,site,part,branch,large))

func _paint_stamp(slot:Control,site:int,part:int,branch:int,large:bool):
	var p:=(slot.size*.5).round()
	var card:=Rect2(p-slot.custom_minimum_size*.5,slot.custom_minimum_size)
	if large:
		slot.draw_rect(card,Color("ecd199"))
		slot.draw_rect(card.grow(-4),Color("fff9e4"))
		for i in 7:
			slot.draw_rect(Rect2(card.position+Vector2(4+19*i,1),Vector2(8,6)),app.PAPER)
			slot.draw_rect(Rect2(card.position+Vector2(4+19*i,121),Vector2(8,6)),app.PAPER)
	art.paint(slot,p,site,part,branch,0.0,5 if large else 2)

func _caption(page:Array,pos:int) -> String:
	var date:=Book.calendar(page[pos])
	return "%04d/%02d/%02d   %s   ·   %s   ·   %s"%[date.year,date.month,date.num,Book.clock(page[pos+1]),Book.word(app.db.grades[date.grade]),Book.word(app.db.skies[page[pos+2]])]

func _row(parent,gap:int=16) -> HBoxContainer:
	var line:=HBoxContainer.new()
	line.add_theme_constant_override("separation",gap)
	parent.add_child(line)
	return line

func _chapter(stack,site:int,part:int,page:Array):
	var tale:Array=Stories.TALES[site]
	var branch:int=-1 if page.is_empty() else page[3]
	var strip:=_row(stack,22)
	_stamp(strip,site,part,branch,true)
	var group=app.column(strip)
	var caption:=_subject(site,part)
	if page.size()>=4+part*3:caption+="   ·   "+_caption(page,part*4)
	else:caption+="   ·   "+_where(site,part)
	_line(group,caption,app.RED,21)
	if part==0:
		_line(group,Book.word(tale[2]),app.INK,22)
		if branch>=0:_line(group,Book.pick("我的选择","My choice")+"  ·  "+Book.word(tale[3+branch*2]),app.TEAL)
	elif page.size()==7:
		_line(group,Book.word(tale[4+branch*2]),app.INK,22)
	elif page.is_empty():
		_line(group,Book.pick("还有件东西跟它有关。先到这里看看。","Look for its companion first."),app.INK,22)
		_line(group,_hint(site),app.TEAL)
	else:
		_line(group,_hint(site),app.TEAL,22)
		_line(group,_timing(site),app.INK,19)

func _open(site:int,part:int):
	if not _present(site,part):return
	var page:=_page(site)
	var stack=app.panel(Book.place(site)+"   /   "+_subject(site,part),app.hud,998,500)
	if part==1 and page.size()==4:
		_line(stack,Book.pick("上回","Last time")+"  ·  "+_subject(site,0)+"  /  "+Book.word(Stories.TALES[site][3+page[3]*2]),app.TEAL)
	_chapter(stack,site,part,page)
	var token=[app.panel_root.get_instance_id(),hero,site,part,int(hero.day),int(hero.time)]
	if part==0 and page.is_empty():
		_line(stack,Book.pick("选一件事做，花 5 分钟。之后可以回来寻找后续。","Spend 5 minutes on one choice. Return later to see what changed."),app.TEAL)
		var row=app.flow(stack)
		for pick in 2:
			var button=app.action(row,Book.word(Stories.TALES[site][3+pick*2]),_commit.bind(token,pick),pick==0)
			button.disabled=hero.time+FIRST_COST>1439
		if hero.time+FIRST_COST>1439:_line(stack,Book.pick("夜深了，明天再来。","It's late. Come back tomorrow."),app.RED)
	elif part==1 and _ready_now(site):
		app.action(stack,Book.pick("仔细看看  ·  3 分钟","Take a closer look  ·  3 min"),_commit.bind(token,-1),true)
	elif part==0:
		_chapter(stack,site,1,page)
	app.action(stack,Book.pick("翻开小物图鉴","Open journal"),journal)

func _commit(token:Array,option:int):
	# A queued button event may outlive its panel or even its save slot.
	if not is_instance_valid(app.panel_root) or app.panel_root.get_instance_id()!=token[0] or not app.panel_root.is_inside_tree():return
	if not is_same(hero,token[1]) or token[4]!=hero.day or token[5]!=int(hero.time):return
	var site:int=token[2]
	var part:int=token[3]
	if not _present(site,part) or hero.get("school",{}).get("pending",-1)>=0:return
	var p:=_page(site)
	var cost:=FIRST_COST if part==0 else RETURN_COST
	if hero.time+cost>1439:return
	if part==0:
		if not p.is_empty() or option not in [0,1]:return
		if not hero.has("places"):hero.places=fresh()
		p=[int(hero.day),int(hero.time),Book.today.weather,option]
		hero.places.pages[str(site)]=p
	else:
		if not _ready_now(site) or option!=-1:return
		p.append_array([int(hero.day),int(hero.time),Book.today.weather])
	var score:=mini(1 if part==0 else 3,maxi(0,100-int(hero.mood)))
	hero.mood+=score
	var bonus:=part==1 and _count()%5==0
	if bonus:hero.study+=1
	Book.advance(cost)
	app.School.process_time()
	var saved:=Book.save()
	app.world.queue_redraw()
	Music.fx(1)
	if hero.school.pending>=0 or hero.time>=1439:
		app.hud()
		return
	var receipt:=Book.pick("记下了线索","Lead recorded") if not part else Book.pick("故事已收录","Story filed")
	if score>0:receipt+=Book.pick("   ·   心情 +%d","   ·   Mood +%d")%score
	if bonus:receipt+=Book.pick("   ·   集齐五篇，学业 +1","   ·   Five stories, Study +1")
	_read(site,app.hud,receipt,saved)

func _read(site:int,back:Callable,receipt:String="",saved:bool=true):
	var page:=_page(site)
	var stack=app.panel(Book.pick("小物图鉴","Small wonders")+"   /   "+Book.place(site),back,1080,623)
	if not saved:_line(stack,Book.pick("自动存档失败，请返回后手动存档。","Autosave failed. Please make a manual save."),app.RED)
	if receipt!="":_line(stack,receipt,app.TEAL,21)
	if page.is_empty():
		_line(stack,Book.pick("先在场景中找一件闪着金光的小物。","Look for a gold glint in the scene."),app.TEAL)
		_line(stack,_hint(site),app.INK,23)
	else:
		_chapter(stack,site,0,page)
		_chapter(stack,site,1,page)
	var row=app.flow(stack)
	var part:=0 if page.is_empty() else 1
	if page.size()<7:
		if _present(site,part):
			app.action(row,Book.pick("查看","Inspect")+" · "+_subject(site,part),_open.bind(site,part),true)
		elif site!=Book.area:
			var label:=Book.pick("前往","Go to") if Book.opened(site) else Book.pick("开放条件","Requirements")
			app.action(row,label+" · "+Book.place(site),app.change_area.bind(site))
		else:
			_line(stack,Book.pick("回到场景，按提示找到小物。也可从地点活动查看。","Return to the scene and follow the hint, or inspect it via Activities."),app.TEAL)
	if receipt!="":app.action(row,Book.pick("小物图鉴","Journal"),journal)
	app.action(row,Book.pick("回到场景","Return to scene"),app.hud)

func journal(filter:int=0,number:int=0):
	var done:=_count()
	var ready:int=0
	var entries:Array[int]=[]
	for site in SPOTS.size():
		var page:=_page(site)
		var available:=_ready_now(site)
		if available:ready+=1
		if filter==0 or (filter==1 and page.size()==4) or (filter==2 and available) or (filter==3 and page.size()==7):
			entries.append(site)
	var sizes:=[35,_pages().size()-done,ready,done]
	var pages:=maxi(1,ceili(entries.size()/float(PAGE_SIZE)))
	number=clampi(number,0,pages-1)
	var stack=app.panel(Book.pick("小物图鉴","Small wonders")+"     %d / 35"%done,app.hud,1134,663)
	var tabs=app.flow(stack)
	var names:=["全部","待重访","现在可找","已收录"] if not app.lang else ["All","Revisit","Ready now","Filed"]
	for k in 4:
		app.action(tabs,names[k]+"  %d"%sizes[k],journal.bind(k,0),filter==k)
	if pages>1:
		app.action(tabs,"◀",journal.bind(filter,number-1)).disabled=number==0
		app.text(tabs,"%d / %d"%[number+1,pages],19,app.INK).size_flags_vertical=Control.SIZE_SHRINK_CENTER
		app.action(tabs,"▶",journal.bind(filter,number+1)).disabled=number+1>=pages
	_line(stack,Book.pick("金光是新线索，青光是等你的后续。每收录五篇故事，学业 +1。","Gold marks a new lead. Mint marks a reply. Every five finished stories give +1 Study."),app.TEAL,19)
	if entries.is_empty():
		_line(stack,Book.pick("这页还空着。先在门外看看，或翻到「全部」找一条线索。","Nothing here yet. Look outside or select All for a lead."),app.INK,22)
	for i in range(number*PAGE_SIZE,mini(entries.size(),(number+1)*PAGE_SIZE)):
		var site:=entries[i]
		var page:=_page(site)
		var row:=_row(stack,12)
		var part:=1 if page.size()==7 else 0
		if page.is_empty():
			var stub=app.text(row,"%02d"%(site+1),22,app.TEAL)
			stub.custom_minimum_size=Vector2(54,54)
			stub.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
			stub.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
		else:_stamp(row,site,part,page[3],false)
		var title=app.action(row,Book.place(site),_read.bind(site,journal.bind(filter,number)),_ready_now(site))
		title.custom_minimum_size=Vector2(222,53)
		var body:=_hint(site)
		if not Book.opened(site) and page.is_empty():
			body=Book.pick("第 %d 天起，走访 %d 处后开放","From day %d after visiting %d places")%Book.milestones[Book.tier(site)]
		elif page.size()==7:body=_subject(site,0)+"   /   "+_subject(site,1)+"   ·   "+_caption(page,4)
		elif page.size()==4:body=_subject(site,1)+"   ·   "+body
		var line=_line(row,body,app.TEAL if _ready_now(site) else app.INK,19)
		line.size_flags_vertical=Control.SIZE_SHRINK_CENTER
