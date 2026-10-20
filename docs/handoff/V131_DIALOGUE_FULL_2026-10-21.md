# V131 ?? ?? ?? ?? ?? ?? ? 2026-10-21

STATUS: partial

? ??? ?? ??? ?? ??? ????. Gemini ? ?? API ??? ????.
??? ??? 179? ???? UTF-8 ??? ??? ?? ??? ????. Codex ?? ?????? 0??.
?? 11,076?? ?? ?? 2,790?? selected?status?provenance? ????.
provenance? ?? ?? ?? ???. ?? ?? ??? ?? ? ?? CLAUDE_EVIDENCE? before_rows ? ?? FULL_EVIDENCE? ????.

- ?? ?? 169?: reviewed_changed / claude_direct.
- ??? ?? ?? 10?: reviewed_revert / claude_revert. ?? 6?? ?? ???? ??.
- ??? ?? pending 7,042?: reviewed_keep / claude_direct, ?? ??.
- ?? ?? ? ?? ?? 3,855?: reviewed_ok / claude_direct.
- ?? ?? 528? ? ?? 10?? ??? ??? 518??. ??? ??? ??? 528?? ??? ???? ??? ???? ???.
- ?? ?? ?? ?? ?? 691?: ko 232 / en 259 / zh_CN 200.
- ?? ? 28?? ??? ?? ?? ???? ????.

?? Godot ???? 5? UID? 68??? ?? ?? ?? ????. ?? 11px. ?? ??? 0??.
?? Pillow ?? ????? 7? UID? ??? ?? 2?? Godot ?? ??? ??.
??? ??? ???. ?? ??? ?????? ?? ??? partial??.
??? ??? FAIL/??1??. PARTIAL ??? ??? PASS/TARGETED_PASS ??? ???? ???. ????2? ?? ?? ??? ????.

- [?? ??](V131_DIALOGUE_CLAUDE_APPLY_2026-10-21.md)
- [?? ?? CSV](V131_DIALOGUE_FULL_COMPARISON_2026-10-21.csv)
- [?? UID ? ???](V131_DIALOGUE_CLAUDE_ISSUES_2026-10-21.json)
- [?? ?? ?????? ???? ? ??](V131_DIALOGUE_CLAUDE_EVIDENCE_2026-10-21.json)

## ?? ?? ??? 691? ??

?? original?selected? CSV ???? ?????? ??? ??? ????? ???. unchanged ?? selected?status?provenance? ?? CSV? ??.

### data/localization/story_zh_cn.json|/cues/STORY_D01_COMBAT_TIME_02_001|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "入侵者是探险者米洛。好奇心很旺盛，察言观色的能力稍显不足。"
- selected: "入侵者是探险者米洛。好奇心挺足，就是不太会看脸色。"

### data/localization/story_en.json|/cues/STORY_D01_COMBAT_TIME_03_002|en

- status: reviewed_ok
- provenance: claude_direct
- original: "It is a welcome party. Your gift is a fireball. No exchanges or refunds."
- selected: "It's a welcome party! Your gift is a fireball. No exchanges or refunds."

### data/localization/story_en.json|/cues/STORY_D01_MANAGEMENT_ENTRY_001|en

- status: reviewed_ok
- provenance: claude_direct
- original: "The castle's first meeting began. Its first agenda item fell, unexpectedly, from the ceiling."
- selected: "The castle's first meeting began. Its first agenda item dripped straight off the ceiling."

### data/localization/story_en.json|/cues/STORY_D01_MANAGEMENT_ENTRY_002|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Ahem. Let our first meeting begin. I shall hear your plans to make the kingdom tremble!"
- selected: "Ahem! First meeting. Let's hear your plans to make the kingdom tremble!"

### data/localization/story_en.json|/cues/STORY_D01_MANAGEMENT_ENTRY_004|en

- status: reviewed_ok
- provenance: claude_direct
- original: "That's atmosphere. The entire cave is so terrified it's breaking into a cold sweat."
- selected: "That's atmosphere! The cave is so terrified of me it's breaking into a cold sweat."

### data/localization/story_en.json|/cues/STORY_D01_MANAGEMENT_ENTRY_005|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Maintaining that atmosphere requires two buckets. Our budget allows for one."
- selected: "Catching that cold sweat takes two buckets. Our budget covers one."

### data/localization/story_en.json|/cues/STORY_D01_MANAGEMENT_ENTRY_008|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Fine. I'll protect the throne, protect my minions, and try to keep a grip on my authority."
- selected: "Fine! I'll guard the throne, guard my minions, and hold on tight to my authority."

### data/story/v122_main/day_01.json|/scenes/0/cues/1/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "크흠. 첫 회의를 시작한다. 왕국을 두려움에 떨게 할 계획부터 듣겠다!"
- selected: "크흠! 첫 회의다. 왕국을 벌벌 떨게 할 계획부터 보고하라!"

### data/story/v122_main/day_01.json|/scenes/0/cues/2/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "왕국보다 먼저 천장에서 물방울이 떨고 있습니다."
- selected: "왕국보다 천장 물방울이 먼저 떨고 있습니다."

### data/story/v122_main/day_01.json|/scenes/0/cues/3/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "저건 공포 연출이다. 동굴 전체가 긴장해서 식은땀을 흘리는 거지."
- selected: "저건 공포 연출이다! 동굴도 내 위엄에 식은땀을 흘리는 거지."

### data/story/v122_main/day_01.json|/scenes/0/cues/4/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "공포 연출 유지비로 양동이 두 개가 필요합니다. 현재 예산으로는 한 개만 가능합니다."
- selected: "그 식은땀 받칠 양동이가 두 개 필요한데, 예산은 한 개뿐입니다."

### data/story/v122_main/day_01.json|/scenes/0/cues/6/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "왕좌가 젖으면 곰팡이가 생기고, 곰팡이가 생기면 권위도 미끄러집니다."
- selected: "왕좌가 젖으면 곰팡이가 피고, 그 위에서 권위도 쭉 미끄러집니다."

### data/story/v122_main/day_01.json|/scenes/0/cues/7/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "좋아. 왕좌도 지키고, 부하도 지키고, 내 권위는 일단 안 미끄러지게 붙잡겠다."
- selected: "좋아! 왕좌도 지키고 부하도 지키고, 내 권위는 안 미끄러지게 꽉 붙잡겠다!"

### data/localization/story_zh_cn.json|/cues/STORY_D01_MANAGEMENT_ENTRY_001|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "魔王城的第一次会议开始了。第一个议题，竟然从天花板上掉了下来。"
- selected: "魔王城的第一次会议开始了。第一个议题，直接从天花板上滴了下来。"

### data/localization/story_zh_cn.json|/cues/STORY_D01_MANAGEMENT_ENTRY_004|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "那是恐怖气氛。整个洞穴都紧张得冒冷汗了。"
- selected: "那是恐怖气氛！连洞穴都怕得直冒冷汗。"

### data/localization/story_zh_cn.json|/cues/STORY_D01_MANAGEMENT_ENTRY_005|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "维持这份恐怖气氛需要两个水桶。目前预算只够买一个。"
- selected: "接这冷汗得要两个水桶，但预算只够买一个。"

### data/localization/story_zh_cn.json|/cues/STORY_D01_MANAGEMENT_ENTRY_006|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "我都当上魔王了，怎么第一次会议还是讨论漏水？"
- selected: "我都当上魔王了，怎么第一次开会是讨论漏水？"

### data/localization/story_zh_cn.json|/cues/STORY_D01_MANAGEMENT_ENTRY_008|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "好。王座要守，手下要护，至于我的威严，先抓稳了别让它滑走。"
- selected: "行！王座要守，手下要护，至于我的威严，我先双手抓稳了！"

### data/localization/story_en.json|/cues/STORY_D01_PRECOMBAT_001|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Pudding belongs at the front. That's the best place to block the path with that body."
- selected: "Pudding belongs up front. With a body like that, it's the best spot to block the way."

### data/localization/story_en.json|/cues/STORY_D01_PRECOMBAT_007|en

- status: reviewed_ok
- provenance: claude_direct
- original: "The directive for everyone is Hold the Line. Today, learn to stay where you're posted."
- selected: "Everyone's order is Hold the Line. For today, just learn to stay where you're posted."

### data/story/v122_main/day_01.json|/scenes/3/cues/0/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "푸딩은 앞이 제자리입니다. 몸으로 길을 막는 데는 그곳이 가장 잘 맞습니다."
- selected: "푸딩은 앞줄이 제자리입니다. 몸으로 길을 막기엔 거기가 딱입니다."

### data/story/v122_main/day_01.json|/scenes/3/cues/6/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "그리고 모두에게 내릴 지침은 ‘사수’입니다. 오늘은 제자리를 지키는 것부터 배우십시오."
- selected: "그리고 전원 지침은 ‘사수’입니다. 오늘은 제자리 지키는 것부터 배우십시오."

### data/localization/story_zh_cn.json|/cues/STORY_D01_PRECOMBAT_006|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "戈布的位置由我决定。是站布丁旁边挡路，还是站皮恩旁边增加火力。"
- selected: "戈布站哪由我来定。是站布丁旁边挡路，还是站皮恩旁边添火力。"

### data/localization/story_en.json|/cues/STORY_D01_RESULT_WIN_001|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Victory! A win on my very first day. I really was born to be a demon lord!"
- selected: "Victory! A win on day one. I really was born to be a demon lord!"

### data/localization/story_en.json|/cues/STORY_D01_RESULT_WIN_003|en

- status: reviewed_ok
- provenance: claude_direct
- original: "A commander's voice is a weapon. My throat is now a battle casualty."
- selected: "A commander's voice is a weapon! My throat is a battle casualty."

### data/localization/story_en.json|/cues/STORY_D01_RESULT_WIN_004|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Accounts settled. Notoriety and gold are up a little. The cough-drop budget is down a little."
- selected: "Accounts settled. Notoriety and gold are up a bit. The cough-drop budget is down a bit."

### data/localization/story_en.json|/cues/STORY_D01_RESULT_WIN_006|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Yes. Small and damp it may be, but if we defended it, it's our castle."
- selected: "Yes. It's small and damp, but we defended it, so it's our castle."

### data/localization/story_en.json|/cues/STORY_D01_RESULT_WIN_007|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Someone coming tomorrow too? Can Gob hit even more right now than today?"
- selected: "Someone coming tomorrow too? Can Gob hit even more than today?"

### data/localization/story_en.json|/cues/STORY_D01_RESULT_WIN_008|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Word of our vault has leaked. Tomorrow's guest will care more about the gold than the front door."
- selected: "Word of our vault leaked. Tomorrow's guest will care more about the gold than the front door."

### data/story/v122_main/day_01.json|/scenes/8/cues/0/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "이겼다! 첫날부터 승리라니, 역시 나는 타고난 마왕이군!"
- selected: "이겼다! 첫날부터 이기다니, 역시 난 타고난 마왕이군!"

### data/story/v122_main/day_01.json|/scenes/8/cues/2/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "지휘관의 목소리도 전력이다. 내 목은 지금 아주 전투적으로 쉬었다."
- selected: "지휘관 목소리도 전력이다! 내 목은 지금 아주 전투적으로 쉬었다."

### data/story/v122_main/day_01.json|/scenes/8/cues/3/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "정산 끝났습니다. 악명과 금화가 조금 늘었고, 목캔디 비용이 조금 줄었습니다."
- selected: "정산 끝났습니다. 악명과 금화가 좀 늘었고, 목캔디 예산이 좀 줄었습니다."

### data/story/v122_main/day_01.json|/scenes/8/cues/5/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "그래. 작고 축축해도 우리가 지킨 곳이면 우리 성이다."
- selected: "그래. 작고 축축해도 우리가 지켰으니 우리 성이다."

### data/story/v122_main/day_01.json|/scenes/8/cues/6/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "그럼 내일도 누가 와? 곱, 오늘보다 더 지금 때릴 수 있어?"
- selected: "내일도 누가 와? 곱, 오늘보다 더 많이 때릴 수 있어?"

### data/story/v122_main/day_01.json|/scenes/8/cues/7/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "금고가 있다는 소식이 새어 나갔습니다. 내일 손님은 문보다 금화에 관심이 많을 겁니다."
- selected: "금고가 있다는 소문이 났습니다. 내일 손님은 문보다 금화를 노릴 겁니다."

### data/localization/story_zh_cn.json|/cues/STORY_D01_RESULT_WIN_002|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "准确地说，是三位手下在作战，您在王座旁大声加油。"
- selected: "准确地说，是三个手下在打，您在王座旁大声加油。"

### data/localization/story_zh_cn.json|/cues/STORY_D01_RESULT_WIN_003|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "指挥官的声音也是战力。我的嗓子现在已经英勇地沙哑了。"
- selected: "指挥官的嗓门也是战力！我的嗓子现在都英勇沙哑了。"

### data/localization/story_zh_cn.json|/cues/STORY_D01_RESULT_WIN_004|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "结算完毕。恶名和金币略有增加，润喉糖预算略有减少。"
- selected: "结算完毕。恶名和金币涨了一点，润喉糖预算少了一点。"

### data/localization/story_zh_cn.json|/cues/STORY_D01_RESULT_WIN_005|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "我们守住家了！现在这里真的是我们的家了，对吧？"
- selected: "守住家啦！现在这里真是我们的家了，对吧？"

### data/localization/story_zh_cn.json|/cues/STORY_D01_RESULT_WIN_006|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "没错。就算又小又潮，只要是我们守住的地方，就是我们的城。"
- selected: "没错。就算又小又潮，只要是我们守住的，就是我们的城。"

### data/localization/story_zh_cn.json|/cues/STORY_D01_RESULT_WIN_007|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "那明天还会有人来？戈布现在能比今天揍得更多吗？"
- selected: "明天还有人来吗？戈布能比今天揍得更多吗？"

### data/localization/story_zh_cn.json|/cues/STORY_D01_RESULT_WIN_008|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "我们有金库的消息传出去了。明天的客人，对金币的兴趣会比大门更大。"
- selected: "有金库的消息传出去了。明天的客人对金币比对大门更感兴趣。"

### data/localization/story_en.json|/cues/STORY_D02_COMBAT_TIME_01_002|en

- status: reviewed_ok
- provenance: claude_direct
- original: "The throne is valuable too! That wasn't an invitation!"
- selected: "The throne is valuable too! Wait—don't take that!"

### data/localization/story_zh_cn.json|/cues/STORY_D02_COMBAT_TIME_01_002|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "王座也很值钱！不是让你搬走的意思！"
- selected: "王座也很值钱！等等，不是叫你搬走！"

### data/localization/story_en.json|/cues/STORY_D02_COMBAT_TIME_02_001|en

- status: reviewed_ok
- provenance: claude_direct
- original: "My lord, please stop explaining our asset inventory to the enemy."
- selected: "My lord, please stop reading our asset list to the enemy."

### data/localization/story_en.json|/cues/STORY_D02_COMBAT_TIME_02_002|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Thanks for the tip. I'll include the throne in my next estimate."
- selected: "Great list! I'll add the throne to my next estimate."

### data/story/v122_main/day_02.json|/scenes/3/cues/0/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "마왕님, 적에게 자산 목록을 설명하지 마십시오."
- selected: "마왕님, 적에게 재산 목록을 읊지 마십시오."

### data/story/v122_main/day_02.json|/scenes/3/cues/1/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "좋은 정보 고마워. 다음 견적서에 왕좌도 넣어둘게."
- selected: "목록 잘 들었어. 다음 견적엔 왕좌도 넣어 둘게."

### data/localization/story_zh_cn.json|/cues/STORY_D02_COMBAT_TIME_02_001|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "魔王大人，请不要向敌人介绍我们的资产清单。"
- selected: "魔王大人，请别对着敌人念家产清单。"

### data/localization/story_zh_cn.json|/cues/STORY_D02_COMBAT_TIME_02_002|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "多谢情报。下次报价单上，我会把王座也加进去。"
- selected: "清单挺全嘛。下次报价单我也把王座算上。"

### data/localization/story_en.json|/cues/STORY_D02_MANAGEMENT_ENTRY_001|en

- status: reviewed_ok
- provenance: claude_direct
- original: "The Treasury is open. Its main selling point is that the nameplate looks more expensive than the contents."
- selected: "The Treasury is open. Its best feature is a nameplate that looks pricier than what's inside."

### data/localization/story_en.json|/cues/STORY_D02_MANAGEMENT_ENTRY_002|en

- status: reviewed_ok
- provenance: claude_direct
- original: "A Treasury! At last, a room worthy of a demon lord's castle."
- selected: "A Treasury! Finally, a room fit for a demon lord's castle."

### data/localization/story_en.json|/cues/STORY_D02_MANAGEMENT_ENTRY_003|en

- status: reviewed_ok
- provenance: claude_direct
- original: "The current treasure consists of a few gold coins, a bundle of receipts, and your overdue maintenance bill."
- selected: "Our treasure so far is a few gold coins, a stack of receipts, and your overdue maintenance bill."

### data/localization/story_en.json|/cues/STORY_D02_MANAGEMENT_ENTRY_004|en

- status: reviewed_ok
- provenance: claude_direct
- original: "That last one isn't treasure. It's a classified document no one must ever find."
- selected: "That last one isn't treasure! It's a secret document no one must ever find."

### data/localization/story_en.json|/cues/STORY_D02_MANAGEMENT_ENTRY_005|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Which is why I placed it at the back of the safe. Someone absolutely must find it eventually."
- selected: "Which is why I put it deep in the safe. Someone has to find it before the due date."

### data/localization/story_en.json|/cues/STORY_D02_MANAGEMENT_ENTRY_006|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Hi, rookie demon lord. Congrats on opening! I came to handle your first burglary."
- selected: "Hi, rookie demon lord! Happy opening. Your first burglary is on me."

### data/localization/story_en.json|/cues/STORY_D02_MANAGEMENT_ENTRY_007|en

- status: reviewed_ok
- provenance: claude_direct
- original: "I'll accept the congratulations. You may even cut the ribbon. Just don't cut into the safe."
- selected: "I'll take the congrats. You can even cut the ribbon. Just don't crack the safe."

### data/localization/story_en.json|/cues/STORY_D02_MANAGEMENT_ENTRY_008|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Six out of ten for the welcome speech. One bonus point for that cute panicked face."
- selected: "Six out of ten for the welcome speech. Plus one for that cute panicked face."

### data/story/v122_main/day_02.json|/scenes/0/cues/0/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "보물 보관실 개방이 끝났습니다. 내용물보다 명패가 더 비싸 보이는 게 장점입니다."
- selected: "보물 보관실을 열었습니다. 알맹이보다 명패가 더 비싸 보이는 게 장점입니다."

### data/story/v122_main/day_02.json|/scenes/0/cues/3/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "마지막 것은 보물이 아니다. 아무도 발견해선 안 되는 기밀문서다."
- selected: "마지막 건 보물이 아니다! 누구도 봐선 안 될 기밀문서다."

### data/story/v122_main/day_02.json|/scenes/0/cues/4/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "그래서 금고 가장 안쪽에 넣었습니다. 언젠가는 반드시 발견돼야 합니다."
- selected: "그래서 금고 맨 안쪽에 모셨습니다. 납부일 전엔 꼭 발견돼야 하거든요."

### data/story/v122_main/day_02.json|/scenes/0/cues/5/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "안녕, 신입 마왕. 개업 축하해. 첫 도난은 내가 맡으려고 왔어."
- selected: "안녕, 신입 마왕! 개업 축하 겸 첫 도난은 내가 맡으러 왔어."

### data/story/v122_main/day_02.json|/scenes/0/cues/6/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "축하는 받겠다. 리본도 잘라라. 대신 금고는 자르지 마라."
- selected: "축하만 받겠다. 리본은 잘라도 금고는 자르지 마라."

### data/localization/story_zh_cn.json|/cues/STORY_D02_MANAGEMENT_ENTRY_001|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "宝库已开放。优点是门牌看起来比里面的东西更贵。"
- selected: "宝库开了。优点是门牌看着比里面的东西还贵。"

### data/localization/story_zh_cn.json|/cues/STORY_D02_MANAGEMENT_ENTRY_002|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "宝库啊。终于有一间像样的魔王城房间了。"
- selected: "宝库啊！总算有间像样的魔王城房间了。"

### data/localization/story_zh_cn.json|/cues/STORY_D02_MANAGEMENT_ENTRY_003|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "目前的宝物是几枚金币、一摞收据，以及您的物业费欠缴通知。"
- selected: "目前的宝物只有几枚金币、一摞收据，和您的物业费催缴单。"

### data/localization/story_zh_cn.json|/cues/STORY_D02_MANAGEMENT_ENTRY_005|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "所以我把它放在了保险柜最深处。总有一天，它必须被发现。"
- selected: "所以我供在了保险柜最深处。截止日前总得有人发现它。"

### data/localization/story_zh_cn.json|/cues/STORY_D02_MANAGEMENT_ENTRY_006|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "嗨，新任魔王。恭喜开业。我来承包你这里的第一次失窃。"
- selected: "嗨，新任魔王，恭喜开业！头一单失窃业务归我了。"

### data/localization/story_zh_cn.json|/cues/STORY_D02_MANAGEMENT_ENTRY_007|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "祝贺我收下了。剪彩也交给你，不过别把保险柜给剪了。"
- selected: "祝贺我收下了。彩带归你剪，保险柜可别撬。"

### data/localization/story_zh_cn.json|/cues/STORY_D02_MANAGEMENT_ENTRY_008|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "开场白给六分，满分十分。你慌张的表情挺可爱，再加一分。"
- selected: "欢迎词十分给六分。看你慌得挺可爱，再加一分。"

### data/localization/story_en.json|/cues/STORY_D03_MANAGEMENT_ENTRY_003|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Three lines prepared. I've also allowed for two and a half to be interrupted by combat."
- selected: "Three lines prepared. I also factored in two and a half getting cut off mid-battle."

### data/localization/story_en.json|/cues/STORY_D03_MANAGEMENT_ENTRY_004|en

- status: reviewed_ok
- provenance: claude_direct
- original: "The Recovery Nest is open too. We chose 'nest' because 'medical bill' sounded terrifying."
- selected: "The Recovery Nest is open too. We went with 'nest' since 'medical bill' sounded scarier."

### data/story/v122_main/day_03.json|/scenes/0/cues/3/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "회복 둥지도 열었습니다. 치료비라는 단어가 무서워서 둥지라고 부르기로 했습니다."
- selected: "회복 둥지도 열었습니다. 치료비라는 말이 더 무서워서 둥지라 부르기로 했습니다."

### data/localization/story_zh_cn.json|/cues/STORY_D03_MANAGEMENT_ENTRY_002|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "终于来勇者了吗。巴蒂，我的登场台词准备好了吗？"
- selected: "终于来勇者了！巴蒂，我的登场台词准备好了吗？"

### data/localization/story_zh_cn.json|/cues/STORY_D03_MANAGEMENT_ENTRY_003|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "准备了三句。也已考虑到战斗中可能有两句半被打断。"
- selected: "准备了三句。也算好了打起来会被打断两句半。"

### data/localization/story_zh_cn.json|/cues/STORY_D03_MANAGEMENT_ENTRY_004|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "恢复巢穴也开放了。“医疗费”太可怕，所以决定叫它巢穴。"
- selected: "恢复巢穴也开放了。“医疗费”听着太吓人，就叫巢穴了。"

### data/localization/story_zh_cn.json|/cues/STORY_D03_MANAGEMENT_ENTRY_006|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "勇者很厉害吗？布丁融化了，还能重新凝固吗？"
- selected: "勇者很厉害吗？布丁化了还能重新凝固吗？"

### data/localization/story_zh_cn.json|/cues/STORY_D03_MANAGEMENT_ENTRY_007|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "遇到危险就退。今天先保住每一个人，再考虑赢。"
- selected: "有危险就退。今天先全员平安回来，再考虑赢。"

