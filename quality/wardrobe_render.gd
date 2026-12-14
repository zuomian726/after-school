extends SceneTree

# Use the compatibility renderer, not --headless. Exercise the actual GPU
# paths used by the phone, fitting room and world. No save writes.
var failures:=0

func _initialize():
	if "--demo-test" not in OS.get_cmdline_user_args() or DisplayServer.get_name()=="headless":
		quit(1)
		return
	call_deferred("run")

func check(ok:bool,context:String):
	if ok:return
	failures+=1
	if failures<=10:push_error(context)

func run():
	var book=root.get_node("Book")
	book.reset()
	book.option("ai_dialogue",false)
	var app=load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	app.set_process(false)
	var rack=app.town.market.fitting
	rack.app=app
	var look=book.hero.look
	look.extra=0
	look.style=0
	look.pack=0
	look.skin=book.db.skin.size()-1
	look.shoes=0
	var images={}
	for line in 2:
		book.hero.gender=line
		look.long=line==0
		for batch in 10:
			rack._lookbook(line,app.hud,app.hud,batch)
			await process_frame
			RenderingServer.force_draw(false)
			var strip=app.ui.find_child("OutfitLine",true,false)
			var film:Image=strip.get_texture().get_image()
			for index in 10:
				var id=strip.get_child(index).garment
				var front=film.get_region(Rect2i(144*(index%5)+30,256*floori(index/5.0)+94,84,126))
				var digest=hash(front.get_data())
				check(not images.has(digest),"Matching outfits: %d and %d"%[id,images.get(digest,-1)])
				images[digest]=id
				check(front.get_pixel(43,23).a>.9,"Blank torso "+str(id))
			# Check a different slot each time. Art and palette are shared
			# but the fitting room and gallery use different viewport sizes.
			var n=strip.get_child(batch).garment
			var sample=film.get_region(Rect2i(144*(batch%5),256*floori(batch/5.0),144,256)).get_data()
			rack._show("garment",n,"",app.hud)
			look.garment=n
			var pose=app.world.hero_texture(0,0)
			await process_frame
			RenderingServer.force_draw(false)
			var atlas=app.ui.find_child("FittingMirror",true,false).get_texture().get_image()
			var view=atlas.get_region(Rect2i(18,0,144,256))
			if view.get_data()!=sample:
				var shown=Image.create_from_data(144,256,false,view.get_format(),sample)
				var count=0
				for x in 144:
					for y in 256:
						if shown.get_pixel(x,y)!=view.get_pixel(x,y):
							count+=1
							if count<=5:print("Diff ",n," ",Vector2i(x,y)," ",shown.get_pixel(x,y)," ",view.get_pixel(x,y))
				print("Pixels ",count)
				check(false,"Mirror changed outfit "+str(n))
			var area:Image=pose.atlas.get_image()
			check(atlas.get_data()==area.get_data(),"Worn outfit differs "+str(n))
			for side in 4:
				check(area.get_pixel(90,256*side+116).a>.92,"Blank facing "+str([n,side]))
	check(images.size()==200,"Expected 200 different rendered outfits")
	root.get_node("Music").silence()
	app.queue_free()
	await process_frame
	print("WARDROBE GPU ",images.size()," unique outfits, 20 mirrors, 80 directions, failures=",failures)
	quit(int(failures>0))
