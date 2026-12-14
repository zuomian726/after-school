extends "res://game/site_pixels.gd"

func paint(canvas,base:Vector2,i:int,stage:int,choice:int,story:Dictionary):
	begin(canvas,base,choice,story)
	if stage==0:
		_seed(i)
		return
	if stage==1:
		_work(i)
		return
	match i:
		0:_court(false)
		1:_garden()
		2:_cabin(story)
		3:_paper_board()
		4:_market()
		5:_court(true)
		6:_concert(story)
		7:_shelter()

func _seed(i:int):
	shadow(13 if i==1 else 0,0,18)
	match i:
		0:
			for j in 7:r(-16+j*5,-3-j%2*2,4,1,PAPER)
			ball(-5,-7)
			ball(9,-7)
			r(-3,-1,5,1,LIGHT)
		1:
			ladder(19,-2,37)
			pot(2,0,1,false)
		2:
			for x in [-12,7]:post(x,-20,20)
			timber(-17,-26,34,7)
			timber(-17,-19,34,7)
			paper(-8,-27)
			for j in 3:r(7+j*2,-22+j%2*2,1,3,SUN)
			r(-18,-3,11,2,LEAF)
		3:
			box(-15,-29,29,24,OAK)
			r(-14,-28,27,18,EDGE)
			paper(-12,-27)
			r(4,-24,7,9,PAPER)
			r(5,-23,5,4,TEAL)
			r(5,-15,6,2+wind,RED)
		4:_cart(0,-1,false)
		5:
			for j in 5:r(-17+6*j,-3-j,4,1,PAPER)
			r(-16,-10,5,3,EDGE)
			r(9,-4,6,2,RED)
			ball(3,-9)
		6:
			box(-10,-30,20,18,RUST)
			r(-8,-28,16,14,RED)
			stool(0,0)
			paper(-7,-23)
			note(-1,-19,INK)
		7:
			for x in [-15,12]:post(x,-19,19)
			timber(-20,-22,40,5)
			timber(-20,-16,40,5)
			timber(-20,-10,40,5)
			_pet(-2,1,false,true)

func _work(i:int):
	shadow(0,0,36)
	if i==1:
		ladder(17,-1,56)
		pot(-16,-3,0,false)
		pot(-1,-1,1,false)
		box(-25,-33,31,10,DARK)
		r(-24,-32,29,3,EDGE)
	elif i in [0,5]:
		post(18,-54,54)
		box(5,-53,32,19,NAVY)
		paper(17,-51)
		ladder(8,-2,32)
		ball(-11,-7)
		r(-28,-2,26,2,PAPER)
		r(-32,-5,9,2,PAPER)
		line(-27,-4,-16,-29,DARK,2)
	elif i==4:
		_cart(0,-2,true)
		post(-21,-53,45)
		post(17,-52,45)
		garland(-19,-52,38)
	elif i==7:
		_frame(0,-1,22,36)
		r(-21,-8,39,5,RED)
		r(-15,-6,16,2,PINK)
		_pet(-5,-5,true,false)
	elif i==6:
		_frame(0,-3,36,52)
		for j in 5:r(-32+j*4,-52,4,46-j*7,RED if j%2 else RUST)
		_speaker(12,-5)
		line(-8,-6,-8,-33,INK,2)
		box(-12,-37,8,6,BLUE)
		paper(-26,-21)
		if outcome==4:_empty_chair(30,1)
	else:
		_frame(0,-2,32,48)
		for j in 4:timber(-30,-11-j*6,60,7)
		if i==2:
			ladder(-17,-1,43)
			box(7,-27,17,22,NAVY)
			if outcome==4:comic(6,-31,4)
		else:
			paper(-18,-28)
			paper(3,-35)
			r(4,-17,12,2+wind,SKY)
	# A small sawhorse makes the unfinished state distinct at a glance.
	var pos:=-21 if i in [0,4,5,6] else 21
	for s in [-1,1]:
		line(pos+s*8,-16,pos+s*11,1,INK,3)
		line(pos+s*8,-15,pos+s*11,0,EDGE)
	box(pos-13,-15,27,8,GOLD)
	for j in 4:line(pos-11+j*6,-9,pos-7+j*6,-13,RUST,3)
	box(pos-3,-20,6,5,RUST)
	if sin(t*4.1)>0:w.draw_rect(Rect2(pos-2,-19,4,3),SUN)

