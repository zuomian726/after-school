extends RefCounted

# Individual collar centres on the 5 × 5 cast sheet, in local tile pixels.
const CUTS=[
 [153,124,48],[132,120,47],[132,125,46],[102,122,52],[92,124,43],
 [146,116,49],[136,116,46],[124,118,42],[100,117,56],[84,118,36],
 [141,119,42],[121,112,55],[116,114,47],[104,114,48],[88,115,49],
 [152,112,46],[133,117,52],[123,114,50],[101,114,44],[86,115,48],
 [142,111,42],[136,111,53],[112,110,47],[109,109,44],[84,114,48]]
const PAIRS=[
 ["42878a","c45038"],["8e253b","3c606d"],["ab5c9a","5088af"],["315c7a","5b7851"],["306750","634973"],
 ["425693","8c4239"],["9773a5","3d757d"],["7a4539","6a6939"],["48645e","964954"],["365265","834059"],
 ["9c4f3d","655ab1"],["4d7b9b","ca7835"],["3c405c","815944"],["9f3646","40686d"],["52648b","345451"],
 ["bb5445","43875c"],["5a5979","5a7847"],["b26647","536287"],["ad5179","437985"],["4d4c66","a17547"],
 ["be687d","ce854b"],["855880","536983"],["4e566c","6e4e3f"],["56866a","a86427"],["514965","35506c"]]
const TEAMS=["ab324a","4779ac","26735e","b06e30","63518f"]
var layer:SubViewport
var material:ShaderMaterial
var key=[]
var ink=Color("3a233c")
var colors=[]
var sport=-1
var occasion=-1

var turns:Array[SubViewport]=[]
func _canvas(world,source:Texture2D,label:String) -> SubViewport:
	var view=SubViewport.new()
	view.name=label
	view.size=Vector2i(source.get_size())
	view.disable_3d=true
	view.transparent_bg=true
	view.render_target_update_mode=SubViewport.UPDATE_DISABLED
	view.canvas_item_default_texture_filter=Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	world.add_child(view)
	var model=TextureRect.new()
	model.texture=source
	view.add_child(model)
	model.material=ShaderMaterial.new()
	model.material.shader=preload("res://game/uniform.gdshader")
	return view

func setup(world,source,directions):
	if layer:return
	layer=_canvas(world,source,"ClassmateOutfits")
	material=layer.get_child(0).material
	turns.append(_canvas(world,directions.sheet(0,2),"ProfileOutfits"))
	turns.append(_canvas(world,directions.sheet(0,1),"RearOutfits"))

func update(world,source,directions):
	var id=[Book.hero.day,Book.area,Book.today.season,Book.today.event,Book.inside]
	if key==id:return
	key=id
	setup(world,source,directions)
	sport=Book.db.venues.find(Book.area)
	occasion=Book.today.event if Book.today.event>=0 and Book.db.events[Book.today.event][2]==Book.area else -1
	var cuts=PackedVector4Array()
	var swatches=PackedVector4Array()
	colors.clear()
	for i in 25:
		var cut=CUTS[i]
		var roll=(Book.hero.day+i*3+Book.today.season)%7
		var hue=Color(PAIRS[i][roll%2])
		var weight=0.0 if Book.hero.day==0 or roll in [0,3] else .67
		if sport>=0 and i in Book.db.teams[sport].players:
			hue=Color(TEAMS[sport])
			weight=.9
		elif occasion in [2,5,13,14]:
			hue=Color(["722f50","353d62","326264","914060","594680"][i%5])
			weight=.92
		elif occasion in [6,7,8]:
			hue=Color("9d2648" if i%2 else "3b7262")
			weight=.88
		colors.append(hue)
		cuts.append(Vector4(cut[0]/256.0,cut[1]/251.0,cut[2]/256.0,weight))
		swatches.append(Vector4(hue.r,hue.g,hue.b,1.0))
	material.set_shader_parameter("cuts",cuts)
	material.set_shader_parameter("swatches",swatches)
	layer.render_target_update_mode=SubViewport.UPDATE_ONCE
	# Re-colour the companion views once per change, not once per walker.
	for side in 2:
		var view=turns[side]
		var cell=Vector2(view.size)/5.0
		var marks=PackedVector4Array()
		for i in 25:
			var pose=directions.get_pose(i,2-side)
			var collar=Vector2(pose[0]+pose[4],pose[1]+pose[3]*.495)/cell
			collar-=Vector2(i%5,floori(i/5.0))
			var amount=cuts[i].w
			if side==1 and i in [0,4,7,10,11,18,20,22]:amount=0
			marks.append(Vector4(collar.x,collar.y,.126 if side==0 else .162,amount))
		var dye=view.get_child(0).material
		dye.set_shader_parameter("cuts",marks)
		dye.set_shader_parameter("swatches",swatches)
		view.render_target_update_mode=SubViewport.UPDATE_ONCE

func turned(back:bool) -> Texture2D:
	return turns[int(back)].get_texture()

func atlas(source:Texture2D) -> Texture2D:
	return layer.get_texture() if layer else source

func _strip(c,x:int,y:int,w:int,h:int,color:Color):
	c.draw_rect(Rect2(x,y,w,h),color)

func detail(world,i:int,feet:Vector2,height:float,side:int,task:int,facing:int=0):
	var winter=not Book.inside and Book.today.season==1
	var formal=occasion in [5,13,14] and task==10
	var player=sport>=0 and task==4 and i in Book.db.teams[sport].players
	var class_day=task==2 and Book.today.school
	if not winter and not formal and not player and not class_day:return
	var cut=CUTS[i]
	var pos=feet+Vector2((cut[0]/256.0-.5)*side*.89,cut[1]/251.0-1)*height
	if facing:
		pos=feet-Vector2(0,height*.51)
		if not winter and not player:return
	world.draw_set_transform(pos.round(),0,Vector2(side*.89,1)*height/64.0)
	var white=Color("fff4d0")
	var gold=Color("ffce61")
	var color=colors[i]
	if winter:
		var cloth=Color(["ae3251","3e9292","d48132","548353","835bab"][i%5])
		var dir=1 if i%3 else -1
		for j in 8:
			var x=dir*(3+floori(j/3.0))
			_strip(world,x-2,j+2,5,1,ink)
			_strip(world,x-1,j+2,3,1,white if j in [4,6] else cloth)
		_strip(world,-7,0,15,4,ink)
		_strip(world,-6,0,13,3,cloth)
		_strip(world,-5,1,11,1,cloth.lightened(.28))
		_strip(world,-4,3,9,1,cloth.darkened(.14))
	elif formal:
		for s in [-1,1]:
			_strip(world,s*3-2,0,4,4,ink)
			_strip(world,s*3-1,1,2,2,color.lightened(.28))
			_strip(world,s*3-2,4,3,1,white)
		_strip(world,-1,1,3,2,gold)
	elif player:
		for s in ([1] if facing>=2 else [-1,1]):
			_strip(world,s*4,1,1,9,white)
			_strip(world,s*5,2,1,8,color)
		_strip(world,-4,10,9,1,white)
		_strip(world,2,3,2,2,gold)
	else:
		_strip(world,3,3,4,4,ink)
		_strip(world,4,4,2,2,white)
		_strip(world,4,4,2,1,gold)
	world.draw_set_transform(Vector2.ZERO)
