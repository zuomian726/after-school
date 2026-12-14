extends SceneTree

const Art=preload("res://game/npc_appearance.gd")
const Details=preload("res://game/npc_portrait.gd")
const Gait=preload("res://game/gait.gd")
const Sprites=preload("res://game/sprites.gd")
var walk
var directions
var canvas:Node2D
var front=[]
var page=0
var facing=0
var drawn=0
var failures=0
var capture=false

func _initialize():
	if "--demo-test" not in OS.get_cmdline_user_args():
		quit(1)
		return
	call_deferred("run")

func check(ok:bool,reason:String):
	if ok:return
	failures+=1
	if failures<10:push_error(reason)

func _draw():
	canvas.draw_rect(Rect2(0,0,1280,720),Color("ffeccc"))
	if page<0:return
	for i in 24:
		var id=page*24+i
		if id>=88:break
		var pos=Vector2(80+160*(i%8),213+234*floori(i/8.0))
		var g=Gait.new(id)
		g.facing=facing
		if facing>=2:
			g.weight=.83
			g.stride=.6
			g.phase=.32
		if facing:
			var pose=directions.get_pose(id,facing)
			walk.turned(canvas,id,directions.sheet(id,facing),pose,pos,172,g,1)
		else:
			var tile:Rect2
			var sheet:Texture2D
			if id<25:
				sheet=front[0]
				var cell=sheet.get_size()/5.0
				tile=Rect2(Vector2(id%5,floori(id/5.0))*cell,cell).grow(-2)
			elif id<85:
				sheet=front[1 if Sprites.student(id) else 2]
				tile=Sprites.region(id)
			else:
				sheet=front[3]
				tile=Rect2(3+512*(id-85),3,506,1018) if id!=87 else Rect2(1027,258,506,762)
			var width=172 if id<25 else 172*tile.size.x/tile.size.y
			walk.person(canvas,id,sheet,tile,pos,width,172,{"gait":g,"face":1},1)
			check(walk.face_origin.y<pos.y-74,"face height "+str(id))
		canvas.draw_set_transform(Vector2.ZERO)
		check(walk._shoulders==0.0,"body state leaked")
		drawn+=1

func frame(label:String):
	await process_frame
	await process_frame
	if capture:
		await RenderingServer.frame_post_draw
		var path=OS.get_environment("TMPDIR").path_join("maple-npc-"+label+".png")
		check(root.get_texture().get_image().save_png(path)==OK,"capture")
		print(path)

func run():
	var book=root.get_node("Book")
	root.get_node("Music").silence()
	book.reset()
	var initial=book.snapshot()
	capture="--npc-proof" in OS.get_cmdline_user_args() and DisplayServer.get_name()!="headless"
	directions=load("res://game/directional.gd").new()
	walk=load("res://game/walk_art.gd").new()
	var Face=load("res://game/face.gd")
	var signatures={}
	var features=0
	check(Art.LOOKS.size()==88,"population")
	for id in 88:
		var spec=Art.LOOKS[id]
		signatures[str(spec)]=true
		features|=spec[2]
		var pose=directions.get_pose(id,2)
		check(Rect2(pose[0],pose[1],pose[2],pose[3]).has_point(Art.eyes(id,true)),"profile "+str(id))
		check(Art.height(id)>=.89 and Art.height(id)<=1.16 and Art.width(id)>=.87 and Art.width(id)<=1.2,"build")
		if id<25:
			check(Details.CENTERS[id].size()==12,"moods")
			for point in Details.CENTERS[id]:
				check(point%100 in range(25,70) and point>=3500 and point<7500,"eye bounds")
	check(signatures.size()==88 and features==511,"individual designs")
	for file in ["cast","peers","locals","family"]:front.append(load("res://art/"+file+".png"))
	canvas=Node2D.new()
	canvas.draw.connect(_draw)
	root.add_child(canvas)
	for side in 4:
		facing=side
		for section in 4:
			page=section
			canvas.queue_redraw()
			await frame("%d-%d"%[side,section])
	check(drawn>=352,"four directions")
	page=-1
	canvas.queue_redraw()
	var cards=[]
	for id in [0,1,2,3,11,17,21,22,27,54]:
		var card=Face.new()
		card.position=Vector2(10+250*(cards.size()%5),40+325*floori(cards.size()/5.0))
		card.configure(id,0)
		root.add_child(card)
		cards.append(card)
		var tile=Face.portrait(id,1)
		check(tile.get_meta(Details.META)==Vector2i(id,1),"photo")
	await frame("cards")
	for card in cards:card.queue_free()
	# The contact list uses TextureRects instead of animated dialogue controls.
	var kin=load("res://game/kin_faces.gd")
	for row in 5:
		for col in 5:
			var id=row*5+col
			var icon=TextureRect.new()
			icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
			icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			icon.texture=Face.portrait(id,[0,1,2,5,7][row])
			icon.position=Vector2(230+col*166,4+row*142)
			icon.size=Vector2(160,138)
			root.add_child(icon)
			kin.attach(icon)
			kin.attach(icon)
			check(icon.draw.get_connections().size()==1,"photo attached twice")
			cards.append(icon)
	await frame("photos")
	for card in cards:
		if is_instance_valid(card):card.queue_free()
	# Exercise all authored mood crops without retaining thirteen large atlases.
	var poses=0
	for pair in 13:
		var group=[]
		for id in ([0] if pair==0 else [pair*2-1,pair*2]):
			for mood in 12:
				var face=Face.new()
				face.position=Vector2(20+100*mood,40+250*(id%2))
				face.scale=Vector2(.4,.4)
				face.configure(id,mood)
				root.add_child(face)
				group.append(face)
				check(face.reaction_id==mood,"expression crop")
				poses+=1
		await process_frame
		await process_frame
		for face in group:face.queue_free()
	check(poses==300,"pose coverage")
	canvas.queue_free()
	await process_frame
	check(initial==book.snapshot(),"appearance mutated save")
	await create_timer(.25).timeout
	print("NPC APPEARANCE ", "PASS" if failures==0 else "FAIL", " actors=",signatures.size()," views=",drawn," poses=",poses," failures=",failures)
	quit(int(failures>0))