func _frame(x:int,y:int,span:int,height:int):
	for dx in [-span,span-5]:post(x+dx,y-height,height)
	timber(x-span-2,y-height,span*2+4,6)
	for dx in [-1,1]:
		line(x+dx*(span-3),y-height+18,x+dx*(span-16),y-height+5,DARK,4)
		line(x+dx*(span-3),y-height+18,x+dx*(span-16),y-height+5,EDGE,2)

func _court(outside:bool):
	shadow(0,0,53)
	var blue:=outside and variant==2
	var pitch:=BLUE if blue else RUST if variant==2 else OAK
	for j in 8:
		r(-43-j*2,-16+j*2,86+j*4,2,pitch.lightened(.03*j))
		r(-43-j*2,-16+j*2,2,2,PAPER)
		r(41+j*2,-16+j*2,2,2,PAPER)
	r(-57,-2,114,2,PAPER)
	r(-43,-16,86,1,PAPER)
	for j in 9:r(5+roundi(23*cos(j*.39)),-14+roundi(8*sin(j*.39)),6,1,PAPER)
	if outside:
		for x in [-50,48]:
			box(x,-72,4,66,NAVY)
			box(x-4,-76,13,9,INK)
			for k in 3:
				w.draw_rect(Rect2(x-3+4*k,-74,3,4),SUN if night>.18 else SKY)
			glow(x,-71,PAPER,22)
			if night>.05:
				w.draw_colored_polygon(PackedVector2Array([Vector2(x,-70),Vector2(x-16,-9),Vector2(x+16,-9)]),Color(1,.95,.68,night*.10))
	else:
		for j in 3:
			timber(-48,-36+j*9,46,9)
			if variant==2:r(-47,-35+j*9,44,5,RED if j==0 else RUST)
			elif j==0:r(-43,-37,30,1,LIGHT)
		for j in 2:post(-48+j*41,-14,10)
		if active_hours:child(-36,-9,1,"wave",true)
	# Rim and chain net. The ball follows a continuous parabola from the
	# raised hands to the rim, falls and rebounds back to the shooter.
	box(28,-65,6,58,INK)
	r(29,-63,2,54,BLUE)
	box(12,-70,36,26,NAVY)
	r(14,-68,32,22,PAPER)
	r(21,-60,18,12,RUST)
	r(23,-58,14,8,PAPER)
	for j in 4:
		line(18+j*5,-48,23+j*3,-36,PAPER)
		line(18+j*5,-48,30-j*3,-36,SKY)
	r(16,-49,21,4,INK)
	r(17,-49,19,2,RED)
	r(23,-37,10,1,PAPER)
	var u:=fposmod(t/2.7,1.0)
	var hit:=u>.53 and u<.71 and active_hours
	if not outside:
		for x in [-32,-15]:r(x,-51,3,16,DARK)
	score(-32,-64,1 if hit or outcome==1 else 0)
	score(-22,-64,0 if hit or outcome==1 else 9)
	if not outside:
		r(-33,-66,23,2,DARK)
		if outcome>0:garland(-45,-76,41)
	else:
		box(-35,-50,3,31,NAVY)
		box(-13,-50,3,31,NAVY)
	if not active_hours:
		ball(-8,-9)
		return
	child(-7,-3,0,"shoot")
	var p:Vector2
	if u<.25:
		p=Vector2(-6,-27-22*smoothstep(.0,.25,u))
	elif u<.54:
		var a:=(u-.25)/.29
		p=Vector2(lerpf(-6,26,a),-49-92*a*(1-a))
	elif u<.74:
		var a:=(u-.54)/.20
		p=Vector2(26,-49+40*a*a)
	else:
		var a:=(u-.74)/.26
		p=Vector2(26-32*a,-9-18*a-21*a*(1-a))
	ball(roundi(p.x),roundi(p.y))
	if hit:
		r(18,-48,17,2,RED)
		for i in 3:r(19+i*7,-39+roundi(u*5),1,3,SUN)

