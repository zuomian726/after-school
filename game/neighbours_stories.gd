extends RefCounted

const Profiles=preload("res://game/routes_profiles.gd")
# Art motif, room, activity, result, keepsake, memory, follow-up.
const THEMES=[
	[3,["花期小屋","Bloom Room"],["压一张花签","Press a flower"],["花瓣留下了一圈浅金色，连叶脉都印下来了。","A pale gold halo, right down to the veins."],["花期手册","Bloom diary"],["最早那一页没有日期。我把第一束没卖掉的花带回了家。","No date on page one. I brought home the first bouquet nobody bought."],["你压的那朵还留着香味。来闻闻。","The flower you pressed still has its scent. Here."]],
	[24,["末班车阁楼","Last Bus Loft"],["画一条夜班线","Trace a night route"],["把你家也连上了，路过的时候我会按两下喇叭。","There’s your stop. Listen for two short beeps."],["旧线路图","Old route map"],["这条虚线是我第一天迷路的地方。那天全车人一起给我指路。","That dotted line is where I got lost on day one. The whole bus helped."],["昨天绕到那条街，居然还有人认得我。","Someone on that street still remembered me yesterday."]],
	[23,["纸页阁楼","Paper Loft"],["排一页小报","Set a tiny newspaper"],["把书虫画到报头上吧。它才是第一个读者。","Put a bookworm on the masthead. Our first reader."],["创刊号","First edition"],["我只印了两份。有一份借出去，到今天都没回来。","I printed two. One went out on loan and never came back."],["借走那份的人寄来了续集，足足有八页。","The borrower sent a sequel. Eight whole pages."]],
	[15,["薄荷茶间","Mint Room"],["试配薄荷饮","Blend mint tea"],["先尝一小口。你放的那片薄荷正好压住苦味。","A tiny sip. Your mint leaf took the bitter edge off."],["试味杯","Tasting cup"],["杯沿这条线是给我自己的提醒。再忙也得留半杯给自己。","That line reminds me to save half a cup for myself on busy days."],["我照你的配方泡了一壶，第一次喝到凉。","I brewed your blend and sat with it until it went cold."]],
	[2,["针线角","Sewing Nook"],["编一根挂绳","Braid a cord"],["把绳头穿过去，钥匙就不会掉到柜缝里了。","Pull the end through. No more keys behind the cabinet."],["彩线盒","Thread box"],["每修好一件东西就留一截线。有时我能靠颜色想起失主。","A thread from every repair. Sometimes the color brings a face back."],["你那根绳子帮我找回三次钥匙了。","That cord saved my keys three times already."]],
	[11,["黄油小间","Butter Kitchen"],["给派皮捏花边","Crimp a pie crust"],["认得出哪半圈是你捏的。像一排小脚印。","I know your half. It looks like tiny footprints."],["旧食谱","Old recipes"],["书上有个手印，是我站在凳子上偷尝糖霜留下的。","I stood on a stool to steal icing. That’s my handprint."],["今天有人点名要那款小脚印派。","Someone asked for the footprint pie by name today."]],
	[13,["回声屋","Echo Room"],["接一段节拍","Trade beats"],["最后空了一拍，楼上的脚步刚好补上。","We missed a beat. A footstep upstairs filled it."],["暗号本","Signal book"],["小时候隔着墙敲三声，就有人回我两声。意思是还醒着。","Three taps through the wall, two taps back. Still awake."],["昨晚楼上敲了咱俩那段，我听出来了。","Upstairs tapped our rhythm last night. I knew it instantly."]],
	[0,["远方来信","Letters Home"],["折一封船信","Fold a boat letter"],["船头写上地址，船尾再签个名字。","Address on the bow. Sign your name on the stern."],["蓝色信箱","Blue letterbox"],["搬来时行李箱塞不下它。我就一路抱着，坐了三趟车。","It wouldn’t fit in my suitcase. I held it for three bus rides."],["家里回信了，也是一艘船。刚好能并排停。","Home sent a boat back. They fit side by side."]],
	[7,["晨跑小屋","Dawn Room"],["试试手动计时","Time a sprint"],["再来一遍！这回我保证不偷看秒数。","Again! This time I promise I won’t peek."],["旧秒表","Old stopwatch"],["第一次跑完一整圈，我忘了按停。那天的纪录有六个小时。","I forgot to stop it after my first lap. Six hours."],["这回按停了。比六小时快了不少。","I stopped it this time. A little under six hours."]],
	[18,["红幕阁楼","Curtain Loft"],["选一段开场曲","Pick an overture"],["等唱针落下再开口。就这样，刚好赶上第一句。","Wait for the needle. There, right on the first line."],["旧唱片","Old record"],["第一次登台我忘了词。乐手把前奏弹了四遍，一直等我。","I forgot my first line. The band played the intro four times for me."],["昨天轮到我等新人了。只用了两遍。","Yesterday I waited for the new kid. Only two takes."]],
	[17,["暗房一角","Darkroom"],["挑一张底片","Pick a negative"],["这张别裁了。玻璃上能看见你举着相机的样子。","Keep the edge. There’s your reflection with the camera."],["第一卷胶片","First roll"],["那时候只拍空街。怕有人看镜头，更怕有人冲我笑。","I only shot empty streets. A glance scared me. A smile even more."],["我洗了两张。玻璃上的你，留一张给你。","Two prints. Keep one with your reflection."]],
	[5,["更衣室一角","Team Corner"],["排一场轮换","Plan substitutions"],["最后一格留给替补，每个人都能上场。","Save the last square for the bench. Everyone gets a turn."],["战术本","Playbook"],["第一页写的全是鞋码。有人怕麻烦，宁肯穿小一号。","Page one is shoe sizes. Some kids squeeze into small shoes to save trouble."],["新队员第一次主动来换鞋了，正好有合脚的。","The rookie finally asked for new shoes. A perfect fit."]]
]

static func theme(index:int) -> Array:
	return THEMES[(index-25)%12]

static func line(index:int,field:int) -> String:
	if field==1:return Book.pick("进来坐吧。刚才我还在想，%s。","Come in. Here’s what I’ve been up to — %s.")%Profiles.ERRANDS[index-25][1+Book.locale]
	if field==2:return Book.word(Book.db.residentsLines[(index-25)%12])
	return Book.word(theme(index)[1 if field==0 else field-1])

static func answer(index:int) -> String:
	return Profiles.ERRANDS[index-25][5+Book.locale]
