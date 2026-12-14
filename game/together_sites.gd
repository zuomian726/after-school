extends RefCounted

const P=preload("res://game/build_projects.gd")
const Art=preload("res://game/build_art.gd")
const Rush=preload("res://game/build_rush.gd")
const Activities=preload("res://game/build_activities.gd")
const AREAS=P.AREAS
const TITLES=P.TITLES
const PHASE=[["待开工","Not started"],["在建","In progress"],["已建成","Ready"]]
var app
var hero:Dictionary:
	get:return Book.hero
var data:Dictionary:
	get:return hero.together
var build:Dictionary:
	get:return data.build

func setup(owner):
	app=owner

# Keep only durable choices and dates. A partially answered round never
# spends resources and can be abandoned without creating a save obligation.
static func fresh() -> Dictionary:
	return {"style":[0,0,0,0,0,0,0,0],"days":[-1,-1,-1,-1,-1,-1,-1,-1],
		"adopt":-1,"name":-1,"care":0,"sales":0,"best":0}

static func _number(v,low:int,high:int) -> bool:
	return v is int and v>=low and v<=high

static func valid(value) -> bool:
	if not value is Dictionary or value.size()!=7:return false
	for key in ["style","days"]:
		if not value.get(key) is Array or value[key].size()!=8:return false
	for i in 8:
		if not _number(value.style[i],0,0 if i in [2,6] else 2):return false
		if not _number(value.days[i],-1,100000):return false
	if not _number(value.get("adopt"),-1,1) or not _number(value.get("name"),-1,2):return false
	if not _number(value.get("care"),0,100001) or not _number(value.get("sales"),0,300003):return false
	if not _number(value.get("best"),0,3):return false
	if (value.adopt<0)!=(value.name<0):return false
	if value.adopt<0 and (value.care>0 or value.days[7]>=0):return false
	return true

func guide():
	return app.together

func button(parent:Node,title:String,callback:Callable,primary=false,key:int=0) -> Button:
	var owner=hero
	var day=hero.day
	var area=Book.area
	var control=app.action(parent,title,func():
		if not is_instance_valid(parent) or not parent.is_inside_tree():return
		if is_same(owner,hero) and hero.day==day and Book.area==area:callback.call()
	,primary)
	if key:app.town.hotkey(control,key)
	return control

func list_projects(stack):
	app.text(stack,Book.pick("共同建设","Community projects")+"    %d / 8"%data.sites.count(2),23,app.RED,true)
	var links=app.flow(stack)
	for i in 8:
		var stage=data.sites[i]
		var state=Book.word(PHASE[stage])
		if i in [2,6] and stage<2:state=Book.pick("主线","Story")
		var label=Book.word(TITLES[i])+"  ·  "+state
		var entry=button(links,label,guide().site.bind(i),stage==1)
		entry.tooltip_text=Book.place(AREAS[i])+"  ·  "+Book.word(P.USES[i])

func open(index:int):
	if index not in range(8):return
	if index in [2,6] and data.sites[index]!=2:
		guide().open_story(1 if index==2 else 2)
		return
	if Book.area!=AREAS[index]:
		guide().site(index)
		return
	if not data.has("build"):data.build=fresh()
	show_site(index)

func at(i:int,stage:int) -> bool:
	return i in range(8) and Book.area==AREAS[i] and data.sites[i]==stage

func show_site(i:int,notice:String=""):
	if not at(i,data.sites[i]):return
	var phase=data.sites[i]
	var body=app.panel(Book.word(TITLES[i])+"    ·    "+Book.word(PHASE[phase])+"    "+Book.clock(hero.time),guide().hub,1120,664)
	var top=app.town.row(body,22)
	var scene=Art.new()
	scene.setup(i,phase,build.style[i])
	top.add_child(scene)
	var side=app.column(top)
	var title=Book.word(P.USES[i])
	if build.style[i]:title=Book.word(P.PLANS[i][build.style[i]-1])+"   ·   "+title
	app.text(side,title,23,app.RED,true)
	app.text(side,Book.word(P.INTRO[i]),20,app.INK,true)
	app.text(side,Book.pick("体力 %d    心情 %d    现金 $%d","Energy %d    Mood %d    Cash $%d")%[hero.energy,hero.mood,hero.money],18,app.TEAL,true)
	if notice:app.text(body,notice,20,app.RED,true)
	if phase==0:
		app.text(body,Book.pick("和%s一起完成三道工序，再选场地方案。三步做完才扣体力和时间。","Complete three tasks with %s, then choose a design. Time and energy are charged after all three.")%Book.person(P.HOSTS[i]),21,app.INK,true)
		offer(body,i,Book.pick("一起动手","Start work"),_work.bind(i,0),20,4)
	elif phase==1:
		app.text(body,Book.pick("选择场地的最终样式。利用旧材料多花一点时间，购买新材料能更快完工。","Choose the final design. Reuse materials for free or buy new ones to finish sooner."),20,app.INK,true)
		for n in 2:
			offer(body,i,Book.word(P.PLANS[i][n]),_finish.bind(i,n+1),[35,15][n],3,n*8)
	else:
		Activities.new().show(self,body,i)
	app.arcade.decorate(body,i)

