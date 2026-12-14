extends RefCounted

# 与 town.json 人物编号对应。每种语言依次是话题、开场、两组（玩家回答、
# 当场回应、过一阵的消息）、玩家追问、收尾。开场不需要知道任何家庭线索。
const TALKS=[
 # 莉莉
 ["纸船邮局|还记得怎么折船吗？我想开家水上邮局。第一封信寄给谁？|寄给湖里的鱼|那得用铅笔写，墨水一下水就跑了。|给鱼的信折好了。邮票画了条蚯蚓，会不会有点失礼？|寄给明年的我们|那我得留一份底稿。你小时候可会赖账了。|我在写给明年的信里描了手掌。到时候咱俩比一比。|邮局有印章吗？|有呀。瓶盖刻的小枫叶，盖出来永远是反的。",
  "Boat mail|Still know how to fold a boat? I’m opening a floating post office. Who gets the first letter?|The fish in the lake|Pencil, then. Ink would swim right off.|Fish mail folded! I drew a worm on the stamp. Is that rude?|Us, a year from now|I’ll make a copy. You used to deny everything.|I traced my hand in our letter to next year. We can compare sizes then.|Got a postmark?|A maple leaf on a bottle cap. Always comes out backwards."],
 # 伊森
 ["罚球怪招|说真的，罚球前一定要拍三下？我偏想改个规矩。|一下就投|够狠。连我自己都猜不到什么时候出手。|你说拍一下。我试了，球进了，手还在空拍第二下。|试试数倒数|三、二、一。行，像压哨球，我擅长。|倒数到二就有人跟着喊了。一帮人，嗓门倒挺大。|那还改吗？|改啊。总得练到有人起哄也能进。你负责起哄。",
  "Free throws|Who says I have to dribble three times before a free throw? Pick a new rule.|One bounce. Shoot.|Bold. Even I won’t see that shot coming.|One bounce worked. Swish. My hand still went for bounce two.|Count down|Three, two, one. A buzzer beater. My specialty.|By two the whole sideline was counting with me. Loud bunch.|Keeping the rule?|Yeah. Gotta make it with hecklers too. That’s your job."],
 # 克洛伊
 ["鞋带暗号|练垫球时老有人转反。我想给两边鞋带配个暗号，你帮我挑！|左边叫番茄|右边炒蛋！完了，喊一次饿一次。|我喊番茄的时候，整排都先看了一眼午餐袋。|右边打双结|哦，用手也摸得出！我给自己先扎一个。|右边的双结救了我一回。原来转反最多的是我呀。|你来喊一遍？|预备，向左……哎你看，我这回脚先动了！",
  "Lace signals|We keep turning the wrong way on digs. Help me give our laces code names!|Tomato on the left|Egg on the right! Now I’ll get hungry every drill.|I called tomato and the whole row looked at their lunch bags.|Double knot on the right|I can feel that one! I’ll do mine first.|That double knot saved me. Turns out I was going the wrong way most often.|Call one for me?|Ready, left… Look! My feet got it before my head did!"],
 # 诺亚
 ["风的动词|球门里空空的，网却动了一下。风在做什么？我想借个动词。|在扑救|扑救。嗯，两个很急的音。句号都得跟着滚。|我写了「风扑出一球」。读到这里，我下意识抬了下手。|在晾衣服|把天空拧干，搭上去。好，我有下一句了。|晾在球网上的天空，滴下来一小片云。你的动词真好用。|也读读开头吧|「散场了，球门还留在原地。」接下来才轮到风。",
  "A verb for wind|An empty goal. A ripple in the net. What’s the wind doing? Lend me a verb.|Making a save|Save. Such a quick word. Even the period rolls away.|I wrote “The wind saves a shot.” My hands went up as I read it.|Hanging laundry|Wring out the sky and hang it up. There’s my next line.|From the sky on the net, one small cloud drips down. Good verb.|Read the opening too?|“Game over. The goal stays put.” Then the wind gets its turn."],
 # 麦迪逊
 ["松鼠素描|我在画松鼠。它坐不住。……先画哪儿？|先画大尾巴|嗯。脑袋换三回方向，尾巴还搁那儿。|尾巴画好了。纸太小，剩下那只松鼠只挤进去两只耳朵。|先画它抱的坚果|聪明。它换个地方，画也能跟着搬。|从坚果开始画的。画到一半，坚果没了。……挺香吧。|给画起个名？|《请勿催稿》。写给它，也写给我。",
  "A squirrel sketch|Trying to draw a squirrel. It won’t sit still. …Where would you start?|That big tail|Mm. Three turns of the head. Tail hasn’t moved.|Finished the tail. Only had room for two ears after that.|The nut in its paws|Clever. If it moves, the drawing can go too.|Started with the nut. Halfway through, no more nut. …Must’ve been good.|Title for the sketch?|“No Deadlines.” For both of us."],
 # 梅森
 ["空白一格|我把一次进攻画成了六格漫画。最后一格，你想看什么？|画没拿球的人|那我得把镜头拉远一点。好几个动作，站近了看不到。|你说画没拿球的。画完发现，五个人里四个都在帮忙。|画鞋底|吱——这声我能画。急停的时候有条黑印子。|最后那格全是鞋印。有人顺着它，把整套跑位走了一遍。|你画在哪格？|每一格。边上那支没盖帽的笔就是我。",
  "Last panel|I drew a play in six panels. What do you want to see in the last one?|Players off the ball|I’ll need a wide shot. You miss things close up.|Drew the ones without the ball. Four out of five doing the work.|Shoe soles|Squeak. I can draw that. Black skid marks at every stop.|That panel’s all scuffs now. Someone followed them through the whole play.|Which panel are you in?|All of them. See that uncapped pen at the edge? That’s me."],
 # 佐伊
 ["半场队名|给我的街球队起个名！最好是对手念出来就想笑的，省得他们绷着脸。|柠檬籽队|小，硬，还特别难捞。行啊你！|柠檬籽队有队徽了。一杯水，五颗籽，两颗还在替补席。|篮板维修队|听着就像能把球拍到街对面去。够响亮！|有人真拎着扳手来找维修队了。我说我们只管抢板！|队长有啥待遇？|收球，捡球，买冰。怎么，你还想当？",
  "Pickup team|Name my pickup team! Make the other side laugh when they say it. Bunch of serious faces.|Lemon Seeds|Small, tough, impossible to scoop out. Sold!|Lemon Seeds logo’s done. Five seeds in a glass, two more on the bench.|Backboard Repairs|Sounds like we can swat a ball clear across the street!|Somebody brought Backboard Repairs a wrench. I told them we only handle rebounds!|Captain’s perks?|Pack the balls, chase loose ones, buy ice. Still interested?"],
 # 艾娃
 ["哨子放假|一场训练不用哨子。先解决集合问题，你会怎么叫大家？|拍两下手|间隔一秒。嗯，抱着球的人可以跟着跺脚。|两下掌声传到最后一排，变成了一小段踢踏舞。集合只花了九秒。|举起一条毛巾|用亮色，最远那条线也能看清。记下了。|毛巾一举，大家立刻到齐。都以为要发冰棍。|你打几分？|九分。扣掉的一分给我，我还是下意识摸了三次哨子。",
  "No whistle|One practice without a whistle. First problem. How do we call everyone in?|Clap twice|One second apart. Anyone holding a ball can stamp along.|Two claps turned into a tap dance in the back row. Nine seconds to gather.|Raise a towel|Bright color. Visible from the far line. Got it.|Towel up, everyone in. They thought I was handing out ice pops.|Your score?|Nine. Point off for reaching for my whistle three times."],
 # 杰登
 ["排球配音|让我给排球配个音。它飞过网的时候该说啥？|借过一下！|落地再加一句「打扰了」。我们是有礼貌的排球。|我练那声「借过」，旁边的人真给我让了一条道。|我恐高！|哈哈哈，那我扣球前还得先哄哄它。|排球一喊恐高，大家全改练地滚球了。救命，我得改剧本。|导演怎么说？|导演是球网。它说它只想静静。",
  "Ball voice|I’m voicing a volleyball. What should it say going over the net?|Coming through!|And “pardon me” on landing. We raise polite volleyballs.|Practiced my “coming through” and a whole lane opened up for me.|I hate heights!|Ha! Now I have to comfort it before a spike.|Ball says it hates heights, everyone starts rolling it. Help. Rewrite needed.|What’s the director say?|The net? It just wants to be left hanging."],
 # 里奥
 ["绕桩终点|绕过最后一个锥桶还剩两步，猜我想加个什么动作！|转一整圈|你怎么知道！行，我先找块没人的草地。|那一整圈转得可帅了。停下来，球在背后等我。|突然停住|啊？……对哦，跟着我的人会自己跑过去！|我照你说的急停。防我的多跑了两步，回头看了看自己的鞋。|教我那两步？|第一步假装你还要冲，第二步……哈哈，我脚又比嘴快了！",
  "Last cone|Two steps left after the last cone. Guess the move I want to add!|Spin all the way around|How’d you know? I’ll find an empty patch of grass first.|That spin looked amazing! Stopped and found the ball waiting behind me.|Stop dead|Huh? …Oh! The defender keeps going!|Tried your sudden stop. My marker ran two extra steps and stared at his shoes.|Teach me those steps?|First, sell the sprint. Second… Ha! Feet got ahead of my mouth again!"],
 # 伊莎贝拉
 ["暂停键|看录像只能暂停一次。你选进球前，还是丢球后？|进球前|我也选这儿。倒回五秒，看看谁把后卫带走了。|停在进球前，画面边上有个人在招手。早一秒传过去更漂亮。|丢球后|行，看看谁先转身。慢一拍，下一球还得丢。|丢球后的定格我看了。最早往回跑的，居然是刚摔倒的那个。|你会倒回去吗？|会。看完对手，再把自己那半边遮住，猜一次自己的跑法。",
  "Pause button|Only one pause on the replay. Before a goal or right after losing the ball?|Before the goal|Same. Go back five seconds. Who pulled the defender away?|Paused before the goal. Someone waving at the edge. An earlier pass would’ve been gorgeous.|After losing it|Okay, watch who turns first. One beat late and we lose it again.|Checked the turnover frame. First one back was the player who’d just fallen over.|Would you rewind?|Sure. Then I cover my side and try to predict my own run."],
 # 洛根
 ["饼干边角|切星星饼干剩下一圈边角。再擀一次会硬，你说呢？|烤成小行星|一整袋碎星星。摇一摇，应该很好听。|小行星出炉了。装进玻璃罐，最小的那颗居然最好吃。|留给冰淇淋|烤脆再敲碎，撒上去……你等下，我得写下来。|我用饼干碎盖了半勺冰淇淋。另一半留白，这样能吃两种味道。|还有试吃名额吗？|有。试吃的人有个特权，可以先挑长得最怪的那块。",
  "Cookie scraps|Cutting out stars leaves odd scraps. Rolling again makes them tough. Any ideas?|Bake asteroids|A bag of little space rocks. Imagine the sound when you shake it.|Asteroids baked and bottled. The tiniest one tasted best.|Save them for ice cream|Bake, crumble, sprinkle… Hold on, I need to write this down.|Covered half a scoop with cookie crumbs. Left half bare so you get both flavors.|Room for a taster?|Always. Tasters get first pick of the funny shapes."],
 # 卡特
 ["多出一分钟|如果计时器凭空多出一分钟，又不能挪给下一项，你拿它干吗？|看秒针走完|六十秒。听起来浪费得很精确。我试试。|我看完了那一分钟。第三十七秒开始，居然忘了数。|折一架纸飞机|一张方格纸，六道折痕。时间应该够。|那架一分钟飞机飞了四秒。我花了剩下的时间给它想航班号。|能再加一分钟吗？|违规。……行，今天我负责计时，眼睛可以闭上。",
  "An extra minute|A minute appears on the timer. No carrying it over. How would you spend it?|Watch the second hand|Sixty seconds. Precisely wasted. I’ll try it.|Watched for a minute. Somewhere around second thirty-seven I forgot to count.|Fold a paper plane|Graph paper. Six folds. Feasible.|Your one-minute plane flew for four seconds. Spent the balance picking a flight number.|One more minute?|Against the rules. …Fine. I’m timing. Nobody said eyes open."],
 # 布莱克
 ["开场口令|那个……我要给热身起个口令。喊什么比较不容易咬到舌头？|就喊“嘿”|嘿。……嘿！第二声是不是好点？|我喊了声嘿，后面一排也回了声嘿。原来他们一直等我开口。|喊自己的名字|布、布莱克。嗯。这个我练过好多年了。|我喊完名字，他们一个接一个也报了名字。像重新认识了一次。|下次我跟着喊|那我……等你吸完气再开始。一起，好吗？",
  "Warm-up call|Um… I get to pick a warm-up call. What won’t trip me up?|Just “hey”|Hey. …Hey! Was the second one better?|I called hey and the back row called hey back. They’d been waiting for me.|Your own name|B-Blake. Yeah. Had years of practice with that one.|After my name, they all called out theirs. Like meeting all over again.|I’ll join in next time|Then I’ll… wait for you to take a breath. Together, okay?"],
 # 亨利
 ["借拍礼仪|请教一下，借出去的球拍，怎样才能让新手一眼认出正反面？|各贴一颗星|那就一金一银。星尖还能提醒握拍方向，谢谢你。|贴上星星后，有个孩子郑重问我，攒够几颗可以换奖品。|让他们自己做记号|有道理。一段能解下来的彩绳，应该就好。|一把拍子上系了三条彩绳。三个人约好了轮流来借。|你自己那把呢？|有个小小的茶渍。呃，请当作我特意留的记号。",
  "Loaner rackets|May I ask how you’d help a beginner tell the two faces of a borrowed racket apart?|A star on each side|Gold and silver. The points could guide their grip, too. Thank you.|Once I added the stars, a child asked how many to collect for a prize.|Let them mark it|Good point. A bit of removable yarn should do nicely.|One racket has three ribbons now. Three kids agreed to take turns borrowing it.|What about yours?|A very small tea stain. Er, let’s say I put it there on purpose."],
 # 格蕾丝
 ["坏球奖|评个奖。球飞出界一大截，姿势倒很漂亮。奖什么？|最佳观赏奖|好。奖品是站在场边，亲眼欣赏别人捡球。|最佳观赏奖已经颁了。得主忙着谢幕，下一球也没接住。|免捡一次球|大方。看来你没少往场外打。|那张免捡券没人肯用，非要裱起来。真够有出息的。|谁得奖了？|我。……还真等着我自己说出来啊？",
  "Bad shot award|A mile out, magnificent form. What prize does that deserve?|Best in show|Fine. The prize is a front row seat to someone else fetching it.|Best in Show was a hit. The winner took a bow and missed the next ball too.|One free retrieval|Generous. Bet you hit a few over the fence yourself.|Nobody will redeem that retrieval voucher. They want it framed. Ambitious bunch.|Who won?|Me. …You really made me say it?"],
 # 莱利
 ["轮子选曲|滑板轮子过砖缝能放歌。你想听快的慢的？|快的，像爆米花|那得找小方砖。噼里啪啦，黄油自备。|那段爆米花路我找到了。转过弯突然没缝了，跟被人拔了插头似的。|慢的，像火车|长条砖，一只脚慢慢推。末班车开喽。|试了你点的火车曲。路边一个小孩自己加了声汽笛，特像。|这歌叫什么？|《前方请下板步行》。最后一段我用鞋底打拍子。",
  "Wheel music|My wheels play the cracks between bricks. Fast tune or slow?|Fast, like popcorn|Tiny square bricks. Pop pop pop. Bring your own butter.|Found your popcorn stretch. Smooth pavement round the bend. Like somebody pulled the plug.|Slow, like a train|Long bricks. One lazy push. Last train rolling out.|Tried your train tune. A kid on the sidewalk did the whistle. Nailed it.|Song title?|“Please Dismount Ahead.” I play the outro with my sneakers."],
 # 奥利弗
 ["空镜头|还剩一张胶片。我想拍个没有人的人像。你会找什么？|刚离开的椅子|靠垫上还有一个窝……嗯，得快。|那张椅子洗出来了。窝已经弹起来了，还好有一点点褶子。|没喝完的汽水|两圈水印，还是一圈？光看这个就有故事。|汽水那张，杯上的气泡全挤在同一边。像在等谁回来。|能看看底片吗？|可以。……我喜欢底片，亮的地方反而能看得更清楚。",
  "Empty portrait|One frame left. I want a portrait without a person. What would you look for?|A chair just left|A dent in the cushion… Right, I’d have to be quick.|Got the chair print back. The dent sprang up, but there’s still a tiny crease.|An unfinished soda|One water ring or two? That’s a story right there.|All the bubbles in the soda shot cling to one side. Like they’re waiting for someone.|Can I see the negative?|Sure. …I like negatives. You can see so much in the bright parts."],
 # 索菲娅
 ["散会议案|有项提议，散会铃可以换一段音乐。你的一票投给谁？|失真的吉他|表决通过。咳，我是说，我会认真计票。|试放了那段吉他。好几个人收好了包，又坐下等独奏。|安静三秒|挺大胆。能听见所有人合上本子的声音。|试了三秒静音。第二秒有人小声唱了段贝斯。好吧，是我。|这段要写进记录吗？|只写「试听顺利」。想听现场版得等下次散会。",
  "Adjournment|Motion to replace the closing bell with music. What gets your vote?|Distorted guitar|Motion carried. Ahem. I mean, I’ll count the votes carefully.|Tried the guitar. Half the room packed up, then sat down for the solo.|Three seconds of silence|Radical. You’d hear every notebook snap shut.|Tried the silence. At second two someone hummed a bass line. Fine. Me.|Going in the minutes?|Just “successful trial.” For the live version, stay till we adjourn."],
 # 卢卡斯
 ["缺个低音|吉他那段下面有点空。帮我挑个低音，随便什么响动都行。|纸箱拍两下|咚咚。空箱有点飘，塞件外套试试。|纸箱塞进一件外套，正好。拿出来，嘿，就有两种鼓了。|把声音哼出来|嗯——对，就这个。嘴别闭太紧，会痒。|那声哼唱我叠了三遍。像三只很困的熊。|熊也有独奏吗？|有啊，间奏全给它。你听，嗯——咚咚。",
  "Missing bass|There’s a hole under my guitar part. Pick a low sound for me. Anything goes.|Tap a cardboard box|Boom boom. A little hollow. Try a jacket inside.|One jacket fit the box just right. Take it out and hey, two drums.|Hum a note|Mmm. That’s it. Loose lips or it tickles.|Layered that hum three times. Sounds like three very sleepy bears.|Any bear solos?|Yeah, the whole bridge. Listen. Mmm… boom boom."],
 # 哈珀
 ["看台接力|我编了个坐着也能跳的加油动作。传到最后一排要怎么收？|双手举成屋顶|那第一排就是地基。嘿，整座房子都在动！|试了你的屋顶。最后一排有个小不点，还伸出一根手指当烟囱。|倒着传回来|好！这样连坐角落里的人也能领一次。|传回来的动作多了个耸肩。我问是谁加的，所有人一起耸肩。|慢一点教我吧|手心朝上，一、二，翻过来。跟丢也没事，笑一下就接上了！",
  "Bleacher wave|Made a cheer you can do sitting down. How should the back row finish it?|Arms up like a roof|First row’s the foundation. Hey, the whole house is moving!|Tried your roof. A little kid in back added one finger for a chimney.|Pass it back|Yes! Even the person in the corner gets to lead once.|It came back with a shrug. Asked who added it. Everybody shrugged.|Teach me slowly?|Palms up, one, two, flip. Lose the beat? Grin and jump back in!"],
 # 米娅
 ["颜料罐头|要是云能挤进颜料管，你想要哪一种？|快下雨的那团|那团肚子底下全是紫。挤的时候会打雷吧。|我给雨云那管画了条闪电。盖子拧得特别紧，怕它漏雨。|晚霞剩的那丝|得拿最细的笔去蘸。晚一点就变成桃子皮的颜色了。|那点晚霞只够画一条线。我把它留给了屋顶的边边。|色卡上写什么？|「开盖后请立刻抬头。」说不定天上还有呢。",
  "Paint tubes|If clouds came in paint tubes, which one would you like?|That heavy rain cloud|All violet underneath. Think it thunders when you squeeze?|Drew lightning on the rain tube. Screwed the cap on tight so it won’t leak rain.|Last streak of sunset|Dip the finest brush. Any later and it’ll turn peach skin pink.|Only enough sunset for one line. Saved it for the very edge of a roof.|What goes on the swatch?|“Look up immediately after opening.” There might be more."],
 # 迪伦
 ["隐藏关卡|给一台坏掉的街机加个隐藏关。唯一能用的键是暂停，怎么玩？|比谁先忍不住|耐心对战。可恶，读规则我就输了。|找人试玩耐心关，我刚伸手挠鼻子，对面就抢着按了暂停。|每按一下走一步|走一步暂停一步。适合需要思考人生的蜗牛。|你那个单键蜗牛过关了。通关动画比游戏还快，眨眼就没。|有双人模式吗？|当然。一人负责按，另一人负责喊「别按」！",
  "Hidden level|Making a secret level for a busted arcade cabinet. Only Pause works. How do you play?|First to cave loses|Competitive patience. Great, I lost during the tutorial.|Tested the patience level. Reached up to scratch my nose and my opponent slammed Pause.|One step per press|Step, pause, step. Perfect for a snail pondering existence.|Your one-button snail cleared it. Credits faster than gameplay. Blink and you miss them.|Two-player mode?|Obviously. One presses, the other yells “Don’t press!”"],
 # 艾玛
 ["一行小报|假如校报只剩一行空白，你最想在上面看到什么？|今天最好笑的事|那么请问，采访本拿反了算吗？等等，我先翻过来。|一行笑话征集到了十二条。最短的一条是「测验改期，改到昨天」。|一句没说完的话|噢，一个小小的悬念。读者会自己去接下半句的。|上回那半句话，收到了十七种结尾。我想给它们单独出一期。|能匿名投稿吗？|可以。名字由你决定写不写，我只负责数这一行装不装得下。",
  "One-line paper|One blank line left in the school paper. What would you most like to see there?|Funniest thing today|Would an upside-down reporter’s notebook qualify? Wait, let me flip it.|Twelve one-line jokes! Shortest was “Quiz moved to yesterday.”|An unfinished sentence|Oh, a tiny cliffhanger. Readers can finish it themselves.|Seventeen endings came in for that half sentence. It needs its own issue.|Anonymous entries okay?|Sure. Your name is up to you. My job is making sure it fits."],
 # 亚历克斯
 ["路口标记|路名我记不住。画地图的时候，你会拿什么当路标？|门口那只狗|它要出去散步呢？……画个狗窝吧。|图上那间狗窝很好找。里面睡着一只猫。别问我狗去哪了。|总响的门铃|听着找路。嗯。画三个小圈就够了。|我把铃声画进地图了。闭着眼也知道快到拐角了。|给我留一张吧|……早复印好了。怕你看不懂，背面还画了一遍。",
  "Landmarks|Street names don’t stick. What would you put on a map instead?|The dog by the door|What if it goes for a walk? …Draw the doghouse.|Easy to find that doghouse. Cat asleep inside. Don’t ask where the dog went.|A bell that always rings|Navigate by ear. Yeah. Three little circles should do.|Drew the bell on my map. I know the corner’s coming even with my eyes shut.|Save a copy for me?|…Already made one. Drew it again on the back, just in case."]
]

