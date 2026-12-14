extends RefCounted

const Locals=preload("res://game/neighbours_stories.gd")

# 按 town.json 的 25 名同学顺序。只把进度存入存档，回看时按当前语言取词。
# 房间、邀请、聊天、桌面活动、结果、纪念物、一起打开时的故事、下回见面。
const TITLE=0
const INVITE=1
const CHAT=2
const ACTIVITY=3
const RESULT=4
const OBJECT=5
const STORY=6
const RETURN=7

const ROOMS=[
	[ # 莉莉
		["小船靠岸的阁楼","Paper Boat Landing"],
		["你上楼的时候踩第三阶，它还会唱歌。","Step on the third stair on your way up. It still sings."],
		["我把街道折进船里了。看，烟囱露在外面，正好当船长。","I folded our street into a boat. See the chimney sticking out? That’s the captain."],
		["折一艘地图船","Fold a map boat"],
		["我们的门牌号刚好碰在一起。别压平，就让它们挨着吧。","Our house numbers just touched. Leave that crease alone."],
		["缺角的蓝邮筒","Chipped blue mailbox"],
		["外婆每次来都往里面塞一封信，邮票是她画的。你看这枚，画的是咱俩穿反了的雨鞋。","Grandma slips a letter in here every visit. She draws the stamps. Look, that’s us with our rain boots on the wrong feet."],
		["我把小船寄给了外婆。回信只有三个字，靠岸啦！","I mailed our boat to Grandma. She wrote back just two words. Safely docked!"]
	],
	[ # 伊森
		["汽水瓶盖球馆","Bottle Cap Arena"],
		["来比一局？球场在书桌上，输家收瓶盖。","Fancy a game? Court’s on my desk. Loser picks up the caps."],
		["我哥搬走前在门框上画了道线。别看我，差半寸也算追平。","My brother drew a line on the door before he moved. Half an inch short counts as a tie, okay?"],
		["弹瓶盖投篮","Shoot bottle caps"],
		["压哨进球！等一下，刚才那一传也得给你算上。","At the buzzer! Hang on, you get the assist."],
		["双面记分牌","Two-sided scoreboard"],
		["背面这排小点是爸刻的。我小时候只肯数进球，他就偷偷给每次把球传给哥哥的我记一分。","Dad cut the dots on the back. I only counted baskets as a kid. He quietly gave me a point every time I passed to my brother."],
		["我给爸寄了段录像，就那两秒的传球。他说，背面再加一点。","I sent Dad two seconds of video. Just the pass. He said to add a dot on the back."]
	],
	[ # 克洛伊
		["彩绳夜灯","Shoelace Nightlight"],
		["门别摔上。弟弟要是醒了，你得跟我一起学恐龙叫。","Close the door gently. Wake my brother and we’ll both be doing dinosaur voices."],
		["弟弟要我给恐龙系鞋带。它脚那么短，还非要打个大蝴蝶结。","My brother’s dinosaur needs laces. Tiny feet, enormous bows. His orders."],
		["编双色鞋带","Braid two laces"],
		["一头黄，一头紫。明天就算困得睁不开眼也认得出左右。","Yellow on one end, purple on the other. I’ll know left from right half asleep."],
		["纸板小太阳","Cardboard sun"],
		["妈妈上夜班时，弟弟会把这个太阳翻过来，给我看背面的月亮。他说，轮到姐姐睡了，他负责等天亮。","When Mom works nights my brother flips this sun to the moon side. My turn to sleep, he says. He’ll wait up for morning."],
		["昨晚月亮朝外，我先睡着了。醒来发现恐龙也盖上了被子。","The moon was out last night. I fell asleep first. When I woke up, even the dinosaur was tucked in."]
	],
	[ # 诺亚
		["草叶排成的诗行","Lines of Grass"],
		["带个你喜欢的词来吧。一个就够。","Bring a word you like. Just one."],
		["草屑都从球袜里掉到纸上了。可这一页，偏偏比昨天写得好。","My soccer socks shed grass all over the paper. Somehow it reads better now."],
		["拼一首剪贴诗","Piece together a poem"],
		["你把『停』放在『风』前面了。读到这里，我真停了一下。","You put ‘still’ before ‘wind’. I actually stopped there."],
		["草绿色线轴","Grass-green spool"],
		["外婆给我缝球袜，总会留一截线。我攒了一个赛季，刚好够把写废的诗订成一本。她管这叫加时赛。","Grandma leaves a bit of thread when she mends my socks. A season’s worth bound my rejected poems together. She calls it overtime."],
		["外婆寄回了那本诗。最后还缝了一页空白，说加时赛没吹哨呢。","Grandma mailed the poems back with a blank page sewn in. No final whistle yet."]
	],
	[ # 麦迪逊
		["猫影观察站","Cat Watch"],
		["我给你留了靠窗的位置。先让眼睛适应一下。","I saved you the window seat. Let your eyes adjust."],
		["公寓里不能养猫。我在玻璃上画了一对耳朵，谁路过楼下都能戴上。","No cats in the apartment. I drew ears on the glass. Anyone walking past can wear them."],
		["描窗上的猫耳","Trace the cat ears"],
		["往左一点……好。现在那只邮箱也想跟我们回家。","A little left… there. Now the mailbox wants to come home with us."],
		["毛线小灰猫","Gray yarn kitten"],
		["妈妈拆了自己一只旧手套，给我织了它。肚子里塞的是一颗旧网球，扔出去还会弹回来。","Mom unraveled a glove and knitted this for me. There’s an old tennis ball in its belly. It always bounces back."],
		["我把小猫的画贴在楼下。隔壁的小孩给它画了六碗晚饭。","I put a sketch of the kitten downstairs. The kid next door drew it six bowls of dinner."]
	],
	[ # 梅森
		["蓝墨水半场","Blue Ink Half Court"],
		["笔我有两支。来看看我给你留的位置。","I’ve got two pens. Come see where I put you in the lineup."],
		["替补席上看得最清楚，连教练的袜子穿反了都知道。那条我没记。","Best view in the gym is from the bench. Even spotted Coach’s inside-out socks. Left that part out."],
		["用磁片排阵","Move the play magnets"],
		["把蓝片放进空当……原来坐在这边也能看见机会。","Blue magnet in the gap… I can see the opening even from here."],
		["迷你折椅","Tiny folding chair"],
		["妈用工牌夹做的。每次她赶不上开场，就让我把这椅子放在本子旁边。这样她也有个好角度。","Mom made it from a badge clip. If she misses tipoff I set it by my notebook. Best seat for her, too."],
		["她这次坐在第一排，举着那把小椅子冲我挥手。全队都看见了。","She was in the front row waving that tiny chair at me. The whole team saw."]
	],
	[ # 佐伊
		["柠檬黄的街角","Lemon Yellow Corner"],
		["进来先挑杯子。大杯归抢到篮板的人！","Pick a glass when you get here. Biggest goes to whoever gets the rebound!"],
		["这筐柠檬是街坊送的。修篮架那天我爸出力，我负责让所有人酸得眯眼。","The neighbors gave us lemons. Dad fixed the hoop. I made everybody squint with my lemonade."],
		["调一壶柠檬水","Mix lemonade"],
		["嘿，你真敢一滴糖都不放。来，给我也倒一杯这样的！","No sugar at all? Bold move. Pour me one just like it!"],
		["磨白的门铃","Worn doorbell"],
		["旧篮架拆下来时，爸用铁环做了它。敲两下就有人从街对面探头，问今天还缺不缺人。","Dad bent part of the old rim into this bell. Ring twice and someone across the street leans out to ask if we need a player."],
		["昨天我没敲铃。街对面先敲了两下，轮到他们来找我了。","Yesterday I waited. Two rings from across the street. Their turn to call me out."]
	],
	[ # 艾娃
		["清单里的空白格","The Empty Checkbox"],
		["门没锁，进来记得……算了，空手来就好。","Door’s open. Remember to… actually, just bring yourself."],
		["三个妹妹排队借我的秒表，说要计时。可我没看到她们起跑。","All three of my sisters lined up to borrow my stopwatch. Nobody started running."],
		["给沙漏放个假","Pause the hourglass"],
		["横着放就不会漏了。我怎么从没试过？","On its side the sand stays put. Why did I never try that?"],
		["三枚小闹钟","Three little clocks"],
		["妹妹们给我定了三个闹钟。第一个提醒吃饭，第二个提醒歇会儿，第三个……响的时候她们会来抱我。","My sisters set three alarms. Eat, rest, and… when the third goes off they come in for a hug."],
		["今天我提前去抱了她们。第三只闹钟响的时候，我们谁也没空关。","I hugged them early today. When alarm three went off nobody had a free hand."]
	],
	[ # 杰登
		["袜子剧院","Sock Theater"],
		["今晚首演。票价一声真笑，冷场也能退票。","Opening night. One real laugh buys a ticket. Refunds if I bomb."],
		["姐姐寄来一只袜子。洗衣机终于肯归还人质了，虽然晚了四年。","My sister mailed me one sock. The washer finally let a hostage go. Four years late."],
		["排一幕手偶戏","Stage a puppet show"],
		["你的袜子一句台词都没有，怎么把我的戏全抢了？","Your sock stole the whole show without saying a word. How?"],
		["反面笑脸牌","Reversible smile"],
		["姐姐以前不想听笑话就把牌子翻过来。我一直以为背面是哭脸。你看，她画了两个人并排坐着。","My sister flipped this sign when she didn’t want jokes. I thought it was a sad face on the back. Look. It’s two people sitting together."],
		["昨天有人翻了牌。我陪他坐了一会儿。散场时是他先讲的笑话。","Someone flipped it yesterday. I sat with him. By curtain call he was the one cracking jokes."]
	],
	[ # 里奥
		["会拐弯的球场","Around the Bend"],
		["鞋子留门口。上回在屋里踢球，灯罩到现在还是歪的。","Shoes at the door. The lampshade’s still crooked from last time."],
		["看这条弧线。我用纸团绕过水杯，连一滴水都没……借我张纸。","See that curve? Right around the cup. Not a drop… hand me a towel."],
		["弹纸球绕杯","Curl a paper ball"],
		["过了！再过一只杯子就算客场进球。","It’s through! One more cup and it counts as an away goal."],
		["两只左脚袜","Two left socks"],
		["叔叔每次送我球袜，都在左边绣颗星。有一年他绣错了两只。我就穿着两颗星，踢进了第一个球。","My uncle stitches a star on my left sock. Once he stitched both by mistake. I scored my first goal wearing two stars."],
		["叔叔说他那年没绣错。我问他为什么，他说，哪只脚都值得。","He says he did it on purpose. I asked why. Both feet deserve a star, he said."]
	],
	[ # 伊莎贝拉
		["中线以外","Across Midfield"],
		["我把录像倒回去了。你坐近点，盯着最边上的人。","I rewound the tape. Sit close. Watch the player on the edge."],
		["最远那个后卫跑了半场，镜头里只露出半只鞋。我看了七遍才看清。","The far defender ran half the field. All you see is half a shoe. Took seven replays to catch it."],
		["给录像画跑位","Trace the replay"],
		["停在这儿。就是她把防守带开了，根本没碰球。","Freeze it there. She pulled the defense away without touching the ball."],
		["纸巴士模型","Paper bus"],
		["爸以前用纸盒给我做校车。我把纸窗一格格剪开，每格塞了张没去过的球场照片。最后一格朝家。","Dad made me a cardboard school bus. Each window holds a photo of a field I’ve never been to. The last one looks home."],
		["我发现最后一排多了两个人。爸把他和妈的证件照剪小了塞了进去。","Two new passengers in the back row. Dad trimmed down a photo of himself and Mom."]
	],
	[ # 洛根
		["黄油与达阵","Butter and Touchdowns"],
		["烤盘留楼下了，楼上只管试吃。你来得正好。","Trays stay downstairs. Up here we taste. Perfect timing."],
		["队友说这个形状像橄榄球。其实我只是没舍得切掉焦边。","The team says it looks like a football. I couldn’t bring myself to trim those crisp edges."],
		["给饼干描糖线","Ice the cookies"],
		["糖霜一共七针，真像球上的缝线。最歪的那块留给我吧。","Seven stitches in icing, just like the laces on a football. Save me the crooked one."],
		["凹了一角的量杯","Dented measure"],
		["爷爷说这才是家里的一杯。我照着新杯子做了三次都太甜，后来才知道凹进去的那一角刚好少一勺。","Grandpa says this is a family cup. Three batches with a new one came out too sweet. That dent takes out exactly a spoonful."],
		["我把『少一勺』写进了食谱。爷爷在旁边补了一句，留给来帮忙的人。","I wrote ‘one spoon less’ in the recipe. Grandpa added ‘leave it for your helper’."]
	],
	[ # 卡特
		["方格纸星期天","Graph Paper Sunday"],
		["我空出了一段时间。对，连结束铃都没设。","I cleared a block of time. No end alarm. Really."],
		["画跑位的纸还剩半张。你觉得这里能不能画一只根本不听口令的鸭子？","Half a page of routes left. Room for a duck that ignores every play call?"],
		["在方格里画鸭子","Draw a grid duck"],
		["越界了三格。好吧，鸭子有自己的战术。","Three squares out of bounds. Okay. Duck’s running its own play."],
		["少一根针的表","One-handed watch"],
		["爸第一次教我看表，用的就是它。分针早断了，他就说，短针指到这儿，是我们出去接球的整整一个小时。","Dad taught me time with this. The minute hand had snapped off. When the little hand got here we had a whole hour to play catch."],
		["昨天我把这块表递给爸。他没问几点，直接去找球了。","I handed Dad the watch yesterday. He went straight for the ball without asking the time."]
	],
	[ # 布莱克
		["轻声练习室","Soft Signals"],
		["到门口敲两下，我听得出来。","Knock twice. I’ll know it’s you."],
		["在家里我和妹妹隔着墙说话。一下是好，两下是快过来。三下？等会儿你就知道了。","My sister and I talk through the wall. One knock for yes, two for come quick. Three? You’ll see."],
		["敲一段暗号","Tap a signal"],
		["三下！隔壁也回了三下。意思是，我还在听。","Three taps! Three back, too. It means I’m still listening."],
		["纸杯电话","Cup telephone"],
		["刚搬来，妹妹怕我在新家睡不着，就拉了这根线。第一晚她没说一个字。我听见她在另一头翻书。","After the move my sister strung this up in case I couldn’t sleep. She didn’t say a word that first night. I heard her turning pages."],
		["现在轮到我给她读书了。昨晚我读错一行，她隔墙敲了三下。","I read to her now. I stumbled over a line last night. Three knocks through the wall."]
	],
	[ # 亨利
		["听风的球网","Wind at the Net"],
		["来时看一眼街角的旗子，告诉我风往哪边吹。","Check the flag on the corner for me. Which way is the wind blowing?"],
		["教练让我看树梢。可公共球场的树太远，我想了个更近的法子。","Coach says to watch the treetops. They’re too far from the public courts. Here’s my closer option."],
		["系一条测风丝带","Tie a wind ribbon"],
		["这么短就够了。球童也能看清，而且不会缠住拍线。","Just that short. Visible from the sidelines, clear of the strings."],
		["木头风向标","Wooden weather vane"],
		["爸爸带我去俱乐部前，先和我在停车场捡木片做了这个。那天我们没进去，风向变了十二次。","Dad and I made this from scraps in the club parking lot. We never got inside that day. The wind changed twelve times."],
		["我问爸记不记得那次。他说，十三次。回程的时候还变过一次。","I asked Dad if he remembers. Thirteen, he said. The wind turned once more on the drive home."]
	],
	[ # 格蕾丝
		["薄荷双打","Mint Doubles"],
		["我泡了两杯薄荷茶。多出来那杯，你勉强可以拿走。","Made two cups of mint tea. I suppose you can take the spare."],
		["姐姐说我泡的茶太苦。她倒是每次都把杯底那片叶子嚼得干干净净。","My sister says my tea’s bitter. Funny how she always eats the very last leaf."],
		["给薄荷分盆","Split the mint"],
		["长歪的那盆归我。它看起来特别不服输。","Crooked one’s mine. Looks like a sore loser."],
		["两个小银杯","Twin silver cups"],
		["小时候姐姐拿了单打奖杯，我气得一晚没说话。隔天她用锡纸折了两个一模一样的，说双打还缺我。","I sulked all night when my sister won singles. Next morning she folded two matching foil cups. She still needed me for doubles."],
		["我把新长的薄荷放在她那只杯子里了。她说，算我传了个好球。","I put a mint sprig in her little cup. She called it a clean assist."]
	],
	[ # 莱利
		["末班车的轮子","Last Bus Wheels"],
		["把轮子擦干再进屋。上回的泥印还像条公交线。","Wipe your wheels on the way in. Last time the tracks looked like a bus route."],
		["妈妈开到街口会松一下油门。别的车我分不出，她那辆一听就知道。","Mom slows down at the corner. Can’t tell most buses apart. Hers I know by ear."],
		["给滑板轮配色","Mix wheel colors"],
		["黄、黑、黄、黑。转起来就是一条会跑的斑马线。","Yellow, black, yellow, black. Spin them and you’ve got a moving crosswalk."],
		["蓝色停车拉绳","Blue stop cord"],
		["妈妈把退役车上的拉绳装在我书桌旁边。小时候夜里想她，我就拉一下，假装下一站是家。","Mom saved a cord from a retired bus. On nights I missed her I’d pull it and pretend the next stop was home."],
		["我给绳子装了个铃。她回来一拉，我就下楼分她半块三明治。","I added a bell. She pulls it when she gets in. My cue to bring down half a sandwich."]
	],
	[ # 奥利弗
		["纸月亮暗房","Paper Moon Darkroom"],
		["先别开顶灯。你会看见整面墙都是月亮。","Leave the ceiling light off. There’s a whole wall of moons."],
		["窗帘上有个针眼。街灯穿过来，在墙上投出一辆倒着开的车。","A pinhole in the curtain projects a little upside-down car on the wall."],
		["对焦窗外路灯","Focus on a streetlight"],
		["再糊一点……对，这下像两个月亮靠在一起了。","Softer… yes. Now it’s two moons leaning together."],
		["纸板取景框","Cardboard viewfinder"],
		["妈从相纸盒上剪的。小时候我怕镜头，她就让我拿它框住想拍的东西。有次我框住了她牵我的手。","Mom cut it out of a photo paper box. Cameras scared me. She said to frame things I liked. Once I framed her hand holding mine."],
		["她今天让我伸手。我们把那一格补拍了，这回是我牵她。","She held out her hand today. We finally took that picture. I was holding her hand this time."]
	],
	[ # 索菲娅
		["散会后的唱片架","After the Gavel"],
		["来听歌吧。今晚这屋里只有一条规定，别提会议。","Come listen. One rule in this room tonight. No meetings."],
		["把这张唱片倒过来看，反光里能看见我在偷偷练谢幕。","Tilt that record. You’ll catch me practicing my curtain call in the reflection."],
		["选一首返场曲","Pick an encore"],
		["全票通过！好吧，我承认我刚才又用了开会的语气。","Unanimous! Right, that was my meeting voice again."],
		["磨花的拨片","Scratched guitar pick"],
		["有次爸爸帮我夹奖状，这片东西从他钱包里掉出来。他说年轻时也有个乐队，唯一的舞台是自家车库。","Dad dropped this from his wallet while framing an award. He once had a band. Their only stage was the garage."],
		["我拿着拨片去找他。他给我弹了半首歌，隔了好多年还记得和弦。","I took him the pick. He played me half a song. All those years and he still knew the chords."]
	],
	[ # 卢卡斯
		["滚筒节拍","Spin Cycle Studio"],
		["楼上洗衣服的时候来，低音特别稳。","Come during the upstairs laundry run. Great bass."],
		["我在找一段很轻的声音，能刚好放进滚筒停下的那两拍里。","I need a tiny sound for the two beats when the drum stops."],
		["录一段指尖节奏","Loop a finger tap"],
		["刚才你指甲碰到桌子的那一下，再来。对，歌就从这儿起。","That click of your nail on the desk. Again. Yeah, that’s our opening."],
		["红纽扣沙锤","Button shaker"],
		["妹妹攒了一年从洗衣机里捡的纽扣，装在小瓶里送我。你摇摇看，最响的那颗是我第一件演出衬衫上的。","My sister bottled a year of buttons from the washer. Give it a shake. The loud one fell off my first gig shirt."],
		["她听完新曲子，第一句就问纽扣能不能也署名。已经写上了。","She heard the track and asked for a credit for the buttons. Done."]
	],
	[ # 哈珀
		["双人小影院","Cinema for Two"],
		["到了敲一下就好。我把沙发垫全搬来啦。","Just knock once. I brought up every cushion on the couch."],
		["电影开始前那段没声音的倒数，我给它编了套动作。你负责最后两拍。","I choreographed the silent countdown before the movie. You get the last two beats."],
		["排练倒数拍手","Clap the countdown"],
		["五、四、三……接上了！下次我们把这段教给最后一排。","Five, four, three… right on cue! Let’s teach the back row next time."],
		["折叠小银幕","Foldaway screen"],
		["爸妈出差时会各拍五秒窗外的景色给我。我把它们接在一起，火车一出隧道就到海边。","When my parents travel, each sends five seconds out the window. I splice them together. The train leaves a tunnel and goes right to the sea."],
		["这次我也寄了五秒。两只手伸向同一桶爆米花，谁都没抢到。","I sent five seconds back. Two hands reaching for the same popcorn. Both missed."]
	],
	[ # 米娅
		["云朵调色间","Cloud Colors"],
		["来帮我给一个颜色取名字吧。它在窗边，过一会儿就跑了。","Help name a color. It’s by the window and won’t stay long."],
		["云的边缘比中间暖一点。像一片还没来得及抹黄油的吐司。","Clouds are warmer at the edges. Like toast waiting for butter."],
		["调一抹暮色","Mix a dusk color"],
		["你碰到的那点粉红刚好。我想叫它『慢点回家』。","That smudge of pink did it. I’ll call it ‘Take the Long Way Home’."],
		["木头小招牌","Little shop sign"],
		["妈妈的店每次换招牌，都会留一块边角料。我在背面画窗外的天，排开来就是一条只有天空的街。","Mom saves the offcuts when the shop sign changes. I paint the view on each back. Lined up, they’re a whole street of sky."],
		["妈妈给天空街装了一扇小门。门后贴着咱俩调的那块颜色。","Mom put a little door on Sky Street. Our color’s right behind it."]
	],
	[ # 迪伦
		["二号手柄","Player Two"],
		["按门铃算加入游戏。零食在第二关，也就是楼梯口。","Ring to join. Snacks on level two. Also known as the landing."],
		["二号手柄往左会卡住。以前表姐说那是隐藏难度，我还真信了。","Player two sticks going left. My cousin said it was secret hard mode. I believed her."],
		["合作跳过断桥","Jump the gap together"],
		["你托我上来，我再拉你一把……行了，今天的队友可以存档吗？","You boost me up, I pull you over… can I save today’s teammate?"],
		["像素小幽灵","Pixel ghost"],
		["表姐搬走前用拼豆做的。我们每次输掉一局，就把它往终点挪一格。现在它比我们任何人都走得远。","My cousin made this bead ghost before moving. Every loss moved it one square. It got farther than either of us."],
		["我寄了张终点照过去。她寄回来另一只幽灵，站在起点等我。","I sent her a finish line photo. She mailed another ghost back to wait at the start."]
	],
	[ # 艾玛
		["铅字小报社","Bedroom Gazette"],
		["今晚只出一份报纸，读者就咱们两个。","One copy tonight. Circulation of two."],
		["稿子上有个词读起来很响，可删掉它，整句话反倒清楚了。你猜是哪一个？","There’s a loud word in my draft. Take it out and suddenly the sentence makes sense. Guess which?"],
		["用红笔校一行","Proofread a line"],
		["没错，『肯定』。那只鸽子可没亲口说过它以后肯定还会回来。","Yes, ‘definitely’. That pigeon never said it would definitely come back."],
		["袖珍铅字盒","Pocket type case"],
		["舅舅给的第一盒铅字只有逗号和问号。他说我先得学会两件事，等人说完，还有再问一遍。","My uncle’s first box of type had only commas and question marks. Two things to learn first. Let people finish and ask again."],
		["今天校对完，我留了个问号。下一节课果然收到了另一位目击者的回信。","I left a question mark in the proof. Another witness wrote back before the next bell."]
	],
	[ # 亚历克斯
		["第七张地图","Map Number Seven"],
		["拐角有盏灯不亮。再往前两扇门，我给你开着灯。","One streetlight’s out at the corner. Two doors down. I’ll leave mine on."],
		["我习惯画两条回家的路。今天这张纸还有地方，你想走哪条？","I draw two ways home. There’s space left on this page. Which way would you go?"],
		["标出绕远的小路","Mark the longer way"],
		["从图书馆绕回去，会多经过一家面包店。嗯，值得。","Past the library takes us by a bakery. Worth the extra block."],
		["六把旧钥匙","Six old keys"],
		["每次搬家，大人都把失效的备用钥匙给我。我总带着它们，走起路来，像有人也在旁边走。","Every move I got the spare key that didn’t fit anymore. I carried them all. The jingle sounded like someone walking next to me."],
		["昨天走那条远路时我忘了带钥匙串。走到一半才发现，旁边真的有人。","Forgot my key ring on the long way yesterday. Halfway down I realized someone really was walking beside me."]
	]
]