func reason(minutes:int,energy:int,cash:int=0) -> String:
	if hero.get("school",{}).get("pending",-1)>=0:return Book.pick("先去见老师。","See the teacher first.")
	if hero.time+minutes>1439:return Book.pick("今天剩余时间不足。","Too late today.")
	if hero.energy<energy:return Book.pick("先休息一下，体力不足。","Rest first. Low energy.")
	if hero.money<cash:return Book.pick("还差 $%d。","Short by $%d.")%(cash-hero.money)
	if cash>0 and hero.town.spent>1000000000-cash:return Book.pick("支出记录已满。","Spending log full.")
	return ""

func offer(parent:Node,i:int,label:String,callback:Callable,minutes:int,energy:int=0,cash:int=0,block:String=""):
	var row=app.town.row(parent)
	var why=block if block else reason(minutes,energy,cash)
	var entry=button(row,label,callback,not why)
	entry.disabled=not why.is_empty()
	var note=Book.pick("%d 分钟","%d min")%minutes
	if energy:note+=Book.pick("   体力 −%d","   Energy −%d")%energy
	if cash:note+="   −$%d"%cash
	if why:note+="   ·   "+why
	var detail=app.text(row,note,18,app.RED if why else app.TEAL,true)
	detail.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	entry.set_meta("project",i)

func charge(minutes:int,energy:int,cash:int=0) -> bool:
	if reason(minutes,energy,cash):return false
	if cash and not app.town.pay(cash):return false
	hero.energy-=energy
	return true

func save_result(i:int,minutes:int,notice:String):
	if app.town.finish(minutes):show_site(i,notice)

func friend(who:int,line:String):
	if who<25:
		hero.met[who]=true
		hero.bond[who]+=1
	else:hero.familiarity[who-25]+=1
	Book.remember(who,line)

func _work(i:int,step:int,miss=false,session:Dictionary={}):
	if not at(i,0) or not P.WORK.has(i) or step not in range(3):return
	var body=app.panel(Book.word(TITLES[i])+"    ·    %d / 3"%(step+1),open.bind(i),1040,580)
	var row=app.town.row(body,22)
	var scene=Art.new()
	scene.setup(i,0,0,step)
	row.add_child(scene)
	var side=app.column(row)
	app.text(side,Book.person(P.HOSTS[i]),23,app.RED,true)
	app.text(side,Book.word(P.WORK[i][step]),22,app.INK,true)
	if miss:app.text(side,Book.pick("这一步还得等等。再看看场地。","Save that step for later. Look again."),19,app.RED,true)
	var lane=Rush.add(body,6,session if session else Rush.fresh())
	var choices=app.town.row(body,12)
	for n in 3:
		var id=(n+i+int(hero.day)+1)%3
		var label=P.WORK[i][id][2+Book.locale]
		var entry=button(choices,("✓ " if id<step else "%d  "%(n+1))+label,_select.bind(i,step,id,lane),false,KEY_1+n)
		entry.disabled=id<step
		entry.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	app.text(body,Book.pick("点选下一步，或按 1 / 2 / 3。返回可重新开始。","Choose the next task or press 1 / 2 / 3. Go back to restart."),18,app.TEAL,true)

	app.arcade.decorate(body,i,lane.run.combo)

func _select(i:int,step:int,id:int,lane=null):
	if not at(i,0) or not P.WORK.has(i) or step not in range(3):return
	var run=Rush.fresh()
	if lane:
		if not is_instance_valid(lane) or not lane.live or not lane.is_inside_tree():return
		lane.finish(id==step)
		run=lane.run
	if id!=step:
		_work(i,step,true,run)
	elif step<2:
		_work(i,step+1,false,run)
	elif charge(20,4):
		data.sites[i]=1
		save_result(i,20,Book.pick("准备工作完成。现在可以选方案，也可以改天继续。","Prep complete. Pick a design now or come back another day.")+"    ★ %d    COMBO ×%d"%[run.score,run.peak])

func _finish(i:int,choice:int):
	if not at(i,1) or not P.PLANS.has(i) or choice not in [1,2]:return
	var minutes=35 if choice==1 else 15
	if not charge(minutes,3,0 if choice==1 else 8):return
	build.style[i]=choice
	data.sites[i]=2
	guide().built(i,choice)
	var memory=Book.pick("我们一起建成了","We built ")+Book.word(P.PLANS[i][choice-1])
	friend(P.HOSTS[i],memory)
	save_result(i,minutes,memory+"   ·   "+Book.pick("已收进相册","Added to album"))
