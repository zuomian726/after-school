extends RefCounted

# The characters in the source paintings aren't at the centres of the cells.
# These are the seams between their shoes (pixels from each trimmed region).
const CAST=[150,132,133,115,106,144,143,127,115,105,143,128,123,117,106,144,132,122,114,107,144,131,119,115,108]
const PEERS=[63,72,55,76,60,76,57,81,58,63,59,73,76,64,106,89,64,65,60,83,84,60,82,59,80,56,61,83,62,59]
const TOWN=[82,60,64,77,65,71,72,62,65,69,79,70,74,72,68,65,75,76,66,78,74,93,64,80,97,60,66,62,75,64]
const FAMILY=[277,251,241]
const Sprites=preload("res://game/sprites.gd")
const Collection=preload("res://game/avatar_collection.gd")
const Gait=preload("res://game/gait.gd")
const Appearance=preload("res://game/npc_appearance.gd")
var _canvas:CanvasItem
var _atlas:Texture2D
var _uv:Rect2
var _width:float
var _axis:float
var _unit:float
var _white:=PackedColorArray([Color.WHITE])
var _shade:=PackedColorArray([Color(.82,.82,.87,1)])
var _shoulders:=0.0
var face_origin:=Vector2.ZERO
var face_scale:=Vector2.ONE

# A small change at the temples and a wider range at the torso. Both
# shoes keep their original pivot, even where two stride strips meet.
func _breadth(y:float) -> float:
	return 1.0+_shoulders*(1.0-smoothstep(.68,1.0,y))*smoothstep(.36,.58,y)

func _standing(canvas:CanvasItem,atlas:Texture2D,src:Rect2,point:Vector2,span:float,mid:float,height:float,flip:Vector2):
	_start(canvas,atlas,src,span/height,mid)
	canvas.draw_set_transform(point-Vector2(0,height),0,flip*height)
	var left:=-mid*_width
	for band in [Vector2(0,.36),Vector2(.36,.58),Vector2(.58,.68),Vector2(.68,1)]:
		_joint(left,left+_width,band.x,band.y,Vector2.ZERO,Vector2.ZERO)

# Character coordinates: feet at (0,1), crown at y=0. UVs on the live
# material atlas keep outfits, dyed hair, pins and accessories attached.
func _start(canvas:CanvasItem,atlas:Texture2D,source:Rect2,span:float,center:float):
	_canvas=canvas
	_atlas=atlas
	_uv=Rect2(source.position/atlas.get_size(),source.size/atlas.get_size())
	_width=span
	_axis=center
	_unit=1.0/span

func _strip(x0:float,x1:float,top:float,bottom:float,a:Vector2,b:Vector2,c:Vector2,d:Vector2,shadow:bool=false):
	var u:=_uv.position.x+_uv.size.x*(_axis+x0*_unit)
	var v:=_uv.position.y+_uv.size.y*top
	var r:=_uv.position.x+_uv.size.x*(_axis+x1*_unit)
	var s:=_uv.position.y+_uv.size.y*bottom
	if _shoulders!=0.0:
		var upper:=_breadth(top)-1.0
		var lower:=_breadth(bottom)-1.0
		a.x+=upper*x0
		b.x+=upper*x1
		c.x+=lower*x1
		d.x+=lower*x0
	_canvas.draw_primitive(PackedVector2Array([a+Vector2(x0,top),b+Vector2(x1,top),c+Vector2(x1,bottom),d+Vector2(x0,bottom)]),
		_shade if shadow else _white,PackedVector2Array([Vector2(u,v),Vector2(r,v),Vector2(r,s),Vector2(u,s)]),_atlas)

func _joint(left:float,right:float,top:float,bottom:float,from:Vector2,to:Vector2,shadow=false):
	_strip(left,right,top,bottom,from,from,to,to,shadow)

# Start a stride below skirt hems, aprons, braids and coat tails.
func _seam(id:int) -> float:
	if id<0:return .664
	if id>=85:return [.688,.81,.745][id-85]
	if id<25:return .818 if id in [0,7,23] else .784
	var slot:=Sprites.slot(id)
	if Sprites.student(id):
		if slot in [1,3,5,11,12,15,22,29]:return .842 if slot==1 else .812
		return .793
	return .878 if slot%6 in [0,3,5] else .803

