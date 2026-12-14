extends RefCounted

const AREAS=[14,17,12,17,25,31,17,19]
const HOSTS=[1,21,0,23,25,5,18,4]
const TITLES=[
	["旧体育馆","Old Gym"],["学校天台","School roof"],["湖边木屋","Lake cabin"],["走廊公告栏","Hallway board"],
	["商业街小铺","Main St stall"],["广场露天球场","Outdoor court"],["学校礼堂","Auditorium"],["公园救助角","Park shelter"]]
const USES=[
	["自由训练与私人赛","Practice & private games"],["花园长椅谈心","Garden bench chats"],
	["秘密基地聚会","Secret clubhouse"],["和艾玛编周报","Emma’s weekly paper"],
	["新品与快闪兼职","Specials & pop-up shifts"],["夜间篮球赛","Night basketball"],
	["年度演出","Annual show"],["领养与陪伴","Adoption & care"]]
const INTRO=[
	["有人在积灰的地板上画了个三分线。擦干净，今晚说不定真能投上一球。","Someone traced a three-point line in the dust. Let’s get the floor ready to play."],
	["风从水塔那边吹过来。给花苗找个背风角，再给来看花的人留个位子吧。","The wind comes past the tank. Let’s shelter the flowers and leave a seat for visitors."],
	["门上留着我们才认得的暗号。带一个朋友来，今晚的木屋就热闹了。","Only we know the sign on the door. Bring a friend and make this place come alive."],
	["艾玛把图钉攥在掌心。『先给消息留个位置，再弄清哪些话真的能登。』","Emma holds out a handful of pins. “Let’s make space for stories, then check which ones we can print.”"],
	["店主借了我们一辆旧推车。整理好摊位，街角就有一份新工作了。","The shopkeeper lent us a cart. Let’s turn the corner into a little job of our own."],
	["场线已经看不清了。镇上派人来修灯，我们负责把场地重新画好。","The lines have faded. The town will fix the lights while we restore the court."],
	["帷幕缝里透出一束光。今年的节目单就夹在第一排座位上。","Light slips through the curtain. This year’s program is tucked into the front row."],
	["长椅下面有个小家伙。救助站的人带来了干净的毯子，等我们一起布置。","A little face peers out from under the bench. The rescue team brought clean blankets."]]

