extends RefCounted

const Locals=preload("res://game/voices_town.gd")
const Resident=preload("res://game/resident.gd")
const MOODS=[11,9,1,7,0,7,11,7,9,11,9,1,7,10,1,9,1,7,7,11,1,11,9,3,0]
# 两个回答和回访收尾各自的表情，编号沿用 People.MOODS。
const REPLIES=[
 [7,1,9],[9,11,9],[1,3,11],[7,1,0],[0,7,1],
 [7,11,1],[9,11,3],[7,1,10],[1,3,9],[11,3,1],
 [9,7,1],[1,11,1],[7,9,10],[10,1,11],[1,7,10],
 [9,3,10],[11,1,9],[7,3,0],[11,7,9],[7,1,11],
 [11,3,1],[7,1,11],[10,9,1],[3,11,0],[7,0,1]
]

# 按 town.json 的任务编号，再接秋冬春夏。用于在一次私聊结束后换话题。
const DAYS=[
 ["休息日常|不用赶时间的时候，你先做什么？|关掉闹钟|听到那一声咔哒，我就开始犯困了。|打开窗户|听见外面的声音，才知道一天已经开始了。",
  "Downtime|No rush. What do you do first?|Switch off the alarm|Just hearing the click makes me sleepy.|Open a window|The sounds outside tell me the day’s started."],
 ["等校车|车还没到。要不要猜第一辆经过的车是什么颜色？|黄色|你把校车也算上了，真会挑。|红色|我盯着路口。自行车也算吧？",
  "Bus stop|Still waiting. Guess the color of the first vehicle to pass?|Yellow|Counting the school bus too. Clever.|Red|Watching the corner. Bikes count, right?"],
 ["笔记页边|笔记最边上那条窄窄的空白，你拿来干吗？|画小人|给我画一个举手的吧，提醒我还有问题。|留给没听懂的题|那我先写个小问号。等下课再补齐。",
  "Margins|What do you put in that skinny notebook margin?|Doodles|Draw me a raised hand so I remember my question.|Things I missed|Tiny question mark for now. I’ll fill it in after class."],
 ["午餐交换|要换一口午饭，你愿意拿什么出来？|最喜欢的那一口|那得等我挑个分量一样大的，不能让你吃亏。|藏到最后的甜点|居然舍得！我也得拿出压箱底的了。",
  "Lunch trade|If we traded a bite, what would you offer?|My favorite bite|I’d find one just as big. Fair trade.|Dessert saved for last|You’d part with that? Time to bring out my best."],
 ["练习间隙|休息那一分钟，你最想听什么？|一句加油|好，等你喘匀气再喊，保证听得见。|安静一会儿|懂。球落地的声音都够响了。",
  "Water break|One minute off. What do you want to hear?|A cheer|I’ll wait till you catch your breath, then make it loud.|Quiet|I get that. The ball alone is loud enough."],
 ["社团合照|社团拍合照，有人眨眼怎么办？|拍一张全闭眼的|好啊，等有人偷偷睁眼就按快门！|留着这张|也对，至少能看出当时谁笑得最开心。",
  "Club photo|Somebody blinks in the group photo. Now what?|Everyone shut their eyes|Snap it when somebody peeks!|Keep the shot|True. At least we’ll know who laughed hardest."],
 ["换班小事|值班时突然空出五分钟，你会怎么用？|喝口水|我每次拧开盖子，又想起一件事。这回先喝。|往外看看|门口那块光斑都挪了这么远了。",
  "Between shifts|Five minutes free on shift. What’s your move?|Drink some water|I always remember a task at the first sip. Water first this time.|Look outside|That patch of light at the door has moved so far."],
 ["慢慢走|散步走到岔路，靠什么挑方向？|跟着面包香|那每次都得多绕半条街。我乐意。|跟着影子|回程呢？噢，反过来让它跟着咱们。",
  "Fork in the road|Choosing a way on a walk. What do you follow?|Smell of bread|Half a block extra every time. Gladly.|My shadow|And back? Oh, then it follows us."],
 ["自习桌|自习时桌面太满了，先收哪件？|摊开的书|合上一本，原来底下还有一本。|零食袋|我就知道，翻一页吃一口太明显了。",
  "Study desk|Desk’s full. What goes first?|Open book|Closed one. Another one underneath.|Snack bag|Knew it. A bite a page was too obvious."],
 ["片尾字幕|电影散场，你会等字幕走完吗？|等彩蛋|最怕等到最后，只有一个特别大的商标。|等灯亮|对，散场那一瞬间大家的表情也很好看。",
  "End credits|Stay for the credits?|For a bonus scene|I dread waiting all that time for one huge logo.|Till lights up|Yeah. Faces in that first light are worth watching too."],
 ["节目单|如果能给节日加个节目，你想加什么？|无声游行|那每个人都得靠表情打招呼了。|倒着走的接力|我来举终点旗。等等，我该站哪头？",
  "Program|One more act for a festival. What would you add?|Silent parade|We’d greet each other with faces alone.|Backward relay|I’ll hold the finish flag. Wait, which end?"],
 ["蜡烛|许愿吹蜡烛，一口气吹不灭怎么办？|找人帮忙|那就得把愿望也分给帮忙的人。|再许一次|好主意。多出来一个愿望！",
  "Candles|What if you can’t blow out all the candles?|Ask for help|Share the wish with whoever helps.|Wish again|Genius. An extra wish!"],
 ["赶路|赶时间时碰到长长的红灯，怎么打发？|数倒计时|数着数着，时间好像走得更慢了。|给自己哼首歌|好，走到下一站再唱副歌。",
  "On the way|Long red light when you’re in a hurry. What do you do?|Count down|Feels even slower when I count.|Hum a song|Okay. Save the chorus for the next stop."],
 ["晚餐习惯|吃晚饭最想听人问你什么？|今天好玩吗？|这个好，我就可以先讲今天最有意思的那一分钟。|还想再添点吗？|哈哈，听着就有热乎乎的饭菜味。",
  "Dinner talk|What’s the best question at dinner?|Did you have fun?|Then I get to tell my favorite minute first.|Seconds?|Ha! I can smell a hot meal already."],
 ["读到一半|书读到最精彩的地方，人却困了。怎么办？|再读一页|好，先说好，不能是那种一页一章的。|拿张纸当书签|我会写个问题夹进去，明天接着猜。",
  "Halfway through|Great chapter, sleepy eyes. Now what?|One more page|Deal. No sneaking in a whole chapter.|Paper bookmark|I’ll leave a question in there for tomorrow."],
 ["画错一笔|画歪一笔，橡皮偏偏找不到了。|接着画成树枝|有道理，树枝没义务长直。|换个方向看|转半圈，居然像条笑弯了的眉毛。",
  "Stray line|Crooked line. Missing eraser. Ideas?|Make it a branch|Branches don’t owe anyone a straight line.|Turn the page around|Half a turn and it’s a laughing eyebrow."],
 ["排练尾声|最后一个音弹完，留几秒安静比较好？|一秒|刚好能听清谁先笑出来。|等回声散完|嗯。最后一点声音也值得听完。",
  "Rehearsal|How long a silence after the last note?|One second|Just enough to hear who laughs first.|Till the echo fades|Yeah. Even the tiniest sound deserves a finish."],
 ["秋天的气味|你靠什么知道秋天来了？|踩叶子的声音|咔嚓一声。我走路都想故意踩得响一点。|烤苹果的香味|那股香气从纸袋里钻出来，路都变短了。",
  "Fall signs|How do you know it’s fall?|Crunching leaves|I go out of my way for the loud ones.|Baked apples|That smell escapes the paper bag and shortens the walk."],
 ["手套失踪|冬天总有一只手套先不见。你先找哪里？|另一只手套里面|套在一起？我居然从没翻开看过。|去年那件外套|很有可能。去年冬天我还把零钱也落里面了。",
  "Lost glove|One glove always disappears in winter. Where would you look?|Inside the other one|Nested? Never thought to check.|Last year’s coat|Probably. Left my change in there last winter too."],
 ["春天预告|如果春天会提前一天打招呼，你觉得是谁来报信？|一只沾泥的鸟|它落在窗台上，信就印好了。|第一个打喷嚏的人|那我身边已经有好几位信使了。",
  "Spring notice|Who would bring a day’s notice of spring?|A muddy bird|One landing on a sill and the message is printed.|First person to sneeze|I already know several messengers then."],
 ["夏日冰块|夏天冰块化得太快，杯子里先放什么？|冻起来的葡萄|好主意，喝完还有点心。|第二块冰|哈哈，先给第一块找个伴。",
  "Summer ice|Ice melts so fast in summer. What goes in the cup first?|Frozen grapes|Good. A snack at the end too.|Another ice cube|Ha! Company for the first one."]
]