func _limbs(g:Gait,id:int,mirror:int,body:Vector2,hem:int=0):
	var left:=-_axis*_width
	var right:=left+_width
	var player:=id<0
	var hip:=maxf(_seam(id),hem/_uv.size.y/_atlas.get_height())
	var knee:=hip+(1.0-hip)*.39
	var ankle:=.898 if player else hip+(1.0-hip)*.59
	var leg:=minf(1.0,(1.0-hip)/.22)
	var hip_at:=Vector2(-body.x*.38,body.y)
	var lateral:=g.heading.x*mirror
	var depth:=g.heading.y
	var stride:=g.weight*g.stride
	var leading:=-1 if g.foot(1).x*depth<0 else 1
	# Each shoe stays rigid. Thigh and shin meet at a bent knee, with
	# darkening and a raised heel only during the recovery half of a step.
	for s in [-leading,leading]:
		var foot:=g.foot(s)
		var u:=left if s<0 else 0.0
		var v:=0.0 if s<0 else right
		var lift:=foot.y*g.weight
		var reach:=foot.x*stride
		var dx:=lateral*reach*(.055 if player else .159*leg)
		var dy:=depth*reach*(.039 if player else .034*leg)
		var clearance:=(.081 if player else .067*leg)+g.run*.022*leg
		var together:=0.0 if player else absf(lateral)*g.weight*.061*leg
		var sole:=Vector2(dx-s*(together+lift*.007),dy-lift*clearance)
		var bend:=Vector2(sole.x*.49+lateral*lift*.036*leg,sole.y*.43-lift*.008)
		var shade:=lift>.33
		_joint(u,v,hip,knee,hip_at,bend)
		_joint(u,v,knee,ankle,bend,sole,shade)
		_joint(u,v,ankle,1,sole,sole,shade)
	var shoulders:=.382 if player else .506
	var elbow:=lerpf(shoulders,hip,.68)
	var corner:=minf(.111 if player else .134,minf(-left,right)*.83)
	if player:
		_joint(left,right,0,shoulders,body,body)
	else:
		_joint(left,right,0,.36,body,body)
		_joint(left,right,.36,shoulders,body,body)
	_joint(-corner,corner,shoulders,hip,body,hip_at)
	for s in [-1,1]:
		var wrist:float=-s*cos(g.phase*TAU)*g.weight
		var cuff:=Vector2(wrist*lateral*(.042+.013*g.run),-maxf(wrist,0.0)*(.038+.024*g.run)-absf(wrist)*.009)
		var hinge:=body.lerp(hip_at,.68)
		var outer:=hinge+cuff*.81
		var end:=hip_at+cuff*(1.0 if player and hem==0 else 0.0)
		if s<0:
			_strip(left,-corner,shoulders,elbow,body,body,hinge,outer)
			_strip(left,-corner,elbow,hip,outer,hinge,hip_at,end)
		else:
			_strip(corner,right,shoulders,elbow,body,body,outer,hinge)
			_strip(corner,right,elbow,hip,hinge,outer,end,hip_at)

func person(canvas:CanvasItem,id:int,atlas:Texture2D,src:Rect2,point:Vector2,span:float,height:float,actor:Dictionary,idle:float) -> Vector2:
	var g:Gait=actor.gait
	span*=Appearance.height(id)
	height*=Appearance.height(id)
	var build:=Appearance.width(id)-1.0
	_shoulders=build*.74
	var seam:float
	if id<25:
		seam=CAST[id]
		src.size.y=[246,243,243,240,241][floori(id/5.0)]
	elif id<85:
		seam=(PEERS if Sprites.student(id) else TOWN)[Sprites.slot(id)]
	else:
		seam=FAMILY[id-85]
		src.size.y*=.993
	var side:float=actor.face*(.89 if id<85 else 1.0)*(1.0+build*.36)
	var mid:=seam/src.size.x
	var body:=Vector2(g.sway()*(.021-.005*g.run),-g.rise()*(.022+.01*g.run)-idle*(1.0-g.weight)/height)
	var origin:=point-Vector2(0,height)
	var offset:=(Vector2((.5-mid)*span,0)+body*height)*Vector2(side,1)
	var anchor:=point+offset
	if g.weight<=0:
		# Breathe around the planted shoes, including during conversations.
		var lift:=roundf(idle)
		_standing(canvas,atlas,src,point.round(),span,mid,height+lift,Vector2(side,1))
		anchor.y=point.y-lift
	else:
		_start(canvas,atlas,src,span/height,mid)
		canvas.draw_set_transform(origin,0,Vector2(side,1)*height)
		_limbs(g,id,actor.face,body)
	_shoulders=0.0
	var eye:=Appearance.eyes(id,false)
	if id>=85:eye-=src.position
	face_scale=Vector2(span*side,height+(roundf(idle) if g.weight<=0 else 0.0))/src.size
	face_origin=anchor+Vector2(0,-height)+(eye-Vector2(src.size.x*.5,0))*face_scale
	canvas.draw_set_transform(face_origin,0,face_scale*(1.9 if id>=85 else 1.0))
	Appearance.paint(canvas,id)
	canvas.draw_set_transform(anchor,0,Vector2(side,1))
	return anchor