### data/localization/story_zh_cn.json|/cues/STORY_D03_MANAGEMENT_ENTRY_008|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "知道了。戈布不死，还要多揍人。两件事戈布都擅长！"
- selected: "知道了！戈布不死，还要多揍人，两样戈布都拿手！"

### data/story/v122_main/day_03.json|/scenes/6/cues/1/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "그건 내 권위와 허리 지지대를 동시에 담당하던 왕좌다!"
- selected: "그건 내 권위와 허리까지 함께 받쳐 주던 왕좌다!"

### data/localization/story_zh_cn.json|/cues/STORY_D03_RESULT_LOSS_002|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "那可是同时支撑着我的威严和腰椎的王座！"
- selected: "那可是同时支撑着我的威严和老腰的王座！"

### data/localization/story_en.json|/cues/STORY_D03_RESULT_WIN_006|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Day three: apprentice hero repelled. We now have one piece of evidence for calling this cave a castle."
- selected: "Day three: apprentice hero repelled. We finally have one excuse to call this cave a castle."

### data/localization/story_zh_cn.json|/cues/STORY_D03_RESULT_WIN_001|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "我输了。下次我会在手册里给你们的魔王城另开一个条目。"
- selected: "我输了。下次我会在手册里给你们的魔王城单开一条。"

### data/localization/story_zh_cn.json|/cues/STORY_D03_RESULT_WIN_006|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "第三天，击退见习勇者。现在我们总算有一个理由，硬说这个洞穴是一座城了。"
- selected: "第三天，击退见习勇者。我们总算有一条理由，硬说这山洞是座城了。"

### data/localization/story_zh_cn.json|/cues/STORY_D03_RESULT_WIN_007|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "恶名大幅上升，足以让勇者公会和税务局同时关注我们。"
- selected: "恶名涨了不少，够勇者公会和税务局同时盯上我们了。"

### data/localization/story_zh_cn.json|/cues/STORY_D03_RESULT_WIN_008|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "只靠防守，消息传得太慢。从明天起，该我们主动走出去了。"
- selected: "光靠防守，名声传得太慢。从明天起，该我们主动出门了。"

### data/localization/story_en.json|/cues/STORY_D04_MANAGEMENT_ENTRY_001|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Word of Leon's defeat is spreading. But notoriety will grow slowly if we simply wait here."
- selected: "Word of Leon's defeat is spreading. Still, our notoriety won't grow fast if we just wait."

### data/story/v122_main/day_04.json|/scenes/0/cues/0/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "레온을 물리친 소문이 퍼지고 있습니다. 이제 기다리기만 해서는 악명이 천천히 오릅니다."
- selected: "레온을 물리친 소문이 퍼지고 있습니다. 다만 가만히 기다려선 악명이 더디게 오릅니다."

### data/story/v122_main/day_04.json|/scenes/0/cues/1/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "그럼 우리가 찾아가는 건가? 드디어 침공이라는 단어를 쓸 때군."
- selected: "그럼 우리가 쳐들어가는 건가? 드디어 침공이란 말을 써 보는군!"

### data/story/v122_main/day_04.json|/scenes/0/cues/6/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "마지막 것은 정식 기술인가?"
- selected: "마지막 건 정식 기술이냐?"

### data/story/v122_main/day_04.json|/scenes/0/cues/7/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "제가 보고서에 적었으니 오늘부터 정식입니다!"
- selected: "제 보고서에 적었으니 오늘부터 정식입니다!"

### data/localization/story_zh_cn.json|/cues/STORY_D04_MANAGEMENT_ENTRY_001|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "击败里昂的消息正在传播。不过光在这里等着，恶名增长会很缓慢。"
- selected: "击败里昂的消息传开了。但光在这儿干等，恶名涨得可就慢了。"

### data/localization/story_zh_cn.json|/cues/STORY_D04_MANAGEMENT_ENTRY_003|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "第一个目标是村子外围的路牌。"
- selected: "第一个目标是村外的路牌。"

### data/localization/story_zh_cn.json|/cues/STORY_D04_MANAGEMENT_ENTRY_004|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "再说一遍。我好像把“王国边境要塞”听错了。"
- selected: "你再说一遍。我刚把“边境要塞”听岔了吧。"

### data/localization/story_zh_cn.json|/cues/STORY_D04_MANAGEMENT_ENTRY_005|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "确实是路牌。要塞所需的预算，会比目前预算多三个零。"
- selected: "就是路牌。打要塞的话，预算后面得再加三个零。"

### data/localization/story_zh_cn.json|/cues/STORY_D04_MANAGEMENT_ENTRY_006|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "狗头人侦察队长罗罗报到！找路、让人迷路、夸大传闻，都是我的业务！"
- selected: "狗头人侦察队长罗罗报到！探路、带偏路、吹大传闻，全归我管！"

### data/localization/story_zh_cn.json|/cues/STORY_D04_MANAGEMENT_ENTRY_007|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "最后一项也是正式技能？"
- selected: "最后那项算正式技能？"

### data/localization/story_zh_cn.json|/cues/STORY_D04_MANAGEMENT_ENTRY_008|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "既然已经写进我的报告，今天起就是正式技能！"
- selected: "我写进报告里了，从今天起就算正式技能！"

### data/localization/story_en.json|/cues/STORY_D05_COMBAT_TIME_01_001|en

- status: reviewed_ok
- provenance: claude_direct
- original: "This room again! Even the squishy wall is exactly where it was!"
- selected: "This room again! Even that squishy wall is in the same spot!"

### data/story/v122_main/day_05.json|/scenes/3/cues/0/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "기억은 하는데 반가운 상황은 아닌 것 같아요!"
- selected: "기억은 나는데 반가워할 분위기는 아닌데요!"

### data/localization/story_en.json|/cues/STORY_D05_COMBAT_TIME_04_002|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Now do you understand? Every path in this castle has a story!"
- selected: "See? Every path in this castle has a story, and a recipe!"

### data/story/v122_main/day_05.json|/scenes/5/cues/1/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "이제 알겠나. 이 성에서는 길 하나에도 이야기가 있다!"
- selected: "이제 알겠나? 이 성에선 길 하나에도 레시피가 있다!"

### data/localization/story_zh_cn.json|/cues/STORY_D05_COMBAT_TIME_04_002|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "这下明白了吗？这座城里，每条路都有故事！"
- selected: "这下懂了吧？本城每条路有故事，也有火候！"

### data/localization/story_en.json|/cues/STORY_D05_MANAGEMENT_ENTRY_001|en

- status: reviewed_ok
- provenance: claude_direct
- original: "The signpost is working. Lost explorers are arriving later and farther apart than usual."
- selected: "The signpost works. Lost explorers are arriving much later and farther apart."

### data/localization/story_en.json|/cues/STORY_D05_MANAGEMENT_ENTRY_002|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Behold! Advanced tactics: turning the road itself into a weapon."
- selected: "See that? High-level tactics: turning the road into a weapon!"

### data/localization/story_en.json|/cues/STORY_D05_MANAGEMENT_ENTRY_003|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Actually, our corridor map is slightly wrong too. Our scouts got lost twice yesterday."
- selected: "Though our hall map is a bit off too. Even our scouts got lost twice yesterday."

### data/localization/story_en.json|/cues/STORY_D05_MANAGEMENT_ENTRY_004|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Don't tell the enemy. You'll ruin the mystique of advanced tactics."
- selected: "Keep that from the enemy! It ruins the mystique of high tactics."

### data/localization/story_en.json|/cues/STORY_D05_MANAGEMENT_ENTRY_005|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Today, you may also choose an expedition to stamp our castle's seal on supply crates."
- selected: "Today, you can also pick an expedition to stamp our castle seal on supply crates."

### data/localization/story_en.json|/cues/STORY_D05_MANAGEMENT_ENTRY_006|en

- status: reviewed_ok
- provenance: claude_direct
- original: "At last, we're interfering with the kingdom's supply network?"
- selected: "Oho, are we finally striking the kingdom's supply network?"

### data/localization/story_en.json|/cues/STORY_D05_MANAGEMENT_ENTRY_007|en

- status: reviewed_ok
- provenance: claude_direct
- original: "We won't steal the crates. Ink costs less than the expected proceeds from looting."
- selected: "We're not taking the crates. Stamp ink costs less than the expected loot pays."

### data/localization/story_en.json|/cues/STORY_D05_MANAGEMENT_ENTRY_008|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Our invasion keeps operating on a stationery-shop scale. Is that really okay?"
- selected: "Our grand invasion keeps running on stationery-shop budgets. Are we sure?"

### data/story/v122_main/day_05.json|/scenes/0/cues/2/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "사실 복도 지도도 조금 틀려서 우리 정찰대도 어제 두 번 길을 잃었습니다."
- selected: "다만 복도 지도도 좀 틀려서 어제 우리 정찰대도 두 번이나 헤맸습니다."

### data/story/v122_main/day_05.json|/scenes/0/cues/3/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "그건 적에게 말하지 마라. 고등 전술의 신비가 사라진다."
- selected: "적에겐 절대 말 마라! 고등 전술의 신비가 다 깨진다."

### data/story/v122_main/day_05.json|/scenes/0/cues/4/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "오늘 보급 상자에 마왕성 도장을 찍는 원정도 선택할 수 있습니다."
- selected: "오늘은 보급 상자에 마왕성 도장만 찍고 오는 원정도 있습니다."

### data/story/v122_main/day_05.json|/scenes/0/cues/6/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "상자를 훔치지는 않습니다. 잉크값이 약탈 예상 수익보다 싸기 때문입니다."
- selected: "상자는 안 훔칩니다. 약탈 예상 수익보다 도장 잉크값이 더 싸거든요."

### data/story/v122_main/day_05.json|/scenes/0/cues/7/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "우리 침공이 자꾸 문구점 규모로 진행되는데 괜찮은 거 맞아?"
- selected: "우리 침공이 자꾸 문구점 예산으로 돌아가는데 괜찮은 거지?"

### data/localization/story_zh_cn.json|/cues/STORY_D05_MANAGEMENT_ENTRY_001|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "路牌开始起作用了。迷路的探险者比平时来得更晚，间隔也更长。"
- selected: "路牌见效了。迷路的探险者比平时来得更晚，也更零散了。"

### data/localization/story_zh_cn.json|/cues/STORY_D05_MANAGEMENT_ENTRY_002|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "看见了吗。这就是把道路本身当作武器的高等战术。"
- selected: "看见没！这就是把道路本身变成武器的高等战术。"

### data/localization/story_zh_cn.json|/cues/STORY_D05_MANAGEMENT_ENTRY_003|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "其实走廊地图也有点错，我们侦察队昨天也迷了两次路。"
- selected: "其实走廊地图也有点偏，昨天连侦察队都迷路了两次。"

### data/localization/story_zh_cn.json|/cues/STORY_D05_MANAGEMENT_ENTRY_004|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "这个别告诉敌人。高等战术的神秘感就没了。"
- selected: "这事别让敌人知道！高等战术都不神秘了。"

### data/localization/story_zh_cn.json|/cues/STORY_D05_MANAGEMENT_ENTRY_005|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "今天也可以选择远征，给补给箱盖上魔王城的印章。"
- selected: "今天还能选个远征，去给补给箱盖上魔王城的印章。"

### data/localization/story_zh_cn.json|/cues/STORY_D05_MANAGEMENT_ENTRY_007|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "不偷箱子。因为墨水费用比预计的劫掠收益还便宜。"
- selected: "箱子不偷。主要是印泥钱比预计抢来的收益还便宜。"

### data/localization/story_zh_cn.json|/cues/STORY_D05_MANAGEMENT_ENTRY_008|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "我们的侵攻怎么一直停留在文具店规模，真没问题吗？"
- selected: "咱们的侵略怎么老是文具店规模，这真的没问题吗？"

### data/localization/ui_en.json|/messages/바티: 오늘은 길 잃은 탐험가 비중이 높습니다. 배치를 정비하고 다음 원정도 준비하십시오.|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Bati: Many of today's intruders are lost explorers. Refine your placements and prepare the next expedition."
- selected: "Bati: Today's intruders are mostly lost explorers. Adjust your placements and prepare the next expedition."

### data/campaign_days.json|/day_5/management_lines/0|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "바티: 오늘은 길 잃은 탐험가 비중이 높습니다. 배치를 정비하고 다음 원정도 준비하십시오."
- selected: "바티: 오늘은 길 잃은 탐험가가 많습니다. 배치를 손보고 다음 원정도 준비하십시오."

### data/localization/story_en.json|/cues/STORY_D06_COMBAT_02_003|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Your movements are better than before. You really are learning."
- selected: "Your footwork's better than before. You really are learning."

### data/story/v122_main/day_06.json|/scenes/3/cues/1/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "진행 상황을 실시간으로 보고하지 말고 발부터 움직여."
- selected: "입으로 생중계하지 말고 발부터 움직여."

### data/story/v122_main/day_06.json|/scenes/3/cues/3/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "네가 자꾸 시험하러 오니까 말이지. 다음엔 만점 받을 준비를 해라."
- selected: "네가 자꾸 시험하러 오니까 말이지. 다음엔 만점 줄 준비나 해라."

### data/localization/story_zh_cn.json|/cues/STORY_D06_COMBAT_02_002|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "别实时播报进度了，先动腿。"
- selected: "少现场解说了，先动腿。"

### data/localization/story_en.json|/cues/STORY_D06_MANAGEMENT_005|en

- status: reviewed_ok
- provenance: claude_direct
- original: "My lord, you did not need to disclose the hiding place."
- selected: "My lord, you didn't have to tell her the hiding spot."

### data/story/v122_main/day_06.json|/scenes/0/cues/4/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "마왕님, 숨긴 위치까지 설명하실 필요는 없었습니다."
- selected: "마왕님, 숨긴 곳까지 알려 주실 필요는 없었습니다."

### data/localization/story_en.json|/cues/STORY_D06_RESULT_WIN_001|en

- status: reviewed_ok
- provenance: claude_direct
- original: "I'll grade your movements more than your doors. And what you actually managed to protect."
- selected: "I'll grade your footwork over your doors. And what you actually managed to protect."

### data/story/v122_main/day_07.json|/scenes/3/cues/3/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "방어선 안정. 선택한 시설이 제대로 기능하고 있습니다."
- selected: "방어선은 안정적입니다. 강화한 시설도 제 몫을 하네요."

### data/localization/story_en.json|/cues/STORY_D07_PRECOMBAT_001|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Choosing just one is harder than I thought. Can't we fix them all?"
- selected: "Picking just one is harder than I thought. Can't we fix them all?"

### data/localization/story_en.json|/cues/STORY_D07_PRECOMBAT_004|en

- status: reviewed_ok
- provenance: claude_direct
- original: "That has more to do with your sense of direction than room size."
- selected: "Hitting the wall is about your sense of direction, not the room."

### data/localization/story_en.json|/cues/STORY_D07_PRECOMBAT_006|en

- status: reviewed_ok
- provenance: claude_direct
- original: "There is no single right answer. Choose a facility that suits today's formation and your future plans."
- selected: "There's no single right answer. Pick a facility that fits today's setup and your plans ahead."

### data/story/v122_main/day_07.json|/scenes/1/cues/1/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "가능은 합니다. 미래의 마왕님께서 현재의 마왕님에게 돈을 보내 주시면 됩니다."
- selected: "되긴 합니다. 미래의 마왕님께서 지금의 마왕님께 돈을 보내 주시면요."

### data/story/v122_main/day_07.json|/scenes/1/cues/5/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "정답은 없습니다. 오늘 배치와 앞으로의 운영에 맞는 시설을 고르십시오."
- selected: "정답은 없습니다. 오늘 배치와 앞으로의 운영에 맞는 걸 고르십시오."

### data/story/v122_main/day_07.json|/scenes/1/cues/6/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "좋아. 완벽한 성은 나중에 만들고, 오늘 필요한 성부터 만든다."
- selected: "좋아. 완벽한 성은 나중에 짓고, 오늘 필요한 성부터 짓는다."

### data/story/v122_main/day_07.json|/scenes/1/cues/7/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "처음으로 예산 안에서 나온 마왕다운 말씀입니다. 기록해 두겠습니다."
- selected: "처음으로 예산 안에서 나온 마왕다운 말씀입니다. 적어 두겠습니다."

### data/localization/story_zh_cn.json|/cues/STORY_D07_PRECOMBAT_002|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "可以。只要未来的魔王大人给现在的魔王大人汇款。"
- selected: "可以。只要未来的魔王大人给现在的魔王大人打钱。"

### data/localization/story_zh_cn.json|/cues/STORY_D07_PRECOMBAT_004|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "你会不会揍到墙，更取决于方向感，不是房间大小。"
- selected: "你揍不揍到墙，看的是方向感，又不是房间大小。"

### data/localization/story_zh_cn.json|/cues/STORY_D07_PRECOMBAT_006|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "没有唯一正确答案。请选择适合今天的部署和未来经营的设施。"
- selected: "没有标准答案。选个适合今天部署和日后经营的设施吧。"

### data/localization/story_zh_cn.json|/cues/STORY_D07_PRECOMBAT_008|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "这是您第一次说出既像魔王、又在预算内的话。我会记下来。"
- selected: "这是您头一回说出既像魔王、又没超支的话。我记下了。"

### data/localization/story_en.json|/cues/STORY_D07_RESULT_WIN_003|en

- status: reviewed_ok
- provenance: claude_direct
- original: "The investment was substantial, but projected repairs are down. A profit in the long run."
- selected: "It cost plenty up front, but future repair bills dropped. We'll come out ahead."

### data/localization/story_en.json|/cues/STORY_D07_RESULT_WIN_008|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Tomorrow, we will examine Pudding, Gob, and Pynn's progress. Rolo's scouting report should arrive as well."
- selected: "Tomorrow we'll check on Pudding, Gob, and Pynn's growth. Rolo's scouting report should be in too."

### data/story/v122_main/day_07.json|/scenes/4/cues/2/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "투자 비용은 컸지만 수리비 예상치가 내려갔습니다. 장기적으로는 이익입니다."
- selected: "목돈은 들었지만 앞으론 수리비가 줄어듭니다. 길게 보면 남는 장사죠."

### data/story/v122_main/day_07.json|/scenes/4/cues/7/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "내일은 푸딩·곱·핀의 성장 징후를 점검하겠습니다. 로로의 정찰 보고도 도착할 예정입니다."
- selected: "내일은 푸딩·곱·핀이 얼마나 컸는지 살피겠습니다. 로로의 정찰 보고도 들어올 겁니다."

### data/localization/story_zh_cn.json|/cues/STORY_D07_RESULT_WIN_003|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "虽然投资不小，但预计维修费降低了。长远来看有利可图。"
- selected: "虽然花了不少，但往后维修费省了。长远看还是赚的。"

### data/localization/story_zh_cn.json|/cues/STORY_D07_RESULT_WIN_008|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "明天检查布丁、戈布和皮恩的成长迹象。罗罗的侦察报告也预计会送到。"
- selected: "明天我来看看布丁、戈布和皮恩长了多少。罗罗的侦察报告也该送到了。"

### data/localization/ui_en.json|/messages/골딘: 금화 90, 마력 30이면 시설 하나를 당장 강화할 수 있습니다.|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Goldin: With 90 gold and 30 mana, we can upgrade one facility right away."
- selected: "Goldin: With 90 gold and 30 mana, our budget covers just one upgrade."

### data/localization/ui_en.json|/messages/바티: 병영은 가장 안정적이고, 감시 초소는 도둑 대응이 빠릅니다. 회복 둥지는 긴 전투에 맞습니다.|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Bati: Barracks are the most reliable. Watch Posts respond quickly to thieves. Recovery Nests suit longer battles."
- selected: "Bati: Barracks are the safest bet, Watch Posts catch thieves fast, and Recovery Nests are built for long fights."

### data/campaign_days.json|/day_7/management_lines/0|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "골딘: 금화 90, 마력 30이면 시설 하나를 당장 강화할 수 있습니다."
- selected: "골딘: 금화 90, 마력 30이면 시설 딱 하나는 강화할 수 있습니다."

### data/campaign_days.json|/day_7/management_lines/1|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "바티: 병영은 가장 안정적이고, 감시 초소는 도둑 대응이 빠릅니다. 회복 둥지는 긴 전투에 맞습니다."
- selected: "바티: 무난한 건 병영이고, 도둑 잡기엔 감시 초소, 오래 버티려면 회복 둥지가 딱입니다."

### data/localization/ui_zh_cn.json|/messages/골딘: 금화 90, 마력 30이면 시설 하나를 당장 강화할 수 있습니다.|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "戈尔丁：90金币、30魔力，就能立即强化一座设施。"
- selected: "戈尔丁：90金币、30魔力，预算刚好够强化一座。"

### data/localization/ui_zh_cn.json|/messages/바티: 병영은 가장 안정적이고, 감시 초소는 도둑 대응이 빠릅니다. 회복 둥지는 긴 전투에 맞습니다.|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "巴蒂：兵营最稳妥，瞭望哨应对盗贼更迅速，恢复巢穴则适合持久战。"
- selected: "巴蒂：求稳选兵营，抓盗贼选瞭望哨，打持久战就用恢复巢穴。"

### data/localization/story_zh_cn.json|/cues/STORY_D08_COMBAT_02_002|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "后方盗贼进入！目前正在走廊拐角系鞋带！"
- selected: "后方盗贼进入！正蹲在走廊拐角系鞋带呢！"

### data/localization/story_zh_cn.json|/cues/STORY_D08_COMBAT_02_003|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "他等我们！好盗贼！"
- selected: "在等我们！好盗贼！"

### data/localization/story_zh_cn.json|/cues/STORY_D08_COMBAT_02_004|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "不是善良，是大意。现在抓住他。"
- selected: "那叫大意，不叫好。快去抓他。"

### data/localization/story_en.json|/cues/STORY_D08_MANAGEMENT_008|en

- status: reviewed_ok
- provenance: claude_direct
- original: "It may sound like a joke, but these are real signs of growth. All three are preparing for their next roles."
- selected: "It sounds like a joke, but it proves they've grown. All three are getting ready for their next roles."

### data/story/v122_main/day_08.json|/scenes/0/cues/7/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "농담처럼 보여도 실제 성장 징후가 맞습니다. 셋 모두 다음 역할로 넘어갈 준비를 시작했습니다."
- selected: "장난 같아도 확실히 자랐다는 뜻입니다. 셋 다 다음 역할을 맡을 준비를 시작했습니다."

### data/localization/story_zh_cn.json|/cues/STORY_D08_MANAGEMENT_008|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "听着像玩笑，却确实是成长迹象。三位都开始为下一个职责做好准备了。"
- selected: "听着像玩笑，但确实是长本事了。三个都在准备接手下一份职责了。"

### data/localization/story_en.json|/cues/STORY_D08_PRECOMBAT_002|en

- status: reviewed_ok
- provenance: claude_direct
- original: "You fired fire, and the candles went out?"
- selected: "You shot fire, and the candles went out?"

### data/localization/story_zh_cn.json|/cues/STORY_D08_PRECOMBAT_002|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "发射了火，为什么蜡烛反而灭了？"
- selected: "明明放了火，蜡烛怎么反而灭了？"

### data/localization/story_en.json|/cues/STORY_D08_RESULT_WIN_002|en

- status: reviewed_ok
- provenance: claude_direct
- original: "You don't have to do it alone. But if that's what you want, you'll become our strongest shield."
- selected: "You don't have to do it alone. Still, if you want to, you'll be our sturdiest wall."

### data/localization/story_en.json|/cues/STORY_D08_RESULT_WIN_005|en

