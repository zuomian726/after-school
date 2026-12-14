extends RefCounted
const School=preload("res://game/school.gd")
const Home=preload("res://game/home.gd")
const FEET=Vector2(776,475)
var app
var chart:Control
var patient:Dictionary

func setup(host):
	app=host

func visit():
	app.wayfinder.to_point(17,-1,FEET,Book.pick("医务室","School nurse"),open)

func open():
	if not app.decor.hall() or Book.pos.distance_to(FEET)>90:
		visit()
		return
	_show(false)

func admit():
	if Book.hero.dispute.hp>0:return
	if is_same(patient,Book.hero) and is_instance_valid(chart) and chart.is_inside_tree():return
	app.wayfinder.cancel()
	Book.enter(17,true,FEET)
	app.world.load_area()
	Book.save()
	_show(true)

func _show(emergency:bool):
	patient=Book.hero
	chart=app.panel(Book.pick("校医务室","School infirmary")+"    ·    HP %d / 100"%patient.dispute.hp,Callable() if emergency else app.hud,950,556)
	app.decor.canvas(chart,Vector2(896,280),_ward)
	var line=Book.pick("校医把窗帘拉上了。「我给家里打过电话了。先回去睡一小时，其他事等你醒了再说。」","The nurse draws the curtains. “I called home. Get an hour of sleep. Everything else can wait.”")
	if not emergency:
		line=Book.pick("「窗边那张床空着。要不要躺会儿？我帮你看着钟。」","“The bed by the window is free. Want to rest? I’ll keep an eye on the clock.”") if patient.dispute.hp<100 else Book.pick("「今天气色不错。门边有水，带一杯再走吧。」","“Looking well today. Help yourself to a glass of water by the door.”")
	app.text(chart,line,21,app.INK,true)
	if emergency:
		app.action(chart,Book.pick("回家休息 1 小时","Rest at home for 1 hour"),_recover.bind(true),true).name="RestAtHome"
	elif patient.dispute.hp<100 and patient.time<=1419:
		app.action(chart,Book.pick("休息 20 分钟    +35 HP","Rest 20 min    +35 HP"),_recover.bind(false),true)
	Music.cue(&"page")

func _recover(home:bool):
	if not is_same(patient,Book.hero) or not is_instance_valid(chart) or not chart.is_inside_tree():return
	chart=null
	if home:
		Book.enter(23,true,Home.FEET[0])
		patient.dispute.hp=100
		var later=patient.time+60
		if later>=1440:
			Book.advance(1440)
			School.process_time()
			Book.rest(patient.day+1)
			patient.time=later-1440
		else:Book.advance(60)
	else:
		patient.dispute.hp=mini(100,patient.dispute.hp+35)
		Book.advance(20)
	School.process_time()
	Book.save()
	app.show_world()

# Native 224×70 pixel vignette. Keep silhouettes on integer pixel boundaries.
func _ward(c):
	c.draw_set_transform(Vector2.ZERO,0,Vector2(4,4))
	var box=func(x,y,w,h,col):c.draw_rect(Rect2(x,y,w,h),Color(col))
	var ink="503848"
	box.call(0,0,224,70,ink)
	box.call(1,1,222,53,"f6e7c6")
	box.call(1,37,222,16,"98c7b5")
	for x in range(2,221,5):box.call(x,37,1,16,"75ab9e")
	box.call(1,35,222,3,"986758")
	box.call(1,35,222,1,"e2a377")
	for y in [53,57,62,67]:
		box.call(1,y,222,mini(5,69-y),"dba16e")
		box.call(1,y,222,1,"aa6f54")
		for x in range(9+y%3*20,219,58):box.call(x,y,1,mini(5,69-y),"ae7258")
	box.call(20,3,83,36,"93534a")
	box.call(22,5,79,32,"a9dcdf")
	for pos in [[28,10],[62,16],[85,8]]:
		box.call(pos[0],pos[1],14,2,"fff3cd")
		box.call(pos[0]+4,pos[1]-2,6,2,"fff3cd")
	for x in range(22,98,4):
		var y=20+(x*7)%9
		box.call(x,y,6,37-y,"d66c43")
		box.call(x,y,5,4,"ffbe55")
		box.call(x+1,y+5,2,2,"a7453c")
	for x in [22,48,74,99]:box.call(x,5,2,32,"ffefcf")
	box.call(22,18,79,2,"ffefcf")
	box.call(16,38,90,2,"bd7859")
	for x in [12,95]:
		for stripe in 5:
			box.call(x+stripe*3,3,3,41+stripe%2,["41777d","6ab8af","96cebb"][stripe%3])
		box.call(x,27,15,3,"ffce72")
	box.call(135,6,23,23,"b37b5e")
	box.call(136,7,21,21,"fff8dc")
	box.call(144,10,5,15,"35817d")
	box.call(139,15,15,5,"35817d")
	box.call(169,8,46,51,ink)
	box.call(171,10,42,47,"b57455")
	for y in [11,24]:
		box.call(172,y,40,11,"805147")
		for j in 5:
			var x=174+j*7
			box.call(x+1,y+2+j%2,3,2,"f4bd72")
			box.call(x,y+4,5,6,["d69e6b","7ab7b6","f1e4bb"][j%3])
			box.call(x+1,y+5,4,3,"fffae4")
	for y in [37,47]:
		box.call(172,y,40,9,"e4a973")
		box.call(188,y+3,9,2,ink)
	for x in [31,118]:
		box.call(x,50,4,12,ink)
		box.call(x+1,50,2,9,"84b3b6")
	box.call(27,32,5,26,ink)
	box.call(28,33,3,24,"fff6d6")
	box.call(30,43,95,13,ink)
	box.call(31,44,93,7,"fffde5")
	box.call(32,51,91,3,"91b7b3")
	box.call(35,38,23,6,"c6d9ce")
	box.call(37,37,19,6,"fffceb")
	box.call(58,41,61,14,"3b7782")
	box.call(60,42,56,10,"74b8be")
	box.call(60,42,56,3,"a9dfd3")
	for x in [64,68,108,112]:box.call(x,42,2,11,"f5e6c0")
	box.call(119,38,6,19,ink)
	box.call(120,39,4,16,"f7edc7")
	box.call(133,43,25,16,ink)
	box.call(134,44,23,13,"be795a")
	box.call(135,45,21,5,"f5b974")
	box.call(144,47,4,1,ink)
	box.call(138,38,8,5,"f5f2dc")
	for i in 3:box.call(138+i*3,34+i,3,5,["64996f","378375","87b26b"][i])
	box.call(149,38,5,5,"91ced8")
	box.call(149,37,5,1,"fff8e4")
	c.draw_set_transform(Vector2.ZERO)
