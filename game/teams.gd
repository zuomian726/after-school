extends "res://game/fieldwork.gd"

const Greetings=preload("res://game/greetings.gd")
const ClubEvents=preload("res://game/club_board.gd")

func season_index(sport:int) -> int:
	return Book.today.grade*5+sport

func squad(sport:int):
	var team=db.teams[sport]
	var slot=season_index(sport)
	var stage=hero.league[slot]
	var rank=hero.position[sport]
	var member=hero.club==sport
	var stack=panel(Book.word(db.clubs[sport])+"  ·  "+Book.word(team.coach),Callable(self,"activities"),1116,662)
	var row=HBoxContainer.new()
	row.add_theme_constant_override("separation",22)
	stack.add_child(row)
	photo(row,staff_portrait([4,8,9,10,11][sport]),Vector2(158,161),Book.word(team.hint))
	var side=column(row)
	text(side,Book.word(team.hint),22,INK,true)
	text(side,(Book.word(db.roles[rank]) if member else local("来访球员","Visitor"))+"    "+local("专项 ","Skill ")+str(hero.skills[sport])+"    "+local("本季 %d 胜 / %d 场","Season · %d wins / %d games")%[hero.medals[slot],stage],20,TEAL)
	var training=flow(side)
	text(training,local("训练重点","Focus"),19)
	for stat in 3:
		var attribute=team.focus[stat]
		action(training,Book.word(db.attributes[attribute])+" "+str(hero.attributes[attribute]),func():
			hero.drills[sport]=stat
			Book.save()
			squad(sport),hero.drills[sport]==stat)
	var abilities=flow(stack)
	if member:
		var names=PackedStringArray()
		for who in ClubEvents.roster(sport):names.append(Book.person(who))
		text(stack,local("社员  ·  ","Roster  ·  ")+" / ".join(names),19,TEAL,true)
	text(abilities,local("招牌动作 · 专项 3 级解锁","Signature · Skill 3"),20,TEAL)
	for move in 2:
		action(abilities,Book.word(team.signature[move]),func():
			hero.specialty[sport]=move+1
			Book.save()
			squad(sport),hero.specialty[sport]==move+1).disabled=hero.skills[sport]<3
	if not member:
		text(stack,local("试课也能提升专项。正式加入后，可以跟队参加联赛。","Trials build skill too. Join the team to enter its league."),21,TEAL,true)
		return
	if rank<3:
		var threshold=4*(rank+1)
		var promotion=flow(stack)
		var required_grade=mini(rank+1,2)
		action(promotion,local("申请","Apply · ")+Book.word(db.roles[rank+1]),func():
			hero.position[sport]=rank+1
			for who in team.players:
				hero.respect[who]+=2
				Book.remember(who,Book.word(db.clubs[sport])+" · "+hero.name+" · "+Book.word(db.roles[rank+1]))
			Music.chime(0)
			Book.save()
			squad(sport)).disabled=Book.today.grade<required_grade or hero.skills[sport]<threshold or stage<rank+1
		text(promotion,Book.word(db.grades[required_grade])+local("起 · 专项 %d · 本季参赛 %d 场","+ · Skill %d · %d league games")%[threshold,rank+1],19)
	var season=local("校友杯","Alumni Cup") if Book.today.grade==4 else local("校际联赛","School league")
	if stage<3:
		var opponent=4 if Book.today.grade==4 else stage
		var tactics=(opponent+sport+Book.today.grade)%3
		text(stack,season+"   %d / 3    "%[stage+1]+Book.word(db.opponents[opponent])+"    ·    "+local("建议战术 ","Try ")+Book.word(team.plays[tactics]),21,RED,true)
		var matches=flow(stack)
		if sport>=2 and Book.today.weather in [3,5]:text(matches,local("天气不佳，联赛延期。","Poor weather. Fixture postponed."),20,TEAL)
		elif hero.energy<10 or hero.skills[sport]<1:text(matches,local("需要 10 体力并至少练习一次。","Train once and keep 10 energy in reserve."),20,TEAL)
		else:
			for mode in 3:action(matches,Book.word(db.matchModes[mode]),Callable(self,"play").bind(sport,mode+1,true),mode==0)
	else:text(stack,season+"   "+(local("★ 三战全胜！","★ Champions!") if hero.medals[slot]==3 else local("赛季结束。去看看纪念册吧。","Season complete. Open the yearbook.")),22,RED,true)
	if hero.teamChoice[sport]:
		text(stack,Book.word(team.ending[hero.teamChoice[sport]-1]),22,TEAL,true)
	elif hero.skills[sport]>=2:
		text(stack,Book.word(team.dilemma),21,INK,true)
		var answers=flow(stack)
		for choice in 2:action(answers,Book.word(team.answers[choice]),team_decision.bind(sport,choice),true)
	else:text(stack,local("专项达到 2 级后，队员有话想跟你说。","Reach skill 2 to hear from a teammate."),19,TEAL,true)