func player(canvas:CanvasItem,world,point:Vector2,height:float,direction:int,g:Gait,clock:float):
	var profile:=direction>=2
	var base:AtlasTexture=world.hero_texture(3 if fmod(clock,3.89)<.108 else 0,2 if profile else direction)
	var src:=base.region
	var scale:=height/(247.0 if profile else 246.0 if direction==0 else 242.0)
	var idle:=roundf(sin(clock*2.55)*height*.006)*(1.0-g.weight)
	var side:=-1 if direction==3 else 1
	var hem:=Collection.hem(world.painter.garment)
	if profile:
		_profile(canvas,base,point,scale,side,g,idle,world.painter.width,hem,world.painter.garment not in [0,6])
	else:
		src.size.y=246 if direction==0 else 242
		if g.weight<=0:
			canvas.draw_texture_rect_region(base.atlas,Rect2(point.x-90*scale,point.y-height-idle,180*scale,height+idle),src)
		else:
			_start(canvas,base.atlas,src,180*scale/height,.5)
			canvas.draw_set_transform(point-Vector2(0,height),0,Vector2.ONE*height)
			_limbs(g,-1,1,Vector2(g.sway()*.018,-g.rise()*(.024+.018*g.run)-idle/height),hem)
	canvas.draw_set_transform(Vector2.ZERO)

# Both painted profile strides show the same leg forward. Articulate the
# standing profile instead, in its original 180 x 256 registration space.
var _root:Transform2D
var _cell:Vector2
var _build:float

func _piece(pivot:Vector2,angle:float,dest:Rect2,src:Rect2,tint:Color):
	_canvas.draw_set_transform_matrix(_root*Transform2D(angle,pivot))
	src.position.x=90+(src.position.x-90)*_build
	src.size.x*=_build
	src.position+=_cell
	_canvas.draw_texture_rect_region(_atlas,dest,src,tint)

func _arm(shoulder:Vector2,angle:float,flex:float,tint:Color):
	var elbow:=shoulder+Vector2(-3,31).rotated(angle)
	_piece(shoulder,angle,Rect2(-13,-9,25,44),Rect2(71,92,25,44),tint)
	_piece(elbow,angle-flex,Rect2(-11,-6,23,42),Rect2(70,126,23,42),tint)

func _profile(canvas:CanvasItem,tex:AtlasTexture,point:Vector2,scale:float,side:int,g:Gait,idle:float,build:float,hem:int,layers:bool):
	var origin:=point-Vector2(side*83*build,247)*scale
	if g.weight<=0:
		canvas.draw_set_transform(point,0,Vector2(side*scale,scale))
		canvas.draw_texture_rect(tex,Rect2(-90+7*build,-247-idle/scale,180,256+idle/scale),false)
		return
	_canvas=canvas
	_atlas=tex.atlas
	_cell=tex.region.position
	_build=build
	_root=Transform2D(0,Vector2(side*build,1)*scale,0,origin)
	var push:=g.weight
	var run:=g.run
	var hip:=Vector2(84,148+push*3-g.rise()*(6+run*5)-idle/scale)
	var lean:=(.035+run*.098)*push
	var shoulder:=hip+Vector2(0,-47).rotated(lean)
	var arm_angle:=cos(TAU*g.phase)*push*(.42+run*.38)
	var flex:=(.12+run*.65)*push
	var shade:=Color(.72,.72,.80)
	var head_x:=_cell.x
	if layers:_cell.x=180
	_arm(shoulder+Vector2(4,0),-arm_angle+flex*.38,flex,shade)
	for s in [-1,1]:
		var foot:=g.foot(s)
		var reach:=minf(52.0,g.stride*(47.0-8*run))*push
		var clearance:=foot.y*push
		var ankle:=Vector2(83+foot.x*reach/build,225-clearance*(19+run*20))
		var delta:=ankle-hip
		var knee:=hip+delta*.49+Vector2(delta.y,-delta.x).normalized()*(1.0+clearance*(13+9*run))
		var tint:=Color.WHITE if s>0 else shade
		# Overlap at the knee keeps the pants continuous at full extension.
		_piece(hip,(knee-hip).angle()-PI*.5,Rect2(-21,-7,42,hip.distance_to(knee)+13),Rect2(62,169,42,27),tint)
		_piece(knee,(ankle-knee).angle()-PI*.5,Rect2(-21,-5,42,knee.distance_to(ankle)+10),Rect2(61,189,42,36),tint)
		_piece(ankle,-foot.x*clearance*.67,Rect2(-21,-5,61,28),Rect2(62,220,61,28),tint)
	_cell.x=head_x
	_piece(hip,lean,Rect2(-84,-148,180,151),Rect2(0,0,180,151),Color.WHITE)
	if hem>0:
		_cell.x=360
		var height:=hem-127
		_piece(hip,lean+g.sway()*.045,Rect2(-84,-21,180,height),Rect2(0,127,180,height),Color.WHITE)
	if layers:_cell.x=180
	_arm(shoulder,arm_angle+flex*.38,flex,Color.WHITE)


