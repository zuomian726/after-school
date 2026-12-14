extends RefCounted

# Explicit packaged smoke test. Normal launches never enter a test slot.
static func run(app):
	var tree=app.get_tree()
	await tree.process_frame
	if app.screen!="title" or Book.db.people.size()!=25 or Book.db.townsfolk.size()!=60 or app.encounters.rows.size()!=500:
		tree.quit(1)
		return
	app.cutscene(0)
	await tree.process_frame
	app.enroll()
	await tree.process_frame
	Book.move_in()
	app.playing=true
	app.school_start()
	if not Book.inside or Book.area!=23 or Book.hero.house.floor!=0 or Book.hero.time!=420:
		tree.quit(3)
		return
	app.home_floor(1)
	app.leave_room()
	app.change_area(17)
	if not app.wayfinder.walking or Book.area!=23 or app.wayfinder.trail.is_empty() or Book.hero.dispute.hp!=100:
		tree.quit(4)
		return
	await tree.process_frame
	app.wayfinder.cancel()
	app.hud()
	app.town_map()
	await tree.process_frame
	app.hud()
	app.phone()
	await tree.process_frame
	app.hud()
	app.chat(7)
	await tree.process_frame
	if app.speech.text.is_empty() or Book.read_save(Book.path(0)).is_empty():
		tree.quit(2)
		return
	print("PACKAGE PASS ",Book.db.people.size()," ",Book.db.townsfolk.size()," ",app.screen)
	app._notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
