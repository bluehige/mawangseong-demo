# V131 대사 전체 적용 — 2026-10-21

**사용자 확인 대기.**

처리 3810/10508개, 장 묶음 적용 24개. Codex 대사 작성·수정 0자.
0160d 지침·좋은 예/나쁜 예·캐릭터 성격표를 그대로 사용했다. 파일럿 동결 원문을 기준으로 아르곤 응답 문자열을 직접 적용한다.

## 1. 메타데이터

- WORKSTREAM_ID: V131-DIALOGUE-FULL-ARGON-ONLY
- 목표 버전: v1.3.1, 공개 버전 메타데이터 유지.
- 브랜치: `codex/v131-text` / 기준 SHA: `4d8dd2176b1fcdc5975f2e65597161dbaaaea0b3`.
- main=origin/main=원격 main: d0e9436ff030ac2b3df330d0f4b9e6cdd0532b67 (시작 시 읽기 전용 ls-remote 대조).
- 마지막 커밋: 이 문서를 포함한 `git log -1`로 확인. 로컬 커밋만, push·병합·태그·Steam 변경 없음.

## 2. 목표와 범위

0160a 인벤토리의 스토리·캐릭터 대사·튜토리얼 문장을 장면 단위로 호출한다. 이름·화자·기술 필드·과거 원문 기록은 고정한다.
[59,114행 범위 판정](V131_DIALOGUE_FULL_SCOPE_2026-10-21.csv), [전체 대조](V131_DIALOGUE_FULL_COMPARISON_2026-10-21.csv), [요청·응답·해시 증거](V131_DIALOGUE_FULL_EVIDENCE_2026-10-21.json).

## 3. 완료한 작업·통계

| 언어 | 대상 | 처리 | 변경 | 원문 유지 | 변경률 |
|---|---:|---:|---:|---:|---:|
| ko | 3508 | 1270 | 148 | 1122 | 11.65% |
| en | 3500 | 1270 | 179 | 1091 | 14.09% |
| zh_CN | 3500 | 1270 | 190 | 1080 | 14.96% |

