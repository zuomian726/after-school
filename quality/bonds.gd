extends SceneTree
const Travel=preload("res://quality/travel.gd")
var b
var app
var bonds
var greetings
var seen={}
func _initialize():
	if "--demo-test" not in OS.get_cmdline_user_args():
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://captures"))
	call_deferred("run")
func reset_on(d:int):
	b.reset()
	b.hero.welcome=true
	b.hero.guide=3
	b.hero.visited=range(35)
	b.rest(d)
	b.hero.time=940
	b.hero.hearts.fill(7)
	b.Feelings.migrate()
	b.hero.trust.fill(4)
	app.School.sync_day()
func check_saved():
	assert(b.save(3))
	var saved=b.read_save(b.path(3))
	assert(not saved.is_empty(),"read_save failed")
	assert(saved.circle==b.hero.circle)
	b.restore(saved)
func run():
	assert("--demo-test" in OS.get_cmdline_user_args())
	b=root.get_node("Book")
	b.locale=0
	app=load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	app.playing=true
	bonds=b.Bonds
	greetings=load("res://game/greetings.gd")
	reset_on(20)
	app.show_world()
	for who in 25:
		var sheet=load(app.Face.sheet_path(who))
		assert(sheet)
		var pixels=sheet.get_image()
		for mood in 12:
			var frame=app.Face.portrait(who,mood)
			assert(frame.atlas==sheet)
			var rect=Rect2i(frame.region)
			assert(Rect2i(Vector2i.ZERO,pixels.get_size()).encloses(rect))
			var img=pixels.get_region(rect)
			var sig=hash(img.get_data())
			assert(not seen.has(sig),"duplicate portrait")
			seen[sig]=true
		await process_frame
	print("25 x 12 DISTINCT EXPRESSION CROPS PASS")
	for who in 25:
		b.locale=who%2
		reset_on(20)
		app.chat(who)
		app.confession(who)
		app.partner(who,2)
		assert(not bonds.can_confess(who))
		b.rest(27)
		assert(bonds.can_confess(who))
		app.partner(who,0)
		assert(not bonds.can_confess(who))
		app.partner(who,1)
		assert(b.hero.partner==-1)
		app.outing(who)
		app.plan_meeting(who)
		assert(b.hero.circle.meeting.size()==3)
		app.plan_meeting((who+1)%25)
		assert(b.hero.circle.meeting[0]==who)
		check_saved()
		b.rest(28)
		b.hero.time=930
		assert(greetings.topic(who,7)=="planned")
		Travel.locate(app,who)
		assert(b.area==app.Moments[who][0])
		assert(who in app.world.neighbors,"not at meeting site "+str(who))
		b.hero.calls[str(who)]=[int(b.hero.time),b.area,"planned"]
		app.answer_invite(who)
		app.outing(who)
		app.hangout(who,-1,true)
		app.hangout(who,-1,true)
		assert(bonds.walking(who) and bonds.stats(who).friends==1 and bonds.stats(who).dates==0)
		assert(bonds.stats(who).gift==1)
		assert(not b.hero.circle.meeting)
		app.world.schedule.refresh()
		assert(app.world.schedule.current[who].area==b.area)
		check_saved()
		b.advance(46)
		assert(not bonds.walking(who))
		app.plan_meeting(who)
		app.cancel_meeting(who)
		assert(b.hero.trust[who]==4 and not b.hero.circle.meeting)
		app.plan_meeting(who)
		b.rest(30)
		assert(bonds.stats(who).late==29 and b.hero.trust[who]==3)
		assert(greetings.topic(who,7)=="amends")
		app.outing(who)
		app.talk_it_over(who,who%2)
		app.talk_it_over(who,who%2)
		assert(bonds.stats(who).late==-1 and b.hero.trust[who]==4)
		check_saved()
		reset_on(20)
		b.hero.friendOnly=true
		app.partner(who,1)
		assert(b.hero.partner==-1)
		b.hero.friendOnly=false
		app.partner(who,1)
		app.partner((who+1)%25,1)
		assert(bonds.active(who))
		app.hangout(who,3)
		Travel.arrive(app)
		assert(b.area==23 and b.inside and bonds.stats(who).family==1 and who in app.world.neighbors)
		b.rest(385)
		b.hero.time=960
		assert(bonds.anniversary(who))
		app.hangout(who,5)
		assert(app.wayfinder.walking and app.wayfinder.manual.area==19 and app.wayfinder.manual.room==-2)
		assert(app.wayfinder.manual.then.is_valid() and bonds.anniversary(who))
		Travel.arrive(app)
		assert(b.area==19 and not b.inside and bonds.stats(who).anniversary==b.hero.day)
		assert(not bonds.anniversary(who))
		b.rest(b.db.graduation+2)
		b.hero.future=1
		app.hangout(who,9+who%2)
		Travel.arrive(app)
		assert(b.area==(23 if who%2==0 else 31) and b.inside==(who%2==0))
		assert(bonds.stats(who).future==who%2+1)
		app.part_ways(who)
		app.partner(who,0)
		app.talk_it_over(who,2)
		assert(b.hero.platonic[who] and b.hero.partner==-1 and bonds.stats(who).reunited==1)
		app.history(who)
		check_saved()
		await process_frame
	print("25 FRIEND ROUTES + MEET + CANCEL + MISS + AMENDS + 25 PARTNER ROUTES + FAMILY + ANNIVERSARY + SPLIT + POSTGRAD PASS")
	for invalid in [{"meeting":[0,1,39]},{"meeting":[26,10,4]},{"people":{"0":{"gift":7}}},{"walk":[-1,800,0,-2]},{"log":[[2,23,-1,0]]}]:
		var data=bonds.fresh()
		data.merge(invalid,true)
		assert(not bonds.validate(data))
	print("RELATION SAVE MIGRATION + CORRUPTION PASS")
	app.title()
	root.get_node("Music").silence()
	await create_timer(.65).timeout
	quit()
