extends Control

const People=preload("res://game/people.gd")
const Sprites=preload("res://game/sprites.gd")
const LocalFace=preload("res://game/local_face.gd")
const Details=preload("res://game/npc_portrait.gd")
const ANCHORS=[
 [160,145],[131,151],[133,140],[155,147],[122,140],
 [170,131],[158,151],[148,151],[113,147],[104,122],
 [142,144],[116,143],[115,139],[135,147],[119,152],
 [132,145],[153,155],[141,149],[134,154],[102,142],
 [143,151],[145,153],[118,144],[135,147],[127,142]
]
var who=0
var mood=0
var age=0.0
var image:Texture2D
var portraits:Texture2D
var reaction_id=-1
var skin:Color
var center:Vector2

static func sheet_path(index:int) -> String:
	if index<0 or index>=25:return ""
	if index==0:return "res://art/expressions_00.png"
	return "res://art/moods_%02d.png"%floori((index+1)/2.0)

static func tile(sheet:Texture2D,index:int,reaction:int) -> AtlasTexture:
	if index==0:return Book.atlas(sheet,reaction%4,floori(reaction/4.0),4,3,3)
	return Book.atlas(sheet,reaction%6,2*((index-1)%2)+floori(reaction/6.0),6,4,3)

static func portrait(index:int,reaction:int=0) -> AtlasTexture:
	if index>=25:return Details.mark(Sprites.portrait(index),index,reaction)
	var path=sheet_path(index)
	if ResourceLoader.exists(path):return Details.mark(tile(load(path),index,reaction),index,reaction)
	return Book.atlas(load("res://art/portraits.png"),index%5,floori(index/5.0),5,5,2)

func configure(index:int,reaction:int):
	who=index
	mood=clampi(reaction,0,11)
	portraits=null
	reaction_id=-1
	age=0
	custom_minimum_size=Vector2(230,260)
	var sheet=sheet_path(index)
	if not sheet.is_empty() and ResourceLoader.exists(sheet):
		portraits=load(sheet)
		update_face()
		return
	if index<25:
		image=Book.atlas(load("res://art/portraits.png"),index%5,floori(index/5.0),5,5,2)
		var anchor=ANCHORS[index]
		center=Vector2(anchor[0],anchor[1])*.91
	else:
		image=Sprites.portrait(index)
		var factor=225.0/maxf(image.get_width(),image.get_height())
		var data=Sprites.metrics(index)
		center=Vector2(115,228)+(Vector2(data[4],data[5])-image.region.position-image.region.size*Vector2(.5,1))*factor
	skin=Color("f57968",.46)

func update_face():
	if not portraits or reaction_id==mood:return
	reaction_id=mood
	image=tile(portraits,who,mood)

func _process(delta):
	update_face()
	age+=delta
	queue_redraw()

func _draw():
	if not image:return
	var animated=LocalFace.apply(self)
	var motion=sin(age*3)*2
	var tilt=sin(age*2)*.02
	if mood in [2,6,8]:motion+=9
	if mood in [1,3,11]:motion-=absf(sin(age*5))*6
	if mood==5:tilt=sin(age*20)*.035
	if mood in [4,7,10]:tilt=-.07
	draw_set_transform(Vector2(115,116+motion),tilt)
	var span=Vector2(215,215) if who<25 else image.get_size()*(225.0/maxf(image.get_width(),image.get_height()))
	var area=Rect2(-span.x*.5,(105 if portraits else 112)-span.y,span.x,span.y)
	draw_texture_rect(image,area,false)
	if portraits or who>=25:
		Details.paint(self,who,mood,area,image.get_size(),Vector2(115,116+motion),tilt)
		draw_set_transform(Vector2(115,116+motion),tilt)
	if portraits:
		draw_set_transform(Vector2.ZERO)
		draw_string(Book.body_font(),Vector2(0,253),Book.word(People.MOODS[mood]),HORIZONTAL_ALIGNMENT_CENTER,230,20,Color("893547"))
		return
	var point=center-Vector2(115,116)
	if not animated and mood in [1,4,10,11]:
		for side in [-1,1]:
			for offset in 4:
				var start=point+Vector2(side*30+offset*4,-7)
				draw_line(start,start+Vector2(-5,8),skin,3)
	if not animated and mood in [2,6,10]:
		var tear=point+Vector2(23,-9+fmod(age*21,25))
		draw_circle(tear,4,Color("84cdf6"))
		draw_circle(tear-Vector2(1,2),1.5,Color.WHITE)
	if mood in [3,6,7,10,11,5,8,9,1,2,4]:
		var glyph=["","♪","…","!","♡","!!","?","…","zZ","★","?!","✦"][mood]
		var mark=Vector2(60,-69+sin(age*4)*4)
		draw_string_outline(Book.body_font(),mark,glyph,HORIZONTAL_ALIGNMENT_LEFT,-1,32,5,Color("592139"))
		draw_string(Book.body_font(),mark,glyph,HORIZONTAL_ALIGNMENT_LEFT,-1,32,Color("ffdc78"))
	draw_set_transform(Vector2.ZERO)
	draw_string(Book.body_font(),Vector2(0,253),Book.word(People.MOODS[mood]),HORIZONTAL_ALIGNMENT_CENTER,230,20,Color("893547"))