- 호출 311회 / 입력 7,397,067 / 출력 257,178 / thinking 0 토큰.
- 추정 비용 $17.365914. [공식 단가](https://ai.google.dev/gemini-api/docs/latest-model?hl=en) 2026-10-21 확인, 실제 청구액 아님.

## 4. 변경 파일

변경 소스·JSON 포인터·응답 출처는 전체 대조 CSV에 기록한다. 대사 외 게임 규칙·밸런스·저장 형식·이미지·오디오 변경 없음.

## 5. 그래픽 및 오디오

생성·수정 없음. SOURCE.md 해당 없음.

## 6. 검증

기계 검사 실패는 이유와 함께 최대 2회 재요청하고, 최종 실패 줄은 동결 원문을 유지한다. 응답 문자열의 UTF-8 SHA-256을 직접 대조한다.

```json
{}
```

- Review task ID: NOT_REQUESTED
- Reviewed SHA: 검증 완료 뒤 기록
- Review range: 검증 완료 뒤 기록
- Remaining P1/P2: N/A
- Final review result: IN_PROGRESS

## 7. 미해결 항목과 제한

자연스러움·위트는 아르곤 지침과 사용자 최종 확인에 따른다. 자동 검사는 문학적 품질을 보장하지 않는다.

## 8. 다음 작업

남은 장 묶음: CAST_BARK, CAST_BOND, CAST_D01, CAST_D02, CAST_D03, CAST_D04, CAST_D05, CAST_D06, CAST_D07, CAST_D08, CAST_D09, CAST_D10, CAST_D11, CAST_D12, CAST_D13, CAST_D14, CAST_D15, CAST_D16, CAST_D17, CAST_D18, CAST_D19, CAST_D20, CAST_D21, CAST_D22, CAST_D23, CAST_D24, CAST_D25, CAST_D26, CAST_D27, CAST_D28, CAST_D29, CAST_D30, CAST_DUO, CAST_FIRST, CAST_JOIN, CAST_StoryDialoguePresenter, DAY25, DAY26, DAY27, DAY28, DAY29, DAY30, EXTRA_GameRoot, EXTRA_ManagementWorkspaceUI, EXTRA_UIStandard, EXTRA_bond_events, EXTRA_council_campaign_days, EXTRA_crown_events, EXTRA_endings, EXTRA_events, EXTRA_front_day_overlays, EXTRA_memory_entries, EXTRA_memory_entries_new, EXTRA_raid_missions, EXTRA_region_events, TUTORIAL.
전체 적용 후 0121b 3언어×해상도×배율, 대화 소유권·DAY1~30 headless, 실제 EXE 6장 확인.
헤드의 별도 병합 지시 전까지 사용자 확인 대기.

## 9. 작업 트리

기존 import3개 보존·스테이징 제외. tmp/v131_text/full/ 산출물 커밋 제외. 키 값·키 해시·키 길이 기록 없음.

## 10. 장면별 대표 비교


### STORY_D01_COMBAT_TIME_01

- `STORY_D01_COMBAT_TIME_01_001` (ko)
  - 원문: 여기가 소문난 수상한 구멍인가요? 안녕하세요. 혹시 오늘 무너지실 예정인가요?
  - 아르곤: 여기가 소문난 수상한 구멍인가요? 안녕하세요. 혹시 오늘 무너지실 예정인가요?
- `STORY_D01_COMBAT_TIME_01_002` (ko)
  - 원문: 구멍이 아니다! 아직 외벽 설치 전인 마왕성이다!
  - 아르곤: 구멍이 아니다! 아직 외벽 설치 전인 마왕성이다!
- `STORY_D01_COMBAT_TIME_01_001` (en)
  - 원문: Is this the suspicious hole I've heard about? Hello! Are you scheduled to collapse today?
  - 아르곤: Is this the suspicious hole I've heard about? Hello! Are you scheduled to collapse today?

### STORY_D01_COMBAT_TIME_02

- `STORY_D01_COMBAT_TIME_02_001` (ko)
  - 원문: 침입자는 탐험가 밀로입니다. 호기심이 많고 눈치가 조금 부족합니다.
  - 아르곤: 침입자는 탐험가 밀로입니다. 호기심이 많고 눈치가 조금 부족합니다.
- `STORY_D01_COMBAT_TIME_02_002` (ko)
  - 원문: 오, 앞에는 말랑한 벽이 있고 뒤에서는 불이 날아오네요. 독특한 환영식이군요.
  - 아르곤: 오, 앞에는 말랑한 벽이 있고 뒤에서는 불이 날아오네요. 독특한 환영식이군요.
- `STORY_D01_COMBAT_TIME_02_001` (en)
  - 원문: The intruder is Milo, an explorer. Plenty of curiosity. Rather less common sense.
  - 아르곤: The intruder is Milo, an explorer. Plenty of curiosity. Rather less common sense.

### STORY_D01_COMBAT_TIME_03

- `STORY_D01_COMBAT_TIME_03_001` (ko)
  - 원문: 푸딩은 벽 아니야! 벽보다 귀엽고, 벽보다 잘 튕겨!
  - 아르곤: 푸딩은 벽 아니야! 벽보다 귀엽고, 벽보다 잘 튕겨!
- `STORY_D01_COMBAT_TIME_03_002` (ko)
  - 원문: 환영식 맞아. 선물은 화염구고, 교환과 환불은 안 돼.
  - 아르곤: 환영식 맞아. 선물은 화염구고, 교환과 환불은 안 돼.
- `STORY_D01_COMBAT_TIME_03_001` (en)
  - 원문: Pudding's not a wall! Pudding's cuter and bouncier!
  - 아르곤: Pudding's not a wall! Pudding's cuter and bouncier!

### STORY_D01_COMBAT_TIME_04

- `STORY_D01_COMBAT_TIME_04_001` (ko)
  - 원문: 잠깐만요. 조사서 제목을 ‘별일 없는 동굴’에서 ‘별일이 너무 많은 동굴’로 고칠게요!
  - 아르곤: 잠깐만요. 조사서 제목을 ‘별일 없는 동굴’에서 ‘별일이 너무 많은 동굴’로 고칠게요!
- `STORY_D01_COMBAT_TIME_04_002` (ko)
  - 원문: 마지막 단어도 고쳐라. 동굴이 아니라 마왕성이다. 별 세 개짜리로 써라!
  - 아르곤: 마지막 단어도 고쳐라. 동굴이 아니라 마왕성이다. 별 세 개짜리로 써라!
- `STORY_D01_COMBAT_TIME_04_001` (en)
  - 원문: One moment! I'm changing my report from 'Uneventful Cave' to 'Far Too Eventful Cave'!
  - 아르곤: One moment! I'm changing my report from 'Uneventful Cave' to 'Far Too Eventful Cave'!

### STORY_D01_MANAGEMENT_ENTRY

- `STORY_D01_MANAGEMENT_ENTRY_001` (ko)
  - 원문: 마왕성의 첫 회의가 열렸다. 첫 안건은 뜻밖에도 천장에서 떨어졌다.
  - 아르곤: 마왕성의 첫 회의가 열렸다. 첫 안건은 뜻밖에도 천장에서 떨어졌다.
- `STORY_D01_MANAGEMENT_ENTRY_002` (ko)
  - 원문: 크흠. 첫 회의를 시작한다. 왕국을 두려움에 떨게 할 계획부터 듣겠다!
  - 아르곤: 크흠! 첫 회의다. 왕국을 벌벌 떨게 할 계획부터 보고하라!
- `STORY_D01_MANAGEMENT_ENTRY_003` (ko)
  - 원문: 왕국보다 먼저 천장에서 물방울이 떨고 있습니다.
  - 아르곤: 왕국보다 천장 물방울이 먼저 떨고 있습니다.

### STORY_D01_PLACEMENT_FRONT

- `STORY_D01_PLACEMENT_FRONT_001` (ko)
  - 원문: 푸딩 옆이다! 곱, 말랑한 벽 옆의 안 말랑한 주먹 한다!
  - 아르곤: 푸딩 옆이다! 곱, 말랑한 벽 옆의 안 말랑한 주먹 한다!
- `STORY_D01_PLACEMENT_FRONT_002` (ko)
  - 원문: 둘이 막으면 두 배로 안 지나가!
  - 아르곤: 둘이 막으면 두 배로 안 지나가!
- `STORY_D01_PLACEMENT_FRONT_001` (en)
  - 원문: Next to Pudding! Gob be the not-squishy fist beside the squishy wall!
  - 아르곤: Next to Pudding! Gob be the not-squishy fist beside the squishy wall!

### STORY_D01_PLACEMENT_REAR

- `STORY_D01_PLACEMENT_REAR_001` (ko)
  - 원문: 핀 옆이다! 불 피한 녀석은 곱이 때린다!
  - 아르곤: 핀 옆이다! 불 피한 녀석은 곱이 때린다!
- `STORY_D01_PLACEMENT_REAR_002` (ko)
  - 원문: 좋아. 나는 굽고 넌 뒤집어. 완벽한 조리 순서야.
  - 아르곤: 좋아. 나는 굽고 넌 뒤집어. 완벽한 조리 순서야.
- `STORY_D01_PLACEMENT_REAR_001` (en)
  - 원문: Next to Pynn! Gob hit anyone who dodges the fire!
  - 아르곤: Next to Pynn! Gob hit anyone who dodges the fire!

### STORY_D01_PRECOMBAT

- `STORY_D01_PRECOMBAT_001` (ko)
  - 원문: 푸딩은 앞이 제자리입니다. 몸으로 길을 막는 데는 그곳이 가장 잘 맞습니다.
  - 아르곤: 푸딩은 앞줄이 제자리입니다. 몸으로 길을 막기엔 거기가 딱입니다.
- `STORY_D01_PRECOMBAT_002` (ko)
  - 원문: 푸딩, 잘 막아! 길도 막고, 바람도 막고, 급하면 대화도 막아!
  - 아르곤: 푸딩, 잘 막아! 길도 막고, 바람도 막고, 급하면 대화도 막아!
- `STORY_D01_PRECOMBAT_003` (ko)
  - 원문: 핀은 뒤에서 쏩니다. 앞에 세우면 적보다 우리 뒤통수가 더 위험합니다.
  - 아르곤: 핀은 뒤에서 쏩니다. 앞에 세우면 적보다 우리 뒤통수가 더 위험합니다.

### STORY_D01_RESULT_LOSS

- `STORY_D01_RESULT_LOSS_001` (ko)
  - 원문: 왕좌가 부서졌습니다. 첫날부터 부동산 소유권이 흔들리고 있습니다.
  - 아르곤: 왕좌가 부서졌습니다. 첫날부터 부동산 소유권이 흔들리고 있습니다.
- `STORY_D01_RESULT_LOSS_002` (ko)
  - 원문: 왕좌 할부도 아직 안 끝났는데!
  - 아르곤: 왕좌 할부도 아직 안 끝났는데!
- `STORY_D01_RESULT_LOSS_001` (en)
  - 원문: The throne is broken. Our claim to the property is already shaky on day one.
  - 아르곤: The throne is broken. Our claim to the property is already shaky on day one.

### STORY_D01_RESULT_WIN

- `STORY_D01_RESULT_WIN_001` (ko)
  - 원문: 이겼다! 첫날부터 승리라니, 역시 나는 타고난 마왕이군!
  - 아르곤: 이겼다! 첫날부터 이기다니, 역시 난 타고난 마왕이군!
- `STORY_D01_RESULT_WIN_002` (ko)
  - 원문: 정확히는 부하 셋이 싸웠고 마왕님은 왕좌 옆에서 크게 응원하셨습니다.
  - 아르곤: 정확히는 부하 셋이 싸웠고 마왕님은 왕좌 옆에서 크게 응원하셨습니다.
- `STORY_D01_RESULT_WIN_003` (ko)
  - 원문: 지휘관의 목소리도 전력이다. 내 목은 지금 아주 전투적으로 쉬었다.
  - 아르곤: 지휘관 목소리도 전력이다! 내 목은 지금 아주 전투적으로 쉬었다.

### STORY_D02_COMBAT_TIME_01

- `STORY_D02_COMBAT_TIME_01_001` (ko)
  - 원문: 목표는 보물 보관실. 왕좌는 무겁고 보물은 가볍거든.
  - 아르곤: 목표는 보물 보관실. 왕좌는 무겁고 보물은 가볍거든.
- `STORY_D02_COMBAT_TIME_01_002` (ko)
  - 원문: 왕좌도 값나간다! 아니, 가져가라는 뜻은 아니다!
  - 아르곤: 왕좌도 값나간다! 아니, 가져가라는 뜻은 아니다!
- `STORY_D02_COMBAT_TIME_01_001` (en)
  - 원문: The Treasury's my target. Thrones are heavy. Treasure is light.
  - 아르곤: The Treasury's my target. Thrones are heavy. Treasure is light.

### STORY_D02_COMBAT_TIME_02

- `STORY_D02_COMBAT_TIME_02_001` (ko)
  - 원문: 마왕님, 적에게 자산 목록을 설명하지 마십시오.
  - 아르곤: 마왕님, 적에게 재산 목록을 읊지 마십시오.
- `STORY_D02_COMBAT_TIME_02_002` (ko)
  - 원문: 좋은 정보 고마워. 다음 견적서에 왕좌도 넣어둘게.
  - 아르곤: 목록 잘 들었어. 다음 견적엔 왕좌도 넣어 둘게.
- `STORY_D02_COMBAT_TIME_02_001` (en)
  - 원문: My lord, please stop explaining our asset inventory to the enemy.
  - 아르곤: My lord, please stop reading our asset list to the enemy.

### STORY_D02_COMBAT_TIME_03

- `STORY_D02_COMBAT_TIME_03_001` (ko)
  - 원문: 멈춰! 곱이 아직 안 때렸다!
  - 아르곤: 멈춰! 곱이 아직 안 때렸다!
- `STORY_D02_COMBAT_TIME_03_002` (ko)
  - 원문: 도둑한테 멈추라고 해서 멈추면 그건 줄 서는 손님이지.
  - 아르곤: 도둑한테 멈추라고 해서 멈추면 그건 줄 서는 손님이지.
- `STORY_D02_COMBAT_TIME_03_001` (en)
  - 원문: Stop! Gob hasn't hit you yet!
  - 아르곤: Stop! Gob hasn't hit you yet!

### STORY_D02_COMBAT_TIME_04

- `STORY_D02_COMBAT_TIME_04_001` (ko)
  - 원문: 그럼 불로 줄을 그어줄게. 저기부터 차례대로 맞아.
  - 아르곤: 그럼 불로 줄을 그어줄게. 저기부터 차례대로 맞아.
- `STORY_D02_COMBAT_TIME_04_002` (ko)
  - 원문: 아야. 보안 점수 수정. 귀엽고 허술한데 생각보다 따끔해.
  - 아르곤: 아야. 보안 점수 수정. 귀엽고 허술한데 생각보다 따끔해.
- `STORY_D02_COMBAT_TIME_04_001` (en)
  - 원문: Then I'll draw a line with fire. Take your hits in order, starting there.
  - 아르곤: Then I'll draw a line with fire. Take your hits in order, starting there.

### STORY_D02_MANAGEMENT_ENTRY

- `STORY_D02_MANAGEMENT_ENTRY_001` (ko)
  - 원문: 보물 보관실 개방이 끝났습니다. 내용물보다 명패가 더 비싸 보이는 게 장점입니다.
  - 아르곤: 보물 보관실을 열었습니다. 알맹이보다 명패가 더 비싸 보이는 게 장점입니다.
- `STORY_D02_MANAGEMENT_ENTRY_002` (ko)
  - 원문: 보물 보관실이라니. 드디어 마왕성다운 방이 생겼군.
  - 아르곤: 보물 보관실이라니. 드디어 마왕성다운 방이 생겼군.
- `STORY_D02_MANAGEMENT_ENTRY_003` (ko)
  - 원문: 현재 보물은 금화 몇 닢, 영수증 한 묶음, 마왕님의 미납 관리비 고지서입니다.
  - 아르곤: 현재 보물은 금화 몇 닢, 영수증 한 묶음, 마왕님의 미납 관리비 고지서입니다.

### STORY_D02_PRECOMBAT

- `STORY_D02_PRECOMBAT_001` (ko)
  - 원문: 니아는 왕좌보다 보물 보관실을 먼저 노립니다. 주 경로만 지키면 놓칠 수 있습니다.
  - 아르곤: 니아는 왕좌보다 보물 보관실을 먼저 노립니다. 주 경로만 지키면 놓칠 수 있습니다.
- `STORY_D02_PRECOMBAT_002` (ko)
  - 원문: 저 금고 안에는 우리 성의 전 재산이 들어 있다.
  - 아르곤: 저 금고 안에는 우리 성의 전 재산이 들어 있다.
- `STORY_D02_PRECOMBAT_003` (ko)
  - 원문: 정확히는 전 재산과 제 존재 이유의 상당 부분입니다.
  - 아르곤: 정확히는 전 재산과 제 존재 이유의 상당 부분입니다.

### STORY_D02_RESULT_WIN

- `STORY_D02_RESULT_WIN_001` (ko)
  - 원문: 보물 손실 0. 제 심장도 놀라서 멈출 뻔했습니다.
  - 아르곤: 보물 손실 0. 제 심장도 놀라서 멈출 뻔했습니다.
- `STORY_D02_RESULT_WIN_002` (ko)
  - 원문: 보물 손실 발생! 장부 글씨가 떨립니다. 제 손은 없는데 글씨가 먼저 떨립니다!
  - 아르곤: 보물 손실 발생! 장부 글씨가 떨립니다. 제 손은 없는데 글씨가 먼저 떨립니다!
- `STORY_D02_RESULT_WIN_003` (ko)
  - 원문: 너 원래 심장 없잖아.
  - 아르곤: 너 원래 심장 없잖아.

### STORY_D03_COMBAT_BOSS_HP_25

- `STORY_D03_COMBAT_BOSS_HP_25_001` (ko)
  - 원문: 레온, 네가 견습이라도 용사라면 나도 신입이라도 마왕이다. 여기서 물러서진 않는다.
  - 아르곤: 레온, 네가 견습이라도 용사라면 나도 신입이라도 마왕이다. 여기서 물러서진 않는다.
- `STORY_D03_COMBAT_BOSS_HP_25_002` (ko)
  - 원문: 좋아. 적어도 말뿐인 마왕은 아니구나. 그럼 나도 끝까지 간다!
  - 아르곤: 좋아. 적어도 말뿐인 마왕은 아니구나. 그럼 나도 끝까지 간다!
- `STORY_D03_COMBAT_BOSS_HP_25_001` (en)
  - 원문: Leon, if an apprentice can be a hero, a newcomer can be a demon lord. I'm not backing down.
  - 아르곤: Leon, if an apprentice can be a hero, a newcomer can be a demon lord. I'm not backing down.

### STORY_D03_COMBAT_BOSS_HP_50

- `STORY_D03_COMBAT_BOSS_HP_50_001` (ko)
  - 원문: 밖에서 보니까 둘 다 직함부터 키우고 실력은 따라가는 중이네.
  - 아르곤: 밖에서 보니까 둘 다 직함부터 키우고 실력은 따라가는 중이네.
- `STORY_D03_COMBAT_BOSS_HP_50_002` (ko)
  - 원문: 함정은 용기로 돌파한다! 아야! 매뉴얼에 통증 정도는 안 적혀 있었는데!
  - 아르곤: 함정은 용기로 돌파한다! 아야! 매뉴얼에 통증 정도는 안 적혀 있었는데!
- `STORY_D03_COMBAT_BOSS_HP_50_001` (en)
  - 원문: From out here, it looks like both of you grew your titles first. Your skills are still catching up.
  - 아르곤: From out here, it looks like both of you grew your titles first. Your skills are still catching up.

### STORY_D03_COMBAT_BOSS_HP_75

- `STORY_D03_COMBAT_BOSS_HP_75_001` (ko)
  - 원문: 마왕 {{player_name}}! 나는 견습 용사 레온! 이 어둠의 소굴을 해방하겠다!
  - 아르곤: 마왕 {{player_name}}! 나는 견습 용사 레온! 이 어둠의 소굴을 해방하겠다!
- `STORY_D03_COMBAT_BOSS_HP_75_002` (ko)
  - 원문: 소굴이 아니다. 마왕성이다. 아직 작지만 호칭은 지켜라!
  - 아르곤: 소굴이 아니다. 마왕성이다. 아직 작지만 호칭은 지켜라!
- `STORY_D03_COMBAT_BOSS_HP_75_003` (ko)
  - 원문: 용사 매뉴얼에는 소굴, 동굴, 성채 등 악의 거점이라고 적혀 있다!
  - 아르곤: 용사 매뉴얼에는 소굴, 동굴, 성채 등 악의 거점이라고 적혀 있다!

### STORY_D03_MANAGEMENT_ENTRY

- `STORY_D03_MANAGEMENT_ENTRY_001` (ko)
  - 원문: 견습 용사 레온이 접근 중입니다. 초반 수련의 마지막 방어전이 될 겁니다.
  - 아르곤: 견습 용사 레온이 접근 중입니다. 초반 수련의 마지막 방어전이 될 겁니다.
- `STORY_D03_MANAGEMENT_ENTRY_002` (ko)
  - 원문: 드디어 용사인가. 바티, 내 등장 대사는 준비됐나?
  - 아르곤: 드디어 용사인가. 바티, 내 등장 대사는 준비됐나?
- `STORY_D03_MANAGEMENT_ENTRY_003` (ko)
  - 원문: 세 줄 준비했습니다. 전투 중 두 줄 반쯤 끊길 가능성도 계산했습니다.
  - 아르곤: 세 줄 준비했습니다. 전투 중 두 줄 반쯤 끊길 가능성도 계산했습니다.

### STORY_D03_PRECOMBAT

- `STORY_D03_PRECOMBAT_001` (ko)
  - 원문: 생존 우선 지침을 쓰면 위험한 부하가 회복 둥지 쪽으로 물러납니다.
  - 아르곤: 생존 우선 지침을 쓰면 위험한 부하가 회복 둥지 쪽으로 물러납니다.
- `STORY_D03_PRECOMBAT_002` (ko)
  - 원문: 후퇴는 비겁함이 아니다. 다음 허세를 오래 부리기 위한 재정비다.
  - 아르곤: 후퇴는 비겁함이 아니다. 다음 허세를 오래 부리기 위한 재정비다.
- `STORY_D03_PRECOMBAT_003` (ko)
  - 원문: 마왕님 허세는 회복 둥지 두 개로도 부족할 것 같은데.
  - 아르곤: 마왕님 허세는 회복 둥지 두 개로도 부족할 것 같은데.

### STORY_D03_RESULT_LOSS

- `STORY_D03_RESULT_LOSS_001` (ko)
  - 원문: 해냈다! 그런데 이 왕좌, 생각보다 쉽게 부서져서 조금 미안하다.
  - 아르곤: 해냈다! 그런데 이 왕좌, 생각보다 쉽게 부서져서 조금 미안하다.
- `STORY_D03_RESULT_LOSS_002` (ko)
  - 원문: 그건 내 권위와 허리 지지대를 동시에 담당하던 왕좌다!
  - 아르곤: 그건 내 권위와 허리까지 함께 받쳐 주던 왕좌다!
- `STORY_D03_RESULT_LOSS_001` (en)
  - 원문: I did it! Though I feel a bit bad. That throne broke more easily than I expected.
  - 아르곤: I did it! Though I feel a bit bad. That throne broke more easily than I expected.

### STORY_D03_RESULT_WIN

- `STORY_D03_RESULT_WIN_001` (ko)
  - 원문: 졌다. 다음엔 매뉴얼에 너희 마왕성 항목을 새로 만들어서 오겠다.
  - 아르곤: 졌다. 다음엔 매뉴얼에 너희 마왕성 항목을 새로 만들어서 오겠다.
- `STORY_D03_RESULT_WIN_002` (ko)
  - 원문: 항목명은 ‘초보 마왕이라고 방심하지 말 것’으로 해라.
  - 아르곤: 항목명은 ‘초보 마왕이라고 방심하지 말 것’으로 해라.
- `STORY_D03_RESULT_WIN_003` (ko)
  - 원문: 싫어. ‘작지만 유난히 시끄러운 마왕성’으로 할 거다.
  - 아르곤: 싫어. ‘작지만 유난히 시끄러운 마왕성’으로 할 거다.

### STORY_D04_DEFENSE_ARRIVAL

- `STORY_D04_DEFENSE_ARRIVAL_001` (ko)
  - 원문: 표지판대로 왔는데 마을이 왜 가시 복도부터 시작하죠?
  - 아르곤: 표지판대로 왔는데 마을이 왜 가시 복도부터 시작하죠?
- `STORY_D04_DEFENSE_ARRIVAL_002` (ko)
  - 원문: 우리 교통 정책의 첫 이용객이군. 만족도 조사는 전투 뒤에 받겠다!
  - 아르곤: 우리 교통 정책의 첫 이용객이군. 만족도 조사는 전투 뒤에 받겠다!
- `STORY_D04_DEFENSE_ARRIVAL_001` (en)
  - 원문: I followed the sign. Why does the village start with a Spike Corridor?
  - 아르곤: I followed the sign. Why does the village start with a Spike Corridor?

### STORY_D04_MANAGEMENT_ENTRY

- `STORY_D04_MANAGEMENT_ENTRY_001` (ko)
  - 원문: 레온을 물리친 소문이 퍼지고 있습니다. 이제 기다리기만 해서는 악명이 천천히 오릅니다.
  - 아르곤: 레온을 물리친 소문이 퍼지고 있습니다. 다만 가만히 기다려선 악명이 더디게 오릅니다.
- `STORY_D04_MANAGEMENT_ENTRY_002` (ko)
  - 원문: 그럼 우리가 찾아가는 건가? 드디어 침공이라는 단어를 쓸 때군.
  - 아르곤: 그럼 우리가 쳐들어가는 건가? 드디어 침공이란 말을 써 보는군!
- `STORY_D04_MANAGEMENT_ENTRY_003` (ko)
  - 원문: 첫 목표는 마을 외곽 표지판입니다.
  - 아르곤: 첫 목표는 마을 외곽 표지판입니다.

### STORY_D04_RAID_RESOLUTION

- `STORY_D04_RAID_RESOLUTION_001` (ko)
  - 원문: 주변에 마을 사람은 없습니다. 지금 돌리면 아무도 모릅니다.
  - 아르곤: 주변에 마을 사람은 없습니다. 지금 돌리면 아무도 모릅니다.
- `STORY_D04_RAID_RESOLUTION_002` (ko)
  - 원문: 왼쪽으로 조금만. 너무 돌리면 우리도 집에 못 돌아간다.
  - 아르곤: 왼쪽으로 조금만. 너무 돌리면 우리도 집에 못 돌아간다.
- `STORY_D04_RAID_RESOLUTION_011` (ko)
  - 원문: 훌륭하다. 오늘부터 우리 성의 편의시설은 인구 0명, 왕좌 1개다!
  - 아르곤: 훌륭하다. 오늘부터 우리 성의 편의시설은 인구 0명, 왕좌 1개다!

### STORY_D04_RAID_ROSTER

- `STORY_D04_RAID_ROSTER_001` (ko)
  - 원문: 목표는 파괴가 아니라 방향을 살짝 돌리는 겁니다. 탐험가가 우리 성 쪽으로 길을 잘못 들게 만드십시오.
  - 아르곤: 목표는 파괴가 아니라 방향을 살짝 돌리는 겁니다. 탐험가가 우리 성 쪽으로 길을 잘못 들게 만드십시오.
- `STORY_D04_RAID_ROSTER_002` (ko)
  - 원문: 내 첫 원정이 나무판자와의 싸움이라니.
  - 아르곤: 내 첫 원정이 나무판자와의 싸움이라니.
- `STORY_D04_RAID_ROSTER_011` (ko)
  - 원문: 돌리는 것까지만. 표지판 이사는 다음 원정이다.
  - 아르곤: 돌리는 것까지만. 표지판 이사는 다음 원정이다.

### STORY_D05_COMBAT_TIME_01

- `STORY_D05_COMBAT_TIME_01_001` (ko)
  - 원문: 또 이 방이에요! 아까 있던 말랑한 벽까지 그대로잖아요!
  - 아르곤: 또 이 방이에요! 아까 있던 말랑한 벽까지 그대로잖아요!
- `STORY_D05_COMBAT_TIME_01_002` (ko)
  - 원문: 푸딩 기억해? 오늘도 못 지나가!
  - 아르곤: 벽 아니야, 푸딩이 오늘도 막아!
- `STORY_D05_COMBAT_TIME_01_001` (en)
  - 원문: This room again! Even the squishy wall is exactly where it was!
  - 아르곤: This room again! Even that squishy wall is in the same spot!

### STORY_D05_COMBAT_TIME_02

- `STORY_D05_COMBAT_TIME_02_001` (ko)
  - 원문: 기억은 하는데 반가운 상황은 아닌 것 같아요!
  - 아르곤: 기억은 나는데 반가워할 분위기는 아닌데요!
- `STORY_D05_COMBAT_TIME_02_002` (ko)
  - 원문: 길 잃었으면 곱 따라와! 곱도 어디 가는지는 모른다!
  - 아르곤: 길 잃었으면 곱 따라와! 곱도 어디 가는지는 모른다!
- `STORY_D05_COMBAT_TIME_02_001` (en)
  - 원문: I remember, but I wouldn't call this a happy reunion!
  - 아르곤: I remember, but I wouldn't call this a happy reunion!

### STORY_D05_COMBAT_TIME_03

- `STORY_D05_COMBAT_TIME_03_001` (ko)
  - 원문: 곱을 따라가지 마라! 특히 우리 편도!
  - 아르곤: 곱을 따라가지 마라! 특히 우리 편도!
- `STORY_D05_COMBAT_TIME_03_002` (ko)
  - 원문: 저쪽 복도 끝에 출구 있어. 중간에 화염구가 좀 있을 뿐이야.
  - 아르곤: 저쪽 복도 끝에 출구 있어. 중간에 화염구가 좀 있을 뿐이야.
- `STORY_D05_COMBAT_TIME_03_001` (en)
  - 원문: Don't follow Gob! That especially goes for our side!
  - 아르곤: Don't follow Gob! That especially goes for our side!

### STORY_D05_COMBAT_TIME_04

- `STORY_D05_COMBAT_TIME_04_001` (ko)
  - 원문: 그건 출구가 아니라 조리 과정이잖아요!
  - 아르곤: 그건 출구가 아니라 조리 과정이잖아요!
- `STORY_D05_COMBAT_TIME_04_002` (ko)
  - 원문: 이제 알겠나. 이 성에서는 길 하나에도 이야기가 있다!
  - 아르곤: 이제 알겠나? 이 성에선 길 하나에도 레시피가 있다!
- `STORY_D05_COMBAT_TIME_04_001` (en)
  - 원문: That's not an exit. That's a cooking process!
  - 아르곤: That's not an exit. That's a cooking process!

### STORY_D05_MANAGEMENT_ENTRY

- `STORY_D05_MANAGEMENT_ENTRY_001` (ko)
  - 원문: 표지판 효과가 나타났습니다. 길 잃은 탐험가들이 평소보다 늦고 띄엄띄엄 도착합니다.
  - 아르곤: 표지판 효과가 나타났습니다. 길 잃은 탐험가들이 평소보다 늦고 띄엄띄엄 도착합니다.
- `STORY_D05_MANAGEMENT_ENTRY_002` (ko)
  - 원문: 보았느냐. 이것이 길 자체를 무기로 쓰는 고등 전술이다.
  - 아르곤: 보았느냐. 이것이 길 자체를 무기로 쓰는 고등 전술이다.
- `STORY_D05_MANAGEMENT_ENTRY_003` (ko)
  - 원문: 사실 복도 지도도 조금 틀려서 우리 정찰대도 어제 두 번 길을 잃었습니다.
  - 아르곤: 다만 복도 지도도 좀 틀려서 어제 우리 정찰대도 두 번이나 헤맸습니다.

### STORY_D05_PRECOMBAT

- `STORY_D05_PRECOMBAT_001` (ko)
  - 원문: 저기요! 이 길 아까도 지나온 것 같은데 벽의 물자국 모양만 달라요!
  - 아르곤: 저기요! 이 길 아까도 지나온 것 같은데 벽의 물자국 모양만 달라요!
- `STORY_D05_PRECOMBAT_002` (ko)
  - 원문: 우리 성의 길은 침입자의 마음을 비추는 미로다.
  - 아르곤: 우리 성의 길은 침입자의 마음을 비추는 미로다.
- `STORY_D05_PRECOMBAT_003` (ko)
  - 원문: 공사 중 복도를 잘못 연결한 결과입니다.
  - 아르곤: 공사 중 복도를 잘못 연결한 결과입니다.

### STORY_D05_RAID_RESULT

- `STORY_D05_RAID_RESULT_001` (ko)
  - 원문: 보급 상자마다 마왕성 도장을 찍었습니다. 하나는 거꾸로 찍었지만 더 수상해 보여서 그냥 뒀습니다!
  - 아르곤: 보급 상자마다 마왕성 도장을 찍었습니다. 하나는 거꾸로 찍었지만 더 수상해 보여서 그냥 뒀습니다!
- `STORY_D05_RAID_RESULT_002` (ko)
  - 원문: 왕국 측에서는 조직적 물류 공격으로 오해할 가능성이 높습니다.
  - 아르곤: 왕국 측에서는 조직적 물류 공격으로 오해할 가능성이 높습니다.
- `STORY_D05_RAID_RESULT_003` (ko)
  - 원문: 도장 하나로 조직이 생겼군. 우리보다 왕국이 우리를 높게 평가한다.
  - 아르곤: 도장 하나로 조직이 생겼군. 우리보다 왕국이 우리를 높게 평가한다.

### STORY_D05_RESULT_WIN

- `STORY_D05_RESULT_WIN_001` (ko)
  - 원문: 인정할게요. 이곳은 작은데 이상하게 다시는 오기 싫을 만큼 길어요.
  - 아르곤: 인정할게요. 이곳은 작은데 이상하게 다시는 오기 싫을 만큼 길어요.
- `STORY_D05_RESULT_WIN_002` (ko)
  - 원문: ‘작지만 길다.’ 오늘 받은 최고의 건축 평가군.
  - 아르곤: ‘작지만 길다.’ 오늘 받은 최고의 건축 평가군.
- `STORY_D05_RESULT_WIN_003` (ko)
  - 원문: 보통은 불편하다는 뜻입니다.
  - 아르곤: 보통은 불편하다는 뜻입니다.

### data/campaign_days.json#/day_5/combat_start_lines

- `9fdd572f0383b8caa8911ab6::ko` (ko)
  - 원문: 밀로: 잠깐만요. 여기가 왕좌 앞이면 방금 지나온 왕좌는 뭔가요?
  - 아르곤: 밀로: 잠깐만요. 여기가 왕좌 앞이면 방금 지나온 왕좌는 뭔가요?
- `밀로: 잠깐만요. 여기가 왕좌 앞이면 방금 지나온 왕좌는 뭔가요?` (en)
  - 원문: Milo: Wait. If we're in front of the Throne, what was that Throne we just passed?
  - 아르곤: Milo: Wait. If we're in front of the Throne, what was that Throne we just passed?
- `밀로: 잠깐만요. 여기가 왕좌 앞이면 방금 지나온 왕좌는 뭔가요?` (zh_CN)
  - 원문: 米洛：等等。如果这里是王座前，那刚才路过的王座又是什么？
  - 아르곤: 米洛：等等。如果这里是王座前，那刚才路过的王座又是什么？

### data/campaign_days.json#/day_5/management_lines

- `d1aa9d39636a2785b484ff3d::ko` (ko)
  - 원문: 바티: 오늘은 길 잃은 탐험가 비중이 높습니다. 배치를 정비하고 다음 원정도 준비하십시오.
  - 아르곤: 바티: 오늘은 길 잃은 탐험가가 많습니다. 배치를 손보고 다음 원정도 준비하십시오.
- `bf9c719452e78b659bbd18ca::ko` (ko)
  - 원문: 밀로: 이 지도에 왕좌가 세 군데나 표시되어 있는데요?
  - 아르곤: 밀로: 이 지도에 왕좌가 세 군데나 표시되어 있는데요?
- `밀로: 이 지도에 왕좌가 세 군데나 표시되어 있는데요?` (en)
  - 원문: Milo: This map has three Thrones marked on it?
  - 아르곤: Milo: This map has three Thrones marked on it?

### STORY_D06_COMBAT_01

- `STORY_D06_COMBAT_01_001` (ko)
  - 원문: 탐험가들이 앞을 열었네. 그럼 난 늘 하던 대로 비싼 쪽으로 갈게.
  - 아르곤: 탐험가들이 앞을 열었네. 그럼 난 늘 하던 대로 비싼 쪽으로 갈게.
- `STORY_D06_COMBAT_01_002` (ko)
  - 원문: 늘 하던 대로라니! 두 번째 방문으로 단골인 척하지 마라!
  - 아르곤: 늘 하던 대로라니! 두 번째 방문으로 단골인 척하지 마라!
- `STORY_D06_COMBAT_01_003` (ko)
  - 원문: 단골 할인은 없습니다! 오히려 재침입 할증이 붙습니다!
  - 아르곤: 단골 할인은 없습니다! 오히려 재침입 할증이 붙습니다!

### STORY_D06_COMBAT_02

- `STORY_D06_COMBAT_02_001` (ko)
  - 원문: 잡았다! 아니, 거의 잡았다! 아니, 지금부터 잡는다!
  - 아르곤: 잡았다! 아니, 거의 잡았다! 아니, 지금부터 잡는다!
- `STORY_D06_COMBAT_02_002` (ko)
  - 원문: 진행 상황을 실시간으로 보고하지 말고 발부터 움직여.
  - 아르곤: 입으로 생중계하지 말고 발부터 움직여.
- `STORY_D06_COMBAT_02_003` (ko)
  - 원문: 전보다 동선이 좋아졌네. 너희, 정말 배우고 있구나.
  - 아르곤: 전보다 동선이 좋아졌네. 너희, 정말 배우고 있구나.

### STORY_D06_MANAGEMENT

- `STORY_D06_MANAGEMENT_001` (ko)
  - 원문: 안녕. 예고한 대로 보안 재평가하러 왔어. 예약 손님은 문 열어 주는 거지?
  - 아르곤: 안녕. 예고한 대로 보안 재평가하러 왔어. 예약 손님은 문 열어 주는 거지?
- `STORY_D06_MANAGEMENT_002` (ko)
  - 원문: 침입 예약은 예약이 아니다. 범행 예고다.
  - 아르곤: 침입 예약은 예약이 아니다. 범행 예고다.
- `STORY_D06_MANAGEMENT_011` (ko)
  - 원문: 마케팅 부서를 없애고 싶지만 아직 만든 적도 없습니다.
  - 아르곤: 마케팅 부서를 없애고 싶지만 아직 만든 적도 없습니다.

### STORY_D06_PRECOMBAT

- `STORY_D06_PRECOMBAT_001` (ko)
  - 원문: 탐험가가 주 경로를 열고, 니아와 도둑들이 보물 보관실로 파고듭니다.
  - 아르곤: 탐험가가 주 경로를 열고, 니아와 도둑들이 보물 보관실로 파고듭니다.
- `STORY_D06_PRECOMBAT_002` (ko)
  - 원문: 푸딩은 전선을 붙잡고, 곱은 빠지는 도둑을 쫓아라. 핀은 뒤에서 빈틈을 태워라.
  - 아르곤: 푸딩은 전선을 붙잡고, 곱은 빠지는 도둑을 쫓아라. 핀은 뒤에서 빈틈을 태워라.
- `STORY_D06_PRECOMBAT_003` (ko)
  - 원문: 빈틈도 타? 그럼 다 타기 전에 곱이 때린다!
  - 아르곤: 빈틈도 타? 그럼 다 타기 전에 곱이 때린다!

### STORY_D06_RESULT_WIN

- `STORY_D06_RESULT_WIN_001` (ko)
  - 원문: 점수는 문보다 움직임을 더 많이 볼 거야. 실제로 뭘 지켰는지도 포함해서.
  - 아르곤: 점수는 문보다 움직임을 더 많이 볼 거야. 실제로 뭘 지켰는지도 포함해서.
- `STORY_D06_RESULT_WIN_002` (ko)
  - 원문: 드디어 내 마왕성이 도둑에게 교육 기관으로 인정받았군.
  - 아르곤: 드디어 내 마왕성이 도둑에게 교육 기관으로 인정받았군.
- `STORY_D06_RESULT_WIN_011` (ko)
  - 원문: 시설은 좀 손봐. 다음번엔 나 말고 더 무식하게 밀고 들어오는 애들이 올 테니까.
  - 아르곤: 시설은 좀 손봐. 다음번엔 나 말고 더 무식하게 밀고 들어오는 애들이 올 테니까.

### data/campaign_days.json#/day_6/combat_start_lines

- `7095649b741ef88c180155d7::ko` (ko)
  - 원문: 니아: 자, 보물 방 문이 잠겨 있는지부터 확인해볼까?
  - 아르곤: 니아: 자, 보물 방 문이 잠겨 있는지부터 확인해볼까?
- `니아: 자, 보물 방 문이 잠겨 있는지부터 확인해볼까?` (en)
  - 원문: Nia: Now, shall we start by checking whether the Treasury door is locked?
  - 아르곤: Nia: Now, shall we start by checking whether the Treasury door is locked?
- `니아: 자, 보물 방 문이 잠겨 있는지부터 확인해볼까?` (zh_CN)
  - 원문: 妮娅：来，先看看宝库的门有没有锁吧？
  - 아르곤: 妮娅：来，先看看宝库的门有没有锁吧？

### data/campaign_days.json#/day_6/management_lines

- `9df444191366fb04615cce34::ko` (ko)
  - 원문: 니아: 오늘의 보안 평점은 보물 방이 얼마나 빨리 비는지로 매길게.
  - 아르곤: 니아: 오늘의 보안 평점은 보물 방이 얼마나 빨리 비는지로 매길게.
- `d0c8315afdb182d9b1adf1d6::ko` (ko)
  - 원문: 골딘: 평점보다 금화 잔액이 더 중요한 지표입니다.
  - 아르곤: 골딘: 평점보다 금화 잔액이 더 중요한 지표입니다.
- `612ffca5b691d2158a156680::ko` (ko)
  - 원문: 바티: 보물 방 주변에 병력이나 감시 초소를 붙여두는 편이 좋습니다.
  - 아르곤: 바티: 보물 방 주변에 병력이나 감시 초소를 붙여두는 편이 좋습니다.

### STORY_D07_COMBAT_01

- `STORY_D07_COMBAT_01_001` (ko)
  - 원문: 탐험가가 주 경로로 들어옵니다. 도둑은 뒤늦게 보물 방으로 향합니다.
  - 아르곤: 탐험가가 주 경로로 들어옵니다. 도둑은 뒤늦게 보물 방으로 향합니다.
- `STORY_D07_COMBAT_01_002` (ko)
  - 원문: 강화한 시설을 중심으로 버텨라. 돈 들인 만큼 일을 시켜야 한다!
  - 아르곤: 강화한 시설을 중심으로 버텨라. 돈 들인 만큼 일을 시켜야 한다!
- `STORY_D07_COMBAT_01_003` (ko)
  - 원문: 훌륭한 비용 회수 정신입니다.
  - 아르곤: 훌륭한 비용 회수 정신입니다.

### STORY_D07_COMBAT_02

- `STORY_D07_COMBAT_02_001` (ko)
  - 원문: 강화한 방 튼튼하다! 곱이 벽 한 번 쳐 봐도 돼?
  - 아르곤: 강화한 방 튼튼하다! 곱이 벽 한 번 쳐 봐도 돼?
- `STORY_D07_COMBAT_02_002` (ko)
  - 원문: 적을 쳐라! 우리 시설 내구도 시험은 오늘 항목에 없다!
  - 아르곤: 적을 쳐라! 우리 시설 내구도 시험은 오늘 항목에 없다!
- `STORY_D07_COMBAT_02_003` (ko)
  - 원문: 푸딩이 앞에서 막을게. 새 방은 뒤에서 우리를 도와줘!
  - 아르곤: 푸딩이 앞에서 막을게. 새 방은 뒤에서 우리를 도와줘!

### STORY_D07_MANAGEMENT

- `STORY_D07_MANAGEMENT_001` (ko)
  - 원문: 금화 90, 마력 30이면 시설 하나를 한 단계 강화할 수 있습니다.
  - 아르곤: 금화 90, 마력 30이면 시설 하나를 한 단계 강화할 수 있습니다.
- `STORY_D07_MANAGEMENT_002` (ko)
  - 원문: 숫자가 왜 그렇게 당당하게 큰가? 조금 미안한 척이라도 해라.
  - 아르곤: 숫자가 왜 그렇게 당당하게 큰가? 조금 미안한 척이라도 해라.
- `STORY_D07_MANAGEMENT_011` (ko)
  - 원문: 도둑의 우회 동선을 더 빨리 확인할 수 있겠습니다.
  - 아르곤: 도둑의 우회 동선을 더 빨리 확인할 수 있겠습니다.

### STORY_D07_PRECOMBAT

- `STORY_D07_PRECOMBAT_001` (ko)
  - 원문: 하나만 고른다는 게 이렇게 어렵군. 다 고치면 안 되나?
  - 아르곤: 하나만 고른다는 게 이렇게 어렵군. 다 고치면 안 되나?
- `STORY_D07_PRECOMBAT_002` (ko)
  - 원문: 가능은 합니다. 미래의 마왕님께서 현재의 마왕님에게 돈을 보내 주시면 됩니다.
  - 아르곤: 되긴 합니다. 미래의 마왕님께서 지금의 마왕님께 돈을 보내 주시면요.
- `STORY_D07_PRECOMBAT_003` (ko)
  - 원문: 곱은 큰 방 좋아! 주먹 휘둘러도 벽 안 때린다!
  - 아르곤: 곱은 큰 방 좋아! 주먹 휘둘러도 벽 안 때린다!

### STORY_D07_RESULT_WIN

- `STORY_D07_RESULT_WIN_001` (ko)
  - 원문: 벽 하나 고쳤을 뿐인데 성 전체가 조금 당당해 보이는군.
  - 아르곤: 벽 하나 고쳤을 뿐인데 성 전체가 조금 당당해 보이는군.
- `STORY_D07_RESULT_WIN_002` (ko)
  - 원문: 벽이 당당한 게 아니라 무너지지 않는 겁니다. 큰 발전입니다.
  - 아르곤: 벽이 당당한 게 아니라 무너지지 않는 겁니다. 큰 발전입니다.
- `STORY_D07_RESULT_WIN_003` (ko)
  - 원문: 투자 비용은 컸지만 수리비 예상치가 내려갔습니다. 장기적으로는 이익입니다.
  - 아르곤: 목돈은 들었지만 앞으론 수리비가 줄어듭니다. 길게 보면 남는 장사죠.

### data/campaign_days.json#/day_7/combat_start_lines

- `840af88af578781497b30c4f::ko` (ko)
  - 원문: 바티: 강화한 시설의 위치가 오늘 방어 결과를 가를 겁니다.
  - 아르곤: 바티: 강화한 시설의 위치가 오늘 방어 결과를 가를 겁니다.
- `바티: 강화한 시설의 위치가 오늘 방어 결과를 가를 겁니다.` (en)
  - 원문: Bati: The location of your upgraded facility will decide today's defense.
  - 아르곤: Bati: The location of your upgraded facility will decide today's defense.
- `바티: 강화한 시설의 위치가 오늘 방어 결과를 가를 겁니다.` (zh_CN)
  - 원문: 巴蒂：强化设施的位置，将决定今天的防御结果。
  - 아르곤: 巴蒂：强化设施的位置，将决定今天的防御结果。

### data/campaign_days.json#/day_7/management_lines

- `b02708382638a25a2b567cb9::ko` (ko)
  - 원문: 골딘: 금화 90, 마력 30이면 시설 하나를 당장 강화할 수 있습니다.
  - 아르곤: 골딘: 금화 90, 마력 30이면 시설 딱 하나는 강화할 수 있습니다.
- `93f8611bb9fcf1b839310cca::ko` (ko)
  - 원문: 바티: 병영은 가장 안정적이고, 감시 초소는 도둑 대응이 빠릅니다. 회복 둥지는 긴 전투에 맞습니다.
  - 아르곤: 바티: 무난한 건 병영이고, 도둑 잡기엔 감시 초소, 오래 버티려면 회복 둥지가 딱입니다.
- `골딘: 금화 90, 마력 30이면 시설 하나를 당장 강화할 수 있습니다.` (en)
  - 원문: Goldin: With 90 gold and 30 mana, we can upgrade one facility right away.
  - 아르곤: Goldin: With 90 gold and 30 mana, our budget covers just one upgrade.

### STORY_D08_COMBAT_01

- `STORY_D08_COMBAT_01_001` (ko)
  - 원문: 오늘은 성장을 확인하는 전투입니다. 후반의 도둑 하나를 놓치지 마십시오.
  - 아르곤: 오늘은 성장을 확인하는 전투입니다. 후반의 도둑 하나를 놓치지 마십시오.
- `STORY_D08_COMBAT_01_002` (ko)
  - 원문: 푸딩, 어제보다 오래 막을게!
  - 아르곤: 푸딩, 어제보다 오래 막을게!
- `STORY_D08_COMBAT_01_003` (ko)
  - 원문: 곱도 어제보다 빨리 때릴게!
  - 아르곤: 곱도 어제보다 빨리 때릴게!

### STORY_D08_COMBAT_02

- `STORY_D08_COMBAT_02_001` (ko)
  - 원문: 성장 확인이지 성을 태우는 대회가 아니다!
  - 아르곤: 성장 확인이지 성을 태우는 대회가 아니다!
- `STORY_D08_COMBAT_02_002` (ko)
  - 원문: 후방 도둑 진입! 복도 모퉁이에서 신발 끈 묶는 중입니다!
  - 아르곤: 후방 도둑 진입! 복도 모퉁이에서 신발 끈 묶는 중입니다!
- `STORY_D08_COMBAT_02_003` (ko)
  - 원문: 기다려 줬다! 착한 도둑이다!
  - 아르곤: 기다려 줬다! 착한 도둑이다!

### STORY_D08_MANAGEMENT

- `STORY_D08_MANAGEMENT_001` (ko)
  - 원문: 마왕님, 푸딩 몸이 전보다 단단해졌어. 어제 벽에 부딪혔는데 벽이 먼저 미안하대.
  - 아르곤: 마왕님, 푸딩 몸이 전보다 단단해졌어. 어제 벽에 부딪혔는데 벽이 먼저 미안하대.
- `STORY_D08_MANAGEMENT_002` (ko)
  - 원문: 벽이 말을 했다고?
  - 아르곤: 벽이 말을 했다고?
- `STORY_D08_MANAGEMENT_003` (ko)
  - 원문: 아니. 금이 쫙 가서 그렇게 보였어.
  - 아르곤: 아니. 금이 쫙 가서 그렇게 보였어.

### STORY_D08_PRECOMBAT

- `STORY_D08_PRECOMBAT_001` (ko)
  - 원문: 내 화염구도 커졌어. 어제 시험했더니 촛불 세 개가 동시에 꺼졌지.
  - 아르곤: 내 화염구도 커졌어. 어제 시험했더니 촛불 세 개가 동시에 꺼졌지.
- `STORY_D08_PRECOMBAT_002` (ko)
  - 원문: 불을 쐈는데 촛불이 왜 꺼지지?
  - 아르곤: 불을 쐈는데 촛불이 왜 꺼지지?
- `STORY_D08_PRECOMBAT_003` (ko)
  - 원문: 폭발 바람이 좀 셌어. 천장 그을음은 원래 있던 거야.
  - 아르곤: 폭발 바람이 좀 셌어. 천장 그을음은 원래 있던 거야.

### STORY_D08_RESULT_WIN

- `STORY_D08_RESULT_WIN_001` (ko)
  - 원문: 진짜 더 오래 버텼어! 푸딩, 나중엔 입구를 혼자 꽉 막을 수 있을까?
  - 아르곤: 진짜 더 오래 버텼어! 푸딩, 나중엔 입구를 혼자 꽉 막을 수 있을까?
- `STORY_D08_RESULT_WIN_002` (ko)
  - 원문: 혼자 막을 필요는 없다. 그래도 네가 원한다면 누구보다 든든해질 거다.
  - 아르곤: 혼자 막을 필요는 없다. 그래도 네가 원한다면 누구보다 든든해질 거다.
- `STORY_D08_RESULT_WIN_003` (ko)
  - 원문: 곱은 도망가는 적 전부 잡는 곱 된다!
  - 아르곤: 곱은 도망가는 적 전부 잡는 곱 된다!

### data/campaign_days.json#/day_8/combat_start_lines

- `39aef6d0d937cabdcf026f27::ko` (ko)
  - 원문: 바티: 오늘은 성장 확인이 우선입니다. 후반 도둑 하나만 놓치지 않으면 됩니다.
  - 아르곤: 바티: 오늘은 성장 확인이 우선입니다. 후반 도둑 하나만 놓치지 않으면 됩니다.
- `바티: 오늘은 성장 확인이 우선입니다. 후반 도둑 하나만 놓치지 않으면 됩니다.` (en)
  - 원문: Bati: Today, checking growth comes first. Just don't let that one late thief slip away.
  - 아르곤: Bati: Today, checking growth comes first. Just don't let that one late thief slip away.
- `바티: 오늘은 성장 확인이 우선입니다. 후반 도둑 하나만 놓치지 않으면 됩니다.` (zh_CN)
  - 원문: 巴蒂：今天优先确认成长情况。只要别放跑后期的那名盗贼即可。
  - 아르곤: 巴蒂：今天优先确认成长情况。只要别放跑后期的那名盗贼即可。

### data/campaign_days.json#/day_8/management_lines

- `052754aef888583821d0f73b::ko` (ko)
  - 원문: 푸딩: 몸이 조금 단단해진 것 같아요. 다음엔 입구를 더 오래 막을 수 있을지도요.
  - 아르곤: 푸딩: 몸이 조금 단단해진 것 같아요. 다음엔 입구를 더 오래 막을 수 있을지도요.
- `23ea6eea9195ed866186011e::ko` (ko)
  - 원문: 고브: 그럼 난 더 빨리 따라붙으면 되지? 성장하면 도망가는 녀석부터 잡는다!
  - 아르곤: 고브: 그럼 난 더 빨리 따라붙으면 되지? 성장하면 도망가는 녀석부터 잡는다!
- `548f9710685345e64b63b3ee::ko` (ko)
  - 원문: 로로: 나는 아직 정규 방어전 투입보다 정찰이 맞아. 지도와 소문은 맡겨 둬.
  - 아르곤: 로로: 나는 아직 정규 방어전 투입보다 정찰이 맞아. 지도와 소문은 맡겨 둬.

### data/campaign_days.json#/day_8/result_lines

- `4cd7f0dcbe35c19012a6910d::ko` (ko)
  - 원문: 성장 예고: 푸딩, 고브, 핀의 다음 역할을 확인했다. (growth_preview)
  - 아르곤: 성장 예고: 푸딩, 고브, 핀의 다음 역할을 확인했다. (growth_preview)
- `4edb2e158b2198d4f682c786::ko` (ko)
  - 원문: 몬스터 운용: 로로는 방어전 배치 전까지 원정/정찰 지원으로 유지한다.
  - 아르곤: 몬스터 운용: 로로는 방어전 배치 전까지 원정/정찰 지원으로 유지한다.
- `몬스터 운용: 로로는 방어전 배치 전까지 원정~1정찰 지원으로 유지한다.` (en)
  - 원문: Monster roles: Rolo remains on expedition/scouting support until ready for defense placement.
  - 아르곤: Monster roles: Rolo remains on expedition/scouting support until ready for defense placement.

### STORY_D09_COMBAT_01

- `STORY_D09_COMBAT_01_001` (ko)
  - 원문: 전열은 푸딩이 고정하고, 후열의 핀이 화력을 보충합니다. 곱은 빈틈을 메우는군요.
  - 아르곤: 전열은 푸딩이 고정하고, 후열의 핀이 화력을 보충합니다. 곱은 빈틈을 메우는군요.
- `STORY_D09_COMBAT_01_002` (ko)
  - 원문: 전투 중에 우리 부하를 멋대로 평가하지 마라.
  - 아르곤: 전투 중에 우리 부하를 멋대로 평가하지 마라.
- `STORY_D09_COMBAT_01_003` (ko)
  - 원문: 멋대로가 아니라 관찰한 대로입니다. 세 사람의 호흡은 예상보다 좋습니다.
  - 아르곤: 멋대로가 아니라 관찰한 대로입니다. 세 사람의 호흡은 예상보다 좋습니다.

### STORY_D09_COMBAT_02

- `STORY_D09_COMBAT_02_001` (ko)
  - 원문: 적한테 칭찬받고 힘내지 마. 그래도 기록은 정확하네.
  - 아르곤: 적한테 칭찬받고 힘내지 마. 그래도 기록은 정확하네.
- `STORY_D09_COMBAT_02_002` (ko)
  - 원문: 곱 기록도 해! ‘엄청 세고 더 엄청 셈’이라고!
  - 아르곤: 곱 기록도 해! ‘엄청 세고 더 엄청 셈’이라고!
- `STORY_D09_COMBAT_02_003` (ko)
  - 원문: ‘자기평가가 과도함.’ 그렇게 적겠습니다.
  - 아르곤: ‘자기평가가 과도함.’ 그렇게 적겠습니다.

### STORY_D09_MANAGEMENT

- `STORY_D09_MANAGEMENT_001` (ko)
  - 원문: 오늘은 단순 탐험가가 아닙니다. 왕국 조사관 아이리스가 직접 옵니다.
  - 아르곤: 오늘은 단순 탐험가가 아닙니다. 왕국 조사관 아이리스가 직접 옵니다.
- `STORY_D09_MANAGEMENT_002` (ko)
  - 원문: 조사관? 세금 문제인가?
  - 아르곤: 조사관? 세금 문제인가?
- `STORY_D09_MANAGEMENT_003` (ko)
  - 원문: 그 경우에는 제가 먼저 도망가겠습니다.
  - 아르곤: 세금이면 장부 안고 제가 먼저 뜁니다.

### STORY_D09_PRECOMBAT

- `STORY_D09_PRECOMBAT_001` (ko)
  - 원문: 입구 폭, 복도 길이, 경비 교대. 예상보다 의도가 분명한 구조군요.
  - 아르곤: 입구 폭, 복도 길이, 경비 교대. 예상보다 의도가 분명한 구조군요.
- `STORY_D09_PRECOMBAT_002` (ko)
  - 원문: 당연하다. 모든 돌 하나가 내 천재적인 설계 아래 놓였다.
  - 아르곤: 당연하다! 돌멩이 하나까지 내 천재적인 설계로 놓였지.
- `STORY_D09_PRECOMBAT_003` (ko)
  - 원문: 절반은 원래 있던 동굴이고 절반은 공사 실수입니다.
  - 아르곤: 절반은 원래 있던 동굴이고 절반은 공사 실수입니다.

### STORY_D09_RESULT_WIN

- `STORY_D09_RESULT_WIN_001` (ko)
  - 원문: 단순한 우연으로 버틴 성은 아니군요. 보고서의 위험 등급을 올리겠습니다.
  - 아르곤: 단순한 우연으로 버틴 성은 아니군요. 보고서의 위험 등급을 올리겠습니다.
- `STORY_D09_RESULT_WIN_002` (ko)
  - 원문: 드디어 왕국 공문서가 내 위엄을 인정하는군.
  - 아르곤: 드디어 왕국 공문서가 내 위엄을 인정하는군.
- `STORY_D09_RESULT_WIN_003` (ko)
  - 원문: 위험 등급 상승은 축하장이 아니라 병력이 늘어난다는 뜻입니다.
  - 아르곤: 위험 등급 상승은 축하장이 아니라 병력이 늘어난다는 뜻입니다.

### data/campaign_days.json#/day_9/combat_start_lines

- `435f0a47edb7f00730e3ce95::ko` (ko)
  - 원문: 아이리스: 입구, 병영, 왕좌. 방어선의 의도가 보입니다.
  - 아르곤: 아이리스: 입구, 병영, 왕좌. 방어선의 의도가 보입니다.
- `a7fd806e09ba606c9d7249f4::ko` (ko)
  - 원문: 바티: 조사관 1명, 도둑 2명입니다. 오늘은 배치가 흐트러지면 바로 티가 납니다.
  - 아르곤: 바티: 조사관 1명, 도둑 2명입니다. 오늘은 배치가 흐트러지면 바로 티가 납니다.
- `바티: 조사관 1명, 도둑 2명입니다. 오늘은 배치가 흐트러지면 바로 티가 납니다.` (en)
  - 원문: Bati: 1 investigator and 2 thieves. Any gaps in our placements will show immediately today.
  - 아르곤: Bati: 1 investigator and 2 thieves. Any gaps in our placements will show right away today.

### data/campaign_days.json#/day_9/management_lines

- `abb03be5a514d9ac377dab0e::ko` (ko)
  - 원문: 아이리스: 이 성의 방 배치는 우연이 아니군요. 전열과 보물 방 사이의 흐름을 기록하겠습니다.
  - 아르곤: 아이리스: 이 성의 방 배치는 우연이 아니군요. 전열과 보물 방 사이의 흐름을 기록하겠습니다.
- `5502a6674e65378fbef0c67d::ko` (ko)
  - 원문: 바티: 조사관은 탐험가보다 오래 버팁니다. 주 경로에서 붙잡고 후방 도둑을 따로 처리하세요.
  - 아르곤: 바티: 조사관은 탐험가보다 오래 버팁니다. 주 경로에서 붙잡고 후방 도둑을 따로 처리하세요.
- `바티: 조사관은 탐험가보다 오래 버팁니다. 주 경로에서 붙잡고 후방 도둑을 따로 처리하세요.` (en)
  - 원문: Bati: Investigators last longer than explorers. Hold them on the main route and deal with thieves in the rear separately.
  - 아르곤: Bati: Investigators last longer than explorers. Hold them on the main route and deal with thieves in the rear separately.

### data/campaign_days.json#/day_9/result_lines

- `e91a368425c128df1c8a5f9b::ko` (ko)
  - 원문: 신규 적 확인: 왕국 조사관은 왕좌를 목표로 움직이며 탐험가보다 오래 버틴다. (investigator_class)
  - 아르곤: 신규 적 확인: 왕국 조사관은 왕좌를 목표로 움직이며 탐험가보다 오래 버틴다. (investigator_class)
- `신규 적 확인: 왕국 조사관은 왕좌를 목표로 움직이며 탐험가보다 오래 버틴다. (investigator_class)` (en)
  - 원문: New enemy identified: Kingdom Investigators move toward the Throne and last longer than explorers. (investigator_class)
  - 아르곤: New enemy identified: Kingdom Investigators move toward the Throne and last longer than explorers. (investigator_class)
- `신규 적 확인: 왕국 조사관은 왕좌를 목표로 움직이며 탐험가보다 오래 버틴다. (investigator_class)` (zh_CN)
  - 원문: 新敌人确认：王国调查官以王座为目标移动，比探险者更耐打。(investigator_class)
  - 아르곤: 新敌人确认：王国调查官以王座为目标移动，比探险者更耐打。(investigator_class)

### STORY_D10_COMBAT_01

- `STORY_D10_COMBAT_01_001` (ko)
  - 원문: 전열 유지 확인. 보물 방 대응도 전보다 빨라졌군요.
  - 아르곤: 전열 유지 확인. 보물 방 대응도 전보다 빨라졌군요.
- `STORY_D10_COMBAT_01_002` (ko)
  - 원문: 기록할 시간에 물러나라. 오늘 보고서 결론은 이미 정해졌다. ‘침입 실패’다!
  - 아르곤: 기록할 시간에 물러나라. 오늘 보고서 결론은 이미 정해졌다. ‘침입 실패’다!
- `STORY_D10_COMBAT_01_003` (ko)
  - 원문: 지난번과 같은 길, 같은 함정이라고 생각하지 마! 전부 공부하고 왔다!
  - 아르곤: 지난번과 같은 길, 같은 함정이라고 생각하지 마! 전부 공부하고 왔다!

### STORY_D10_COMBAT_02

- `STORY_D10_COMBAT_02_001` (ko)
  - 원문: 방패를 들고 왼쪽으로—아니, 오른쪽인가?
  - 아르곤: 방패를 들고 왼쪽으로—아니, 오른쪽인가?
- `STORY_D10_COMBAT_02_002` (ko)
  - 원문: 정답은 애초에 남의 성에 안 들어가는 거야.
  - 아르곤: 정답은 애초에 남의 성에 안 들어오는 거야.
- `STORY_D10_COMBAT_02_003` (ko)
  - 원문: 놀려도 소용없다! 이번엔 마왕의 왕좌 앞까지 반드시 간다!
  - 아르곤: 놀려도 소용없다! 이번엔 마왕의 왕좌 앞까지 꼭 간다!

### STORY_D10_MANAGEMENT

- `STORY_D10_MANAGEMENT_001` (ko)
  - 원문: 큰일입니다! 아니, 좋은 일일 수도 있습니다! 길드 게시판에 우리 성 이름이 올라갔습니다!
  - 아르곤: 큰일입니다! 아니, 좋은 일일 수도 있습니다! 길드 게시판에 우리 성 이름이 올라갔습니다!
- `STORY_D10_MANAGEMENT_002` (ko)
  - 원문: 드디어! 철자는 제대로 적혔나?
  - 아르곤: 드디어! 철자는 제대로 적혔나?
- `STORY_D10_MANAGEMENT_003` (ko)
  - 원문: 처음엔 한 글자 틀렸는데 제가 몰래 고쳤습니다. 글씨체가 좀 다르긴 합니다.
  - 아르곤: 한 글자가 틀려서 제가 몰래 고쳤습니다. 그 한 글자만 제 필체긴 합니다.

### STORY_D10_PRECOMBAT

- `STORY_D10_PRECOMBAT_001` (ko)
  - 원문: 레온, 새 매뉴얼은 준비했나?
  - 아르곤: 레온, 새 매뉴얼은 준비했나?
- `STORY_D10_PRECOMBAT_002` (ko)
  - 원문: 물론이다. ‘작은 마왕성 공략법’에 책갈피까지 붙였다.
  - 아르곤: 물론이다. ‘작은 마왕성 공략법’에 책갈피까지 붙였다.
- `STORY_D10_PRECOMBAT_003` (ko)
  - 원문: 제목부터 마음에 안 든다.
  - 아르곤: 제목부터 마음에 안 든다.

### STORY_D10_RESULT_WIN

- `STORY_D10_RESULT_WIN_001` (ko)
  - 원문: 또 졌네. 분명 지도를 외웠는데, 너희 움직임은 지도에 없었어.
  - 아르곤: 또 졌네. 지도는 다 외웠는데, 너희 움직임은 지도에 없었어.
- `STORY_D10_RESULT_WIN_002` (ko)
  - 원문: 성은 방으로만 서 있는 게 아니다. 안에서 움직이는 녀석들이 성을 만드는 거다.
  - 아르곤: 성은 방으로만 서는 게 아니다. 안에서 뛰는 녀석들이 성을 만드는 거지.
- `STORY_D10_RESULT_WIN_003` (ko)
  - 원문: 우리 얘기지?
  - 아르곤: 우리 얘기지?

### data/campaign_days.json#/day_10/combat_start_lines

- `9190d9caa3ed88bbc1e9abbb::ko` (ko)
  - 원문: 바티: 오늘을 넘기면 1장은 정리됩니다. 단, 전쟁은 이제 막 알려졌을 뿐입니다.
  - 아르곤: 바티: 오늘만 넘기면 1장은 끝납니다. 단, 전쟁 소문은 이제 막 퍼졌을 뿐이죠.
- `바티: 오늘을 넘기면 1장은 정리됩니다. 단, 전쟁은 이제 막 알려졌을 뿐입니다.` (en)
  - 원문: Bati: Get through today, and Chapter 1 is settled. But word of this war has only just begun to spread.
  - 아르곤: Bati: Get through today, and Chapter 1 is settled. Though word of this war is only just getting out.
- `바티: 오늘을 넘기면 1장은 정리됩니다. 단, 전쟁은 이제 막 알려졌을 뿐입니다.` (zh_CN)
  - 원문: 巴蒂：撑过今天，第1章就告一段落。不过，这场战争的消息才刚开始传开。
  - 아르곤: 巴蒂：撑过今天，第1章就算完了。不过开战的消息才刚传出去。

### data/campaign_days.json#/day_10/management_lines

- `a938dca6a532ec6bcd8472a2::ko` (ko)
  - 원문: 바티: 길드 게시판에 우리 성 이름이 올라갔습니다. 이제 우연히 찾아오는 손님이 아닙니다.
  - 아르곤: 바티: 길드 게시판에 우리 성 이름이 올라갔습니다. 이제 우연히 찾아오는 손님이 아닙니다.
- `0098f9c14eca8cc2410db4c5::ko` (ko)
  - 원문: 아이리스: 조사 보고는 제출했습니다. 다음은 공식 토벌 절차겠군요.
  - 아르곤: 아이리스: 조사 보고는 제출했습니다. 다음은 공식 토벌 절차겠군요.
- `c2ecc278ed1ed71863113123::ko` (ko)
  - 원문: 레온: 이번엔 길을 보고 들어가겠습니다. 지난번처럼 헤매지는 않아요.
  - 아르곤: 레온: 이번엔 길을 보고 들어가겠습니다. 지난번처럼 헤매지는 않아요.

### data/campaign_days.json#/day_10/result_lines

- `d39a014713f8fde9a9fa73a0::ko` (ko)
  - 원문: 1장 클리어: 마왕성의 이름이 길드 게시판에 올랐다. (chapter_one_clear)
  - 아르곤: 1장 클리어: 마왕성의 이름이 길드 게시판에 올랐다. (chapter_one_clear)
- `ef4f12a73f3ce7ca86a52ce2::ko` (ko)
  - 원문: 다음 장 준비: 왕국은 성의 구조와 몬스터 성장을 의식하기 시작했다.
  - 아르곤: 다음 장 준비: 왕국은 성의 구조와 몬스터 성장을 의식하기 시작했다.
- `1장 클리어: 마왕성의 이름이 길드 게시판에 올랐다. (chapter_one_clear)` (en)
  - 원문: Chapter 1 cleared: The Demon Castle's name appeared on the guild board. (chapter_one_clear)
  - 아르곤: Chapter 1 cleared: The Demon Castle's name appeared on the guild board. (chapter_one_clear)

### STORY_D11_COMBAT_01

- `STORY_D11_COMBAT_01_001` (ko)
  - 원문: 입구는 협소함. 슬라임 한 마리가 통로 대부분을 차지함.
  - 아르곤: 입구는 협소함. 슬라임 한 마리가 통로 대부분을 차지함.
- `STORY_D11_COMBAT_01_002` (ko)
  - 원문: 대부분이라뇨. 저 요즘 조금 빠졌거든요.
  - 아르곤: 대부분이라뇨. 저 요즘 조금 빠졌거든요.
- `STORY_D11_COMBAT_01_003` (ko)
  - 원문: 어디가?
  - 아르곤: 어디가?

### STORY_D11_COMBAT_02

- `STORY_D11_COMBAT_02_001` (ko)
  - 원문: 잡담 그만! 보라색 후드 둘이 금고 쪽으로 빠진다!
  - 아르곤: 잡담 그만! 보라색 후드 둘이 금고 쪽으로 빠진다!
- `STORY_D11_COMBAT_02_002` (ko)
  - 원문: 경고문에는 가시 복도 얘기 없었잖아!
  - 아르곤: 경고문에는 가시 복도 얘기 없었잖아!
- `STORY_D11_COMBAT_02_003` (ko)
  - 원문: 경고문은 왕국이 썼는데 왜 나한테 따져?
  - 아르곤: 경고문은 왕국이 썼는데 왜 나한테 따져?

### STORY_D11_COMBAT_03

- `STORY_D11_COMBAT_03_001` (ko)
  - 원문: ‘즉시’가 아닙니다. 조금 더 즉시 움직여 주십시오!
  - 아르곤: ‘즉시’가 아닙니다. 조금 더 즉시 움직여 주십시오!
- `STORY_D11_COMBAT_03_002` (ko)
  - 원문: 걱정 마! 저 후드가 자기 집 문처럼 느껴질 때까지 따라간다!
  - 아르곤: 걱정 마! 저 후드가 자기 집 문처럼 느껴질 때까지 따라간다!
- `STORY_D11_COMBAT_03_003` (ko)
  - 원문: 다음 무리는 없어. 지금 들어온 도둑만 막으면 돼.
  - 아르곤: 다음 무리는 없어. 지금 들어온 도둑만 막으면 돼.

### STORY_D11_MANAGEMENT

- `STORY_D11_MANAGEMENT_001` (ko)
  - 원문: 마왕님, 축하드립니다. 왕국에서 편지가 왔습니다.
  - 아르곤: 마왕님, 축하드립니다. 왕국에서 편지가 왔습니다.
- `STORY_D11_MANAGEMENT_002` (ko)
  - 원문: 드디어 조공인가?
  - 아르곤: 드디어 조공인가?
- `STORY_D11_MANAGEMENT_011` (ko)
  - 원문: 아무튼 왕국이 직접 경고할 정도면 이제 우리도 꽤 유명해졌다는 뜻이지.
  - 아르곤: 아무튼 왕국이 직접 경고할 정도면 이제 우리도 꽤 유명해졌다는 뜻이지.

### STORY_D11_PRECOMBAT

- `STORY_D11_PRECOMBAT_001` (ko)
  - 원문: 경고문 사본이 길드 게시판 세 군데에 더 붙었어. 이번에는 탐험가만 오는 게 아니야.
  - 아르곤: 경고문 사본이 길드 게시판 세 군데에 더 붙었어. 이번에는 탐험가만 오는 게 아니야.
- `STORY_D11_PRECOMBAT_002` (ko)
  - 원문: 조사관이 입구, 병영, 보물 방을 차례로 확인할 겁니다. 뒤에는 도둑도 따라옵니다.
  - 아르곤: 조사관이 입구, 병영, 보물 방을 차례로 확인할 겁니다. 뒤에는 도둑도 따라옵니다.
- `STORY_D11_PRECOMBAT_011` (ko)
  - 원문: 그 말, 오늘은 꽤 믿음직스럽다.
  - 아르곤: 그 말, 오늘은 꽤 믿음직스럽다.

### STORY_D11_RESULT_WIN

- `STORY_D11_RESULT_WIN_001` (ko)
  - 원문: 확인 종료. 해당 장소를 ‘단순 동굴’에서 ‘공식 위협 후보’로 재분류합니다.
  - 아르곤: 확인 종료. 해당 장소를 ‘단순 동굴’에서 ‘공식 위협 후보’로 재분류합니다.
- `STORY_D11_RESULT_WIN_002` (ko)
  - 원문: 이겼는데 왜 등급이 올라갈수록 기분이 나쁘지?
  - 아르곤: 이겼는데 왜 등급이 오를수록 기분이 나쁘지?
- `STORY_D11_RESULT_WIN_011` (ko)
  - 원문: 너는 글자를 먼저 배워.
  - 아르곤: 너는 글자를 먼저 배워.

### data/campaign_days.json#/day_11/combat_start_lines

- `775630e8c7d95150bf01482d::ko` (ko)
  - 원문: 아이리스: 경고문 이후 첫 확인입니다. 입구, 병영, 보물 방 순서로 기록하겠습니다.
  - 아르곤: 아이리스: 경고문 이후 첫 확인입니다. 입구, 병영, 보물 방 순서로 기록하겠습니다.
- `아이리스: 경고문 이후 첫 확인입니다. 입구, 병영, 보물 방 순서로 기록하겠습니다.` (en)
  - 원문: Iris: First inspection after the warning. I'll document the entrance, Barracks, and Treasury, in that order.
  - 아르곤: Iris: First inspection after the warning. I'll document the entrance, Barracks, and Treasury, in that order.
- `아이리스: 경고문 이후 첫 확인입니다. 입구, 병영, 보물 방 순서로 기록하겠습니다.` (zh_CN)
  - 원문: 艾莉丝：警告书发出后的首次检查。我会依次记录入口、兵营和宝库。
  - 아르곤: 艾莉丝：警告书发出后的首次检查。我会依次记录入口、兵营和宝库。

### data/campaign_days.json#/day_11/management_lines

- `b2c4224c9fb0a2fe1016afa3::ko` (ko)
  - 원문: 바티: 왕국 경고문입니다. 표현은 점잖지만, 내용은 토벌 준비가 시작됐다는 뜻입니다.
  - 아르곤: 바티: 왕국 경고문입니다. 표현은 점잖지만, 내용은 토벌 준비가 시작됐다는 뜻입니다.
- `b4fadf83bfdc3ec9b3952c17::ko` (ko)
  - 원문: 로로: 게시판 뒤쪽에 경고문 사본이 붙었어. 정찰은 내가 계속 돌게. 방어전은 아직 무리야.
  - 아르곤: 로로: 게시판 뒤쪽에 경고문 사본이 붙었어. 정찰은 내가 계속 돌게. 방어전은 아직 무리야.
- `1ac42295d945df02b8e926ca::ko` (ko)
  - 원문: 바티: 성의 모양을 바꾸는 건 아직 이릅니다. 오늘은 기존 구조로 공식 대응을 받아냅니다.
  - 아르곤: 바티: 성의 모양을 바꾸는 건 아직 이릅니다. 오늘은 기존 구조로 공식 대응을 받아냅니다.

### data/campaign_days.json#/day_11/result_lines

- `5f8a740a7b9ead5e2a839bac::ko` (ko)
  - 원문: 2장 시작: 왕국은 마왕성을 공식 위협 후보로 기록했다. (chapter_two_started)
  - 아르곤: 2장 시작: 왕국은 마왕성을 공식 위협 후보로 기록했다. (chapter_two_started)
- `9b87170d241c5b149599ef35::ko` (ko)
  - 원문: 자산 결정: DAY 11은 기존 성/적/초상 자산을 재사용하고 Stage 02 비주얼 전환은 보류한다.
  - 아르곤: 자산 결정: DAY 11은 기존 성/적/초상 자산을 재사용하고 Stage 02 비주얼 전환은 보류한다.
- `2장 시작: 왕국은 마왕성을 공식 위협 후보로 기록했다. (chapter_two_started)` (en)
  - 원문: Chapter 2 begins: The kingdom has listed the Demon Castle as a potential official threat. (chapter_two_started)
  - 아르곤: Chapter 2 begins: The kingdom has listed the Demon Castle as a potential official threat. (chapter_two_started)

### STORY_D12_COMBAT_01

- `STORY_D12_COMBAT_01_001` (ko)
  - 원문: 승급 개체 확인. 외형 변화 없음. 행동 효율 상승 여부를 측정합니다.
  - 아르곤: 승급 개체 확인. 외형 변화 없음. 행동 효율 상승 여부를 측정합니다.
- `STORY_D12_COMBAT_01_002` (ko)
  - 원문: 남의 성장을 숫자로만 보지 마.
  - 아르곤: 남의 성장을 숫자로만 보지 마.
- `STORY_D12_COMBAT_01_003` (ko)
  - 원문: 저희도 숫자로 봅니다. 다만 이름도 같이 부릅니다.
  - 아르곤: 저희도 숫자로 봅니다. 다만 이름도 같이 부릅니다.

### STORY_D12_COMBAT_02

- `STORY_D12_COMBAT_02_001` (ko)
  - 원문: 도둑 둘, 늦게 들어온다! 축하 파티인 척 금고 털 생각이야!
  - 아르곤: 도둑 둘, 늦게 들어온다! 축하 파티인 척 금고 털 생각이야!
- `STORY_D12_COMBAT_02_002` (ko)
  - 원문: 파티 음식이 금화라길래.
  - 아르곤: 파티 음식이 금화라길래.
- `STORY_D12_COMBAT_02_003` (ko)
  - 원문: 그런 파티는 제 장례식뿐입니다!
  - 아르곤: 그런 파티는 제 장례식뿐입니다!

### STORY_D12_COMBAT_03

- `STORY_D12_COMBAT_03_001` (ko)
  - 원문: 한 명만 강해졌는데도 전선이 달라졌군요.
  - 아르곤: 한 명만 강해졌는데도 전선이 달라졌군요.
- `STORY_D12_COMBAT_03_002` (ko)
  - 원문: 한 명이 앞서면 나머지 둘이 따라갈 길이 생기니까.
  - 아르곤: 한 명이 앞서면 나머지 둘이 따라갈 길이 생기니까.
- `STORY_D12_COMBAT_03_003` (ko)
  - 원문: 그렇다면 저도 다음에는 오늘 기록보다 강해져서 오겠습니다.
  - 아르곤: 그렇다면 저도 다음에는 오늘 기록보다 강해져서 오겠습니다.

### STORY_D12_MANAGEMENT

- `STORY_D12_MANAGEMENT_001` (ko)
  - 원문: 어제 전투 자료를 확인했습니다. 오늘부터 몬스터 한 명을 먼저 승급시킬 수 있습니다.
  - 아르곤: 어제 전투 자료를 확인했습니다. 오늘부터 몬스터 한 명을 먼저 승급시킬 수 있습니다.
- `STORY_D12_MANAGEMENT_002` (ko)
  - 원문: 드디어 변신인가? 날개가 커지고, 갑옷이 번쩍이고, 등장할 때 천둥이 치는 그런 거?
  - 아르곤: 드디어 변신인가? 날개가 커지고, 갑옷이 번쩍이고, 등장할 때 천둥이 치는 그런 거?
- `STORY_D12_MANAGEMENT_011` (ko)
  - 원문: 금고 냄새 말고 분위기 냄새도 맡을 줄 알아?
  - 아르곤: 금고 냄새 말고 분위기 냄새도 맡을 줄 알아?

### STORY_D12_PRECOMBAT

- `STORY_D12_PRECOMBAT_001` (ko)
  - 원문: 그래. 먼저 필요한 자리를 고르는 거지, 누가 더 소중한지 고르는 게 아니야.
  - 아르곤: 그래. 먼저 필요한 자리를 고르는 거지, 누가 더 소중한지 고르는 게 아니야.
- `STORY_D12_PRECOMBAT_002` (ko)
  - 원문: 그럼 됐어요. 먼저 간 사람이 길을 알려주면 되니까요.
  - 아르곤: 그럼 됐어요. 먼저 간 사람이 길을 알려주면 되니까요.
- `STORY_D12_PRECOMBAT_011` (ko)
  - 원문: 공식 경고문에 오른 상대에게는 예의를 갖추라고 매뉴얼이 개정됐습니다.
  - 아르곤: 공식 경고문에 오른 상대에게는 예의를 갖추라고 매뉴얼이 개정됐습니다.

### STORY_D12_RESULT_WIN

- `STORY_D12_RESULT_WIN_001` (ko)
  - 원문: 첫 승급 운용은 성공입니다. 선택한 역할이 전투 안에서 분명히 작동했습니다.
  - 아르곤: 첫 승급 운용은 성공입니다. 선택한 역할이 전투에서 확실히 통했습니다.
- `STORY_D12_RESULT_WIN_002` (ko)
  - 원문: 생각보다 다들 서운해하지 않아서 다행이다.
  - 아르곤: 생각보다 다들 안 서운해해서 다행이군.
- `STORY_D12_RESULT_WIN_011` (ko)
  - 원문: 간식 한 개와 훈련 두 배라면 비용 대비 효율은 좋습니다.
  - 아르곤: 간식 하나로 훈련 두 배라니, 남는 장사군요.

### data/campaign_days.json#/day_12/combat_start_lines

- `1bef02278b70b597224dc34c::ko` (ko)
  - 원문: 바티: 오늘은 승급 1명을 기준으로 압박이 들어옵니다. 전열, 추격, 화력 중 무엇을 골랐는지 결과가 갈릴 겁니다.
  - 아르곤: 바티: 오늘은 승급 1명을 기준으로 압박이 들어옵니다. 전열, 추격, 화력 중 무엇을 골랐는지 결과가 갈릴 겁니다.
- `바티: 오늘은 승급 1명을 기준으로 압박이 들어옵니다. 전열, 추격, 화력 중 무엇을 골랐는지 결과가 갈릴 겁니다.` (en)
  - 원문: Bati: Today's pressure assumes 1 promoted monster. Your choice of front line, pursuit, or firepower will shape the result.
  - 아르곤: Bati: Today's pressure assumes 1 promoted monster. Your choice of front line, pursuit, or firepower will shape the result.
- `바티: 오늘은 승급 1명을 기준으로 압박이 들어옵니다. 전열, 추격, 화력 중 무엇을 골랐는지 결과가 갈릴 겁니다.` (zh_CN)
  - 원문: 巴蒂：今天的压力以1名晋升魔物为基准。选择前线、追击还是火力，会带来不同结果。
  - 아르곤: 巴蒂：今天的压力以1名晋升魔物为基准。选择前线、追击还是火力，会带来不同结果。

### data/campaign_days.json#/day_12/management_lines

- `11fc471f5ae937b86b31bb9c::ko` (ko)
  - 원문: 바티: 2장부터는 몬스터 하나를 먼저 승급시킬 수 있습니다. 아직 형태 변화는 보류하고, 역할과 수치만 올립니다.
  - 아르곤: 바티: 2장부터는 몬스터 하나를 먼저 승급시킬 수 있습니다. 아직 형태 변화는 보류하고, 역할과 수치만 올립니다.
- `7491882fa2610334149d7e80::ko` (ko)
  - 원문: 푸딩: 입구를 더 오래 막을 수 있다면 먼저 서볼게요.
  - 아르곤: 푸딩: 입구를 더 오래 막을 수 있다면 먼저 서볼게요.
- `b8beda7de9d0cdb93f3f7a48::ko` (ko)
  - 원문: 고브: 도둑 잡는 일이라면 내가 빠질 수 없지.
  - 아르곤: 고브: 도둑 잡는 일이라면 내가 빠질 수 없지.

### data/campaign_days.json#/day_12/result_lines

- `43f42eccb18dbd09e2f141d8::ko` (ko)
  - 원문: 첫 승급 해금: 몬스터 승급은 1단계 역할 강화로 시작한다. (first_promotion)
  - 아르곤: 첫 승급 해금: 몬스터 승급은 1단계 역할 강화로 시작한다. (first_promotion)
- `c66348bbb0a3ab8c063adda4::ko` (ko)
  - 원문: 밸런스 기준: 2장 초반은 승급 1명, 3장은 승급 2~3명을 기대하도록 조정한다.
  - 아르곤: 밸런스 기준: 2장 초반은 승급 1명, 3장은 승급 2~3명을 기대하도록 조정한다.
- `밸런스 기준: 2장 초반은 승급 1명, 3장은 승급 2~03명을 기대하도록 조정한다.` (en)
  - 원문: Balance baseline: Early Chapter 2 is tuned for 1 promoted monster, and Chapter 3 for 2–3.
  - 아르곤: Balance baseline: Early Chapter 2 is tuned for 1 promoted monster, and Chapter 3 for 2–3.

### STORY_D13_COMBAT_01

- `STORY_D13_COMBAT_01_001` (ko)
  - 원문: 진짜 단단해요! 밀어도 계속 와요!
  - 아르곤: 진짜 단단해요! 밀어도 계속 와요!
- `STORY_D13_COMBAT_01_002` (ko)
  - 원문: 붙잡는 것만으로 충분합니다. 혼자 쓰러뜨리려 하지 마십시오.
  - 아르곤: 붙잡기만 하면 됩니다. 혼자 쓰러뜨릴 필요는 없습니다.
- `STORY_D13_COMBAT_01_003` (ko)
  - 원문: 푸딩이 묶었어. 옆면을 태울게.
  - 아르곤: 푸딩이 묶었어. 옆구리 구울게.

### STORY_D13_COMBAT_02

- `STORY_D13_COMBAT_02_001` (ko)
  - 원문: 방패 우회 확인. 고블린 이동 경로 수정 필요.
  - 아르곤: 방패 우회 확인. 고블린 이동 경로 수정 필요.
- `STORY_D13_COMBAT_02_002` (ko)
  - 원문: 기록하는 동안 한 바퀴 더 돌아줄까?
  - 아르곤: 기록하는 동안 한 바퀴 더 돌아줄까?
- `STORY_D13_COMBAT_02_003` (ko)
  - 원문: 한 바퀴 말고 보물 방으로 가십시오! 도둑이 들어왔습니다!
  - 아르곤: 한 바퀴 말고 보물 방으로 가십시오! 도둑이 들어왔습니다!

### STORY_D13_COMBAT_03

- `STORY_D13_COMBAT_03_001` (ko)
  - 원문: 너희끼리 작전 회의라도 했냐?
  - 아르곤: 너희끼리 작전 회의라도 했냐?
- `STORY_D13_COMBAT_03_002` (ko)
  - 원문: 왕국은 부서가 달라서 회의를 잘 안 해.
  - 아르곤: 왕국은 부서가 달라서 회의를 잘 안 해.
- `STORY_D13_COMBAT_03_003` (ko)
  - 원문: 그건 조금 현실적이라 웃기지도 않네.
  - 아르곤: 그건 조금 현실적이라 웃기지도 않네.

### STORY_D13_MANAGEMENT

- `STORY_D13_MANAGEMENT_001` (ko)
  - 원문: 새로 오는 병사, 진짜 방패가 몸보다 커. 걸어오는 문짝 같아.
  - 아르곤: 새로 오는 병사, 진짜 방패가 몸보다 커. 걸어오는 문짝 같아.
- `STORY_D13_MANAGEMENT_002` (ko)
  - 원문: 문짝이 문으로 들어온다고?
  - 아르곤: 문짝이 문으로 들어온다고?
- `STORY_D13_MANAGEMENT_011` (ko)
  - 원문: 그리고 저 방패, 생각보다 불 잘 받을 것 같은데.
  - 아르곤: 게다가 저 큰 문짝, 불은 아주 잘 붙겠는데?

### STORY_D13_PRECOMBAT

- `STORY_D13_PRECOMBAT_001` (ko)
  - 원문: 방패병 하나가 전열을 오래 묶고 조사관이 뒤를 읽습니다. 후반 도둑까지 시선을 남겨두십시오.
  - 아르곤: 방패병 하나가 앞을 오래 묶고 조사관이 뒤를 읽습니다. 후반 도둑까지 눈을 남겨 두십시오.
- `STORY_D13_PRECOMBAT_002` (ko)
  - 원문: 방패를 못 뚫으면 옆으로 가면 되지?
  - 아르곤: 방패를 못 뚫으면 옆으로 가면 되지?
- `STORY_D13_PRECOMBAT_011` (ko)
  - 원문: 왕국 조사대! 방패 뒤를 유지하라!
  - 아르곤: 왕국 조사대! 방패 뒤를 유지하라!

### STORY_D13_RESULT_WIN

- `STORY_D13_RESULT_WIN_001` (ko)
  - 원문: 방패병 대응 완료. 속도보다 버티는 시간을 우선하는 병과입니다.
  - 아르곤: 방패병 대응 완료. 속도보다 버티는 게 우선인 병과입니다.
- `STORY_D13_RESULT_WIN_002` (ko)
  - 원문: 느리게 오는데 왜 더 바빴지?
  - 아르곤: 느리게 오는데 왜 더 바빴지?
- `STORY_D13_RESULT_WIN_011` (ko)
  - 원문: 두 번째 승급은 아직 보류하겠습니다. 대신 성 자체를 키울 준비가 필요합니다.
  - 아르곤: 두 번째 승급은 잠시 미루죠. 다음엔 성 자체를 넓힐 준비부터 해야 합니다.

### data/campaign_days.json#/day_13/combat_start_lines

- `85dd8c0eb4e28933dc2d0f3e::ko` (ko)
  - 원문: 아이리스: 신규 대응 병과 투입. 방패병은 진입 속도보다 버티는 시간을 우선 기록하겠습니다.
  - 아르곤: 아이리스: 신규 대응 병과 투입. 방패병은 진입 속도보다 버티는 시간을 우선 기록하겠습니다.
- `아이리스: 신규 대응 병과 투입. 방패병은 진입 속도보다 버티는 시간을 우선 기록하겠습니다.` (en)
  - 원문: Iris: Deploying a new counter unit. For shieldbearers, I'll prioritize recording endurance over entry speed.
  - 아르곤: Iris: Deploying a new counter unit. For shieldbearers, I'll prioritize recording endurance over entry speed.
- `아이리스: 신규 대응 병과 투입. 방패병은 진입 속도보다 버티는 시간을 우선 기록하겠습니다.` (zh_CN)
  - 원문: 艾莉丝：投入新的应对兵种。盾兵的记录以坚守时长为主，而非进入速度。
  - 아르곤: 艾莉丝：投入新的应对兵种。盾兵的记录以坚守时长为主，而非进入速度。

### data/campaign_days.json#/day_13/management_lines

- `6c337e945dde61eeb48812fb::ko` (ko)
  - 원문: 바티: 왕국이 어제 승급 기록을 봤습니다. 오늘은 느리고 단단한 방패병을 붙여 전열을 오래 묶어둘 겁니다.
  - 아르곤: 바티: 왕국이 어제 승급 기록을 봤습니다. 오늘은 느리고 단단한 방패병으로 전열을 오래 묶어 둘 겁니다.
- `6c00a7525ac07ae032ab6c0d::ko` (ko)
  - 원문: 바티: 두 번째 승급은 아직 보류합니다. 자료가 부족한 상태에서 문어발 승급을 열면 전선 판단이 흐려집니다.
  - 아르곤: 바티: 두 번째 승급은 아직 보류입니다. 자료도 없이 문어발 승급을 열면 전선부터 꼬입니다.
- `ee16ecf93a45f0ca1f1eaa0b::ko` (ko)
  - 원문: 골딘: 느린 적이라고 방치하면 수리비가 길게 늘어납니다. 감시초소와 가시복도 사용을 권합니다.
  - 아르곤: 골딘: 느린 적이라고 방치하면 수리비는 빠르게 불어납니다. 감시초소와 가시복도를 권합니다.

### data/campaign_days.json#/day_13/result_lines

- `ddaf0097c4b2d5047a744b9e::ko` (ko)
  - 원문: 신규 적 확인: 왕국 방패병은 느리고 단단한 전열 카운터다. (shieldbearer_class)
  - 아르곤: 신규 적 확인: 왕국 방패병은 느리고 단단한 전열 카운터다. (shieldbearer_class)
- `ce182f892d4099cab023181f::ko` (ko)
  - 원문: 승급 기록: 두 번째 승급은 DAY23 계획까지 보류하고, 2장 초반은 승급 1명 기준으로 조정한다. (second_promotion_deferred)
  - 아르곤: 승급 기록: 두 번째 승급은 DAY23 계획까지 보류하고, 2장 초반은 승급 1명 기준으로 조정한다. (second_promotion_deferred)
- `승급 기록: 두 번째 승급은 DAY23 계획까지 보류하고, 2장 초반은 승급 1명 기준으로 조정한다. (second_promotion_deferred)` (en)
  - 원문: Promotion record: The second promotion is deferred until the DAY23 plan; early Chapter 2 is tuned for 1 promoted monster. (second_promotion_deferred)
  - 아르곤: Promotion record: The second promotion is deferred until the DAY23 plan; early Chapter 2 is tuned for 1 promoted monster. (second_promotion_deferred)

### STORY_D14_COMBAT_01

- `STORY_D14_COMBAT_01_001` (ko)
  - 원문: 전열 고정! 조사관의 기록 시간을 확보한다!
  - 아르곤: 전열 고정! 조사관의 기록 시간을 확보한다!
- `STORY_D14_COMBAT_01_002` (ko)
  - 원문: 기록할 내용 하나 추가해. 방패 옆은 잘 탄다고.
  - 아르곤: 기록할 내용 하나 추가해. 방패 옆은 잘 탄다고.
- `STORY_D14_COMBAT_01_003` (ko)
  - 원문: 밀리진 않아요! 조금… 납작해질 뿐이에요!
  - 아르곤: 밀리진 않아요! 조금… 납작해질 뿐이에요!

### STORY_D14_COMBAT_02

- `STORY_D14_COMBAT_02_001` (ko)
  - 원문: 네! 원래도 둥글어서 티 안 나요!
  - 아르곤: 네! 원래도 둥글어서 티 안 나요!
- `STORY_D14_COMBAT_02_002` (ko)
  - 원문: 후방 도둑 접근! 저들이 들고 가는 건 금화가 아니라 내일의 벽입니다!
  - 아르곤: 후방 도둑 접근! 저들이 들고 가는 건 금화가 아니라 내일의 벽입니다!
- `STORY_D14_COMBAT_02_003` (ko)
  - 원문: 금화 몇 개 훔치는데 왜 이렇게 거창해?
  - 아르곤: 금화 몇 개 훔치는데 왜 이렇게 거창해?

### STORY_D14_COMBAT_03

- `STORY_D14_COMBAT_03_001` (ko)
  - 원문: 그럼 너무 무겁잖아!
  - 아르곤: 그럼 너무 무겁잖아!
- `STORY_D14_COMBAT_03_002` (ko)
  - 원문: 그러니까 내려놓고 가!
  - 아르곤: 그러니까 내려놓고 가!
- `STORY_D14_COMBAT_03_003` (ko)
  - 원문: 방어 병력의 금고 집착도, 매우 높음.
  - 아르곤: 방어 병력의 금고 집착도, 매우 높음.

### STORY_D14_MANAGEMENT

- `STORY_D14_MANAGEMENT_001` (ko)
  - 원문: 소마왕성 승격 심사는 금화 720, 악명 720의 보유 자격을 확인합니다. 지출은 없습니다.
  - 아르곤: 소마왕성 승격 심사는 금화 720, 악명 720의 보유 자격을 확인합니다. 지출은 없습니다.
- `STORY_D14_MANAGEMENT_002` (ko)
  - 원문: 잠깐. 악명도 지불하는 거야? 악명은 어디에 보관하는데?
  - 아르곤: 잠깐. 악명도 지불하는 거야? 악명은 어디에 보관하는데?
- `STORY_D14_MANAGEMENT_011` (ko)
  - 원문: 오늘 돈을 잃지 않아야 내일 벽이 바뀝니다.
  - 아르곤: 오늘 돈을 잃지 않아야 내일 벽이 바뀝니다.

### STORY_D14_PRECOMBAT

- `STORY_D14_PRECOMBAT_001` (ko)
  - 원문: 가짜 간판으로 성장하는 마왕은 되지 않겠다.
  - 아르곤: 가짜 간판으로 성장하는 마왕은 되지 않겠다.
- `STORY_D14_PRECOMBAT_002` (ko)
  - 원문: 어제까지 왕좌를 화장실로 바꾸자고 하셨던 분의 선언이라 더 감동적입니다.
  - 아르곤: 어제까지 왕좌를 화장실로 바꾸자고 하셨던 분의 선언이라 더 감동적입니다.
- `STORY_D14_PRECOMBAT_011` (ko)
  - 원문: 내일 심사관이 왕좌까지 도달하면 후보에서 탈락합니다.
  - 아르곤: 내일 심사관이 왕좌까지 도달하면 후보에서 탈락합니다.

### STORY_D14_RESULT_WIN

- `STORY_D14_RESULT_WIN_001` (ko)
  - 원문: 전투는 끝났습니다. 이제 남은 금화와 악명부터 다시 세겠습니다.
  - 아르곤: 전투는 끝났습니다. 이제 남은 금화와 악명부터 다시 세겠습니다.
- `STORY_D14_RESULT_WIN_002` (ko)
  - 원문: 둘 다 기준을 지켰습니다. 내일 심사를 시작할 수 있습니다.
  - 아르곤: 둘 다 기준을 지켰습니다. 내일 심사를 시작할 수 있습니다.
- `STORY_D14_RESULT_WIN_011` (ko)
  - 원문: 내 방도 생겨?
  - 아르곤: 내 방도 생겨?

### data/campaign_days.json#/day_14/combat_start_lines

- `824574e29d49607f9caa273c::ko` (ko)
  - 원문: 바티: 심사 전날의 침입은 늘 장부를 노립니다. 오늘 목표는 승리와 비용 보전입니다.
  - 아르곤: 바티: 심사 전날의 침입은 늘 장부를 노립니다. 오늘 목표는 승리와 비용 보전입니다.
- `바티: 심사 전날의 침입은 늘 장부를 노립니다. 오늘 목표는 승리와 비용 보전입니다.` (en)
  - 원문: Bati: Invasions on the eve of inspection always target the ledger. Today, we need victory and our funds intact.
  - 아르곤: Bati: Invasions on the eve of inspection always target the ledger. Today, we need victory and our funds intact.
- `바티: 심사 전날의 침입은 늘 장부를 노립니다. 오늘 목표는 승리와 비용 보전입니다.` (zh_CN)
  - 원문: 巴蒂：审查前夜的入侵总是瞄准账本。今天的目标是获胜并保住资金。
  - 아르곤: 巴蒂：审查前夜的入侵总是瞄准账本。今天的目标是获胜并保住资金。

### data/campaign_days.json#/day_14/management_lines

- `2c6bb2868117a5d0488cefd3::ko` (ko)
  - 원문: 골딘: Stage 02 성 심사에는 금화 720, 악명 720을 보유해야 합니다. 지출은 없지만 보물 손실로 자격이 흔들릴 수 있습니다.
  - 아르곤: 골딘: Stage 02 성 심사엔 금화 720, 악명 720을 보유해야 합니다. 안 쓰지만 보물을 털리면 자격부터 흔들립니다.
- `98fff2d6f4d20fe53ef35479::ko` (ko)
  - 원문: 바티: 오늘은 성을 바꾸는 날이 아니라 심사 필요 보유 자원을 맞추는 날입니다. 실제 전환은 내일 셀렌의 점검을 통과한 직후입니다.
  - 아르곤: 바티: 오늘은 성을 고치는 날이 아니라 심사 자원을 모으는 날입니다. 진짜 전환은 내일 셀렌의 점검을 통과한 직후고요.
- `620a43e9eeb154989545c01d::ko` (ko)
  - 원문: 골딘: 도둑을 놓치면 회계 장부가 먼저 쓰러집니다. 보물 방 주변 방어를 확인하십시오.
  - 아르곤: 골딘: 도둑을 놓치면 회계 장부가 먼저 쓰러집니다. 보물 방 주변 방어를 확인하십시오.

### data/campaign_days.json#/day_14/result_lines

- `9ddeb97715cf59c574515ff2::ko` (ko)
  - 원문: Stage 02 준비: 심사 필요 보유 자원을 지켰다. DAY 15 셀렌 점검을 통과하면 성 외형이 실제로 전환된다. (stage_two_transition_armed)
  - 아르곤: Stage 02 준비: 심사 필요 보유 자원을 지켰다. DAY 15 셀렌 점검을 통과하면 성 외형이 실제로 전환된다. (stage_two_transition_armed)
- `183eed2e96c45075abd2a223::ko` (ko)
  - 원문: 운영 기준: DAY14는 두 번째 승급 없이 첫 승급 1명과 시설 배치로 비용을 지키는 날이다. (stage_two_review_day)
  - 아르곤: 운영 기준: DAY14는 두 번째 승급 없이 첫 승급 1명과 시설 배치로 비용을 지키는 날이다. (stage_two_review_day)
- `Stage 02 준비: 심사 필요 보유 자원을 지켰다. DAY 15 셀렌 점검을 통과하면 성 외형이 실제로 전환된다. (stage_two_transition_armed)` (en)
  - 원문: Stage 02 preparation: Protected the required resource holdings. Passing Selen's DAY 15 inspection will change the castle's appearance. (stage_two_transition_armed)
  - 아르곤: Stage 02 preparation: Protected the required resource holdings. Passing Selen's DAY 15 inspection will change the castle's appearance. (stage_two_transition_armed)

### STORY_D15_COMBAT_01

- `STORY_D15_COMBAT_01_001` (ko)
  - 원문: 방패병 막았어요! 하지만 셀렌이 뒤에서 들어와요!
  - 아르곤: 방패병 막았어요! 근데 뒤로 셀렌이 들어와요!
- `STORY_D15_COMBAT_01_002` (ko)
  - 원문: 중간 도둑을 먼저 확인하십시오. 보스만 보면 금고가 빕니다.
  - 아르곤: 중간 도둑부터 잡으십시오. 보스만 보면 금고가 먼저 빕니다.
- `STORY_D15_COMBAT_01_003` (ko)
  - 원문: 심사 날에는 다들 손님맞이하느라 바쁘거든.
  - 아르곤: 심사 날에는 다들 손님맞이하느라 바쁘거든.

### STORY_D15_COMBAT_02

- `STORY_D15_COMBAT_02_001` (ko)
  - 원문: 점검 항목 23번. 전투 중 후방 보안 상태.
  - 아르곤: 점검 항목 23번. 전투 중 후방 보안 상태.
- `STORY_D15_COMBAT_02_002` (ko)
  - 원문: 그 항목은 통과 중입니다! 곱, 더 빨리!
  - 아르곤: 그 항목은 통과 중입니다! 곱, 더 빨리!
- `STORY_D15_COMBAT_02_003` (ko)
  - 원문: 셀렌 갑옷 틈이 보여. 푸딩, 세 걸음만 더 붙잡아.
  - 아르곤: 셀렌 갑옷 틈이 보여. 푸딩, 세 걸음만 더 붙잡아.

### STORY_D15_COMBAT_03

- `STORY_D15_COMBAT_03_001` (ko)
  - 원문: 슬라임 점착력이 보고서보다 높습니다.
  - 아르곤: 슬라임 점착력이 보고서보다 높습니다.
- `STORY_D15_COMBAT_03_002` (ko)
  - 원문: 레온 보고서는 늘 핵심이 빠져.
  - 아르곤: 레온 보고서는 늘 핵심이 빠져.
- `STORY_D15_COMBAT_03_003` (ko)
  - 원문: 방패대, 쓰러진 병사를 밟지 말고 우회하십시오!
  - 아르곤: 방패대, 쓰러진 병사를 밟지 말고 우회하십시오!

### STORY_D15_COMBAT_04

- `STORY_D15_COMBAT_04_001` (ko)
  - 원문: 점검표는 살아 돌아가서 고치면 됩니다. 부상자를 길로 쓰진 않습니다.
  - 아르곤: 점검표는 살아 돌아가서 고치면 됩니다. 부상자를 길로 쓰진 않습니다.
- `STORY_D15_COMBAT_04_002` (ko)
  - 원문: 그렇다면 제가 직접 수정하겠습니다.
  - 아르곤: 그렇다면 제가 직접 수정하겠습니다.
- `STORY_D15_COMBAT_04_003` (ko)
  - 원문: 마음대로 적어. 대신 이 성에서 배운 건 빠짐없이 가져가!
  - 아르곤: 마음대로 적어. 대신 이 성에서 배운 건 빠짐없이 가져가!

### STORY_D15_MANAGEMENT

- `STORY_D15_MANAGEMENT_001` (ko)
  - 원문: 소마왕성 임시 심사관, 성기사 견습 셀렌입니다. 점검표에 따라 진행하겠습니다.
  - 아르곤: 소마왕성 임시 심사관, 성기사 견습 셀렌입니다. 점검표에 따라 진행하겠습니다.
- `STORY_D15_MANAGEMENT_002` (ko)
  - 원문: 보통 보스는 자기소개하면서 검부터 뽑지 않나?
  - 아르곤: 보통 보스는 자기소개하면서 검부터 뽑지 않나?
- `STORY_D15_MANAGEMENT_011` (ko)
  - 원문: 제가 자주 지나가서 조금 미끄러울 수도 있어요.
  - 아르곤: 제가 자주 지나가서 조금 미끄러울 수도 있어요.

### STORY_D15_PRECOMBAT

- `STORY_D15_PRECOMBAT_001` (ko)
  - 원문: 셀렌은 후반에 들어옵니다. 먼저 조사관, 방패병, 도둑을 정리하십시오.
  - 아르곤: 셀렌은 후반에 들어옵니다. 먼저 조사관, 방패병, 도둑을 정리하십시오.
- `STORY_D15_PRECOMBAT_002` (ko)
  - 원문: 레온 선배의 보고서에는 ‘작지만 절차가 의외로 많음’이라고 적혀 있었습니다.
  - 아르곤: 레온 선배의 보고서에는 ‘작지만 절차가 의외로 많음’이라고 적혀 있었습니다.
- `STORY_D15_PRECOMBAT_011` (ko)
  - 원문: 사전 확인 완료. 이제 왕좌 도달 가능성을 실전으로 점검하겠습니다.
  - 아르곤: 사전 확인 완료. 이제 왕좌 도달 가능성을 실전으로 점검하겠습니다.

### STORY_D15_RESULT_WIN

- `STORY_D15_RESULT_WIN_001` (ko)
  - 원문: 실전 점검 종료. 왕좌 도달 실패, 방어 연계 유지 확인.
  - 아르곤: 실전 점검 종료. 왕좌 도달 실패, 방어 연계 유지 확인.
- `STORY_D15_RESULT_WIN_002` (ko)
  - 원문: 보물 방까지 온전히 보존됐습니다. 후방 대응도 합격입니다.
  - 아르곤: 보물 방까지 온전히 보존됐습니다. 후방 대응도 합격입니다.
- `STORY_D15_RESULT_WIN_011` (ko)
  - 원문: 보완 권고입니다. 탈락 사유는 아닙니다.
  - 아르곤: 보완 권고입니다. 탈락 사유는 아닙니다.

### data/campaign_days.json#/day_15/combat_start_lines

- `b3890da07e833af62e4697a7::ko` (ko)
  - 원문: 셀렌: 레온 선배의 보고서에는 '마왕성은 작지만 의외로 절차가 많음'이라고 적혀 있었습니다.
  - 아르곤: 셀렌: 레온 선배의 보고서에는 '마왕성은 작지만 의외로 절차가 많음'이라고 적혀 있었습니다.
- `5fd68b613254f9380c81f0be::ko` (ko)
  - 원문: 바티: 보스는 후반에 들어옵니다. 중반 도둑을 놓치지 말고, 셀렌 전까지 전열을 정리하세요.
  - 아르곤: 바티: 보스는 후반에 들어옵니다. 중반 도둑을 놓치지 말고, 셀렌 전까지 전열을 정리하세요.
- `바티: 보스는 후반에 들어옵니다. 중반 도둑을 놓치지 말고, 셀렌 전까지 전열을 정리하세요.` (en)
  - 원문: Bati: The boss arrives late. Don't miss the mid-battle thief, and steady the front line before Selen arrives.
  - 아르곤: Bati: The boss arrives late. Don't miss the mid-battle thief, and steady the front line before Selen arrives.

### data/campaign_days.json#/day_15/management_lines

- `2c3bfe861ea04c5701791807::ko` (ko)
  - 원문: 셀렌: Stage 02 임시 심사관 성기사 견습 셀렌입니다. 점검표 17번, 왕좌 앞 미끄럼 방지 항목부터 확인하겠습니다.
  - 아르곤: 셀렌: Stage 02 임시 심사관 성기사 견습 셀렌입니다. 점검표 17번, 왕좌 앞 미끄럼 방지 항목부터 확인하겠습니다.
- `d15dca1e0e0c9c75f201b3f2::ko` (ko)
  - 원문: 바티: DAY 14 비용을 마련하지 못했다면 오늘 심사는 시작할 수 없습니다. 준비된 비용은 계속 보존됩니다.
  - 아르곤: 바티: DAY 14 비용을 마련하지 못했다면 오늘 심사는 시작할 수 없습니다. 준비된 비용은 계속 보존됩니다.
- `cb299df28cae665ee0f7ea8c::ko` (ko)
  - 원문: 바티: 두 번째 승급은 아직 열지 않습니다. 오늘은 첫 승급 1명과 시설 배치로 보스 심사를 통과하는 날입니다.
  - 아르곤: 바티: 두 번째 승급은 아직 열지 않습니다. 오늘은 첫 승급 1명과 시설 배치로 보스 심사를 통과하는 날입니다.

### data/campaign_days.json#/day_15/result_lines

- `7bc40d02998281b0bd610859::ko` (ko)
  - 원문: 2장 보스 격퇴: 성기사 견습 셀렌의 Stage 02 점검을 통과했다. (selen_boss_clear)
  - 아르곤: 2장 보스 격퇴: 성기사 견습 셀렌의 Stage 02 점검을 통과했다. (selen_boss_clear)
- `395069065a776045d2d2bba7::ko` (ko)
  - 원문: 성 진화 승인: 신생 마굴이 소마왕성으로 확장되며 모든 기본 방의 외형이 교체된다. (stage_two_visual_enabled)
  - 아르곤: 성 진화 승인: 신생 마굴이 소마왕성으로 확장되며 모든 기본 방의 외형이 교체된다. (stage_two_visual_enabled)
- `2장 보스 격퇴: 성기사 견습 셀렌의 Stage 02 점검을 통과했다. (selen_boss_clear)` (en)
  - 원문: Chapter 2 boss defeated: Passed Apprentice Paladin Selen's Stage 02 inspection. (selen_boss_clear)
  - 아르곤: Chapter 2 boss defeated: Passed Apprentice Paladin Selen's Stage 02 inspection. (selen_boss_clear)

### STORY_D16_COMBAT_01

- `STORY_D16_COMBAT_01_001` (ko)
  - 원문: 성이 커지니까 통로가 넓어졌는데, 적도 더 당당하게 들어오네요!
  - 아르곤: 성이 커져서 통로가 넓어지니까 적들도 당당히 들어오네요!
- `STORY_D16_COMBAT_01_002` (ko)
  - 원문: 성이 커졌으니 손님도 격식 있게 쫓아내야지.
  - 아르곤: 성이 커졌으니 손님도 격식 있게 쫓아내야지.
- `STORY_D16_COMBAT_01_003` (ko)
  - 원문: 불에 격식이 필요한가?
  - 아르곤: 불에 격식이 필요한가?

### STORY_D16_COMBAT_02

- `STORY_D16_COMBAT_02_001` (ko)
  - 원문: 보급로 경계대, 전열 유지!
  - 아르곤: 보급로 경계대, 전열 유지!
- `STORY_D16_COMBAT_02_002` (ko)
  - 원문: 오늘은 네 뒤에 뭐가 오는지 이미 다 알아!
  - 아르곤: 네 뒤에 누가 오는지도 다 알고 기다렸지!
- `STORY_D16_COMBAT_02_003` (ko)
  - 원문: 예상보다도 늦어. 우리가 먼저 길을 읽으니까 전투가 이렇게 달라지는구나.
  - 아르곤: 적어 둔 시간보다도 늦네. 길을 먼저 읽으니까 싸움이 훨씬 편하잖아.

### STORY_D16_COMBAT_03

- `STORY_D16_COMBAT_03_001` (ko)
  - 원문: 조사관이 없는 동안 기록할 흔적도 태워둘게.
  - 아르곤: 조사관이 없는 동안 기록할 흔적도 태워둘게.
- `STORY_D16_COMBAT_03_002` (ko)
  - 원문: 로로의 지도대로군요. 빈길로 빠진 조사관은 잊고, 눈앞의 경계대만 밀어내십시오.
  - 아르곤: 로로의 지도대로군요. 빈길로 빠진 조사관은 잊고, 눈앞의 경계대만 밀어내십시오.
- `STORY_D16_COMBAT_03_003` (ko)
  - 원문: 수레를 그렇게 요란하게 몰고 가면 누가 못 따라가!
  - 아르곤: 수레를 그렇게 요란하게 몰고 가면 누가 못 따라가!

### STORY_D16_COMBAT_04

- `STORY_D16_COMBAT_04_001` (ko)
  - 원문: 내가 여기 직원이야?
  - 아르곤: 내가 여기 직원이야?
- `STORY_D16_COMBAT_04_002` (ko)
  - 원문: 지금부터 퇴사 처리해 줄게!
  - 아르곤: 지금부터 퇴사 처리해 줄게!
- `STORY_D16_COMBAT_04_001` (en)
  - 원문: Do I work here now?
  - 아르곤: Do I work here now?

### STORY_D16_MANAGEMENT

- `STORY_D16_MANAGEMENT_001` (ko)
  - 원문: 셀렌 점검표 사이에서 보급로 지도를 찾았어. 왕국 수레가 두 갈래로 움직여.
  - 아르곤: 셀렌 점검표 사이에서 보급로 지도를 찾았어. 왕국 수레가 두 갈래로 움직여.
- `STORY_D16_MANAGEMENT_002` (ko)
  - 원문: 일부러 흘린 함정 아닐까?
  - 아르곤: 일부러 흘린 함정 아닐까?
- `STORY_D16_MANAGEMENT_011` (ko)
  - 원문: 네가 지도를 찾았으니 네 생각부터 듣고 싶어.
  - 아르곤: 네가 지도를 찾았으니 네 생각부터 듣고 싶어.

### STORY_D16_PRECOMBAT

- `STORY_D16_PRECOMBAT_001` (ko)
  - 원문: 원정대는 돌아왔습니다. 이제 저들이 바꿔 놓은 길을 우리 방어선으로 이어야 합니다.
  - 아르곤: 원정대가 돌아왔습니다. 이제 저들이 바꾼 길을 우리 방어선에 이어야 합니다.
- `STORY_D16_PRECOMBAT_002` (ko)
  - 원문: 선택한 건 나지만, 성공시킨 건 원정대야. 돌아온 모두가 헛수고하지 않게 막자.
  - 아르곤: 결정은 내 몫, 성공은 원정대 몫이지. 다들 헛걸음 안 되게 확실히 막자!
- `STORY_D16_PRECOMBAT_011` (ko)
  - 원문: 잘됐네. 뛰고 싶어서 발이 간지러웠거든.
  - 아르곤: 잘됐다! 안 그래도 발이 근질거렸는데.

### STORY_D16_RESULT_WIN

- `STORY_D16_RESULT_WIN_001` (ko)
  - 원문: 우리가 먼저 길을 건드리니, 놈들도 우리가 고른 모양으로 왔군요.
  - 아르곤: 우리가 먼저 길을 손보니, 놈들도 딱 우리가 짠 대로 들어왔군요.
- `STORY_D16_RESULT_WIN_002` (ko)
  - 원문: 이제 기다렸다가 막기만 하는 성은 아니네.
  - 아르곤: 이제 앉아서 막기만 하는 성은 아니네.
- `STORY_D16_RESULT_WIN_011` (ko)
  - 원문: 성도 커지고 원정도 시작했네. 그럼 금고 보안도 다시 시험해 봐야겠지?
  - 아르곤: 성도 커지고 원정도 시작했네. 그럼 금고 보안도 다시 시험해 봐야겠지?

### data/campaign_days.json#/day_16/combat_start_lines

- `197d372fcded82694e6ee5cf::ko` (ko)
  - 원문: 바티: 선택한 보급로 계획이 적용됐습니다. 원정 보고와 적 도착 순서를 확인하십시오.
  - 아르곤: 바티: 선택한 보급로 계획이 적용됐습니다. 원정 보고와 적 도착 순서를 확인하십시오.
- `바티: 선택한 보급로 계획이 적용됐습니다. 원정 보고와 적 도착 순서를 확인하십시오.` (en)
  - 원문: Bati: Your supply route plan is in effect. Check the expedition report and enemy arrival order.
  - 아르곤: Bati: Your supply route plan is in effect. Check the expedition report and enemy arrival order.
- `바티: 선택한 보급로 계획이 적용됐습니다. 원정 보고와 적 도착 순서를 확인하십시오.` (zh_CN)
  - 원문: 巴蒂：选定的补给线计划已生效。请确认远征报告与敌人到达顺序。
  - 아르곤: 巴蒂：选定的补给线计划已生效。请确认远征报告与敌人到达顺序。

### data/campaign_days.json#/day_16/management_lines

- `c5e46fcfe61b28a386281332::ko` (ko)
  - 원문: 로로: 셀렌이 떨어뜨린 지도에 왕국 보급로가 두 갈래로 표시돼 있습니다. 한쪽만 건드려도 오늘 밤 바로 반응이 올 겁니다.
  - 아르곤: 로로: 셀렌이 흘린 지도에 왕국 보급로가 두 갈래로 나와 있습니다. 한쪽만 찔러도 오늘 밤 바로 답장이 올 겁니다.
- `90e1fe36d933c8d7d3ed02e5::ko` (ko)
  - 원문: 바티: 안전하게 정찰할지, 보상을 노리고 창고를 칠지 하나만 고르십시오. 둘 다 챙기려다간 원정대가 돌아오지 못합니다.
  - 아르곤: 바티: 안전하게 정찰할지, 보상을 노리고 창고를 칠지 하나만 고르십시오. 둘 다 욕심내면 원정대만 못 돌아옵니다.
- `ece39def64d02b4bdb79c764::ko` (ko)
  - 원문: 골딘: 정찰은 장부를 지키고, 급습은 장부를 채웁니다. 어느 쪽이든 결과는 오늘 방어에 남습니다.
  - 아르곤: 골딘: 정찰은 장부를 지키고, 급습은 장부를 채우죠. 대신 계산서는 오늘 방어전으로 날아옵니다.

### data/campaign_days.json#/day_16/result_lines

- `b8f62c1667c2a5288ecbf458::ko` (ko)
  - 원문: 3장 시작: 보급로 원정 선택이 실제 방어 구성에 반영됐다. (chapter_three_supply_route)
  - 아르곤: 3장 시작: 보급로 원정 선택이 실제 방어 구성에 반영됐다. (chapter_three_supply_route)
- `7bff48c27acbd24a0ced8b64::ko` (ko)
  - 원문: 소마왕성 가동: Stage 02 방 외형과 보급로 작전이 함께 적용됐다. (stage_two_visual_active)
  - 아르곤: 소마왕성 가동: Stage 02 방 외형과 보급로 작전이 함께 적용됐다. (stage_two_visual_active)
- `3장 시작: 보급로 원정 선택이 실제 방어 구성에 반영됐다. (chapter_three_supply_route)` (en)
  - 원문: Chapter 3 begins: The supply route expedition choice changed the actual defense lineup. (chapter_three_supply_route)
  - 아르곤: Chapter 3 begins: The supply route expedition choice changed the actual defense lineup. (chapter_three_supply_route)

### STORY_D17_COMBAT_01

- `STORY_D17_COMBAT_01_001` (ko)
  - 원문: 첫 번째, 간다. 이건 예고편이야!
  - 아르곤: 첫 번째, 간다. 이건 예고편이야!
- `STORY_D17_COMBAT_01_002` (ko)
  - 원문: 예고편부터 상영 중지다!
  - 아르곤: 예고편부터 상영 중지다!
- `STORY_D17_COMBAT_01_003` (ko)
  - 원문: 잠깐, 왜 고블린이 입구가 아니라 여기서 기다려?
  - 아르곤: 잠깐, 왜 고블린이 입구가 아니라 여기서 기다려?

### STORY_D17_COMBAT_02

- `STORY_D17_COMBAT_02_001` (ko)
  - 원문: 첫 침입 막았다. 아직 자리를 풀지 마!
  - 아르곤: 첫 침입 막았다. 아직 자리를 풀지 마!
- `STORY_D17_COMBAT_02_002` (ko)
  - 원문: 방어 병력 재배치 확인. 두 번째 침투 가능 경로를 기록합니다.
  - 아르곤: 방어 병력 재배치 확인. 두 번째 침투 가능 경로를 기록합니다.
- `STORY_D17_COMBAT_02_003` (ko)
  - 원문: 남의 시험 중에 답안 훔쳐보지 마.
  - 아르곤: 남의 시험 중에 답안 훔쳐보지 마.

### STORY_D17_COMBAT_03

- `STORY_D17_COMBAT_03_001` (ko)
  - 원문: 두 번째 발소리, 들리나?
  - 아르곤: 두 번째 발소리, 들리나?
- `STORY_D17_COMBAT_03_002` (ko)
  - 원문: 들려. 첫 번째보다 발이 무겁네!
  - 아르곤: 들려. 첫 번째보다 발이 무겁네!
- `STORY_D17_COMBAT_03_003` (ko)
  - 원문: 발소리만 듣고 어떻게 알아?
  - 아르곤: 발소리만 듣고 어떻게 알아?

### STORY_D17_MANAGEMENT

- `STORY_D17_MANAGEMENT_001` (ko)
  - 원문: 좋은 아침, 마왕성 보안 담당 여러분.
  - 아르곤: 좋은 아침, 마왕성 보안 담당 여러분.
- `STORY_D17_MANAGEMENT_002` (ko)
  - 원문: 보안 담당은 저희고, 당신은 보안 사고입니다.
  - 아르곤: 보안 담당은 저희고, 당신은 보안 사고입니다.
- `STORY_D17_MANAGEMENT_011` (ko)
  - 원문: 한 번 막았다고 축하하지 마십시오. 오늘 금고는 두 번 살아남아야 합니다.
  - 아르곤: 한 번 막았다고 축하하지 마십시오. 오늘 금고는 두 번 살아남아야 합니다.

### STORY_D17_PRECOMBAT

- `STORY_D17_PRECOMBAT_001` (ko)
  - 원문: 도둑이 남의 금고에 등급을 매기는 게 정상인가?
  - 아르곤: 도둑이 남의 금고에 등급을 매기는 게 정상인가?
- `STORY_D17_PRECOMBAT_002` (ko)
  - 원문: 맛집 평가는 요리사가 아니라 손님이 하잖아.
  - 아르곤: 맛집 평가는 요리사가 아니라 손님이 하잖아.
- `STORY_D17_PRECOMBAT_011` (ko)
  - 원문: 첫 번째를 잡은 곱이 입구에서 싸움 구경을 시작하면 두 번째는 놓칩니다.
  - 아르곤: 첫 번째를 잡은 곱이 입구에서 싸움 구경을 시작하면 두 번째는 놓칩니다.

### STORY_D17_RESULT_WIN

- `STORY_D17_RESULT_WIN_001` (ko)
  - 원문: 두 차례가 다 끝날 때까지 긴장을 놓지 않은 건 제법이야.
  - 아르곤: 두 차례가 다 끝날 때까지 긴장을 놓지 않은 건 제법이야.
- `STORY_D17_RESULT_WIN_002` (ko)
  - 원문: 그래서 등급은 무엇입니까?
  - 아르곤: 그래서 등급은 무엇입니까?
- `STORY_D17_RESULT_WIN_011` (ko)
  - 원문: 보호자까진 모르겠고… 너희가 다치면 제일 먼저 화나는 사람은 맞아.
  - 아르곤: 보호자까진 모르겠고… 너희가 다치면 제일 먼저 화나는 사람은 맞아.

### data/campaign_days.json#/day_17/combat_start_lines

- `a850a8f939181f99e55ea5a1::ko` (ko)
  - 원문: 니아: 첫 번째는 예고편이야. 두 번째까지 막으면 S를 줄게.
  - 아르곤: 니아: 첫 번째는 예고편이야. 두 번째까지 막으면 S를 줄게.
- `4b0c211909b51a3ca4c53097::ko` (ko)
  - 원문: 바티: 도둑 둘은 함께 오지 않습니다. 첫 침투를 막은 뒤 추격 병력을 다시 확인하십시오.
  - 아르곤: 바티: 도둑 둘은 따로 옵니다. 첫 예고편부터 막고 추격 병력을 다시 보십시오.
- `니아: 첫 번째는 예고편이야. 두 번째까지 막으면 S를 줄게.` (en)
  - 원문: Nia: The first one's a preview. Stop the second too, and I'll give you an S.
  - 아르곤: Nia: The first one's a preview. Stop the second too, and I'll give you an S.

### data/campaign_days.json#/day_17/completed_raid_management_lines

- `933620f78db6d9912b1f40dc::ko` (ko)
  - 원문: 니아: 능선에서 발자국을 숨겼더라. 조용한 길이 어디로 이어지는지 확인하러 왔어.
  - 아르곤: 니아: 능선에서 발자국을 숨겼더라. 조용한 길이 어디로 이어지는지 확인하러 왔어.
- `e8c01407af4a59a3708c23f6::ko` (ko)
  - 원문: 니아: 보급창고를 그렇게 시끄럽게 털었으니, 가져간 물건이 어디에 쌓였는지 확인하러 왔어.
  - 아르곤: 니아: 보급창고를 그렇게 시끄럽게 털었으니, 가져간 물건이 어디에 쌓였는지 확인하러 왔어.
- `니아: 능선에서 발자국을 숨겼더라. 조용한 길이 어디로 이어지는지 확인하러 왔어.` (en)
  - 원문: Nia: You hid your tracks on the ridge. I came to see where that quiet path leads.
  - 아르곤: Nia: You hid your tracks on the ridge. I came to see where that quiet path leads.

### data/campaign_days.json#/day_17/completed_raid_summary_lines

- `79dc85aef3814605e000110a::ko` (ko)
  - 원문: 니아가 숨겨 둔 능선 정찰 흔적을 따라왔다.
  - 아르곤: 니아가 숨겨 둔 능선 정찰 흔적을 따라왔다.
- `2fb9745a54ca0a05b1a4d73b::ko` (ko)
  - 원문: 니아가 털린 보급창고의 운반 흔적을 따라왔다.
  - 아르곤: 니아가 털린 보급창고의 운반 흔적을 따라왔다.
- `니아가 숨겨 둔 능선 정찰 흔적을 따라왔다.` (en)
  - 원문: Nia followed the hidden traces of the ridge scouting mission.
  - 아르곤: Nia followed the hidden traces of the ridge scouting mission.

### data/campaign_days.json#/day_17/management_lines

- `4a33db70ce06776d53d528bb::ko` (ko)
  - 원문: 니아: 오늘은 한 번으로 끝내지 않을게. 두 번째 발소리까지 들을 수 있는지 보자.
  - 아르곤: 니아: 오늘은 한 번으로 끝내지 않을게. 두 번째 발소리까지 들을 수 있는지 보자.
- `16b23bf42e4503e6b54b591f::ko` (ko)
  - 원문: 골딘: 한 번 막았다고 장부를 덮지 마십시오. 오늘은 도둑이 서로 다른 시간에 들어옵니다.
  - 아르곤: 골딘: 한 번 막았다고 장부를 덮지 마십시오. 오늘은 도둑이 서로 다른 시간에 들어옵니다.
- `97eb5a78294f7138700a49c0::ko` (ko)
  - 원문: 고브: 입구 싸움은 푸딩에게 맡겨. 보라색 후드가 보이면 내가 끝까지 쫓는다.
  - 아르곤: 고브: 입구 싸움은 푸딩에게 맡겨. 보라색 후드가 보이면 내가 끝까지 쫓는다.

### data/campaign_days.json#/day_17/result_lines

- `defbad5c18d0386f3ba1093a::ko` (ko)
  - 원문: 니아의 재평가 완료: 실제 침투와 약탈 기록으로 등급을 판정했다. (day17_security_review_complete)
  - 아르곤: 니아의 재평가 완료: 실제 침투와 약탈 기록으로 등급을 판정했다. (day17_security_review_complete)
- `니아의 재평가 완료: 실제 침투와 약탈 기록으로 등급을 판정했다. (day17_security_review_complete)` (en)
  - 원문: Nia's reassessment complete: Grade determined by actual infiltration and looting records. (day17_security_review_complete)
  - 아르곤: Nia's reassessment complete: Grade determined by actual infiltration and looting records. (day17_security_review_complete)
- `니아의 재평가 완료: 실제 침투와 약탈 기록으로 등급을 판정했다. (day17_security_review_complete)` (zh_CN)
  - 원문: 妮娅复评完成：根据实际渗透与掠夺记录判定评级。(day17_security_review_complete)
  - 아르곤: 妮娅复评完成：根据实际渗透与掠夺记录判定评级。(day17_security_review_complete)

### STORY_D18_COMBAT_01

- `STORY_D18_COMBAT_01_001` (ko)
  - 원문: 어느 쪽을 골라도 앞은 막을게요!
  - 아르곤: 어느 쪽을 골라도 앞은 막을게요!
- `STORY_D18_COMBAT_01_002` (ko)
  - 원문: 숫자보다 역할을 봐! 오늘 우리가 남긴 위협이 뭔지 기억해!
  - 아르곤: 숫자보다 역할을 봐! 오늘 우리가 남긴 위협이 뭔지 기억해!
- `STORY_D18_COMBAT_01_003` (ko)
  - 원문: 그리고 보물 방도 기억해 주십시오!
  - 아르곤: 그리고 보물 방도 기억해 주십시오!

### STORY_D18_COMBAT_02

- `STORY_D18_COMBAT_02_001` (ko)
  - 원문: 가짜 장부가 먹혔어! 조사관은 빈 창고로 빠졌어!
  - 아르곤: 가짜 장부가 먹혔어! 조사관은 빈 창고로 빠졌어!
- `STORY_D18_COMBAT_02_002` (ko)
  - 원문: 왕국 도장은 속여도 우리 코는 못 속이지.
  - 아르곤: 왕국 도장은 속여도 우리 코는 못 속이지.
- `STORY_D18_COMBAT_02_003` (ko)
  - 원문: 알아. 그래서 코보다 먼저 네 발목을 보고 있었어!
  - 아르곤: 알아. 그래서 코보다 먼저 네 발목을 보고 있었어!

### STORY_D18_COMBAT_03

- `STORY_D18_COMBAT_03_001` (ko)
  - 원문: 갱도 병력 공백을 정문 전열로 보충한다!
  - 아르곤: 갱도 병력 공백을 정문 전열로 보충한다!
- `STORY_D18_COMBAT_03_002` (ko)
  - 원문: 저 방패, 문틀에 걸렸어!
  - 아르곤: 저 방패, 문틀에 걸렸어!
- `STORY_D18_COMBAT_03_003` (ko)
  - 원문: 밀어주지 마. 저 상태가 제일 방어하기 편해.
  - 아르곤: 밀어 주지 마! 걸려 있어야 굽기 제일 편해.

### STORY_D18_MANAGEMENT

- `STORY_D18_MANAGEMENT_001` (ko)
  - 원문: 왕국 봉쇄대가 세관 장부 길과 밀수 갱도를 동시에 조이고 있습니다.
  - 아르곤: 왕국 봉쇄대가 세관 장부 길과 밀수 갱도를 동시에 조이고 있습니다.
- `STORY_D18_MANAGEMENT_002` (ko)
  - 원문: 둘 다 막으면 안 돼?
  - 아르곤: 둘 다 막으면 안 돼?
- `STORY_D18_MANAGEMENT_011` (ko)
  - 원문: 네가 쓰던 갱도를 우리가 막아도 괜찮겠어?
  - 아르곤: 네가 쓰던 갱도를 우리가 막아도 괜찮겠어?

### STORY_D18_PRECOMBAT

- `STORY_D18_PRECOMBAT_001` (ko)
  - 원문: 좋아. 완벽하게 안전한 답은 없다. 우리가 감당할 수 있는 위협을 남긴다.
  - 아르곤: 좋아. 완벽하게 안전한 답은 없다. 우리가 감당할 수 있는 위협을 남긴다.
- `STORY_D18_PRECOMBAT_002` (ko)
  - 원문: 우리가 어느 길을 끊느냐에 따라, 오늘 정문으로 몰려올 얼굴도 달라집니다.
  - 아르곤: 우리가 어느 길을 끊느냐에 따라, 오늘 정문으로 몰려올 얼굴도 달라집니다.
- `STORY_D18_PRECOMBAT_011` (ko)
  - 원문: 로로가 썼지.
  - 아르곤: 로로가 썼지.

### STORY_D18_RESULT_WIN

- `STORY_D18_RESULT_WIN_001` (ko)
  - 원문: 선택한 적 역할에 맞춰 수비 조합을 바꾸며 봉쇄선을 돌파했습니다.
  - 아르곤: 남겨 둔 적 역할에 맞춰 수비를 바꿔 봉쇄선을 뚫었습니다.
- `STORY_D18_RESULT_WIN_002` (ko)
  - 원문: 적을 줄이는 것보다 어떤 적을 남길지 고르는 게 더 어렵네.
  - 아르곤: 적을 줄이는 것보다 누굴 남길지 고르는 게 더 어렵네.
- `STORY_D18_RESULT_WIN_011` (ko)
  - 원문: 봉쇄대가 후퇴하면서 명령서 하나를 잃어버렸어. 문제는 원본을 우리가 주웠다는 거야.
  - 아르곤: 봉쇄대가 물러나면서 명령서 하나를 흘렸어. 문제는 우리가 주운 게 원본이야.

### data/campaign_days.json#/day_18/combat_start_lines

- `e4db8aad5fff152982109a2a::ko` (ko)
  - 원문: 바티: 선택한 봉쇄 대응이 적용됐습니다. 적 숫자가 아니라 남긴 적의 역할을 확인하십시오.
  - 아르곤: 바티: 선택한 봉쇄 대응이 적용됐습니다. 적 숫자가 아니라 남긴 적의 역할을 확인하십시오.
- `바티: 선택한 봉쇄 대응이 적용됐습니다. 적 숫자가 아니라 남긴 적의 역할을 확인하십시오.` (en)
  - 원문: Bati: Your blockade response is in effect. Check the roles of the enemies left, not just their numbers.
  - 아르곤: Bati: Your blockade response is in effect. Check the roles of the enemies left, not just their numbers.
- `바티: 선택한 봉쇄 대응이 적용됐습니다. 적 숫자가 아니라 남긴 적의 역할을 확인하십시오.` (zh_CN)
  - 원문: 巴蒂：选定的封锁应对已生效。请关注留下敌人的职责，而不只是数量。
  - 아르곤: 巴蒂：选定的封锁应对已生效。请关注留下敌人的职责，而不只是数量。

### data/campaign_days.json#/day_18/management_lines

- `c95b869ffaa96b610c5023dc::ko` (ko)
  - 원문: 바티: 왕국 봉쇄대가 장부 길과 밀수 갱도를 동시에 막고 있습니다. 한쪽을 속이면 다른 쪽 병력은 그대로 옵니다.
  - 아르곤: 바티: 왕국 봉쇄대가 장부 길과 밀수 갱도를 동시에 막고 있습니다. 한쪽을 속이면 다른 쪽 병력은 그대로 옵니다.
- `de6a359786425ec84d10ddfa::ko` (ko)
  - 원문: 로로: 가짜 장부를 흘리면 조사관은 빠지지만 도둑 둘이 옵니다. 갱도를 막으면 도둑 하나가 빠지고 방패병이 하나 늘어납니다.
  - 아르곤: 로로: 가짜 장부를 흘리면 조사관은 빠지지만 도둑 둘이 옵니다. 갱도를 막으면 도둑 하나가 빠지고 방패병이 하나 늘어납니다.
- `08660c997059d89be7735127::ko` (ko)
  - 원문: 바티: 어제 등급과 현재 몬스터 조합을 보고, 우리가 상대하기 편한 위협을 남기십시오.
  - 아르곤: 바티: 어제 등급과 현재 몬스터 조합을 보고, 우리가 상대하기 편한 위협을 남기십시오.

### data/campaign_days.json#/day_18/result_lines

- `92c1f8f33fe2a7e63d629ce9::ko` (ko)
  - 원문: 봉쇄선 돌파: 선택한 적 역할에 맞춰 수비 조합을 바꾸며 왕국 보급 추적을 끊었다. (day18_blockade_broken)
  - 아르곤: 봉쇄선 돌파: 선택한 적 역할에 맞춰 수비 조합을 바꾸며 왕국 보급 추적을 끊었다. (day18_blockade_broken)
- `봉쇄선 돌파: 선택한 적 역할에 맞춰 수비 조합을 바꾸며 왕국 보급 추적을 끊었다. (day18_blockade_broken)` (en)
  - 원문: Blockade broken: Adapted the defense lineup to the chosen enemy roles and disrupted the kingdom's supply tracking. (day18_blockade_broken)
  - 아르곤: Blockade broken: Adapted the defense lineup to the chosen enemy roles and disrupted the kingdom's supply tracking. (day18_blockade_broken)
- `봉쇄선 돌파: 선택한 적 역할에 맞춰 수비 조합을 바꾸며 왕국 보급 추적을 끊었다. (day18_blockade_broken)` (zh_CN)
  - 원문: 突破封锁线：按所选敌人的职责调整防守组合，切断了王国的补给追踪。(day18_blockade_broken)
  - 아르곤: 突破封锁线：按所选敌人的职责调整防守组合，切断了王国的补给追踪。(day18_blockade_broken)

### data/campaign_days.json#/day_18/security_grade_management_lines

- `c65b12c983332d7b7c27b1aa::ko` (ko)
  - 원문: 니아: A면 추격은 됐지만 문 앞까지 내줬어. 오늘 도둑을 남길지는 신중히 골라.
  - 아르곤: 니아: A면 추격은 됐지만 문 앞까지 내줬어. 오늘 도둑을 남길지는 신중히 골라.
- `a7e57a67522dd832a6025e87::ko` (ko)
  - 원문: 니아: 보물까지 손이 닿았던 C야. 밀수 갱도를 닫으면 도둑 하나는 돌려보낼 수 있어.
  - 아르곤: 니아: 보물까지 손이 닿았던 C야. 밀수 갱도를 닫으면 도둑 하나는 돌려보낼 수 있어.
- `11ee27b2a04f37decaedf665::ko` (ko)
  - 원문: 니아: D를 받고도 도둑 둘을 남기면 장부가 아니라 보물창고가 비게 될걸.
  - 아르곤: 니아: D를 받고도 도둑 둘을 남기면 장부가 아니라 보물창고가 비게 될걸.

### data/campaign_days.json#/day_18/security_grade_summary_lines

- `020d17911486746a7b9c0fc7::ko` (ko)
  - 원문: 지난 보안 평가 A: 도둑 대응은 가능하지만 보물 방 길목을 다시 확인해야 한다.
  - 아르곤: 지난 보안 평가 A: 도둑 대응은 가능하지만 보물 방 길목을 다시 확인해야 한다.
- `9b3cb3fca3d6b367192fbdbb::ko` (ko)
  - 원문: 지난 보안 평가 C: 도둑 수를 줄이는 작전이 유리하다.
  - 아르곤: 지난 보안 평가 C: 도둑 수를 줄이는 작전이 유리하다.
- `1878cc7f8bf703026dd94fa9::ko` (ko)
  - 원문: 지난 보안 평가 D: 밀수 갱도를 막아 도둑부터 줄이는 편이 안전하다.
  - 아르곤: 지난 보안 평가 D: 밀수 갱도를 막아 도둑부터 줄이는 편이 안전하다.

### STORY_D19_COMBAT_01

- `STORY_D19_COMBAT_01_001` (ko)
  - 원문: 초반 선발대 진입! 어제 남긴 흔적대로 구성이 달라졌어!
  - 아르곤: 선발대 진입! 어제 흘린 미끼를 물고 구성을 바꿔 왔어!
- `STORY_D19_COMBAT_01_002` (ko)
  - 원문: 예상한 쪽부터 끊어. 후방 병력은 남겨!
  - 아르곤: 예상한 쪽부터 끊어. 후방 병력은 남겨!
- `STORY_D19_COMBAT_01_003` (ko)
  - 원문: 앞은 아직 괜찮아요! 곱은 금고 길목으로 돌아가요!
  - 아르곤: 앞은 아직 괜찮아요! 곱은 금고 길목으로 돌아가요!

### STORY_D19_COMBAT_02

- `STORY_D19_COMBAT_02_001` (ko)
  - 원문: 안 돼. 다음 발소리는 전열이 아니야. 숨 한번 고르면 회수 도둑이 들어와.
  - 아르곤: 안 돼. 다음 발소리는 전열이 아니야. 숨 한번 고르면 회수 도둑이 들어와.
- `STORY_D19_COMBAT_02_002` (ko)
  - 원문: 알았어. 보라색 후드 확인!
  - 아르곤: 알았어. 보라색 후드 확인!
- `STORY_D19_COMBAT_02_003` (ko)
  - 원문: 금화는 건드리지 않는다! 명령서만 회수해!
  - 아르곤: 금화는 건드리지 않는다! 명령서만 회수해!

### STORY_D19_COMBAT_03

- `STORY_D19_COMBAT_03_001` (ko)
  - 원문: 모욕은 나중에 받아. 회수대장도 따라온다.
  - 아르곤: 모욕은 나중에 받아. 회수대장도 따라온다.
- `STORY_D19_COMBAT_03_002` (ko)
  - 원문: 회수대장 접근. 추격을 끝낸 병력부터 입구 전열로 복귀시키십시오.
  - 아르곤: 회수대장 접근. 추격을 끝낸 병력부터 입구 전열로 복귀시키십시오.
- `STORY_D19_COMBAT_03_003` (ko)
  - 원문: 곱은 돌아오고, 푸딩은 한 걸음만 더 버텨! 핀은 대장에게 화력을 모아!
  - 아르곤: 곱은 돌아오고, 푸딩은 한 걸음만 더 버텨! 핀은 대장에게 화력을 모아!

### STORY_D19_MANAGEMENT

- `STORY_D19_MANAGEMENT_001` (ko)
  - 원문: 어제 주운 봉쇄 명령서 원본, 지금 보물 보관실에 있어.
  - 아르곤: 어제 주운 봉쇄 명령서 원본, 지금 보물 보관실에 있어.
- `STORY_D19_MANAGEMENT_002` (ko)
  - 원문: 종이 한 장을 왜 금고에 넣었지?
  - 아르곤: 종이 한 장을 왜 금고에 넣었지?
- `STORY_D19_MANAGEMENT_011` (ko)
  - 원문: 하지만 뒤에 오는 회수 도둑과 대장은 똑같죠?
  - 아르곤: 하지만 뒤에 오는 회수 도둑과 대장은 똑같죠?

### STORY_D19_PRECOMBAT

- `STORY_D19_PRECOMBAT_001` (ko)
  - 원문: 처음 오는 병력은 어제 선택에 맞춰 막는다. 곱은 후반 추격할 힘을 남겨.
  - 아르곤: 처음 오는 병력은 어제 선택에 맞춰 막는다. 곱은 후반 추격할 힘을 남겨.
- `STORY_D19_PRECOMBAT_002` (ko)
  - 원문: 종이 훔치는 도둑도 도둑은 도둑이지.
  - 아르곤: 종이 훔치는 도둑도 도둑은 도둑이지.
- `STORY_D19_PRECOMBAT_011` (ko)
  - 원문: 오늘은 저희가 종이도 골딘도 같이 지킬게요.
  - 아르곤: 오늘은 저희가 종이도 골딘도 같이 지킬게요.

### STORY_D19_RESULT_WIN

- `STORY_D19_RESULT_WIN_001` (ko)
  - 원문: 봉쇄 명령서 수호 완료. 왕국의 추적 경로도 끊겼습니다.
  - 아르곤: 봉쇄 명령서 수호 완료. 왕국의 추적 경로도 끊겼습니다.
- `STORY_D19_RESULT_WIN_002` (ko)
  - 원문: 구겨진 모서리 외 손실은 없습니다.
  - 아르곤: 구겨진 모서리 외 손실은 없습니다.
- `STORY_D19_RESULT_WIN_011` (ko)
  - 원문: 명령서 뒷면에서 보급 책임자 서명을 찾았습니다. 로만이라는 이름입니다.
  - 아르곤: 명령서 뒷면에서 보급 책임자 서명을 찾았습니다. 로만이라는 이름입니다.

### data/campaign_days.json#/day_19/combat_start_lines

- `ddccca457d84d5d16a9cdc66::ko` (ko)
  - 원문: 바티: 선발대, 회수 도둑, 회수대장 순서입니다. 첫 교전 뒤 고블린의 위치를 다시 확인하십시오.
  - 아르곤: 바티: 선발대, 회수 도둑, 회수대장 순서입니다. 첫 교전 뒤 고블린의 위치를 다시 확인하십시오.
- `바티: 선발대, 회수 도둑, 회수대장 순서입니다. 첫 교전 뒤 고블린의 위치를 다시 확인하십시오.` (en)
  - 원문: Bati: Vanguard, retrieval thief, retrieval captain—in that order. Check the goblins' positions again after the first engagement.
  - 아르곤: Bati: Vanguard, retrieval thief, retrieval captain—in that order. Check the goblins' positions again after the first engagement.
- `바티: 선발대, 회수 도둑, 회수대장 순서입니다. 첫 교전 뒤 고블린의 위치를 다시 확인하십시오.` (zh_CN)
  - 원문: 巴蒂：顺序是先遣队、回收盗贼、回收队长。首次交战后，请重新确认哥布林的位置。
  - 아르곤: 巴蒂：顺序是先遣队、回收盗贼、回收队长。首次交战后，请重新确认哥布林的位置。

### data/campaign_days.json#/day_19/combat_timed_lines/0

- `d555bca33d5e5ed54532b107::ko` (ko)
  - 원문: 니아: 다음 발소리는 전열이 아니야. 명령서를 노리는 회수 도둑이 6초 뒤 들어와.
  - 아르곤: 니아: 다음 발소리는 전열이 아니야. 명령서를 노리는 회수 도둑이 6초 뒤 들어와.
- `니아: 다음 발소리는 전열이 아니야. 명령서를 노리는 회수 도둑이 6초 뒤 들어와.` (en)
  - 원문: Nia: Those next footsteps aren't frontline troops. A retrieval thief after the orders arrives in 6 seconds.
  - 아르곤: Nia: Those next footsteps aren't frontline troops. A retrieval thief after the orders arrives in 6 seconds.
- `니아: 다음 발소리는 전열이 아니야. 명령서를 노리는 회수 도둑이 6초 뒤 들어와.` (zh_CN)
  - 원문: 妮娅：下一阵脚步声不是前线部队。瞄准命令书的回收盗贼，6秒后就会进来。
  - 아르곤: 妮娅：下一阵脚步声不是前线部队。瞄准命令书的回收盗贼，6秒后就会进来。

### data/campaign_days.json#/day_19/combat_timed_lines/1

- `6dbcd627cf9a7f35481c20c0::ko` (ko)
  - 원문: 바티: 회수대장 접근. 도둑 추격을 끝낸 병력부터 입구 전열로 복귀시키십시오.
  - 아르곤: 바티: 회수대장 접근. 도둑 추격을 끝낸 병력부터 입구 전열로 복귀시키십시오.
- `바티: 회수대장 접근. 도둑 추격을 끝낸 병력부터 입구 전열로 복귀시키십시오.` (en)
  - 원문: Bati: Retrieval captain approaching. Return troops to the entrance front line as soon as they finish chasing the thief.
  - 아르곤: Bati: Retrieval captain approaching. Return troops to the entrance front line as soon as they finish chasing the thief.
- `바티: 회수대장 접근. 도둑 추격을 끝낸 병력부터 입구 전열로 복귀시키십시오.` (zh_CN)
  - 원문: 巴蒂：回收队长正在接近。请让完成盗贼追击的兵力先返回入口前线。
  - 아르곤: 巴蒂：回收队长正在接近。请让完成盗贼追击的兵力先返回入口前线。

### data/campaign_days.json#/day_19/completed_raid_combat_start_lines

- `38d13eb3b5e25982f532f90f::ko` (ko)
  - 원문: 아이리스: 가짜 좌표는 끝입니다. 조사관 둘이 길을 확인하며 들어갑니다.
  - 아르곤: 아이리스: 가짜 좌표는 끝입니다. 조사관 둘이 길을 확인하며 들어갑니다.
- `0e91af1ca90fe1d8fa64f21e::ko` (ko)
  - 원문: 바티: 예상대로 정문 방패병이 둘입니다. 한곳에 묶인 사이 후발대를 놓치지 마십시오.
  - 아르곤: 바티: 예상대로 정문 방패병이 둘입니다. 한곳에 묶인 사이 후발대를 놓치지 마십시오.
- `바티: 예상대로 정문 방패병이 둘입니다. 한곳에 묶인 사이 후발대를 놓치지 마십시오.` (en)
  - 원문: Bati: As expected, two shieldbearers at the front gate. Don't miss the reinforcements while you're tied down there.
  - 아르곤: Bati: As expected, two shieldbearers at the front gate. Don't miss the reinforcements while you're tied down there.

### data/campaign_days.json#/day_19/completed_raid_enemy_notice_lines

- `863d96b3e1ca60916fd93e7d::ko` (ko)
  - 원문: 출현: 조사관 2 + 회수 도둑 + 회수대장
  - 아르곤: 출현: 조사관 2 + 회수 도둑 + 회수대장
- `bfb289f8ff38ddf7c4f31e92::ko` (ko)
  - 원문: 출현: 방패병 2 + 회수 도둑 + 회수대장
  - 아르곤: 출현: 방패병 2 + 회수 도둑 + 회수대장
- `출현: 방패병 2 + 회수 도둑 + 회수대장` (en)
  - 원문: Enemies: 2 Shieldbearers + Retrieval Thief + Retrieval Captain
  - 아르곤: Enemies: 2 Shieldbearers + Retrieval Thief + Retrieval Captain

### data/campaign_days.json#/day_19/completed_raid_management_lines

- `70cff31f42a3a974ec5abf9f::ko` (ko)
  - 원문: 아이리스: 세관 기록이 전부 가짜였군요. 이번에는 조사관 둘이 직접 명령서를 회수하겠습니다.
  - 아르곤: 아이리스: 세관 기록이 전부 가짜였군요. 이번에는 조사관 둘이 직접 명령서를 회수하겠습니다.
- `70ad642a5ed4485d1d06ab6c::ko` (ko)
  - 원문: 바티: 무너뜨린 갱도 대신 왕국 방패병이 정문을 굳혔습니다. 회수대가 그 벽 뒤에서 접근합니다.
  - 아르곤: 바티: 무너뜨린 갱도 대신 왕국 방패병이 정문을 굳혔습니다. 회수대가 그 벽 뒤에서 접근합니다.
- `바티: 무너뜨린 갱도 대신 왕국 방패병이 정문을 굳혔습니다. 회수대가 그 벽 뒤에서 접근합니다.` (en)
  - 원문: Bati: With the tunnel collapsed, Kingdom Shieldbearers have fortified the front gate approach. The retrieval squad advances behind that wall.
  - 아르곤: Bati: With the tunnel collapsed, Kingdom Shieldbearers have fortified the front gate approach. The retrieval squad advances behind that wall.

### data/campaign_days.json#/day_19/completed_raid_result_lines

- `343e471be6f9ecd9822761aa::ko` (ko)
  - 원문: 가짜 장부 후속전: 역추적 조사관과 명령서 회수대를 모두 격퇴했다. (day19_manifest_aftermath)
  - 아르곤: 가짜 장부 후속전: 역추적 조사관과 명령서 회수대를 모두 격퇴했다. (day19_manifest_aftermath)
- `d293cfacea9a73dfa9cb42f4::ko` (ko)
  - 원문: 갱도 봉쇄 후속전: 정문 방패대와 명령서 회수대를 모두 격퇴했다. (day19_tunnel_aftermath)
  - 아르곤: 갱도 봉쇄 후속전: 정문 방패대와 명령서 회수대를 모두 격퇴했다. (day19_tunnel_aftermath)
- `가짜 장부 후속전: 역추적 조사관과 명령서 회수대를 모두 격퇴했다. (day19_manifest_aftermath)` (en)
  - 원문: False ledger aftermath: Repelled both the backtracking investigators and the orders retrieval squad. (day19_manifest_aftermath)
  - 아르곤: False ledger aftermath: Repelled both the backtracking investigators and the orders retrieval squad. (day19_manifest_aftermath)

### data/campaign_days.json#/day_19/completed_raid_summary_lines

- `bffdad5304756fa8a297c9fb::ko` (ko)
  - 원문: 가짜 장부에 속았던 조사관 둘이 선발대로 온다.
  - 아르곤: 가짜 장부에 속았던 조사관 둘이 선발대로 온다.
- `408a3077882b6bb3dc62c56a::ko` (ko)
  - 원문: 막힌 갱도를 포기한 방패병 둘이 정문으로 온다.
  - 아르곤: 막힌 갱도를 포기한 방패병 둘이 정문으로 온다.
- `가짜 장부에 속았던 조사관 둘이 선발대로 온다.` (en)
  - 원문: The two investigators fooled by the false ledger arrive as the vanguard.
  - 아르곤: The two investigators fooled by the false ledger arrive as the vanguard.

### data/campaign_days.json#/day_19/management_lines

- `e15d96b757f2c4c54d5c29a0::ko` (ko)
  - 원문: 니아: 왕국 봉쇄 명령서 원본이 보물 보관실에 있어. 오늘 보라색 후드는 금화보다 그 종이를 먼저 노릴 거야.
  - 아르곤: 니아: 왕국 봉쇄 명령서 원본이 보물 보관실에 있어. 오늘 보라색 후드는 금화보다 그 종이를 먼저 노릴 거야.
- `c8878465acad6bf6ad24cbde::ko` (ko)
  - 원문: 바티: 전날 선택 때문에 초반 선발대만 달라집니다. 후반 회수 도둑과 대장의 도착 순서는 같습니다.
  - 아르곤: 바티: 전날 선택 때문에 초반 선발대만 달라집니다. 후반 회수 도둑과 대장의 도착 순서는 같습니다.
- `24996610ba575c7706c99887::ko` (ko)
  - 원문: 바티: 전열을 모두 입구에 묶지 마십시오. 36초부터 보물 방 추격 병력이 필요합니다.
  - 아르곤: 바티: 전열을 모두 입구에 묶지 마십시오. 36초부터 보물 방 추격 병력이 필요합니다.

### data/campaign_days.json#/day_19/result_lines

- `2ab50252c4c0fc71feb04d5a::ko` (ko)
  - 원문: 봉쇄 명령서 수호: 전날 작전의 후속대를 막고 왕국의 추적 경로를 끊었다. (day19_recovery_team_defeated)
  - 아르곤: 봉쇄 명령서 수호: 전날 작전의 후속대를 막고 왕국의 추적 경로를 끊었다. (day19_recovery_team_defeated)
- `봉쇄 명령서 수호: 전날 작전의 후속대를 막고 왕국의 추적 경로를 끊었다. (day19_recovery_team_defeated)` (en)
  - 원문: Blockade orders protected: Repelled the follow-up force from yesterday's operation and cut off the kingdom's pursuit route. (day19_recovery_team_defeated)
  - 아르곤: Blockade orders protected: Repelled the follow-up force from yesterday's operation and cut off the kingdom's pursuit route. (day19_recovery_team_defeated)
- `봉쇄 명령서 수호: 전날 작전의 후속대를 막고 왕국의 추적 경로를 끊었다. (day19_recovery_team_defeated)` (zh_CN)
  - 원문: 守护封锁命令：拦住前一天作战引来的后续部队，切断了王国的追踪路线。(day19_recovery_team_defeated)
  - 아르곤: 守护封锁命令：拦住前一天作战引来的后续部队，切断了王国的追踪路线。(day19_recovery_team_defeated)

### STORY_D20_COMBAT_01

- `STORY_D20_COMBAT_01_001` (ko)
  - 원문: 첫 공병이 전선에서 빠졌습니다. 어느 방으로 향하는지 보십시오.
  - 아르곤: 첫 공병이 전선에서 빠졌습니다. 어느 방으로 향하는지 보십시오.
- `STORY_D20_COMBAT_01_002` (ko)
  - 원문: 작동 시설 확인. 무력화 작업 시작!
  - 아르곤: 작동 시설 확인. 무력화 작업 시작!
- `STORY_D20_COMBAT_01_003` (ko)
  - 원문: 남의 시설 만지기 전에 사용 신청서부터 써!
  - 아르곤: 남의 시설 만지기 전에 사용 신청서부터 써!

### STORY_D20_COMBAT_02

- `STORY_D20_COMBAT_02_001` (ko)
  - 원문: 방패병이 붙었어요! 곱이 돌아올 때까지 제가 잡고 있을게요!
  - 아르곤: 방패병이 붙었어요! 곱이 돌아올 때까지 제가 잡고 있을게요!
- `STORY_D20_COMBAT_02_002` (ko)
  - 원문: 저쪽은 이미 멈췄다! 다른 방으로 간다!
  - 아르곤: 저쪽은 이미 멈췄다! 다른 방으로 간다!
- `STORY_D20_COMBAT_02_003` (ko)
  - 원문: 둘이 다른 곳으로 갈라져. 마왕님, 어느 쪽부터?
  - 아르곤: 둘이 다른 곳으로 갈라져. 마왕님, 어느 쪽부터?

### STORY_D20_COMBAT_03

- `STORY_D20_COMBAT_03_001` (ko)
  - 원문: 곧 지휘선에 합류합니다. 부상 보고서와 방어 물자는 제 양식대로 다시 배부합니다.
  - 아르곤: 곧 지휘선에 합류합니다. 부상 보고서와 방어 물자는 제 양식대로 다시 배부합니다.
- `STORY_D20_COMBAT_03_002` (ko)
  - 원문: 회복에도 양식이 필요해?
  - 아르곤: 회복에도 양식이 필요해?
- `STORY_D20_COMBAT_03_003` (ko)
  - 원문: 미작성자는 지급 대상에서 제외됩니다.
  - 아르곤: 미작성자는 지급 대상에서 제외됩니다.

### STORY_D20_MANAGEMENT

- `STORY_D20_MANAGEMENT_001` (ko)
  - 원문: 왕좌 공격 기록보다 병영과 감시초소 작동 시간을 먼저 조사했습니다.
  - 아르곤: 왕좌 공격 기록보다 병영과 감시초소 가동 시간부터 조사했습니다.
- `STORY_D20_MANAGEMENT_002` (ko)
  - 원문: 남의 집 시설 사용 시간까지 적어갔어?
  - 아르곤: 남의 성 시설 쓰는 시간까지 적어갔어?
- `STORY_D20_MANAGEMENT_011` (ko)
  - 원문: 무서운 사람이네.
  - 아르곤: 무서운 사람이네.

### STORY_D20_PRECOMBAT

- `STORY_D20_PRECOMBAT_001` (ko)
  - 원문: 첫 공병이 시설로 빠지고, 전열이 흔들릴 때쯤 두 번째가 다른 방을 노릴 겁니다. 움직이는 방향을 놓치지 마십시오.
  - 아르곤: 첫 공병이 시설로 빠지고, 전열이 흔들릴 때쯤 두 번째가 다른 방을 노릴 겁니다. 움직이는 방향을 놓치지 마십시오.
- `STORY_D20_PRECOMBAT_002` (ko)
  - 원문: 한 명을 놓치면 시설이 계속 멈춰요?
  - 아르곤: 한 명을 놓치면 시설이 계속 멈춰요?
- `STORY_D20_PRECOMBAT_011` (ko)
  - 원문: 개별 적이 아니라 전투 순서를 보고 계시는군요.
  - 아르곤: 개별 적이 아니라 전투 순서를 보고 계시는군요.

### STORY_D20_RESULT_WIN

- `STORY_D20_RESULT_WIN_001` (ko)
  - 원문: 공병 연락 두절, 방호 물자 소진, 지휘선 붕괴… 수치가 맞지 않는군요.
  - 아르곤: 공병 연락 두절, 방호 물자 소진, 지휘선 붕괴… 수치가 맞지 않는군요.
- `STORY_D20_RESULT_WIN_002` (ko)
  - 원문: 싸움이 늘 장부대로 끝나진 않거든.
  - 아르곤: 싸움이 늘 장부대로 끝나진 않거든.
- `STORY_D20_RESULT_WIN_011` (ko)
  - 원문: 마왕님, 성이 움직여요. 벽도, 시설도 전부 달라지고 있어요!
  - 아르곤: 마왕님, 성이 움직여요. 벽도, 시설도 전부 달라지고 있어요!

### data/campaign_days.json#/day_20/combat_start_lines

- `82ce4882fd1dbd0ab1580aa2::ko` (ko)
  - 원문: 바티: 공병이 시설을 목표로 정했습니다. 목표 표시를 보고 추격할 부하를 돌리십시오.
  - 아르곤: 바티: 공병이 시설을 목표로 정했습니다. 목표 표시를 보고 추격할 부하를 돌리십시오.
- `바티: 공병이 시설을 목표로 정했습니다. 목표 표시를 보고 추격할 부하를 돌리십시오.` (en)
  - 원문: Bati: An engineer has selected a facility. Check the target marker and redirect a minion to pursue.
  - 아르곤: Bati: An engineer has selected a facility. Check the target marker and redirect a minion to pursue.
- `바티: 공병이 시설을 목표로 정했습니다. 목표 표시를 보고 추격할 부하를 돌리십시오.` (zh_CN)
  - 원문: 巴蒂：工兵已选定目标设施。请查看目标标记，调派部下追击。
  - 아르곤: 巴蒂：工兵已选定目标设施。请查看目标标记，调派部下追击。

### data/campaign_days.json#/day_20/combat_timed_lines/0

- `dc9aae5f7c6d7b939a0b7248::ko` (ko)
  - 원문: 바티: 첫 공병이 5초 뒤 진입합니다. 지도에 표시된 목표 시설을 확인하십시오.
  - 아르곤: 바티: 첫 공병이 5초 뒤 진입합니다. 지도에 표시된 목표 시설을 확인하십시오.
- `바티: 첫 공병이 5초 뒤 진입합니다. 지도에 표시된 목표 시설을 확인하십시오.` (en)
  - 원문: Bati: The first engineer enters in 5 seconds. Check the target facility marked on the map.
  - 아르곤: Bati: The first engineer enters in 5 seconds. Check the target facility marked on the map.
- `바티: 첫 공병이 5초 뒤 진입합니다. 지도에 표시된 목표 시설을 확인하십시오.` (zh_CN)
  - 원문: 巴蒂：首名工兵将在5秒后进入。请确认地图上标出的目标设施。
  - 아르곤: 巴蒂：首名工兵将在5秒后进入。请确认地图上标出的目标设施。

### data/campaign_days.json#/day_20/combat_timed_lines/1

- `e4a9d675949a6e63f39e59d7::ko` (ko)
  - 원문: 아이리스: 두 번째 공병이 5초 뒤 진입합니다. 이미 멈춘 시설은 건너뛰고 다른 시설을 찾을 겁니다.
  - 아르곤: 아이리스: 두 번째 공병이 5초 뒤 진입합니다. 이미 멈춘 시설은 건너뛰고 다른 시설을 찾을 겁니다.
- `아이리스: 두 번째 공병이 5초 뒤 진입합니다. 이미 멈춘 시설은 건너뛰고 다른 시설을 찾을 겁니다.` (en)
  - 원문: Iris: The second engineer enters in 5 seconds. They'll skip disabled facilities and find another.
  - 아르곤: Iris: The second engineer enters in 5 seconds. They'll skip disabled facilities and find another.
- `아이리스: 두 번째 공병이 5초 뒤 진입합니다. 이미 멈춘 시설은 건너뛰고 다른 시설을 찾을 겁니다.` (zh_CN)
  - 원문: 艾莉丝：第二名工兵5秒后进入。他会跳过已停运的设施，寻找另一座。
  - 아르곤: 艾莉丝：第二名工兵5秒后进入。他会跳过已停运的设施，寻找另一座。

### data/campaign_days.json#/day_20/combat_timed_lines/2

- `c7b782bafb08546332ac7b7f::ko` (ko)
  - 원문: 로만: 5초 뒤 지휘선에 합류합니다. 부상 보고서와 방어 물자는 제 양식대로 다시 배부합니다.
  - 아르곤: 로만: 5초 뒤 지휘선에 합류합니다. 부상 보고서와 방어 물자는 제 양식대로 다시 배부합니다.
- `로만: 5초 뒤 지휘선에 합류합니다. 부상 보고서와 방어 물자는 제 양식대로 다시 배부합니다.` (en)
  - 원문: Roman: Joining the command line in 5 seconds. Injury reports and defense supplies will be reissued using my forms.
  - 아르곤: Roman: Joining the command line in 5 seconds. Injury reports and defense supplies will be reissued using my forms.
- `로만: 5초 뒤 지휘선에 합류합니다. 부상 보고서와 방어 물자는 제 양식대로 다시 배부합니다.` (zh_CN)
  - 원문: 罗曼：5秒后加入指挥线。伤情报告和防御物资将按我的表格重新发放。
  - 아르곤: 罗曼：5秒后加入指挥线。伤情报告和防御物资将按我的表格重新发放。

### data/campaign_days.json#/day_20/management_lines

- `422ea1152fc7e39c6b3fbd00::ko` (ko)
  - 원문: 아이리스: 왕좌 공격 기록보다 병영과 감시초소의 작동 시간을 먼저 조사했습니다. 오늘은 왕국 공병이 그 장치를 멈출 겁니다.
  - 아르곤: 아이리스: 왕좌 공격 기록보다 병영과 감시초소의 작동 시간을 먼저 조사했습니다. 오늘은 왕국 공병이 그 장치를 멈출 겁니다.
- `81f3fd6915998d9a878054fb::ko` (ko)
  - 원문: 바티: 공병은 가장 가까운 작동 중 시설을 목표로 삼습니다. 목표 시설은 전투 지도와 시설 효과 패널에 즉시 표시됩니다.
  - 아르곤: 바티: 공병은 가장 가까운 작동 중 시설을 목표로 삼습니다. 목표 시설은 전투 지도와 시설 효과 패널에 즉시 표시됩니다.
- `6472a01c368597edd972fa10::ko` (ko)
  - 원문: 바티: 첫 공병은 15초, 두 번째는 36초입니다. 한 명을 놓치더라도 무력화는 10초 뒤 자동으로 풀립니다.
  - 아르곤: 바티: 첫 공병은 15초, 두 번째는 36초입니다. 한 명을 놓치더라도 무력화는 10초 뒤 자동으로 풀립니다.

### data/campaign_days.json#/day_20/result_lines

- `60c7fb8fb63261bda7a23077::ko` (ko)
  - 원문: 왕국 공병 격퇴: 시설 교란 부대를 막고 방어 기능을 복구했다. (day20_engineers_repulsed)
  - 아르곤: 왕국 공병 격퇴: 시설 교란 부대를 막고 방어 기능을 복구했다. (day20_engineers_repulsed)
- `c38bbe342672b36924455437::ko` (ko)
  - 원문: 보급 지휘 격파: 로만의 회복·방호 명령을 끊고 장기전 계획을 무너뜨렸다. (day20_roman_supply_broken)
  - 아르곤: 보급 지휘 격파: 로만의 회복·방호 명령을 끊고 장기전 계획을 무너뜨렸다. (day20_roman_supply_broken)
- `9dc1d13a010f72c2e0b86294::ko` (ko)
  - 원문: 3장 클리어: 왕국은 마왕성을 전투 요새로 재분류했다. (chapter_three_clear)
  - 아르곤: 3장 클리어: 왕국은 마왕성을 전투 요새로 재분류했다. (chapter_three_clear)

### STORY_D21_COMBAT_01

- `STORY_D21_COMBAT_01_001` (ko)
  - 원문: 셀렌의 지휘 표식이 켜졌습니다. 왕국군 전체 속도가 상승합니다.
  - 아르곤: 셀렌의 지휘 표식이 켜져, 왕국군 전체가 빨라집니다.
- `STORY_D21_COMBAT_01_002` (ko)
  - 원문: 방패대는 전열 고정. 탐험대는 빈 갈래로 진군.
  - 아르곤: 방패대는 전열 고정. 탐험대는 빈 갈래로 진군.
- `STORY_D21_COMBAT_01_003` (ko)
  - 원문: 곱, 셀렌을 물어. 푸딩은 방패병을 붙잡고, 핀은 방패 뒤를 쏴.
  - 아르곤: 곱, 셀렌을 물어! 푸딩은 방패병을 잡고, 핀은 방패 뒤를 쏴!

### STORY_D21_COMBAT_02

- `STORY_D21_COMBAT_02_001` (ko)
  - 원문: 방패가 무거운 건 알겠는데, 왜 나한테 기대는 거야!
  - 아르곤: 방패가 무거운 건 알겠는데, 왜 나한테 기대는 거야!
- `STORY_D21_COMBAT_02_002` (ko)
  - 원문: 밀리지 않으려면 앞으로 기대야 하니까!
  - 아르곤: 밀리지 않으려면 앞으로 기대야 하니까!
- `STORY_D21_COMBAT_02_003` (ko)
  - 원문: 그건 네 사정이잖아!
  - 아르곤: 그건 네 사정이잖아!

### STORY_D21_COMBAT_03

- `STORY_D21_COMBAT_03_001` (ko)
  - 원문: 추격과 전열을 즉석에서 분리했군요. 로만의 보고보다 반응이 빠릅니다.
  - 아르곤: 추격과 전열을 즉석에서 분리했군요. 로만의 보고보다 반응이 빠릅니다.
- `STORY_D21_COMBAT_03_002` (ko)
  - 원문: 보고서는 어제의 성을 적는 거야. 우리는 오늘도 바뀐다.
  - 아르곤: 보고서는 어제의 성을 적는 거야. 우리는 오늘도 바뀐다.
- `STORY_D21_COMBAT_03_003` (ko)
  - 원문: 방패병, 곧 합류한다. 곱의 진입로를 막아라.
  - 아르곤: 방패병, 곧 합류한다. 곱의 진입로를 막아라.

### STORY_D21_COMBAT_04

- `STORY_D21_COMBAT_04_001` (ko)
  - 원문: 쓰러뜨리면 특별 수당을 검토하겠습니다.
  - 아르곤: 쓰러뜨리면 특별 수당을 검토하겠습니다.
- `STORY_D21_COMBAT_04_002` (ko)
  - 원문: 진짜?
  - 아르곤: 진짜?
- `STORY_D21_COMBAT_04_003` (ko)
  - 원문: 검토만 합니다.
  - 아르곤: 검토만 합니다.

### STORY_D21_COMBAT_05

- `STORY_D21_COMBAT_05_001` (ko)
  - 원문: 셀렌의 지휘가 남아 있다면 기록 회수도 빨라집니다.
  - 아르곤: 셀렌의 지휘가 남아 있으면 기록 회수도 빨라집니다.
- `STORY_D21_COMBAT_05_002` (ko)
  - 원문: 길게 끌지 마. 셀렌부터 끝낸다.
  - 아르곤: 길게 끌지 마. 셀렌부터 끝낸다.
- `STORY_D21_COMBAT_05_003` (ko)
  - 원문: 곱, 길 열렸어!
  - 아르곤: 곱, 길 열렸어!

### STORY_D21_COMBAT_06

- `STORY_D21_COMBAT_06_001` (ko)
  - 원문: 지휘 종료 배달 왔습니다!
  - 아르곤: 지휘 종료 배달 왔습니다!
- `STORY_D21_COMBAT_06_001` (en)
  - 원문: Special delivery: command terminated!
  - 아르곤: Special delivery: command terminated!
- `STORY_D21_COMBAT_06_001` (zh_CN)
  - 원문: 指挥终止，送货上门！
  - 아르곤: 指挥终止，送货上门！

### STORY_D21_MANAGEMENT

- `STORY_D21_MANAGEMENT_001` (ko)
  - 원문: 어젯밤 로만의 공병대는 물러났습니다. 다만 오늘 침입 명단 맨 위에 익숙한 이름이 있군요.
  - 아르곤: 어젯밤 로만의 공병대는 물러났습니다. 다만 오늘 침입 명단 맨 위에 익숙한 이름이 있군요.
- `STORY_D21_MANAGEMENT_002` (ko)
  - 원문: 설마 로만이 장부 들고 직접 오는 건 아니지?
  - 아르곤: 설마 로만이 장부 들고 직접 오는 건 아니지?
- `STORY_D21_MANAGEMENT_011` (ko)
  - 원문: 전열을 지킬지, 셀렌부터 끊을지 정해야겠군.
  - 아르곤: 전열을 지킬지, 셀렌부터 끊을지 정해야겠군.

### STORY_D21_PRECOMBAT

- `STORY_D21_PRECOMBAT_001` (ko)
  - 원문: 선발 탐험가가 먼저 들어옵니다. 셀렌은 그 뒤를 따라 진입합니다.
  - 아르곤: 선발 탐험가가 먼저 들어옵니다. 셀렌은 그 뒤를 따라 진입합니다.
- `STORY_D21_PRECOMBAT_002` (ko)
  - 원문: 처음부터 전부 쏟지 마. 셀렌이 보일 때 추격할 힘을 남겨.
  - 아르곤: 처음부터 전부 쏟지 마. 셀렌이 보일 때 추격할 힘을 남겨.
- `STORY_D21_PRECOMBAT_011` (ko)
  - 원문: 그건 딱 한 번이었거든!
  - 아르곤: 그건 딱 한 번이었거든!

### STORY_D21_RESULT_WIN

- `STORY_D21_RESULT_WIN_001` (ko)
  - 원문: 셀렌의 지휘 표식이 꺼졌습니다. 왕국군 강화가 해제됐습니다.
  - 아르곤: 셀렌의 지휘 표식이 꺼졌습니다. 왕국군 강화가 해제됐습니다.
- `STORY_D21_RESULT_WIN_002` (ko)
  - 원문: 전군 후퇴. 오늘 기록은 충분합니다.
  - 아르곤: 전군 후퇴. 오늘 기록은 충분합니다.
- `STORY_D21_RESULT_WIN_011` (ko)
  - 원문: 북쪽 감시탑에 두 번째 봉화가 올랐습니다. 왕국 정찰대가 다음 단계로 넘어갑니다.
  - 아르곤: 북쪽 감시탑에 두 번째 봉화가 올랐습니다. 왕국 정찰대가 다음 단계로 넘어갑니다.

### data/campaign_days.json#/day_21/combat_start_lines

- `5d10de852b849939ce80b592::ko` (ko)
  - 원문: 바티: 셀렌의 지휘 표식을 확인했습니다. 셀렌을 쓰러뜨리면 모든 진군 강화가 해제됩니다.
  - 아르곤: 바티: 셀렌의 지휘 표식을 확인했습니다. 셀렌을 쓰러뜨리면 모든 진군 강화가 해제됩니다.
- `바티: 셀렌의 지휘 표식을 확인했습니다. 셀렌을 쓰러뜨리면 모든 진군 강화가 해제됩니다.` (en)
  - 원문: Bati: Selen's command marker confirmed. Defeat her to remove all advance buffs.
  - 아르곤: Bati: Selen's command marker confirmed. Defeat her to remove all advance buffs.
- `바티: 셀렌의 지휘 표식을 확인했습니다. 셀렌을 쓰러뜨리면 모든 진군 강화가 해제됩니다.` (zh_CN)
  - 원문: 巴蒂：已确认瑟伦的指挥标记。击倒瑟伦即可解除所有进军强化。
  - 아르곤: 巴蒂：已确认瑟伦的指挥标记。击倒瑟伦即可解除所有进军强化。

### data/campaign_days.json#/day_21/combat_timed_lines/0

- `41e9638200ab6c82b20088e6::ko` (ko)
  - 원문: 바티: 5초 뒤 셀렌이 진입합니다. 지휘관을 끊을 추격 준비를 하십시오.
  - 아르곤: 바티: 5초 뒤 셀렌이 진입합니다. 지휘관을 끊을 추격 준비를 하십시오.
- `바티: 5초 뒤 셀렌이 진입합니다. 지휘관을 끊을 추격 준비를 하십시오.` (en)
  - 원문: Bati: Selen enters in 5s. Prepare a pursuit force to cut off the commander.
  - 아르곤: Bati: Selen enters in 5s. Prepare a pursuit force to cut off the commander.
- `바티: 5초 뒤 셀렌이 진입합니다. 지휘관을 끊을 추격 준비를 하십시오.` (zh_CN)
  - 원문: 巴蒂：瑟伦5秒后进入。请准备追击，截住指挥官。
  - 아르곤: 巴蒂：瑟伦5秒后进入。请准备追击，截住指挥官。

### data/campaign_days.json#/day_21/combat_timed_lines/1

- `f1c77d697630dfc7bba7b1af::ko` (ko)
  - 원문: 셀렌: 방패병은 5초 뒤 합류한다. 전열을 고정하고 진군한다.
  - 아르곤: 셀렌: 방패병은 5초 뒤 합류한다. 전열을 고정하고 진군한다.
- `셀렌: 방패병은 5초 뒤 합류한다. 전열을 고정하고 진군한다.` (en)
  - 원문: Selen: The Shieldbearer joins in 5s. Hold formation and advance.
  - 아르곤: Selen: The Shieldbearer joins in 5s. Hold formation and advance.
- `셀렌: 방패병은 5초 뒤 합류한다. 전열을 고정하고 진군한다.` (zh_CN)
  - 원문: 瑟伦：盾兵5秒后加入。稳住阵形，继续进军。
  - 아르곤: 瑟伦：盾兵5秒后加入。稳住阵形，继续进军。

### data/campaign_days.json#/day_21/combat_timed_lines/2

- `601b06f2850ea91346ec7303::ko` (ko)
  - 원문: 아이리스: 조사관이 5초 뒤 진입합니다. 지휘가 남아 있다면 속도가 더 빠릅니다.
  - 아르곤: 아이리스: 조사관이 5초 뒤 진입합니다. 지휘가 남아 있다면 속도가 더 빠릅니다.
- `아이리스: 조사관이 5초 뒤 진입합니다. 지휘가 남아 있다면 속도가 더 빠릅니다.` (en)
  - 원문: Iris: An Investigator enters in 5s. They will be faster if the command buff is still active.
  - 아르곤: Iris: An Investigator enters in 5s. They will be faster if the command buff is still active.
- `아이리스: 조사관이 5초 뒤 진입합니다. 지휘가 남아 있다면 속도가 더 빠릅니다.` (zh_CN)
  - 원문: 艾莉丝：调查官5秒后进入。若指挥仍在生效，速度会更快。
  - 아르곤: 艾莉丝：调查官5秒后进入。若指挥仍在生效，速度会更快。

### data/campaign_days.json#/day_21/management_lines

- `637f71b952ef7d056a0c11d0::ko` (ko)
  - 원문: 셀렌: 공병 장치가 멈춘 시간보다 마왕군이 목표를 바꾸는 시간을 기록했습니다. 이번에는 제가 그 틈을 지휘합니다.
  - 아르곤: 셀렌: 공병 장치가 멈춘 시간보다 마왕군이 목표를 바꾸는 시간을 기록했습니다. 이번에는 제가 그 틈을 지휘합니다.
- `b5795503a206f3991a595db7::ko` (ko)
  - 원문: 바티: 셀렌이 살아 있는 동안 다른 왕국군의 발과 공격이 빨라집니다. 지휘관을 먼저 노리면 강화는 즉시 풀립니다.
  - 아르곤: 바티: 셀렌이 살아 있는 동안 다른 왕국군의 발과 공격이 빨라집니다. 지휘관을 먼저 노리면 강화는 즉시 풀립니다.
- `cffe5529c7687dfe6da2b9ce::ko` (ko)
  - 원문: 바티: 셀렌은 11초에 들어오고 방패병은 22초에 합류합니다. 추격과 전열 중 어느 쪽을 먼저 세울지 정하십시오.
  - 아르곤: 바티: 셀렌은 11초에 들어오고 방패병은 22초에 합류합니다. 추격과 전열 중 어느 쪽을 먼저 세울지 정하십시오.

### data/campaign_days.json#/day_21/result_lines

- `ebebdf2e198ee15dacd59452::ko` (ko)
  - 원문: 셀렌의 현장 지휘 저지: 공병 실패를 보완한 왕국 선발대의 진군 체계를 끊었다. (day21_selen_rally_stopped)
  - 아르곤: 셀렌의 현장 지휘 저지: 공병 실패를 보완한 왕국 선발대의 진군 체계를 끊었다. (day21_selen_rally_stopped)
- `셀렌의 현장 지휘 저지: 공병 실패를 보완한 왕국 선발대의 진군 체계를 끊었다. (day21_selen_rally_stopped)` (en)
  - 원문: Selen's Field Command Stopped: Disrupted the Kingdom vanguard's advance, devised to make up for the sappers' failure. (day21_selen_rally_stopped)
  - 아르곤: Selen's Field Command Stopped: Disrupted the Kingdom vanguard's advance, devised to make up for the sappers' failure. (day21_selen_rally_stopped)
- `셀렌의 현장 지휘 저지: 공병 실패를 보완한 왕국 선발대의 진군 체계를 끊었다. (day21_selen_rally_stopped)` (zh_CN)
  - 원문: 阻止瑟伦现场指挥：切断了王国先遣队为弥补工兵失败而建立的进军体系。(day21_selen_rally_stopped)
  - 아르곤: 阻止瑟伦现场指挥：切断了王国先遣队为弥补工兵失败而建立的进军体系。(day21_selen_rally_stopped)

### STORY_D22_COMBAT_01

- `STORY_D22_COMBAT_01_001` (ko)
  - 원문: 조사관이 곧 들어옵니다. 기록을 완성하기 전에 끊으십시오.
  - 아르곤: 조사관이 곧 들어옵니다. 기록을 완성하기 전에 끊으십시오.
- `STORY_D22_COMBAT_01_002` (ko)
  - 원문: 전열 이동 확인. 후방 시설 대응이 늦어질 가능성 높음.
  - 아르곤: 전열 이동 확인. 후방 시설 대응이 늦어질 가능성 높음.
- `STORY_D22_COMBAT_01_003` (ko)
  - 원문: 그 계산에 내가 갑자기 네 쪽으로 뛰는 건 들어 있어?
  - 아르곤: 그 계산에 내가 갑자기 네 쪽으로 뛰는 건 들어 있어?

### STORY_D22_COMBAT_02

- `STORY_D22_COMBAT_02_001` (ko)
  - 원문: 더 나빠졌는데.
  - 아르곤: 더 나빠졌는데.
- `STORY_D22_COMBAT_02_002` (ko)
  - 원문: 잡을 확률 말고 사고 칠 확률인가 봐.
  - 아르곤: 잡을 확률 말고 사고 칠 확률인가 봐.
- `STORY_D22_COMBAT_02_003` (ko)
  - 원문: 곱은 조사관. 핀은 공병 경로. 푸딩은 탐험대를 묶어.
  - 아르곤: 곱은 조사관. 핀은 공병 경로. 푸딩은 탐험대를 묶어.

### STORY_D22_COMBAT_03

- `STORY_D22_COMBAT_03_001` (ko)
  - 원문: 활성 시설 확인. 무력화 장치 설치 시작.
  - 아르곤: 활성 시설 확인. 무력화 장치 설치 시작.
- `STORY_D22_COMBAT_03_002` (ko)
  - 원문: 설치 위치 보였어. 장치부터 부술게.
  - 아르곤: 설치 위치 보였어. 장치부터 부술게.
- `STORY_D22_COMBAT_03_003` (ko)
  - 원문: 시설을 멈추면 수익도 멈춥니다. 핀에게 오늘만큼은 탄약 제한을 해제하겠습니다.
  - 아르곤: 시설을 멈추면 수익도 멈춥니다. 핀에게 오늘만큼은 탄약 제한을 해제하겠습니다.

### STORY_D22_COMBAT_04

- `STORY_D22_COMBAT_04_001` (ko)
  - 원문: 마음속에 있었습니다.
  - 아르곤: 마음속에 있었습니다.
- `STORY_D22_COMBAT_04_002` (ko)
  - 원문: 공병 뒤로 늦은 탐험가가 하나 더 합류합니다. 도둑은 그 다음에 보물실로 향합니다.
  - 아르곤: 공병 뒤로 늦은 탐험가가 하나 더 붙고, 도둑은 그 틈에 보물실로 갑니다.
- `STORY_D22_COMBAT_04_003` (ko)
  - 원문: 시설 쪽에 병력을 전부 빼지 마. 앞을 비우면 도둑 길까지 열린다.
  - 아르곤: 시설 쪽에 병력을 전부 빼지 마. 앞을 비우면 도둑 길까지 열린다.

### STORY_D22_COMBAT_05

- `STORY_D22_COMBAT_05_001` (ko)
  - 원문: 푸딩은 전열 유지. 곱, 조사관 정리되면 후방으로 돌아.
  - 아르곤: 푸딩은 전열 유지. 곱, 조사관 정리되면 후방으로 돌아.
- `STORY_D22_COMBAT_05_002` (ko)
  - 원문: 이번엔 진짜 돌아올게!
  - 아르곤: 이번엔 진짜 돌아올게!
- `STORY_D22_COMBAT_05_003` (ko)
  - 원문: 오늘 두 번째로 믿어 본다!
  - 아르곤: 오늘 두 번째로 믿어 본다!

### STORY_D22_COMBAT_06

- `STORY_D22_COMBAT_06_001` (ko)
  - 원문: 후방 배송 갑니다!
  - 아르곤: 후방 배송 갑니다!
- `STORY_D22_COMBAT_06_001` (en)
  - 원문: Express delivery to the rear!
  - 아르곤: Express delivery to the rear!
- `STORY_D22_COMBAT_06_001` (zh_CN)
  - 원문: 后方急送，来了！
  - 아르곤: 后方急送，来了！

### STORY_D22_MANAGEMENT

- `STORY_D22_MANAGEMENT_001` (ko)
  - 원문: 큰일이에요! 왕국 쪽에서 우리 교대 시간을 적은 종이를 주웠어요.
  - 아르곤: 큰일이에요! 왕국 쪽에서 우리 교대 시간을 적은 종이를 주웠어요.
- `STORY_D22_MANAGEMENT_002` (ko)
  - 원문: 어디 보자. ‘푸딩, 아침 순찰 뒤 간식.’ 이것까지 적었어?
  - 아르곤: 어디 보자. ‘푸딩, 아침 순찰 뒤 간식.’ 이것까지 적었어?
- `STORY_D22_MANAGEMENT_011` (ko)
  - 원문: 침입자는 원래 초대장을 기다리지 않습니다.
  - 아르곤: 침입자는 원래 초대장을 기다리지 않습니다.

### STORY_D22_PRECOMBAT

- `STORY_D22_PRECOMBAT_001` (ko)
  - 원문: 탐험대 뒤로 조사관이 들어오고, 곧 공병이 시설 쪽으로 빠집니다.
  - 아르곤: 탐험대 뒤로 조사관이 들어오고, 곧 공병이 시설 쪽으로 빠집니다.
- `STORY_D22_PRECOMBAT_002` (ko)
  - 원문: 저도 저쪽 정찰표를 만들어 왔어요.
  - 아르곤: 저도 저쪽 정찰표를 만들어 왔어요.
- `STORY_D22_PRECOMBAT_011` (ko)
  - 원문: 저쪽도 우리를 읽고, 우리도 저쪽을 읽네.
  - 아르곤: 저쪽도 우리를 읽고, 우리도 저쪽을 읽네.

### STORY_D22_RESULT_WIN

- `STORY_D22_RESULT_WIN_001` (ko)
  - 원문: 기록 회수 실패. 마왕군의 교대 방식이 전투 중 변경됐습니다.
  - 아르곤: 기록 회수 실패. 마왕군의 교대 방식이 전투 중 변경됐습니다.
- `STORY_D22_RESULT_WIN_002` (ko)
  - 원문: 시간표는 훔칠 수 있어도 우리 생각까지 가져가진 못해.
  - 아르곤: 시간표는 훔칠 수 있어도 우리 생각까지 가져가진 못해.
- `STORY_D22_RESULT_WIN_011` (ko)
  - 원문: 언제 들어갔습니까?
  - 아르곤: 언제 들어갔습니까?

### data/campaign_days.json#/day_22/combat_start_lines

- `28d274cfd3488a61792a895d::ko` (ko)
  - 원문: 바티: 정찰대가 들어옵니다. 감시초소 예고를 확인하고 공병과 도둑의 갈림길을 지키십시오.
  - 아르곤: 바티: 정찰대가 들어옵니다. 감시초소 예고를 확인하고 공병과 도둑의 갈림길을 지키십시오.
- `바티: 정찰대가 들어옵니다. 감시초소 예고를 확인하고 공병과 도둑의 갈림길을 지키십시오.` (en)
  - 원문: Bati: Scouts incoming. Check the Watch Post's warning and guard the fork between the Sapper's and Thief's routes.
  - 아르곤: Bati: Scouts incoming. Check the Watch Post's warning and guard the fork between the Sapper's and Thief's routes.
- `바티: 정찰대가 들어옵니다. 감시초소 예고를 확인하고 공병과 도둑의 갈림길을 지키십시오.` (zh_CN)
  - 원문: 巴蒂：侦察队正在进入。请确认瞭望哨预告，守住工兵与盗贼路线的岔口。
  - 아르곤: 巴蒂：侦察队正在进入。请确认瞭望哨预告，守住工兵与盗贼路线的岔口。

### data/campaign_days.json#/day_22/combat_timed_lines/0

- `b5ca6fa3d42fe99cc7960970::ko` (ko)
  - 원문: 아이리스: 조사관이 5초 뒤 진입합니다. 기록을 완성하기 전에 끊어야 합니다.
  - 아르곤: 아이리스: 조사관이 5초 뒤 진입합니다. 기록을 완성하기 전에 끊어야 합니다.
- `아이리스: 조사관이 5초 뒤 진입합니다. 기록을 완성하기 전에 끊어야 합니다.` (en)
  - 원문: Iris: An Investigator enters in 5s. Stop them before they finish their records.
  - 아르곤: Iris: An Investigator enters in 5s. Stop them before they finish their records.
- `아이리스: 조사관이 5초 뒤 진입합니다. 기록을 완성하기 전에 끊어야 합니다.` (zh_CN)
  - 원문: 艾莉丝：调查官5秒后进入。必须在他完成记录前截住。
  - 아르곤: 艾莉丝：调查官5秒后进入。必须在他完成记录前截住。

### data/campaign_days.json#/day_22/combat_timed_lines/1

- `391262f9409f0650ea4a64de::ko` (ko)
  - 원문: 바티: 도둑이 5초 뒤 보물실로 향합니다. 시설 방어 병력을 전부 빼지 마십시오.
  - 아르곤: 바티: 도둑이 5초 뒤 보물실로 향합니다. 시설 방어 병력을 전부 빼지 마십시오.
- `바티: 도둑이 5초 뒤 보물실로 향합니다. 시설 방어 병력을 전부 빼지 마십시오.` (en)
  - 원문: Bati: A Thief heads for the Treasury in 5s. Do not pull every defender away from your facilities.
  - 아르곤: Bati: A Thief heads for the Treasury in 5s. Do not pull every defender away from your facilities.
- `바티: 도둑이 5초 뒤 보물실로 향합니다. 시설 방어 병력을 전부 빼지 마십시오.` (zh_CN)
  - 원문: 巴蒂：盗贼5秒后将前往宝库。请勿抽走所有设施守军。
  - 아르곤: 巴蒂：盗贼5秒后将前往宝库。请勿抽走所有设施守军。

### data/campaign_days.json#/day_22/management_lines

- `06340709f6310ae6beed6c60::ko` (ko)
  - 원문: 아이리스: 북쪽 감시탑의 두 번째 봉화는 발견 신호가 아닙니다. 교대 시간을 기록했다는 신호예요.
  - 아르곤: 아이리스: 북쪽 감시탑의 두 번째 봉화는 발견 신호가 아닙니다. 교대 시간을 기록했다는 신호예요.
- `aac7f4a3eb51f254b69d22cd::ko` (ko)
  - 원문: 바티: 조사관은 길을 읽고 공병은 시설을 멈춥니다. 둘이 붙기 전에 어느 쪽부터 끊을지 정하십시오.
  - 아르곤: 바티: 조사관은 길을 읽고 공병은 시설을 멈춥니다. 둘이 붙기 전에 어느 쪽부터 끊을지 정하십시오.
- `cfd6c7ca6a2fc9c6c7e4e22e::ko` (ko)
  - 원문: 바티: 오늘까지 승급 인원은 한 명입니다. 두 번째 승급 심사는 내일 열립니다.
  - 아르곤: 바티: 오늘까지 승급 인원은 한 명입니다. 두 번째 승급 심사는 내일 열립니다.

### data/campaign_days.json#/day_22/result_lines

- `1dc080cebbe4fec96e196753::ko` (ko)
  - 원문: 감시탑 정보전 승리: 왕국 정찰대가 마왕성의 교대 시간을 기록하지 못했다. (day22_watchtower_intel_secured)
  - 아르곤: 감시탑 정보전 승리: 왕국 정찰대가 마왕성의 교대 시간을 기록하지 못했다. (day22_watchtower_intel_secured)
- `7a6a7d39f5e9f48747dcb1b2::ko` (ko)
  - 원문: 성장 보고: 두 번째 승급 심사에 필요한 전투 기록이 준비됐다. (day23_second_promotion_preview)
  - 아르곤: 성장 보고: 두 번째 승급 심사에 필요한 전투 기록이 준비됐다. (day23_second_promotion_preview)
- `감시탑 정보전 승리: 왕국 정찰대가 마왕성의 교대 시간을 기록하지 못했다. (day22_watchtower_intel_secured)` (en)
  - 원문: Watchtower Intelligence Victory: Prevented Kingdom scouts from recording the Demon Castle's troop rotation times. (day22_watchtower_intel_secured)
  - 아르곤: Watchtower Intelligence Victory: Prevented Kingdom scouts from recording the Demon Castle's troop rotation times. (day22_watchtower_intel_secured)

### STORY_D23_COMBAT_01

- `STORY_D23_COMBAT_01_001` (ko)
  - 원문: 탐험대 뒤로 방패병과 조사관, 공병이 이어지고, 늦은 탐험가와 도둑까지 따라옵니다. 새 조합을 한곳에 몰지 마십시오.
  - 아르곤: 탐험대 뒤로 방패병과 조사관, 공병이 이어지고, 늦은 탐험가와 도둑까지 따라옵니다. 새 조합을 한곳에 몰지 마십시오.
- `STORY_D23_COMBAT_01_002` (ko)
  - 원문: 첫 승급자는 전열, 두 번째 승급자는 갈림길. 나머지는 둘 사이를 메워.
  - 아르곤: 첫 승급자는 전열, 두 번째 승급자는 갈림길. 나머지는 둘 사이를 메워.
- `STORY_D23_COMBAT_01_003` (ko)
  - 원문: 첫 시험부터 손님이 너무 많아!
  - 아르곤: 첫 시험부터 손님이 너무 많아!

### STORY_D23_COMBAT_02

- `STORY_D23_COMBAT_02_001` (ko)
  - 원문: 선물 대신 무기 들었어.
  - 아르곤: 선물 대신 무기 들었어.
- `STORY_D23_COMBAT_02_002` (ko)
  - 원문: 전열 고정!
  - 아르곤: 전열 고정!
- `STORY_D23_COMBAT_02_003` (ko)
  - 원문: 방패에 전부 붙지 마. 뒤의 조사관 길을 봐.
  - 아르곤: 방패에 전부 붙지 마. 뒤의 조사관 길을 봐.

### STORY_D23_COMBAT_03

- `STORY_D23_COMBAT_03_001` (ko)
  - 원문: 기록 제목은 ‘오늘도 실패’로 해 둬.
  - 아르곤: 기록 제목은 ‘오늘도 실패’로 해 둬.
- `STORY_D23_COMBAT_03_002` (ko)
  - 원문: 결론은 마지막에 씁니다.
  - 아르곤: 결론은 마지막에 씁니다.
- `STORY_D23_COMBAT_03_003` (ko)
  - 원문: 공병이 곧 진입합니다. 시설 수비를 분리하십시오.
  - 아르곤: 공병이 곧 진입합니다. 시설 수비를 분리하십시오.

### STORY_D23_COMBAT_04

- `STORY_D23_COMBAT_04_001` (ko)
  - 원문: 뒤는 걱정하지 마. 네 자리까지 버틸게.
  - 아르곤: 뒤는 걱정하지 마. 네 자리까지 버틸게.
- `STORY_D23_COMBAT_04_002` (ko)
  - 원문: 도둑도 뒤따라옵니다. 성장 축하금은 보물실 안에 있습니다.
  - 아르곤: 도둑도 뒤따라옵니다. 성장 축하금은 보물실에 모셨습니다.
- `STORY_D23_COMBAT_04_003` (ko)
  - 원문: 왜 거기다 뒀어!
  - 아르곤: 왜 거기다 뒀어!

### STORY_D23_COMBAT_05

- `STORY_D23_COMBAT_05_001` (ko)
  - 원문: 저 사람, 가끔 나보다 도둑을 잘 다뤄.
  - 아르곤: 저 사람, 가끔 나보다 도둑을 잘 다뤄.
- `STORY_D23_COMBAT_05_002` (ko)
  - 원문: 전열 유지. 도둑은 돌아오는 길목에서 잡는다.
  - 아르곤: 전열 유지. 도둑은 돌아오는 길목에서 잡는다.
- `STORY_D23_COMBAT_05_003` (ko)
  - 원문: 길목 조준 완료.
  - 아르곤: 길목 조준 완료.

### STORY_D23_MANAGEMENT

- `STORY_D23_MANAGEMENT_001` (ko)
  - 원문: 전투 기록이 기준을 넘었습니다. 오늘부터 승급 몬스터를 총 두 명까지 운용할 수 있습니다.
  - 아르곤: 전투 기록이 기준을 넘었습니다. 오늘부터 승급 몬스터를 총 두 명까지 운용할 수 있습니다.
- `STORY_D23_MANAGEMENT_002` (ko)
  - 원문: 내가 승급하면 더 넓게 막을 수 있어. 간식도 더 넓게 먹을 수 있고.
  - 아르곤: 내가 승급하면 더 넓게 막을 수 있어. 간식도 더 넓게 먹을 수 있고.
- `STORY_D23_MANAGEMENT_011` (ko)
  - 원문: 난 아무것도 안 가져왔어.
  - 아르곤: 난 아무것도 안 가져왔어.

### STORY_D23_PRECOMBAT

- `STORY_D23_PRECOMBAT_001` (ko)
  - 원문: 먼저 승급한 녀석과 겹치지 않는 역할을 고를 수도 있고, 같은 역할을 더 강하게 만들 수도 있다.
  - 아르곤: 먼저 승급한 녀석과 다른 역할을 고를 수도 있고, 같은 역할을 더 강하게 만들 수도 있지.
- `STORY_D23_PRECOMBAT_002` (ko)
  - 원문: 내가 안 뽑혀도 앞은 지킬게.
  - 아르곤: 내가 안 뽑혀도 앞은 지킬게.
- `STORY_D23_PRECOMBAT_011` (ko)
  - 원문: 우린 그대로 따라간다. 승급했다고 혼자 멋있어지면 안 돼.
  - 아르곤: 우린 그대로 따라간다. 승급했다고 혼자 멋있어지면 안 돼.

### STORY_D23_RESULT_WIN

- `STORY_D23_RESULT_WIN_001` (ko)
  - 원문: 왕좌, 시설, 보물실 모두 방어했습니다. 두 번째 승급 운용을 정식 승인합니다.
  - 아르곤: 왕좌, 시설, 보물실 모두 방어했습니다. 두 번째 승급 운용을 정식 승인합니다.
- `STORY_D23_RESULT_WIN_002` (ko)
  - 원문: 해냈다!
  - 아르곤: 해냈다!
- `STORY_D23_RESULT_WIN_011` (ko)
  - 원문: 여기 ‘다음에는 여기서 안 헤맬 것’이라고 써 있어.
  - 아르곤: 여기 ‘다음에는 여기서 안 헤맬 것’이라고 써 있어.

### data/campaign_days.json#/day_23/combat_start_lines

- `3da17c7fe2730505862984c8::ko` (ko)
  - 원문: 바티: 두 번째 승급 결과를 확인하겠습니다. 첫 전열 뒤에 추격 병력을 남겨두십시오.
  - 아르곤: 바티: 두 번째 승급 결과를 확인하겠습니다. 첫 전열 뒤에 추격 병력을 남겨두십시오.
- `바티: 두 번째 승급 결과를 확인하겠습니다. 첫 전열 뒤에 추격 병력을 남겨두십시오.` (en)
  - 원문: Bati: Let us see the second promotion in action. Keep pursuers behind the initial front line.
  - 아르곤: Bati: Let us see the second promotion in action. Keep pursuers behind the initial front line.
- `바티: 두 번째 승급 결과를 확인하겠습니다. 첫 전열 뒤에 추격 병력을 남겨두십시오.` (zh_CN)
  - 원문: 巴蒂：来确认第二次晋升的效果吧。请在首道前线后留好追击兵力。
  - 아르곤: 巴蒂：来确认第二次晋升的效果吧。请在首道前线后留好追击兵力。

### data/campaign_days.json#/day_23/combat_timed_lines/0

- `10a18fc7d8e09182aca66a69::ko` (ko)
  - 원문: 바티: 공병이 5초 뒤 진입합니다. 시설을 지킬 병력을 전열에서 분리하십시오.
  - 아르곤: 바티: 공병이 5초 뒤 진입합니다. 시설을 지킬 병력을 전열에서 분리하십시오.
- `바티: 공병이 5초 뒤 진입합니다. 시설을 지킬 병력을 전열에서 분리하십시오.` (en)
  - 원문: Bati: A Sapper enters in 5s. Detach troops from the front line to guard your facilities.
  - 아르곤: Bati: A Sapper enters in 5s. Detach troops from the front line to guard your facilities.
- `바티: 공병이 5초 뒤 진입합니다. 시설을 지킬 병력을 전열에서 분리하십시오.` (zh_CN)
  - 원문: 巴蒂：工兵5秒后进入。请从前线分出兵力保护设施。
  - 아르곤: 巴蒂：工兵5秒后进入。请从前线分出兵力保护设施。

### data/campaign_days.json#/day_23/combat_timed_lines/1

- `75eb33fc7140b39019cfe4f5::ko` (ko)
  - 원문: 골딘: 도둑이 5초 뒤 도착합니다. 성장 축하금은 보물실 안에 있습니다.
  - 아르곤: 골딘: 도둑이 5초 뒤 도착합니다. 성장 축하금은 보물실 안에 있습니다.
- `골딘: 도둑이 5초 뒤 도착합니다. 성장 축하금은 보물실 안에 있습니다.` (en)
  - 원문: Goldin: A Thief arrives in 5s. Your promotion bonus is in the Treasury.
  - 아르곤: Goldin: A Thief arrives in 5s. Your promotion bonus is in the Treasury.
- `골딘: 도둑이 5초 뒤 도착합니다. 성장 축하금은 보물실 안에 있습니다.` (zh_CN)
  - 원문: 戈尔丁：盗贼5秒后到达。成长贺金可都在宝库里。
  - 아르곤: 戈尔丁：盗贼5秒后到达。成长贺金可都在宝库里。

### data/campaign_days.json#/day_23/management_lines

- `adf6401b27a3c1c37e6a90f9::ko` (ko)
  - 원문: 바티: 전투 기록이 기준을 넘었습니다. 오늘부터 승급 몬스터를 총 두 명까지 운용할 수 있습니다.
  - 아르곤: 바티: 전투 기록이 기준을 넘었습니다. 오늘부터 승급 몬스터를 총 두 명까지 운용할 수 있습니다.
- `97bf155b7d8d0b1ba1993e4c::ko` (ko)
  - 원문: 푸딩: 한 명 더 커져도 돼? 그럼 누가 앞에 서고 누가 달려갈지 먼저 정하자.
  - 아르곤: 푸딩: 한 명 더 커져도 돼? 그럼 누가 앞을 막고 누가 달려갈지 먼저 정하자.
- `885dde811295ababe8bf2edd::ko` (ko)
  - 원문: 바티: 같은 역할을 겹쳐도 되지만, 오늘 침입은 왕좌·시설·보물실을 차례로 시험합니다.
  - 아르곤: 바티: 같은 역할을 겹쳐도 되지만, 오늘 침입은 왕좌·시설·보물실을 차례로 노립니다.

### data/campaign_days.json#/day_23/result_lines

- `47e4ead60f1e4a2d1e89b39e::ko` (ko)
  - 원문: 두 번째 승급 운용 개시: 승급 몬스터를 총 2명까지 배치할 수 있게 됐다. (day23_second_promotion_unlocked)
  - 아르곤: 두 번째 승급 운용 개시: 승급 몬스터를 총 2명까지 배치할 수 있게 됐다. (day23_second_promotion_unlocked)
- `8a8ec020e52d7df8d3702d0c::ko` (ko)
  - 원문: 역할 조합 검증: 왕좌·시설·보물실의 세 갈래 압박을 막았다. (day23_growth_pair_proven)
  - 아르곤: 역할 조합 검증: 왕좌·시설·보물실의 세 갈래 압박을 막았다. (day23_growth_pair_proven)
- `두 번째 승급 운용 개시: 승급 몬스터를 총 2명까지 배치할 수 있게 됐다. (day23_second_promotion_unlocked)` (en)
  - 원문: Second Promotion Deployed: You can now field up to 2 promoted monsters. (day23_second_promotion_unlocked)
  - 아르곤: Second Promotion Deployed: You can now field up to 2 promoted monsters. (day23_second_promotion_unlocked)

### STORY_D24_COMBAT_01

- `STORY_D24_COMBAT_01_001` (ko)
  - 원문: 전초대가 지도에 표시된 첫 경로로 들어옵니다.
  - 아르곤: 전초대가 지도에 표시된 첫 경로로 들어옵니다.
- `STORY_D24_COMBAT_01_002` (ko)
  - 원문: 지도대로 오게 둬. 우리가 기다리는 곳까지는.
  - 아르곤: 지도대로 오게 둬. 우리가 기다리는 곳까지는.
- `STORY_D24_COMBAT_01_003` (ko)
  - 원문: 최단 경로 확보!
  - 아르곤: 최단 경로 확보!

### STORY_D24_COMBAT_02

- `STORY_D24_COMBAT_02_001` (ko)
  - 원문: 공병 움직였다. 지도 오른쪽 표시로 가!
  - 아르곤: 공병 움직였다. 지도 오른쪽 표시로 가!
- `STORY_D24_COMBAT_02_002` (ko)
  - 원문: 곱, 바로 추격. 핀은 방패 뒤 조사관을 봐.
  - 아르곤: 곱, 바로 추격. 핀은 방패 뒤 조사관을 봐.
- `STORY_D24_COMBAT_02_003` (ko)
  - 원문: 아직 각 없어. 푸딩, 반 걸음만 왼쪽.
  - 아르곤: 아직 각 없어. 푸딩, 반 걸음만 왼쪽.

### STORY_D24_COMBAT_03

- `STORY_D24_COMBAT_03_001` (ko)
  - 원문: 반쯤 출렁여.
  - 아르곤: 반쯤 출렁여.
- `STORY_D24_COMBAT_03_002` (ko)
  - 원문: 그건 할 수 있어.
  - 아르곤: 그건 할 수 있어.
- `STORY_D24_COMBAT_03_003` (ko)
  - 원문: 공병이 곧 핵심 시설에 접근합니다.
  - 아르곤: 공병이 곧 핵심 시설에 접근합니다.

### STORY_D24_COMBAT_04

- `STORY_D24_COMBAT_04_001` (ko)
  - 원문: 두 번째 방패대 진입. 조사관은 마지막 경로를 기록하라.
  - 아르곤: 두 번째 방패대 진입. 조사관은 마지막 경로를 기록하라.
- `STORY_D24_COMBAT_04_002` (ko)
  - 원문: 기존 지도와 실제 대응 불일치. 마왕군이 의도적으로 전열 위치를 변경했습니다.
  - 아르곤: 지도랑 실제 대응이 다릅니다. 마왕군이 일부러 전열 위치를 바꿨습니다.
- `STORY_D24_COMBAT_04_003` (ko)
  - 원문: 지도는 벽을 그리지, 거기 서 있는 우리까지 그리진 못해.
  - 아르곤: 지도는 벽을 그리지, 거기 서 있는 우리까지 그리진 못해.

### STORY_D24_COMBAT_05

- `STORY_D24_COMBAT_05_001` (ko)
  - 원문: 읽어 와. 우리는 또 바뀔 테니까.
  - 아르곤: 읽어 와. 우리는 또 바뀔 테니까.
- `STORY_D24_COMBAT_05_001` (en)
  - 원문: Come prepared. We'll change again.
  - 아르곤: Come prepared. We'll change again.
- `STORY_D24_COMBAT_05_001` (zh_CN)
  - 원문: 研究好了再来吧。我们还会再变。
  - 아르곤: 研究好了再来吧。我们还会再变。

### STORY_D24_MANAGEMENT

- `STORY_D24_MANAGEMENT_001` (ko)
  - 원문: 레온의 지도는 예상보다 정확합니다. 방 열한 곳은 아니지만 현재 요새의 핵심 경로는 전부 표시돼 있습니다.
  - 아르곤: 레온의 지도는 예상보다 정확합니다. 방 열한 곳은 아니지만 현재 요새의 핵심 경로는 전부 표시돼 있습니다.
- `STORY_D24_MANAGEMENT_002` (ko)
  - 원문: 여기 왕좌 옆에 그린 동그라미는 뭐지?
  - 아르곤: 여기 왕좌 옆에 그린 동그라미는 뭐지?
- `STORY_D24_MANAGEMENT_011` (ko)
  - 원문: 왼쪽 아래 얼룩 때문에 보물실 경로가 호수처럼 보입니다.
  - 아르곤: 왼쪽 아래 얼룩 때문에 보물실 경로가 호수처럼 보입니다.

### STORY_D24_PRECOMBAT

- `STORY_D24_PRECOMBAT_001` (ko)
  - 원문: 처음 왔을 때는 문부터 찾았습니다. 내일은 당신이 만든 길을 정면으로 통과하겠습니다.
  - 아르곤: 처음 왔을 때는 문부터 찾았습니다. 내일은 당신이 만든 길을 정면으로 통과하겠습니다.
- `STORY_D24_PRECOMBAT_002` (ko)
  - 원문: 최단 경로만 외우면 성을 안다고 생각하나?
  - 아르곤: 최단 경로만 외우면 성을 안다고 생각하나?
- `STORY_D24_PRECOMBAT_011` (ko)
  - 원문: 비슷한 사람끼리 만나서 그래.
  - 아르곤: 비슷한 사람끼리 만나서 그래.

### STORY_D24_RESULT_WIN

- `STORY_D24_RESULT_WIN_001` (ko)
  - 원문: 전초대 격퇴. 레온의 최단 경로 표시는 전부 무효화됐습니다.
  - 아르곤: 전초대 격퇴. 레온의 최단 경로 표시는 전부 무효화됐습니다.
- `STORY_D24_RESULT_WIN_002` (ko)
  - 원문: 지도에 빨간 줄 쳐도 돼요? ‘여기서 맞음’, ‘저기서 또 맞음.’
  - 아르곤: 지도에 빨간 줄 쳐도 돼요? ‘여기서 맞음’, ‘저기서 또 맞음.’
- `STORY_D24_RESULT_WIN_011` (ko)
  - 원문: 마왕님이 먼저 라이벌이라고 불렀다.
  - 아르곤: 마왕님이 먼저 라이벌이라고 불렀다.

### data/campaign_days.json#/day_24/combat_start_lines

- `88fed31bfd933ced082e677d::ko` (ko)
  - 원문: 바티: 레온의 지도에 표시된 경로로 전초대가 진입합니다. 내일도 같은 약점을 노릴 겁니다.
  - 아르곤: 바티: 레온의 지도에 표시된 경로로 전초대가 진입합니다. 내일도 같은 약점을 노릴 겁니다.
- `바티: 레온의 지도에 표시된 경로로 전초대가 진입합니다. 내일도 같은 약점을 노릴 겁니다.` (en)
  - 원문: Bati: The advance force is entering along the route marked on Leon's map. They will target the same weakness tomorrow.
  - 아르곤: Bati: The advance force is entering along the route marked on Leon's map. They will target the same weakness tomorrow.
- `바티: 레온의 지도에 표시된 경로로 전초대가 진입합니다. 내일도 같은 약점을 노릴 겁니다.` (zh_CN)
  - 원문: 巴蒂：前哨队正沿里昂地图上标出的路线进入。明天也会瞄准同样的弱点。
  - 아르곤: 巴蒂：前哨队正沿里昂地图上标出的路线进入。明天也会瞄准同样的弱点。

### data/campaign_days.json#/day_24/combat_timed_lines/0

- `e3a697a71712dfc1dfc2943f::ko` (ko)
  - 원문: 바티: 공병이 5초 뒤 진입합니다. 레온이 표시한 핵심 시설을 지키십시오.
  - 아르곤: 바티: 공병이 5초 뒤 진입합니다. 레온이 표시한 핵심 시설을 지키십시오.
- `바티: 공병이 5초 뒤 진입합니다. 레온이 표시한 핵심 시설을 지키십시오.` (en)
  - 원문: Bati: A Sapper enters in 5s. Protect the key facility Leon marked.
  - 아르곤: Bati: A Sapper enters in 5s. Protect the key facility Leon marked.
- `바티: 공병이 5초 뒤 진입합니다. 레온이 표시한 핵심 시설을 지키십시오.` (zh_CN)
  - 원문: 巴蒂：工兵5秒后进入。请保护里昂标出的核心设施。
  - 아르곤: 巴蒂：工兵5秒后进入。请保护里昂标出的核心设施。

### data/campaign_days.json#/day_24/combat_timed_lines/1

- `25510b5caae0895fe1097e9e::ko` (ko)
  - 원문: 셀렌: 조사관은 5초 뒤 기록을 회수한다. 마지막 경로를 확인한다.
  - 아르곤: 셀렌: 조사관은 5초 뒤 기록을 회수한다. 마지막 경로를 확인한다.
- `셀렌: 조사관은 5초 뒤 기록을 회수한다. 마지막 경로를 확인한다.` (en)
  - 원문: Selen: The Investigator recovers the records in 5s. Confirm the final route.
  - 아르곤: Selen: The Investigator recovers the records in 5s. Confirm the final route.
- `셀렌: 조사관은 5초 뒤 기록을 회수한다. 마지막 경로를 확인한다.` (zh_CN)
  - 원문: 瑟伦：调查官5秒后回收记录。确认最终路线。
  - 아르곤: 瑟伦：调查官5秒后回收记录。确认最终路线。

### data/campaign_days.json#/day_24/management_lines

- `f6d47d7886379a9c0fb745ee::ko` (ko)
  - 원문: 셀렌: 레온이 재도전서를 냈습니다. 이번에는 지도를 거꾸로 들지 않았고, 마왕성 방 배치를 전부 외웠습니다.
  - 아르곤: 셀렌: 레온이 재도전서를 냈습니다. 이번에는 지도를 거꾸로 들지 않았고, 마왕성 방 배치를 전부 외웠습니다.
- `eed151c638c0a5a7a7be40ff::ko` (ko)
  - 원문: 레온: DAY 03에는 문부터 찾았지만, 내일은 당신이 만든 길을 정면으로 통과하겠습니다.
  - 아르곤: 레온: DAY 03에는 문부터 찾았지만, 내일은 당신이 만든 길을 정면으로 통과하겠습니다.
- `bba1fe9b2afd84df3e098bd6::ko` (ko)
  - 원문: 바티: 조롱할 단계는 지났습니다. 오늘 전초대를 상대로 짧은 경로와 후방 시설을 모두 점검하십시오.
  - 아르곤: 바티: 조롱할 단계는 지났습니다. 오늘 전초대를 상대로 짧은 경로와 후방 시설을 모두 점검하십시오.

### data/campaign_days.json#/day_24/result_lines

- `2f3815431fefae82758425fe::ko` (ko)
  - 원문: 레온의 전초 지도 무효화: 기록된 짧은 경로를 방어 배치로 막아냈다. (day24_leon_route_countered)
  - 아르곤: 레온의 전초 지도 무효화: 기록된 짧은 경로를 방어 배치로 막아냈다. (day24_leon_route_countered)
- `d0389e6bccf64847084e8b9c::ko` (ko)
  - 원문: 라이벌전 예고: 레온의 정식 재도전이 DAY 25로 확정됐다. (day25_leon_rematch_ready)
  - 아르곤: 라이벌전 예고: 레온의 정식 재도전이 DAY 25로 확정됐다. (day25_leon_rematch_ready)
- `라이벌전 예고: 레온의 정식 재도전이 DAY 25로 확정됐다. (day25_leon_rematch_ready)` (en)
  - 원문: Rival Battle Announced: Leon's formal rematch is set for DAY 25. (day25_leon_rematch_ready)
  - 아르곤: Rival Battle Announced: Leon's formal rematch is set for DAY 25. (day25_leon_rematch_ready)