func _garden():
	shadow(0,0,32)
	ladder(17,-1,79)
	for x in [-30,23]:post(x,-78,8)
	timber(-37,-79,72,7)
	timber(-35,-73,52,5)
	if variant==2:
		for x in [-32,4]:post(x,-106,29)
		timber(-36,-107,49,5)
		for j in 12:
			r(-34+j*4,-108+j%3,5,3,LEAF)
			r(-33+j*4,-106,2,2+posmod(j*7,6),MOSS)
			if j%3==0:r(-34+j*4,-105,3,3,PINK)
	# Pots follow the lip of the roof; the brass watering can remains below.
	for j in 3:pot(-28+j*16,-79,j*3)
	for j in 2:pot(-26+j*17,-2,j+1)
	if winter:
		r(-34,-79,42,2,PAPER)
		r(10,-80,21,2,PAPER)
	garland(-33,-69,39)
	box(26,-13,10,11,TEAL)
	r(27,-12,6,3,JADE)
	line(26,-7,22,-13,JADE,2)
	for x in [-24,1]:r(x,-24,4,13,DARK)
	timber(-26,-29,32,7)
	timber(-26,-21,32,5)
	if active_hours:child(-11,-10,1,"read",true)
	for i in 3:
		var a:=fposmod(t*.23+.37*i,1.0)
		r(-33+roundi(5*sin(t*2+i)),-77+roundi(59*a),3,2,PINK)

func _roof(x:int,y:int,span:int,cloth:Color):
	for i in range(0,span,3):
		var half:=span-i
		var at:=y-roundi(i*.58)
		r(x-half,at,half*2+1,4,INK)
		r(x-half+1,at+1,half*2-1,2,cloth if i%2 else cloth.lightened(.21))
		if half>8:
			r(x-half+2,at+1,5,1,LIGHT)
			if winter:r(x+half-6,at,5,2,PAPER)
	r(x-span,y+3,span*2,3,DARK)

func _cabin(story:Dictionary):
	shadow(0,0,57)
	plank_floor(-55,-6,110)
	for j in 8:timber(-44,-64+j*6,88,7)
	for x in [-45,39]:post(x,-65,52)
	box(20,-87,11,23,DARK)
	r(19,-87,13,4,INK)
	for i in 3:
		var a:=fposmod(.26*t+.33*i,1.0)
		var x:=23+roundi(6*sin(a*4)+a*wind*3)
		r(x,-89-roundi(14*a),5+i,3,Color(PAPER,.6*(1-a)))
	_roof(0,-65,52,TEAL if outcome in [0,1] else RUST if outcome==2 else BLUE)
	box(-12,-53,24,39,INK)
	for j in 4:r(-10+j*5,-51,4,36,OAK if j%2 else EDGE)
	r(6,-34,3,3,GOLD)
	for j in 3:r(-6+j*5,-45+j%2*2,3,3,SUN)
	for x in [-38,16]:
		box(x,-52,22,23,DARK)
		r(x+2,-50,18,18,SKY.lerp(GOLD,night))
		r(x+10,-50,2,18,OAK)
		r(x+2,-42,18,2,OAK)
		r(x-1,-31,24,3,LIGHT)
		glow(x+10,-41,GOLD,19)
	lamp(0,-62)
	if outcome==1:
		r(-9,-33,7,1,DARK)
		r(-9,-30,5,1,DARK)
	elif outcome==2:
		garland(-43,-62,86)
		comic(-8,-52,2)
	elif outcome==3:
		r(-10,-51,18,36,NAVY)
		r(-10,-51,5,36,EDGE)
		r(-3,-49,9,32,Color("825043"))
	if outcome==3 or late:pot(33,-10,3)
	# The page fixed by the shutter records how the cabin was shared.
	comic(-37,-44,outcome)
	if story.get("leaked",false) and not story.get("healed",false):
		r(-12,-37,24,3,DARK)
		r(-2,-39,5,7,GOLD)
	if active_hours:
		stool(21,-6)
		child(21,-6,1,"read",true)
		if outcome==3:child(-21,-3,2,"wave")
	if late:paper(-9,-32)