# 第四章已完成才出现。这里只谈当事人亲口告诉玩家的结果，不提前使用毕业结局。
const AFTER=[
 ["旧车票|那两张写着一起回家的车票，边角快散了。怎么收呢？|一张夹一页|那就用透明的纸，翻到背面也能读到那句话。|画两张新的|旧的藏好，新的给咱们下次回家用。我要靠窗！",
  "Old tickets|Our two tickets about going home together are fraying. How do I keep them?|One per page|Clear sleeves. We can still read the backs.|Draw two new ones|Save the old ones. New ones for our next trip. Window seat!"],
 ["那次传球|爸最喜欢的那球，我又看了一遍。你觉得我什么时候决定传的？|抬头那一下|啧，真看出来了。那会儿我连篮筐都没看。|梅森跑起来时|嗯，他先信了我会传。我可不能让他白跑。",
  "That pass|Watched Dad’s favorite play again. When do you think I decided to pass?|When you looked up|Huh. You noticed. Wasn’t even looking at the rim.|When Mason ran|Yeah. He trusted me to pass first. Couldn’t waste his run."],
 ["场边的我|艾娃替我喊完那声「我来」，我坐下来的时候手都不知道往哪儿放。|可以给她鼓掌|对呀！我能坐着当最响的那个。|就搁在膝盖上|刚试了一下。哇，我连肩膀都放下来了。",
  "On the bench|When Ava called mine for me, I sat down and had no idea what to do with my hands.|Clap for her|Right! Loudest one on the bench!|Rest them on your knees|Just tried. Wow. My shoulders came down too."],
 ["署名|比分旁边印着我的诗。念到自己的名字，该停一停吗？|停一拍|留一小口气给写诗的人。好。|大声念出来|诺亚。……原来这两个字也能收尾。",
  "Byline|My poem beside the score. Should I pause when I get to my name?|One beat|A little breath for the poet. Yes.|Say it out loud|Noah. …Turns out that can end a poem too."],
 ["小灰的照片|小灰睡在旧袜子里的照片，我放大看了好久。你猜我先看哪儿？|爪子|嗯。全摊开了。它睡得很放心。|袜口|破了个洞。……大小刚好够它伸出尾巴。",
  "Gray’s picture|I zoomed way in on Gray sleeping in my old sock. Guess what I checked first?|Paws|Mm. All spread out. Feels safe there.|Sock cuff|There’s a hole. …Exactly tail sized."],
 ["得分路线|第一次得分那条虚线，我想留在战术本里。该怎么标？|改成实线|对，它已经真的跑过一遍了。|虚线旁写日期|这样还能看见原先那个只敢用铅笔的我。",
  "Scoring route|I want to keep that dotted route from my first basket. How should I mark it?|Make it solid|Right. I actually ran it.|Date the dots|Then I can still see the kid who only dared use pencil."],
 ["轮流上场|有人主动来问我们缺不缺人！下一组，该怎么排？|新人挑队|痛快。让他先挑，看他敢不敢挑我。|抽签吧|我去找六根吸管。谁也别偷看！",
  "Next game|Someone actually asked to join us! How should we pick the next teams?|New kid picks|Good. Let’s see if they dare pick me.|Draw lots|I’ll get six straws. No peeking!"],
 ["轮值热身|杰登领的那套怪舞……我想把它写进热身表。得有个正式名字。|自由关节操|通过。尤其是那个甩胳膊的动作，自由得很。|队长禁笑挑战|恐怕我只能拿零分。好，我认。",
  "Warm-up rota|I want Jayden’s wild dance on the warm-up sheet. It needs an official name.|Freestyle joints|Approved. Especially those wildly free arms.|Captain’s no-laugh test|I’d score zero. Fine. I accept."],
 ["道歉以后|跟布莱克说完对不起，嘴边有个笑话，我咽回去了。下次呢？|先问他想听吗|对。得给人家说不的机会。|等他先开口|那我先练练闭嘴。计时开始……怎么才两秒！",
  "After sorry|After I apologized to Blake I swallowed a joke. Next time?|Ask if he wants it|Right. Give him room to say no.|Let him start|Practicing silence now… Only two seconds?!"],
 ["最后一只纸杯|叔叔捡走的那只纸杯，底下可还有我的鞋印！给它取个外号？|左脚奖杯|颁奖词我来！献给终于赶上来的左脚！|倒霉蛋|哈哈，它躲了我那么多次，已经很厉害啦。",
  "Last paper cup|That cup my uncle took still has my shoe print! Nickname it?|Left-foot trophy|Speech! To my left foot, for finally catching up!|Poor thing|Ha! Dodged me plenty. Pretty good going."],
 ["圈出的日期|妈妈把第一场主场赛圈起来了。旁边还有空白，我想添点东西。|写上看台入口|那我连哪排能看清底线也标上。|画辆回家的车|行。回程我来挑，得挑能讲完整场球的那班。",
  "Circled date|Mom circled my first home game. I want to add something in the margin.|Stand entrance|I’ll mark the best row for seeing the end line too.|Bus home|Okay. I pick the ride. Long enough to talk through the whole game."],
 ["主厨的盒子|签满「主厨」的盒子，我舍不得再装蛋糕。装什么好？|装新食谱|每试成一道就添一张，正好。|什么都不装|打开还能闻见一点香草味呢。我也舍不得盖住它。",
  "Chef’s box|Too fond of that box signed “Chef” to put cake in it. What goes inside?|New recipes|A card for each one that works. Perfect.|Nothing|Still smells faintly of vanilla. I’d hate to cover that up."],
 ["十点以后|上次睡到十点，我起来第一件事居然是找球。下个周日还设闹钟吗？|留给太阳|窗帘拉开一半。好，交给天气。|问问枕头|它刚投了反对票。全票通过。",
  "After ten|Slept till ten and woke up wanting a football. Alarm next Sunday?|Let the sun decide|Curtains half open. Weather’s in charge.|Ask the pillow|It voted no. Unanimous."],
 ["手势回声|那天最后一排跟我比了同样的手势。我……也想给别人一个。|试试竖拇指|嗯。离得远也看得见。|手掌贴在耳边|「我在听。」……这句我不用喊也能说了。",
  "A sign back|The back row returned my signal that day. I… want to give someone one too.|Thumbs up|Yeah. Easy to see from far away.|Cup your ear|“I’m listening.” …I can say that without shouting."],
 ["捡球当班|公共场轮到我捡球。有什么办法少让大家等一会儿？|按半场分工|谢谢提醒，我又想一个人包办了。|别急着捡|也对，休息的时候才听得到大家在聊什么。",
  "Ball duty|It’s my turn to collect balls at the public court. How do I keep everyone from waiting?|Split the court|Thank you. I was taking it all on again.|Take your time|True. Breaks are when I hear what everyone’s talking about."],
 ["那句夸奖|姐姐赢我那场球，最漂亮的一分我记了满满一行。要读给她听吗？|只读头三个字|「打得好。」……行，没想象中难。|整行都读|连感叹号？好吧，给她听一回豪华版。",
  "One compliment|I wrote a whole line about my sister’s best point when she beat me. Read it to her?|Just the first words|“Great shot.” …Fine. Easier than I thought.|All of it|Even the exclamation marks? Fine. Deluxe edition."],
 ["练习场|司机们帮忙申请的练习场，要是能加个标记，画啥？|一块站牌|下一站，滑板落地。扶好站稳！|一排轮印|画我最常摔的那道弯吧。绕过去就算过关。",
  "Practice spot|If I could mark the spot the drivers applied for, what should I draw?|Bus sign|Next stop, landing. Hold tight!|Wheel tracks|I’ll draw my trickiest turn. Make it round and you’re good."],
 ["那张糊照|我没删那张糊照。想印出来，选大张还是小张？|印大张|那每个笑出来的重影都看得见了。……也好。|放进口袋就好|嗯。想删照片的时候，先拿出来看看。",
  "Blurry shot|Kept that blurry photo. Thinking of a print. Large or small?|Large|Every blur of a laugh will show. …I’d like that.|Pocket size|Right. Take it out before I delete anything else."],
 ["安可|安可那段，手机一直没亮。我居然听清了最后一个音。|再哼一遍？|嗯——咳，原调比这高多了。|谁在台上谢幕？|灯光师也上去了。我第一次等到了那一幕。",
  "Encore|Phone stayed dark through the encore. I heard the very last note.|Hum it?|Mmm… Ahem. Quite a bit higher in the original.|Who took the bow?|Even the lighting crew. First time I stayed to see it."],
 ["认得我的歌|他们一听洗衣机那段就猜是我。下次采点什么声音？|拉链拉到底|滋啦！直接接个扫弦，顺。|铅笔滚下桌|我等着它落地再换和弦。空一拍，刚好。",
  "My sound|They knew it was me from the washer bit. What sound next?|Zip a zipper|Zzzip! Straight into a strum. Smooth.|Pencil off a desk|Change chords when it lands. One beat of air. Perfect."],
 ["隔壁的座位|上回我只买了一张票，朋友自己买了旁边那张。下次我想试试选座。|靠过道|好呀，来晚的人一眼就能看见我挥手。|最后一排|可以把整排笑得发抖的椅背都看清楚！",
  "Next seat|Last time I bought one ticket and a friend got the next one. Where should I sit next?|On the aisle|Latecomers will see me waving right away!|Back row|I can see all the seats shaking with laughter!"],
 ["橙色倒影|找到湖里那辆卡车的橙之后，我连洗笔水都舍不得倒。|给它也画一张|杯口一圈蓝，底下睡着一小团橙。|记下怎么调的|我想写「蓝色十二份，搬家那天一滴」。",
  "Orange reflection|Since I found the truck’s orange in the lake, I even love my rinse water.|Paint that too|Blue rim. Little dab of orange asleep below.|Write the mix down|Twelve parts blue, one drop of moving day."],
 ["双人模式|表姐那句「双人模式？」我还没想好怎么回，得够有气势。|二号玩家已就位|完美。接下来就等她按开始。|先让她选角色|哇，最高礼遇。连我最厉害的那个也让？……让！",
  "Co-op|Need an epic reply to my cousin’s “Two-player mode?”|Player two ready|Perfect. Now she presses Start.|Let her pick first|Royal treatment! Even my best character? …Deal!"],
 ["更正之后|更正登完，亚历克斯答应接受采访了。开录前先问哪句？|可以录音吗？|记下了。这个得在按键之前问。|哪些内容不能登？|好。先把界线弄清楚，写完还要再给他看一次。",
  "After the correction|Alex agreed to an interview after my correction. First question before recording?|May I record?|Duly noted. Before I touch that button.|What’s off the record?|Good. Clear boundaries. And I’ll show him the piece first."],
 ["续借的书|续借完那本书，忽然不急着看结尾了。你会从哪儿再翻一遍？|从第一页|嗯。这次不跳过前言了。|从折痕最多的地方|那里正好有张地图。……我可以慢慢看了。",
  "Renewed|Renewed the book. Suddenly I don’t need to rush to the end. Where would you reread from?|Page one|Yeah. I’ll read the foreword this time.|Most worn page|That’s the map. …I can take my time now."]
]