func team_decision(sport:int,choice:int):
	if hero.teamChoice[sport] or hero.club!=sport or hero.skills[sport]<2:return
	hero.teamChoice[sport]=choice+1
	var team=db.teams[sport]
	hero.trust[team.players[1-choice]]+=2
	for player in team.players:
		hero.met[player]=true
		Book.remember(player,Book.word(team.ending[choice]))
	Book.save()
	squad(sport)

func settle_match(score:int,total:int,sport:int,mode:int,league:bool):
	Book.Together.daily(1)
	var team=db.teams[sport]
	var stat=team.focus[hero.drills[sport]]
	var gain=mini(99-hero.attributes[stat],1 if mode else 2)
	hero.skills[sport]+=1
	hero.energy=maxi(0,hero.energy-10)
	hero.guide=3
	hero.attributes[stat]+=gain
	var caption=Book.word(db.clubs[sport])+"    %d : %d"%[score,total-score]
	var summary=Book.word(team.coach)+" · "+Book.word(db.attributes[stat])+" +%d   "%gain+local("专项能力 +1","Skill +1")
	if mode:
		var won=score>total/2.0
		hero.matches+=1
		if won:hero.wins+=1
		hero.matchDay[sport]=int(hero.day)
		hero.results[sport]=1 if won else 2
		if league:
			var slot=season_index(sport)
			hero.league[slot]+=1
			if won:hero.medals[slot]+=1
			summary+=local("   本季 %d 胜 / %d 场","   %d wins / %d games")%[hero.medals[slot],hero.league[slot]]
			if hero.medals[slot]==3:summary+=local("  ★ 夺冠","  ★ Champions")
		for who in ClubEvents.roster(sport):
			ClubEvents.teamwork(who,4)
			if who<25:
				hero.respect[who]+=1
				if not won:hero.trust[who]+=1
			Book.remember(who,Book.dateline()+" · "+caption)
	elif hero.club==sport:
		for who in ClubEvents.roster(sport):
			ClubEvents.teamwork(who,3)
	Book.advance(75 if mode else 45)
	School.process_time()
	if hero.club==sport:
		var points=ClubEvents.credit("体育",false)
		if points:summary+=local("  ·  体育加分 +%d","  ·  PE credit +%d")%points
	Book.save()
	var stack=panel(caption,Callable(self,"activities"),960,347,true)
	text(stack,summary,21,TEAL,true)
	if mode:
		var sender=team.players[(hero.matches+sport)%3]
		var line=Greetings.match_line(sender,hero.results[sport]==1)
		text(stack,Book.person(sender)+"  ·  "+line,23,INK,true)
		action(flow(stack),local("聊聊刚才那一球","Talk about the last play"),chat.bind(sender,line,9 if hero.results[sport]==1 else 2))
	action(stack,local("去找教练","See coach"),squad.bind(sport),true)