- status: reviewed_ok
- provenance: claude_direct
- original: "I'll spread that story through the village. With three times the excitement."
- selected: "I'll spread that story through the village, hyped up three times over."

### data/localization/story_en.json|/cues/STORY_D08_RESULT_WIN_008|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Exaggeration may be unnecessary. The kingdom is sending Iris, an official investigator."
- selected: "No need to exaggerate. The kingdom's already sending Iris, an official investigator."

### data/story/v122_main/day_08.json|/scenes/4/cues/7/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "과장할 필요가 없을지도 모릅니다. 왕국이 정식 조사관 아이리스를 보내고 있습니다."
- selected: "부풀릴 필요도 없겠습니다. 왕국이 정식 조사관 아이리스를 보내고 있거든요."

### data/localization/story_zh_cn.json|/cues/STORY_D08_RESULT_WIN_005|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "我会把这故事夸大三倍，传遍村子。"
- selected: "我会把这事吹大三倍，传遍全村。"

### data/localization/story_zh_cn.json|/cues/STORY_D08_RESULT_WIN_008|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "也许不必夸大。王国正派遣正式调查官艾莉丝前来。"
- selected: "恐怕不用吹了。王国正派正式调查官艾莉丝过来。"

### data/localization/story_en.json|/cues/STORY_D09_COMBAT_01_002|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Don't pass arbitrary judgment on my minions in the middle of battle."
- selected: "Don't grade my minions on a whim in the middle of battle!"

### data/localization/story_en.json|/cues/STORY_D09_COMBAT_01_003|en

- status: reviewed_ok
- provenance: claude_direct
- original: "It isn't arbitrary. It's observation. The three work together better than expected."
- selected: "It isn't a whim. It's observation. The three work together better than expected."

### data/story/v122_main/day_09.json|/scenes/3/cues/3/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "조사관 뒤로 도둑 둘이 움직입니다. 기록에 신경 쓰다 금고를 놓치지 마십시오."
- selected: "조사관 뒤로 도둑 둘이 움직입니다. 기록 챙기다 금고는 털리지 마십시오."

### data/localization/story_en.json|/cues/STORY_D09_MANAGEMENT_003|en

- status: reviewed_ok
- provenance: claude_direct
- original: "In that case, I'll be the first to flee."
- selected: "If it's taxes, I'm the first one out."

### data/localization/story_en.json|/cues/STORY_D09_MANAGEMENT_004|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Iris will record the routes from the entrance to the Barracks, Treasury, and even the throne."
- selected: "Iris will map every route from the entrance to the Barracks, Treasury, and the throne."

### data/localization/story_en.json|/cues/STORY_D09_MANAGEMENT_006|en

- status: reviewed_ok
- provenance: claude_direct
- original: "With that sort of person, the records in their head are more accurate than the map."
- selected: "With her type, what's in her head is more accurate than any map."

### data/localization/story_en.json|/cues/STORY_D09_MANAGEMENT_008|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Your approach to problem-solving is as direct as ever."
- selected: "Your problem-solving is as blunt as ever."

### data/story/v122_main/day_09.json|/scenes/0/cues/2/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "그 경우에는 제가 먼저 도망가겠습니다."
- selected: "세금이면 장부 안고 제가 먼저 뜁니다."

### data/story/v122_main/day_09.json|/scenes/0/cues/5/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "저런 유형은 지도보다 머릿속 기록이 더 정확합니다."
- selected: "저런 쪽은 지도보다 머릿속 기록이 더 정확합니다."

### data/story/v122_main/day_09.json|/scenes/0/cues/7/text_ko|ko

- status: reviewed_revert
- provenance: claude_revert
- original: "오늘도 문제 해결이 너무 직접적이구나."
- selected: "오늘도 해결법이 참 주먹부터구나."

### data/localization/story_zh_cn.json|/cues/STORY_D09_MANAGEMENT_003|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "若是税务问题，我先走一步。"
- selected: "要是查税，我抱账本先跑。"

### data/localization/story_zh_cn.json|/cues/STORY_D09_MANAGEMENT_006|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "这种人，脑子里的记录比地图更准确。"
- selected: "这种人，脑子里的记录比地图更准。"

### data/localization/story_en.json|/cues/STORY_D09_PRECOMBAT_002|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Naturally. Every stone was placed according to my brilliant design."
- selected: "Naturally. Every single stone was placed by my brilliant design."

### data/localization/story_en.json|/cues/STORY_D09_PRECOMBAT_003|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Half was already a cave. The other half consists of construction errors."
- selected: "Half was already a cave. The other half was a construction mistake."

### data/story/v122_main/day_09.json|/scenes/1/cues/1/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "당연하다. 모든 돌 하나가 내 천재적인 설계 아래 놓였다."
- selected: "당연하다! 돌멩이 하나까지 내 천재적인 설계로 놓였지."

### data/localization/story_zh_cn.json|/cues/STORY_D09_PRECOMBAT_002|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "当然。每一块石头，都是按照我的天才设计放下的。"
- selected: "当然！每一块石头，都是按我的天才设计放下的。"

### data/localization/ui_en.json|/messages/바티: 조사관 1명, 도둑 2명입니다. 오늘은 배치가 흐트러지면 바로 티가 납니다.|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Bati: 1 investigator and 2 thieves. Any gaps in our placements will show immediately today."
- selected: "Bati: 1 investigator and 2 thieves. Any gaps in our placements will show right away today."

### data/localization/ui_zh_cn.json|/messages/바티: 조사관 1명, 도둑 2명입니다. 오늘은 배치가 흐트러지면 바로 티가 납니다.|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "巴蒂：调查官1名，盗贼2名。今天只要部署有缺口，就会立刻显露出来。"
- selected: "巴蒂：调查官1名，盗贼2名。今天只要部署有缺口，就会立刻暴露出来。"

### data/localization/story_en.json|/cues/STORY_D10_COMBAT_02_002|en

- status: reviewed_ok
- provenance: claude_direct
- original: "The correct answer is not entering someone else's castle in the first place."
- selected: "The right move is not breaking into someone else's castle at all."

### data/localization/story_en.json|/cues/STORY_D10_COMBAT_02_004|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Come, Leon. We've grown while you've studied. Let's find out who learned more!"
- selected: "Come on, Leon. We've grown while you crammed. Let's see who learned more!"

### data/story/v122_main/day_10.json|/scenes/3/cues/1/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "정답은 애초에 남의 성에 안 들어가는 거야."
- selected: "정답은 애초에 남의 성에 안 들어오는 거야."

### data/story/v122_main/day_10.json|/scenes/3/cues/2/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "놀려도 소용없다! 이번엔 마왕의 왕좌 앞까지 반드시 간다!"
- selected: "놀려도 소용없다! 이번엔 마왕의 왕좌 앞까지 꼭 간다!"

### data/story/v122_main/day_10.json|/scenes/3/cues/3/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "와라, 레온. 네가 공부한 만큼 우리도 자랐다. 오늘은 누가 더 많이 배웠는지 확인하자!"
- selected: "와라, 레온. 네가 외우는 동안 우리도 자랐다. 누가 더 배웠나 시험해 보자!"

### data/localization/story_zh_cn.json|/cues/STORY_D10_COMBAT_02_002|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "正确答案是，一开始就别进别人家。"
- selected: "正确答案是，一开始就别闯别人家。"

### data/localization/story_zh_cn.json|/cues/STORY_D10_COMBAT_02_003|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "嘲笑也没用！这次我一定要到魔王的王座前！"
- selected: "少笑话我！这次我非杀到魔王的王座前不可！"

### data/localization/story_zh_cn.json|/cues/STORY_D10_COMBAT_02_004|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "来吧，里昂。你在学习，我们也在成长。今天看看谁学得更多！"
- selected: "来吧，里昂。你在用功，我们也在长进。今天考考看谁学得多！"

### data/localization/story_en.json|/cues/STORY_D10_MANAGEMENT_001|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Big news! Bad news! Or possibly good news! Our castle's name is on the guild noticeboard!"
- selected: "Big news! Bad news! Or maybe good news! Our castle's name made the guild noticeboard!"

### data/localization/story_en.json|/cues/STORY_D10_MANAGEMENT_002|en

- status: reviewed_ok
- provenance: claude_direct
- original: "At last! Did they spell it correctly?"
- selected: "At last! Did they spell it right?"

### data/localization/story_en.json|/cues/STORY_D10_MANAGEMENT_003|en

- status: reviewed_ok
- provenance: claude_direct
- original: "One letter was wrong, so I fixed it in secret. The handwriting looks a little different."
- selected: "One letter was wrong, so I fixed it in secret. The handwriting looks a bit different."

### data/localization/story_en.json|/cues/STORY_D10_MANAGEMENT_004|en

- status: reviewed_ok
- provenance: claude_direct
- original: "The bounty is still small. The name takes up more space than the reward."
- selected: "The bounty is still tiny. The name box is longer than the reward box."

### data/localization/story_en.json|/cues/STORY_D10_MANAGEMENT_005|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Should I shorten the name or increase the bounty?"
- selected: "Should I shorten the name or raise the bounty?"

### data/localization/story_en.json|/cues/STORY_D10_MANAGEMENT_006|en

- status: reviewed_ok
- provenance: claude_direct
- original: "No time to ponder that. A team is coming to verify Iris's report."
- selected: "No time for that. A team is coming to verify Iris's report."

### data/localization/story_en.json|/cues/STORY_D10_MANAGEMENT_007|en

- status: reviewed_ok
- provenance: claude_direct
- original: "My report was accurate. Today, I'll make a final assessment of your actual defenses."
- selected: "My report was accurate. Today, I'll do a final check of your actual defenses."

### data/localization/story_en.json|/cues/STORY_D10_MANAGEMENT_008|en

- status: reviewed_ok
- provenance: claude_direct
- original: "And this time, I've read the map! I won't get lost right at the entrance again!"
- selected: "And this time, I read the map! I won't get lost right at the entrance again!"

### data/story/v122_main/day_10.json|/scenes/0/cues/2/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "처음엔 한 글자 틀렸는데 제가 몰래 고쳤습니다. 글씨체가 좀 다르긴 합니다."
- selected: "한 글자가 틀려서 제가 몰래 고쳤습니다. 그 한 글자만 제 필체긴 합니다."

### data/story/v122_main/day_10.json|/scenes/0/cues/3/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "현상금 액수는 아직 작습니다. 이름 칸이 현상금 칸보다 긴 상태입니다."
- selected: "현상금 액수는 아직 작습니다. 이름 칸이 현상금 칸보다 더 깁니다."

### data/story/v122_main/day_10.json|/scenes/0/cues/6/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "보고 내용은 정확했습니다. 오늘은 실제 방어력을 최종 확인하겠습니다."
- selected: "제 보고는 정확했습니다. 오늘은 실제 방어력을 최종 확인하겠습니다."

### data/localization/story_zh_cn.json|/cues/STORY_D10_MANAGEMENT_002|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "终于！名字有没有写对？"
- selected: "终于！名字写对了没？"

### data/localization/story_zh_cn.json|/cues/STORY_D10_MANAGEMENT_003|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "本来错了一个字，我偷偷改了。就是笔迹有点不一样。"
- selected: "错了一个字，我偷偷改好了。就是那字是我的笔迹。"

### data/localization/story_zh_cn.json|/cues/STORY_D10_MANAGEMENT_006|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "没时间琢磨了。来核实艾莉丝报告的调查队正在接近。"
- selected: "没空琢磨了。来核实艾莉丝报告的调查队已经到了。"

### data/localization/story_zh_cn.json|/cues/STORY_D10_MANAGEMENT_007|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "报告内容准确。今天我要对实际防御能力作最终确认。"
- selected: "我的报告很准。今天来对实际防御力作最终确认。"

### data/localization/story_en.json|/cues/STORY_D10_PRECOMBAT_003|en

- status: reviewed_ok
- provenance: claude_direct
- original: "I already dislike the title."
- selected: "I already hate that title."

### data/localization/story_zh_cn.json|/cues/STORY_D10_PRECOMBAT_003|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "光标题就让人不喜欢。"
- selected: "光看标题就不讨喜。"

### data/localization/story_en.json|/cues/STORY_D10_RESULT_WIN_001|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Lost again. I memorized the map, but your movements weren't on it."
- selected: "Lost again. I memorized the map, but your moves weren't on it."

### data/localization/story_en.json|/cues/STORY_D10_RESULT_WIN_002|en

- status: reviewed_ok
- provenance: claude_direct
- original: "A castle isn't just its rooms. It's the ones moving inside who make it a castle."
- selected: "A castle isn't just rooms. The ones moving inside are what make it a castle."

### data/localization/story_en.json|/cues/STORY_D10_RESULT_WIN_006|en

- status: reviewed_ok
- provenance: claude_direct
- original: "We've cleared our first major hurdle. The kingdom can no longer dismiss us as an accident."
- selected: "That's the first big hurdle cleared. The kingdom can't call us a fluke anymore."

### data/localization/story_en.json|/cues/STORY_D10_RESULT_WIN_007|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Instead, phrases like 'official warning,' 'investigation fees,' and 'registration review' are charging toward my ledger."
- selected: "Right. Now words like 'official warning,' 'audit fees,' and 'registration review' are charging at my ledger."

### data/story/v122_main/day_10.json|/scenes/4/cues/0/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "또 졌네. 분명 지도를 외웠는데, 너희 움직임은 지도에 없었어."
- selected: "또 졌네. 지도는 다 외웠는데, 너희 움직임은 지도에 없었어."

### data/story/v122_main/day_10.json|/scenes/4/cues/1/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "성은 방으로만 서 있는 게 아니다. 안에서 움직이는 녀석들이 성을 만드는 거다."
- selected: "성은 방으로만 서는 게 아니다. 안에서 뛰는 녀석들이 성을 만드는 거지."

### data/story/v122_main/day_10.json|/scenes/4/cues/4/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "길드 보고를 수정하겠습니다. 이곳은 임시 소굴이 아니라 성장 중인 마왕성입니다."
- selected: "길드 보고서를 고치겠습니다. 여긴 임시 소굴이 아닌 자라나는 마왕성입니다."

### data/story/v122_main/day_10.json|/scenes/4/cues/6/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "대신 공식 경고문, 조사 비용, 등록 심사 같은 단어들이 장부로 달려오고 있습니다."
- selected: "대신 공식 경고문, 조사 비용, 등록 심사가 제 장부로 달려오고 있죠."

### data/story/v122_main/day_10.json|/scenes/4/cues/7/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "방금 전령을 봤습니다! 왕국 인장이 찍힌 경고문이 내일 아침 도착합니다!"
- selected: "방금 전령을 봤습니다! 왕국 인장 찍힌 경고문이 내일 아침 도착합니다!"

### data/localization/story_zh_cn.json|/cues/STORY_D10_RESULT_WIN_001|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "又输了。我明明背熟了地图，可地图上没有你们的行动。"
- selected: "又输了。我明明背熟了地图，可你们的走位不在图上。"

### data/localization/story_zh_cn.json|/cues/STORY_D10_RESULT_WIN_002|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "撑起一座城的，不只有房间。在里面奔走的家伙，才让它成为一座城。"
- selected: "城不只是靠房间立着的。在里面奔走的家伙，才让它成为一座城。"

### data/localization/story_zh_cn.json|/cues/STORY_D10_RESULT_WIN_005|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "我会修改公会报告。这里不是临时巢穴，而是正在成长的魔王城。"
- selected: "我会修改公会报告。这儿不是临时巢穴，是成长中的魔王城。"

### data/localization/story_zh_cn.json|/cues/STORY_D10_RESULT_WIN_006|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "我们越过第一道大关了。王国不能再把我们当作偶然事故。"
- selected: "闯过第一道大关了。王国没法再拿我们当偶然事故了。"

### data/localization/story_zh_cn.json|/cues/STORY_D10_RESULT_WIN_007|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "但“正式警告”“调查费用”“登记审查”这些字眼，正在向我的账本冲来。"
- selected: "取而代之，“正式警告”“调查费”“登记审查”正朝我账本冲来。"

### data/localization/story_zh_cn.json|/cues/STORY_D10_RESULT_WIN_008|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "刚看见传令员了！盖着王国印章的警告书，明早送到！"
- selected: "刚瞅见传令员！盖着王国印章的警告书，明早送到！"

### data/localization/ui_en.json|/messages/바티: 오늘을 넘기면 1장은 정리됩니다. 단, 전쟁은 이제 막 알려졌을 뿐입니다.|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Bati: Get through today, and Chapter 1 is settled. But word of this war has only just begun to spread."
- selected: "Bati: Get through today, and Chapter 1 is settled. Though word of this war is only just getting out."

### data/campaign_days.json|/day_10/combat_start_lines/0|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "바티: 오늘을 넘기면 1장은 정리됩니다. 단, 전쟁은 이제 막 알려졌을 뿐입니다."
- selected: "바티: 오늘만 넘기면 1장은 끝납니다. 단, 전쟁 소문은 이제 막 퍼졌을 뿐이죠."

### data/localization/ui_zh_cn.json|/messages/바티: 오늘을 넘기면 1장은 정리됩니다. 단, 전쟁은 이제 막 알려졌을 뿐입니다.|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "巴蒂：撑过今天，第1章就告一段落。不过，这场战争的消息才刚开始传开。"
- selected: "巴蒂：撑过今天，第1章就算完了。不过开战的消息才刚传出去。"

### data/localization/story_en.json|/cues/STORY_D11_RESULT_WIN_003|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Because you correctly understand it means stronger enemies."
- selected: "Because you realized a promotion brings stronger enemies."

### data/story/v122_main/day_11.json|/scenes/5/cues/1/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "이겼는데 왜 등급이 올라갈수록 기분이 나쁘지?"
- selected: "이겼는데 왜 등급이 오를수록 기분이 나쁘지?"

### data/story/v122_main/day_11.json|/scenes/5/cues/2/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "적이 더 강해진다는 뜻까지 정확히 이해하셨기 때문입니다."
- selected: "그만큼 더 센 놈들이 온다는 뜻이라 그렇습니다."

### data/story/v122_main/day_11.json|/scenes/5/cues/3/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "금화 손실도 크지 않습니다. 오늘만큼은 경고문을 액자에 넣어도 되겠습니다."
- selected: "금화 손실도 적습니다. 오늘만큼은 경고문을 액자에 끼울 예산이 남습니다."

### data/localization/story_zh_cn.json|/cues/STORY_D11_RESULT_WIN_003|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "因为您已经准确理解了，这意味着敌人会更强。"
- selected: "因为您心里清楚，等级高了来的敌人也更强。"

### data/localization/story_en.json|/cues/STORY_D12_RESULT_WIN_001|en

- status: reviewed_ok
- provenance: claude_direct
- original: "The first promotion was a success. The chosen role made a clear difference in battle."
- selected: "The first promotion worked. The chosen role made a real difference in battle."

### data/localization/story_en.json|/cues/STORY_D12_RESULT_WIN_002|en

- status: reviewed_ok
- provenance: claude_direct
- original: "I'm glad everyone took it better than I expected."
- selected: "Glad everyone took it better than I expected."

### data/localization/story_en.json|/cues/STORY_D12_RESULT_WIN_005|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Kidding. But if you're that worried, take my candidacy seriously next time."
- selected: "Kidding. Though since you're that worried, put me on the list next time."

### data/localization/story_en.json|/cues/STORY_D12_RESULT_WIN_011|en

- status: reviewed_ok
- provenance: claude_direct
- original: "One snack for twice the training is excellent value."
- selected: "One snack for twice the training is great value."

### data/localization/story_en.json|/cues/STORY_D12_RESULT_WIN_012|en

- status: reviewed_ok
- provenance: claude_direct
- original: "The one who stepped ahead and the two who held their ground behind them all did well today."
- selected: "The one who stepped ahead and the two who held the line behind them all did well today."

### data/localization/story_en.json|/cues/STORY_D12_RESULT_WIN_013|en

- status: reviewed_ok
- provenance: claude_direct
- original: "You are finally giving performance reviews worthy of a Demon Lord."
- selected: "You're finally giving performance reviews worthy of a Demon Lord."

### data/story/v122_main/day_12.json|/scenes/5/cues/0/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "첫 승급 운용은 성공입니다. 선택한 역할이 전투 안에서 분명히 작동했습니다."
- selected: "첫 승급 운용은 성공입니다. 선택한 역할이 전투에서 확실히 통했습니다."

### data/story/v122_main/day_12.json|/scenes/5/cues/1/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "생각보다 다들 서운해하지 않아서 다행이다."
- selected: "생각보다 다들 안 서운해해서 다행이군."

### data/story/v122_main/day_12.json|/scenes/5/cues/10/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "간식 한 개와 훈련 두 배라면 비용 대비 효율은 좋습니다."
- selected: "간식 하나로 훈련 두 배라니, 남는 장사군요."

### data/story/v122_main/day_12.json|/scenes/5/cues/11/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "오늘 먼저 간 한 명도, 뒤에서 자리를 지킨 둘도 다 잘했다."
- selected: "오늘 먼저 나선 한 명도, 뒤를 지킨 둘도 다 잘했다."

### data/localization/story_zh_cn.json|/cues/STORY_D12_RESULT_WIN_001|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "首次晋升运用成功。所选职责在战斗中发挥了明确作用。"
- selected: "首次晋升很成功。所选职责在战斗中明显见效了。"

### data/localization/story_zh_cn.json|/cues/STORY_D12_RESULT_WIN_002|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "大家没有想象中那么难过，真是太好了。"
- selected: "还好大家没我想的那么失落。"

### data/localization/story_zh_cn.json|/cues/STORY_D12_RESULT_WIN_003|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "还是有点难过的。"
- selected: "还是有点失落的。"

### data/localization/story_zh_cn.json|/cues/STORY_D12_RESULT_WIN_005|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "开玩笑的。不过看你这么紧张，下次也认真考虑一下我吧。"
- selected: "逗你的。看你这么紧张，下次也把我列入候选吧。"

### data/localization/story_zh_cn.json|/cues/STORY_D12_RESULT_WIN_006|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "第一个选了我，我还是有点难过。"
- selected: "第一个选了我，我还是有点失落。"

### data/localization/story_zh_cn.json|/cues/STORY_D12_RESULT_WIN_011|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "一份点心换双倍训练，成本效益很好。"
- selected: "一份点心换双倍训练，这买卖真划算。"

### data/localization/story_zh_cn.json|/cues/STORY_D12_RESULT_WIN_012|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "今天先迈一步的那位，还有在后面守好位置的两位，都做得很好。"
- selected: "今天冲在前面的那位，还有在后面守好位置的两位，都干得漂亮。"

### data/localization/story_en.json|/cues/STORY_D13_COMBAT_01_001|en

- status: reviewed_ok
- provenance: claude_direct
- original: "He's really tough! He keeps coming even when I push!"
- selected: "He's so solid! I push him, and I'm the one bouncing!"

### data/localization/story_en.json|/cues/STORY_D13_COMBAT_01_003|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Pudding has him pinned. I'll burn the flank."
- selected: "Pudding has him pinned. I'll roast his side."

### data/localization/story_en.json|/cues/STORY_D13_COMBAT_01_004|en

- status: reviewed_ok
- provenance: claude_direct
- original: "And I'll handle the investigator hiding behind him!"
- selected: "Then the investigator hiding in back is all mine!"

### data/story/v122_main/day_13.json|/scenes/2/cues/1/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "붙잡는 것만으로 충분합니다. 혼자 쓰러뜨리려 하지 마십시오."
- selected: "붙잡기만 하면 됩니다. 혼자 쓰러뜨릴 필요는 없습니다."

### data/story/v122_main/day_13.json|/scenes/2/cues/2/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "푸딩이 묶었어. 옆면을 태울게."
- selected: "푸딩이 묶었어. 옆구리 구울게."

