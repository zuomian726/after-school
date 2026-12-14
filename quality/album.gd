extends SceneTree

var app
var book
var returned:=0

func _initialize():
	if "--demo-test" not in OS.get_cmdline_user_args():
		quit(1)
		return
	call_deferred("run")

func back():
	returned+=1
	app.yearbook()

func press(title:String):
	for b in app.ui.find_children("*","Button",true,false):
		if b.text==title and not b.disabled:
			b.pressed.emit()
			return
	assert(false,"Missing button "+title)

func run():
	book=root.get_node("Book")
	book.typeface=load("res://art/NotoSansCJKsc-Medium.otf")
	book.reset()
	var album=load("res://game/together_album.gd")
	app=load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	app.School.sync_day()
	var h=book.hero
	h.erase("together")
	assert(album.pages(app).is_empty())
	app.years.shared_album(back)
	await process_frame
	assert(app.ui.find_child("SharedAlbum",true,false))
	album.play(app,back)
	assert(returned==1 and not app.ui.has_node("GraduationFilm"))
	h.skills[2]=1
	album.play(app,back)
	assert(app.ui.has_node("GraduationFilm"))
	app.back_action.call()
	assert(returned==2)
	h.together=book.Together.fresh(0)
	h.day=book.db.graduation
	book.today=book.calendar(h.day)
	app.School.sync_day()
	h.together.album=[[1,2,0,0],[2,0,0,1],[3,1,2,1],[4,0,1,4],[6,0,2,2],[7,2,1,2],[8,0,1,3]]
	h.together.sites[2]=2
	for i in 3:
		h.together.stories[i].stage=4
		h.together.stories[i].outcome=[1,3,2][i]
	h.together.stories[1].late=true
	h.circle.log=[[5,0,3,19],[6,0,4,17]]
	h.field.done[1]=4
	h.matchDay[2]=3
	h.results[2]=2
	h.matches=1
	var rows=album.pages(app)
	assert(rows.size()==11)
	assert(rows[0].kind=="coop" and rows[0].choice==0)
	assert(rows[-1].choice==3 and rows[-1].note.contains("第二扇窗"))
	assert(rows.filter(func(p):return p.kind=="story" and p.choice==4).size()==1)
	assert(rows.filter(func(p):return p.kind=="repair" and p.text.contains("失约")).size()==1)
	for i in range(1,rows.size()):assert(rows[i].day>=rows[i-1].day)
	app.years._choose_future(1)
	await process_frame
	assert(h.future==1 and h.years.ending and app.ui.has_node("GraduationFilm"))
	var snapshot=h.duplicate(true)
	var film=app.ui.get_node("GraduationFilm")
	film.toggle_pause()
	var hold=film.age
	film._process(9)
	assert(film.age==hold)
	film.toggle_pause()
	film.advance()
	await process_frame
	press("跳过短片")
	assert(not app.ui.has_node("GraduationFilm"))
	app.years.graduate()
	assert(not app.ui.has_node("GraduationFilm"))
	for lang in 2:
		book.locale=lang
		app.years.shared_album(back)
		await process_frame
		press(["上一页","Previous"][lang])
		await process_frame
		press(["下一页","Next"][lang])
		press(["重放毕业短片","Replay graduation"][lang])
		film=app.ui.get_node("GraduationFilm")
		assert(film.frames.size()>=7)
		for shot in film.frames.size():
			await process_frame
			assert(film.index==shot and film.caption.get_combined_minimum_size().y<87)
			film._process(film.duration)
		await process_frame
		assert(app.ui.find_child("SharedAlbum",true,false))
		app.back_action.call()
		assert(h==snapshot)
	assert(returned==4)
	app.title()
	root.get_node("Music").silence()
	await create_timer(.3).timeout
	print("ALBUM PASS")
	quit()
