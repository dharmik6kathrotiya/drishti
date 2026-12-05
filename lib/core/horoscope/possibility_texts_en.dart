/// "Possibilities" lines: what a reading, a dasha period or a dosha could
/// mean for someone in a given life situation, and one thing to be careful of.
///
/// Rules for every language:
/// - Plain, short and practical; "may" and "traditionally", never certainty.
/// - Nothing frightening: no divorce, affairs, death, accidents or job loss
///   as predictions. Advice, not verdicts.
/// - Reading keys: `<area>.<situation>.<low|mid|high>` and
///   `careful.<area>.<low|mid|high>`, two variants each (the day picks one).
/// - Dasha keys: `dasha.<planet>.<married|unmarried|job|business|student|seeking|home|careful>`.
/// - Dosha keys: `manglik.*`, `sadesati.*`, `kaalsarp.careful`.
const possibilityTextsEn = <String, List<String>>{
  // ---- Love, by relationship status
  'love.married.low': [
    'Small things can turn into arguments at home. Listen first, and leave serious talks for a calmer day.',
    'Your partner may seem distant or short-tempered. Do not take it personally; a little patience keeps the peace.',
  ],
  'love.married.mid': [
    'Home life stays steady. A small kind gesture or a shared meal will mean more than you expect.',
    'An ordinary time for the marriage. Make time to talk about plans, not only chores.',
  ],
  'love.married.high': [
    'A warm time for the marriage. Good for a family outing, a shared decision or simply time together.',
    'Understanding with your partner comes easily. A good time to settle an old disagreement.',
  ],
  'love.partnered.low': [
    'Misunderstandings are possible. Say clearly what you mean and avoid testing each other.',
    'Moods may clash. Give each other space and avoid big decisions about the relationship for now.',
  ],
  'love.partnered.mid': [
    'The relationship stays steady. Honest talk about the future helps it grow.',
    'Nothing dramatic. Spend real time together rather than only messaging.',
  ],
  'love.partnered.high': [
    'A sweet time together. Good for meeting each other\'s families or talking about the future.',
    'Closeness comes easily. If you have been waiting to raise a serious topic, this is a good time.',
  ],
  'love.single.low': [
    'Not the best time to rush into a new relationship. Take time to know people properly.',
    'You may feel lonely or misread someone\'s interest. Lean on friends and family for now.',
  ],
  'love.single.mid': [
    'A calm time. New people may come through friends or work; let things grow slowly.',
    'Things move at an ordinary pace. Keep an open mind, but get to know someone before you trust them.',
  ],
  'love.single.high': [
    'A good time to meet new people, or for marriage talks in the family to move forward.',
    'Your warmth draws people in. A new connection may start; still go slowly and be yourself.',
  ],

  // ---- Career, by work status
  'career.job.low': [
    'Work may feel heavy, or a senior may be hard to please. Keep records, stay polite and stay out of office politics.',
    'Delays and extra work are possible. Do not quit or argue in anger; finish what is in front of you.',
  ],
  'career.job.mid': [
    'A steady time at work. Good for clearing pending tasks and learning something useful.',
    'Routine work goes fine. Keep your manager informed and do not promise more than you can do.',
  ],
  'career.job.high': [
    'Your efforts are more likely to be noticed. A good time to ask for responsibility, a raise or a transfer.',
    'A strong time at work. Put forward your ideas and apply for the role you want.',
  ],
  'career.business.low': [
    'Avoid new deals, large stock or loans for now. Check every contract and payment twice.',
    'Customers or partners may be slow or difficult. Protect your cash and keep promises small.',
  ],
  'career.business.mid': [
    'Business runs at a normal pace. Good for follow-ups, accounts and small improvements.',
    'A steady time. Plan the next step, but sign big agreements only after careful checks.',
  ],
  'career.business.high': [
    'A good time to launch, expand or start a partnership, after the usual checks.',
    'Deals and new customers come more easily. Follow up quickly on good leads.',
  ],
  'career.student.low': [
    'Concentration may slip. Short, regular study sessions work better than late nights.',
    'Results may come slower than you hope. Ask a teacher for help early instead of waiting.',
  ],
  'career.student.mid': [
    'A steady time for studies. Revise regularly and keep a simple timetable.',
    'Normal progress. Good for finishing assignments and clearing doubts.',
  ],
  'career.student.high': [
    'A good time for exams, interviews and applications. Your effort shows.',
    'Learning comes easily. Take on a tough subject or a new course now.',
  ],
  'career.homemaker.low': [
    'Household work may pile up and your effort may go unnoticed. Ask for help and rest when you can.',
    'Small family tensions are possible. Keep plans simple and put off big household decisions.',
  ],
  'career.homemaker.mid': [
    'A steady time at home. Good for organising, planning family events and simple routines.',
    'Things run normally. Make a little time for something you enjoy.',
  ],
  'career.homemaker.high': [
    'A good time to start a home project, a hobby or a small business from home.',
    'Your family values you more. Good for planning a function or a trip.',
  ],
  'career.retired.low': [
    'Avoid tiring travel and long arguments. Keep a gentle routine and stay in touch with friends.',
    'Family matters may need patience. Give your view calmly and let others make their own choices.',
  ],
  'career.retired.mid': [
    'A calm time. Good for routine, prayer, reading or guiding younger people.',
    'Things stay steady. Keep your days active with a walk and good company.',
  ],
  'career.retired.high': [
    'A good time for a pilgrimage, a trip or sharing your experience with others.',
    'Your advice is valued. A good time to take up a hobby or volunteer.',
  ],
  'career.seeking.low': [
    'Replies may be slow. Keep applying, improve your CV and do not lose heart.',
    'Interviews may not go your way yet. Use the time to learn a skill employers ask for.',
  ],
  'career.seeking.mid': [
    'Steady effort pays. Apply widely and ask people you know for leads.',
    'An ordinary time for job hunting. Prepare well for each interview.',
  ],
  'career.seeking.high': [
    'A good time for interviews and offers. Apply for the roles you really want.',
    'Leads come more easily, often through people you know. Follow up quickly.',
  ],

  // ---- Money, by work status
  'money.job.low': [
    'Avoid lending money or big purchases. Keep some savings aside for surprises.',
    'Expenses may run high. Track your spending and wait on anything you do not need.',
  ],
  'money.job.mid': [
    'Income stays steady. A good time to start a savings plan or pay off a small debt.',
    'Money matters are ordinary. Stick to your budget.',
  ],
  'money.job.high': [
    'A good time for money. Consider saving or investing part of any extra income.',
    'Rewards for your work are more likely. Plan extra money before you spend it.',
  ],
  'money.business.low': [
    'Payments may be delayed. Avoid selling on credit, new loans and risky investments.',
    'Cash may be tight. Cut avoidable costs and politely chase what is owed to you.',
  ],
  'money.business.mid': [
    'Cash flow is ordinary. Keep accounts up to date and avoid unplanned spending.',
    'Money matters are steady. Good for clearing small dues and comparing prices.',
  ],
  'money.business.high': [
    'Profit is more likely. Good for careful reinvestment or clearing debt.',
    'A good time for collections and new orders. Keep some reserve aside.',
  ],
  'money.student.low': [
    'Watch your pocket money. Avoid lending to friends or buying on impulse.',
    'Unexpected costs for books or fees are possible. Plan ahead and tell your family early.',
  ],
  'money.student.mid': [
    'Money matters are fine. Keep a simple note of what you spend.',
    'An ordinary time. Save a little, even if it is small.',
  ],
  'money.student.high': [
    'A scholarship, prize or extra help may come through. Use it for your studies.',
    'A good time to earn a little through a skill or part-time work.',
  ],
  'money.homemaker.low': [
    'Household costs may rise. Avoid big purchases and lending to relatives for now.',
    'Keep the budget tight and some cash aside for emergencies.',
  ],
  'money.homemaker.mid': [
    'The household budget stays steady. Good for planning monthly savings.',
    'Money matters run normally. Compare prices before larger purchases.',
  ],
  'money.homemaker.high': [
    'A good time for savings, gold or a planned household purchase.',
    'Extra money may come to the family. Put some of it aside.',
  ],
  'money.retired.low': [
    'Be careful with investments, loans to relatives and offers that sound too good. Check with someone you trust.',
    'Medical or family costs may come up. Keep savings easy to reach.',
  ],
  'money.retired.mid': [
    'Pension and savings matters stay steady. Keep your papers in order.',
    'An ordinary time. Review where your savings are kept.',
  ],
  'money.retired.high': [
    'A good time to sort out papers, a will or gifts to family.',
    'Money matters go smoothly. Good for a planned family expense.',
  ],
  'money.seeking.low': [
    'Spend carefully until income is steady. Avoid new loans or costly courses you are unsure about.',
    'Money may feel tight. Ask family for help early rather than borrowing at high interest.',
  ],
  'money.seeking.mid': [
    'Keep a simple budget. Small freelance or part-time work can help for now.',
    'An ordinary time. Spend on what helps you find work, such as training or travel to interviews.',
  ],
  'money.seeking.high': [
    'Income may start to improve. Plan your budget before the first salary arrives.',
    'Paid work may come through. Clear small debts first.',
  ],

  // ---- Be careful, for everyone
  'careful.career.low': ['Do not quit, sign or argue in anger.', 'Avoid gossip and shortcuts at work.'],
  'careful.career.mid': ['Do not take on more than you can finish.', 'Double-check important messages and documents.'],
  'careful.career.high': [
    'Do not let success make you careless with details.',
    'Share credit with others; pride can create rivals.',
  ],
  'careful.money.low': ['Avoid lending, borrowing and risky investments.', 'Wait before any big purchase.'],
  'careful.money.mid': ['Read the fine print before you pay or sign.', 'Avoid impulse buys.'],
  'careful.money.high': [
    'Do not overspend just because things look good.',
    'Avoid tips and schemes that promise quick money.',
  ],
  'careful.love.low': ['Avoid harsh words; they are hard to take back.', 'Do not bring up old fights.'],
  'careful.love.mid': ['Do not take your loved ones for granted.', 'Listen more than you speak.'],
  'careful.love.high': ['Do not make promises you cannot keep.', 'Keep private matters private.'],
  'careful.health.low': [
    'Rest well and do not ignore small symptoms; see a doctor if something lasts.',
    'Take care on the road and with sharp tools; do not rush.',
  ],
  'careful.health.mid': ['Keep regular meals and sleep.', 'Drink enough water and keep moving.'],
  'careful.health.high': ['Do not overdo exercise or late nights.', 'Feeling energetic is no reason to skip rest.'],
  'careful.mind.low': [
    'Avoid big decisions when upset; talk to someone you trust.',
    'Limit news and arguments online.',
  ],
  'careful.mind.mid': ['Do not overthink small things.', 'Take short breaks during the day.'],
  'careful.mind.high': [
    'Do not brush aside other views because you feel sure.',
    'Use this clear mind for planning, not worrying.',
  ],

  // ---- Dasha periods, by the period's planet
  'dasha.sun.married': [
    'Traditionally, a Sun period can bring pride into the marriage. Give each other an equal say at home.',
  ],
  'dasha.sun.unmarried': [
    'Career and standing may come before romance. A match through elders or family contacts is possible.',
  ],
  'dasha.sun.job': [
    'A Sun period is traditionally linked with authority and recognition. Good for leadership roles and government work.',
  ],
  'dasha.sun.business': ['Good for building a name and dealing with officials. Keep licences and taxes in order.'],
  'dasha.sun.student': ['Good for competitive exams and leadership in school or college.'],
  'dasha.sun.seeking': ['Apply for government or leadership roles; confidence in interviews helps.'],
  'dasha.sun.home': ['You may take a lead role in family matters. Guide without commanding.'],
  'dasha.sun.careful': [
    'Watch your ego and clashes with father, seniors or officials. Look after your eyes and heart.',
  ],
  'dasha.moon.married': ['Emotions run deeper. Care and small comforts at home strengthen the bond.'],
  'dasha.moon.unmarried': ['Feelings can change quickly. Take time before committing.'],
  'dasha.moon.job': ['Good for work with the public, care, food or travel. Moods can affect work, so keep a routine.'],
  'dasha.moon.business': ['Good for trade with the public: food, dairy, travel or hospitality.'],
  'dasha.moon.student': ['Memory works well when the mind is calm. Study in a peaceful place.'],
  'dasha.moon.seeking': ['Roles with people, care or travel may open up.'],
  'dasha.moon.home': ['Home and mother are in focus. Good for family time and caring for elders.'],
  'dasha.moon.careful': ['Mood swings and sleep need attention. Avoid decisions made in an emotional moment.'],
  'dasha.mars.married': ['Energy is high and tempers can flare. Put it into shared work, not arguments.'],
  'dasha.mars.unmarried': ['Attraction can be quick and strong. Check that you really suit each other before acting.'],
  'dasha.mars.job': ['Good for technical, police, defence, sports or engineering work. Act firmly, not rashly.'],
  'dasha.mars.business': ['Good for property, machinery or bold moves, but avoid aggressive risks.'],
  'dasha.mars.student': ['Good for sports, technical subjects and competitive exams.'],
  'dasha.mars.seeking': ['Push hard; technical and field jobs suit you now.'],
  'dasha.mars.home': ['Good for property and repairs. Keep the peace with brothers and sisters.'],
  'dasha.mars.careful': [
    'Avoid rash driving, fights and hasty decisions. Take care with fire, sharp tools and blood pressure.',
  ],
  'dasha.mercury.married': ['Talking openly helps the marriage. Small misunderstandings clear up with a calm talk.'],
  'dasha.mercury.unmarried': ['A friendship may grow into more. Good conversation matters more than looks.'],
  'dasha.mercury.job': ['Good for writing, accounts, IT, sales and learning new skills.'],
  'dasha.mercury.business': ['Good for trade, contracts and online work. Read the fine print.'],
  'dasha.mercury.student': ['A very good period for learning, languages, maths and commerce.'],
  'dasha.mercury.seeking': ['Learn new skills and meet people; jobs that need good communication suit you.'],
  'dasha.mercury.home': ['Good for reading, learning something new and keeping in touch with family.'],
  'dasha.mercury.careful': ['Avoid nervous overthinking, careless signatures and promising too much.'],
  'dasha.jupiter.married': [
    'Traditionally a blessed time for family life: good for children, ceremonies and mutual respect.',
  ],
  'dasha.jupiter.unmarried': ['Traditionally favourable for marriage talks, often through family or teachers.'],
  'dasha.jupiter.job': ['Growth through good guidance. Good for teaching, advising, law, finance and promotions.'],
  'dasha.jupiter.business': ['Good for honest expansion; partnerships with trusted people go well.'],
  'dasha.jupiter.student': ['Very good for higher studies, finding a guide and exam success.'],
  'dasha.jupiter.seeking': ['Respected people may open doors. Apply for stable, respected roles.'],
  'dasha.jupiter.home': ['Good for pilgrimage, spiritual life and joy through children or grandchildren.'],
  'dasha.jupiter.careful': ['Avoid overconfidence, overeating and taking on too much. Watch weight and sugar.'],
  'dasha.venus.married': ['Traditionally a good time for romance and comfort in marriage. Spend time together.'],
  'dasha.venus.unmarried': ['Traditionally favourable for love and marriage; new connections are likely.'],
  'dasha.venus.job': ['Good for arts, design, beauty, fashion, media and hospitality.'],
  'dasha.venus.business': ['Good for trade in beauty, fashion, vehicles, comforts or entertainment.'],
  'dasha.venus.student': ['Good for arts, music, design and creative subjects. Balance fun with study.'],
  'dasha.venus.seeking': ['Creative, sales or service jobs may open up.'],
  'dasha.venus.home': ['Comforts at home grow. Good for doing up the home or buying a vehicle.'],
  'dasha.venus.careful': ['Avoid overspending on comforts and too much indulgence; keep healthy habits.'],
  'dasha.saturn.married': [
    'Responsibilities may weigh on the marriage. Share duties and be patient; trust grows slowly.',
  ],
  'dasha.saturn.unmarried': ['Marriage may come later or after delays. Steady, mature relationships are favoured.'],
  'dasha.saturn.job': ['Hard work brings slow but lasting results. Stay disciplined and avoid shortcuts.'],
  'dasha.saturn.business': ['Growth is slow but solid. Keep costs low and pay workers fairly.'],
  'dasha.saturn.student': ['Results come through regular effort. Do not give up after a setback.'],
  'dasha.saturn.seeking': ['Openings may come slowly. Keep applying and be patient.'],
  'dasha.saturn.home': ['Good for discipline, service and simple living. Look after your joints and bones.'],
  'dasha.saturn.careful': ['Avoid laziness and cutting corners. A delay is not a denial; keep going.'],
  'dasha.rahu.married': ['Confusion or mixed signals are possible. Keep things honest and open at home.'],
  'dasha.rahu.unmarried': ['Sudden or unusual attractions are possible. Check the facts before committing.'],
  'dasha.rahu.job': ['Good for technology, work abroad and new kinds of work. Stay honest.'],
  'dasha.rahu.business': ['Sudden chances come, and so do risks. Avoid shortcuts and speculation.'],
  'dasha.rahu.student': ['Good for technology and studying abroad. Keep away from distractions.'],
  'dasha.rahu.seeking': ['Jobs abroad or in technology may appear. Check any offer before paying anyone.'],
  'dasha.rahu.home': ['You may feel restless. Keep a routine and be wary of people who flatter you.'],
  'dasha.rahu.careful': ['Avoid get-rich-quick schemes, addictions and believing rumours.'],
  'dasha.ketu.married': ['You may feel detached. Make an effort to share your thoughts with your partner.'],
  'dasha.ketu.unmarried': ['Interest in romance may be low. Take time to understand what you really want.'],
  'dasha.ketu.job': ['Good for research, IT, healing and quiet behind-the-scenes work.'],
  'dasha.ketu.business': ['Keep the business simple; avoid expanding more than you can watch closely.'],
  'dasha.ketu.student': ['Good for research, deep study and spiritual subjects.'],
  'dasha.ketu.seeking': ['Look at research or technical roles; patience is needed.'],
  'dasha.ketu.home': ['Good for spiritual practice, pilgrimage and a simpler life.'],
  'dasha.ketu.careful': [
    'Avoid cutting yourself off and sudden decisions to give things up. Take care of small injuries.',
  ],

  // ---- Doshas
  'manglik.married': [
    'In tradition, Manglik dosha is mainly checked before marriage. In a marriage already made, the usual advice is to keep tempers cool and decide things together.',
  ],
  'manglik.unmarried': [
    'Many families check this when matching charts. It is common, often cancelled by other factors, and no reason for fear. Look at the full match.',
  ],
  'sadesati.married': [
    'Sade Sati may bring more duties and stress at home. Share the load and be patient with each other.',
  ],
  'sadesati.unmarried': ['Relationships may move slowly. Choose maturity and steadiness over hurry.'],
  'sadesati.job': [
    'Work may feel heavy, with more effort for the same result. Stay disciplined and do not quit in frustration.',
  ],
  'sadesati.business': ['Keep expenses low and avoid big risks. Slow, honest growth works best.'],
  'sadesati.student': ['Studies need more effort; regular practice pays off.'],
  'sadesati.seeking': ['The search may take longer. Keep applying and keep building skills.'],
  'sadesati.home': ['Look after your health and routine; elders and duties may need more time.'],
  'sadesati.careful': [
    'Traditionally, Sade Sati is a time for patience and discipline, not fear. Many people do well during it.',
  ],
  'kaalsarp.careful': [
    'Kaal Sarp is a later idea, not found in the oldest texts. If you feel stuck, steady effort matters more than worry.',
  ],
};
