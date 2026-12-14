extends SceneTree

func _initialize():
	if "--demo-test" not in OS.get_cmdline_user_args():
		quit(1)
		return
	call_deferred("run")

func run():
	var b=root.get_node("Book")
	b.reset()
	b.move_in()
	b.option("stick",true)
	var a=load("res://scenes/main.tscn").instantiate()
	root.add_child(a)
	a.playing=true
	a.school_start()
	var w=a.world
	assert(b.area==23 and b.inside and b.hero.time==420)
	w.point_to(a.street_life.BOX)
	assert(b.hero.props.unpacked==1)
	a.home_floor(1)
	a.leave_room()
	a.street_life._path()
	for i in 345:w._process(.016)
	assert(b.area==23 and b.pos.is_equal_approx(Vector2(640,1100)),str(b.pos))
	for t in a.street_life.targets:
		if t[0]==5:
			assert(a.street_life.tap(t[1]))
			break
	for i in 151:w._process(.016)
	var who=a.street_life.carried()
	assert(who>=0)
	var initial=b.hero.hearts[who]
	b.enter(a.visits.district(who),false,Vector2(1490,1118))
	a.show_world()
	var at=b.pos
	var record=b.parse_save(b.snapshot())
	assert(not record.is_empty())
	b.restore(record)
	a.school_start()
	assert(b.pos.is_equal_approx(at) and a.street_life.carried()==who)
	a.visits.door(who)
	a.street_life.deliver(who,false)
	a.street_life.deliver(who,false)
	assert(b.hero.hearts[who]==initial+1 and a.street_life.carried()==-1)
	assert(b.hero.props.letters==1 and b.hero.notes[str(who)].size()>=1)
	print("AVENUE PASS new home + park walk + letter + reload + one delivery")
	var area_id=b.area
	a.street_life.approach(1)
	for i in 260:w._process(.05)
	assert(b.hero.house.water)
	a.street_life.approach(10)
	for i in 115:w._process(.05)
	assert(a.street_life.bank.growth()==1 and not b.hero.house.water)
	var flowers=b.hero.house.items[8]
	b.restore(b.parse_save(b.snapshot()))
	b.rest(1)
	b.enter(area_id,false,Vector2(390,1189))
	a.School.sync_day()
	a.show_world()
	assert(a.street_life.bank.growth()==2)
	a.street_life._open(10)
	assert(b.hero.house.items[8]==flowers+1 and a.street_life.bank.growth()==0)
	a.street_life.approach(11)
	for i in 132:w._process(.05)
	assert(b.hero.props.koi==1)
	print("AVENUE PASS fountain to seedlings + save + next-day harvest + koi")
	b.reset()
	b.move_in()
	a.school_start()
	a.home_floor(1)
	a.breakfast()
	a.leave_room()
	b.hero.trust[9]=1
	w.life.next_call=INF
	w.commute.toggle(w)
	var hello=false
	for step in 1150:
		if step%10==0:b.advance(.25)
		w._process(.05)
		if w.commute.speaker==9 and w.commute.said.contains(b.hero.name):hello=true
		if not w.target.is_finite() and not w.commute.guided:break
	assert(hello,str([w.commute.waved,b.hero.time]))
	assert(b.area==17 and w.passages.nearby()==0,str([b.area,b.pos,w.target]))
	b.hero.time=1061
	b.enter(23,false,Vector2(862,554))
	a.show_world()
	a.street_life._open(12)
	assert(b.hero.props.get("white_bird")==1)
	b.restore(b.parse_save(b.snapshot()))
	b.enter(24,false,Vector2(448,1073))
	a.school_start()
	a.street_life._open(13)
	assert(b.hero.props.feathers==1)
	print("AVENUE PASS home to school + trusted greeting + hidden encounter + reload")
	b.rest(19)
	b.hero.visited=range(35)
	a.School.sync_day()
	var crossed=0
	for area in 35:
		if area%7==6:continue
		for lane in [538,1110]:
			b.enter(area,false,Vector2(1919.8,lane))
			a.show_world()
			var pad=a.ui.get_node("TownStick")
			var screen=w.to_global(b.pos)
			w.analog=Vector2.RIGHT*.52
			w._process(.016)
			assert(b.area==area+1 and b.pos.x<0 and b.pos.y==lane, str([area,b.area,b.pos]))
			assert(w.to_global(b.pos).distance_to(screen)<2 and w.analog.x>0)
			assert(a.ui.get_node("TownStick")==pad)
			w.analog=Vector2.LEFT*.52
			w._process(.024)
			assert(b.area==area and b.pos.x>1900)
			assert(w.to_global(b.pos).distance_to(screen)<2 and w.analog.x<0)
			assert(a.ui.get_node("TownStick")==pad)
			crossed+=2
		await process_frame
	assert(crossed==120)
	print("AVENUE PASS 120 continuous crossings + camera + touch")
	for area in 28:
		b.enter(area,false,Vector2(640,1799.6))
		a.show_world()
		var pad=a.ui.get_node("TownStick")
		var screen=w.to_global(b.pos)
		w.analog=Vector2.DOWN*.54
		w._process(.016)
		assert(b.area==area+7 and b.pos.y<0 and a.ui.get_node("TownStick")==pad)
		assert(w.to_global(b.pos).distance_to(screen)<2)
		assert(b.parse_save(b.snapshot()))
		w.analog=Vector2.UP*.54
		w._process(.024)
		assert(b.area==area and b.pos.y>1700 and w.analog.y<0)
		assert(b.parse_save(b.snapshot()))
		await process_frame
	print("AVENUE PASS 56 vertical crossings + save both banks")
	for pair in [[23,24],[24,17],[17,24],[24,23],[23,30],[30,23],[16,17],[17,18],[17,16],[10,17]]:
		b.enter(pair[0],false,Vector2(640,554))
		a.show_world()
		w.walk_to_block(pair[1])
		for i in 720:
			w._process(.05)
			if not w.target.is_finite():break
		assert(b.area==pair[1] and b.pos.distance_to(Vector2(640,555))<15,str([pair,b.area,b.pos,w.target,w.route]))
		await process_frame
	print("AVENUE PASS 10 signpost walks")
	root.get_node("Music").silence()
	a.playing=false
	a.queue_free()
	await create_timer(.4).timeout
	quit()
