extends RefCounted

# One cycle goes from a right heel strike to the next right heel strike.
# Progress comes from displacement after sliding and collision resolution.
var phase:=0.0
var weight:=0.0
var run:=0.0
var pace:=0.0
var heading:=Vector2.DOWN
var walking:=false
var stride:=0.0
var rhythm:=1.0
var facing:=0
var hold:=0.0
var _lead:=0.0
var _student:=false
var _reverse_distance:=0.0

func _init(person:int=-1):
	_student=person>=0
	if _student:
		_lead=.5 if person%2 else 0.0
		rhythm=.94+(person*7%13)*.01
	phase=_lead+.25

func reset():
	phase=_lead+.25
	weight=0
	run=0
	pace=0
	stride=0
	_reverse_distance=0
	walking=false

func advance(motion:Vector2,dt:float,height:float,sprint:bool=false) -> bool:
	if dt<=0:return false
	var travel:=motion.length()
	var speed:=travel/dt
	if speed<(10.0 if _student else 5.0) or travel>height*1.35:
		weight=move_toward(weight,0,dt*8)
		walking=false
		if weight<=0.0:reset()
		return false
	var first:=weight<=0.0
	var forward:=motion/travel
	# A short correction around another walker must not mirror an entire
	# sprite. Require a few pixels of consistent reversal for NPCs only.
	var alignment:=heading.dot(forward)
	if first:
		heading=forward
		_reverse_distance=0
	elif alignment<-.35:
		_reverse_distance+=travel
		if not _student or _reverse_distance>=minf(5.0,height*.035):
			heading=forward
			_reverse_distance=0
	else:
		_reverse_distance=0
		heading=heading.lerp(forward,1.0-exp(-dt*24.0)).normalized()
	walking=true
	pace=speed if first else lerpf(pace,speed,1.0-exp(-dt*13.0))
	var fast:=float(sprint)
	run=move_toward(run,fast,dt*7.5)
	var length:=lerpf(.64,1.02,run) if _student else lerpf(1.02,1.34,run)
	# A short errand uses smaller steps. In large rooms the same character
	# covers fewer body lengths, so the stride changes along with perspective.
	var cycle:=lerpf(.78,.49,run) if _student else .92
	stride=clampf(pace/height*cycle,.31*length,length)*rhythm
	var beat:=floori(phase*2)
	phase=fposmod(phase+travel/(height*stride),1.0)
	weight=move_toward(weight,1,dt*12)
	return beat!=floori(phase*2) and weight>.35

func direction(previous:int) -> int:
	if not walking:return previous
	var x:=absf(heading.x)
	var y:=absf(heading.y)
	# Stay on the current axis inside the diagonal band. Unlike a weight
	# threshold this stays stable for the entire acceleration and stop.
	var horizontal:=x>y if absf(x-y)>.16 else previous>=2
	return (2 if heading.x>0 else 3) if horizontal else (0 if heading.y>0 else 1)

func orient(dt:float,engaged:bool,focus:int=-1):
	if walking:
		facing=direction(facing)
		hold=.66+rhythm*.27
	else:
		hold=maxf(0,hold-dt)
		# A stop has no implicit direction. The legacy two-argument talk
		# call still requests a front pose when no speaker position is known.
		if weight>0:return
		if engaged:facing=focus if focus>=0 else 0
		elif hold<=0 and focus>=0:facing=focus

# x = fore/aft position relative to the hips, y = toe clearance.
# Match the ground at mid-stance. Ease near heel strike and toe-off so
# the ankles stay within reach without stretching either leg.
func foot(side:int) -> Vector2:
	var t:=fposmod(phase+(.5 if side<0 else 0.0),1.0)
	var contact:=lerpf(.52,.38,run)
	if t<contact:
		var x:=1.0-2.0*t/contact
		var curve:=.48 if _student else lerpf(.365,.20,run)
		return Vector2(x+curve*x*(1.0-x*x),0)
	var swing:=(t-contact)/(1-contact)
	return Vector2(-cos(PI*swing),sin(PI*swing))

func rise() -> float:
	return weight*(.5-.5*cos(phase*TAU*2.0))

func sway() -> float:
	return weight*sin(phase*TAU)
