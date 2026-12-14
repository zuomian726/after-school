extends RefCounted

# 每个地点两个实际分支。每支各有对玩家做法、对回访结果的两种回应。
const REACTIONS=[
 ["两下，像在说「我在」。|八双手里，最后那双一定特别困。|夜里学猫头鹰，还真像个暗号。|真猫头鹰比你抢先了？这场算它赢！","Two taps. Like saying “I’m here.”|Eight pairs of hands. Last pair must’ve been sleepy.|An owl call makes a fine night signal.|A real owl beat you to it? Give it the win!"],
 ["山顶养鱼，亏你想得出来！|给它画河的人也太懂你了。|白布一吹，是不是很像吐司？|面包师连认领的证据都掉在纸上了。","A fish on a peak. Brilliant!|Whoever drew that river gets you.|White patch. Did it look like toast?|Those bakers even left crumbs as evidence."],
 ["一长两短，闭着眼也好认。|连厨师都醒了，早饭有着落啦。|敲完五下我一定会竖起耳朵等。|最后那拍留给最小的，真好。","Long short short. Easy with eyes shut.|Even the cook woke up. Breakfast saved!|After five taps I’d wait for another.|Last beat saved for the smallest kid. Nice."],
 ["水走短管，声音也跟着跑快了吧。|呱！我也补上半声。|选长管的人最有耐心。|青蛙打嗝？等一下，我才反应过来！","Short pipe. Quick sound too?|Ribbit! There’s my half.|Long pipe takes patience.|A frog burp? Wait, now I get it!"],
 ["尾巴当毯子，真省事。|木头逗号？那谁接着写下一句？|伸手讨东西，跟真的一样。|那颗榛子比木头手心还大吧。","Tail as blanket. Efficient.|Wooden comma? Who writes the next line?|Little begging paws. So lifelike.|Bet that hazelnut barely fit."],
 ["一封信只写猫，我能读三遍。|外套主人还惦记着别吵醒它呢。|写新路挺好，出门的人最关心。|以前得绕六个坑？推车的人终于能松口气了。","A letter about one cat. I’d read it three times.|Even the coat owner wants the cat to sleep.|New road news matters to travelers.|Six potholes! What a relief with a stroller."],
 ["慢慢划，我听了就不急了。|聊着早饭走完最后一段，多自在。|压轴的就该最后出场嘛。|游得快的都留下等那面旗啦？","Paddle slowly. That calms me down.|Finishing over breakfast talk sounds lovely.|Save the grand finale for last.|Even the fast ones stayed for the flag?"],
 ["梨配姜，甜里有一点点辣。|送货路上连手都暖了，真想尝一口。|薄荷和梨，听着就凉快。|半片面包也分，肯定是想让下个人尝到。","Pear with ginger. Sweet with a kick.|Warm hands on a delivery ride! I want some.|Mint and pear sounds cool.|Sharing the last half slice. Must’ve wanted everyone to taste it."],
 ["走也算数，这句我想记下来。|今天一棵杉树。已经有第一站了。|提醒人抬头，比催人快点好。|倒挂那只松鼠也正好看见你了吧？","Walking counts. Keeping that line.|One fir today. A first stop already.|Look up beats hurry up.|Did that upside-down squirrel see you too?"],
 ["球拍里的纸兔，耳朵放得下吗？|丢了六球还吃光胡萝卜，心态真稳。|月亮挂在球拍里，白天也看得见了。|下雨也能看月亮荡秋千！","Did the bunny ears fit that racket?|Six misses. Still ate the carrots. Good attitude.|A moon you can see by day.|Moon swings even in the rain!"],
 ["追着太阳跑，比记左右容易。|守门员一句话就指对了路。|一个球门一座小房子，好记。|平局两家都亮灯，我喜欢这个比分。","Chasing the sun beats remembering left and right.|One shout from the keeper did it.|Little house for a goal. Easy.|Both houses lit for a tie. My kind of score."],
 ["换人时鼓掌，两个人都能听见。|一上一下同时鞠躬，那画面真棒。|空出的那拍刚好能喘口气。|下一拍还没到就站起来了？真想给他鼓掌。","Both players can hear a substitution cheer.|Two bows together. What a picture.|A beat of space to breathe.|Back up before the beat? I’d cheer for that."],
 ["芦苇丛最好认，风一吹就点头。|我想看看鸭子怎么爬那架小楼梯。|平石头给小鸭落脚正好。|第六个点自己走了条路，我喜欢它。","Reeds nod in the breeze. Hard to miss.|I want to see ducks climb those stairs.|Flat stone for little feet. Perfect.|Dot six took its own path. I like that one."],
 ["手掌拢住铃，只有近处听得见。|拖鞋一双没动，孩子们真没醒啊。|指尖那一下，像在试琴。|面包弹出来的声音！一听就饿。","A cupped bell rings only nearby.|No slippers moved. Kids slept through it.|A fingertip tap like testing a key.|A toaster popping! Now I’m hungry."],
 ["电只够一句，先找失主，靠谱。|那两只手套明天能团聚了。|场馆也有天气？这台我爱听。|更衣室局部有雾！我也想投一条。","One line of power for lost and found. Good call.|Those gloves get a reunion tomorrow.|Indoor forecast? I’m tuning in.|Locker room fog! I want to send one in."],
 ["空椅子摆在封面，谁都能坐。|有人添了第二把，书也有人一起读了。|露条门缝，最让人想翻开。|那行字好像真的在等人进来。","An empty seat on the cover for anyone.|A second chair and a reading partner too.|A crack in a door makes me want to peek.|That line sounds like it really was waiting."],
 ["长耳朵，坐在后排也看得清。|手偶捂眼睛，孩子还给它报落点！|给袜子缝牙？小心它咬你。|只在暂停吃毛巾，还挺守规矩。","Long ears visible from the back.|Kids calling shots for a puppet covering its eyes!|Teeth on a sock? Watch your fingers.|Towels only at timeouts. Well behaved."],
 ["狐狸望着校门，新生一回头就能看见它。|那么多双鞋，得有多少人在等啊。|狐狸也想去球场看看吧。|那句坐场边也欢迎，应该再写大一点。","A fox at the gate for newcomers to spot.|All those shoes. So many people waiting.|Maybe the fox wanted to watch a game.|Make that welcome for sideline seats even bigger."],
 ["记助攻，就能看见谁先传的球。|没进球也画了箭头，记得真细。|记欢呼？那可得削好多支铅笔。|全场站起来算一次很长的，记得太妙了。","Count assists to see who passed first.|Arrows even for misses. Thorough!|Counting cheers takes lots of pencils.|A standing crowd as one long cheer. Perfect."],
 ["半圆好，坐下就能看见别人的脸。|小纽扣当茶几，棋盘得有多小？|朝着湖，想发多久的呆都行。|两颗松果不说话也坐得住。挺好。","A half circle lets you see faces.|Button table. How tiny is the chessboard?|Face the lake and daydream.|Two pine cones happy in silence. Nice."],
 ["回头见，好像小船会答应你。|它回来碰手指那一下，像在打招呼。|星期八，我也想多出这样一天。|多出来的那天就留给船匠和女儿吧。","See you soon. Sounds like a promise.|A tap on your finger to say hello.|An eighth day! I want one too.|Save that day for the builder and his daughter."],
 ["稻草人当房东，房客还真不怕它。|每月一首歌，这房租我也交得起。|指挥好啊，稻草人手臂举得最稳。|麦秆一点头就开唱，太想听了。","Scarecrow landlord. Brave tenants.|A song a month. Rent I could afford.|Steadiest arms for a conductor.|One nod of straw and the concert begins!"],
 ["给豌豆指条直路，它肯听吗？|偏要拐向窗帘。真是有主意。|绕圈长的豌豆，我想看看。|卷须拉钩，连豆苗都有约定了。","Straight up. Did the pea listen?|Curved toward the curtain anyway. Independent.|A pea growing in circles. I want to see.|Tendrils linking pinkies. Even peas make promises."],
 ["软布夹上，风铃应该轻多了。|小宝宝睡着了，大人也终于能睡一会儿。|换木头，风吹过来会很轻吧。|路过的人都会哼了？那真成曲子了。","Soft cloth must’ve hushed the chimes.|Baby asleep. A nap for the grown-ups too.|Wood for a gentler chime.|People humming along? A real tune!"],
 ["一把伞下给朋友留一半，多好。|一大一小两对脚印，挨得真近。|晚一天还，赶路的人就不用跑了。|多出来那把伞，也是句谢谢。","Half an umbrella for a friend. Nice.|Big and little footprints side by side.|One more day. No need to rush.|That extra umbrella says thanks too."],
 ["格纹补丁配书包，很有上学的样子。|用纽扣下棋，坐车也能接着下。|星星盖住破洞，比原来还亮。|最大那颗星是鼻子？怪兽有点可爱。","Checks on a schoolbag. Classic.|Button chess. Keep playing on the bus!|Stars make that hole shine.|Biggest star for a nose? Cute monster."],
 ["九秒拍背影，得等一个舍不得走的人。|第十秒才说的谢谢，反而最让人记得。|空椅子也能演一场戏。|最后一把弹起来才鼓掌，观众真懂它。","Nine seconds for somebody slow to leave.|That thank-you in second ten is what sticks.|Empty seats can put on a show.|Waiting for the last seat to clap. What an audience."],
 ["最后慢一圈，就不会错过挥手了。|连拿相机的家长都挥手了呀。|停下来拍照，大家就都能入镜。|木马没糊，手倒全成了扇子！","One slow turn. Enough time to wave.|Even the parents holding cameras waved!|A stop for a photo gets everyone in.|Sharp horses, blurry fan hands!"],
 ["空房很多，听着真像家旅馆。|数字减一，第一位房客入住啦。|给小蜂写安静提示，得用多小的字呀。|连放大镜都有软垫。观察员真听话。","Vacancies. Sounds like a real hotel.|Minus one. First guest checked in!|Tiny quiet sign for tiny bees?|A padded magnifier. Observers took it seriously."],
 ["尾巴长些，躲在箱里也够得着。|轮到猫拿尾巴逗你了！|沙沙纸，隔着箱子也听得见。|翻一页回一声，猫也在读书吗？","Long tail within reach from inside.|Cat’s turn to tease you!|Crinkly paper carries through cardboard.|A reply to every page. Reading along?"],
 ["垂耳兔最有认头，一眼就挑得出。|小狗发现面包跟自己长一样，会怎么想？|两只靠一起，出炉就有伴了。|只收一只的钱，两只小兔都能回家了。","A floppy ear stands out.|What will the dog think of its bread twin?|Two bunnies together from the oven.|One price so both bunnies get home."],
 ["跟着水柱变速，乐手得盯紧点。|第一排用报纸挡水也不走，真爱听。|用路人的脚步打拍子，谁都能加入。|等红灯的人越多，曲子越长？","Playing to water takes sharp eyes.|Newspaper shields! Front row really wanted to stay.|Footsteps let everyone join in.|Longer song for a bigger crowd at the light?"],
 ["酸黄瓜单独装，夜里吃还脆。|凌晨三点那声咔嚓，光想就饿。|切两半，忙的时候还能分两次吃。|两张餐巾纸，那顿饭有人陪了。","Pickles packed separately stay crisp.|That three AM crunch. Now I’m hungry.|Two halves for two breaks.|Two napkins. Company for dinner."],
 ["门口有只像素猫，进门先跟它打招呼。|门铃响个不停，它哪有空眨眼！|排队有人陪，等得就没那么久。|两只爪子都伸过来，是要跟你击掌吧。","I’d greet that pixel cat first.|Bell keeps ringing. No time to blink!|Company makes a queue shorter.|Both paws out. Double high five?"],
 ["左右分开找，确实快一半。|原配本来就不同色，难怪一直没找着。|鞋底的花纹也能当签名呀。|顺着恐龙脚印找鞋，简直像寻宝。","Left and right. Half the search.|Mismatched from the start! No wonder.|Sole prints as signatures. Clever.|Following dinosaur tracks for shoes. A treasure hunt!"]
]

static func exchange(tale:Array,site:int,branch:int) -> PackedStringArray:
	var subject:=Book.word(tale[0])
	var answers=Book.word(REACTIONS[site]).split("|")
	var chosen=Book.word(tale[3+branch*2])
	var ending=Book.word(tale[1])
	return PackedStringArray([subject,Book.pick("你刚说的「%s」，哪一段你记得最清楚？","That story about the %s… what stuck with you?")%subject,
		Book.pick("我选了「%s」","I picked “%s”")%chosen,answers[branch*2],
		Book.pick("后来看到的%s","Finding the %s")%ending,answers[branch*2+1]])
