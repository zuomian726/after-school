extends RefCounted

# 每套两局，体验和之后的合练轮换出题。
const SUBJECTS=["数学","音乐","地理","数学","体育"]
const SETS=[
	[
		[["终场前落后 5 分，只剩两次出手。怎样追平？","Down five with two shots left. How do we tie?"],
		 ["两次上篮","Two layups"],["三分再上篮","Three then a layup"],["两个三分","Two threes"],1,
		 ["我跑去篮下等你。三分加两分，计分牌齐了！","I’ll cut to the rim. Three plus two puts us even!"]],
		[["我投进 4 个两分球，全队拿了 20 分。我贡献了多少？","I made four two-pointers. We scored 20. What was my share?"],
		 ["20%","20%"],["25%","25%"],["40%","40%"],2,
		 ["八分占两成？差点算错了，8 除以 20 是四成。","Eight points out of twenty. That’s forty percent."]]
	],
	[
		[["用四拍喊口令。第一拍接，第三拍传，下一小节第一拍扣。传球后隔几拍才扣？","Four beats per bar. Dig on one, set on three, spike on the next one. How many beats from set to spike?"],
		 ["两拍","Two"],["一拍","One"],["三拍","Three"],0,
		 ["三、四、一！听见脚步一起落地了吗？","Three, four, ONE! Hear our shoes land together?"]],
		[["每分钟 60 拍，八拍正好跑完一圈。两圈要多久？","At 60 beats a minute, one rotation takes eight beats. How long for two?"],
		 ["8 秒","8 sec"],["16 秒","16 sec"],["32 秒","32 sec"],1,
		 ["一秒一拍，数到十六，刚好换我发球。","One beat a second. On sixteen it’s my serve."]]
	],
	[
		[["战术图上北下南。我沿东侧边线向北跑，左脚往左传，球去了哪边？","North is up. I run north along the east touchline and pass left. Which way does the ball go?"],
		 ["东","East"],["南","South"],["西","West"],2,
		 ["面向北，左边是西。你已经跑到中路了！","Facing north, left is west. You’re already in the middle!"]],
		[["图上 1 厘米代表 5 米，量出两点相距 6 厘米。这脚传球多远？","One centimeter stands for five meters. Our dots are six centimeters apart. How long is the pass?"],
		 ["30 米","30 m"],["11 米","11 m"],["60 米","60 m"],0,
		 ["六格，每格五米。我把接球点标上了。","Six squares of five meters. I marked the receiving spot."]]
	],
	[
		[["还差 10 码拿到首攻。先推进 6 码，又退了 2 码。还差多少？","Ten yards for a first down. We gain six, then lose two. How far to go?"],
		 ["2 码","2 yd"],["4 码","4 yd"],["6 码","6 yd"],2,
		 ["净推进四码。我把下一条路线画到六码外。","Four yards gained overall. I’ll draw a six-yard route."]],
		[["四次传球分别推进 3、7、2、8 码。平均每次多少？","Four passes gain 3, 7, 2 and 8 yards. What’s our average?"],
		 ["5 码","5 yd"],["6 码","6 yd"],["7 码","7 yd"],0,
		 ["合计二十码，分成四份，每份五码。","Twenty yards split four ways makes five each."]]
	],
	[
		[["对手守在底线左角，右角空了。往哪儿打能让对方跑最远？","Our rival guards the left baseline corner. Where can we send them farthest along the baseline?"],
		 ["左角","Left corner"],["右角","Right corner"],["中间","Center"],1,
		 ["两个底角交替着打，空当就出来了。","Alternating corners opens up the court."]],
		[["双打时我已经站在网前左侧，右边没人。你补哪里？","I’m at the net on the left. Our right side is open. Where do you cover?"],
		 ["右侧空当","Open right"],["紧跟在我身后","Right behind me"],["左侧网前","Left at the net"],0,
		 ["我守左边，你补右边。这回球没从我们身边溜过去。","I held the left and you covered the right. Nothing slipped past us."]]
	]
]
