extends SceneTree

# Run on an isolated copy with --script quality/complexion.gd -- --demo-test.
# Headless checks bindings. With a renderer, also verify the actual atlas.
var book
var world
var card
var failures:=0
var rendered:=0

func _initialize():
	if "--demo-test" not in OS.get_cmdline_user_args():
		quit(1)
		return
	call_deferred("run")

func check(ok:bool,reason:String):
	if ok:return
	failures+=1
	if failures<=8:push_error(reason)

func average(image:Image,x:int,y:int,dx:=3,dy:=3) -> Color:
	var total:=Color(0,0,0,0)
	for u in range(x,x+dx):
		for v in range(y,y+dy):total+=image.get_pixel(u,v)
	return total/float(dx*dy)

func samples(image:Image) -> Array:
	# Cheek, neck, right profile, both front fists, rear, left profile,
	# closed lid, then hair, jacket, trousers and shoe.
	return [average(image,84,65),average(image,88,86),average(image,101,577),
		average(image,58,151,4,4),average(image,117,151,4,4),
		average(image,57,407,4,4),average(image,76,833),
		average(image,617,54,3,2),average(image,76,24),
		average(image,72,114),average(image,99,198),average(image,78,237),average(image,102,286)]

func inspect(image:Image,prev:Array,label:String) -> Array:
	var now:=samples(image)
	if prev:
		for k in 8:
			check(now[k].r<prev[k].r-.012 and now[k].get_luminance()<prev[k].get_luminance()-.025,"%s skin sample %d does not follow tone"%[label,k])
		for k in range(8,now.size()):
			check(now[k].is_equal_approx(prev[k]),"%s skin leaked to material %d"%[label,k])
	rendered+=1
	return now

func run():
	book=root.get_node("Book")
	book.reset()
	world=load("res://game/world.gd").new()
	root.add_child(world)
	card=load("res://game/student_card.gd").new()
	root.add_child(card)
	card.setup(world)
	for i in 2:
		var button:=Button.new()
		root.add_child(button)
		card.add_choice(button,i)
	var look:Dictionary=book.hero.look
	look.hair=6
	look.build=0
	look.coat=0
	look.extra=0
	look.glasses=false
	look.garment=0
	var gpu:=DisplayServer.get_name()!="headless"
	for length_id in 2:
		look.long=bool(length_id)
		book.hero.gender=1-length_id
		for style in 4:
			look.style=style
			var previous:Array=[]
			for tone in book.db.skin.size():
				look.skin=tone
				card.refresh_colors()
				var first:AtlasTexture=world.hero_texture(0,0)
				var label:="%d/%d/%d"%[length_id,style,tone]
				var dye:ShaderMaterial=world.painter.dye
				check(dye.get_shader_parameter("tint_skin")==Color(book.db.skin[tone]),label+" body swatch")
				check(dye.get_shader_parameter("style_id")==style,label+" cut")
				for i in 2:
					check(card.dyes[i].get_shader_parameter("tint_skin")==Color(book.db.skin[tone]),label+" card swatch")
					check(card.dyes[i].get_shader_parameter("style_id")==style,label+" card cut")
					if i==book.hero.gender:
						check(card.previews[i].texture.atlas==first.atlas and card.previews[i].material==null,label+" double tint")
				for side in 4:
					for frame in 4:
						var pose:AtlasTexture=world.hero_texture(frame,side)
						check(pose.atlas==first.atlas and pose.region.position==Vector2(180*frame,256*side),label+" stride")
				if gpu:
					await process_frame
					await RenderingServer.frame_post_draw
					var image:Image=first.atlas.get_image()
					previous=inspect(image,previous,label)
			if gpu:
				# Silver versus dark hair must not recolour the cheeks or fists.
				look.hair=3
				var portrait=world.hero_texture(0,0)
				await process_frame
				await RenderingServer.frame_post_draw
				var dyed:=samples(portrait.atlas.get_image())
				for k in 8:check(dyed[k].is_equal_approx(previous[k]),"Hair affects skin at %d/%d/%d"%[length_id,style,k])
				look.hair=6
	for garment in 7:
		look.garment=garment
		look.coat=1
		look.extra=3
		look.glasses=true
		world.hero_texture(0,0)
		check(world.painter.garment==garment,"garment binding")
		if gpu:
			await process_frame
			await RenderingServer.frame_post_draw
	root.get_node("Music").silence()
	await create_timer(.25).timeout
	if failures==0:
		print("COMPLEXION PASS · 40 combinations · ",rendered," GPU samples")
	else:print("COMPLEXION FAIL ",failures)
	quit(0 if failures==0 else 1)