func _paper_board():
	shadow(0,0,36)
	for x in [-34,27]:post(x,-60,60)
	box(-38,-65,76,57,DARK)
	r(-36,-63,72,53,EDGE if variant!=2 else TEAL)
	for j in 11:r(-34+j*6,-62,1,50,Color(INK,.12))
	timber(-40,-67,80,6)
	timber(-39,-13,78,6)
	for x in [-33,-10,13]:
		r(x,-58,19,6,RUST if x<0 else NAVY)
		for k in 3:r(x+3+k*5,-56,3,2,PAPER)
	# Three columns, one panel per story. The left and right columns also
	# change if a different project finishes after the board was put up.
	var stories:Array=Book.hero.together.get("stories",[])
	var game:int=stories[0].get("outcome",0) if stories.size()>=3 else 0
	var show:int=stories[2].get("outcome",0) if stories.size()>=3 else 0
	comic(-10,-50,outcome)
	box(-33,-50,19,22,PAPER)
	r(-31,-48,15,18,[BLUE,TEAL,NAVY,RUST,INK][game])
	if game==2:
		for u in [0,1,2]:r(-30+u*5,-45+u*4,3,3,SUN)
		line(-30,-33,-19,-46,PAPER)
		line(-19,-46,-19,-41,PAPER)
	else:
		r(-27,-47,8,4,PAPER)
		r(-26,-44,6,2,RED)
		if game!=4:ball(-23,-37)
		else:r(-30,-33,13,1,LIGHT)
	box(13,-50,19,22,PAPER)
	r(15,-48,15,18,[NAVY,TEAL,RUST,PURPLE,INK][show])
	if show==3:
		r(16,-46,13,13,SKY)
		r(17,-45,4,4,GOLD)
		line(18,-35,23,-41,TEAL,2)
		line(23,-41,28,-34,MOSS,2)
	elif show==2:
		line(25,-46,19,-39,SUN,2)
		line(19,-39,26,-40,SUN,2)
		line(26,-40,21,-32,SUN,2)
	elif show==4:
		r(17,-39,10,5,RUST)
		r(17,-34,10,1,LIGHT)
	else:note(21,-44,GOLD if show==1 else PAPER)
	for j in 4:
		var x:=-30+j*16
		r(x,-26,13,11,Color("f8dea6") if variant!=2 else [SKY,PAPER,PINK,SUN][j])
		r(x+4,-27,3,2,RED)
		for k in 3:r(x+2,-23+k*2,8-k,1,NAVY)
		r(x+1,-16,11,1+maxi(wind,0),PAPER)
	if variant==2:garland(-35,-68,70)
	if active_hours:child(31,2,2,"read")

func _cart(x:int,y:int,full:bool):
	var span:=26 if full else 15
	for k in [-span+3,span-4]:
		box(x+k-4,y-9,9,9,INK)
		r(x+k-2,y-7,5,5,EDGE)
		r(x+k,y-5,2,2,DARK)
	for j in 3:timber(x-span,y-24+j*5,span*2,6)
	timber(x-span-3,y-27,span*2+6,6)
	r(x+span,y-22,7,3,DARK)
	if not full:
		r(x-8,y-27,11,1,GOLD)
		r(x-11,y-17,5,3,EDGE)
		r(x+3,y-33,6,6,OAK)

