extends SceneTree

var app
var book
var world
var doors

func _initialize():
	if "--demo-test" not in OS.get_cmdline_user_args():
		quit(1)
		return
	call_deferred("run")

func verify():
	assert(world.source.size.x>=540 and world.source.size.y>=300)
	assert(Rect2(Vector2.ZERO,world.backdrop.get_size()).encloses(world.source))
	assert(book.pos.is_equal_approx(world.restrict(book.pos)))
	var seen=[]
	for item in doors.signs:
		var button=item.button
		assert(button.is_visible_in_tree() and button.text!="")
		var bounds=button.get_global_rect()
		assert(Rect2(0,0,1280,720).encloses(bounds))
		assert(world.to_global(item.point).distance_to(bounds.get_center())<200)
		for rect in seen:assert(not rect.intersects(bounds))
		seen.append(bounds)
		assert(item.feet.is_equal_approx(world.restrict(item.feet)))
	assert(world.landscapes.warm.size()<=3)
	assert(world.landscapes.pending.size()<=2)

func ready_to_tap():
	while app.has_node("DoorTransition"):
		await process_frame

func follow():
	for frame in 440:
		if not app.wayfinder.walking:return
		if app.has_node("DoorTransition"):await ready_to_tap()
		world._process(.04)
		if frame%4==0:app.wayfinder.update()
	assert(false,"Door approach stalled at "+str([book.area,book.pos,world.target]))

func click(point:Vector2):
	var event=InputEventMouseButton.new()
	event.button_index=MOUSE_BUTTON_LEFT
	event.position=point
	event.global_position=point
	event.pressed=true
	root.push_input(event,true)
	event.pressed=false
	root.push_input(event,true)

func run():
	book=root.get_node("Book")
	book.reset()
	book.rest(19)
	book.hero.guide=0
	book.hero.visited=range(35)
	app=load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	app.School.sync_day()
	world=app.world
	doors=world.passages
	for lang in 2:
		book.locale=lang
		book.settings.set_value("options","stick",bool(lang))
		for area in 35:
			book.enter(area,false,Vector2(469,568))
			app.show_world()
			verify()
			assert(doors.signs.size()==1)
			if lang:doors.signs[0].button.pressed.emit()
			else:click(world.to_global(doors.outside(area)))
			await follow()
			assert(book.inside and book.area==area,str([area,world.to_global(doors.outside(area)),app.screen]))
			verify()
			if area==23:
				assert(app.has_node("DoorTransition"),"Missing arrival veil")
				click(Vector2(652,672))
				assert(book.inside,"Transfer event leaked through the door")
			await ready_to_tap()
			assert(doors.nearby()==0)
			if area==23:
				assert(book.hero.house.floor==1)
				for floor_id in [0,1]:
					click(doors.signs[1].point if floor_id==0 else Vector2(1026,598))
					await follow()
					assert(book.hero.house.floor==floor_id and doors.nearby()==1)
					await ready_to_tap()
					verify()
				book.pos=doors.signs[0].feet
			elif area==17:
				assert(doors.signs.size()==3)
				for section in 5:
					app.classroom(section)
					await follow()
					verify()
					assert(doors.nearby()==0)
					app.interact()
					assert(book.hero.classroom==-1 and doors.nearby()==2)
				book.pos=doors.signs[0].feet
			await ready_to_tap()
			if lang:click(doors.signs[0].point)
			else:
				world.life.caller=0
				app.interact()
			assert(not book.inside and book.area==area and doors.nearby()==0)
			assert(world.direction==0)
			await ready_to_tap()
			await process_frame
	print("70 DOOR ROUND TRIPS + STAIRS + 10 CLASSROOMS PASS")
	await create_timer(.39).timeout
	app._notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