# 每人按秋冬春夏、常去地点、低落时、个人成长、完成放学邀约后排列。
const VOICES=[
 ["我想把第一片红叶夹在地图里，刚好指着回家的路。|一到冬天，旧手套里总能翻出糖纸。|小芽顶开土的时候，特别像有人在地下敲门。|要选这个夏天的味道，我投融化的冰淇淋。|回家这段路我记得，哪棵树有个疤都记得。|不想说话的话，咱们就数数今天路过的旧东西。|现在我会给照片写上日期啦。以后不用再猜那是哪个夏天。|一起排过的照片里，我还是最喜欢只拍到鞋的那张。",
  "First red leaf goes in my map, pointing home.|Winter always turns up candy wrappers in old mittens.|Sprouts look like somebody knocking from underground.|My vote for summer flavor? Melting ice cream.|I know this way home down to each scar on a tree.|No talking needed. Let’s count familiar things today.|I date my photos now. No guessing which summer it was.|Of the pictures we sorted, I still like the one with just shoes."],
 ["落叶比人难防。拍一下球，它就粘鞋底。|手这么凉，投进一颗得算两颗吧。|天黑得晚了。多投十个，谁也别拦。|夏天最爽的声音？投进空心球，再拉开汽水罐。|这篮板左上角有个旧印，打那儿特别准。|今天没劲就不比了。算我先提的，行吧？|现在练到第九球，我会先找找空位。别急着夸我。|上次你算那三次出手，我到现在还记得第二球该怎么打。",
  "Leaves stick to my soles. Harder to shake than defenders.|Cold fingers. Each basket should count twice.|Longer daylight. Ten extra shots. No arguments.|Best summer sounds? Swish, then a soda tab.|See the old mark high left on the backboard? Money.|No energy? We’ll skip the contest. My call, okay?|At nine I check who’s open now. Easy on the praise.|Those three shots we worked out? Still remember the second."],
 ["枫叶红得像我的鞋带，跑过一堆都分不清哪根松了。|冬天拧不开瓶盖，这次真是手套的错！|第一片能躺下看云的干草地，我要记住它。|我想把云冻成冰块，热的时候一人发一朵。|这里地板弹一下就知道球充够气没。|你先歇着。我也歇，省得你一个人坐不住。|我学会在别人问之前说「有点累」了。只练了……好多次。|上回接球，我一看见你的手势就知道该往哪走了！",
  "Red leaves match my laces. Can’t tell which came loose!|This time it’s really the gloves keeping me from opening the bottle!|Saving the first dry patch of grass for cloud watching.|I’d freeze clouds and hand one out to everyone in the heat.|One bounce on this floor tells me if the ball needs air.|Take a break. I’ll rest too so you won’t get restless.|I can say I’m tired before anyone asks. Only took… lots of tries.|That dig! Your hand signal told me right where to go."],
 ["把落叶挪到句尾，就有了一个沙沙响的句号。|冬天说话能看见白气。诗好像有形状了。|草尖的水珠，像一句还没来得及落下的问号。|夏天的球门装得下好长的一段黄昏。|沿这条边线走，正好够想完一行诗。|今天就把难过那行空着。空着也能读。|最近我会把诗读出声了。草稿也算吧？|上次拼好的借书卡，我记住的反而是撕开那条线。像条小路。",
  "A fallen leaf makes a rustling period.|Winter breath gives a poem shape.|Dew on grass. A question mark about to drop.|A summer goal holds such a long dusk.|One sideline. Just long enough to think a verse through.|Leave a blank for the hard part today. It still reads.|I read my poems aloud now. Drafts count, right?|That card we put together… the tear looked like a path."],
 ["松鼠藏东西的时候，从来不看身后。……我可没跟着它。|雪地脚印最好画。模特跑了也没事。|春天。长椅底下多了几双小眼睛。|天一热，猫全变成了地毯。|球场边要留一条路。小动物也要经过。|……我在。跟猫待在一起也可以一直不说话。|上次有只猫走开了。我没追。后来它自己回来了。|公园那窝小猫里，耳朵缺一点的那只，还认得你吧。",
  "Squirrels never check behind them when hiding things. …I wasn’t following.|Tracks in snow make good sketches. Models can leave.|Spring. A few more eyes under the bench.|Heat turns cats into rugs.|Leave a path by the court. Critters pass through too.|…I’m here. Cats don’t need conversation either.|A cat walked off. I didn’t chase it. Came back on its own.|The kitten with the nicked ear from the park… bet it knows you."],
 ["风把叶子吹出来的路线，居然比我的箭头漂亮。|戴手套画不出虚线，全成了毛毛虫。|我喜欢春天。换了薄鞋，急停不那么响了。|夏天笔记本要垫块毛巾，汗会把线洇开。|这儿坐高一排，能多看到两条传球路线。|要不听我说说今天画坏的那几页？你可以不说。|以前画完一页只数失误。现在也圈好球了。|咱俩练过的那个假动作，我画了三遍才像。",
  "Leaves blow prettier routes than I draw.|Mittens turn dotted lines into caterpillars.|Spring shoes. Quieter stops.|Summer sweat smudges my playbook. Towel underneath.|One row up, two more passing lanes visible.|Want to hear about the pages I ruined? You can just listen.|I used to count mistakes. I circle good plays now too.|Took three sketches to get our fake right."],
 ["踩着叶子运球，听着像有人一路给我鼓掌。|手冷？抢两个篮板就热了。|春天第一场街球，我得穿最亮那双鞋。|夏天的柠檬水要酸到眯眼才够劲。|这块地板，我闭眼都知道哪儿会响。|谁规定今天非得赢？走，喘口气。|现在有新人来，我先问他想打哪个位置。|咱们挑的那颗小篮球，我都想拿来投两个！",
  "Leaves clap along when I dribble.|Cold hands? Grab two rebounds.|Brightest shoes for spring pickup!|Summer lemonade should make you squint.|I know every squeaky spot on this floor.|Who says you have to win today? Breathe.|Rookies get first say on positions now.|That tiny ball we picked? I want a shot!"],
 ["秋季清单第一条，先把落叶扫出边线。|冬训要多算五分钟。找手套。|春风一起，名单得拿两个夹子。|夏天最难排的是大家轮流装水的顺序。|网柱、护垫、地板。好，检查完毕。|今天从清单上划掉一件事吧。你挑。|我试着只提醒一次。大家居然都记得。|上回咱们用的拍子，我记在哨子盒里了。",
  "Fall list. Sweep the sidelines first.|Winter drills need five extra minutes. Lost gloves.|Two clips for rosters in a spring breeze.|Hardest summer rota? Refilling bottles.|Posts, pads, floor. Checked.|Cross one thing off today’s list. Your pick.|Tried one reminder. Everyone remembered.|Our rhythm’s written inside my whistle case."],
 ["南瓜有了脸，排球凭什么不能有？|围巾一围，讲冷笑话就不怕冻着了。|春天花粉多。打喷嚏能算掌声吗？|冰棍也怕热。证据？它在流汗！|这儿回声大，我的笑话能自动再讲一遍。|今天笑话停播。想听的时候你点个头。|有人摇头我就换个梗。这招比硬讲管用。|那台吃币的机子，我路过都要拍两下口袋。",
  "Pumpkins get faces. Why not volleyballs?|Scarf on. Ready for cold jokes.|Pollen season. Do sneezes count as applause?|Ice pops hate heat. Look, they’re sweating!|Great echo. Automatic joke replay.|Jokes off today. Nod when you want one.|Someone shakes their head, I switch jokes. Works better.|That token eater we played? Still checking my pockets."],
 ["树叶都拐弯了，我这脚球肯定也能！|冬天呼一口气，像不像上场的烟雾？|春天第一块新草皮，好想跑个来回。|夏天要是球门也有遮阳帽就好了。|这块场地的斜角最适合试弧线！|今天慢点？好吧，我把两步当一步走。|我现在会先停一下再起脚。就一下！|一、二、三！上次你数的速度，我记住了。",
  "Leaves can curve. So can my shots!|Winter breath! Instant entrance fog!|Fresh spring grass. I want a sprint!|Wish goals had sun hats in summer.|Best angle here for a curler!|Slow day? Okay, two steps for one.|I pause before shooting now. A tiny pause!|One, two, three! Still got your tempo."],
 ["落叶盖住中线，我就当没看见。|天黑得早，多看一遍比赛录像也行。|草刚冒尖的时候最容易看清脚印。|夏天跑客场，我挑背阴那排座位。|站在底线往前看，哪儿能冲一清二楚。|先别复盘了。说件今天做对的事吧。|我回看录像的时候，也会看队友在等什么了。|咱们标过的车次，回程那条我描粗了。",
  "Leaves over midfield? What line?|Dark early. Time for another replay.|Fresh grass shows every footprint.|Summer away bus? Shady side.|Best view of openings is from the back line.|Skip the review. One thing you did right today?|Now I watch what teammates wait for too.|Thickened the return line on our bus map."],
 ["烤苹果要趁秋天。我喜欢连皮一起烤。|冬天烤箱门一开，眼镜就白了。|第一颗草莓要留给最小的蛋糕。|夏天打奶油，我连碗都先冰一下。|这边看台底下最凉快，放点心正合适。|面团也得歇一会儿才好揉。你也可以。|现在试吃，我也给自己留一块了。|上回分面包那块焦边，我还挺惦记的。",
  "Fall apples bake best skin on.|Winter oven fogs my glasses.|First berry for the tiniest cake.|I chill even the cream bowl in summer.|Cool under these stands. Good for snacks.|Even dough needs a rest. You can too.|I save myself a taste now too.|Still thinking about that crusty roll we sorted."],
 ["日落提早。训练表得往前挪两格。|手冷的时候，系鞋带得多留二十秒。|春天多出来的日照，先不安排。|夏天训练要给每次补水画个圈。|从这条线走到那头，正常步幅四十六步。|今天的任务删一半。剩下的明天再排。|现在我会在计划上写「可改」。省了半块橡皮。|上次你改的那步跑位，我留在新版表上了。",
  "Earlier sunset. Move drills up two squares.|Cold fingers. Twenty extra seconds for laces.|Extra spring daylight. Unallocated for now.|Circle every summer water break.|Forty-six normal strides across here.|Halve today’s list. Reschedule tomorrow.|My plans say “flexible” now. Saves erasers.|Your change to that route made the new sheet."],
 ["……踩叶子比我喊口令还响。|围巾挡着嘴，反倒敢大声点。|春天那些小鸟，嗓门真大啊。|夏天人少的时候……喊错了也没关系。|站在这儿，最后一排也能看见手势。|……我可以听。你慢慢说。|点到我的时候，现在能直接说到了。|我们试口令那次，对面真的听见啦。谢谢。",
  "…Leaves louder than my calls.|Easier to speak behind a scarf.|Spring birds have huge voices.|Quiet summer days… mistakes sound okay then.|Even the back row can see signals here.|…I can listen. Take your time.|I answer roll call right away now.|They heard our practice call across the field. Thanks."],
 ["落叶比风向标还诚实，您看……抱歉，又说得太正式了。|冬天我多带一条干毛巾，万一有人忘了呢。|风向变得快，春天打球得多等半拍。|夏天场边有块阴凉，留给等场的人吧。|这儿网带中间有点低。等会儿我去问问。|如果不介意的话，今天我们可以不记分。|我学着先问问大家，再订场地了。|谢谢你帮我算通票。轮着来的主意很公平。",
  "Leaves read wind better than flags, sir… Sorry, too formal.|Extra winter towel in case anyone forgets.|Spring wind shifts. Wait half a beat.|Summer shade for those waiting, please.|Net’s low in the middle here. I’ll ask.|No scores today, if you like.|I ask everyone before booking now.|Thanks for counting the passes. Taking turns is fair."],
 ["落叶也爱压线。眼光不错。|冬天夸人有个好处，脸红可以怪风。|薄荷都发芽了，你的发球呢？|夏天晒得我连吐槽都想挑短的。|这场地边线够宽了吧？给你留的。|今天免点评。你已经够努力了。|我学会夸完不加一句「但是」了。别笑。|你看穿的那三次发球，我还记着呢。",
  "Leaves hit the line too. Good taste.|Winter praise. Blame blushes on wind.|Mint’s sprouting. How’s that serve growing?|Summer heat. Even my digs get shorter.|Lines wide enough here? Just for you.|No critiques today. You’ve tried plenty.|I can praise without a “but” now. Don’t laugh.|I remember those three serves you read."],
 ["叶子底下藏小坑，秋天我也有走路的时候。|轮子一冷，声音就像拆糖纸。|春天路面晒干的第一段，归我了。|夏天滑完一圈，T 恤能拧出个湖。|站牌这边那块砖，一过就响。|走不动就坐会儿。板子翻过来就是凳子。|我开始给新手画平路了，下坡留到第二页。|你记住的那条近路，拐第二个弯真省时间。",
  "Leaves hide bumps. Even I walk in fall.|Cold wheels sound like candy wrappers.|First dry spring stretch is mine.|Summer lap. Wring a lake out of my shirt.|Hear that brick by the bus sign click?|Tired? Flip the board. Instant seat.|Mapping flat routes for beginners. Hills on page two.|That shortcut we learned saves time at turn two."],
 ["秋天，逆光的叶子自己会亮。|冬天的窗户能拍到两幅画，外面一幅，屋里一幅。|春天拍花，最好等风停一秒。|夏天的影子中午最短，像一小块贴纸。|公园那张长椅，刚好能把湖框起来。|今天相机放包里。……你不用笑。|现在按快门以前，我会问大家想怎么站。|我们拼好的底片，笑得最傻那张……我留着呢。",
  "Fall leaves light themselves from behind.|Winter glass gives two pictures, in and out.|For spring flowers, wait one windless second.|Summer noon shadows. Little stickers.|That park bench frames the lake.|Camera stays packed today. …No need to smile.|I ask how people want to stand before I shoot now.|Kept the goofy grin from the negatives we sorted."],
 ["秋季活动表上有块咖啡印。就当是枫叶吧。|冬天开会，我赞成先发热饮。|春天窗户一开，会议记录就想飞走。|暑假？我投票赞成延长。|这里翻书的声音，正好能盖住耳机漏出来的鼓点。|散会。今天你不欠谁一份解释。|我现在会把自己的意见也写进会议记录。|校史展那个改过的年份，你不说我还真没看出来。",
  "Coffee stain on the fall calendar. Call it a leaf.|Winter meetings need cocoa first.|Spring windows open, minutes fly out.|Summer break? I vote to extend.|Pages turning here cover the beat in my headphones.|Adjourned. No explanations owed today.|I include my own views in the minutes now.|Would’ve missed that year we fixed for the exhibit."],
 ["落叶这段伴奏，扫帚一来就没了。|手冻僵了，和弦只能挑简单的。|春雨打玻璃，八分音符。|蝉一开嗓，吉他就得让一让。|这广场的钟一响，底下正好能接个和弦。|今天就听低音吧。咚，咚。慢慢来。|我把弹错那一小节留下了。挺像我的。|咱俩录的那四小节，笑声我可没剪。",
  "Leaves on percussion till the broom comes.|Cold fingers. Easy chords only.|Spring rain on glass. Eighth notes.|Guitar yields to summer cicadas.|Square clock rings. Perfect time for a chord.|Just bass today. Boom, boom. Easy.|Kept the bar I flubbed. Sounds like me.|That laugh in our four bars? Still there."],
 ["秋天一挥彩球，满天叶子也跟着挥！|手套鼓掌闷闷的，得靠跺脚补上。|春风能把彩带吹到最后一排。|夏天看电影，最期待进门那股凉气。|这里最靠边的座位，其实看得特别清楚。|不想跟着笑也没关系。我陪你歇一段。|我现在会主动问一句，有没有人想坐过来。|那天你给我留的椅子，我一眼就看到了！",
  "Fall leaves wave with the pom-poms!|Mittens muffle claps. Stomp too!|Spring wind takes ribbons to the last row.|Summer movies. Love that first cool blast.|Great view from those end seats here.|No need to smile along. I’ll sit this one out too.|I ask if anyone wants to sit with me now.|Saw the chair you saved me right away!"],
 ["一片枫叶，正反面能调出两个秋天。|雪地的阴影才是最好看的蓝。|春天的绿，得往黄里加很少很少的蓝。|夏天的天空像颜料没兑水。|湖边这块蓝，得侧着头才看得见。|灰色也有好多种。今天不必非得画亮色。|最近我会先把没画完的那页摊开给人看。|我们挑过的那两张湖水色卡，我并排放着呢。",
  "Two sides of one leaf. Two autumns.|Snow shadows make the best blue.|Spring green takes just a speck of blue in yellow.|Summer sky. Undiluted paint.|Tilt your head for this blue by the lake.|So many grays. Bright colors can wait.|I show unfinished pages now.|Our two lake swatches still sit side by side."],
 ["秋天是收集关。捡完一片又刷十片。|冬天戴手套玩街机，自动解锁困难模式。|春季更新。树的贴图终于绿了。|夏天角色跑两步就掉体力，太写实了。|这台机子的投币声，我闭着眼也认得。|卡关了就暂停。存档还在呢。|现在我会等二号玩家准备好再按开始。|咱俩挤上排行榜的缩写，我背得出来。",
  "Fall collection quest. One leaf down, ten respawn.|Mittens unlock hard mode.|Spring patch. Green tree textures at last.|Summer stamina drain. Too realistic.|Know that coin sound anywhere.|Stuck? Pause. Save’s still there.|I wait for player two before pressing Start now.|Still know our initials from that high score."],
 ["秋天校报缺张封面，我已经采访了三片叶子。|冬季头条，谁拿走了最后一杯热可可？|春天第一朵花得核实，至少走两条街。|暑期特刊能不能只印一张寻冰启事？|这条街的招牌换了个字，你看出来了吗？|今天不采访。你说什么都不登。|最近我总会多问一句，能不能引用这句话。|那天翻旧报纸，幸好你提醒我核对了日期。",
  "Fall cover hunt. Three leaves interviewed.|Winter scoop. Who got the last cocoa?|First spring flower? Check two streets at least.|Summer issue. One missing-ice notice?|One letter changed on this street. Spot it?|No interviews today. All off the record.|I ask before quoting now.|Good thing we checked those old newspaper dates."],
 ["树一落叶，路牌就好找了。|冬天那条近路……背阴。还是走大路。|开花以后，每条街都有自己的颜色。|夏天找路，我记有树荫那边。|这里的书架编号，比街道清楚。|……不用找话。安静一下也行。|最近我认路的时候，顺便也记住了人。|上次没用导航走完的那段……我认识了。",
  "Bare trees. Easier to spot street signs.|Winter shortcut… too shady. Main road.|Each street has its own spring color.|Summer routes. I remember the shady side.|Shelves numbered better than streets here.|…No small talk needed. Quiet’s fine.|I remember people along the route now.|That stretch we walked without directions… I know it."]
]