# Each row is a three-step job. The UI shuffles tools, keeping the clues in order.
const WORK={
	0:[
		["球滚到脚下会绊人，先把场地腾出来。","Loose balls roll underfoot. Clear the court first.","收球入筐","Collect balls"],
		["鞋印底下全是砂粒，湿布会把地板磨花。","Grit under the footprints would scratch the boards if we wiped now.","扫去砂粒","Sweep grit"],
		["最后把汗迹擦掉，等地板晾干。","Only the sweat marks are left. Clean them and let the floor dry.","擦净地板","Mop floor"]],
	1:[
		["花箱里还是空的，得给根留点松软的地方。","The planter is empty. Give the roots a soft bed.","铺营养土","Add soil"],
		["小苗等着搬家，给每一株留出空隙。","The seedlings need a home, with space between them.","移栽花苗","Plant seedlings"],
		["土面发白了，顺着花箱边缘慢慢来。","The soil is pale and dry. Go slowly around the edges.","浇透花箱","Water roots"]],
	3:[
		["旧海报的胶还粘在墙上。","Old poster glue still clings to the wall.","揭掉残纸","Peel scraps"],
		["先装一块能按进图钉的底板。","We need a surface that will take pins.","固定软木板","Fit corkboard"],
		["艾玛抱来『校闻』和『待核实』两张大字条。","Emma brings two labels, News and Unverified.","分栏贴标题","Pin headings"]],
	4:[
		["开摊前，先把推车停稳。","Keep the cart from rolling before we open.","锁住车轮","Lock wheels"],
		["摊面沾着去年的枫糖，先别摆货。","Last year’s syrup is still sticky. Don’t set out stock yet.","清洗台面","Clean counter"],
		["面包师送来了试卖的第一批货。","The baker has delivered our first batch.","陈列商品","Stock shelves"]],
	5:[
		["场地上尽是碎叶，颜料沾不牢。","Paint won’t stick to a court covered in leaves.","清扫落叶","Clear leaves"],
		["两头的边线得一样宽，先找准位置。","Both ends need to match. Mark the distances first.","拉尺定位","Measure lines"],
		["沿着粉笔印慢慢滚过去。","Follow the chalk with the roller.","刷白场线","Paint stripes"]],
	7:[
		["围观的人太多，它还不敢出来。","There are too many onlookers for it to come out.","请大家退开","Make room"],
		["让救助员来检查一下，确认有没有主人。","The rescue team can check for an owner.","联系救助站","Call shelter"],
		["救助员做完了检查，要给它一个安静的小窝。","The checkup is over. Give it a quiet spot to curl up.","铺好毯子","Lay blanket"]]
}
# Two permanent designs. Salvage takes longer and keeps every site attainable at zero cash.
const PLANS={
	0:[["旧木看台","Reclaimed bleachers"],["红漆球馆","Crimson court"]],
	1:[["花箱旁的木椅","Planter bench"],["藤架下的长椅","Pergola bench"]],
	3:[["牛皮纸专栏","Kraft paper columns"],["彩色剪报墙","Color clippings"]],
	4:[["旧木小推车","Wooden cart"],["条纹遮阳棚","Striped canopy"]],
	5:[["白线半场","White half court"],["蓝漆夜场","Blue night court"]],
	7:[["旧木暖窝","Timber den"],["向阳小屋","Sunny shelter"]]
}
const NEWS=[
	[["图书馆的还书戳上全是枫叶。","The library’s return stamps are shaped like maple leaves."],["图书馆启用枫叶章","New maple stamps"],["图书馆要改成花房","Library to become a greenhouse"]],
	[["面包店新贴的价签写着『周五限定，苹果卷』。","The bakery tag reads “Apple rolls, Fridays only.”"],["周五试卖苹果卷","Friday apple rolls"],["每天都送苹果派","Free apple pie every day"]],
	[["球场门口的募捐盒上写着『给旧球找新家』。","The box at the court says “Give used balls a new home.”"],["球场回收旧球","Court collects used balls"],["球队取消训练","All practice canceled"]],
	[["湖边的观鸟册刚多了三张白鹭照片。","Three egret photos just appeared in the birding log."],["湖边有人拍到白鹭","Egrets seen by the lake"],["湖上出现白龙","White dragon on the lake"]],
	[["校车司机出示了失物清单，雨伞独占两页。","The driver’s lost property list has two pages of umbrellas."],["校车雨伞待认领","Claim umbrellas on the bus"],["校车改成了伞店","School bus turns umbrella shop"]],
	[["摄影社的报名表写明可以用手机拍摄。","The photo club form explicitly allows phone cameras."],["手机也能参加摄影展","Phone photos welcome"],["必须自带胶片机","Film cameras required"]]
]
const GOODS=[
	["枫糖可丽饼","Maple crêpe",5,22,0,0],
	["晚霞果茶","Sunset tea",4,0,14,0],
	["压花笔记本","Pressed-flower journal",7,0,0,2]]
const REQUESTS=[
	["还没吃午饭，想带一份裹着糖浆的热食。","I missed lunch. Something warm with syrup, please."],
	["刚跑完一圈，想喝一杯水果味的。","Just finished a lap. A fruity drink would be lovely."],
	["我想把街上听来的故事写下来。","I need somewhere to write the stories I heard today."]]
const CUSTOMERS=[25,38,51,64,77,32,45,58,71,84]
const PROGRAMS=[
	["纸船合唱团","Paper Boat Choir"],["星空默剧","Silent Stars"],["旧唱片之夜","Vinyl Night"],
	["枫叶影子戏","Maple Shadows"],["街角即兴爵士","Corner Jazz"],["灯塔独白","Lighthouse Monologue"]]
const PET_NAMES=[["松饼","Pancake"],["栗子","Chestnut"],["雨点","Raindrop"]]