### data/story/v122_main/day_13.json|/scenes/2/cues/3/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "그리고 뒤에 숨은 조사관은 내가 맡는다!"
- selected: "그럼 뒤에 숨은 조사관은 내 차지다!"

### data/localization/story_zh_cn.json|/cues/STORY_D13_COMBAT_01_001|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "真的好结实！推了也还往前走！"
- selected: "好硬！推他反倒是我被弹开！"

### data/localization/story_zh_cn.json|/cues/STORY_D13_COMBAT_01_002|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "只要拖住就足够，不必独自击倒他。"
- selected: "拖住他就够了，不必独自放倒他。"

### data/localization/story_zh_cn.json|/cues/STORY_D13_COMBAT_01_004|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "躲在后面的调查官，交给我！"
- selected: "那躲后面的调查官归我了！"

### data/localization/story_en.json|/cues/STORY_D13_MANAGEMENT_003|en

- status: reviewed_ok
- provenance: claude_direct
- original: "If it won't fit, tell him to wait outside."
- selected: "If he gets stuck, he waits outside."

### data/localization/story_en.json|/cues/STORY_D13_MANAGEMENT_011|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Besides, that shield looks more flammable than you'd think."
- selected: "Plus, a door that big should catch fire nicely."

### data/story/v122_main/day_13.json|/scenes/0/cues/10/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "그리고 저 방패, 생각보다 불 잘 받을 것 같은데."
- selected: "게다가 저 큰 문짝, 불은 아주 잘 붙겠는데?"

### data/story/v122_main/day_13.json|/scenes/0/cues/2/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "안 들어오면 밖에서 기다리라고 하지 뭐."
- selected: "문틀에 끼면 밖에서 기다리라 하지 뭐."

### data/localization/story_zh_cn.json|/cues/STORY_D13_MANAGEMENT_003|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "进不来，就叫他在外面等呗。"
- selected: "卡在门口，就叫他在外面等。"

### data/localization/story_zh_cn.json|/cues/STORY_D13_MANAGEMENT_011|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "而且那面盾，好像比想象中更容易烧。"
- selected: "再说那扇大门板，看着就很好烧。"

### data/story/v122_main/day_13.json|/scenes/1/cues/0/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "방패병 하나가 전열을 오래 묶고 조사관이 뒤를 읽습니다. 후반 도둑까지 시선을 남겨두십시오."
- selected: "방패병 하나가 앞을 오래 묶고 조사관이 뒤를 읽습니다. 후반 도둑까지 눈을 남겨 두십시오."

### data/localization/story_en.json|/cues/STORY_D13_RESULT_WIN_001|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Shieldbearer countermeasures successful. This troop type favors staying power over speed."
- selected: "Shieldbearer handled. That troop type isn't built for speed—just for stalling."

### data/localization/story_en.json|/cues/STORY_D13_RESULT_WIN_011|en

- status: reviewed_ok
- provenance: claude_direct
- original: "We will hold off on a second promotion for now. Instead, we must prepare to expand the castle itself."
- selected: "A second promotion will have to wait. Next, we need to expand the castle itself."

### data/story/v122_main/day_13.json|/scenes/5/cues/0/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "방패병 대응 완료. 속도보다 버티는 시간을 우선하는 병과입니다."
- selected: "방패병 대응 완료. 속도보다 버티는 게 우선인 병과입니다."

### data/story/v122_main/day_13.json|/scenes/5/cues/10/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "두 번째 승급은 아직 보류하겠습니다. 대신 성 자체를 키울 준비가 필요합니다."
- selected: "두 번째 승급은 잠시 미루죠. 다음엔 성 자체를 넓힐 준비부터 해야 합니다."

### data/story/v122_main/day_13.json|/scenes/5/cues/11/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "내일부터는 무서운 이야기를 하겠습니다. 성 업그레이드 비용 이야기입니다."
- selected: "내일은 정말 무서운 이야기를 하겠습니다. 성 업그레이드 비용입니다."

### data/story/v122_main/day_13.json|/scenes/5/cues/2/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "천천히 망가뜨리는 적이 가장 비쌉니다."
- selected: "천천히 부수는 적이 제일 비싸거든요."

### data/story/v122_main/day_13.json|/scenes/5/cues/6/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "다음에는 직접 보고서에 써달라고 부탁해요."
- selected: "다음엔 보고서에 직접 쓰게 해달라고 해요."

### data/localization/story_zh_cn.json|/cues/STORY_D13_RESULT_WIN_001|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "已完成盾兵应对。该兵种重视持续作战时间，而非速度。"
- selected: "盾兵处理完毕。这种兵不求快，专门死扛拖时间。"

### data/localization/story_zh_cn.json|/cues/STORY_D13_RESULT_WIN_005|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "哥布林看到盾牌会向旁边绕行。"
- selected: "哥布林看到盾牌会往旁边绕。"

### data/localization/story_zh_cn.json|/cues/STORY_D13_RESULT_WIN_007|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "下次请她让你亲自写进报告吧。"
- selected: "下次请她让你自己写进报告吧。"

### data/localization/story_zh_cn.json|/cues/STORY_D13_RESULT_WIN_011|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "第二次晋升暂缓。接下来，需要准备扩大城本身。"
- selected: "第二次晋升先放一放，得先准备扩建城堡本身。"

### data/localization/story_zh_cn.json|/cues/STORY_D13_RESULT_WIN_012|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "从明天起，要谈可怕的事了。城堡升级费用。"
- selected: "明天要聊点可怕的事了：城堡升级费。"

### data/localization/ui_en.json|/messages/바티: 두 번째 승급은 아직 보류합니다. 자료가 부족한 상태에서 문어발 승급을 열면 전선 판단이 흐려집니다.|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Bati: The second promotion stays on hold. Spreading promotions too widely without enough data will cloud our frontline decisions."
- selected: "Bati: The second promotion stays on hold. Handing out promotions without data will only scramble our front line."

### data/localization/ui_en.json|/messages/바티: 왕국이 어제 승급 기록을 봤습니다. 오늘은 느리고 단단한 방패병을 붙여 전열을 오래 묶어둘 겁니다.|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Bati: The kingdom reviewed yesterday's promotion records. Today, slow, sturdy shieldbearers will keep our front line occupied."
- selected: "Bati: The kingdom read yesterday's promotion records. Today, slow, sturdy shieldbearers will stall our front line."

### data/campaign_days.json|/day_13/management_lines/0|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "바티: 왕국이 어제 승급 기록을 봤습니다. 오늘은 느리고 단단한 방패병을 붙여 전열을 오래 묶어둘 겁니다."
- selected: "바티: 왕국이 어제 승급 기록을 봤습니다. 오늘은 느리고 단단한 방패병으로 전열을 오래 묶어 둘 겁니다."

### data/campaign_days.json|/day_13/management_lines/1|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "바티: 두 번째 승급은 아직 보류합니다. 자료가 부족한 상태에서 문어발 승급을 열면 전선 판단이 흐려집니다."
- selected: "바티: 두 번째 승급은 아직 보류입니다. 자료도 없이 문어발 승급을 열면 전선부터 꼬입니다."

### data/campaign_days.json|/day_13/management_lines/2|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "골딘: 느린 적이라고 방치하면 수리비가 길게 늘어납니다. 감시초소와 가시복도 사용을 권합니다."
- selected: "골딘: 느린 적이라고 방치하면 수리비는 빠르게 불어납니다. 감시초소와 가시복도를 권합니다."

### data/localization/ui_zh_cn.json|/messages/골딘: 느린 적이라고 방치하면 수리비가 길게 늘어납니다. 감시초소와 가시복도 사용을 권합니다.|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "戈尔丁：别因为敌人走得慢就放任不管，维修账单会越拖越长。建议使用瞭望哨和尖刺走廊。"
- selected: "戈尔丁：别看敌人走得慢，放任不管维修费可涨得快。建议用瞭望哨和尖刺走廊。"

### data/localization/ui_zh_cn.json|/messages/바티: 두 번째 승급은 아직 보류합니다. 자료가 부족한 상태에서 문어발 승급을 열면 전선 판단이 흐려집니다.|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "巴蒂：第二次晋升继续暂缓。资料不足就四处铺开晋升，会影响战线判断。"
- selected: "巴蒂：第二次晋升暂缓。没资料就到处乱升，前线判断会先乱套。"

### data/localization/ui_zh_cn.json|/messages/바티: 왕국이 어제 승급 기록을 봤습니다. 오늘은 느리고 단단한 방패병을 붙여 전열을 오래 묶어둘 겁니다.|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "巴蒂：王国查看了昨天的晋升记录。今天会派出缓慢而结实的盾兵，长时间牵制我们的前线。"
- selected: "巴蒂：王国看了昨天的晋升记录。今天会派慢而结实的盾兵，死死拖住我们的前线。"

### data/story/v122_main/day_14.json|/scenes/5/cues/3/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "내일 실제 보스가 옵니다. 기분을 너무 일찍 사용하지 마십시오."
- selected: "내일 진짜 보스가 옵니다. 그 기분은 아껴 두십시오."

### data/localization/story_zh_cn.json|/cues/STORY_D14_RESULT_WIN_004|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "明天才有真正的首领。请不要提前用完这种心情。"
- selected: "明天才有真正的首领。这心情请先省着点用。"

### data/localization/ui_en.json|/messages/골딘: Stage 02 성 심사에는 금화 720, 악명 720을 보유해야 합니다. 지출은 없지만 보물 손실로 자격이 흔들릴 수 있습니다.|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Goldin: The Stage 02 review requires holding 720 gold and 720 Infamy. Neither is spent, but treasure losses can affect eligibility."
- selected: "Goldin: Stage 02 review needs 720 gold and 720 Infamy on hand. Nothing is spent, but lost treasure can still sink our eligibility."

### data/localization/ui_en.json|/messages/바티: 오늘은 성을 바꾸는 날이 아니라 심사 필요 보유 자원을 맞추는 날입니다. 실제 전환은 내일 셀렌의 점검을 통과한 직후입니다.|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Bati: Today is for meeting the required resource holdings, not changing the castle. The actual transition comes right after passing Selen's inspection tomorrow."
- selected: "Bati: Today is for meeting the required holdings, not rebuilding the castle. The real upgrade comes right after we pass Selen's inspection tomorrow."

### data/campaign_days.json|/day_14/management_lines/0|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "골딘: Stage 02 성 심사에는 금화 720, 악명 720을 보유해야 합니다. 지출은 없지만 보물 손실로 자격이 흔들릴 수 있습니다."
- selected: "골딘: Stage 02 성 심사엔 금화 720, 악명 720을 보유해야 합니다. 안 쓰지만 보물을 털리면 자격부터 흔들립니다."

### data/campaign_days.json|/day_14/management_lines/1|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "바티: 오늘은 성을 바꾸는 날이 아니라 심사 필요 보유 자원을 맞추는 날입니다. 실제 전환은 내일 셀렌의 점검을 통과한 직후입니다."
- selected: "바티: 오늘은 성을 고치는 날이 아니라 심사 자원을 모으는 날입니다. 진짜 전환은 내일 셀렌의 점검을 통과한 직후고요."

### data/localization/ui_zh_cn.json|/messages/골딘: Stage 02 성 심사에는 금화 720, 악명 720을 보유해야 합니다. 지출은 없지만 보물 손실로 자격이 흔들릴 수 있습니다.|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "戈尔丁：第02阶段城堡审查要求持有720金币和720恶名。两者都不消耗，但宝物损失可能影响资格。"
- selected: "戈尔丁：第02阶段城堡审查得攒够720金币和720恶名。虽然不消耗，但丢了宝物资格可就悬了。"

### data/localization/ui_zh_cn.json|/messages/바티: 오늘은 성을 바꾸는 날이 아니라 심사 필요 보유 자원을 맞추는 날입니다. 실제 전환은 내일 셀렌의 점검을 통과한 직후입니다.|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "巴蒂：今天是筹齐审查所需持有资源的日子，还不是改变城堡的日子。实际切换将在明天通过瑟伦检查后立即进行。"
- selected: "巴蒂：今天不是改建城堡，而是凑齐审查资源的日子。真正的切换得等明天过了瑟伦的检查再说。"

### data/localization/story_en.json|/cues/STORY_D15_COMBAT_01_001|en

- status: reviewed_ok
- provenance: claude_direct
- original: "I've stopped the shieldbearer! But Selen is coming in behind him!"
- selected: "I stopped the shieldbearer! Wait, Selen's coming in behind him!"

### data/localization/story_en.json|/cues/STORY_D15_COMBAT_01_002|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Check for thieves between the waves first. Watch only the boss, and the vault will be empty."
- selected: "Check for thieves between waves first. Stare only at the boss and the vault empties itself."

### data/story/v122_main/day_15.json|/scenes/2/cues/0/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "방패병 막았어요! 하지만 셀렌이 뒤에서 들어와요!"
- selected: "방패병 막았어요! 근데 뒤로 셀렌이 들어와요!"

### data/story/v122_main/day_15.json|/scenes/2/cues/1/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "중간 도둑을 먼저 확인하십시오. 보스만 보면 금고가 빕니다."
- selected: "중간 도둑부터 잡으십시오. 보스만 보면 금고가 먼저 빕니다."

### data/localization/story_zh_cn.json|/cues/STORY_D15_COMBAT_01_001|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "盾兵挡住了！可是瑟伦从后面进来了！"
- selected: "盾兵挡住了！可瑟伦从后面进来了！"

### data/localization/story_zh_cn.json|/cues/STORY_D15_COMBAT_01_002|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "先确认中途出现的盗贼。光看首领，金库就会空。"
- selected: "先盯住中途的盗贼。光看首领，金库就先空了。"

### data/localization/story_en.json|/cues/STORY_D15_COMBAT_02_002|en

- status: reviewed_ok
- provenance: claude_direct
- original: "We are currently passing that item! Gob, faster!"
- selected: "We're passing that item right now! Gob, faster!"

### data/localization/story_en.json|/cues/STORY_D15_COMBAT_02_003|en

- status: reviewed_ok
- provenance: claude_direct
- original: "I can see a gap in Selen's armor. Pudding, hold her for three more steps."
- selected: "I see a gap in Selen's armor. Pudding, hold her for three more steps."

### data/localization/story_zh_cn.json|/cues/STORY_D15_COMBAT_02_002|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "这一项正在合格！戈布，再快点！"
- selected: "这一项马上合格！戈布，再快点！"

### data/localization/story_zh_cn.json|/cues/STORY_D15_COMBAT_03_001|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "史莱姆的黏着力高于报告记载。"
- selected: "史莱姆比报告写的还要黏。"

### data/localization/story_en.json|/cues/STORY_D16_COMBAT_01_001|en

- status: reviewed_ok
- provenance: claude_direct
- original: "The bigger castle has wider corridors, but the enemies seem more confident too!"
- selected: "The bigger castle has wider halls, so the enemies are marching right on in!"

### data/localization/story_en.json|/cues/STORY_D16_COMBAT_01_002|en

- status: reviewed_ok
- provenance: claude_direct
- original: "A bigger castle calls for more dignified ways of showing guests out."
- selected: "A bigger castle calls for a more dignified way to show guests out."

### data/localization/story_en.json|/cues/STORY_D16_COMBAT_01_004|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Give them a warm and courteous reception."
- selected: "Give them a warm and polite send-off."

### data/story/v122_main/day_16.json|/scenes/2/cues/0/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "성이 커지니까 통로가 넓어졌는데, 적도 더 당당하게 들어오네요!"
- selected: "성이 커져서 통로가 넓어지니까 적들도 당당히 들어오네요!"

### data/localization/story_zh_cn.json|/cues/STORY_D16_COMBAT_01_001|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "城变大了，走廊也宽了，可敌人进来的时候也更理直气壮了！"
- selected: "城变大了，走廊也宽了，敌人闯进来都更理直气壮了！"

### data/localization/story_en.json|/cues/STORY_D16_COMBAT_02_003|en

- status: reviewed_ok
- provenance: claude_direct
- original: "They're even later than expected. Reading the route first really changes a battle."
- selected: "Even later than I wrote down. Reading the route first really changes a fight."

### data/localization/story_en.json|/cues/STORY_D16_COMBAT_02_004|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Good work, Rolo. Your map held this front before the fighting even started."
- selected: "Good eye, Rolo. Your map held this line before we even swung a weapon."

### data/story/v122_main/day_16.json|/scenes/3/cues/1/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "오늘은 네 뒤에 뭐가 오는지 이미 다 알아!"
- selected: "네 뒤에 누가 오는지도 다 알고 기다렸지!"

### data/story/v122_main/day_16.json|/scenes/3/cues/2/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "예상보다도 늦어. 우리가 먼저 길을 읽으니까 전투가 이렇게 달라지는구나."
- selected: "적어 둔 시간보다도 늦네. 길을 먼저 읽으니까 싸움이 훨씬 편하잖아."

### data/localization/story_zh_cn.json|/cues/STORY_D16_COMBAT_02_003|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "比预计的还晚。提前看懂路线，战斗原来能差这么多。"
- selected: "比我记的时间还晚。先摸清路线，打起来就是省事。"

### data/localization/story_zh_cn.json|/cues/STORY_D16_COMBAT_02_004|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "看得准，罗罗。今天是你的地图先替我们守住了战线。"
- selected: "看得准，罗罗。今天这战线，是你的地图先守住的。"

### data/localization/story_en.json|/cues/STORY_D16_PRECOMBAT_001|en

- status: reviewed_ok
- provenance: claude_direct
- original: "The raid party has returned. Now we must connect the routes they changed to our defenses."
- selected: "The raid party's back. Now let's link the routes they changed to our defense line."

### data/localization/story_en.json|/cues/STORY_D16_PRECOMBAT_002|en

- status: reviewed_ok
- provenance: claude_direct
- original: "I made the choice, but they made it work. Let's defend this place so nobody's efforts go to waste."
- selected: "I made the call, and the team pulled it off. Let's hold the line so their hard work pays off!"

### data/localization/story_en.json|/cues/STORY_D16_PRECOMBAT_003|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Scouting protected the ledger. Raiding filled it. Either way, we must not let anyone steal it now."
- selected: "Scouting saved the ledger. Raiding padded it. Either way, nobody's stealing it on my watch."

### data/localization/story_en.json|/cues/STORY_D16_PRECOMBAT_005|en

- status: reviewed_ok
- provenance: claude_direct
- original: "The torch sequence matches the map. The investigator took the empty detour, and the others are late too."
- selected: "The torch order matches my map. The investigator took the empty detour, and the rest are running late."

### data/localization/story_en.json|/cues/STORY_D16_PRECOMBAT_006|en

- status: reviewed_ok
- provenance: claude_direct
- original: "No thief following us either?"
- selected: "Not even a thief tailing us?"

### data/localization/story_en.json|/cues/STORY_D16_PRECOMBAT_008|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Use the delayed arrival to organize the front line."
- selected: "They're running late. Use the time to set the line."

### data/localization/story_en.json|/cues/STORY_D16_PRECOMBAT_009|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Raid proceeds received. A rare smile has appeared in the ledger."
- selected: "Raid loot's in the books. The ledger is actually smiling today."

### data/localization/story_en.json|/cues/STORY_D16_PRECOMBAT_010|en

- status: reviewed_ok
- provenance: claude_direct
- original: "But one thief followed the scent of the wagon wheels. Doesn't even seem to be hiding."
- selected: "Actually, one thief sniffed out our wagon tracks. Not even bothering to hide."

### data/localization/story_en.json|/cues/STORY_D16_PRECOMBAT_011|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Good. My feet were itching for a run."
- selected: "Nice! My feet were itching for a run."

### data/localization/story_en.json|/cues/STORY_D16_PRECOMBAT_012|en

- status: reviewed_ok
- provenance: claude_direct
- original: "An extra thief follows the regular patrol. Do not leave the Treasury unguarded."
- selected: "An extra thief is tailing the regular patrol. Don't leave the Treasury open."

### data/story/v122_main/day_16.json|/scenes/1/cues/0/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "원정대는 돌아왔습니다. 이제 저들이 바꿔 놓은 길을 우리 방어선으로 이어야 합니다."
- selected: "원정대가 돌아왔습니다. 이제 저들이 바꾼 길을 우리 방어선에 이어야 합니다."

### data/story/v122_main/day_16.json|/scenes/1/cues/1/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "선택한 건 나지만, 성공시킨 건 원정대야. 돌아온 모두가 헛수고하지 않게 막자."
- selected: "결정은 내 몫, 성공은 원정대 몫이지. 다들 헛걸음 안 되게 확실히 막자!"

### data/story/v122_main/day_16.json|/scenes/1/cues/10/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "잘됐네. 뛰고 싶어서 발이 간지러웠거든."
- selected: "잘됐다! 안 그래도 발이 근질거렸는데."

### data/story/v122_main/day_16.json|/scenes/1/cues/2/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "정찰은 장부를 지켰고, 급습은 장부를 채웠습니다. 어느 쪽이든 이제 장부를 뺏기면 안 됩니다."
- selected: "정찰은 장부를 지켰고, 급습은 장부를 불렸습니다. 어쨌든 이 장부는 절대 못 내줍니다."

### data/story/v122_main/day_16.json|/scenes/1/cues/5/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "도둑도 안 따라와?"
- selected: "도둑도 안 붙었어?"

### data/story/v122_main/day_16.json|/scenes/1/cues/6/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "그렇게 섭섭하면 다음 원정 때 네 주머니에 금화라도 흔들어."
- selected: "그렇게 섭섭하면 다음 원정 땐 주머니에 금화라도 흔들고 가."

### data/story/v122_main/day_16.json|/scenes/1/cues/7/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "첫 도착이 늦어진 시간을 이용해 전열을 정비하십시오."
- selected: "적의 발이 묶인 틈에 전열부터 가다듬으십시오."

### data/story/v122_main/day_16.json|/scenes/1/cues/8/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "급습 보상은 입고됐습니다. 장부가 드물게 웃고 있습니다."
- selected: "급습 보상이 들어왔습니다. 장부가 웬일로 활짝 웃네요."

### data/story/v122_main/day_16.json|/scenes/1/cues/9/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "대신 도둑 하나가 수레 바퀴 냄새를 따라왔어. 숨길 생각도 없어 보여."
- selected: "대신 도둑 하나가 수레 바퀴 냄새를 맡고 따라왔어. 숨지도 않네."

### data/localization/story_zh_cn.json|/cues/STORY_D16_PRECOMBAT_001|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "远征队已归来。接下来，要让他们改变的路线与我们的防线衔接起来。"
- selected: "远征队回来了。现在得把他们改好的路线接上我们的防线。"

### data/localization/story_zh_cn.json|/cues/STORY_D16_PRECOMBAT_002|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "主意是我选的，可成功的是远征队。好好守住，别让大家白跑一趟。"
- selected: "主意是我拿的，立功的是远征队。守好了，别让大家白忙活！"

### data/localization/story_zh_cn.json|/cues/STORY_D16_PRECOMBAT_003|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "侦察保住了账本，突袭填满了账本。无论选哪边，现在都不能让人把账本抢走。"
- selected: "侦察保住了账本，突袭喂饱了账本。不管哪边，现在谁也别想抢走账本。"

### data/localization/story_zh_cn.json|/cues/STORY_D16_PRECOMBAT_004|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "绕来绕去，最后还是账本。"
- selected: "三句话不离账本。"

### data/localization/story_zh_cn.json|/cues/STORY_D16_PRECOMBAT_005|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "火把的顺序和地图一样。调查官走了空无一人的绕路，其他人也会晚到。"
- selected: "火把顺序和地图对上了。调查官绕进了空路，其他人也会晚到。"

### data/localization/story_zh_cn.json|/cues/STORY_D16_PRECOMBAT_007|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "这么舍不得他们，下次远征就在兜里晃晃金币吧。"
- selected: "这么想他们，下次远征你在兜里晃晃金币呗。"