# 同一间教室或一张午餐桌上，对话仍由这个人自己的习惯开场。
const SCHOOL=[
 ["我在笔记本里留了一页，专记老师说过的怪比喻。|今天的餐巾纸能折出两条船。","Saving one page for weird teacher metaphors.|Today’s napkin folds into two boats."],
 ["这一题换算成比分，我早就答完了。|吃饭也行，投纸团也行。我就不信投不进。","Turn that problem into scores and I’m done already.|Lunch first. Then I’m making that paper shot."],
 ["少一支笔吗？我有三支……两支，刚借出去一支。|我拿了两把叉子。肯定有人忘带嘛。","Need a pen? I’ve got three… two. Lent one out.|Two forks. Somebody always forgets."],
 ["黑板擦过以后，有几个字像藏在雾里。|面包袋窸窸窣窣，像一小块会响的草地。","A few words left in the chalk fog.|Bread bag rustles like a patch of grass."],
 ["窗边有只鸟。……我在听课。|嘘。窗外那只松鼠拿的比我还多。","Bird at the window. …I’m listening.|Shh. That squirrel has a bigger lunch than mine."],
 ["同一道题，我把两种解法画在左右两边了。|午休的座位我也能画成跑位图。坏习惯。","Two solutions drawn side by side.|Could diagram lunch seats like a play. Bad habit."],
 ["老师一说分组，我就想喊挑人了。|谁把柠檬切这么厚？正合我意！","Teacher says groups. I’m ready to draft!|Who cut the lemons this thick? Perfect!"],
 ["铅笔两支，橡皮一块。好，没落东西。|今天午饭在清单最上面。已经打勾了。","Two pencils, one eraser. All set.|Lunch tops my list today. Already checked off."],
 ["橡皮擦最怕什么课？美术，天天掉渣。|要是薯条也排队，最短的那根算插队吗？","My eraser hates art. Falls to pieces.|Do short fries get to cut in line?"],
 ["我知道答案！等等，题还没念完啊。|我刚想冲去排队，发现袋子就在手里。","I know! Wait, that wasn’t the whole question?|Nearly sprinted for lunch. Bag’s right in my hand."],
 ["前排漏抄了第二行。我这儿看得清楚。|午餐桌也有中线。我的盘子刚刚越位了。","Front row missed line two. Clear view back here.|My plate just went offside across the table."],
 ["把步骤当食谱记，最后还真能对上。|面包掰开先闻一下。嗯，这个发得好。","Steps like a recipe. Actually works.|Sniff the bread first. Mm, good rise."],
 ["每页十六行。我留了两行给临时问题。|午休还够慢慢嚼。别问我算了几次。","Sixteen lines. Two reserved for questions.|Time to chew slowly. Don’t ask how often I checked."],
 ["我举手了。……还得再高一点吗？|这儿……应该可以坐吧？我把包拿开。","My hand’s up. …Higher?|Here… is this seat okay? I’ll move my bag."],
 ["靠过道的笔掉了，我帮忙递过去。|要餐巾吗？我习惯多拿一张。","Dropped pen by the aisle. I’ll pass it over.|Napkin? I usually grab a spare."],
 ["这行字写得真有悬念。谁看清了？|今天的薄荷糖留到饭后。算奖励。","Such mysterious handwriting. Anyone read it?|Mint after lunch. A reward."],
 ["课桌下面这根横杠，踩着有点像板子。|面包夹得这么长，装四个轮子都行。","Desk bar feels like a board underfoot.|Sandwich long enough for four wheels."],
 ["阳光把尺子的刻度印在纸上了。|窗边的杯子折出一道彩虹。别急着拿。","Light prints the ruler marks onto paper.|Rainbow through that glass. Leave it a second."],
 ["这段重点我画了双线。旁边那个音符忽略掉。|午餐时间暂停表决。尤其是吃什么这件事。","Underlined twice. Ignore the music note.|Voting suspended at lunch. Especially on lunch."],
 ["翻页声挺齐。咱们班节奏不错。|勺子碰餐盘，叮。找到今天的第一个音了。","Pages turn together. Class has rhythm.|Spoon hits tray. Ding. First note of the day."],
 ["如果全班一起举手，点谁才好啊？|这里还能坐一个！挤挤就能坐两个。","What if we all put our hands up?|Room for one more! Two if we scoot."],
 ["白粉笔落在袖口，像一点没化的雪。|番茄碰到面包那一圈，颜色最漂亮。","Chalk on my sleeve. Unmelted snow.|Best color is where tomato meets bread."],
 ["课堂隐藏成就，笔还没掉地就接住了。|补给时间。为什么吃蔬菜不掉落奖励？","Secret achievement. Caught the falling pen.|Refueling. Why no bonus drops for vegetables?"],
 ["我刚举手，老师就说「最后一个问题」。压力好大。|午休快讯，最后一块披萨被切成了八份。","Last question? Pressure’s on.|Lunch bulletin. Last slice cut eight ways."],
 ["记下教室号了。……座位也记了。|靠边挺好的。能看清两头的队排到哪儿了。","Room number noted. …Seat too.|Edge is good. Can see both lines from here."]
]

