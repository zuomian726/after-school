extends RefCounted

# navigation.gd 逐帧验证行走。旧用例只跳过路程，目标来自实际请求，
# 通过导航器自己的终点步骤清理路线并交还到达回调。
static func arrive(app):
	var nav=app.wayfinder
	if not nav.walking:
		assert(nav.manual.is_empty())
		return # 已经站在目标范围内时，go() 可以同步结束。
	var book=app.get_node("/root/Book")
	var world=app.world
	var goal=nav.manual.duplicate()
	assert("--demo-test" in OS.get_cmdline_user_args() and book.path(0).begins_with("user://qa_"))
	assert(not goal.is_empty() and is_same(nav.owner,book.hero) and nav.day==book.hero.day)
	assert(book.opened(goal.area) and goal.room in range(-2,5),str(goal))
	assert(not nav.Atlas.route(book.area,goal.area).is_empty(),str(goal))
	if goal.room>=0:
		assert(goal.area==17)
		book.enter(17,true,Vector2(953,431))
		app.classroom(goal.room)
	else:
		var indoor=goal.room==-1
		book.enter(goal.area,indoor,Vector2(652,582) if indoor else world.passages.return_to(goal.area))
		if indoor and goal.area==23:book.hero.house.floor=goal.floor
		app.show_world()
	assert(app.screen=="world" and nav.walking and nav.current==goal,str(goal))
	var step=nav._step(goal)
	assert(step and step[1]=="end" and step[0].is_finite(),str([goal,step]))
	book.pos=step[0]
	world.avenue.follow(world)
	nav._next(step)
	assert(not nav.walking and nav.manual.is_empty() and not world.target.is_finite() and world.route.is_empty())

static func street(app,area:int):
	var book=app.get_node("/root/Book")
	var origin=book.area
	app.change_area(area)
	var nav=app.wayfinder
	assert(book.area==origin and app.screen=="world")
	if nav.walking:
		assert(nav.manual.area==area and nav.manual.room==-2 and nav.manual.who==-1)
	else:
		assert(origin==area and not book.inside)
	arrive(app)
	assert(book.area==area and not book.inside and book.hero.classroom==-1)
	assert(book.pos.distance_to(app.world.passages.return_to(area))<=29)

static func locate(app,who:int):
	var book=app.get_node("/root/Book")
	var expected=app.planner.person_now(who)
	var origin=book.area
	assert(expected.room>=-2)
	app.locate(who)
	var nav=app.wayfinder
	assert(book.area==origin and app.screen=="world")
	if nav.walking:
		assert(nav.manual.who==who and nav.manual.area==expected.area and nav.manual.room==expected.room)
	arrive(app)
	assert(book.area==expected.area and (book.hero.classroom if book.inside else -2)==expected.room)
	assert(who in app.world.neighbors,"找不到目标人物 "+str(who))
	assert(book.pos.distance_to(app.world.restrict(app.world.person_pos(who)))<=90)