static func line(index:int,field:int) -> String:
	if index>=25:return Locals.line(index,field)
	return Book.word(ROOMS[index][field])

# After the daily conversation the player can ask one more question about
# the room. These small exchanges can be revisited without another reward.
const QUESTIONS=[
	["楼梯真的会唱歌？","A singing stair?","第三阶低，第四阶高。以前我夜里偷吃饼干，总在这儿穿帮。","Third step low, fourth step high. Got me caught sneaking cookies every time."],
	["输了真要收瓶盖？","Loser picks up?","嘘……床底那一排全是我哥输的。他没收，我舍不得。","Shh. The row under the bed is from games my brother lost. He never picked them up. I couldn’t either."],
	["恐龙叫什么？","Dinosaur’s name?","队长。它永远坐第一排，关键时刻还会咬住弟弟的被角。","Captain. Always in the front row. Keeps my brother’s blanket in place with its teeth."],
	["喜欢哪个词？","Favorite word?","『又』。雨又下起来了，你又来了。读起来有下一行。","‘Again.’ Rain again. You’re here again. It leaves room for another line."],
	["猫耳谁戴最合适？","Who suits the ears?","邮递员。他发现以后，每次路过都会特意把帽子摘下来。","The mail carrier. Since he noticed, he takes his hat off every time."],
	["我是哪一枚？","Which one am I?","边上那颗掉漆的。用得最多。你可别只记住前半句。","The chipped one. It’s the one I use the most. Remember that second part."],
	["柠檬皮留着干嘛？","Why save the peel?","塞进球鞋。我爸说整条街一闻就知道我来训练了。","For my sneakers. Dad says the whole block can smell practice coming."],
	["秒表找到了吗？","Found the timer?","在我枕头底下。上面停在七分二十秒，刚好是我今天午睡的时间。","Under my pillow. Seven minutes and twenty seconds. Exactly the length of my nap."],
	["袜子有名字吗？","Do they have names?","一只叫左，另一只也叫左。对，终于有人问到这段了！","Left. And Left. Finally, somebody asked!"],
	["灯罩怎么歪的？","The lampshade?","我说好只踢纸团，忘了里面裹着橡皮。后来我用袜子。","I only kicked paper. Forgot there was an eraser inside. Switched to socks."],
	["要再看一遍吗？","Another replay?","好，这回看边裁。她一路跟着跑，连鞋带都散了。","Yes. Watch the assistant referee. She kept up even with her laces undone."],
	["焦边归谁？","Who gets the edges?","以前归我。现在得先掰一半，免得你看着我吃。","They used to be mine. Now I break them in half so you get some too."],
	["鸭子打什么位置？","The duck’s position?","队长。它一走，后面自然就跟上了一整排。","Captain. One step and the whole line follows."],
	["敲四下呢？","What about four?","那是妹妹的暗号，『我有零食，你拿两个盘子过来』。","My sister’s code for ‘I have snacks, bring two plates.’"],
	["最喜欢什么风？","Best kind of wind?","刚好能吹动丝带，又不会把旁边场地的球吹过来的那种。","Enough to lift a ribbon without blowing balls over from the next court."],
	["薄荷茶放糖吗？","Sugar in your tea?","我不放。你那杯已经放好了。别笑，我只是记性好。","None for me. Yours already has some. Don’t smile. I just have a good memory."],
	["哪块路最平？","Smoothest stretch?","车站后边那条。能把一杯水从头滑到尾。试过三次，成了一次。","Behind the depot. You can carry a full cup the whole way. Worked once in three tries."],
	["会把针眼补上吗？","Mend the pinhole?","不会。我在旁边缝了颗星，让它看起来像故意留的。","No. I sewed a star around it so it looks intentional."],
	["谢幕要练几遍？","How many bows?","两遍。第一遍给观众，第二遍给终于敢站上台的自己。","Two. One for the crowd. One for finally getting on stage."],
	["夜里怎么练琴？","Late practice?","用指腹碰弦。妹妹说听着像雨滴掉在一把小伞上。","I brush the strings. My sister says it sounds like rain on a tiny umbrella."],
	["今天放什么？","What’s showing?","旧喜剧。最妙的地方我知道，但我想先听你笑。","An old comedy. I know the punch line. I want to hear you laugh first."],
	["颜料干了怎么办？","If the paint dries?","把调色纸剪成小窗户。这样冬天也能打开一小块夏天。","Cut the mixing paper into windows. You can open a little bit of summer in winter."],
	["能换手柄吗？","Swap controllers?","当然。你拿一号，我负责偶尔卡住，给你当个台阶。","Sure. Take player one. I’ll get stuck where you need a stepping stone."],
	["今天谁当主编？","Who’s the editor?","你。第一项工作，决定标题里到底需不需要三个惊叹号。","You. First decision. Do we really need three exclamation marks in a headline?"],
	["地图上那颗点呢？","That dot on the map?","这里。我习惯最后才标家。这张图上，它是第一个。","Here. I usually mark home last. This time I put it down first."]
]

static func question(index:int) -> String:
	if index>=25:return Book.pick("还有什么打算？","What else is planned?")
	return QUESTIONS[index][Book.locale]

static func answer(index:int) -> String:
	if index>=25:return Locals.answer(index)
	return QUESTIONS[index][2+Book.locale]
