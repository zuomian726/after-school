extends RefCounted

const Appearance=preload("res://game/npc_appearance.gd")
const META=&"npc_portrait_pose"
# Eye midpoints in hundredths of each untrimmed expression cell, encoded
# as x*100+y. The hand-painted poses move independently on both axes.
const CENTERS=[
	[5942,5834,6051,5838,5448,5747,5841,5937,5544,5934,5842,5836],
	[6742,6438,6459,6341,6559,6355,6340,6438,5938,6440,6148,6540],
	[6644,6641,6659,6643,6559,6559,6544,6437,6544,6542,6558,6744],
	[5245,5239,5151,4639,5349,5149,5241,5539,4941,4940,4947,5341],
	[6440,6136,6054,6040,6253,6249,6244,6235,5942,6034,6153,6037],
	[6339,6335,6051,5935,6455,6249,6239,6134,6136,6135,6239,6334],
	[6639,6635,6553,6439,6459,6255,6542,6434,6344,6237,6256,6638],
	[6543,6640,6557,5940,6159,6049,6441,6037,5841,6040,5353,5940],
	[5344,5340,5956,5739,6057,5452,5246,5735,5644,5937,5549,5738],
	[4639,4537,4451,4637,4352,4846,4439,5038,4438,4638,4743,4737],
	[6038,5733,5753,5836,5447,5849,5839,5835,5541,6034,5148,5937],
	[6441,6238,6555,6540,6456,6052,6340,6334,6440,6037,6446,6335],
	[6238,6136,6450,6237,6353,6348,6236,6131,6238,6133,6247,6137],
	[4649,4945,4961,6044,4262,4560,6048,6141,6045,6340,4754,5945],
	[6043,5740,5752,5740,6055,5952,6043,5935,5740,6038,5346,6139],
	[6539,6234,6052,5937,6049,5949,6243,5835,5940,6134,5847,6137],
	[6337,6133,6251,6234,6452,6150,6238,6232,6040,6131,6152,6236],
	[6444,6341,6263,6144,6164,5956,6446,6141,6042,6343,6048,5943],
	[6444,6238,6156,6242,6158,6155,6444,6139,5839,6142,6255,6245],
	[4737,5136,5050,4936,5252,5149,4736,4933,4942,4734,5043,4836],
	[5835,5932,5750,5732,5949,5945,5737,6031,5839,6032,5847,5836],
	[6440,6335,6352,6138,6357,6152,6143,6035,5938,6134,6044,6236],
	[6243,6238,6156,6340,6259,6155,6247,6237,6139,6240,6152,6239],
	[6340,6238,6552,6538,6659,6052,5639,6536,5938,6336,5942,5738],
	[4436,4434,4651,4436,4652,4649,4539,4833,4239,4534,4647,4735]
]

# As the head turns the earlobe moves opposite the eye line.
const EARS={
	1:[3651,3651,3955,3657,4057,3755,3654,3858,3455,3655,3659,3654],
	6:[4960,4960,4660,4857,4759,4659,4761,4858,4760,4959,4559,4859],
	8:[7850,3956,4357,3953,4357,4357,7448,3957,3856,4055,7550,3957],
	18:[3756,3857,3458,3756,3457,3654,3757,3856,3758,3757,3659,3756],
	20:[3453,3452,3659,3453,3758,3657,3454,3755,3455,3454,3658,3454]
}

static func _point(cell:int,size:Vector2) -> Vector2:
	return Vector2(floori(cell/100.0),cell%100)*.01*(size+Vector2(6,6))-Vector2(3,3)

static func mark(tile:AtlasTexture,id:int,mood:int) -> AtlasTexture:
	tile.set_meta(META,Vector2i(id,clampi(mood,0,11)))
	return tile

static func attach(view:TextureRect,tile:AtlasTexture):
	if not tile.has_meta(META):return
	var callback:=_photo.bind(view)
	if not view.draw.is_connected(callback):view.draw.connect(callback)

static func _photo(view:TextureRect):
	var tile:=view.texture as AtlasTexture
	if not tile or not tile.has_meta(META):return
	var pose:Vector2i=tile.get_meta(META)
	var size:=tile.get_size()
	var ratio:=minf(view.size.x/size.x,view.size.y/size.y)
	var span:=size*ratio
	paint(view,pose.x,pose.y,Rect2((view.size-span)*.5,span),size)
	view.draw_set_transform(Vector2.ZERO)

static func paint(canvas:CanvasItem,id:int,mood:int,area:Rect2,size:Vector2,origin:=Vector2.ZERO,angle:=0.0):
	var eye:Vector2
	var scale:=area.size/size
	var tilt:=0.0
	if id<25:
		eye=_point(CENTERS[id][mood],size)
		scale=area.size/180.0
		if id in [3,8,9,13,19,24]:scale.x=-scale.x
		tilt=-.17 if id in [0,3,6,7,8,9,10,13,15,17,18,19,20,21,23,24] else .14
		if mood in [2,4,5,10]:tilt*=.48
	else:
		eye=Appearance.eyes(id,false)
	var pos:=origin+(area.position+eye*area.size/size).rotated(angle)
	canvas.draw_set_transform(pos,angle+tilt,scale)
	Appearance.paint(canvas,id,false,true,mood)
	if EARS.has(id):
		var ear:=_point(EARS[id][mood],size)
		var lobe:=origin+(area.position+ear*area.size/size).rotated(angle)
		canvas.draw_set_transform(lobe,angle,area.size/222.0)
		Appearance.studs(canvas,Appearance.LOOKS[id][3],Appearance.ACCENTS[id%5],Vector2.ZERO)