static func _phrase(index:int,part:int) -> String:
	return Book.word(VOICES[index]).get_slice("|",part)

static func memory(index:int,activity:Dictionary) -> Array:
	var h=Book.hero
	var task=activity.get("task",-1)
	var done=h.get("field",{}).get("done",[])
	if done.size()>index and done[index]>=0 and done[index]<=h.day and h.day-done[index]<=1:
		return [_phrase(index,7),1]
	# 只认双方实际参加的节日，不能仅凭日历或其他同伴的票根推断。
	var pages=h.get("festivals",{}).get("pages",{})
	for day in [int(h.day),int(h.day)-1]:
		if day<0:continue
		var page=pages.get(str(day),[])
		if page.size()!=4 or page[2]!=index or day==h.day and page[1]>h.time:continue
		var id=Book.calendar(day).event
		if id<0:continue
		var event=Book.db.events[id]
		var name=event[3+Book.locale]
		var activity_name=event[5+page[0]*2+Book.locale]
		return [Book.pick("%s那张票根我留着呢。还记得咱俩选的「%s」吗？","I kept our ticket from %s. Remember choosing “%s” together?")%[name,activity_name],11]
	if h.mood<35 or h.energy<=12:return [_phrase(index,5),6]
	if h.chapter[index]==6 and Book.today.grade==4 and h.storyDay[index]==h.day:
		return [Book.db.stories[index][14+Book.locale],9]
	if h.chapter[index]==1 and h.storyDay[index]>=0 and h.storyDay[index]==h.day-1:
		return [Book.db.stories[index][6+Book.locale],7]
	if h.growth[index]>=5 and ((h.day+index)%3==1 or h.talked[index]==h.day):
		return [_phrase(index,6),9]
	if activity.get("area",-1)==Book.db.hangouts[index] and task in [4,5,7,9,14,15,16]:
		return [_phrase(index,4),MOODS[index]]
	return []

static func student_day(index:int,activity:Dictionary) -> Array:
	var h=Book.hero
	var t=int(activity.get("task",-1))
	var season:int=Book.today.season
	var roll:int=(h.day+index+int(h.time/180))%5
	if h.time>=1230 and t==0:return [_phrase(index,season),8]
	if t in [2,3]:return [Book.word(SCHOOL[index]).get_slice("|",t-2),7 if t==2 else 1]
	if roll==3 and h.growth[index]>=5:return [_phrase(index,6),1]
	if roll==4 and h.talked[index]==h.day and h.topics[index]==0:return [Book.db.voices[index][4+Book.locale],1]
	return [_phrase(index,season),MOODS[index]]

static func local_day(index:int,activity:Dictionary) -> Array:
	# 私聊过后仍有独立的当天观察。未回报的委托永远读不到结局。
	var h=Book.hero
	if h.favors[index-25]==1 and activity.get("area",-1)==Resident.place(index):
		return [Resident.line(index,0),7]
	return [Book.word(Locals.TODAY[index-25]),8 if h.time>=1230 else 1]