func _market():
	shadow(0,0,47)
	if active_hours:child(-1,-12,3,"wave")
	for x in [-30,26]:post(x,-59,50)
	_cart(0,0,true)
	for j in 3:
		var x:=-22+15*j
		match j:
			0:
				box(x,-32,14,6,DARK)
				for k in 3:r(x+1+k,-33-k*2,12-k*2,2,GOLD if k%2 else LIGHT)
				r(x+4,-39,4,3,RED)
			1:
				box(x+3,-37,9,11,RUST)
				r(x+4,-36,7,6,RED)
				r(x+6,-42,2,9,PAPER)
				r(x+8,-40,5,4,GOLD)
			2:
				box(x+3,-39,11,13,TEAL)
				r(x+4,-37,1,9,SKY)
				r(x+7,-35,5,4,PINK)
		r(x+4,-24,8,5,PAPER)
		r(x+6,-22,4,1,RUST)
	if variant==2:
		for j in 10:
			var x:=-40+j*8
			var c:Color=RED if j%2==0 else PAPER
			r(x,-69,8,13,c)
			r(x,-66,8,3,Color(INK,.2))
			r(x,-56,8,4,c.darkened(.25))
			r(x+1,-52,6,2+wind,c.darkened(.32))
		r(-40,-70,80,2,DARK)
	else:
		timber(-34,-60,68,6)
		garland(-33,-57,65)
		if winter:r(-34,-61,67,2,PAPER)
	lamp(-31,-47)
	lamp(31,-47)
	if active_hours:child(-40,1,0,"idle")
	pot(37,-1,2)
	for j in 3:
		var a:=fposmod(t*.75+j*.33,1.0)
		r(1+roundi(sin(6*a+j)*2),-41-roundi(8*a),2,3,Color(PAPER,.75*(1-a)))

func _speaker(x:int,y:int):
	box(x-7,y-22,15,22,NAVY)
	for j in [6,16]:
		box(x-4,y-j-4,9,9,BLUE)
		r(x-2,y-j-2,5,5,INK)
		r(x-1,y-j-1,3,3,JADE if sin(t*9)>0 else NAVY)

func _empty_chair(x:int,y:int):
	stool(x,y)
	box(x-8,y-20,16,10,RUST)
	r(x-6,y-18,12,2,RED)

func _concert(story:Dictionary):
	shadow(0,0,56)
	var rock:=outcome==2
	var exhibit:=outcome==3
	var absent:=outcome==4 and not late
	box(-54,-63,108,56,NAVY if not rock else INK)
	timber(-57,-65,114,5)
	for side in [-1,1]:
		for j in 5:
			var x:int=side*(52-j*4)-2
			var height:=51-j*8
			r(x,-60,5,height,RUST if j%2 else RED)
			r(x,-60,1,height,DARK)
			r(x,-61+height,4,2,GOLD)
		r(side*47-6,-27,12,4,GOLD)
		lamp(side*41,-56)
	plank_floor(-56,-5,112)
	if exhibit:
		for i in 3:
			var frame:=(floori(t*.7)+i)%4
			comic(-32+i*23,-58,frame)
	elif rock:
		for s in [-1,1]:
			var x:int=s*23
			line(x,-57,x-8,-43,GOLD,4)
			line(x-8,-43,x+1,-46,SUN,3)
			line(x+1,-46,x-5,-33,GOLD,3)
			_speaker(s*42,-10)
	else:
		_empty_chair(-39,-4)
		_empty_chair(38,-4)
		note(-30,-51,SKY)
		note(26,-47,PINK)
	var lights:=3 if rock else 1
	for i in lights:
		var x:float=(i-(lights-1)*.5)*26
		var cx:=x+roundf(6*sin(t*1.8+i)) if rock else 0.0
		var tint:Color=[PINK,SKY,GOLD][i] if rock else SUN
		w.draw_colored_polygon(PackedVector2Array([Vector2(x-2,-60),Vector2(x+2,-60),Vector2(cx+23,-9),Vector2(cx-23,-9)]),Color(tint,.21))
		w.draw_rect(Rect2(x-3,-62,6,3),tint)
	if active_hours:
		child(-7 if rock else 0,-8,3,"sing" if outcome!=1 else "play")
		if outcome==1:
			box(-9,-28,14,15,EDGE)
			r(-6,-23,5,5,DARK)
			line(2,-22,18,-33,LIGHT,3)
			line(1,-21,19,-32,PAPER)
		if rock:
			child(19,-12,2,"play")
			box(10,-26,21,17,RUST)
			r(12,-25,17,3,PAPER)
			r(13,-14,15,3,RED)
			line(12,-26,18,-32+wind,EDGE,2)
			line(27,-26,23,-32-wind,EDGE,2)
		if not absent:
			for j in 3:
				var a:=fposmod(t*.64+j*.33,1.0)
				note(-30+roundi(7*sin(t+j)),-25-roundi(24*a),[PINK,SKY,GOLD][j])
		if late:child(29,-4,1,"wave")
	else:
		_speaker(25,-8)
		paper(-6,-30)
	if absent:paper(31,-27)
	if story.get("score",0)>0:
		for j in story.score:r(-9+j*7,-4,4,3,SUN)