### data/localization/story_zh_cn.json|/cues/STORY_D16_PRECOMBAT_008|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "趁第一批敌人延迟抵达，整顿阵线。"
- selected: "趁第一批敌人晚到，快整顿阵线。"

### data/localization/story_zh_cn.json|/cues/STORY_D16_PRECOMBAT_009|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "突袭所得已入库。账本难得露出了笑容。"
- selected: "突袭所得已入库，账本难得笑开了花。"

### data/localization/story_zh_cn.json|/cues/STORY_D16_PRECOMBAT_010|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "不过有个盗贼循着车轮的味道跟过来了。看着连藏都不想藏。"
- selected: "不过有个盗贼顺着车轮味跟来了，连藏都懒得藏。"

### data/localization/story_zh_cn.json|/cues/STORY_D16_PRECOMBAT_011|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "正好。我早就脚痒，想跑一跑了。"
- selected: "正好！我早脚痒想跑跑了。"

### data/localization/story_zh_cn.json|/cues/STORY_D16_PRECOMBAT_012|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "常规巡逻队后面还会来一个盗贼。请勿让宝库无人看守。"
- selected: "常规巡逻队后头还跟了个盗贼，千万看紧宝库。"

### data/localization/story_en.json|/cues/STORY_D16_RESULT_WIN_001|en

- status: reviewed_ok
- provenance: claude_direct
- original: "By acting on the routes first, we made them approach on our terms."
- selected: "By taking the routes first, we made them come in on our terms."

### data/localization/story_en.json|/cues/STORY_D16_RESULT_WIN_002|en

- status: reviewed_ok
- provenance: claude_direct
- original: "We're not just a castle that waits for attacks anymore."
- selected: "We're not just a castle that waits to get hit anymore."

### data/story/v122_main/day_16.json|/scenes/6/cues/0/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "우리가 먼저 길을 건드리니, 놈들도 우리가 고른 모양으로 왔군요."
- selected: "우리가 먼저 길을 손보니, 놈들도 딱 우리가 짠 대로 들어왔군요."

### data/story/v122_main/day_16.json|/scenes/6/cues/1/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "이제 기다렸다가 막기만 하는 성은 아니네."
- selected: "이제 앉아서 막기만 하는 성은 아니네."

### data/localization/story_zh_cn.json|/cues/STORY_D16_RESULT_WIN_001|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "我们先动了他们的路线，他们就照着我们的安排来了。"
- selected: "我们先动了路线，他们就只能照着我们的安排走。"

### data/localization/story_zh_cn.json|/cues/STORY_D16_RESULT_WIN_002|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "我们这座城，已经不只是等敌人来再挡住他们了。"
- selected: "我们这座城，可不再只是等着挨打了。"

### data/localization/ui_en.json|/messages/골딘: 정찰은 장부를 지키고, 급습은 장부를 채웁니다. 어느 쪽이든 결과는 오늘 방어에 남습니다.|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Goldin: Scouting protects the ledger. Raiding fills it. Either way, today's defense will show the consequences."
- selected: "Goldin: Scouting protects the ledger. Raiding fills it. Either way, we settle the bill in tonight's defense."

### data/localization/ui_en.json|/messages/로로: 셀렌이 떨어뜨린 지도에 왕국 보급로가 두 갈래로 표시돼 있습니다. 한쪽만 건드려도 오늘 밤 바로 반응이 올 겁니다.|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Rolo: The map Selen dropped shows two royal supply routes. Touch either one, and they'll respond tonight."
- selected: "Rolo: Selen's dropped map shows two royal supply routes. Poke either one, and they'll answer tonight."

### data/localization/ui_en.json|/messages/바티: 안전하게 정찰할지, 보상을 노리고 창고를 칠지 하나만 고르십시오. 둘 다 챙기려다간 원정대가 돌아오지 못합니다.|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Bati: Choose one: scout safely, or raid the warehouse for rewards. Try for both, and the expedition won't make it back."
- selected: "Bati: Pick one: scout safely, or raid the warehouse for loot. Reach for both, and the expedition won't walk back."

### data/campaign_days.json|/day_16/management_lines/0|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "로로: 셀렌이 떨어뜨린 지도에 왕국 보급로가 두 갈래로 표시돼 있습니다. 한쪽만 건드려도 오늘 밤 바로 반응이 올 겁니다."
- selected: "로로: 셀렌이 흘린 지도에 왕국 보급로가 두 갈래로 나와 있습니다. 한쪽만 찔러도 오늘 밤 바로 답장이 올 겁니다."

### data/campaign_days.json|/day_16/management_lines/1|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "바티: 안전하게 정찰할지, 보상을 노리고 창고를 칠지 하나만 고르십시오. 둘 다 챙기려다간 원정대가 돌아오지 못합니다."
- selected: "바티: 안전하게 정찰할지, 보상을 노리고 창고를 칠지 하나만 고르십시오. 둘 다 욕심내면 원정대만 못 돌아옵니다."

### data/campaign_days.json|/day_16/management_lines/2|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "골딘: 정찰은 장부를 지키고, 급습은 장부를 채웁니다. 어느 쪽이든 결과는 오늘 방어에 남습니다."
- selected: "골딘: 정찰은 장부를 지키고, 급습은 장부를 채우죠. 대신 계산서는 오늘 방어전으로 날아옵니다."

### data/localization/ui_zh_cn.json|/messages/골딘: 정찰은 장부를 지키고, 급습은 장부를 채웁니다. 어느 쪽이든 결과는 오늘 방어에 남습니다.|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "戈尔丁：侦察保住账本，突袭填满账本。不论选哪边，今天的防御战都会体现后果。"
- selected: "戈尔丁：侦察保账本，突袭填账本。选哪边都得在今天的防御战里结账。"

### data/localization/ui_zh_cn.json|/messages/로로: 셀렌이 떨어뜨린 지도에 왕국 보급로가 두 갈래로 표시돼 있습니다. 한쪽만 건드려도 오늘 밤 바로 반응이 올 겁니다.|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "罗罗：瑟伦掉的地图上标着两条王国补给线。哪怕只动其中一条，今晚就会有回应。"
- selected: "罗罗：瑟伦掉的地图上标着两条王国补给线。随便戳一条，今晚准有回礼。"

### data/localization/ui_zh_cn.json|/messages/바티: 안전하게 정찰할지, 보상을 노리고 창고를 칠지 하나만 고르십시오. 둘 다 챙기려다간 원정대가 돌아오지 못합니다.|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "巴蒂：安全侦察，或为奖励袭击仓库，请只选一个。两头都想顾，远征队就回不来了。"
- selected: "巴蒂：安全侦察，还是抢仓库拿奖励，请只选一个。两头都贪，远征队就回不来了。"

### data/localization/story_en.json|/cues/STORY_D18_COMBAT_03_003|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Don't help push it through. It's easiest to defend against right there."
- selected: "Don't help push it through. A stuck shield practically roasts itself."

### data/story/v122_main/day_18.json|/scenes/4/cues/2/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "밀어주지 마. 저 상태가 제일 방어하기 편해."
- selected: "밀어 주지 마! 걸려 있어야 굽기 제일 편해."

### data/localization/story_zh_cn.json|/cues/STORY_D18_COMBAT_03_003|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "别帮他推。卡在那里最好守。"
- selected: "别帮他推，卡着正好烤他。"

### data/localization/story_en.json|/cues/STORY_D18_RESULT_WIN_001|en

- status: reviewed_ok
- provenance: claude_direct
- original: "By adjusting our defense to the enemy roles we chose, we broke through the blockade."
- selected: "We broke the blockade by matching our defense to the enemies we left in."

### data/localization/story_en.json|/cues/STORY_D18_RESULT_WIN_002|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Choosing which enemies to leave is harder than simply reducing their numbers."
- selected: "Picking who to leave in is harder than just cutting their numbers down."

### data/localization/story_en.json|/cues/STORY_D18_RESULT_WIN_003|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Knowing that means you're no beginner anymore. A thief doesn't always steal the most expensive thing either."
- selected: "Knowing that means you're no rookie anymore. Even thieves don't always grab the priciest thing."

### data/localization/story_en.json|/cues/STORY_D18_RESULT_WIN_007|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Save the thanks. I just hated seeing the kingdom treat my routes as its own."
- selected: "Save the thanks. I just hated seeing the kingdom use my routes like its own."

### data/localization/story_en.json|/cues/STORY_D18_RESULT_WIN_008|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Whatever your reasons, your information helped us defend this place. I'll remember that."
- selected: "Whatever your reasons, your tip helped us hold this place today. I'll remember that."

### data/localization/story_en.json|/cues/STORY_D18_RESULT_WIN_011|en

- status: reviewed_ok
- provenance: claude_direct
- original: "The blockade troops dropped an order as they retreated. The problem is, we picked up the original."
- selected: "The blockade troops dropped an order on the way out. Trouble is, we picked up the original."

### data/story/v122_main/day_18.json|/scenes/5/cues/0/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "선택한 적 역할에 맞춰 수비 조합을 바꾸며 봉쇄선을 돌파했습니다."
- selected: "남겨 둔 적 역할에 맞춰 수비를 바꿔 봉쇄선을 뚫었습니다."

### data/story/v122_main/day_18.json|/scenes/5/cues/1/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "적을 줄이는 것보다 어떤 적을 남길지 고르는 게 더 어렵네."
- selected: "적을 줄이는 것보다 누굴 남길지 고르는 게 더 어렵네."

### data/story/v122_main/day_18.json|/scenes/5/cues/10/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "봉쇄대가 후퇴하면서 명령서 하나를 잃어버렸어. 문제는 원본을 우리가 주웠다는 거야."
- selected: "봉쇄대가 물러나면서 명령서 하나를 흘렸어. 문제는 우리가 주운 게 원본이야."

### data/story/v122_main/day_18.json|/scenes/5/cues/11/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "그렇다면 내일은 그 종이를 되찾으러 올 겁니다."
- selected: "그럼 내일은 그 종이를 되찾으러 올 겁니다."

### data/story/v122_main/day_18.json|/scenes/5/cues/2/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "그걸 알면 이제 초보는 아니지. 도둑도 항상 제일 비싼 물건만 훔치진 않거든."
- selected: "그걸 알면 이제 초보는 아니지. 도둑도 늘 제일 비싼 것만 털진 않거든."

### data/story/v122_main/day_18.json|/scenes/5/cues/6/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "감사는 됐어. 나도 왕국이 내 길을 자기들 것처럼 쓰는 꼴이 싫었을 뿐이야."
- selected: "감사는 됐어. 왕국이 내 길을 자기들 길처럼 쓰는 꼴이 싫었을 뿐이야."

### data/story/v122_main/day_18.json|/scenes/5/cues/7/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "이유가 뭐든 오늘은 네 정보 덕분에 지켰어. 그건 기억할게."
- selected: "이유가 뭐든 오늘은 네 정보 덕분에 지켰어. 기억해 두마."

### data/localization/story_zh_cn.json|/cues/STORY_D18_RESULT_WIN_001|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "根据我们选留下的敌人职责调整防御组合，成功突破了封锁线。"
- selected: "按选留的敌人职责调整了防守阵容，成功突破了封锁线。"

### data/localization/story_zh_cn.json|/cues/STORY_D18_RESULT_WIN_002|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "比起减少敌人，决定留下哪种敌人更难啊。"
- selected: "比起削减敌人，挑留下谁更难啊。"

### data/localization/story_zh_cn.json|/cues/STORY_D18_RESULT_WIN_003|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "懂这个，你就不算新手了。盗贼也不是每次都偷最贵的东西。"
- selected: "懂这个就不算新手了。盗贼也不是每次都挑最贵的偷。"

### data/localization/story_zh_cn.json|/cues/STORY_D18_RESULT_WIN_005|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "这不行，会动摇我的职业认同。"
- selected: "那可不行，会砸了我的饭碗。"

### data/localization/story_zh_cn.json|/cues/STORY_D18_RESULT_WIN_007|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "不用谢。我只是不想看王国把我的路当成他们自己的。"
- selected: "少谢我。我只是看不过王国把我的路当自家的走。"

### data/localization/story_zh_cn.json|/cues/STORY_D18_RESULT_WIN_008|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "不管出于什么理由，今天是靠你的情报守住的。我会记住。"
- selected: "不管为了什么，今天靠你的情报才守住的。我记下了。"

### data/localization/story_zh_cn.json|/cues/STORY_D18_RESULT_WIN_012|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "那么明天，他们就会来夺回那张纸。"
- selected: "那明天，他们就会来抢回那张纸。"

### data/localization/story_en.json|/cues/STORY_D19_COMBAT_01_001|en

- status: reviewed_revert
- provenance: claude_revert
- original: "Opening vanguard entering! Their formation reflects the traces we left yesterday!"
- selected: "Vanguard's in! Their lineup changed to match the traces we left yesterday!"

### data/story/v122_main/day_19.json|/scenes/2/cues/0/text_ko|ko

- status: reviewed_revert
- provenance: claude_revert
- original: "초반 선발대 진입! 어제 남긴 흔적대로 구성이 달라졌어!"
- selected: "선발대 진입! 어제 남긴 흔적대로 구성이 바뀌었어!"

### data/localization/story_zh_cn.json|/cues/STORY_D19_COMBAT_01_001|zh_CN

- status: reviewed_revert
- provenance: claude_revert
- original: "开场先锋进来了！他们的组合根据我们昨天留下的痕迹变了！"
- selected: "先锋进来了！阵容照我们昨天留下的痕迹变了！"

### data/localization/story_en.json|/cues/STORY_D19_COMBAT_02_002|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Understood. Purple hood spotted!"
- selected: "Got it. Purple hood spotted!"

### data/story/v122_main/day_19.json|/scenes/0/cues/11/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "맞습니다. 초반 전열에 힘을 다 쓰지 않는 것이 중요합니다."
- selected: "맞습니다. 초반 전열에 힘을 다 빼지 마십시오."

### data/localization/story_zh_cn.json|/cues/STORY_D19_MANAGEMENT_012|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "没错。重要的是，不要在开场的阵线上耗尽力量。"
- selected: "没错。别在开场的阵线上把力气全耗光。"

### data/localization/story_en.json|/cues/STORY_D19_RESULT_WIN_001|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Blockade order secured. The kingdom's tracking route has also been cut off."
- selected: "Blockade order secured. The kingdom's tracking route is cut off too."

### data/localization/story_en.json|/cues/STORY_D19_RESULT_WIN_010|en

- status: reviewed_ok
- provenance: claude_direct
- original: "You came back at exactly the right time today, though."
- selected: "You came back at the exact right time today, though."

### data/localization/story_en.json|/cues/STORY_D19_RESULT_WIN_012|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Field report forms are being damaged repeatedly. I will conduct the next inspection myself."
- selected: "Field report forms keep getting damaged. I will conduct the next inspection myself."

### data/localization/story_zh_cn.json|/cues/STORY_D19_RESULT_WIN_012|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "现场报告表格遭到反复破坏。下次检查由我亲自执行。"
- selected: "现场报告表格屡遭破坏。下次检查我亲自来。"

### data/localization/story_en.json|/cues/STORY_D20_COMBAT_02_004|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Protect the facility keeping our front alive! Hold out until the one we missed comes back online!"
- selected: "Save the room keeping our front alive! If we miss the other, hold out till it's back online!"

### data/story/v122_main/day_20.json|/scenes/3/cues/3/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "지금 전열을 살리는 시설부터 지켜! 놓친 쪽은 작동이 돌아올 때까지 버틴다!"
- selected: "전열 살리는 시설부터 지켜! 놓친 쪽은 다시 돌아갈 때까지 몸으로 버텨라!"

### data/localization/story_zh_cn.json|/cues/STORY_D20_COMBAT_02_003|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "两个往不同地方去了。魔王大人，先打哪边？"
- selected: "两个分头走了。魔王大人，先烤哪边？"

### data/localization/story_zh_cn.json|/cues/STORY_D20_COMBAT_02_004|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "先保住正在支撑阵线的设施！漏掉的那边，撑到它重新运作为止！"
- selected: "先保住撑着阵线的设施！漏掉的那边，硬扛到它恢复运作为止！"

### data/localization/story_en.json|/cues/STORY_D20_MANAGEMENT_001|en

- status: reviewed_ok
- provenance: claude_direct
- original: "I investigated Barracks and Watch Post operating times before records of attacks on the throne."
- selected: "Before the throne attack logs, I checked the Barracks and Watch Post hours."

### data/localization/story_en.json|/cues/STORY_D20_MANAGEMENT_002|en

- status: reviewed_ok
- provenance: claude_direct
- original: "You even recorded when we use our facilities?"
- selected: "You even logged our facility hours?"

### data/localization/story_en.json|/cues/STORY_D20_MANAGEMENT_003|en

- status: reviewed_ok
- provenance: claude_direct
- original: "There was an item on the checklist."
- selected: "It had its own box on the form."

### data/localization/story_en.json|/cues/STORY_D20_MANAGEMENT_004|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Today, two sappers will target different facilities and temporarily shut them down."
- selected: "Today, two sappers will slip into separate facilities and shut them down briefly."

### data/localization/story_en.json|/cues/STORY_D20_MANAGEMENT_005|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Do we still pay upkeep while a facility is disabled?"
- selected: "Do we still pay upkeep while a facility is down?"

### data/localization/story_en.json|/cues/STORY_D20_MANAGEMENT_008|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Roman, royal supply officer. The existing field report forms contain too many errors, so I have come to check personally."
- selected: "Roman, royal supply chief. Your field report forms are full of errors, so I came to verify them myself."

### data/localization/story_en.json|/cues/STORY_D20_MANAGEMENT_009|en

- status: reviewed_ok
- provenance: claude_direct
- original: "A boss comes to fight us and starts by complaining about forms?"
- selected: "A boss shows up to fight and opens with a complaint on forms?"

### data/localization/story_en.json|/cues/STORY_D20_MANAGEMENT_010|en

- status: reviewed_ok
- provenance: claude_direct
- original: "A sword swing ends. A bad form lives on throughout the department."
- selected: "A sword swing ends. A bad form haunts the whole department."

### data/localization/story_en.json|/cues/STORY_D20_MANAGEMENT_011|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Terrifying man."
- selected: "Scary guy."

### data/localization/story_en.json|/cues/STORY_D20_MANAGEMENT_012|en

- status: reviewed_ok
- provenance: claude_direct
- original: "What do I do against a boss who attacks with writing?"
- selected: "How do I punch a boss who attacks with words?"

### data/story/v122_main/day_20.json|/scenes/0/cues/0/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "왕좌 공격 기록보다 병영과 감시초소 작동 시간을 먼저 조사했습니다."
- selected: "왕좌 공격 기록보다 병영과 감시초소 가동 시간부터 조사했습니다."

### data/story/v122_main/day_20.json|/scenes/0/cues/1/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "남의 집 시설 사용 시간까지 적어갔어?"
- selected: "남의 성 시설 쓰는 시간까지 적어갔어?"

### data/story/v122_main/day_20.json|/scenes/0/cues/11/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "글자로 공격하는 보스면 나는 어떡하지?"
- selected: "글자로 때리는 보스면 난 뭘로 막지?"

### data/story/v122_main/day_20.json|/scenes/0/cues/7/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "왕국 보급 책임자 로만입니다. 기존 현장 보고 양식에 오류가 많아 직접 확인하러 왔습니다."
- selected: "왕국 보급 책임자 로만입니다. 현장 보고 양식에 오류가 많아 직접 확인하러 왔습니다."

### data/story/v122_main/day_20.json|/scenes/0/cues/8/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "보스가 싸우러 오면서 양식부터 따져?"
- selected: "보스가 싸우러 와서 양식부터 따져?"

### data/story/v122_main/day_20.json|/scenes/0/cues/9/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "칼은 휘두르면 끝나지만 잘못된 양식은 부서 전체에 남습니다."
- selected: "칼은 휘두르면 끝나지만 틀린 양식은 부서 전체에 남습니다."

### data/localization/story_zh_cn.json|/cues/STORY_D20_MANAGEMENT_001|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "我先调查了兵营和瞭望哨的运作时间，再看王座遭受攻击的记录。"
- selected: "比起王座遇袭记录，我先查了兵营和瞭望哨的运作时间。"

### data/localization/story_zh_cn.json|/cues/STORY_D20_MANAGEMENT_002|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "连别人家设施的使用时间，你都记走了？"
- selected: "连我家设施几点开，你都记走了？"

### data/localization/story_zh_cn.json|/cues/STORY_D20_MANAGEMENT_003|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "检查表上有这一项。"
- selected: "检查表上有这一栏。"

### data/localization/story_zh_cn.json|/cues/STORY_D20_MANAGEMENT_004|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "今天两个工兵会分别钻向不同设施，让它们暂时停止运作。"
- selected: "今天会有两个工兵摸进不同设施，让它们暂时停转。"

### data/localization/story_zh_cn.json|/cues/STORY_D20_MANAGEMENT_005|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "设施停了，维护费还照付吗？"
- selected: "设施停转，维护费还照扣吗？"

### data/localization/story_zh_cn.json|/cues/STORY_D20_MANAGEMENT_006|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "照付。"
- selected: "照扣。"

### data/localization/story_zh_cn.json|/cues/STORY_D20_MANAGEMENT_008|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "我是王国补给负责人罗曼。现有的现场报告表格错误太多，我来亲自核实。"
- selected: "我是王国补给主管罗曼。现场报告表格错漏太多，我来亲自核对。"

### data/localization/story_zh_cn.json|/cues/STORY_D20_MANAGEMENT_009|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "头目来打架，还先挑表格的毛病？"
- selected: "头目来打架，先挑表格的刺？"

### data/localization/story_zh_cn.json|/cues/STORY_D20_MANAGEMENT_010|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "挥剑只是一瞬间，错误的表格却会留在整个部门里。"
- selected: "挥剑一瞬间就完，填错的表却会害惨整个部门。"

### data/localization/story_zh_cn.json|/cues/STORY_D20_MANAGEMENT_011|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "好可怕的人。"
- selected: "这人真可怕。"

### data/localization/story_zh_cn.json|/cues/STORY_D20_MANAGEMENT_012|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "遇上用字攻击的头目，我怎么办？"
- selected: "拿字砸人的头目，我拿啥挡啊？"

### data/localization/story_en.json|/cues/STORY_D21_COMBAT_01_001|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Selen's command mark is active. The entire royal force is accelerating."
- selected: "Selen's command mark is up. The whole royal force is speeding up."

### data/localization/story_en.json|/cues/STORY_D21_COMBAT_01_003|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Gob, go after Selen. Pudding, hold the shieldbearer. Pynn, shoot behind the shield."
- selected: "Gob, sic Selen! Pudding, hold the shieldbearer! Pynn, shoot behind the shield!"

### data/localization/story_en.json|/cues/STORY_D21_COMBAT_01_004|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Finally! Time to get fully excited!"
- selected: "Do I actually bite her?!"

### data/story/v122_main/day_21.json|/scenes/2/cues/0/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "셀렌의 지휘 표식이 켜졌습니다. 왕국군 전체 속도가 상승합니다."
- selected: "셀렌의 지휘 표식이 켜져, 왕국군 전체가 빨라집니다."

### data/story/v122_main/day_21.json|/scenes/2/cues/2/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "곱, 셀렌을 물어. 푸딩은 방패병을 붙잡고, 핀은 방패 뒤를 쏴."
- selected: "곱, 셀렌을 물어! 푸딩은 방패병을 잡고, 핀은 방패 뒤를 쏴!"

### data/story/v122_main/day_21.json|/scenes/2/cues/3/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "드디어 전부 신나도 되는 시간이네!"
- selected: "진짜 깨물어도 되는 거야?!"