# Right-facing art is reflected at the planted ankle. Rear art gets its own
# pair of heels, and never receives the face or gesture overlays.
func turned(canvas:CanvasItem,id:int,atlas:Texture2D,pose:Array,point:Vector2,height:float,g:Gait,idle:float) -> Vector2:
	height*=Appearance.height(id)
	var build:=Appearance.width(id)-1.0
	_shoulders=build*.74
	var src:=Rect2(pose[0],pose[1],pose[2],pose[3])
	var mid:=float(pose[4])/src.size.x
	var span:=src.size.x/src.size.y
	var sign_x:=-1 if g.facing==3 else 1
	var flip:=Vector2(sign_x*(.89 if id<85 else 1.0),1)
	flip.x*=1.0+build*.36
	var offset:=Vector2(0,-idle*(1.0-g.weight)/height)
	if g.weight<=0:
		_standing(canvas,atlas,src,point,span*height,mid,height+idle,flip)
	else:
		_start(canvas,atlas,src,span,mid)
		canvas.draw_set_transform(point-Vector2(0,height),0,flip*height)
		if g.facing==1:
			offset+=Vector2(g.sway()*(.017-.004*g.run),-g.rise()*(.022+.012*g.run))
			_limbs(g,id,1,offset)
		else:
			offset+=Vector2(g.weight*(.009+.032*g.run),-g.rise()*(.022+.012*g.run))
			_side(id,g,offset)
	_shoulders=0.0
	if g.facing!=1:
		var eye:=Appearance.eyes(id,true)-src.position-Vector2(pose[4],0)
		var scale:=flip*Vector2(height,height+(idle if g.weight<=0 else 0.0))/src.size.y
		var at:=point+offset*flip*height-Vector2(0,height)+eye*scale
		canvas.draw_set_transform(at,0,scale*(1.9 if id>=85 else 1.0))
		Appearance.paint(canvas,id,true)
	canvas.draw_set_transform(Vector2.ZERO)
	return point+offset*flip*height

func _side(id:int,g:Gait,body:Vector2):
	var left:=-_axis*_width
	var right:=left+_width
	var hem:=_seam(id)
	if id<25:
		hem=.823 if id in [0,18,23] else .801 if id==10 else .775
	elif id<85 and not Sprites.student(id):
		hem=.882 if Sprites.slot(id)%6 in [0,3,5] else .83
	elif id>=85:
		hem=[.645,.807,.614][id-85]
	var height:=1.0-hem
	var hip:=Vector2(0,body.y)
	var reach:=minf(g.stride*lerpf(.231,.243,g.run),height*.77)*g.weight
	var knee:=hem+height*.33
	var ankle:=hem+height*.575
	var flex:=minf(.082,height*.34)
	# Draw the far leg first. Both shoes point the same way. The source has
	# one visible leg from this angle, so each leg uses the same trouser cut.
	for side in [-1,1]:
		var foot:=g.foot(side)
		var lift:=foot.y*g.weight
		var toe:=Vector2(foot.x*reach,-lift*flex*(1+.36*g.run))
		var bend:=Vector2(toe.x*.44+lift*flex*(.51+.20*g.run),lerpf(hip.y,toe.y,.51))
		var far:bool=side<0
		_joint(left,right,hem,knee,hip,bend,far)
		_joint(left,right,knee,ankle,bend,toe,far)
		_joint(left,right,ankle,1,toe,toe,far)
	var shoulder:=.51 if id<85 else .31
	var belt:=lerpf(shoulder,hem,.76)
	# Keep the face, hair and carried objects rigid; transfer the counter-
	# swing through the near sleeve, returning to the coat seam at the hip.
	var free:=id!=85 and id!=87
	var wave:=cos(TAU*g.phase)*g.weight if free else 0.0
	var sleeve:=Vector2(-wave*(.035+.028*g.run),-absf(wave)*(.011+.025*g.run))
	var chest:=body.lerp(hip,.76)
	var arm:=clampf(-.058,left*.74,-.025)
	var front:=clampf(.063,.025,right*.67)
	var chin:=minf(.36,shoulder)
	_joint(left,right,0,chin,body,body)
	if chin<shoulder:_joint(left,right,chin,shoulder,body,body)
	_strip(left,arm,shoulder,belt,body,body,chest+sleeve,chest)
	_joint(arm,front,shoulder,belt,body,chest+sleeve)
	_strip(front,right,shoulder,belt,body,body,chest,chest+sleeve)
	_strip(left,arm,belt,hem,chest,chest+sleeve,hip,hip)
	_joint(arm,front,belt,hem,chest+sleeve,hip)
	_strip(front,right,belt,hem,chest+sleeve,chest,hip,hip)