func _pet(x:int,y:int,dog:bool,hiding:bool):
	var fur:=LIGHT if dog else PAPER
	var ear:=OAK if dog else EDGE
	var h:=y-(9 if hiding else 16)
	var wave:=roundi(2*sin(t*5.5))
	if not hiding:
		line(x+6,y-5,x+12,y-11+wave,INK,4)
		line(x+5,y-6,x+12,y-11+wave,ear,2)
		box(x-6,h+6,14,10,fur)
		r(x-5,h+7,11,2,RED)
		r(x,h+8,2,2,GOLD)
		r(x+1,y-3,1,3,INK)
	box(x-7,h,15,10,fur)
	for s in [-1,1]:
		var u:int=x+s*6
		box(u-2,h-1 if dog else h-4,5,8 if dog else 5,ear)
		r(x+s*3,h+3,2,1 if fposmod(t,3.7)<.16 else 3,INK)
	r(x,h+6,2,2,INK)

func _shelter():
	var build:Dictionary=Book.hero.together.get("build",{})
	var adopted:int=build.get("adopt",-1)
	var dog:=bool(adopted) if adopted>=0 else not bool(Book.hero.get("pet",0))
	shadow(0,0,52)
	for i in 8:
		var x:=-48+i*13
		box(x,-30,7,25,EDGE)
		r(x+1,-31,5,2,LIGHT)
	timber(-50,-23,98,6)
	for j in 6:
		timber(-27,-43+j*6,53,7)
		if variant==2:r(-26,-42+j*6,50,3,GOLD)
	_roof(0,-47,31,RED if variant==2 else TEAL)
	box(-14,-30,28,25,INK)
	r(-10,-33,20,6,INK)
	r(-13,-10,26,5,RUST)
	r(-11,-11,23,4,PINK)
	plaque(-13,-46,26,accent)
	r(-3,-40,7,4,PAPER)
	for j in 3:r(-5+j*4,-44+j%2,3,3,PAPER)
	if active_hours:
		child(-39,-1,1,"read",true)
		_pet(roundi(6+sin(t*1.3)*7),0,dog,false)
	else:
		_pet(0,-6,dog,true)
	if adopted>=0:
		r(19,-39,6,6,PINK)
		r(24,-39,5,6,PINK)
		r(21,-35,6,5,PINK)
		r(23,-31,2,2,PINK)
	box(20,-6,13,6,RED)
	r(22,-6,9,2,SKY)
	pot(40,0,1)
	lamp(-22,-35)