### data/localization/story_zh_cn.json|/cues/STORY_D21_COMBAT_01_001|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "瑟伦的指挥标记已亮起。王国全军速度提升。"
- selected: "瑟伦的指挥标记亮了，王国军全在提速。"

### data/localization/story_zh_cn.json|/cues/STORY_D21_COMBAT_01_004|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "终于可以全力兴奋了！"
- selected: "真用嘴咬她吗？！"

### data/localization/story_en.json|/cues/STORY_D21_COMBAT_05_001|en

- status: reviewed_ok
- provenance: claude_direct
- original: "If Selen's command remains active, record retrieval will be faster too."
- selected: "As long as Selen stays in command, they'll snatch the records faster."

### data/story/v122_main/day_21.json|/scenes/6/cues/0/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "셀렌의 지휘가 남아 있다면 기록 회수도 빨라집니다."
- selected: "셀렌의 지휘가 남아 있으면 기록 회수도 빨라집니다."

### data/localization/story_zh_cn.json|/cues/STORY_D21_COMBAT_05_001|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "若瑟伦的指挥还在，记录回收也会加快。"
- selected: "只要瑟伦还在指挥，记录回收也会更快。"

### data/localization/story_zh_cn.json|/cues/STORY_D21_COMBAT_05_002|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "别拖久。先解决瑟伦。"
- selected: "别拖，先解决瑟伦。"

### data/localization/story_en.json|/cues/STORY_D22_COMBAT_04_003|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Don't pull everyone toward the facilities. Empty the front, and you open the thieves' route too."
- selected: "Don't pull everyone to the facilities! Empty the front, and you roll out a mat for the thief."

### data/story/v122_main/day_22.json|/scenes/5/cues/1/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "공병 뒤로 늦은 탐험가가 하나 더 합류합니다. 도둑은 그 다음에 보물실로 향합니다."
- selected: "공병 뒤로 늦은 탐험가가 하나 더 붙고, 도둑은 그 틈에 보물실로 갑니다."

### data/story/v122_main/day_22.json|/scenes/5/cues/3/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "발소리 가볍고 오른쪽으로 치우쳤어. 후배네. 금고까지 가기 전에 두 번 망설일 거야."
- selected: "발소리 가볍고 오른쪽으로 쏠렸어. 내 후배네. 금고 가기 전에 두 번은 망설일걸."

### data/localization/story_zh_cn.json|/cues/STORY_D22_COMBAT_04_002|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "工兵后面还会跟来一个迟到的探险者。之后，盗贼会前往宝库。"
- selected: "工兵后面又跟来个迟到的探险者，盗贼随后就奔宝库去了。"

### data/localization/story_zh_cn.json|/cues/STORY_D22_COMBAT_04_003|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "别把人全调去设施。前面空了，盗贼的路也会打开。"
- selected: "别把人全调去设施！前面一空，刚好给盗贼让路。"

### data/localization/story_zh_cn.json|/cues/STORY_D22_COMBAT_04_004|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "脚步轻，偏向右边。是个后辈。到金库前，他会犹豫两次。"
- selected: "脚步轻，还偏右，是我后辈。到金库前准得犹豫两回。"

### data/localization/story_en.json|/cues/STORY_D22_COMBAT_05_001|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Pudding, hold the line. Gob, head rearward when you've dealt with the investigator."
- selected: "Pudding, hold the line. Gob, finish the investigator and head back to the rear."

### data/localization/story_en.json|/cues/STORY_D22_COMBAT_05_004|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Thief's route is open. I'll pin them down first."
- selected: "Thief's path is open. I'll pin them down first."

### data/localization/story_en.json|/cues/STORY_D22_MANAGEMENT_001|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Trouble! I found a royal document listing our rotation times!"
- selected: "Trouble! I found a royal note with our shift schedule on it!"

### data/localization/story_en.json|/cues/STORY_D22_MANAGEMENT_002|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Let's see. 'Pudding: snack after morning patrol.' They even wrote that down?"
- selected: "Let's see. 'Pudding: snack after morning patrol.' Even my snacks are logged?"

### data/localization/story_en.json|/cues/STORY_D22_MANAGEMENT_004|en

- status: reviewed_ok
- provenance: claude_direct
- original: "It directly affects food consumption, making it a financial secret too."
- selected: "It directly drains our pantry, so it is a financial secret too."

### data/localization/story_en.json|/cues/STORY_D22_MANAGEMENT_008|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Investigator Iris is recording Watch Post blind spots alongside troop rotation times."
- selected: "Investigator Iris is logging Watch Post blind spots right alongside our shift times."

### data/localization/story_en.json|/cues/STORY_D22_MANAGEMENT_013|en

- status: reviewed_ok
- provenance: claude_direct
- original: "The investigator reads our routes; the sapper disables our facilities. Together, they open a gap for a thief to the Treasury."
- selected: "The investigator reads our routes; the sapper stops our facilities. Let them team up, and a thief slips into the Treasury."

### data/localization/story_en.json|/cues/STORY_D22_MANAGEMENT_015|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Then from today on, think connection, not rotation. When one moves, another supports the position."
- selected: "Then from today on, think connection, not shifts. When one side moves, another covers the spot."

### data/story/v122_main/day_22.json|/scenes/0/cues/12/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "조사관은 길을 읽고 공병은 시설을 멈춥니다. 둘을 붙게 두면 도둑이 보물실로 빠질 틈이 생깁니다."
- selected: "조사관은 길을 읽고 공병은 시설을 멈춥니다. 둘이 붙으면 도둑이 보물실로 빠질 틈이 생깁니다."

### data/story/v122_main/day_22.json|/scenes/0/cues/7/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "조사관 아이리스는 감시초소의 사각과 병력 교대 시간을 함께 기록하고 있습니다."
- selected: "조사관 아이리스는 감시초소의 사각과 병력 교대 시간을 함께 적고 있습니다."

### data/localization/story_zh_cn.json|/cues/STORY_D22_MANAGEMENT_001|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "不好了！我捡到了王国记录我们换防时间的文件！"
- selected: "不好了！我捡到了王国记着我们换防时间的纸条！"

### data/localization/story_zh_cn.json|/cues/STORY_D22_MANAGEMENT_004|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "它直接关系到粮食消耗，也是财政机密。"
- selected: "直接关系到口粮消耗，也是财政机密。"

### data/localization/story_zh_cn.json|/cues/STORY_D22_MANAGEMENT_008|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "调查官艾莉丝正同时记录瞭望哨的死角和部队换防时间。"
- selected: "调查官艾莉丝正把瞭望哨的死角和换防时间一块儿记下。"

### data/localization/story_zh_cn.json|/cues/STORY_D22_MANAGEMENT_015|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "那从今天起，我们不只是换防，而是衔接。一边动了，另一边就补住位置。"
- selected: "那从今天起，不是换防，而是衔接。一边动了，另一边就把位置补上。"

### data/localization/story_en.json|/cues/STORY_D22_PRECOMBAT_005|en

- status: reviewed_ok
- provenance: claude_direct
- original: "The ink consumption suggests complete domination."
- selected: "The ink bill does suggest complete domination."

### data/localization/story_en.json|/cues/STORY_D23_COMBAT_04_001|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Don't worry about your back. I'll hold your position too."
- selected: "Don't worry about your back. I'll hold your spot too."

### data/localization/story_en.json|/cues/STORY_D23_COMBAT_04_002|en

- status: reviewed_ok
- provenance: claude_direct
- original: "A thief is following as well. The promotion bonus is inside the Treasury."
- selected: "A thief is right behind them. The promotion bonus is in the Treasury."

### data/localization/story_en.json|/cues/STORY_D23_COMBAT_04_004|en

- status: reviewed_ok
- provenance: claude_direct
- original: "The fastest available method of motivation."
- selected: "Nothing motivates quite like payroll."

### data/story/v122_main/day_23.json|/scenes/5/cues/1/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "도둑도 뒤따라옵니다. 성장 축하금은 보물실 안에 있습니다."
- selected: "도둑도 뒤따라옵니다. 성장 축하금은 보물실에 모셨습니다."

### data/story/v122_main/day_23.json|/scenes/5/cues/3/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "가장 빠른 동기 부여 방법이었습니다."
- selected: "제일 빠른 동기 부여니까요."

### data/localization/story_zh_cn.json|/cues/STORY_D23_COMBAT_04_003|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "为什么放那里！"
- selected: "干嘛放那儿！"

### data/localization/story_zh_cn.json|/cues/STORY_D23_COMBAT_04_004|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "这是最快的激励方法。"
- selected: "这样激励最快。"

### data/localization/story_en.json|/cues/STORY_D23_MANAGEMENT_003|en

- status: reviewed_ok
- provenance: claude_direct
- original: "The second advantage will be excluded from the review."
- selected: "The snack advantage will be excluded from the review."

### data/localization/story_en.json|/cues/STORY_D23_MANAGEMENT_005|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Promote me, and I can hit enemies behind shields or fleeing into the distance immediately."
- selected: "Promote me, and I can hit enemies behind shields or fleeing into the distance right away."

### data/story/v122_main/day_23.json|/scenes/0/cues/2/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "두 번째 장점은 심사에서 제외하겠습니다."
- selected: "간식 항목은 승급 심사에서 빼겠습니다."

### data/localization/story_zh_cn.json|/cues/STORY_D23_MANAGEMENT_003|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "第二项优势不计入考核。"
- selected: "吃点心那条不计入考核。"

### data/localization/story_en.json|/cues/STORY_D23_PRECOMBAT_003|en

- status: reviewed_ok
- provenance: claude_direct
- original: "I'll still run if I'm not picked. Just be a little louder about my disappointment."
- selected: "I'll still run if I'm not picked. I'll just complain a little louder as I go."

### data/story/v122_main/day_23.json|/scenes/1/cues/0/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "먼저 승급한 녀석과 겹치지 않는 역할을 고를 수도 있고, 같은 역할을 더 강하게 만들 수도 있다."
- selected: "먼저 승급한 녀석과 다른 역할을 고를 수도 있고, 같은 역할을 더 강하게 만들 수도 있지."

### data/story/v122_main/day_23.json|/scenes/1/cues/2/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "나도 안 뽑혀도 뛰긴 할 거야. 조금 크게 아쉬워할 뿐이지."
- selected: "나도 안 뽑혀도 뛰긴 할 거야. 조금 크게 투덜댈 뿐이지."

### data/localization/story_zh_cn.json|/cues/STORY_D23_PRECOMBAT_001|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "可以选与第一位晋升者不同的职责，也可以把同一种职责强化得更强。"
- selected: "可以选和第一位晋升者不同的职责，也可以把同一种职责强化得更强。"

### data/localization/story_zh_cn.json|/cues/STORY_D23_PRECOMBAT_003|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "没选我，我也照样跑。就是会稍微大声点表达失望。"
- selected: "没选我，我也照样跑。就是会大声叹气罢了。"

### data/localization/story_en.json|/cues/STORY_D23_RESULT_WIN_003|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Congratulations. Now we can share the hard jobs too."
- selected: "Congrats. Now we can split the heavy lifting too."

### data/localization/story_en.json|/cues/STORY_D23_RESULT_WIN_004|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Save the impressive expression. Help clean up first."
- selected: "Save the cool pose for later. Help clean up first."

### data/localization/ui_en.json|/messages/바티: 같은 역할을 겹쳐도 되지만, 오늘 침입은 왕좌·시설·보물실을 차례로 시험합니다.|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Bati: You may double up on roles, but today's invasion tests the Throne, facilities, and Treasury in turn."
- selected: "Bati: You may double up on roles, but today's invasion hits the Throne, facilities, and Treasury in turn."

### data/localization/ui_en.json|/messages/바티: 전투 기록이 기준을 넘었습니다. 오늘부터 승급 몬스터를 총 두 명까지 운용할 수 있습니다.|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Bati: Our combat records have met the requirements. Starting today, you may field up to two promoted monsters."
- selected: "Bati: Our combat records met the mark. Starting today, you may field up to two promoted monsters in total."

### data/campaign_days.json|/day_23/management_lines/1|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "푸딩: 한 명 더 커져도 돼? 그럼 누가 앞에 서고 누가 달려갈지 먼저 정하자."
- selected: "푸딩: 한 명 더 커져도 돼? 그럼 누가 앞을 막고 누가 달려갈지 먼저 정하자."

### data/campaign_days.json|/day_23/management_lines/2|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "바티: 같은 역할을 겹쳐도 되지만, 오늘 침입은 왕좌·시설·보물실을 차례로 시험합니다."
- selected: "바티: 같은 역할을 겹쳐도 되지만, 오늘 침입은 왕좌·시설·보물실을 차례로 노립니다."

### data/localization/ui_zh_cn.json|/messages/바티: 같은 역할을 겹쳐도 되지만, 오늘 침입은 왕좌·시설·보물실을 차례로 시험합니다.|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "巴蒂：职责可以重复，但今天的入侵会依次检验王座、设施与宝库。"
- selected: "巴蒂：职责可以重叠，但今天的入侵会依次考验王座、设施与宝库。"

### data/localization/ui_zh_cn.json|/messages/바티: 전투 기록이 기준을 넘었습니다. 오늘부터 승급 몬스터를 총 두 명까지 운용할 수 있습니다.|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "巴蒂：战斗记录已达到标准。从今天起，总共可运用两名晋升魔物。"
- selected: "巴蒂：战斗记录已达标。从今天起，总共能派上两名晋升魔物。"

### data/localization/ui_zh_cn.json|/messages/푸딩: 한 명 더 커져도 돼? 그럼 누가 앞에 서고 누가 달려갈지 먼저 정하자.|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "布丁：又能有一个伙伴长大啦？那先决定谁站前面、谁去跑吧。"
- selected: "布丁：又能多一个伙伴长大？那先定好谁挡前面、谁跑腿吧。"

### data/localization/story_en.json|/cues/STORY_D24_COMBAT_04_002|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Actual responses differ from the existing map. Demon troops deliberately changed their front-line positions."
- selected: "Actual responses don't match our map. Demon troops moved their front-line spots on purpose."

### data/story/v122_main/day_24.json|/scenes/5/cues/1/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "기존 지도와 실제 대응 불일치. 마왕군이 의도적으로 전열 위치를 변경했습니다."
- selected: "지도랑 실제 대응이 다릅니다. 마왕군이 일부러 전열 위치를 바꿨습니다."

### data/localization/story_zh_cn.json|/cues/STORY_D24_COMBAT_04_002|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "现有地图与实际应对不符。魔王军有意改变了阵线位置。"
- selected: "实际应对跟旧地图对不上。魔王军故意换了阵线位置。"

### data/localization/story_en.json|/cues/STORY_D24_RESULT_WIN_001|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Advance party repelled. Every shortest-route mark on Leon's map has been invalidated."
- selected: "Advance party repelled. Every shortest-route mark on Leon's map is now useless."

### data/localization/story_en.json|/cues/STORY_D24_RESULT_WIN_003|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Give my position three stars."
- selected: "Give my spot three stars."

### data/localization/story_en.json|/cues/STORY_D24_RESULT_WIN_004|en

- status: reviewed_ok
- provenance: claude_direct
- original: "I shall bill Leon for the ink."
- selected: "I'll bill Leon for the ink."

### data/localization/story_en.json|/cues/STORY_D24_RESULT_WIN_005|en

- status: reviewed_ok
- provenance: claude_direct
- original: "I have received the revised records too. Tomorrow at noon, I formally challenge you again."
- selected: "I got the revised notes too. Tomorrow at noon, I formally challenge you again."

### data/localization/story_en.json|/cues/STORY_D24_RESULT_WIN_007|en

- status: reviewed_ok
- provenance: claude_direct
- original: "He now combines a real charge and Rallying Cry into a strategy. He is no longer a trainee who only shouts move names."
- selected: "He now links a real charge and Rallying Cry into a strategy. He's no longer a trainee who just shouts move names."

### data/localization/story_en.json|/cues/STORY_D24_RESULT_WIN_010|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Leon is no longer a comical intruder. He is a rival worthy of reaching this castle's deepest point."
- selected: "Leon is no longer a comical intruder. He's a rival worthy of reaching the end of my castle."

### data/localization/story_en.json|/cues/STORY_D24_RESULT_WIN_013|en

- status: reviewed_ok
- provenance: claude_direct
- original: "I shall record it as an emotional expression."
- selected: "I'll log it as an emotional expression."

### data/story/v122_main/day_24.json|/scenes/7/cues/2/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "내 위치에는 별 세 개 그려 줘."
- selected: "내 자리엔 별 세 개 그려 줘."

### data/story/v122_main/day_24.json|/scenes/7/cues/4/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "수정된 기록까지 받았습니다. 내일 정오, 정식으로 재도전하겠습니다."
- selected: "고친 기록까지 다 받았습니다. 내일 정오, 정식으로 재도전합니다."

### data/story/v122_main/day_24.json|/scenes/7/cues/6/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "실제 돌진과 용기의 외침을 전술로 연결합니다. 기술 이름만 외치던 견습이 아닙니다."
- selected: "실제 돌진과 용기의 외침을 전술로 엮습니다. 기술 이름만 외치던 견습이 아닙니다."

### data/story/v122_main/day_24.json|/scenes/7/cues/9/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "레온은 이제 우스운 침입자가 아니다. 내 성의 끝까지 올 자격이 있는 라이벌이다."
- selected: "레온은 이제 우스운 침입자가 아니다. 내 성의 끝까지 올 만한 라이벌이다."

### data/localization/story_zh_cn.json|/cues/STORY_D24_RESULT_WIN_001|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "先遣队击退。里昂地图上所有最短路线标记已失效。"
- selected: "先遣队击退。里昂地图上的最短路线标全废了。"

### data/localization/story_zh_cn.json|/cues/STORY_D24_RESULT_WIN_004|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "墨水费我会向里昂收取。"
- selected: "墨水费我找里昂收。"

### data/localization/story_zh_cn.json|/cues/STORY_D24_RESULT_WIN_005|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "修订后的记录，我也收到了。明天正午，我将正式再次挑战。"
- selected: "修改后的记录我也收到了。明天正午，我将正式再次挑战。"

### data/localization/story_zh_cn.json|/cues/STORY_D24_RESULT_WIN_007|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "他能把真正的冲锋和勇气呐喊衔接成战术。已不是只会喊招式名字的见习者了。"
- selected: "他能把真正的冲锋和勇气呐喊连成战术。不是光喊招名的见习了。"

### data/localization/story_zh_cn.json|/cues/STORY_D24_RESULT_WIN_010|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "里昂已不是可笑的入侵者。他是有资格走到我这座城最深处的劲敌。"
- selected: "里昂已不是可笑的入侵者，而是配走到我城最深处的劲敌。"

### data/localization/story_zh_cn.json|/cues/STORY_D24_RESULT_WIN_013|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "记录中，我会列为情感用语。"
- selected: "记录里我会写成情感用语。"

### data/story/v122_main/day_25.json|/scenes/2/cues/3/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "우리도 외치자! 다들… 더 세게 해!"
- selected: "우리도 외치자! 다들… 더 세게 쳐!"

### data/localization/story_en.json|/cues/STORY_D25_COMBAT_02_003|en

- status: reviewed_changed
- provenance: claude_direct
- original: "Don't get swept along by the cry. Separate Leon from his line."
- selected: "Don't let the cry rattle you. Cut Leon off from his line."

### data/story/v122_main/day_25.json|/scenes/3/cues/2/text_ko|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "외침에 끌려가지 마. 레온을 전열에서 떼어 놓는다."
- selected: "외침에 휘둘리지 마. 레온을 전열에서 떼어 내."

### data/localization/story_en.json|/cues/STORY_D25_COMBAT_05_001|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Leon is setting up a second charge."
- selected: "Leon's setting up a second charge!"

### data/localization/story_en.json|/cues/STORY_D25_COMBAT_05_002|en

- status: reviewed_ok
- provenance: claude_direct
- original: "An investigator follows the sapper. Do not surrender our records by focusing only on Leon."
- selected: "An investigator trails the sapper. Don't watch only Leon and hand our records over."

### data/localization/story_en.json|/cues/STORY_D25_COMBAT_05_003|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Pynn, pin Leon and close the investigator's route too. Watch all three threats separately to the end!"
- selected: "Pynn, pin Leon and block the investigator's path too. Watch all three threats separately to the end!"

### data/localization/story_en.json|/cues/STORY_D25_COMBAT_05_004|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Do not let the line spread apart."
- selected: "Do not let our line spread thin."

### data/story/v122_main/day_25.json|/scenes/6/cues/1/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "공병 뒤로 조사관도 따라붙습니다. 레온에게 시선이 쏠려 기록을 내주지 마십시오."
- selected: "공병 뒤에 조사관도 붙었습니다. 레온만 보다 기록까지 털리지 마십시오."

### data/story/v122_main/day_25.json|/scenes/6/cues/2/text_ko|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "핀은 레온을 묶으면서 조사관 길도 닫아. 마지막까지 셋을 따로 본다!"
- selected: "핀은 레온을 묶으면서 조사관 길도 닫아. 끝까지 셋 다 따로 본다!"

### data/localization/story_zh_cn.json|/cues/STORY_D25_COMBAT_05_002|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "工兵后面还跟着调查官。不要因为只看里昂，就把记录送给敌人。"
- selected: "工兵后面还跟着调查官。别光盯着里昂，把记录白白送给敌人。"

### data/localization/story_zh_cn.json|/cues/STORY_D25_COMBAT_05_003|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "皮恩，拖住里昂，也封掉调查官的路。三个威胁，分别盯到最后！"
- selected: "皮恩，拖住里昂，也封死调查官的路。三个威胁，分别盯到最后！"

### data/localization/story_en.json|/cues/STORY_D25_MANAGEMENT_003|en

- status: reviewed_changed
- provenance: claude_direct
- original: "I memorized the way. And I will not just shout move names loudly this time."
- selected: "I memorized the way. And this time I won't just shout move names."

### data/localization/story_en.json|/cues/STORY_D25_MANAGEMENT_005|en

- status: reviewed_changed
- provenance: claude_direct
- original: "Today, I actually charge after shouting."
- selected: "Today, I shout AND charge."

### data/localization/story_en.json|/cues/STORY_D25_MANAGEMENT_014|en

- status: reviewed_changed
- provenance: claude_direct
- original: "Very well. Nor will I yield ground on my way to your throne today."
- selected: "And I won't give an inch on the way to your throne."

### data/story/v122_main/day_25.json|/scenes/0/cues/0/text_ko|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "마왕, 다시 승부합시다. 이번에는 서로 준비한 전부로."
- selected: "마왕, 다시 붙어 봅시다. 이번엔 서로 가진 전부로."

### data/story/v122_main/day_25.json|/scenes/0/cues/13/text_ko|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "좋습니다. 저도 오늘은 왕좌 앞까지 천천히 물러서지 않겠습니다."
- selected: "좋습니다. 저도 오늘은 왕좌 앞까지 한 발도 안 물러섭니다."

### data/story/v122_main/day_25.json|/scenes/0/cues/2/text_ko|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "길은 외웠습니다. 그리고 지난번처럼 기술 이름만 크게 외치지도 않을 겁니다."
- selected: "길은 외웠습니다. 지난번처럼 기술 이름만 크게 외치지도 않을 겁니다."

### data/story/v122_main/day_25.json|/scenes/0/cues/3/text_ko|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "그건 조금 아쉬운데. 꽤 재미있었거든."
- selected: "그건 좀 아쉬운데. 꽤 재밌었거든."

### data/story/v122_main/day_25.json|/scenes/0/cues/4/text_ko|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "오늘은 외친 뒤에 실제로 돌진합니다."
- selected: "오늘은 외치고 진짜로 돌진합니다."

