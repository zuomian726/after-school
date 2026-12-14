extends SceneTree

const Gait=preload("res://game/gait.gd")
var app

func _initialize():
	if "--demo-test" not in OS.get_cmdline_user_args():
		quit(1)
		return
	call_deferred("run")

func option(label):
	for button in app.ui.find_children("*","Button",true,false):
		if button.text==label:return button
	return null

func run():
	var b=root.get_node("Book")
	b.reset()
	app=load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	for lang in [1,0]:
		b.locale=lang
		b.reset()
		app.enroll()
		await process_frame
		for item in 4:
			var outfits=["校园款","连帽衫","针织背心","棒球夹克"] if lang==0 else ["Classic","Hoodie","Sweater vest","Varsity"]
			option(outfits[item]).pressed.emit()
			assert(b.hero.look.garment==item and item in b.hero.wardrobe.garment)
		var girl=option(["女孩","Girl"][lang])
		var boy=option(["男孩","Boy"][lang])
		assert(girl and boy and not option(["其他","Other"][lang]))
		assert(b.hero.gender==0 and b.hero.look.long)
		boy.pressed.emit()
		assert(b.hero.gender==1 and not b.hero.look.long)
		girl.pressed.emit()
		assert(b.hero.gender==0 and b.hero.look.long)
		option(["短发","Short"][lang]).pressed.emit()
		boy.pressed.emit()
		girl.pressed.emit()
		assert(not b.hero.look.long)
	for id in [2,1,0]:
		b.hero.gender=id
		var save=b.parse_save(b.snapshot())
		assert(save)
		b.restore(save)
		assert(b.hero.gender==id and not b.hero.look.long)
	var valid=b.parse_save(b.snapshot())
	assert(valid.look.garment==3 and valid.wardrobe.garment==[0,1,2,3])
	for pair in [["garment",4],["shoes",-1],["pack","0"]]:
		var bad=valid.duplicate(true)
		bad.look[pair[0]]=pair[1]
		assert(b.parse_save(JSON.stringify(bad)).is_empty())
	for value in [[0,0],[0,4],["0"],[1]]:
		var bad=valid.duplicate(true)
		bad.wardrobe.pack=value
		assert(b.parse_save(JSON.stringify(bad)).is_empty())
	var phase=-1.0
	for rate in [30,60,120]:
		var g=Gait.new()
		var contacts=0
		for frame in rate*2:
			if g.advance(Vector2.RIGHT*206/rate,1.0/rate,114):contacts+=1
		assert(contacts==7 and g.direction(0)==2)
		assert(phase<0 or absf(phase-g.phase)<.001)
		phase=g.phase
		g.advance(Vector2.LEFT*3,1.0/rate,114,true)
		assert(g.direction(2)==3)
		for frame in rate:g.advance(Vector2.ZERO,1.0/rate,114)
		assert(g.weight==0 and g.rise()==0 and not g.walking)
	for who in 88:
		var g=Gait.new(who)
		var steps=0
		var side=0
		for frame in 120:
			if g.advance(Vector2.RIGHT*1.6,1.0/60,142):
				steps+=1
				var landing=1 if g.phase<.5 else -1
				assert(side!=landing and g.foot(landing).y==0)
				side=landing
		assert(steps>=4)
		# Exercise every directional crop, including the resident / peer
		# interleave, side-to-side reversal, turns and pause after landing.
		for facing in [2,3,1,0,2]:
			var axis=[Vector2.DOWN,Vector2.UP,Vector2.RIGHT,Vector2.LEFT][facing]
			for frame in 15:
				g.advance(axis*1.65,1.0/60,132)
				g.orient(1.0/60,false)
			assert(g.facing==facing)
			if facing==0:continue
			var pose=app.world.directions.get_pose(who,g.facing)
			var sheet=app.world.directions.sheet(who,g.facing)
			assert(pose[0]>=0 and pose[1]>=0 and pose[2]>50 and pose[3]>130)
			assert(pose[0]+pose[2]<=sheet.get_width() and pose[1]+pose[3]<=sheet.get_height())
			assert(pose[4]>0 and pose[4]<pose[2])
		for i in 12:
			g.advance(Vector2.ZERO,1.0/60,132)
			g.orient(1.0/60,false)
		assert(g.facing==2 and g.weight==0)
		g.orient(0,true)
		assert(g.facing==0)
	print("DIRECTION PASS · 88 actors · right, left, back, front, pause and talk")
	app.playing=true
	b.hero.welcome=true
	b.enter(23,true,Vector2(71,568))
	b.hero.house.floor=1
	app.school_start()
	var w=app.world
	w.analog=Vector2.LEFT*.6
	for i in 16:w._process(1.0/60)
	assert(not w.moving and not w.gait.walking and w.gait.weight==0 and b.pos.x==71)
	w.analog=Vector2.RIGHT*.6
	for i in 16:w._process(1.0/60)
	assert(w.moving and w.gait.walking and w.gait.run==0 and w.direction==2)
	w.analog=Vector2.RIGHT
	for i in 16:w._process(1.0/60)
	assert(w.gait.run==1)
	w.analog=Vector2.ZERO
	for i in 16:w._process(1.0/60)
	assert(not w.moving and w.gait.weight==0)
	for axis in [Vector2.RIGHT,Vector2.LEFT,Vector2.UP,Vector2.DOWN]:
		w.analog=axis*.67
		for i in 12:w._process(1.0/60)
		assert(w.moving and [Vector2.DOWN,Vector2.UP,Vector2.RIGHT,Vector2.LEFT][w.direction]==axis)
	w.analog=Vector2.ZERO
	print("GAIT AND ENROLLMENT PASS · 30/60/120 Hz · 88 NPCs · wall, walk, run, stop · both languages · legacy saves")
	w.active=false
	await create_timer(.5).timeout
	app._notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