### data/story/v122_main/day_25.json|/scenes/0/cues/6/text_ko|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "레온은 선발대 뒤에 진입합니다. 돌진으로 전열을 뚫은 뒤 ‘용기의 외침’으로 후속대를 강화합니다."
- selected: "레온은 선발대 뒤로 들어옵니다. 돌진으로 전열을 뚫고 ‘용기의 외침’으로 후속대를 강화합니다."

### data/story/v122_main/day_25.json|/scenes/0/cues/8/text_ko|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "그때가 가장 확실한 집중 공격 기회입니다."
- selected: "그때가 집중 공격하기 제일 좋은 때입니다."

### data/localization/story_zh_cn.json|/cues/STORY_D25_MANAGEMENT_014|zh_CN

- status: reviewed_changed
- provenance: claude_direct
- original: "好。今天直到王座前，我也不会一步步退让。"
- selected: "好。今天到王座前，我一步也不会退。"

### data/story/v122_main/day_25.json|/scenes/1/cues/0/text_ko|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "레온이 거의 도착했습니다. 돌진 경로의 전열을 보강하십시오."
- selected: "레온이 거의 왔습니다. 돌진 길목의 전열을 보강하십시오."

### data/story/v122_main/day_25.json|/scenes/1/cues/2/text_ko|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "받아 볼게. 첫날보다 내가 얼마나 단단해졌는지 보여 줄래."
- selected: "받아 볼게. 첫날보다 얼마나 단단해졌는지 보여 줄게."

### data/localization/story_zh_cn.json|/cues/STORY_D25_PRECOMBAT_006|zh_CN

- status: reviewed_changed
- provenance: claude_direct
- original: "今天大家就会说这个。"
- selected: "今天大家老说这句。"

### data/localization/story_en.json|/cues/STORY_D25_RESULT_WIN_013|en

- status: reviewed_changed
- provenance: claude_direct
- original: "Then I won't greet you looking like the keeper of some temporary lair either."
- selected: "Then I won't greet you from some temporary lair either."

### data/localization/story_en.json|/cues/STORY_D25_RESULT_WIN_015|en

- status: reviewed_changed
- provenance: claude_direct
- original: "You'd better not fall along the way either. I can't have my rival's position sitting empty."
- selected: "You'd better not fall along the way either. I can't have my rival's seat sitting empty."

### data/story/v122_main/day_25.json|/scenes/8/cues/1/text_ko|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "첫날엔 입구에서 길을 잃었지. 많이 왔어."
- selected: "첫날엔 입구에서 길을 잃더니. 많이 컸네."

### data/story/v122_main/day_25.json|/scenes/8/cues/16/text_ko|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "왕국이 더는 이곳을 장난스러운 소굴로 분류하지 않습니다."
- selected: "왕국이 더는 이곳을 장난 소굴로 보지 않습니다."

### data/story/v122_main/day_25.json|/scenes/8/cues/7/text_ko|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "오늘은 세어 보니 한 번에 돌아왔네."
- selected: "세어 보니 오늘은 한 번에 왔네."

### data/story/v122_main/day_25.json|/scenes/8/cues/8/text_ko|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "시설 피해는 지금 계산하겠습니다. 레온, 문짝 수리비는 결과와 별도로 청구합니다."
- selected: "시설 피해는 바로 계산하겠습니다. 레온, 문짝 수리비는 승패와 별개로 청구합니다."

### data/campaign_days.json|/day_25/combat_start_lines/0|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "레온: 마왕, 다시 승부합시다. 이번에는 서로 준비한 전부로!"
- selected: "레온: 마왕, 다시 붙어 봅시다. 이번엔 서로 가진 전부로!"

### data/campaign_days.json|/day_25/combat_timed_lines/0/text|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "바티: 레온이 5초 뒤 진입합니다. 돌진 경로의 전열을 보강하십시오."
- selected: "바티: 레온이 5초 뒤 들어옵니다. 돌진 길목의 전열을 보강하십시오."

### data/campaign_days.json|/day_25/management_lines/2|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "바티: 레온은 13초에 진입합니다. 돌진 뒤 혼자 앞서 나오는 순간이 가장 확실한 집중 공격 기회입니다."
- selected: "바티: 레온은 13초에 들어옵니다. 돌진하고 혼자 앞서 나올 때가 집중 공격하기 제일 좋습니다."

### data/story/v122_main/day_26.json|/scenes/2/cues/0/text_ko|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "셀렌이 곧 진입합니다. 추격 병력을 준비하십시오."
- selected: "셀렌이 곧 들어옵니다. 추격조를 준비하십시오."

### data/story/v122_main/day_26.json|/scenes/3/cues/2/text_ko|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "오래 말고 정확히 버텨. 셀렌에게 각 열린다."
- selected: "오래 말고 정확히 버텨. 셀렌 쪽 각 나온다."

### data/localization/story_zh_cn.json|/cues/STORY_D26_COMBAT_03_001|zh_CN

- status: reviewed_changed
- provenance: claude_direct
- original: "工兵也跟来了。不要只看瑟伦，放空设施。"
- selected: "工兵也跟来了。别光看瑟伦而丢了设施。"

### data/localization/story_en.json|/cues/STORY_D26_MANAGEMENT_005|en

- status: reviewed_changed
- provenance: claude_direct
- original: "Why does your congratulations feel like a stab in the back?"
- selected: "Why do your congratulations feel like a stab in the back?"

### data/localization/story_en.json|/cues/STORY_D26_MANAGEMENT_006|en

- status: reviewed_changed
- provenance: claude_direct
- original: "The figures at the back are always more important."
- selected: "The fine print always matters more."

### data/story/v122_main/day_26.json|/scenes/0/cues/4/text_ko|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "축하를 왜 뒤에서 찌르듯이 해?"
- selected: "축하를 왜 뒤통수 치듯이 해?"

### data/story/v122_main/day_26.json|/scenes/0/cues/5/text_ko|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "늘 뒤쪽 숫자가 더 중요하기 때문입니다."
- selected: "원래 숫자는 뒤쪽이 더 중요합니다."

### data/localization/story_en.json|/cues/STORY_D26_PRECOMBAT_007|en

- status: reviewed_changed
- provenance: claude_direct
- original: "Right. Being official isn't just words on paper. It means they've prepared to face all of us."
- selected: "Right. Being official isn't just paperwork. It means they're coming ready for all of us."

### data/localization/story_en.json|/cues/STORY_D26_PRECOMBAT_012|en

- status: reviewed_changed
- provenance: claude_direct
- original: "She's truly frightening."
- selected: "She's actually scary."

### data/story/v122_main/day_26.json|/scenes/1/cues/12/text_ko|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "칼보다 점수표가 더 단단해 보여."
- selected: "칼보다 점수표가 더 무서워 보여."

### data/story/v122_main/day_26.json|/scenes/1/cues/6/text_ko|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "그래. 공식이라는 건 종이에 적힌 글자가 아니라, 저들이 우리 모두를 상대로 준비했다는 뜻이겠지."
- selected: "그래. 정식이란 건 종이 쪼가리가 아니라, 저쪽이 우리 전부를 상대로 준비해 왔다는 뜻이겠지."

### data/story/v122_main/day_26.json|/scenes/7/cues/15/text_ko|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "내일 그것을 지키면 대마왕성으로 진화합니다. 구역은 열하나, 보조 시설도 완성 단계에 들어갑니다."
- selected: "내일 그걸 지켜 내면 대마왕성이 됩니다. 구역은 열하나, 보조 시설도 완성 단계로 올라갑니다."

### data/campaign_days.json|/day_26/combat_timed_lines/0/text|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "바티: 셀렌이 5초 뒤 들어옵니다. 추격 병력을 준비하십시오."
- selected: "바티: 셀렌이 5초 뒤 들어옵니다. 추격조를 준비하십시오."

### data/localization/story_en.json|/cues/STORY_D27_COMBAT_04_003|en

- status: reviewed_changed
- provenance: claude_direct
- original: "There's another shield over here, and nobody's surprised!"
- selected: "Another shield over here! Why is nobody surprised?!"

### data/localization/story_en.json|/cues/STORY_D27_COMBAT_04_004|en

- status: reviewed_changed
- provenance: claude_direct
- original: "Because you're holding back even the time we'd spend being surprised!"
- selected: "No time for surprise. You're holding the line for all of us!"

### data/story/v122_main/day_27.json|/scenes/5/cues/2/text_ko|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "여기 방패가 하나 더 늘었는데 아무도 놀라지 않네!"
- selected: "여기 방패 하나 더 왔는데 아무도 안 놀라네!"

### data/story/v122_main/day_27.json|/scenes/6/cues/0/text_ko|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "그건 좀 멋있는 말이었다!"
- selected: "방금 그 말 좀 멋있었다!"

### data/localization/story_en.json|/cues/STORY_D27_MANAGEMENT_005|en

- status: reviewed_changed
- provenance: claude_direct
- original: "My ledger is already pounding. Very quickly whenever I look at the costs."
- selected: "My ledger already has a heartbeat. It races whenever I see the costs."

### data/localization/story_en.json|/cues/STORY_D27_PRECOMBAT_003|en

- status: reviewed_changed
- provenance: claude_direct
- original: "I pursue as soon as I see the first sapper."
- selected: "I'll chase the first sapper on sight."

### data/localization/story_en.json|/cues/STORY_D27_PRECOMBAT_005|en

- status: reviewed_changed
- provenance: claude_direct
- original: "Don't all gather after saving one spot. Today, the entire castle is the front line."
- selected: "Don't bunch up after saving one spot. Today, the entire castle is the front line."

### data/localization/story_en.json|/cues/STORY_D27_PRECOMBAT_008|en

- status: reviewed_changed
- provenance: claude_direct
- original: "Expensive is simply important translated into numbers."
- selected: "Expensive is just 'important' in numbers."

### data/story/v122_main/day_27.json|/scenes/1/cues/7/text_ko|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "비싸다는 건 중요하다는 뜻을 숫자로 번역한 겁니다."
- selected: "비싸다는 건, 중요하다는 말을 숫자로 한 겁니다."

### data/story/v122_main/day_27.json|/scenes/1/cues/8/text_ko|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "오늘만큼은 논리가 맞습니다."
- selected: "오늘만은 맞는 말입니다."

### data/localization/story_zh_cn.json|/cues/STORY_D28_COMBAT_03_001|zh_CN

- status: reviewed_changed
- provenance: claude_direct
- original: "知道。最后一天之前，还在练急停呢。"
- selected: "知道。都最后一天了，还在练急停。"

### data/localization/story_en.json|/cues/STORY_D28_COMBAT_04_001|en

- status: reviewed_changed
- provenance: claude_direct
- original: "It only contains the regulation equipment!"
- selected: "It's all regulation equipment!"

### data/story/v122_main/day_28.json|/scenes/5/cues/3/text_ko|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "두 번째 공병이 다른 시설을 선택합니다. 시설 구역과 왕좌 방어선을 함께 지키십시오."
- selected: "두 번째 공병은 다른 시설로 갑니다. 시설과 왕좌 방어선을 같이 지키십시오."

### data/localization/story_en.json|/cues/STORY_D28_MANAGEMENT_003|en

- status: reviewed_changed
- provenance: claude_direct
- original: "Sabotage sapper supplies, and the march stays on schedule. But we can definitely remove one of the final battle's two sappers."
- selected: "Sabotage sapper supplies, and the march stays on schedule. But one of their two sappers is sure to miss the final battle."

### data/story/v122_main/day_28.json|/scenes/0/cues/3/text_ko|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "넓게 늦출지, 시설 위협 하나를 정확히 지울지군."
- selected: "전체를 늦출지, 공병 하나를 확실히 지울지군."

### data/localization/story_en.json|/cues/STORY_D28_PRECOMBAT_022|en

- status: reviewed_changed
- provenance: claude_direct
- original: "A Demon Lord ordering a thief to return home. I'm starting to want to stay in this castle a long time."
- selected: "A Demon Lord ordering a thief to come home. I might end up staying a while."

### data/story/v122_main/day_28.json|/scenes/1/cues/11/text_ko|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "물자는 건드리지 않고 깃발 간격만 바꾼다. 들키지 말고 돌아올게."
- selected: "물자는 안 건드리고 깃발 간격만 바꿔 둘게. 안 들키고 돌아올게."

### data/story/v122_main/day_28.json|/scenes/1/cues/23/text_ko|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "‘조금’의 글자 수는 세 자입니다. 기억하십시오."
- selected: "‘조금’이 어디까지인지는 제가 정합니다."

### data/localization/story_en.json|/cues/STORY_D28_RESULT_WIN_009|en

- status: reviewed_changed
- provenance: claude_direct
- original: "His emotions really do have to pass through the vault first."
- selected: "Even his feelings go through the vault first."

### data/localization/story_en.json|/cues/STORY_D28_RESULT_WIN_013|en

- status: reviewed_changed
- provenance: claude_direct
- original: "No. They are leaving the last day before the siege clear to assemble the entire army."
- selected: "No. They're keeping the day before the siege free to gather their whole army."

### data/localization/story_en.json|/cues/STORY_D28_RESULT_WIN_015|en

- status: reviewed_changed
- provenance: claude_direct
- original: "Good. Tomorrow, we don't fight. Instead, we'll make sure we all know why we're standing on that final battlefield."
- selected: "Good. Tomorrow, we don't fight. We remember why we'll all stand on that final battlefield."

### data/story/v122_main/day_28.json|/scenes/8/cues/12/text_ko|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "아닙니다. 최종 공성 전 마지막 하루를 비우고 전군을 집결시키는 겁니다."
- selected: "아닙니다. 마지막 하루를 비워 두고 전군을 모으는 겁니다."

### data/localization/story_zh_cn.json|/cues/STORY_D28_RESULT_WIN_009|zh_CN

- status: reviewed_changed
- provenance: claude_direct
- original: "果然，那人的感动必须先过金库才能出来。"
- selected: "果然，他连感动都得先过金库。"

### data/localization/story_en.json|/cues/STORY_D29_MANAGEMENT_014|en

- status: reviewed_changed
- provenance: claude_direct
- original: "Normally, I'd triple the number... but today, it's a lot without exaggerating."
- selected: "Normally I'd triple it... but today, it's a lot without any help."

### data/localization/story_en.json|/cues/STORY_D29_MANAGEMENT_033|en

- status: reviewed_changed
- provenance: claude_direct
- original: "Say something like that out of nowhere, and I'll feel I have to run even faster tomorrow."
- selected: "Say stuff like that, and I'll have to run even faster tomorrow."

### data/localization/story_en.json|/cues/STORY_D29_MANAGEMENT_034|en

- status: reviewed_changed
- provenance: claude_direct
- original: "Run faster toward coming home safely."
- selected: "Then run faster on the way home."

### data/localization/story_en.json|/cues/STORY_D29_MANAGEMENT_039|en

- status: reviewed_changed
- provenance: claude_direct
- original: "With ears like that, he could provide listening support all the way to the rear."
- selected: "Ears like that could cover the whole rear line."

### data/localization/story_zh_cn.json|/cues/STORY_D29_MANAGEMENT_034|zh_CN

- status: reviewed_changed
- provenance: claude_direct
- original: "朝平安回来的方向，跑快点。"
- selected: "那就往回家的方向跑快点。"

### data/localization/story_en.json|/cues/STORY_D29_MANAGEMENT_064|en

- status: reviewed_changed
- provenance: claude_direct
- original: "Just seeing through my assessment of whether it's worth robbing."
- selected: "Just finishing my review of whether it's worth robbing."

### data/localization/story_en.json|/cues/STORY_D29_MANAGEMENT_109|en

- status: reviewed_changed
- provenance: claude_direct
- original: "In my own way, I am being as moved as possible."
- selected: "This is me being very moved."

### data/story/v122_main/day_30.json|/scenes/2/cues/0/text_ko|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "최종 공성의 선발대가 진입했습니다. 적의 목표를 확인하십시오."
- selected: "최종 공성 선발대 진입. 적이 노리는 곳을 확인하십시오."

### data/localization/story_zh_cn.json|/cues/STORY_D30_COMBAT_03_004|zh_CN

- status: reviewed_changed
- provenance: claude_direct
- original: "今天大家就会在我面前说这句话！"
- selected: "今天大家老在我面前说这句！"

### data/localization/story_en.json|/cues/STORY_D30_COMBAT_08_004|en

- status: reviewed_changed
- provenance: claude_direct
- original: "Your approach is faster than in the previous march."
- selected: "You close in faster than last time."

### data/story/v122_main/day_30.json|/scenes/9/cues/0/text_ko|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "셀렌의 강화가 켜졌습니다. 공병과 잔여 선발대의 속도가 상승합니다."
- selected: "셀렌의 강화가 켜졌습니다. 공병과 남은 선발대가 빨라집니다."

### data/story/v122_main/day_30.json|/scenes/9/cues/2/text_ko|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "오늘은 마지막 지휘 종료다!"
- selected: "오늘로 지휘 끝내 줄게!"

### data/localization/story_en.json|/cues/STORY_D30_ENDING_009|en

- status: reviewed_changed
- provenance: claude_direct
- original: "At first, we borrowed a name. Now, what we did has filled it with meaning."
- selected: "At first, we borrowed a name. Now it means what we did."

### data/localization/story_en.json|/cues/STORY_D30_ENDING_045|en

- status: reviewed_changed
- provenance: claude_direct
- original: "Even the rival's position requires a reservation?"
- selected: "Even being your rival needs a reservation?"

### data/story/v122_main/day_30.json|/scenes/12/cues/0/text_ko|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "왕국 최종 공성 종료 후 일주일이 지났습니다. 정식 위협 등록은 그대로 유지됩니다."
- selected: "최종 공성이 끝나고 일주일이 지났습니다. 정식 위협 등록은 그대로입니다."

### data/story/v122_main/day_30.json|/scenes/17/cues/1/text_ko|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "실제 돌진입니다. 푸딩 전열 충돌 준비!"
- selected: "진짜 돌진입니다. 푸딩, 충돌 대비!"

### data/localization/story_en.json|/cues/STORY_D30_PRECOMBAT_010|en

- status: reviewed_changed
- provenance: claude_direct
- original: "It means my plan to survive is firm."
- selected: "It means I fully plan to survive."

### data/localization/story_en.json|/cues/STORY_D30_PRECOMBAT_015|en

- status: reviewed_changed
- provenance: claude_direct
- original: "We know better how to stand firm in a shaking castle."
- selected: "We're experts at standing firm in a shaking castle."

### data/localization/story_zh_cn.json|/cues/STORY_D30_PRECOMBAT_015|zh_CN

- status: reviewed_changed
- provenance: claude_direct
- original: "如何在摇晃的城里站稳，我们懂得更多。"
- selected: "在摇晃的城里站稳，我们最拿手。"

### data/localization/story_en.json|/cues/STORY_D30_PRECOMBAT_029|en

- status: reviewed_changed
- provenance: claude_direct
- original: "Yourselves to the very end."
- selected: "Same as ever, all of you."

### data/story/v122_main/day_30.json|/scenes/16/cues/0/text_ko|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "레온이 거의 도착했습니다. 모든 생존 병력을 최종 결투 위치로 전환하십시오."
- selected: "레온이 거의 다 왔습니다. 남은 병력을 전부 최종 결투 위치로 옮기십시오."

### data/story/v122_main/day_30.json|/scenes/19/cues/1/text_ko|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "레온의 상처가 일부 회복됐습니다. 짧은 시간 피해도 크게 줄어듭니다."
- selected: "레온이 일부 회복했습니다. 잠시 받는 피해도 크게 줄어듭니다."

### data/localization/story_en.json|/cues/STORY_D30_PRECOMBAT_040|en

- status: reviewed_changed
- provenance: claude_direct
- original: "The cry is spreading! Separate the strengthened enemies from their line!"
- selected: "The cry is spreading! Cut the buffed enemies off from their line!"

### data/story/v122_main/day_30.json|/scenes/0/cues/10/text_ko|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "열한 구역 수리 예산 대기 중입니다. 가급적 사용하지 말아 주십시오."
- selected: "열한 구역 수리 예산은 대기 중입니다. 되도록 쓰지 말아 주십시오."

### data/story/v122_main/day_30.json|/scenes/11/cues/3/text_ko|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "열한 구역과 우리가 사라진 것은 아닙니다. 손실을 계산하고 다시 명령하십시오."
- selected: "열한 구역도 우리도 아직 그대로입니다. 손실을 따져 보고 다시 명령하십시오."

### data/localization/story_en.json|/cues/STORY_D30_RESULT_WIN_014|en

- status: reviewed_changed
- provenance: claude_direct
- original: "Hang the nameplate. Not from today, but from the first day we defended it together, this has been a true Demon Castle."
- selected: "Hang the nameplate. This has been a true Demon Castle since the first day we defended it together."

### data/v130r/story/bond_scenes.json|/scenes/63/cues/2/text|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "좋은 판금을 내 갑옷에 먼저 줬군. 다음 장은 네 등을 위한 것이다."
- selected: "제일 좋은 판금을 나한테 먼저 줬군. 다음 장은 네 등에 붙이자."

### data/v130r/story/localization_story_en.json|/documents/bond_scenes.json/scenes/64/cues/3/text|en

- status: reviewed_changed
- provenance: claude_direct
- original: "Hands can visit even without a fault. Tok-tok."
- selected: "Visit even when nothing's broken. Tok-tok."

### data/v130r/story/bond_scenes.json|/scenes/64/cues/3/text|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "고장 없어도 손이 와도 되는구나. 톡톡."
- selected: "고장 안 나도 챙겨 주는구나. 톡톡."

### data/v130r/story/localization_story_zh_cn.json|/documents/bond_scenes.json/scenes/64/cues/3/text|zh_CN

- status: reviewed_changed
- provenance: claude_direct
- original: "没坏，也可以有手来。托克托克。"
- selected: "没坏也能来擦擦。托克托克。"

### data/v130r/story/localization_story_en.json|/documents/bond_scenes.json/scenes/69/cues/2/text|en

- status: reviewed_changed
- provenance: claude_direct
- original: "The council invitation is quicker at manners than I am."
- selected: "That invitation has better manners than I do."

### data/v130r/story/bond_scenes.json|/scenes/69/cues/2/text|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "의회 초청장이 나보다 예의가 빠르군."
- selected: "초청장이 나보다 먼저 자리에 앉았군."

### data/v130r/story/bond_scenes.json|/scenes/69/cues/3/text|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "다음엔 펼치는 안내도 같이 배달할게!"
- selected: "다음엔 펴는 법도 같이 배달할게!"

### data/v130r/story/localization_story_en.json|/documents/bond_scenes.json/scenes/70/cues/1/text|en

- status: reviewed_changed
- provenance: claude_direct
- original: "Recovering it at a rival lord's mailbox must have shaken your wings."
- selected: "Fetching it from a rival lord's mailbox? Your wings must be shaking."

### data/v130r/story/localization_story_en.json|/documents/bond_scenes.json/scenes/71/cues/2/text|en

- status: reviewed_changed
- provenance: claude_direct
- original: "With Silky's abbreviation embroidery, put the recipient before the title."
- selected: "When Silky embroiders the short form, put the recipient first."

### data/v130r/story/bond_scenes.json|/scenes/71/cues/2/text|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "실키의 약칭 자수가 붙으면 직함보다 수령인을 먼저 보자."
- selected: "실키가 줄임말로 수놓아 주면, 이름 쓸 자리는 남겠지."

### data/v130r/story/bond_scenes.json|/scenes/71/cues/3/text|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "좋아! 내 직함보다 식구 이름이 우선 배달!"
- selected: "좋아! 내 직함보다 식구 이름 먼저!"

### data/v130r/story/localization_story_en.json|/documents/bond_scenes.json/scenes/19/cues/2/text|en

- status: reviewed_changed
- provenance: claude_direct
- original: "If the bridge got promoted, congratulations. Do not tighten that tie too much."
- selected: "If the bridge got promoted, congratulations. Don't tie that tie too tight."

### data/v130r/story/bond_scenes.json|/scenes/20/cues/2/text|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "팻말은 고맙다. 하지만 네가 다리가 되기 전 우리가 받치겠다."
- selected: "팻말은 고맙다. 그래도 네가 다리가 되기 전에 우리가 받친다."

### data/v130r/story/localization_story_en.json|/documents/bond_scenes.json/scenes/28/cues/3/text|en

- status: reviewed_changed
- provenance: claude_direct
- original: "After those buckets, mine too, please! Just changed the order!"
- selected: "Mine's next, please! I only changed the order!"

### data/v130r/story/bond_scenes.json|/scenes/28/cues/2/text|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "네 위 양동이보다 침대 위부터 옮긴 걸 봤다. 무서워도 용감했다."
- selected: "네 머리 위보다 침대 위 양동이부터 옮기더군. 겁나도 용감했다."

### data/v130r/story/localization_story_en.json|/documents/bond_scenes.json/scenes/35/cues/2/text|en

- status: reviewed_changed
- provenance: claude_direct
- original: "Every family room right. I can ask you for directions now."
- selected: "Every room is right. I'll ask you for directions now."

### data/v130r/story/bond_scenes.json|/scenes/41/cues/2/text|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "우리 바늘땀이 늘었군. 네가 혼자 아프게 두지 않겠다."
- selected: "우리 바늘땀이 늘었군. 혼자 아프게 두진 않겠다."

### data/v130r/story/localization_story_en.json|/documents/bond_scenes.json/scenes/57/cues/2/text|en

- status: reviewed_changed
- provenance: claude_direct
- original: "Saw you open it for us, even though you pass through."
- selected: "You walk through doors, yet you opened it for us."

### data/v130r/story/bond_scenes.json|/scenes/57/cues/2/text|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "네가 문을 통과해도 우리를 위해 열어 두는 걸 봤다."
- selected: "넌 문을 그냥 통과하면서도 우릴 위해 열어 두더군."

### data/v130r/story/bond_scenes.json|/scenes/58/cues/2/text|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "초대 마왕의 단추를 쓰레기와 구분했구나. 나도 조심히 두마."
- selected: "초대 마왕의 단추를 용케 골라냈구나. 잘 간직하마."

### data/v130r/story/bond_scenes.json|/scenes/15/cues/2/text|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "왕좌까지 하루 기다린 보람이 있다. 네 인사는 끝까지 들었다."
- selected: "하루를 기다린 보람이 있군. 네 인사, 끝까지 잘 들었다."

### data/v130r/story/bond_scenes.json|/scenes/16/cues/2/text|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "까치발이 좀 우스워도 네 흔적을 남겨두겠다."
- selected: "까치발은 좀 우습지만, 네 흔적은 남기마."

### data/v130r/story/bond_scenes.json|/scenes/60/cues/2/text|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "묘지기의 약속이었구나. 배가 고파도 안 건드리는 이유를 알았다."
- selected: "묘지기와의 약속이었구나. 배고파도 안 무는 이유가 있었군."

### data/v130r/story/bond_scenes.json|/scenes/61/cues/2/text|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "잘못된 냄새에서 스스로 돌아왔군. 내 손은 여기 있다."
- selected: "엉뚱한 냄새에서 잘 돌아왔군. 내 손은 여기 있다."

### data/v130r/story/bond_scenes.json|/scenes/25/cues/2/text|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "녹을 닦는 손이 있어도 용사는 용사다. 혼자일 필요는 없다."
- selected: "녹 닦아 주는 식구가 있어도 용사는 용사다."

### data/v130r/story/localization_story_en.json|/documents/bond_scenes.json/scenes/7/cues/2/text|en

- status: reviewed_changed
- provenance: claude_direct
- original: "Your next spell matters before the wall bill. Let us read it together."
- selected: "The spell first, the wall bill later. Let's read it together."

### data/v130r/story/localization_story_zh_cn.json|/documents/bond_scenes.json/scenes/7/cues/2/text|zh_CN

- status: reviewed_changed
- provenance: claude_direct
- original: "你的下一个咒式比墙钱优先。这次一起看。"
- selected: "先看咒式，墙钱以后再说。一起看吧。"

### data/v130r/story/localization_story_en.json|/documents/bond_scenes.json/scenes/10/cues/2/text|en

- status: reviewed_changed
- provenance: claude_direct
- original: "Your returning voice is better than a false report. Keep telling the truth."
- selected: "You coming back to tell me beats any false report. Keep telling the truth."

### data/v130r/story/bond_scenes.json|/scenes/10/cues/2/text|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "틀린 보고보다 돌아온 네 목소리가 낫다. 사실대로 계속 말해라."
- selected: "숨김없는 보고가 제일 쓸모 있다. 앞으로도 그렇게 해."

### data/v130r/story/localization_story_en.json|/documents/bond_scenes.json/scenes/30/cues/2/text|en

- status: reviewed_changed
- provenance: claude_direct
- original: "Do not put the voices that never returned under your mistakes."
- selected: "The ones who never came back are not your mistake."

### data/v130r/story/bond_scenes.json|/scenes/31/cues/2/text|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "이 작은 표시가 식구 수만큼 있군. 누구도 빠뜨리지 않았구나."
- selected: "표시가 딱 식구 수만큼이군. 한 명도 안 빠뜨렸구나."

### data/v130r/story/bond_scenes.json|/scenes/32/cues/3/text|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "안전 장비에는 은혜를 깎아 넣지 않습니다!"
- selected: "고마운 사람한텐 안전 장비 안 아낍니다!"

### data/v130r/story/localization_story_en.json|/documents/bond_scenes.json/scenes/51/cues/2/text|en

- status: reviewed_changed
- provenance: claude_direct
- original: "Calling Noknok a little moon made the trembling ease."
- selected: "Calling Noknok a little moon helped you shake less."

### data/v130r/story/localization_story_zh_cn.json|/documents/bond_scenes.json/scenes/51/cues/2/text|zh_CN

- status: reviewed_changed
- provenance: claude_direct
- original: "你叫蜡诺诺小月亮，那边也不那么抖了。"
- selected: "叫蜡诺诺小月亮后，你也不那么抖了。"

### data/v130r/story/bond_scenes.json|/scenes/0/cues/2/text|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "저 돌더미에서 손을 먼저 내민 건 나보다 너였다."
- selected: "그 돌더미에서 먼저 손 내민 건 너였다."

### data/v130r/story/localization_story_en.json|/documents/bond_scenes.json/scenes/1/cues/2/text|en

- status: reviewed_changed
- provenance: claude_direct
- original: "I will not let guarding the gate keep you from getting out too."
- selected: "Guard the gate, but make sure you get out too."

### data/v130r/story/bond_scenes.json|/scenes/2/cues/1/text|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "나누어 먹으면 전리품도 식구의 맛이 난다."
- selected: "나눠 먹으면 전리품도 집밥 맛이 나."

### data/v130r/story/localization_story_en.json|/documents/bond_scenes.json/scenes/42/cues/2/text|en

- status: reviewed_changed
- provenance: claude_direct
- original: "You watched Pudding's blanket all night. I will mind your rest."
- selected: "You sat with Pudding all night. Now I'll guard your rest."

### data/v130r/story/localization_story_en.json|/documents/bond_scenes.json/scenes/44/cues/2/text|en

- status: reviewed_changed
- provenance: claude_direct
- original: "A flower in my cloak buttonhole. Today I will show this before my boasting."
- selected: "A flower in my buttonhole. Today I'll show this off before I boast."

### data/v130r/story/localization_story_en.json|/documents/bond_scenes.json/scenes/45/cues/3/text|en

- status: reviewed_changed
- provenance: claude_direct
- original: "Planted, found somewhere to return. Kong."
- selected: "Got stuck. Found a home. Kong."

### data/v130r/story/bond_scenes.json|/scenes/45/cues/2/text|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "아무도 못 빼낸 돌이 문지기가 됐군. 이제는 네가 선택해 서는 자리다."
- selected: "못 빼낸 돌이 문지기가 됐군. 이젠 네가 골라서 선 자리다."

### data/v130r/story/localization_story_en.json|/documents/bond_scenes.json/scenes/47/cues/2/text|en

- status: reviewed_changed
- provenance: claude_direct
- original: "I will remember. Your standing there keeps the way open."
- selected: "I'll remember. You standing there keeps the way open."

### data/v130r/story/localization_story_en.json|/documents/bond_scenes.json/scenes/47/cues/3/text|en

- status: reviewed_changed
- provenance: claude_direct
- original: "Side space stays clear when you return. Kong."
- selected: "I leave room beside me for you. Kong."

### data/v130r/story/localization_story_en.json|/documents/bond_scenes.json/scenes/21/cues/2/text|en

- status: reviewed_changed
- provenance: claude_direct
- original: "Cloak dust gone. I understood that better than a face-to-face hello."
- selected: "The dust is gone. That said more than any hello."

### data/v130r/story/bond_scenes.json|/scenes/21/cues/2/text|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "망토 먼지가 사라졌다. 정면 인사보다 더 자세히 알아들었다."
- selected: "망토가 깨끗해졌군. 정면 인사보다 더 잘 알아들었다."

### data/v130r/story/localization_story_zh_cn.json|/documents/bond_scenes.json/scenes/21/cues/2/text|zh_CN

- status: reviewed_changed
- provenance: claude_direct
- original: "披风灰没了。比面对面打招呼，本王还听得明白。"
- selected: "披风的灰没了。这比打招呼说得还明白。"

### data/v130r/story/localization_story_en.json|/documents/bond_scenes.json/scenes/22/cues/2/text|en

- status: reviewed_changed
- provenance: claude_direct
- original: "You said it was all right all night. Tonight someone stays beside you too."
- selected: "You whispered 'it's okay' all night. Tonight, someone stays beside you."

### data/v130r/story/localization_story_en.json|/documents/bond_scenes.json/scenes/49/cues/2/text|en

- status: reviewed_changed
- provenance: claude_direct
- original: "The drips have good rhythm. Next time, check sleeping family's rhythm first."
- selected: "The drips have good rhythm. Next time, check if the family's asleep first."

### data/v130r/story/localization_story_zh_cn.json|/documents/bond_scenes.json/scenes/49/cues/2/text|zh_CN

- status: reviewed_changed
- provenance: claude_direct
- original: "水滴节拍好，本王知道。下次先看看睡着的家人的节拍。"
- selected: "水滴节拍好，本王知道。下次先看看家人睡没睡。"

### data/v130r/story/localization_story_en.json|/documents/day_overlays.json/scenes/2/segments/0/cues/1/text|en

- status: reviewed_changed
- provenance: claude_direct
- original: "Leave my speech uncut. I am still on the first sentence."
- selected: "Don't hem my speech. I'm still on the first sentence."

### data/v130r/story/localization_story_en.json|/documents/day_overlays.json/scenes/3/segments/1/cues/1/text|en

- status: reviewed_changed
- provenance: claude_direct
- original: "Confirm his person even if his rumors return first."
- selected: "Rumors may return first. Make sure it's really him."

### data/v130r/story/localization_story_en.json|/documents/day_overlays.json/scenes/4/segments/1/cues/1/text|en

- status: reviewed_changed
- provenance: claude_direct
- original: "Do not give directions to the vault. Reduce the source of extra work."
- selected: "Then don't point them to the vault. Less work for everyone."

### data/v130r/story/localization_story_en.json|/documents/day_overlays.json/scenes/5/segments/0/cues/1/text|en

- status: reviewed_changed
- provenance: claude_direct
- original: "I shall reject the booking and read the demand. A fair lord of queues."
- selected: "Booking rejected, demand read. I'm a fair lord of queues."

### data/v130r/story/localization_story_en.json|/documents/day_overlays.json/scenes/6/segments/1/cues/1/text|en

- status: reviewed_changed
- provenance: claude_direct
- original: "No filling expense has been approved. Rest assured on that point."
- selected: "No budget for filling it in. Rest assured."

### data/v130r/story/day_overlays.json|/scenes/7/segments/0/cues/1/text|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "느린 자리를 지키는 것도 성장이다. 네 속도까지 내 재산이다."
- selected: "느려도 네 자리는 있다. 네 속도까지 우리 재산이다."

### data/v130r/story/localization_story_en.json|/documents/day_overlays.json/scenes/7/segments/1/cues/0/text|en

- status: reviewed_changed
- provenance: claude_direct
- original: "I will check who hit the wall. Stronger still hurts."
- selected: "I'll check whoever hit the wall. Strong still hurts."

### data/v130r/story/localization_story_en.json|/documents/day_overlays.json/scenes/7/segments/1/cues/1/text|en

- status: reviewed_changed
- provenance: claude_direct
- original: "You may precede the wall repair estimate."
- selected: "You go before the wall estimate."

### data/v130r/story/localization_story_en.json|/documents/day_overlays.json/scenes/12/segments/0/cues/1/text|en

- status: reviewed_changed
- provenance: claude_direct
- original: "Good. Let them wipe shoes, not obtain entry permits."
- selected: "Good. They can wipe their feet. No entry permits."

### data/v130r/story/localization_story_en.json|/documents/day_overlays.json/scenes/15/segments/1/cues/1/text|en

- status: reviewed_changed
- provenance: claude_direct
- original: "Check your safety as well as where you send the light."
- selected: "Mind your own safety, not just where the light goes."

### data/v130r/story/localization_story_en.json|/documents/day_overlays.json/scenes/18/segments/1/cues/0/text|en

- status: reviewed_changed
- provenance: claude_direct
- original: "They want paper more than coins… thought I was bad at judging treasure."
- selected: "They want paper over coins… and I thought I was bad at treasure."

### data/v130r/story/localization_story_en.json|/documents/day_overlays.json/scenes/19/segments/0/cues/1/text|en

- status: reviewed_changed
- provenance: claude_direct
- original: "Good. Write everyone home before work complete."
- selected: "Good. Mark everyone home before 'work done.'"

### data/v130r/story/localization_story_en.json|/documents/day_overlays.json/scenes/25/segments/2/cues/1/text|en

- status: reviewed_changed
- provenance: claude_direct
- original: "Let us keep your fear of rain over official threats confidential."
- selected: "Let's keep it secret that rain scares you more than threats."

### data/v130r/story/localization_story_en.json|/documents/duo_scenes.json/scenes/1/cues/2/text|en

- status: reviewed_changed
- provenance: claude_direct
- original: "The redirected share endangers Pudding too. This is no endless wall."
- selected: "Their hits land on Pudding too. This is no endless wall."

### data/v130r/story/localization_story_en.json|/documents/duo_scenes.json/scenes/14/cues/4/text|en

- status: reviewed_changed
- provenance: claude_direct
- original: "Let us confirm no real coin budget goes into fake treasure."
- selected: "Let's confirm no real coins go into the fake treasure."

### data/v130r/story/localization_story_en.json|/documents/duo_scenes.json/scenes/7/cues/4/text|en

- status: reviewed_changed
- provenance: claude_direct
- original: "The more urgent it is, the more we hear Neurit to the end. I will remember."
- selected: "The more urgent it gets, the more we let Neurit finish. I'll remember."

### data/v130r/story/localization_story_en.json|/documents/join_scenes.json/scenes/4/cues/5/text|en

- status: reviewed_changed
- provenance: claude_direct
- original: "Here you are Beongbeong. Even a stronger bridge will not change that."
- selected: "Here, you're Beongbeong. Even a stronger bridge won't change that."

### data/v130r/story/localization_story_en.json|/documents/join_scenes.json/scenes/8/cues/5/text|en

- status: reviewed_changed
- provenance: claude_direct
- original: "Who checks how full you are when you guard the family behind me?"
- selected: "Guard the family behind me, and who cares how full you are?"

### data/v130r/story/localization_story_en.json|/documents/join_scenes.json/scenes/0/cues/3/text|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Then call me a tenant. I'll pay rent by guarding the bridge, you know."
- selected: "Then I'm a tenant. Bridge duty covers my rent, you know."

### data/v130r/story/localization_story_en.json|/documents/join_scenes.json/scenes/0/cues/7/text|en

- status: reviewed_ok
- provenance: claude_direct
- original: "Then lift your cloak, please. You are mopping my living room, you know."
- selected: "Then lift your cloak, please. You're mopping my living room, you know."

### data/v130r/story/join_scenes.json|/scenes/0/cues/0/text|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "마왕님, 오늘도 왕좌에 젖은 종이가 붙어 있습니다."
- selected: "마왕님, 왕좌에 또 젖은 종이가 접수됐습니다."

### data/v130r/story/join_scenes.json|/scenes/0/cues/3/text|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "그럼 세입자로 하죠. 월세는 다리 지키기로 내겠는데요."
- selected: "그럼 세입자 하죠. 월세는 다리 지키기로 낼 건데요."

### data/v130r/story/join_scenes.json|/scenes/0/cues/4/text|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "집세보다 먼저 확인할 것이 있습니다. 물길을 메우겠다는 왕국 공문입니다."
- selected: "월세 전에 보실 게 있습니다. 물길을 메우겠다는 왕국 공문입니다."

### data/v130r/story/join_scenes.json|/scenes/0/cues/5/text|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "제 연못에 흙을 붓겠다는 건데요. 그쪽은 세입자로도 안 받겠는데요."
- selected: "제 연못에 흙을 붓겠다뇨. 그쪽은 세입자로도 안 받는데요."

### data/v130r/story/join_scenes.json|/scenes/0/cues/6/text|ko

- status: reviewed_ok
- provenance: claude_direct
- original: "좋다! 나의 위엄 아래 연못의 물 한 방울까지 보호하겠다!"
- selected: "좋다! 내 위엄으로 연못 물 한 방울까지 지켜 주마!"

### data/v130r/story/localization_story_zh_cn.json|/documents/join_scenes.json/scenes/0/cues/3/text|zh_CN

- status: reviewed_ok
- provenance: claude_direct
- original: "那就算租客吧。租金用守桥来付，就是这么回事呢。"
- selected: "那我当租客吧，拿守桥抵房租呢。"

### data/memory_entries.json|/bond_slime_rank_3/quote|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "나누어 먹으면 전리품도 식구의 맛이 난다."
- selected: "나눠 먹으면 전리품도 집밥 맛이 나."

### data/v130r/memory_entries_new.json|/bond_stone_sentinel_rank_3/summary|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "돌콩은 한 번도 자리를 뜨지 않은 이유를 묻자, 자기가 비키면 식구들이 지나갈 길이 막힌다고 했다."
- selected: "왜 자리를 안 뜨냐고 묻자, 돌콩은 자기가 비키면 식구들 길이 막힌다고 했다."

### data/v130r/memory_entries_new.json|/bond_under_bed_shadow_rank_1/summary|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "쉿은 처음으로 마왕의 앞에서 인사하려다 실패하고, 대신 그림자 손으로 망토 먼지를 털어 주었다."
- selected: "쉿은 처음으로 마왕 앞에서 인사하려다 실패하고, 대신 그림자 손으로 망토 먼지를 털어 주었다."

### data/v130r/memory_entries_new.json|/bond_war_drummer_rank_1/summary|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "두둠의 북은 왕국 축제에서 깨져 버려졌던 것이었고, 핀이 불로 가죽을 말려 다시 소리를 살렸다."
- selected: "두둠의 북은 왕국 축제에서 깨져 버려진 것이었고, 핀이 불로 가죽을 말려 소리를 되살렸다."

### data/raid_missions.json|/d05_supply_tag/briefing_lines/0|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "실제 약탈보다 중요한 것은 누가 했는지 남기는 일입니다."
- selected: "훔치는 것보다 누가 훔쳤는지 남기는 게 중요합니다."

### data/raid_missions.json|/d05_supply_tag/success_lines/1|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "왕국 보급대가 '마왕성의 조직적 물류 공격'으로 기록할 가능성이 있습니다."
- selected: "왕국 보급대는 이걸 '마왕성의 조직적 물류 공격'으로 적을 겁니다."

### data/v130r/start_flow.json|/en/name_confirm|en

- status: reviewed_changed
- provenance: claude_direct
- original: "Lord {name}. Registered. Until the kingdom trembles, I shall keep the paperwork from getting damp and trembling first."
- selected: "Lord {name}, registration complete. One more name for the kingdom to tremble at."

### data/v130r/start_flow.json|/ko/name_confirm|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "{name} 마왕님. 등록했습니다. 왕국이 떨기 전까지는 서류부터 떨지 않게 말려 두겠습니다."
- selected: "{name} 마왕님, 등록 완료입니다. 왕국이 떨 이름이 하나 늘었군요."

### data/v130r/start_flow.json|/zh_CN/name_confirm|zh_CN

- status: reviewed_changed
- provenance: claude_direct
- original: "{name}魔王大人，登记完毕。在王国开始颤抖之前，我会先把文件晾干，免得它们先抖起来。"
- selected: "{name}魔王大人，登记完毕。王国要颤抖的名字又多了一个。"

### data/campaign_days.json|/day_8/summary|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "첫 주를 넘긴 뒤 푸딩, 고브, 핀이 다음 성장 단계의 징후를 보인다. 로로는 방어전 투입 대신 정찰 지원으로 남는다."
- selected: "첫 주를 넘긴 뒤 푸딩, 곱, 핀이 다음 성장 단계의 징후를 보인다. 로로는 방어전 투입 대신 정찰 지원으로 남는다."

### data/campaign_days.json|/day_12/summary|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "푸딩, 고브, 핀 중 한 명이 2장 첫 승급 후보가 된다. 승급은 아직 형태를 바꾸지 않고 역할과 수치만 올린다."
- selected: "푸딩, 곱, 핀 중 한 명이 2장 첫 승급 후보가 된다. 승급은 아직 형태를 바꾸지 않고 역할과 수치만 올린다."

### data/localization/ui_en.json|/messages/골딘과 바티가 Stage 02 성 심사 필요 보유 자원을 계산한다. 오늘 목표는 외형 전환이 아니라 보유 자원 확보와 보안 유지다.|en

- status: reviewed_changed
- provenance: claude_direct
- original: "Goldin and Bati calculate the Stage 02 castle required resource holdings. Today's goal is funding and security, not a visual transition."
- selected: "Goldin and Bati calculate the resources the Stage 02 review needs. Today's goal is funding and security, not a visual transition."

### data/campaign_days.json|/day_14/summary|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "골딘과 바티가 Stage 02 성 심사 필요 보유 자원을 계산한다. 오늘 목표는 외형 전환이 아니라 보유 자원 확보와 보안 유지다."
- selected: "골딘과 바티가 Stage 02 성 심사에 필요한 자원을 계산한다. 오늘 목표는 외형 전환이 아니라 자원 확보와 보안 유지다."

### data/localization/ui_zh_cn.json|/messages/골딘과 바티가 Stage 02 성 심사 필요 보유 자원을 계산한다. 오늘 목표는 외형 전환이 아니라 보유 자원 확보와 보안 유지다.|zh_CN

- status: reviewed_changed
- provenance: claude_direct
- original: "戈尔丁和巴蒂计算第02阶段城堡的审查所需持有资源。今天的目标是筹集费用并维持安保，而非切换外观。"
- selected: "戈尔丁和巴蒂计算第02阶段审查所需的资源。今天的目标是筹集费用并维持安保，而非切换外观。"

### data/campaign_days.json|/day_15/summary|ko

- status: reviewed_changed
- provenance: claude_direct
- original: "Stage 02 심사 필요 보유 자원을 마련한 뒤, 성기사 견습 셀렌이 점검표를 들고 보스 심사전에 들어온다."
- selected: "Stage 02 심사에 필요한 자원을 마련하자, 성기사 견습 셀렌이 점검표를 들고 보스 심사전에 들어온다."

??? ?? ??
