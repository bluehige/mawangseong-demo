# V131 대사 전체 적용 — 2026-10-21

**PARTIAL · 사용자 확인 대기.**

처리 3865/11076개, 장 묶음 적용 22개. Codex 대사 작성·수정 0자.
0160d 지침·좋은 예/나쁜 예·캐릭터 성격표를 그대로 사용했다. 파일럿 동결 원문을 기준으로 아르곤 응답 문자열을 직접 적용한다.
남은 문장 7,211개. 현재 적용분은 전체 적용 완료로 판정하지 않는다.
추가 생성 차단: HTTP 402 / 선불 크레딧 소진. 지수 대기 재시도 후 동일 응답. 충전 확인 후 같은 모델로 재개한다.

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
| ko | 3710 | 1292 | 156 | 1136 | 12.07% |
| en | 3683 | 1288 | 185 | 1103 | 14.36% |
| zh_CN | 3683 | 1285 | 187 | 1098 | 14.55% |

처리분 원문 유지율: ko 87.93%, en 85.64%, zh_CN 85.45%.

- 호출 316회 / 입력 7,499,334 / 출력 259,958 / thinking: 별도 필드 미보고. 암묵 캐시(자동 재사용 입력) 48,735토큰.
- 추정 비용 $17.505651. [공식 단가](https://ai.google.dev/gemini-api/docs/pricing) 2026-10-21 확인, 보고된 캐시 할인 반영·실제 청구액 아님.

본문 레코드는 번역 별칭을 포함한다. 화자·감정 표시를 붙인 전사 사본 2,790개는 통계 분모와 별도로 대조 CSV에 기록했다.

## 4. 변경 파일

변경 소스·JSON 포인터·응답 출처는 전체 대조 CSV에 기록한다. 대사 외 게임 규칙·밸런스·저장 형식·이미지·오디오 변경 없음.

## 5. 그래픽 및 오디오

생성·수정 없음. SOURCE.md 해당 없음.

## 6. 검증

기계 검사 실패는 이유와 함께 최대 2회 재요청하고, 최종 실패 줄은 동결 원문을 유지한다. 응답 문자열의 UTF-8 SHA-256을 직접 대조한다.

<details>
<summary>기계 검사 세부 증거</summary>

```json
{
  "lookup_aliases": {
    "added": 30,
    "collisions": 0
  },
  "exact_provenance": {
    "verified_records": 3865,
    "failures": 0,
    "at": "2026-10-21T01:57:36.672100+09:00"
  },
  "structure": {
    "sources_checked": 72,
    "transcript_mirrors": 2790,
    "non_dialogue_changes": 0,
    "preexisting_imports_preserved": 3,
    "includes_pending_originals": true,
    "at": "2026-10-21T01:57:37.843412+09:00"
  },
  "runtime_deferred": {
    "restored_originals": 6,
    "pending": 3,
    "at": "2026-10-21T01:24:55.399805+09:00"
  },
  "layout": {
    "tested_head": "6a4ab18b2bec6ec472b8f6e75d9737453a26df32",
    "locales": [
      "ko",
      "en",
      "zh_CN"
    ],
    "resolutions": [
      [
        1280,
        720
      ],
      [
        1920,
        1080
      ]
    ],
    "scales": [
      1,
      1.15
    ],
    "width_comparisons": 188848,
    "placements": 188848,
    "width_excesses": 0,
    "overflows": 0,
    "assertions": 73696,
    "includes_unprocessed_originals": true
  },
  "python_tests": {
    "new_tests": 7,
    "existing_tests": 13,
    "total": 20,
    "result": "PASS",
    "tested_head": "6a4ab18b2bec6ec472b8f6e75d9737453a26df32"
  },
  "story_branches": {
    "assertions": 19469,
    "failures": [],
    "cases": 768,
    "unique_scenes": 216,
    "days": [
      1,
      2,
      3,
      4,
      5,
      6,
      7,
      8,
      9,
      10,
      11,
      12,
      13,
      14,
      15,
      16,
      17,
      18,
      19,
      20,
      21,
      22,
      23,
      24,
      25,
      26,
      27,
      28,
      29,
      30
    ],
    "locales": [
      "ko",
      "en",
      "zh_CN"
    ],
    "kind": "Production director traversal of all cue conditions; not a natural campaign win.",
    "tested_head": "6a4ab18b2bec6ec472b8f6e75d9737453a26df32"
  },
  "dialogue_ownership": {
    "checks": 172,
    "failures": [],
    "case": "unit",
    "tested_head": "6a4ab18b2bec6ec472b8f6e75d9737453a26df32"
  },
  "windows_export": {
    "exit": 0,
    "errors": [],
    "error_count": 0,
    "tail": [
      "[  98% ] \u001b[90m\u001b[1msavepack\u001b[22m | 파일 저장 중: res://.godot/extension_list.cfg\u001b[39m\u001b[0m",
      "[  98% ] \u001b[90m\u001b[1msavepack\u001b[22m | 파일 저장 중: res://project.binary\u001b[39m\u001b[0m",
      "\u001b[92m[ DONE ]\u001b[39m \u001b[1msavepack\u001b[22m",
      "\u001b[0m"
    ]
  },
  "exe_capture": {
    "checks": 25,
    "failures": [],
    "captures": 6,
    "size": [
      960,
      540
    ],
    "tested_head": "6a4ab18b2bec6ec472b8f6e75d9737453a26df32"
  },
  "asset_metadata_preservation": {
    "imports": 2246,
    "existing_uids": 0,
    "new_generated_uids_removed": [
      "assets/ui/kit/surface.gdshader.uid"
    ]
  },
  "natural_campaign_diagnostic": {
    "before": [
      {
        "day": 1,
        "win": true,
        "hp": 1500,
        "hp_start": 1500,
        "retry_win": null,
        "retry_hp": null
      },
      {
        "day": 2,
        "win": true,
        "hp": 1500,
        "hp_start": 1500,
        "retry_win": null,
        "retry_hp": null
      },
      {
        "day": 3,
        "win": true,
        "hp": 1020,
        "hp_start": 1500,
        "retry_win": null,
        "retry_hp": null
      },
      {
        "day": 4,
        "win": true,
        "hp": 604,
        "hp_start": 1020,
        "retry_win": null,
        "retry_hp": null
      },
      {
        "day": 5,
        "win": false,
        "hp": 0,
        "hp_start": 604,
        "retry_win": false,
        "retry_hp": 0
      }
    ],
    "after": [
      {
        "day": 1,
        "win": true,
        "hp": 1500,
        "hp_start": 1500,
        "retry_win": null,
        "retry_hp": null
      },
      {
        "day": 2,
        "win": true,
        "hp": 1500,
        "hp_start": 1500,
        "retry_win": null,
        "retry_hp": null
      },
      {
        "day": 3,
        "win": true,
        "hp": 1020,
        "hp_start": 1500,
        "retry_win": null,
        "retry_hp": null
      },
      {
        "day": 4,
        "win": true,
        "hp": 604,
        "hp_start": 1020,
        "retry_win": null,
        "retry_hp": null
      },
      {
        "day": 5,
        "win": false,
        "hp": 0,
        "hp_start": 604,
        "retry_win": false,
        "retry_hp": 0
      }
    ],
    "same_projection": true,
    "base_sha": "4d8dd2176b1fcdc5975f2e65597161dbaaaea0b3",
    "limitation": "Natural campaign did not reach DAY30 in either dataset under this automatic strategy.",
    "result": "NOT_COMPLETED",
    "stopped_day": 5,
    "automatic_strategy": "recommended / seed 130401 / one normal retry",
    "scope_note": "Both starting data and current data lose DAY5; DAY30 natural completion is not verified."
  },
  "legacy_integration_diagnostic": {
    "assertions": 58,
    "assertion_result": "PASS",
    "test_process_exit": 0,
    "shutdown_resource_errors": 1,
    "same_shutdown_warning_on_starting_data": true,
    "result": "BASELINE_WARNING_REMAINS"
  },
  "applied_strings": {
    "count": 3865,
    "length_excesses": 0,
    "placeholder_errors": 0,
    "glossary_errors": 0,
    "exact_response_provenance_failures": 0,
    "codex_authored_or_edited_dialogue_characters": 0,
    "approved_0160d_reused": 30,
    "frozen_original_fallbacks": 20
  }
}
```

</details>

- Review task ID: NOT_REQUESTED
- Reviewed SHA: 6a4ab18b2bec6ec472b8f6e75d9737453a26df32
- Review range: f048a2b2c870b30c878d56ffab7061e1bb0cd9e5..6a4ab18b2bec6ec472b8f6e75d9737453a26df32
- Remaining P1/P2: N/A
- Final review result: TARGETED_PASS

## 7. 미해결 항목과 제한

자연스러움·위트는 아르곤 지침과 사용자 최종 확인에 따른다. 자동 검사는 문학적 품질을 보장하지 않는다.

## 8. 다음 작업

남은 장 묶음: CAST_BARK, CAST_BOND, CAST_D01, CAST_D02, CAST_D03, CAST_D04, CAST_D05, CAST_D06, CAST_D07, CAST_D08, CAST_D09, CAST_D10, CAST_D11, CAST_D12, CAST_D13, CAST_D14, CAST_D15, CAST_D16, CAST_D17, CAST_D18, CAST_D19, CAST_D20, CAST_D21, CAST_D22, CAST_D23, CAST_D24, CAST_D25, CAST_D26, CAST_D27, CAST_D28, CAST_D29, CAST_D30, CAST_DUO, CAST_FIRST, CAST_JOIN, CAST_StoryDialoguePresenter, DAY02, DAY11, DAY21, DAY25, DAY26, DAY27, DAY28, DAY29, DAY30, EXTRA_GameRoot, EXTRA_ManagementWorkspaceUI, EXTRA_UIStandard, EXTRA_bond_events, EXTRA_council_campaign_days, EXTRA_crown_events, EXTRA_endings, EXTRA_events, EXTRA_front_day_overlays, EXTRA_memory_entries, EXTRA_memory_entries_new, EXTRA_raid_missions, EXTRA_region_events, SUPPLEMENT_DAY05, SUPPLEMENT_DAY06, SUPPLEMENT_DAY07, SUPPLEMENT_DAY08, SUPPLEMENT_DAY09, SUPPLEMENT_DAY10, SUPPLEMENT_DAY11, SUPPLEMENT_DAY12, SUPPLEMENT_DAY13, SUPPLEMENT_DAY14, SUPPLEMENT_DAY15, SUPPLEMENT_DAY16, SUPPLEMENT_DAY17, SUPPLEMENT_DAY18, SUPPLEMENT_DAY19, SUPPLEMENT_DAY20, SUPPLEMENT_DAY21, SUPPLEMENT_DAY22, SUPPLEMENT_DAY23, SUPPLEMENT_DAY24, SUPPLEMENT_DAY25, SUPPLEMENT_DAY26, SUPPLEMENT_DAY27, SUPPLEMENT_DAY28, SUPPLEMENT_DAY29, SUPPLEMENT_DAY30, SUPPLEMENT_EXTRA_ApprovedPlacementView, SUPPLEMENT_EXTRA_MonsterWorkspaceUI, SUPPLEMENT_EXTRA_ResultWorkspaceUI, SUPPLEMENT_EXTRA_council_endings, SUPPLEMENT_EXTRA_duo_events_new, SUPPLEMENT_EXTRA_ending_rules, SUPPLEMENT_EXTRA_endings, SUPPLEMENT_EXTRA_front_operations, SUPPLEMENT_EXTRA_fronts, SUPPLEMENT_EXTRA_join_scenes, SUPPLEMENT_EXTRA_raid_missions, SUPPLEMENT_EXTRA_update2_seeded_campaign, SUPPLEMENT_EXTRA_v122_stage10_ui, SUPPLEMENT_EXTRA_v130r_map_ui, SUPPLEMENT_TUTORIAL, TUTORIAL.
현재 적용분 검증은 아래 최종 체크포인트에 기록했다. 추가 적용 후 관련 검증을 다시 실행한다.
헤드의 별도 병합 지시 전까지 사용자 확인 대기.

## 9. 작업 트리

기존 import3개 보존·스테이징 제외. tmp/v131_text/full/ 산출물 커밋 제외. 키 값·키 해시·키 길이 기록 없음.


### 최종 체크포인트 판정

**처리·적용분만 TARGETED_PASS, 전체 목표는 PARTIAL이다.** 미처리 원문은 처리 완료로 세지 않았다.
모든 적용 대사 본문은 아르곤 응답을 그대로 복사하거나, 허용된 실패 원문 유지다. Codex 문장 편집은 0자다.
0160a2의 1차 적용분 156개를 동결 원문으로 복원한 뒤 진행했고, 승인된 0160d 30개를 모두 재사용·적용했다.

| 확인 | 결과 |
|---|---|
| 적용분 원문 응답 SHA-256 | 3,865개 일치, 변조 0 |
| 글자 수·자리표시자·용어집 | 최종 적용분 오류 0 |
| 0121b 공통 컨트롤/실제 글꼴 | 3언어×1280/1920×100/115%, 188,848배치·폭 초과/넘침 0 |
| 실제 DAY1~30 대사 경로 | 216장면·768조건 경로·19,469확인 PASS |
| 실제 대화 소유권 | 172확인 PASS |
| Python 도구 직접 검사 | 7개+기존13개=20개 PASS |
| Windows release QA export / EXE | export0, EXE25확인·오류0, 960×540 6장 |
| 자연 캠페인 자동 진행 | 변경 전·후 모두 DAY5 본전투/재도전 패배. DAY30 자연 완주 미확인 |
| 기존 통합 검사 | 전·후 58단언 PASS·종료코드0. 양쪽 모두 종료 시 리소스1개 경고/오류 잔존 |

추가 자연 캠페인 진단은 전투 승패를 바꾸지 않았다. 시험 도구에 실제 ‘성장 확인’ 버튼 입력을 보완한 뒤 동일한 시드·자동 배치·정상 재도전 1회로 비교했다. DAY1~5 승패·왕좌 HP 투영은 변경 전·후 동일하다. 대사 분기 순회와 자연 완주를 구분한다.

실제 글꼴 실측에서 발견한 중국어 후보 6개는 모두 동결 원문으로 복원했다. 3개는 장면별 재요청 상한 소진으로 원문 유지, 3개는 크레딧 충전 후 재요청 대기다. 이 대기 3개는 미처리 7,211개에 포함된다.

### 실제 EXE 대표 캡처

QA 사본에만 넣은 자동화가 실제 StoryDirector/legacy 표시 API를 호출했다. 출시용 프로젝트에는 QA autoload를 추가하지 않았다. 아래 여섯 장을 직접 열람했고 본문 잘림은 없었다. 새 그림·초상 수정은 없다.

| 언어 | DAY1 | 합류 대사 |
|---|---|---|
| 한국어 | [캡처1](../../tmp/v131_text/full/ko-01-day1.png) | [캡처2](../../tmp/v131_text/full/ko-02-frog.png) |
| 영어 | [캡처1](../../tmp/v131_text/full/en-01-day1.png) | [캡처2](../../tmp/v131_text/full/en-02-frog.png) |
| 간체 | [캡처1](../../tmp/v131_text/full/zh_CN-01-day1.png) | [캡처2](../../tmp/v131_text/full/zh_CN-02-frog.png) |

### 남은 범위·재개

[남은 7,211개 포인터와 재요청 잔여 횟수](V131_DIALOGUE_FULL_REMAINING_2026-10-21.csv).
DAY25~30 잔여, DAY2/11/21 간체 실측 재요청3개, 동료/유대/합동/전투 반응, 튜토리얼, 기억·후일담·요약 보충 등이 남아 있다.

API 응답 `HTTP 402 / RESOURCE_EXHAUSTED / prepayment credits depleted`로 중단됐다. 2/4/8/16/32/64/120초 지수 대기와 8회 전송 재시도 후에도 같았다. 결제·자동 충전·키·프로젝트·권한은 변경하지 않았다. [공식 선불 안내](https://ai.google.dev/gemini-api/docs/billing#prepay).

충전 확인 후 현재 작업트리에서 키는 환경 변수로만 읽고 아래 순서로 재개한다. 다른 모델·외부 작성자로 대체하지 않는다.

```powershell
if ([string]::IsNullOrWhiteSpace($env:GEMINI_API_KEY)) { . 'C:\Users\blueh\Desktop\진행중인프로젝트\_orchestra\gemini_key.ps1' }
python tools/dialogue_full.py run
python tools/run_dialogue_full_qa.py layout
# 실측 실패가 있으면: python tools/dialogue_full.py repair-runtime
python tools/dialogue_full.py sync-aliases
python tools/dialogue_full.py shard-evidence
python tools/dialogue_full.py verify
python tools/dialogue_full.py verify-structure
```

추가 적용 후 관련 검증·실제 EXE 캡처와 최종 검증 SHA를 갱신한다. 이 검증은 위 Reviewed SHA의 적용분에만 유효하다. 6시간 상한은 처음 요청의 작업 세션 기준이며 이번 체크포인트는 크레딧 소진 때문에 일찍 남겼다. 이후 새 재개 세션에서는 시작 시각과 시간 상한을 다시 기록한다.

로컬 `tmp/v131_text/full/manifest.json`·원본 파일 캐시는 유지했다. 캐시가 없는 작업트리는 증거 JSON의 `frozen_manifest`를 같은 UTF-8 JSON 형식으로 복구하고, `base_sha`의 소스 파일을 `git show <base_sha>:<source>`로 `tmp/v131_text/full/original_files/` 아래 복구한 뒤 재개한다. 각 원본 문자열은 대조 CSV와 응답 shard에도 보존돼 있다.

장별 로컬 커밋과 재개 체크포인트만 만들었다. push·브랜치 병합·태그·Release·Steam·개인 세이브 변경은 없다. 마지막 제품/도구 커밋은 위 Reviewed SHA이며, 최종 문서 커밋은 이 파일을 포함한 `git log -1`로 확인한다. 기존 미커밋 import 3개는 동일 바이트로 보존했다.

**사용자 확인 대기.** 크레딧 충전 후 남은 범위를 진행하며 `codex/v131` 병합은 헤드의 별도 지시를 따른다.


## 10. 종료 체크리스트

- [x] 0160d 프롬프트·성격표·예시·요청 모델 확인.
- [x] 승인 파일럿 30개와 적용분 3,865개의 무편집 출처 대조.
- [x] 길이·용어·치환자·실제 글꼴 폭·넘침·소유권·스토리 분기 확인.
- [x] 실제 EXE 6장 열람과 자연 완주 미확인 진단 기록.
- [x] 세션 보고·CURRENT·대조 CSV·증거·남은 범위·파일 목록 작성.
- [x] 기존 import 3개 보존, 로컬 커밋만 수행.
- [ ] 크레딧 충전 후 남은 7,211개 적용 및 재검증.
- [ ] 사용자 확인. `codex/v131` 병합은 헤드 별도 지시.

## 11. 장면별 대표 비교


### STORY_D01_COMBAT_TIME_01 · 변경 0/6

- `STORY_D01_COMBAT_TIME_01_001` (ko)
  - 원문: 여기가 소문난 수상한 구멍인가요? 안녕하세요. 혹시 오늘 무너지실 예정인가요?
  - 아르곤: 여기가 소문난 수상한 구멍인가요? 안녕하세요. 혹시 오늘 무너지실 예정인가요?
- `STORY_D01_COMBAT_TIME_01_002` (ko)
  - 원문: 구멍이 아니다! 아직 외벽 설치 전인 마왕성이다!
  - 아르곤: 구멍이 아니다! 아직 외벽 설치 전인 마왕성이다!
- `STORY_D01_COMBAT_TIME_01_001` (en)
  - 원문: Is this the suspicious hole I've heard about? Hello! Are you scheduled to collapse today?
  - 아르곤: Is this the suspicious hole I've heard about? Hello! Are you scheduled to collapse today?

### STORY_D01_COMBAT_TIME_02 · 변경 1/6

- `STORY_D01_COMBAT_TIME_02_001` (zh_CN)
  - 원문: 入侵者是探险者米洛。好奇心很旺盛，察言观色的能力稍显不足。
  - 아르곤: 入侵者是探险者米洛。好奇心挺足，就是不太会看脸色。
- `STORY_D01_COMBAT_TIME_02_001` (ko)
  - 원문: 침입자는 탐험가 밀로입니다. 호기심이 많고 눈치가 조금 부족합니다.
  - 적용(검사 실패 후 원문 유지): 침입자는 탐험가 밀로입니다. 호기심이 많고 눈치가 조금 부족합니다.
- `STORY_D01_COMBAT_TIME_02_002` (ko)
  - 원문: 오, 앞에는 말랑한 벽이 있고 뒤에서는 불이 날아오네요. 독특한 환영식이군요.
  - 아르곤: 오, 앞에는 말랑한 벽이 있고 뒤에서는 불이 날아오네요. 독특한 환영식이군요.

### STORY_D01_COMBAT_TIME_03 · 변경 1/6

- `STORY_D01_COMBAT_TIME_03_002` (en)
  - 원문: It is a welcome party. Your gift is a fireball. No exchanges or refunds.
  - 아르곤: It's a welcome party! Your gift is a fireball. No exchanges or refunds.
- `STORY_D01_COMBAT_TIME_03_001` (ko)
  - 원문: 푸딩은 벽 아니야! 벽보다 귀엽고, 벽보다 잘 튕겨!
  - 아르곤: 푸딩은 벽 아니야! 벽보다 귀엽고, 벽보다 잘 튕겨!
- `STORY_D01_COMBAT_TIME_03_002` (ko)
  - 원문: 환영식 맞아. 선물은 화염구고, 교환과 환불은 안 돼.
  - 아르곤: 환영식 맞아. 선물은 화염구고, 교환과 환불은 안 돼.

### STORY_D01_COMBAT_TIME_04 · 변경 0/6

- `STORY_D01_COMBAT_TIME_04_001` (ko)
  - 원문: 잠깐만요. 조사서 제목을 ‘별일 없는 동굴’에서 ‘별일이 너무 많은 동굴’로 고칠게요!
  - 아르곤: 잠깐만요. 조사서 제목을 ‘별일 없는 동굴’에서 ‘별일이 너무 많은 동굴’로 고칠게요!
- `STORY_D01_COMBAT_TIME_04_002` (ko)
  - 원문: 마지막 단어도 고쳐라. 동굴이 아니라 마왕성이다. 별 세 개짜리로 써라!
  - 아르곤: 마지막 단어도 고쳐라. 동굴이 아니라 마왕성이다. 별 세 개짜리로 써라!
- `STORY_D01_COMBAT_TIME_04_001` (en)
  - 원문: One moment! I'm changing my report from 'Uneventful Cave' to 'Far Too Eventful Cave'!
  - 아르곤: One moment! I'm changing my report from 'Uneventful Cave' to 'Far Too Eventful Cave'!

### STORY_D01_MANAGEMENT_ENTRY · 변경 16/24

- `STORY_D01_MANAGEMENT_ENTRY_002` (ko)
  - 원문: 크흠. 첫 회의를 시작한다. 왕국을 두려움에 떨게 할 계획부터 듣겠다!
  - 아르곤: 크흠! 첫 회의다. 왕국을 벌벌 떨게 할 계획부터 보고하라!
- `STORY_D01_MANAGEMENT_ENTRY_003` (ko)
  - 원문: 왕국보다 먼저 천장에서 물방울이 떨고 있습니다.
  - 아르곤: 왕국보다 천장 물방울이 먼저 떨고 있습니다.
- `STORY_D01_MANAGEMENT_ENTRY_004` (ko)
  - 원문: 저건 공포 연출이다. 동굴 전체가 긴장해서 식은땀을 흘리는 거지.
  - 아르곤: 저건 공포 연출이다! 동굴도 내 위엄에 식은땀을 흘리는 거지.

### STORY_D01_PLACEMENT_FRONT · 변경 0/6

- `STORY_D01_PLACEMENT_FRONT_001` (ko)
  - 원문: 푸딩 옆이다! 곱, 말랑한 벽 옆의 안 말랑한 주먹 한다!
  - 아르곤: 푸딩 옆이다! 곱, 말랑한 벽 옆의 안 말랑한 주먹 한다!
- `STORY_D01_PLACEMENT_FRONT_002` (ko)
  - 원문: 둘이 막으면 두 배로 안 지나가!
  - 아르곤: 둘이 막으면 두 배로 안 지나가!
- `STORY_D01_PLACEMENT_FRONT_001` (en)
  - 원문: Next to Pudding! Gob be the not-squishy fist beside the squishy wall!
  - 아르곤: Next to Pudding! Gob be the not-squishy fist beside the squishy wall!

### STORY_D01_PLACEMENT_REAR · 변경 0/6

- `STORY_D01_PLACEMENT_REAR_001` (ko)
  - 원문: 핀 옆이다! 불 피한 녀석은 곱이 때린다!
  - 아르곤: 핀 옆이다! 불 피한 녀석은 곱이 때린다!
- `STORY_D01_PLACEMENT_REAR_002` (ko)
  - 원문: 좋아. 나는 굽고 넌 뒤집어. 완벽한 조리 순서야.
  - 아르곤: 좋아. 나는 굽고 넌 뒤집어. 완벽한 조리 순서야.
- `STORY_D01_PLACEMENT_REAR_001` (en)
  - 원문: Next to Pynn! Gob hit anyone who dodges the fire!
  - 아르곤: Next to Pynn! Gob hit anyone who dodges the fire!

### STORY_D01_PRECOMBAT · 변경 5/24

- `STORY_D01_PRECOMBAT_001` (ko)
  - 원문: 푸딩은 앞이 제자리입니다. 몸으로 길을 막는 데는 그곳이 가장 잘 맞습니다.
  - 아르곤: 푸딩은 앞줄이 제자리입니다. 몸으로 길을 막기엔 거기가 딱입니다.
- `STORY_D01_PRECOMBAT_007` (ko)
  - 원문: 그리고 모두에게 내릴 지침은 ‘사수’입니다. 오늘은 제자리를 지키는 것부터 배우십시오.
  - 아르곤: 그리고 전원 지침은 ‘사수’입니다. 오늘은 제자리 지키는 것부터 배우십시오.
- `STORY_D01_PRECOMBAT_001` (en)
  - 원문: Pudding belongs at the front. That's the best place to block the path with that body.
  - 아르곤: Pudding belongs up front. With a body like that, it's the best spot to block the way.

### STORY_D01_RESULT_LOSS · 변경 0/6

- `STORY_D01_RESULT_LOSS_001` (ko)
  - 원문: 왕좌가 부서졌습니다. 첫날부터 부동산 소유권이 흔들리고 있습니다.
  - 아르곤: 왕좌가 부서졌습니다. 첫날부터 부동산 소유권이 흔들리고 있습니다.
- `STORY_D01_RESULT_LOSS_002` (ko)
  - 원문: 왕좌 할부도 아직 안 끝났는데!
  - 아르곤: 왕좌 할부도 아직 안 끝났는데!
- `STORY_D01_RESULT_LOSS_001` (en)
  - 원문: The throne is broken. Our claim to the property is already shaky on day one.
  - 아르곤: The throne is broken. Our claim to the property is already shaky on day one.

### STORY_D01_RESULT_WIN · 변경 19/24

- `STORY_D01_RESULT_WIN_001` (ko)
  - 원문: 이겼다! 첫날부터 승리라니, 역시 나는 타고난 마왕이군!
  - 아르곤: 이겼다! 첫날부터 이기다니, 역시 난 타고난 마왕이군!
- `STORY_D01_RESULT_WIN_003` (ko)
  - 원문: 지휘관의 목소리도 전력이다. 내 목은 지금 아주 전투적으로 쉬었다.
  - 아르곤: 지휘관 목소리도 전력이다! 내 목은 지금 아주 전투적으로 쉬었다.
- `STORY_D01_RESULT_WIN_004` (ko)
  - 원문: 정산 끝났습니다. 악명과 금화가 조금 늘었고, 목캔디 비용이 조금 줄었습니다.
  - 아르곤: 정산 끝났습니다. 악명과 금화가 좀 늘었고, 목캔디 예산이 좀 줄었습니다.

### STORY_D02_COMBAT_TIME_01 · 변경 2/6

- `STORY_D02_COMBAT_TIME_01_002` (en)
  - 원문: The throne is valuable too! That wasn't an invitation!
  - 아르곤: The throne is valuable too! Wait—don't take that!
- `STORY_D02_COMBAT_TIME_01_002` (zh_CN)
  - 원문: 王座也很值钱！不是让你搬走的意思！
  - 아르곤: 王座也很值钱！等等，不是叫你搬走！
- `STORY_D02_COMBAT_TIME_01_001` (ko)
  - 원문: 목표는 보물 보관실. 왕좌는 무겁고 보물은 가볍거든.
  - 아르곤: 목표는 보물 보관실. 왕좌는 무겁고 보물은 가볍거든.

### STORY_D02_COMBAT_TIME_02 · 변경 6/6

- `STORY_D02_COMBAT_TIME_02_001` (ko)
  - 원문: 마왕님, 적에게 자산 목록을 설명하지 마십시오.
  - 아르곤: 마왕님, 적에게 재산 목록을 읊지 마십시오.
- `STORY_D02_COMBAT_TIME_02_002` (ko)
  - 원문: 좋은 정보 고마워. 다음 견적서에 왕좌도 넣어둘게.
  - 아르곤: 목록 잘 들었어. 다음 견적엔 왕좌도 넣어 둘게.
- `STORY_D02_COMBAT_TIME_02_001` (en)
  - 원문: My lord, please stop explaining our asset inventory to the enemy.
  - 아르곤: My lord, please stop reading our asset list to the enemy.

### STORY_D02_COMBAT_TIME_03 · 변경 0/6

- `STORY_D02_COMBAT_TIME_03_001` (ko)
  - 원문: 멈춰! 곱이 아직 안 때렸다!
  - 아르곤: 멈춰! 곱이 아직 안 때렸다!
- `STORY_D02_COMBAT_TIME_03_002` (ko)
  - 원문: 도둑한테 멈추라고 해서 멈추면 그건 줄 서는 손님이지.
  - 아르곤: 도둑한테 멈추라고 해서 멈추면 그건 줄 서는 손님이지.
- `STORY_D02_COMBAT_TIME_03_001` (en)
  - 원문: Stop! Gob hasn't hit you yet!
  - 아르곤: Stop! Gob hasn't hit you yet!

### STORY_D02_COMBAT_TIME_04 · 변경 0/6

- `STORY_D02_COMBAT_TIME_04_001` (ko)
  - 원문: 그럼 불로 줄을 그어줄게. 저기부터 차례대로 맞아.
  - 아르곤: 그럼 불로 줄을 그어줄게. 저기부터 차례대로 맞아.
- `STORY_D02_COMBAT_TIME_04_002` (ko)
  - 원문: 아야. 보안 점수 수정. 귀엽고 허술한데 생각보다 따끔해.
  - 아르곤: 아야. 보안 점수 수정. 귀엽고 허술한데 생각보다 따끔해.
- `STORY_D02_COMBAT_TIME_04_001` (en)
  - 원문: Then I'll draw a line with fire. Take your hits in order, starting there.
  - 아르곤: Then I'll draw a line with fire. Take your hits in order, starting there.

### STORY_D02_MANAGEMENT_ENTRY · 변경 20/23

- `STORY_D02_MANAGEMENT_ENTRY_001` (ko)
  - 원문: 보물 보관실 개방이 끝났습니다. 내용물보다 명패가 더 비싸 보이는 게 장점입니다.
  - 아르곤: 보물 보관실을 열었습니다. 알맹이보다 명패가 더 비싸 보이는 게 장점입니다.
- `STORY_D02_MANAGEMENT_ENTRY_004` (ko)
  - 원문: 마지막 것은 보물이 아니다. 아무도 발견해선 안 되는 기밀문서다.
  - 아르곤: 마지막 건 보물이 아니다! 누구도 봐선 안 될 기밀문서다.
- `STORY_D02_MANAGEMENT_ENTRY_005` (ko)
  - 원문: 그래서 금고 가장 안쪽에 넣었습니다. 언젠가는 반드시 발견돼야 합니다.
  - 아르곤: 그래서 금고 맨 안쪽에 모셨습니다. 납부일 전엔 꼭 발견돼야 하거든요.

### STORY_D02_PRECOMBAT · 변경 0/24

- `STORY_D02_PRECOMBAT_001` (ko)
  - 원문: 니아는 왕좌보다 보물 보관실을 먼저 노립니다. 주 경로만 지키면 놓칠 수 있습니다.
  - 아르곤: 니아는 왕좌보다 보물 보관실을 먼저 노립니다. 주 경로만 지키면 놓칠 수 있습니다.
- `STORY_D02_PRECOMBAT_002` (ko)
  - 원문: 저 금고 안에는 우리 성의 전 재산이 들어 있다.
  - 아르곤: 저 금고 안에는 우리 성의 전 재산이 들어 있다.
- `STORY_D02_PRECOMBAT_003` (ko)
  - 원문: 정확히는 전 재산과 제 존재 이유의 상당 부분입니다.
  - 아르곤: 정확히는 전 재산과 제 존재 이유의 상당 부분입니다.

### STORY_D02_RESULT_WIN · 변경 0/30

- `STORY_D02_RESULT_WIN_001` (ko)
  - 원문: 보물 손실 0. 제 심장도 놀라서 멈출 뻔했습니다.
  - 아르곤: 보물 손실 0. 제 심장도 놀라서 멈출 뻔했습니다.
- `STORY_D02_RESULT_WIN_002` (ko)
  - 원문: 보물 손실 발생! 장부 글씨가 떨립니다. 제 손은 없는데 글씨가 먼저 떨립니다!
  - 아르곤: 보물 손실 발생! 장부 글씨가 떨립니다. 제 손은 없는데 글씨가 먼저 떨립니다!
- `STORY_D02_RESULT_WIN_003` (ko)
  - 원문: 너 원래 심장 없잖아.
  - 아르곤: 너 원래 심장 없잖아.

### STORY_D03_COMBAT_BOSS_HP_25 · 변경 0/6

- `STORY_D03_COMBAT_BOSS_HP_25_001` (ko)
  - 원문: 레온, 네가 견습이라도 용사라면 나도 신입이라도 마왕이다. 여기서 물러서진 않는다.
  - 아르곤: 레온, 네가 견습이라도 용사라면 나도 신입이라도 마왕이다. 여기서 물러서진 않는다.
- `STORY_D03_COMBAT_BOSS_HP_25_002` (ko)
  - 원문: 좋아. 적어도 말뿐인 마왕은 아니구나. 그럼 나도 끝까지 간다!
  - 아르곤: 좋아. 적어도 말뿐인 마왕은 아니구나. 그럼 나도 끝까지 간다!
- `STORY_D03_COMBAT_BOSS_HP_25_001` (en)
  - 원문: Leon, if an apprentice can be a hero, a newcomer can be a demon lord. I'm not backing down.
  - 아르곤: Leon, if an apprentice can be a hero, a newcomer can be a demon lord. I'm not backing down.

### STORY_D03_COMBAT_BOSS_HP_50 · 변경 0/6

- `STORY_D03_COMBAT_BOSS_HP_50_001` (ko)
  - 원문: 밖에서 보니까 둘 다 직함부터 키우고 실력은 따라가는 중이네.
  - 아르곤: 밖에서 보니까 둘 다 직함부터 키우고 실력은 따라가는 중이네.
- `STORY_D03_COMBAT_BOSS_HP_50_002` (ko)
  - 원문: 함정은 용기로 돌파한다! 아야! 매뉴얼에 통증 정도는 안 적혀 있었는데!
  - 아르곤: 함정은 용기로 돌파한다! 아야! 매뉴얼에 통증 정도는 안 적혀 있었는데!
- `STORY_D03_COMBAT_BOSS_HP_50_001` (en)
  - 원문: From out here, it looks like both of you grew your titles first. Your skills are still catching up.
  - 아르곤: From out here, it looks like both of you grew your titles first. Your skills are still catching up.

### STORY_D03_COMBAT_BOSS_HP_75 · 변경 0/12

- `STORY_D03_COMBAT_BOSS_HP_75_001` (ko)
  - 원문: 마왕 {{player_name}}! 나는 견습 용사 레온! 이 어둠의 소굴을 해방하겠다!
  - 아르곤: 마왕 {{player_name}}! 나는 견습 용사 레온! 이 어둠의 소굴을 해방하겠다!
- `STORY_D03_COMBAT_BOSS_HP_75_002` (ko)
  - 원문: 소굴이 아니다. 마왕성이다. 아직 작지만 호칭은 지켜라!
  - 아르곤: 소굴이 아니다. 마왕성이다. 아직 작지만 호칭은 지켜라!
- `STORY_D03_COMBAT_BOSS_HP_75_003` (ko)
  - 원문: 용사 매뉴얼에는 소굴, 동굴, 성채 등 악의 거점이라고 적혀 있다!
  - 아르곤: 용사 매뉴얼에는 소굴, 동굴, 성채 등 악의 거점이라고 적혀 있다!

### STORY_D03_MANAGEMENT_ENTRY · 변경 9/24

- `STORY_D03_MANAGEMENT_ENTRY_004` (ko)
  - 원문: 회복 둥지도 열었습니다. 치료비라는 단어가 무서워서 둥지라고 부르기로 했습니다.
  - 아르곤: 회복 둥지도 열었습니다. 치료비라는 말이 더 무서워서 둥지라 부르기로 했습니다.
- `STORY_D03_MANAGEMENT_ENTRY_002` (zh_CN)
  - 원문: 终于来勇者了吗。巴蒂，我的登场台词准备好了吗？
  - 아르곤: 终于来勇者了！巴蒂，我的登场台词准备好了吗？
- `STORY_D03_MANAGEMENT_ENTRY_003` (en)
  - 원문: Three lines prepared. I've also allowed for two and a half to be interrupted by combat.
  - 아르곤: Three lines prepared. I also factored in two and a half getting cut off mid-battle.

### STORY_D03_PRECOMBAT · 변경 0/24

- `STORY_D03_PRECOMBAT_001` (ko)
  - 원문: 생존 우선 지침을 쓰면 위험한 부하가 회복 둥지 쪽으로 물러납니다.
  - 아르곤: 생존 우선 지침을 쓰면 위험한 부하가 회복 둥지 쪽으로 물러납니다.
- `STORY_D03_PRECOMBAT_002` (ko)
  - 원문: 후퇴는 비겁함이 아니다. 다음 허세를 오래 부리기 위한 재정비다.
  - 아르곤: 후퇴는 비겁함이 아니다. 다음 허세를 오래 부리기 위한 재정비다.
- `STORY_D03_PRECOMBAT_003` (ko)
  - 원문: 마왕님 허세는 회복 둥지 두 개로도 부족할 것 같은데.
  - 아르곤: 마왕님 허세는 회복 둥지 두 개로도 부족할 것 같은데.

### STORY_D03_RESULT_LOSS · 변경 2/6

- `STORY_D03_RESULT_LOSS_002` (ko)
  - 원문: 그건 내 권위와 허리 지지대를 동시에 담당하던 왕좌다!
  - 아르곤: 그건 내 권위와 허리까지 함께 받쳐 주던 왕좌다!
- `STORY_D03_RESULT_LOSS_002` (zh_CN)
  - 원문: 那可是同时支撑着我的威严和腰椎的王座！
  - 아르곤: 那可是同时支撑着我的威严和老腰的王座！
- `STORY_D03_RESULT_LOSS_001` (ko)
  - 원문: 해냈다! 그런데 이 왕좌, 생각보다 쉽게 부서져서 조금 미안하다.
  - 아르곤: 해냈다! 그런데 이 왕좌, 생각보다 쉽게 부서져서 조금 미안하다.

### STORY_D03_RESULT_WIN · 변경 5/24

- `STORY_D03_RESULT_WIN_001` (zh_CN)
  - 원문: 我输了。下次我会在手册里给你们的魔王城另开一个条目。
  - 아르곤: 我输了。下次我会在手册里给你们的魔王城单开一条。
- `STORY_D03_RESULT_WIN_006` (en)
  - 원문: Day three: apprentice hero repelled. We now have one piece of evidence for calling this cave a castle.
  - 아르곤: Day three: apprentice hero repelled. We finally have one excuse to call this cave a castle.
- `STORY_D03_RESULT_WIN_006` (zh_CN)
  - 원문: 第三天，击退见习勇者。现在我们总算有一个理由，硬说这个洞穴是一座城了。
  - 아르곤: 第三天，击退见习勇者。我们总算有一条理由，硬说这山洞是座城了。

### STORY_D04_DEFENSE_ARRIVAL · 변경 0/6

- `STORY_D04_DEFENSE_ARRIVAL_001` (ko)
  - 원문: 표지판대로 왔는데 마을이 왜 가시 복도부터 시작하죠?
  - 아르곤: 표지판대로 왔는데 마을이 왜 가시 복도부터 시작하죠?
- `STORY_D04_DEFENSE_ARRIVAL_002` (ko)
  - 원문: 우리 교통 정책의 첫 이용객이군. 만족도 조사는 전투 뒤에 받겠다!
  - 아르곤: 우리 교통 정책의 첫 이용객이군. 만족도 조사는 전투 뒤에 받겠다!
- `STORY_D04_DEFENSE_ARRIVAL_001` (en)
  - 원문: I followed the sign. Why does the village start with a Spike Corridor?
  - 아르곤: I followed the sign. Why does the village start with a Spike Corridor?

### STORY_D04_MANAGEMENT_ENTRY · 변경 12/24

- `STORY_D04_MANAGEMENT_ENTRY_001` (ko)
  - 원문: 레온을 물리친 소문이 퍼지고 있습니다. 이제 기다리기만 해서는 악명이 천천히 오릅니다.
  - 아르곤: 레온을 물리친 소문이 퍼지고 있습니다. 다만 가만히 기다려선 악명이 더디게 오릅니다.
- `STORY_D04_MANAGEMENT_ENTRY_002` (ko)
  - 원문: 그럼 우리가 찾아가는 건가? 드디어 침공이라는 단어를 쓸 때군.
  - 아르곤: 그럼 우리가 쳐들어가는 건가? 드디어 침공이란 말을 써 보는군!
- `STORY_D04_MANAGEMENT_ENTRY_007` (ko)
  - 원문: 마지막 것은 정식 기술인가?
  - 아르곤: 마지막 건 정식 기술이냐?

### STORY_D04_RAID_RESOLUTION · 변경 0/57

- `STORY_D04_RAID_RESOLUTION_001` (ko)
  - 원문: 주변에 마을 사람은 없습니다. 지금 돌리면 아무도 모릅니다.
  - 아르곤: 주변에 마을 사람은 없습니다. 지금 돌리면 아무도 모릅니다.
- `STORY_D04_RAID_RESOLUTION_002` (ko)
  - 원문: 왼쪽으로 조금만. 너무 돌리면 우리도 집에 못 돌아간다.
  - 아르곤: 왼쪽으로 조금만. 너무 돌리면 우리도 집에 못 돌아간다.
- `STORY_D04_RAID_RESOLUTION_011` (ko)
  - 원문: 훌륭하다. 오늘부터 우리 성의 편의시설은 인구 0명, 왕좌 1개다!
  - 아르곤: 훌륭하다. 오늘부터 우리 성의 편의시설은 인구 0명, 왕좌 1개다!

### STORY_D04_RAID_ROSTER · 변경 0/39

- `STORY_D04_RAID_ROSTER_001` (ko)
  - 원문: 목표는 파괴가 아니라 방향을 살짝 돌리는 겁니다. 탐험가가 우리 성 쪽으로 길을 잘못 들게 만드십시오.
  - 아르곤: 목표는 파괴가 아니라 방향을 살짝 돌리는 겁니다. 탐험가가 우리 성 쪽으로 길을 잘못 들게 만드십시오.
- `STORY_D04_RAID_ROSTER_002` (ko)
  - 원문: 내 첫 원정이 나무판자와의 싸움이라니.
  - 아르곤: 내 첫 원정이 나무판자와의 싸움이라니.
- `STORY_D04_RAID_ROSTER_011` (ko)
  - 원문: 돌리는 것까지만. 표지판 이사는 다음 원정이다.
  - 아르곤: 돌리는 것까지만. 표지판 이사는 다음 원정이다.

### STORY_D05_COMBAT_TIME_01 · 변경 4/6

- `STORY_D05_COMBAT_TIME_01_002` (ko)
  - 원문: 푸딩 기억해? 오늘도 못 지나가!
  - 아르곤: 벽 아니야, 푸딩이 오늘도 막아!
- `STORY_D05_COMBAT_TIME_01_001` (en)
  - 원문: This room again! Even the squishy wall is exactly where it was!
  - 아르곤: This room again! Even that squishy wall is in the same spot!
- `STORY_D05_COMBAT_TIME_01_002` (en)
  - 원문: You remember Pudding? Still not getting through!
  - 아르곤: Wall? I'm Pudding! Still not getting through!

### STORY_D05_COMBAT_TIME_02 · 변경 1/6

- `STORY_D05_COMBAT_TIME_02_001` (ko)
  - 원문: 기억은 하는데 반가운 상황은 아닌 것 같아요!
  - 아르곤: 기억은 나는데 반가워할 분위기는 아닌데요!
- `STORY_D05_COMBAT_TIME_02_002` (ko)
  - 원문: 길 잃었으면 곱 따라와! 곱도 어디 가는지는 모른다!
  - 아르곤: 길 잃었으면 곱 따라와! 곱도 어디 가는지는 모른다!
- `STORY_D05_COMBAT_TIME_02_001` (en)
  - 원문: I remember, but I wouldn't call this a happy reunion!
  - 아르곤: I remember, but I wouldn't call this a happy reunion!

### STORY_D05_COMBAT_TIME_03 · 변경 0/6

- `STORY_D05_COMBAT_TIME_03_001` (ko)
  - 원문: 곱을 따라가지 마라! 특히 우리 편도!
  - 아르곤: 곱을 따라가지 마라! 특히 우리 편도!
- `STORY_D05_COMBAT_TIME_03_002` (ko)
  - 원문: 저쪽 복도 끝에 출구 있어. 중간에 화염구가 좀 있을 뿐이야.
  - 아르곤: 저쪽 복도 끝에 출구 있어. 중간에 화염구가 좀 있을 뿐이야.
- `STORY_D05_COMBAT_TIME_03_001` (en)
  - 원문: Don't follow Gob! That especially goes for our side!
  - 아르곤: Don't follow Gob! That especially goes for our side!

### STORY_D05_COMBAT_TIME_04 · 변경 3/6

- `STORY_D05_COMBAT_TIME_04_002` (ko)
  - 원문: 이제 알겠나. 이 성에서는 길 하나에도 이야기가 있다!
  - 아르곤: 이제 알겠나? 이 성에선 길 하나에도 레시피가 있다!
- `STORY_D05_COMBAT_TIME_04_002` (en)
  - 원문: Now do you understand? Every path in this castle has a story!
  - 아르곤: See? Every path in this castle has a story, and a recipe!
- `STORY_D05_COMBAT_TIME_04_002` (zh_CN)
  - 원문: 这下明白了吗？这座城里，每条路都有故事！
  - 아르곤: 这下懂了吧？本城每条路有故事，也有火候！

### STORY_D05_MANAGEMENT_ENTRY · 변경 20/24

- `STORY_D05_MANAGEMENT_ENTRY_003` (ko)
  - 원문: 사실 복도 지도도 조금 틀려서 우리 정찰대도 어제 두 번 길을 잃었습니다.
  - 아르곤: 다만 복도 지도도 좀 틀려서 어제 우리 정찰대도 두 번이나 헤맸습니다.
- `STORY_D05_MANAGEMENT_ENTRY_004` (ko)
  - 원문: 그건 적에게 말하지 마라. 고등 전술의 신비가 사라진다.
  - 아르곤: 적에겐 절대 말 마라! 고등 전술의 신비가 다 깨진다.
- `STORY_D05_MANAGEMENT_ENTRY_005` (ko)
  - 원문: 오늘 보급 상자에 마왕성 도장을 찍는 원정도 선택할 수 있습니다.
  - 아르곤: 오늘은 보급 상자에 마왕성 도장만 찍고 오는 원정도 있습니다.

### STORY_D05_PRECOMBAT · 변경 0/24

- `STORY_D05_PRECOMBAT_001` (ko)
  - 원문: 저기요! 이 길 아까도 지나온 것 같은데 벽의 물자국 모양만 달라요!
  - 아르곤: 저기요! 이 길 아까도 지나온 것 같은데 벽의 물자국 모양만 달라요!
- `STORY_D05_PRECOMBAT_002` (ko)
  - 원문: 우리 성의 길은 침입자의 마음을 비추는 미로다.
  - 아르곤: 우리 성의 길은 침입자의 마음을 비추는 미로다.
- `STORY_D05_PRECOMBAT_003` (ko)
  - 원문: 공사 중 복도를 잘못 연결한 결과입니다.
  - 아르곤: 공사 중 복도를 잘못 연결한 결과입니다.

### STORY_D05_RAID_RESULT · 변경 0/9

- `STORY_D05_RAID_RESULT_001` (ko)
  - 원문: 보급 상자마다 마왕성 도장을 찍었습니다. 하나는 거꾸로 찍었지만 더 수상해 보여서 그냥 뒀습니다!
  - 아르곤: 보급 상자마다 마왕성 도장을 찍었습니다. 하나는 거꾸로 찍었지만 더 수상해 보여서 그냥 뒀습니다!
- `STORY_D05_RAID_RESULT_002` (ko)
  - 원문: 왕국 측에서는 조직적 물류 공격으로 오해할 가능성이 높습니다.
  - 아르곤: 왕국 측에서는 조직적 물류 공격으로 오해할 가능성이 높습니다.
- `STORY_D05_RAID_RESULT_003` (ko)
  - 원문: 도장 하나로 조직이 생겼군. 우리보다 왕국이 우리를 높게 평가한다.
  - 아르곤: 도장 하나로 조직이 생겼군. 우리보다 왕국이 우리를 높게 평가한다.

### STORY_D05_RESULT_WIN · 변경 0/24

- `STORY_D05_RESULT_WIN_001` (ko)
  - 원문: 인정할게요. 이곳은 작은데 이상하게 다시는 오기 싫을 만큼 길어요.
  - 아르곤: 인정할게요. 이곳은 작은데 이상하게 다시는 오기 싫을 만큼 길어요.
- `STORY_D05_RESULT_WIN_002` (ko)
  - 원문: ‘작지만 길다.’ 오늘 받은 최고의 건축 평가군.
  - 아르곤: ‘작지만 길다.’ 오늘 받은 최고의 건축 평가군.
- `STORY_D05_RESULT_WIN_003` (ko)
  - 원문: 보통은 불편하다는 뜻입니다.
  - 아르곤: 보통은 불편하다는 뜻입니다.

### data/campaign_days.json#/day_5/combat_start_lines · 변경 0/3

- `9fdd572f0383b8caa8911ab6::ko` (ko)
  - 원문: 밀로: 잠깐만요. 여기가 왕좌 앞이면 방금 지나온 왕좌는 뭔가요?
  - 아르곤: 밀로: 잠깐만요. 여기가 왕좌 앞이면 방금 지나온 왕좌는 뭔가요?
- `밀로: 잠깐만요. 여기가 왕좌 앞이면 방금 지나온 왕좌는 뭔가요?` (en)
  - 원문: Milo: Wait. If we're in front of the Throne, what was that Throne we just passed?
  - 아르곤: Milo: Wait. If we're in front of the Throne, what was that Throne we just passed?
- `밀로: 잠깐만요. 여기가 왕좌 앞이면 방금 지나온 왕좌는 뭔가요?` (zh_CN)
  - 원문: 米洛：等等。如果这里是王座前，那刚才路过的王座又是什么？
  - 아르곤: 米洛：等等。如果这里是王座前，那刚才路过的王座又是什么？

### data/campaign_days.json#/day_5/management_lines · 변경 2/6

- `d1aa9d39636a2785b484ff3d::ko` (ko)
  - 원문: 바티: 오늘은 길 잃은 탐험가 비중이 높습니다. 배치를 정비하고 다음 원정도 준비하십시오.
  - 아르곤: 바티: 오늘은 길 잃은 탐험가가 많습니다. 배치를 손보고 다음 원정도 준비하십시오.
- `바티: 오늘은 길 잃은 탐험가 비중이 높습니다. 배치를 정비하고 다음 원정도 준비하십시오.` (en)
  - 원문: Bati: Many of today's intruders are lost explorers. Refine your placements and prepare the next expedition.
  - 아르곤: Bati: Today's intruders are mostly lost explorers. Adjust your placements and prepare the next expedition.
- `bf9c719452e78b659bbd18ca::ko` (ko)
  - 원문: 밀로: 이 지도에 왕좌가 세 군데나 표시되어 있는데요?
  - 아르곤: 밀로: 이 지도에 왕좌가 세 군데나 표시되어 있는데요?

### STORY_D06_COMBAT_01 · 변경 0/12

- `STORY_D06_COMBAT_01_001` (ko)
  - 원문: 탐험가들이 앞을 열었네. 그럼 난 늘 하던 대로 비싼 쪽으로 갈게.
  - 아르곤: 탐험가들이 앞을 열었네. 그럼 난 늘 하던 대로 비싼 쪽으로 갈게.
- `STORY_D06_COMBAT_01_002` (ko)
  - 원문: 늘 하던 대로라니! 두 번째 방문으로 단골인 척하지 마라!
  - 아르곤: 늘 하던 대로라니! 두 번째 방문으로 단골인 척하지 마라!
- `STORY_D06_COMBAT_01_003` (ko)
  - 원문: 단골 할인은 없습니다! 오히려 재침입 할증이 붙습니다!
  - 아르곤: 단골 할인은 없습니다! 오히려 재침입 할증이 붙습니다!

### STORY_D06_COMBAT_02 · 변경 4/12

- `STORY_D06_COMBAT_02_002` (ko)
  - 원문: 진행 상황을 실시간으로 보고하지 말고 발부터 움직여.
  - 아르곤: 입으로 생중계하지 말고 발부터 움직여.
- `STORY_D06_COMBAT_02_004` (ko)
  - 원문: 네가 자꾸 시험하러 오니까 말이지. 다음엔 만점 받을 준비를 해라.
  - 아르곤: 네가 자꾸 시험하러 오니까 말이지. 다음엔 만점 줄 준비나 해라.
- `STORY_D06_COMBAT_02_002` (zh_CN)
  - 원문: 别实时播报进度了，先动腿。
  - 아르곤: 少现场解说了，先动腿。

### STORY_D06_MANAGEMENT · 변경 2/33

- `STORY_D06_MANAGEMENT_005` (ko)
  - 원문: 마왕님, 숨긴 위치까지 설명하실 필요는 없었습니다.
  - 아르곤: 마왕님, 숨긴 곳까지 알려 주실 필요는 없었습니다.
- `STORY_D06_MANAGEMENT_005` (en)
  - 원문: My lord, you did not need to disclose the hiding place.
  - 아르곤: My lord, you didn't have to tell her the hiding spot.
- `STORY_D06_MANAGEMENT_001` (ko)
  - 원문: 안녕. 예고한 대로 보안 재평가하러 왔어. 예약 손님은 문 열어 주는 거지?
  - 아르곤: 안녕. 예고한 대로 보안 재평가하러 왔어. 예약 손님은 문 열어 주는 거지?

### STORY_D06_PRECOMBAT · 변경 0/24

- `STORY_D06_PRECOMBAT_001` (ko)
  - 원문: 탐험가가 주 경로를 열고, 니아와 도둑들이 보물 보관실로 파고듭니다.
  - 아르곤: 탐험가가 주 경로를 열고, 니아와 도둑들이 보물 보관실로 파고듭니다.
- `STORY_D06_PRECOMBAT_002` (ko)
  - 원문: 푸딩은 전선을 붙잡고, 곱은 빠지는 도둑을 쫓아라. 핀은 뒤에서 빈틈을 태워라.
  - 아르곤: 푸딩은 전선을 붙잡고, 곱은 빠지는 도둑을 쫓아라. 핀은 뒤에서 빈틈을 태워라.
- `STORY_D06_PRECOMBAT_003` (ko)
  - 원문: 빈틈도 타? 그럼 다 타기 전에 곱이 때린다!
  - 아르곤: 빈틈도 타? 그럼 다 타기 전에 곱이 때린다!

### STORY_D06_RESULT_WIN · 변경 1/36

- `STORY_D06_RESULT_WIN_001` (en)
  - 원문: I'll grade your movements more than your doors. And what you actually managed to protect.
  - 아르곤: I'll grade your footwork over your doors. And what you actually managed to protect.
- `STORY_D06_RESULT_WIN_001` (ko)
  - 원문: 점수는 문보다 움직임을 더 많이 볼 거야. 실제로 뭘 지켰는지도 포함해서.
  - 아르곤: 점수는 문보다 움직임을 더 많이 볼 거야. 실제로 뭘 지켰는지도 포함해서.
- `STORY_D06_RESULT_WIN_002` (ko)
  - 원문: 드디어 내 마왕성이 도둑에게 교육 기관으로 인정받았군.
  - 아르곤: 드디어 내 마왕성이 도둑에게 교육 기관으로 인정받았군.

### data/campaign_days.json#/day_6/combat_start_lines · 변경 0/3

- `7095649b741ef88c180155d7::ko` (ko)
  - 원문: 니아: 자, 보물 방 문이 잠겨 있는지부터 확인해볼까?
  - 아르곤: 니아: 자, 보물 방 문이 잠겨 있는지부터 확인해볼까?
- `니아: 자, 보물 방 문이 잠겨 있는지부터 확인해볼까?` (en)
  - 원문: Nia: Now, shall we start by checking whether the Treasury door is locked?
  - 아르곤: Nia: Now, shall we start by checking whether the Treasury door is locked?
- `니아: 자, 보물 방 문이 잠겨 있는지부터 확인해볼까?` (zh_CN)
  - 원문: 妮娅：来，先看看宝库的门有没有锁吧？
  - 아르곤: 妮娅：来，先看看宝库的门有没有锁吧？

### data/campaign_days.json#/day_6/management_lines · 변경 0/9

- `9df444191366fb04615cce34::ko` (ko)
  - 원문: 니아: 오늘의 보안 평점은 보물 방이 얼마나 빨리 비는지로 매길게.
  - 아르곤: 니아: 오늘의 보안 평점은 보물 방이 얼마나 빨리 비는지로 매길게.
- `d0c8315afdb182d9b1adf1d6::ko` (ko)
  - 원문: 골딘: 평점보다 금화 잔액이 더 중요한 지표입니다.
  - 아르곤: 골딘: 평점보다 금화 잔액이 더 중요한 지표입니다.
- `612ffca5b691d2158a156680::ko` (ko)
  - 원문: 바티: 보물 방 주변에 병력이나 감시 초소를 붙여두는 편이 좋습니다.
  - 아르곤: 바티: 보물 방 주변에 병력이나 감시 초소를 붙여두는 편이 좋습니다.

### STORY_D07_COMBAT_01 · 변경 0/12

- `STORY_D07_COMBAT_01_001` (ko)
  - 원문: 탐험가가 주 경로로 들어옵니다. 도둑은 뒤늦게 보물 방으로 향합니다.
  - 아르곤: 탐험가가 주 경로로 들어옵니다. 도둑은 뒤늦게 보물 방으로 향합니다.
- `STORY_D07_COMBAT_01_002` (ko)
  - 원문: 강화한 시설을 중심으로 버텨라. 돈 들인 만큼 일을 시켜야 한다!
  - 아르곤: 강화한 시설을 중심으로 버텨라. 돈 들인 만큼 일을 시켜야 한다!
- `STORY_D07_COMBAT_01_003` (ko)
  - 원문: 훌륭한 비용 회수 정신입니다.
  - 아르곤: 훌륭한 비용 회수 정신입니다.

### STORY_D07_COMBAT_02 · 변경 1/12

- `STORY_D07_COMBAT_02_004` (ko)
  - 원문: 방어선 안정. 선택한 시설이 제대로 기능하고 있습니다.
  - 아르곤: 방어선은 안정적입니다. 강화한 시설도 제 몫을 하네요.
- `STORY_D07_COMBAT_02_001` (ko)
  - 원문: 강화한 방 튼튼하다! 곱이 벽 한 번 쳐 봐도 돼?
  - 아르곤: 강화한 방 튼튼하다! 곱이 벽 한 번 쳐 봐도 돼?
- `STORY_D07_COMBAT_02_002` (ko)
  - 원문: 적을 쳐라! 우리 시설 내구도 시험은 오늘 항목에 없다!
  - 아르곤: 적을 쳐라! 우리 시설 내구도 시험은 오늘 항목에 없다!

### STORY_D07_MANAGEMENT · 변경 0/42

- `STORY_D07_MANAGEMENT_001` (ko)
  - 원문: 금화 90, 마력 30이면 시설 하나를 한 단계 강화할 수 있습니다.
  - 아르곤: 금화 90, 마력 30이면 시설 하나를 한 단계 강화할 수 있습니다.
- `STORY_D07_MANAGEMENT_002` (ko)
  - 원문: 숫자가 왜 그렇게 당당하게 큰가? 조금 미안한 척이라도 해라.
  - 아르곤: 숫자가 왜 그렇게 당당하게 큰가? 조금 미안한 척이라도 해라.
- `STORY_D07_MANAGEMENT_011` (ko)
  - 원문: 도둑의 우회 동선을 더 빨리 확인할 수 있겠습니다.
  - 아르곤: 도둑의 우회 동선을 더 빨리 확인할 수 있겠습니다.

### STORY_D07_PRECOMBAT · 변경 11/24

- `STORY_D07_PRECOMBAT_002` (ko)
  - 원문: 가능은 합니다. 미래의 마왕님께서 현재의 마왕님에게 돈을 보내 주시면 됩니다.
  - 아르곤: 되긴 합니다. 미래의 마왕님께서 지금의 마왕님께 돈을 보내 주시면요.
- `STORY_D07_PRECOMBAT_006` (ko)
  - 원문: 정답은 없습니다. 오늘 배치와 앞으로의 운영에 맞는 시설을 고르십시오.
  - 아르곤: 정답은 없습니다. 오늘 배치와 앞으로의 운영에 맞는 걸 고르십시오.
- `STORY_D07_PRECOMBAT_007` (ko)
  - 원문: 좋아. 완벽한 성은 나중에 만들고, 오늘 필요한 성부터 만든다.
  - 아르곤: 좋아. 완벽한 성은 나중에 짓고, 오늘 필요한 성부터 짓는다.

### STORY_D07_RESULT_WIN · 변경 6/24

- `STORY_D07_RESULT_WIN_003` (ko)
  - 원문: 투자 비용은 컸지만 수리비 예상치가 내려갔습니다. 장기적으로는 이익입니다.
  - 아르곤: 목돈은 들었지만 앞으론 수리비가 줄어듭니다. 길게 보면 남는 장사죠.
- `STORY_D07_RESULT_WIN_008` (ko)
  - 원문: 내일은 푸딩·곱·핀의 성장 징후를 점검하겠습니다. 로로의 정찰 보고도 도착할 예정입니다.
  - 아르곤: 내일은 푸딩·곱·핀이 얼마나 컸는지 살피겠습니다. 로로의 정찰 보고도 들어올 겁니다.
- `STORY_D07_RESULT_WIN_003` (en)
  - 원문: The investment was substantial, but projected repairs are down. A profit in the long run.
  - 아르곤: It cost plenty up front, but future repair bills dropped. We'll come out ahead.

### data/campaign_days.json#/day_7/combat_start_lines · 변경 0/3

- `840af88af578781497b30c4f::ko` (ko)
  - 원문: 바티: 강화한 시설의 위치가 오늘 방어 결과를 가를 겁니다.
  - 아르곤: 바티: 강화한 시설의 위치가 오늘 방어 결과를 가를 겁니다.
- `바티: 강화한 시설의 위치가 오늘 방어 결과를 가를 겁니다.` (en)
  - 원문: Bati: The location of your upgraded facility will decide today's defense.
  - 아르곤: Bati: The location of your upgraded facility will decide today's defense.
- `바티: 강화한 시설의 위치가 오늘 방어 결과를 가를 겁니다.` (zh_CN)
  - 원문: 巴蒂：强化设施的位置，将决定今天的防御结果。
  - 아르곤: 巴蒂：强化设施的位置，将决定今天的防御结果。

### data/campaign_days.json#/day_7/management_lines · 변경 6/6

- `b02708382638a25a2b567cb9::ko` (ko)
  - 원문: 골딘: 금화 90, 마력 30이면 시설 하나를 당장 강화할 수 있습니다.
  - 아르곤: 골딘: 금화 90, 마력 30이면 시설 딱 하나는 강화할 수 있습니다.
- `93f8611bb9fcf1b839310cca::ko` (ko)
  - 원문: 바티: 병영은 가장 안정적이고, 감시 초소는 도둑 대응이 빠릅니다. 회복 둥지는 긴 전투에 맞습니다.
  - 아르곤: 바티: 무난한 건 병영이고, 도둑 잡기엔 감시 초소, 오래 버티려면 회복 둥지가 딱입니다.
- `골딘: 금화 90, 마력 30이면 시설 하나를 당장 강화할 수 있습니다.` (en)
  - 원문: Goldin: With 90 gold and 30 mana, we can upgrade one facility right away.
  - 아르곤: Goldin: With 90 gold and 30 mana, our budget covers just one upgrade.

### STORY_D08_COMBAT_01 · 변경 0/12

- `STORY_D08_COMBAT_01_001` (ko)
  - 원문: 오늘은 성장을 확인하는 전투입니다. 후반의 도둑 하나를 놓치지 마십시오.
  - 아르곤: 오늘은 성장을 확인하는 전투입니다. 후반의 도둑 하나를 놓치지 마십시오.
- `STORY_D08_COMBAT_01_002` (ko)
  - 원문: 푸딩, 어제보다 오래 막을게!
  - 아르곤: 푸딩, 어제보다 오래 막을게!
- `STORY_D08_COMBAT_01_003` (ko)
  - 원문: 곱도 어제보다 빨리 때릴게!
  - 아르곤: 곱도 어제보다 빨리 때릴게!

### STORY_D08_COMBAT_02 · 변경 3/12

- `STORY_D08_COMBAT_02_002` (zh_CN)
  - 원문: 后方盗贼进入！目前正在走廊拐角系鞋带！
  - 아르곤: 后方盗贼进入！正蹲在走廊拐角系鞋带呢！
- `STORY_D08_COMBAT_02_003` (zh_CN)
  - 원문: 他等我们！好盗贼！
  - 아르곤: 在等我们！好盗贼！
- `STORY_D08_COMBAT_02_004` (zh_CN)
  - 원문: 不是善良，是大意。现在抓住他。
  - 아르곤: 那叫大意，不叫好。快去抓他。

### STORY_D08_MANAGEMENT · 변경 3/24

- `STORY_D08_MANAGEMENT_008` (ko)
  - 원문: 농담처럼 보여도 실제 성장 징후가 맞습니다. 셋 모두 다음 역할로 넘어갈 준비를 시작했습니다.
  - 아르곤: 장난 같아도 확실히 자랐다는 뜻입니다. 셋 다 다음 역할을 맡을 준비를 시작했습니다.
- `STORY_D08_MANAGEMENT_008` (en)
  - 원문: It may sound like a joke, but these are real signs of growth. All three are preparing for their next roles.
  - 아르곤: It sounds like a joke, but it proves they've grown. All three are getting ready for their next roles.
- `STORY_D08_MANAGEMENT_008` (zh_CN)
  - 원문: 听着像玩笑，却确实是成长迹象。三位都开始为下一个职责做好准备了。
  - 아르곤: 听着像玩笑，但确实是长本事了。三个都在准备接手下一份职责了。

### STORY_D08_PRECOMBAT · 변경 2/24

- `STORY_D08_PRECOMBAT_002` (en)
  - 원문: You fired fire, and the candles went out?
  - 아르곤: You shot fire, and the candles went out?
- `STORY_D08_PRECOMBAT_002` (zh_CN)
  - 원문: 发射了火，为什么蜡烛反而灭了？
  - 아르곤: 明明放了火，蜡烛怎么反而灭了？
- `STORY_D08_PRECOMBAT_001` (ko)
  - 원문: 내 화염구도 커졌어. 어제 시험했더니 촛불 세 개가 동시에 꺼졌지.
  - 아르곤: 내 화염구도 커졌어. 어제 시험했더니 촛불 세 개가 동시에 꺼졌지.

### STORY_D08_RESULT_WIN · 변경 6/24

- `STORY_D08_RESULT_WIN_008` (ko)
  - 원문: 과장할 필요가 없을지도 모릅니다. 왕국이 정식 조사관 아이리스를 보내고 있습니다.
  - 아르곤: 부풀릴 필요도 없겠습니다. 왕국이 정식 조사관 아이리스를 보내고 있거든요.
- `STORY_D08_RESULT_WIN_002` (en)
  - 원문: You don't have to do it alone. But if that's what you want, you'll become our strongest shield.
  - 아르곤: You don't have to do it alone. Still, if you want to, you'll be our sturdiest wall.
- `STORY_D08_RESULT_WIN_005` (en)
  - 원문: I'll spread that story through the village. With three times the excitement.
  - 아르곤: I'll spread that story through the village, hyped up three times over.

### data/campaign_days.json#/day_8/combat_start_lines · 변경 0/3

- `39aef6d0d937cabdcf026f27::ko` (ko)
  - 원문: 바티: 오늘은 성장 확인이 우선입니다. 후반 도둑 하나만 놓치지 않으면 됩니다.
  - 아르곤: 바티: 오늘은 성장 확인이 우선입니다. 후반 도둑 하나만 놓치지 않으면 됩니다.
- `바티: 오늘은 성장 확인이 우선입니다. 후반 도둑 하나만 놓치지 않으면 됩니다.` (en)
  - 원문: Bati: Today, checking growth comes first. Just don't let that one late thief slip away.
  - 아르곤: Bati: Today, checking growth comes first. Just don't let that one late thief slip away.
- `바티: 오늘은 성장 확인이 우선입니다. 후반 도둑 하나만 놓치지 않으면 됩니다.` (zh_CN)
  - 원문: 巴蒂：今天优先确认成长情况。只要别放跑后期的那名盗贼即可。
  - 아르곤: 巴蒂：今天优先确认成长情况。只要别放跑后期的那名盗贼即可。

### data/campaign_days.json#/day_8/management_lines · 변경 0/9

- `052754aef888583821d0f73b::ko` (ko)
  - 원문: 푸딩: 몸이 조금 단단해진 것 같아요. 다음엔 입구를 더 오래 막을 수 있을지도요.
  - 아르곤: 푸딩: 몸이 조금 단단해진 것 같아요. 다음엔 입구를 더 오래 막을 수 있을지도요.
- `23ea6eea9195ed866186011e::ko` (ko)
  - 원문: 고브: 그럼 난 더 빨리 따라붙으면 되지? 성장하면 도망가는 녀석부터 잡는다!
  - 아르곤: 고브: 그럼 난 더 빨리 따라붙으면 되지? 성장하면 도망가는 녀석부터 잡는다!
- `548f9710685345e64b63b3ee::ko` (ko)
  - 원문: 로로: 나는 아직 정규 방어전 투입보다 정찰이 맞아. 지도와 소문은 맡겨 둬.
  - 아르곤: 로로: 나는 아직 정규 방어전 투입보다 정찰이 맞아. 지도와 소문은 맡겨 둬.

### data/campaign_days.json#/day_8/result_lines · 변경 0/6

- `4cd7f0dcbe35c19012a6910d::ko` (ko)
  - 원문: 성장 예고: 푸딩, 고브, 핀의 다음 역할을 확인했다. (growth_preview)
  - 아르곤: 성장 예고: 푸딩, 고브, 핀의 다음 역할을 확인했다. (growth_preview)
- `4edb2e158b2198d4f682c786::ko` (ko)
  - 원문: 몬스터 운용: 로로는 방어전 배치 전까지 원정/정찰 지원으로 유지한다.
  - 아르곤: 몬스터 운용: 로로는 방어전 배치 전까지 원정/정찰 지원으로 유지한다.
- `몬스터 운용: 로로는 방어전 배치 전까지 원정~1정찰 지원으로 유지한다.` (en)
  - 원문: Monster roles: Rolo remains on expedition/scouting support until ready for defense placement.
  - 아르곤: Monster roles: Rolo remains on expedition/scouting support until ready for defense placement.

### STORY_D09_COMBAT_01 · 변경 2/12

- `STORY_D09_COMBAT_01_002` (en)
  - 원문: Don't pass arbitrary judgment on my minions in the middle of battle.
  - 아르곤: Don't grade my minions on a whim in the middle of battle!
- `STORY_D09_COMBAT_01_003` (en)
  - 원문: It isn't arbitrary. It's observation. The three work together better than expected.
  - 아르곤: It isn't a whim. It's observation. The three work together better than expected.
- `STORY_D09_COMBAT_01_001` (ko)
  - 원문: 전열은 푸딩이 고정하고, 후열의 핀이 화력을 보충합니다. 곱은 빈틈을 메우는군요.
  - 아르곤: 전열은 푸딩이 고정하고, 후열의 핀이 화력을 보충합니다. 곱은 빈틈을 메우는군요.

### STORY_D09_COMBAT_02 · 변경 1/12

- `STORY_D09_COMBAT_02_004` (ko)
  - 원문: 조사관 뒤로 도둑 둘이 움직입니다. 기록에 신경 쓰다 금고를 놓치지 마십시오.
  - 아르곤: 조사관 뒤로 도둑 둘이 움직입니다. 기록 챙기다 금고는 털리지 마십시오.
- `STORY_D09_COMBAT_02_001` (ko)
  - 원문: 적한테 칭찬받고 힘내지 마. 그래도 기록은 정확하네.
  - 아르곤: 적한테 칭찬받고 힘내지 마. 그래도 기록은 정확하네.
- `STORY_D09_COMBAT_02_002` (ko)
  - 원문: 곱 기록도 해! ‘엄청 세고 더 엄청 셈’이라고!
  - 아르곤: 곱 기록도 해! ‘엄청 세고 더 엄청 셈’이라고!

### STORY_D09_MANAGEMENT · 변경 9/30

- `STORY_D09_MANAGEMENT_003` (ko)
  - 원문: 그 경우에는 제가 먼저 도망가겠습니다.
  - 아르곤: 세금이면 장부 안고 제가 먼저 뜁니다.
- `STORY_D09_MANAGEMENT_006` (ko)
  - 원문: 저런 유형은 지도보다 머릿속 기록이 더 정확합니다.
  - 아르곤: 저런 쪽은 지도보다 머릿속 기록이 더 정확합니다.
- `STORY_D09_MANAGEMENT_008` (ko)
  - 원문: 오늘도 문제 해결이 너무 직접적이구나.
  - 아르곤: 오늘도 해결법이 참 주먹구구구나.

### STORY_D09_PRECOMBAT · 변경 4/24

- `STORY_D09_PRECOMBAT_002` (ko)
  - 원문: 당연하다. 모든 돌 하나가 내 천재적인 설계 아래 놓였다.
  - 아르곤: 당연하다! 돌멩이 하나까지 내 천재적인 설계로 놓였지.
- `STORY_D09_PRECOMBAT_002` (en)
  - 원문: Naturally. Every stone was placed according to my brilliant design.
  - 아르곤: Naturally. Every single stone was placed by my brilliant design.
- `STORY_D09_PRECOMBAT_002` (zh_CN)
  - 원문: 当然。每一块石头，都是按照我的天才设计放下的。
  - 아르곤: 当然！每一块石头，都是按我的天才设计放下的。

### STORY_D09_RESULT_WIN · 변경 0/24

- `STORY_D09_RESULT_WIN_001` (ko)
  - 원문: 단순한 우연으로 버틴 성은 아니군요. 보고서의 위험 등급을 올리겠습니다.
  - 아르곤: 단순한 우연으로 버틴 성은 아니군요. 보고서의 위험 등급을 올리겠습니다.
- `STORY_D09_RESULT_WIN_002` (ko)
  - 원문: 드디어 왕국 공문서가 내 위엄을 인정하는군.
  - 아르곤: 드디어 왕국 공문서가 내 위엄을 인정하는군.
- `STORY_D09_RESULT_WIN_003` (ko)
  - 원문: 위험 등급 상승은 축하장이 아니라 병력이 늘어난다는 뜻입니다.
  - 아르곤: 위험 등급 상승은 축하장이 아니라 병력이 늘어난다는 뜻입니다.

### data/campaign_days.json#/day_9/combat_start_lines · 변경 2/6

- `바티: 조사관 1명, 도둑 2명입니다. 오늘은 배치가 흐트러지면 바로 티가 납니다.` (en)
  - 원문: Bati: 1 investigator and 2 thieves. Any gaps in our placements will show immediately today.
  - 아르곤: Bati: 1 investigator and 2 thieves. Any gaps in our placements will show right away today.
- `바티: 조사관 1명, 도둑 2명입니다. 오늘은 배치가 흐트러지면 바로 티가 납니다.` (zh_CN)
  - 원문: 巴蒂：调查官1名，盗贼2名。今天只要部署有缺口，就会立刻显露出来。
  - 아르곤: 巴蒂：调查官1名，盗贼2名。今天只要部署有缺口，就会立刻暴露出来。
- `435f0a47edb7f00730e3ce95::ko` (ko)
  - 원문: 아이리스: 입구, 병영, 왕좌. 방어선의 의도가 보입니다.
  - 아르곤: 아이리스: 입구, 병영, 왕좌. 방어선의 의도가 보입니다.

### data/campaign_days.json#/day_9/management_lines · 변경 0/6

- `abb03be5a514d9ac377dab0e::ko` (ko)
  - 원문: 아이리스: 이 성의 방 배치는 우연이 아니군요. 전열과 보물 방 사이의 흐름을 기록하겠습니다.
  - 아르곤: 아이리스: 이 성의 방 배치는 우연이 아니군요. 전열과 보물 방 사이의 흐름을 기록하겠습니다.
- `5502a6674e65378fbef0c67d::ko` (ko)
  - 원문: 바티: 조사관은 탐험가보다 오래 버팁니다. 주 경로에서 붙잡고 후방 도둑을 따로 처리하세요.
  - 아르곤: 바티: 조사관은 탐험가보다 오래 버팁니다. 주 경로에서 붙잡고 후방 도둑을 따로 처리하세요.
- `바티: 조사관은 탐험가보다 오래 버팁니다. 주 경로에서 붙잡고 후방 도둑을 따로 처리하세요.` (en)
  - 원문: Bati: Investigators last longer than explorers. Hold them on the main route and deal with thieves in the rear separately.
  - 아르곤: Bati: Investigators last longer than explorers. Hold them on the main route and deal with thieves in the rear separately.

### data/campaign_days.json#/day_9/result_lines · 변경 0/3

- `e91a368425c128df1c8a5f9b::ko` (ko)
  - 원문: 신규 적 확인: 왕국 조사관은 왕좌를 목표로 움직이며 탐험가보다 오래 버틴다. (investigator_class)
  - 아르곤: 신규 적 확인: 왕국 조사관은 왕좌를 목표로 움직이며 탐험가보다 오래 버틴다. (investigator_class)
- `신규 적 확인: 왕국 조사관은 왕좌를 목표로 움직이며 탐험가보다 오래 버틴다. (investigator_class)` (en)
  - 원문: New enemy identified: Kingdom Investigators move toward the Throne and last longer than explorers. (investigator_class)
  - 아르곤: New enemy identified: Kingdom Investigators move toward the Throne and last longer than explorers. (investigator_class)
- `신규 적 확인: 왕국 조사관은 왕좌를 목표로 움직이며 탐험가보다 오래 버틴다. (investigator_class)` (zh_CN)
  - 원문: 新敌人确认：王国调查官以王座为目标移动，比探险者更耐打。(investigator_class)
  - 아르곤: 新敌人确认：王国调查官以王座为目标移动，比探险者更耐打。(investigator_class)

### STORY_D10_COMBAT_01 · 변경 0/12

- `STORY_D10_COMBAT_01_001` (ko)
  - 원문: 전열 유지 확인. 보물 방 대응도 전보다 빨라졌군요.
  - 아르곤: 전열 유지 확인. 보물 방 대응도 전보다 빨라졌군요.
- `STORY_D10_COMBAT_01_002` (ko)
  - 원문: 기록할 시간에 물러나라. 오늘 보고서 결론은 이미 정해졌다. ‘침입 실패’다!
  - 아르곤: 기록할 시간에 물러나라. 오늘 보고서 결론은 이미 정해졌다. ‘침입 실패’다!
- `STORY_D10_COMBAT_01_003` (ko)
  - 원문: 지난번과 같은 길, 같은 함정이라고 생각하지 마! 전부 공부하고 왔다!
  - 아르곤: 지난번과 같은 길, 같은 함정이라고 생각하지 마! 전부 공부하고 왔다!

### STORY_D10_COMBAT_02 · 변경 8/12

- `STORY_D10_COMBAT_02_002` (ko)
  - 원문: 정답은 애초에 남의 성에 안 들어가는 거야.
  - 아르곤: 정답은 애초에 남의 성에 안 들어오는 거야.
- `STORY_D10_COMBAT_02_003` (ko)
  - 원문: 놀려도 소용없다! 이번엔 마왕의 왕좌 앞까지 반드시 간다!
  - 아르곤: 놀려도 소용없다! 이번엔 마왕의 왕좌 앞까지 꼭 간다!
- `STORY_D10_COMBAT_02_004` (ko)
  - 원문: 와라, 레온. 네가 공부한 만큼 우리도 자랐다. 오늘은 누가 더 많이 배웠는지 확인하자!
  - 아르곤: 와라, 레온. 네가 외우는 동안 우리도 자랐다. 누가 더 배웠나 시험해 보자!

### STORY_D10_MANAGEMENT · 변경 15/24

- `STORY_D10_MANAGEMENT_003` (ko)
  - 원문: 처음엔 한 글자 틀렸는데 제가 몰래 고쳤습니다. 글씨체가 좀 다르긴 합니다.
  - 아르곤: 한 글자가 틀려서 제가 몰래 고쳤습니다. 그 한 글자만 제 필체긴 합니다.
- `STORY_D10_MANAGEMENT_004` (ko)
  - 원문: 현상금 액수는 아직 작습니다. 이름 칸이 현상금 칸보다 긴 상태입니다.
  - 아르곤: 현상금 액수는 아직 작습니다. 이름 칸이 현상금 칸보다 더 깁니다.
- `STORY_D10_MANAGEMENT_007` (ko)
  - 원문: 보고 내용은 정확했습니다. 오늘은 실제 방어력을 최종 확인하겠습니다.
  - 아르곤: 제 보고는 정확했습니다. 오늘은 실제 방어력을 최종 확인하겠습니다.

### STORY_D10_PRECOMBAT · 변경 2/24

- `STORY_D10_PRECOMBAT_003` (en)
  - 원문: I already dislike the title.
  - 아르곤: I already hate that title.
- `STORY_D10_PRECOMBAT_003` (zh_CN)
  - 원문: 光标题就让人不喜欢。
  - 아르곤: 光看标题就不讨喜。
- `STORY_D10_PRECOMBAT_001` (ko)
  - 원문: 레온, 새 매뉴얼은 준비했나?
  - 아르곤: 레온, 새 매뉴얼은 준비했나?

### STORY_D10_RESULT_WIN · 변경 15/24

- `STORY_D10_RESULT_WIN_001` (ko)
  - 원문: 또 졌네. 분명 지도를 외웠는데, 너희 움직임은 지도에 없었어.
  - 아르곤: 또 졌네. 지도는 다 외웠는데, 너희 움직임은 지도에 없었어.
- `STORY_D10_RESULT_WIN_002` (ko)
  - 원문: 성은 방으로만 서 있는 게 아니다. 안에서 움직이는 녀석들이 성을 만드는 거다.
  - 아르곤: 성은 방으로만 서는 게 아니다. 안에서 뛰는 녀석들이 성을 만드는 거지.
- `STORY_D10_RESULT_WIN_005` (ko)
  - 원문: 길드 보고를 수정하겠습니다. 이곳은 임시 소굴이 아니라 성장 중인 마왕성입니다.
  - 아르곤: 길드 보고서를 고치겠습니다. 여긴 임시 소굴이 아닌 자라나는 마왕성입니다.

### data/campaign_days.json#/day_10/combat_start_lines · 변경 3/3

- `9190d9caa3ed88bbc1e9abbb::ko` (ko)
  - 원문: 바티: 오늘을 넘기면 1장은 정리됩니다. 단, 전쟁은 이제 막 알려졌을 뿐입니다.
  - 아르곤: 바티: 오늘만 넘기면 1장은 끝납니다. 단, 전쟁 소문은 이제 막 퍼졌을 뿐이죠.
- `바티: 오늘을 넘기면 1장은 정리됩니다. 단, 전쟁은 이제 막 알려졌을 뿐입니다.` (en)
  - 원문: Bati: Get through today, and Chapter 1 is settled. But word of this war has only just begun to spread.
  - 아르곤: Bati: Get through today, and Chapter 1 is settled. Though word of this war is only just getting out.
- `바티: 오늘을 넘기면 1장은 정리됩니다. 단, 전쟁은 이제 막 알려졌을 뿐입니다.` (zh_CN)
  - 원문: 巴蒂：撑过今天，第1章就告一段落。不过，这场战争的消息才刚开始传开。
  - 아르곤: 巴蒂：撑过今天，第1章就算完了。不过开战的消息才刚传出去。

### data/campaign_days.json#/day_10/management_lines · 변경 0/9

- `a938dca6a532ec6bcd8472a2::ko` (ko)
  - 원문: 바티: 길드 게시판에 우리 성 이름이 올라갔습니다. 이제 우연히 찾아오는 손님이 아닙니다.
  - 아르곤: 바티: 길드 게시판에 우리 성 이름이 올라갔습니다. 이제 우연히 찾아오는 손님이 아닙니다.
- `0098f9c14eca8cc2410db4c5::ko` (ko)
  - 원문: 아이리스: 조사 보고는 제출했습니다. 다음은 공식 토벌 절차겠군요.
  - 아르곤: 아이리스: 조사 보고는 제출했습니다. 다음은 공식 토벌 절차겠군요.
- `c2ecc278ed1ed71863113123::ko` (ko)
  - 원문: 레온: 이번엔 길을 보고 들어가겠습니다. 지난번처럼 헤매지는 않아요.
  - 아르곤: 레온: 이번엔 길을 보고 들어가겠습니다. 지난번처럼 헤매지는 않아요.

### data/campaign_days.json#/day_10/result_lines · 변경 0/6

- `d39a014713f8fde9a9fa73a0::ko` (ko)
  - 원문: 1장 클리어: 마왕성의 이름이 길드 게시판에 올랐다. (chapter_one_clear)
  - 아르곤: 1장 클리어: 마왕성의 이름이 길드 게시판에 올랐다. (chapter_one_clear)
- `ef4f12a73f3ce7ca86a52ce2::ko` (ko)
  - 원문: 다음 장 준비: 왕국은 성의 구조와 몬스터 성장을 의식하기 시작했다.
  - 아르곤: 다음 장 준비: 왕국은 성의 구조와 몬스터 성장을 의식하기 시작했다.
- `1장 클리어: 마왕성의 이름이 길드 게시판에 올랐다. (chapter_one_clear)` (en)
  - 원문: Chapter 1 cleared: The Demon Castle's name appeared on the guild board. (chapter_one_clear)
  - 아르곤: Chapter 1 cleared: The Demon Castle's name appeared on the guild board. (chapter_one_clear)

### STORY_D11_COMBAT_01 · 변경 0/12

- `STORY_D11_COMBAT_01_001` (ko)
  - 원문: 입구는 협소함. 슬라임 한 마리가 통로 대부분을 차지함.
  - 아르곤: 입구는 협소함. 슬라임 한 마리가 통로 대부분을 차지함.
- `STORY_D11_COMBAT_01_002` (ko)
  - 원문: 대부분이라뇨. 저 요즘 조금 빠졌거든요.
  - 아르곤: 대부분이라뇨. 저 요즘 조금 빠졌거든요.
- `STORY_D11_COMBAT_01_003` (ko)
  - 원문: 어디가?
  - 아르곤: 어디가?

### STORY_D11_COMBAT_02 · 변경 0/12

- `STORY_D11_COMBAT_02_001` (ko)
  - 원문: 잡담 그만! 보라색 후드 둘이 금고 쪽으로 빠진다!
  - 아르곤: 잡담 그만! 보라색 후드 둘이 금고 쪽으로 빠진다!
- `STORY_D11_COMBAT_02_002` (ko)
  - 원문: 경고문에는 가시 복도 얘기 없었잖아!
  - 아르곤: 경고문에는 가시 복도 얘기 없었잖아!
- `STORY_D11_COMBAT_02_003` (ko)
  - 원문: 경고문은 왕국이 썼는데 왜 나한테 따져?
  - 아르곤: 경고문은 왕국이 썼는데 왜 나한테 따져?

### STORY_D11_COMBAT_03 · 변경 0/12

- `STORY_D11_COMBAT_03_001` (ko)
  - 원문: ‘즉시’가 아닙니다. 조금 더 즉시 움직여 주십시오!
  - 아르곤: ‘즉시’가 아닙니다. 조금 더 즉시 움직여 주십시오!
- `STORY_D11_COMBAT_03_002` (ko)
  - 원문: 걱정 마! 저 후드가 자기 집 문처럼 느껴질 때까지 따라간다!
  - 아르곤: 걱정 마! 저 후드가 자기 집 문처럼 느껴질 때까지 따라간다!
- `STORY_D11_COMBAT_03_003` (ko)
  - 원문: 다음 무리는 없어. 지금 들어온 도둑만 막으면 돼.
  - 아르곤: 다음 무리는 없어. 지금 들어온 도둑만 막으면 돼.

### STORY_D11_MANAGEMENT · 변경 0/36

- `STORY_D11_MANAGEMENT_001` (ko)
  - 원문: 마왕님, 축하드립니다. 왕국에서 편지가 왔습니다.
  - 아르곤: 마왕님, 축하드립니다. 왕국에서 편지가 왔습니다.
- `STORY_D11_MANAGEMENT_002` (ko)
  - 원문: 드디어 조공인가?
  - 아르곤: 드디어 조공인가?
- `STORY_D11_MANAGEMENT_011` (ko)
  - 원문: 아무튼 왕국이 직접 경고할 정도면 이제 우리도 꽤 유명해졌다는 뜻이지.
  - 아르곤: 아무튼 왕국이 직접 경고할 정도면 이제 우리도 꽤 유명해졌다는 뜻이지.

### STORY_D11_PRECOMBAT · 변경 0/36

- `STORY_D11_PRECOMBAT_001` (ko)
  - 원문: 경고문 사본이 길드 게시판 세 군데에 더 붙었어. 이번에는 탐험가만 오는 게 아니야.
  - 아르곤: 경고문 사본이 길드 게시판 세 군데에 더 붙었어. 이번에는 탐험가만 오는 게 아니야.
- `STORY_D11_PRECOMBAT_002` (ko)
  - 원문: 조사관이 입구, 병영, 보물 방을 차례로 확인할 겁니다. 뒤에는 도둑도 따라옵니다.
  - 아르곤: 조사관이 입구, 병영, 보물 방을 차례로 확인할 겁니다. 뒤에는 도둑도 따라옵니다.
- `STORY_D11_PRECOMBAT_011` (ko)
  - 원문: 그 말, 오늘은 꽤 믿음직스럽다.
  - 아르곤: 그 말, 오늘은 꽤 믿음직스럽다.

### STORY_D11_RESULT_WIN · 변경 5/35

- `STORY_D11_RESULT_WIN_002` (ko)
  - 원문: 이겼는데 왜 등급이 올라갈수록 기분이 나쁘지?
  - 아르곤: 이겼는데 왜 등급이 오를수록 기분이 나쁘지?
- `STORY_D11_RESULT_WIN_003` (ko)
  - 원문: 적이 더 강해진다는 뜻까지 정확히 이해하셨기 때문입니다.
  - 아르곤: 그만큼 더 센 놈들이 온다는 뜻이라 그렇습니다.
- `STORY_D11_RESULT_WIN_004` (ko)
  - 원문: 금화 손실도 크지 않습니다. 오늘만큼은 경고문을 액자에 넣어도 되겠습니다.
  - 아르곤: 금화 손실도 적습니다. 오늘만큼은 경고문을 액자에 끼울 예산이 남습니다.

### data/campaign_days.json#/day_11/combat_start_lines · 변경 0/3

- `775630e8c7d95150bf01482d::ko` (ko)
  - 원문: 아이리스: 경고문 이후 첫 확인입니다. 입구, 병영, 보물 방 순서로 기록하겠습니다.
  - 아르곤: 아이리스: 경고문 이후 첫 확인입니다. 입구, 병영, 보물 방 순서로 기록하겠습니다.
- `아이리스: 경고문 이후 첫 확인입니다. 입구, 병영, 보물 방 순서로 기록하겠습니다.` (en)
  - 원문: Iris: First inspection after the warning. I'll document the entrance, Barracks, and Treasury, in that order.
  - 아르곤: Iris: First inspection after the warning. I'll document the entrance, Barracks, and Treasury, in that order.
- `아이리스: 경고문 이후 첫 확인입니다. 입구, 병영, 보물 방 순서로 기록하겠습니다.` (zh_CN)
  - 원문: 艾莉丝：警告书发出后的首次检查。我会依次记录入口、兵营和宝库。
  - 아르곤: 艾莉丝：警告书发出后的首次检查。我会依次记录入口、兵营和宝库。

### data/campaign_days.json#/day_11/management_lines · 변경 0/9

- `b2c4224c9fb0a2fe1016afa3::ko` (ko)
  - 원문: 바티: 왕국 경고문입니다. 표현은 점잖지만, 내용은 토벌 준비가 시작됐다는 뜻입니다.
  - 아르곤: 바티: 왕국 경고문입니다. 표현은 점잖지만, 내용은 토벌 준비가 시작됐다는 뜻입니다.
- `b4fadf83bfdc3ec9b3952c17::ko` (ko)
  - 원문: 로로: 게시판 뒤쪽에 경고문 사본이 붙었어. 정찰은 내가 계속 돌게. 방어전은 아직 무리야.
  - 아르곤: 로로: 게시판 뒤쪽에 경고문 사본이 붙었어. 정찰은 내가 계속 돌게. 방어전은 아직 무리야.
- `1ac42295d945df02b8e926ca::ko` (ko)
  - 원문: 바티: 성의 모양을 바꾸는 건 아직 이릅니다. 오늘은 기존 구조로 공식 대응을 받아냅니다.
  - 아르곤: 바티: 성의 모양을 바꾸는 건 아직 이릅니다. 오늘은 기존 구조로 공식 대응을 받아냅니다.

### data/campaign_days.json#/day_11/result_lines · 변경 0/6

- `5f8a740a7b9ead5e2a839bac::ko` (ko)
  - 원문: 2장 시작: 왕국은 마왕성을 공식 위협 후보로 기록했다. (chapter_two_started)
  - 아르곤: 2장 시작: 왕국은 마왕성을 공식 위협 후보로 기록했다. (chapter_two_started)
- `9b87170d241c5b149599ef35::ko` (ko)
  - 원문: 자산 결정: DAY 11은 기존 성/적/초상 자산을 재사용하고 Stage 02 비주얼 전환은 보류한다.
  - 아르곤: 자산 결정: DAY 11은 기존 성/적/초상 자산을 재사용하고 Stage 02 비주얼 전환은 보류한다.
- `2장 시작: 왕국은 마왕성을 공식 위협 후보로 기록했다. (chapter_two_started)` (en)
  - 원문: Chapter 2 begins: The kingdom has listed the Demon Castle as a potential official threat. (chapter_two_started)
  - 아르곤: Chapter 2 begins: The kingdom has listed the Demon Castle as a potential official threat. (chapter_two_started)

### STORY_D12_COMBAT_01 · 변경 0/12

- `STORY_D12_COMBAT_01_001` (ko)
  - 원문: 승급 개체 확인. 외형 변화 없음. 행동 효율 상승 여부를 측정합니다.
  - 아르곤: 승급 개체 확인. 외형 변화 없음. 행동 효율 상승 여부를 측정합니다.
- `STORY_D12_COMBAT_01_002` (ko)
  - 원문: 남의 성장을 숫자로만 보지 마.
  - 아르곤: 남의 성장을 숫자로만 보지 마.
- `STORY_D12_COMBAT_01_003` (ko)
  - 원문: 저희도 숫자로 봅니다. 다만 이름도 같이 부릅니다.
  - 아르곤: 저희도 숫자로 봅니다. 다만 이름도 같이 부릅니다.

### STORY_D12_COMBAT_02 · 변경 0/12

- `STORY_D12_COMBAT_02_001` (ko)
  - 원문: 도둑 둘, 늦게 들어온다! 축하 파티인 척 금고 털 생각이야!
  - 아르곤: 도둑 둘, 늦게 들어온다! 축하 파티인 척 금고 털 생각이야!
- `STORY_D12_COMBAT_02_002` (ko)
  - 원문: 파티 음식이 금화라길래.
  - 아르곤: 파티 음식이 금화라길래.
- `STORY_D12_COMBAT_02_003` (ko)
  - 원문: 그런 파티는 제 장례식뿐입니다!
  - 아르곤: 그런 파티는 제 장례식뿐입니다!

### STORY_D12_COMBAT_03 · 변경 0/12

- `STORY_D12_COMBAT_03_001` (ko)
  - 원문: 한 명만 강해졌는데도 전선이 달라졌군요.
  - 아르곤: 한 명만 강해졌는데도 전선이 달라졌군요.
- `STORY_D12_COMBAT_03_002` (ko)
  - 원문: 한 명이 앞서면 나머지 둘이 따라갈 길이 생기니까.
  - 아르곤: 한 명이 앞서면 나머지 둘이 따라갈 길이 생기니까.
- `STORY_D12_COMBAT_03_003` (ko)
  - 원문: 그렇다면 저도 다음에는 오늘 기록보다 강해져서 오겠습니다.
  - 아르곤: 그렇다면 저도 다음에는 오늘 기록보다 강해져서 오겠습니다.

### STORY_D12_MANAGEMENT · 변경 0/36

- `STORY_D12_MANAGEMENT_001` (ko)
  - 원문: 어제 전투 자료를 확인했습니다. 오늘부터 몬스터 한 명을 먼저 승급시킬 수 있습니다.
  - 아르곤: 어제 전투 자료를 확인했습니다. 오늘부터 몬스터 한 명을 먼저 승급시킬 수 있습니다.
- `STORY_D12_MANAGEMENT_002` (ko)
  - 원문: 드디어 변신인가? 날개가 커지고, 갑옷이 번쩍이고, 등장할 때 천둥이 치는 그런 거?
  - 아르곤: 드디어 변신인가? 날개가 커지고, 갑옷이 번쩍이고, 등장할 때 천둥이 치는 그런 거?
- `STORY_D12_MANAGEMENT_011` (ko)
  - 원문: 금고 냄새 말고 분위기 냄새도 맡을 줄 알아?
  - 아르곤: 금고 냄새 말고 분위기 냄새도 맡을 줄 알아?

### STORY_D12_PRECOMBAT · 변경 0/42

- `STORY_D12_PRECOMBAT_001` (ko)
  - 원문: 그래. 먼저 필요한 자리를 고르는 거지, 누가 더 소중한지 고르는 게 아니야.
  - 아르곤: 그래. 먼저 필요한 자리를 고르는 거지, 누가 더 소중한지 고르는 게 아니야.
- `STORY_D12_PRECOMBAT_002` (ko)
  - 원문: 그럼 됐어요. 먼저 간 사람이 길을 알려주면 되니까요.
  - 아르곤: 그럼 됐어요. 먼저 간 사람이 길을 알려주면 되니까요.
- `STORY_D12_PRECOMBAT_011` (ko)
  - 원문: 공식 경고문에 오른 상대에게는 예의를 갖추라고 매뉴얼이 개정됐습니다.
  - 아르곤: 공식 경고문에 오른 상대에게는 예의를 갖추라고 매뉴얼이 개정됐습니다.

### STORY_D12_RESULT_WIN · 변경 17/54

- `STORY_D12_RESULT_WIN_001` (ko)
  - 원문: 첫 승급 운용은 성공입니다. 선택한 역할이 전투 안에서 분명히 작동했습니다.
  - 아르곤: 첫 승급 운용은 성공입니다. 선택한 역할이 전투에서 확실히 통했습니다.
- `STORY_D12_RESULT_WIN_002` (ko)
  - 원문: 생각보다 다들 서운해하지 않아서 다행이다.
  - 아르곤: 생각보다 다들 안 서운해해서 다행이군.
- `STORY_D12_RESULT_WIN_011` (ko)
  - 원문: 간식 한 개와 훈련 두 배라면 비용 대비 효율은 좋습니다.
  - 아르곤: 간식 하나로 훈련 두 배라니, 남는 장사군요.

### data/campaign_days.json#/day_12/combat_start_lines · 변경 0/3

- `1bef02278b70b597224dc34c::ko` (ko)
  - 원문: 바티: 오늘은 승급 1명을 기준으로 압박이 들어옵니다. 전열, 추격, 화력 중 무엇을 골랐는지 결과가 갈릴 겁니다.
  - 아르곤: 바티: 오늘은 승급 1명을 기준으로 압박이 들어옵니다. 전열, 추격, 화력 중 무엇을 골랐는지 결과가 갈릴 겁니다.
- `바티: 오늘은 승급 1명을 기준으로 압박이 들어옵니다. 전열, 추격, 화력 중 무엇을 골랐는지 결과가 갈릴 겁니다.` (en)
  - 원문: Bati: Today's pressure assumes 1 promoted monster. Your choice of front line, pursuit, or firepower will shape the result.
  - 아르곤: Bati: Today's pressure assumes 1 promoted monster. Your choice of front line, pursuit, or firepower will shape the result.
- `바티: 오늘은 승급 1명을 기준으로 압박이 들어옵니다. 전열, 추격, 화력 중 무엇을 골랐는지 결과가 갈릴 겁니다.` (zh_CN)
  - 원문: 巴蒂：今天的压力以1名晋升魔物为基准。选择前线、追击还是火力，会带来不同结果。
  - 아르곤: 巴蒂：今天的压力以1名晋升魔物为基准。选择前线、追击还是火力，会带来不同结果。

### data/campaign_days.json#/day_12/management_lines · 변경 0/12

- `11fc471f5ae937b86b31bb9c::ko` (ko)
  - 원문: 바티: 2장부터는 몬스터 하나를 먼저 승급시킬 수 있습니다. 아직 형태 변화는 보류하고, 역할과 수치만 올립니다.
  - 아르곤: 바티: 2장부터는 몬스터 하나를 먼저 승급시킬 수 있습니다. 아직 형태 변화는 보류하고, 역할과 수치만 올립니다.
- `7491882fa2610334149d7e80::ko` (ko)
  - 원문: 푸딩: 입구를 더 오래 막을 수 있다면 먼저 서볼게요.
  - 아르곤: 푸딩: 입구를 더 오래 막을 수 있다면 먼저 서볼게요.
- `b8beda7de9d0cdb93f3f7a48::ko` (ko)
  - 원문: 고브: 도둑 잡는 일이라면 내가 빠질 수 없지.
  - 아르곤: 고브: 도둑 잡는 일이라면 내가 빠질 수 없지.

### data/campaign_days.json#/day_12/result_lines · 변경 0/6

- `43f42eccb18dbd09e2f141d8::ko` (ko)
  - 원문: 첫 승급 해금: 몬스터 승급은 1단계 역할 강화로 시작한다. (first_promotion)
  - 아르곤: 첫 승급 해금: 몬스터 승급은 1단계 역할 강화로 시작한다. (first_promotion)
- `c66348bbb0a3ab8c063adda4::ko` (ko)
  - 원문: 밸런스 기준: 2장 초반은 승급 1명, 3장은 승급 2~3명을 기대하도록 조정한다.
  - 아르곤: 밸런스 기준: 2장 초반은 승급 1명, 3장은 승급 2~3명을 기대하도록 조정한다.
- `밸런스 기준: 2장 초반은 승급 1명, 3장은 승급 2~03명을 기대하도록 조정한다.` (en)
  - 원문: Balance baseline: Early Chapter 2 is tuned for 1 promoted monster, and Chapter 3 for 2–3.
  - 아르곤: Balance baseline: Early Chapter 2 is tuned for 1 promoted monster, and Chapter 3 for 2–3.

### STORY_D13_COMBAT_01 · 변경 9/12

- `STORY_D13_COMBAT_01_002` (ko)
  - 원문: 붙잡는 것만으로 충분합니다. 혼자 쓰러뜨리려 하지 마십시오.
  - 아르곤: 붙잡기만 하면 됩니다. 혼자 쓰러뜨릴 필요는 없습니다.
- `STORY_D13_COMBAT_01_003` (ko)
  - 원문: 푸딩이 묶었어. 옆면을 태울게.
  - 아르곤: 푸딩이 묶었어. 옆구리 구울게.
- `STORY_D13_COMBAT_01_004` (ko)
  - 원문: 그리고 뒤에 숨은 조사관은 내가 맡는다!
  - 아르곤: 그럼 뒤에 숨은 조사관은 내 차지다!

### STORY_D13_COMBAT_02 · 변경 0/12

- `STORY_D13_COMBAT_02_001` (ko)
  - 원문: 방패 우회 확인. 고블린 이동 경로 수정 필요.
  - 아르곤: 방패 우회 확인. 고블린 이동 경로 수정 필요.
- `STORY_D13_COMBAT_02_002` (ko)
  - 원문: 기록하는 동안 한 바퀴 더 돌아줄까?
  - 아르곤: 기록하는 동안 한 바퀴 더 돌아줄까?
- `STORY_D13_COMBAT_02_003` (ko)
  - 원문: 한 바퀴 말고 보물 방으로 가십시오! 도둑이 들어왔습니다!
  - 아르곤: 한 바퀴 말고 보물 방으로 가십시오! 도둑이 들어왔습니다!

### STORY_D13_COMBAT_03 · 변경 0/12

- `STORY_D13_COMBAT_03_001` (ko)
  - 원문: 너희끼리 작전 회의라도 했냐?
  - 아르곤: 너희끼리 작전 회의라도 했냐?
- `STORY_D13_COMBAT_03_002` (ko)
  - 원문: 왕국은 부서가 달라서 회의를 잘 안 해.
  - 아르곤: 왕국은 부서가 달라서 회의를 잘 안 해.
- `STORY_D13_COMBAT_03_003` (ko)
  - 원문: 그건 조금 현실적이라 웃기지도 않네.
  - 아르곤: 그건 조금 현실적이라 웃기지도 않네.

### STORY_D13_MANAGEMENT · 변경 6/36

- `STORY_D13_MANAGEMENT_011` (ko)
  - 원문: 그리고 저 방패, 생각보다 불 잘 받을 것 같은데.
  - 아르곤: 게다가 저 큰 문짝, 불은 아주 잘 붙겠는데?
- `STORY_D13_MANAGEMENT_003` (ko)
  - 원문: 안 들어오면 밖에서 기다리라고 하지 뭐.
  - 아르곤: 문틀에 끼면 밖에서 기다리라 하지 뭐.
- `STORY_D13_MANAGEMENT_003` (en)
  - 원문: If it won't fit, tell him to wait outside.
  - 아르곤: If he gets stuck, he waits outside.

### STORY_D13_PRECOMBAT · 변경 1/36

- `STORY_D13_PRECOMBAT_001` (ko)
  - 원문: 방패병 하나가 전열을 오래 묶고 조사관이 뒤를 읽습니다. 후반 도둑까지 시선을 남겨두십시오.
  - 아르곤: 방패병 하나가 앞을 오래 묶고 조사관이 뒤를 읽습니다. 후반 도둑까지 눈을 남겨 두십시오.
- `STORY_D13_PRECOMBAT_002` (ko)
  - 원문: 방패를 못 뚫으면 옆으로 가면 되지?
  - 아르곤: 방패를 못 뚫으면 옆으로 가면 되지?
- `STORY_D13_PRECOMBAT_011` (ko)
  - 원문: 왕국 조사대! 방패 뒤를 유지하라!
  - 아르곤: 왕국 조사대! 방패 뒤를 유지하라!

### STORY_D13_RESULT_WIN · 변경 12/36

- `STORY_D13_RESULT_WIN_001` (ko)
  - 원문: 방패병 대응 완료. 속도보다 버티는 시간을 우선하는 병과입니다.
  - 아르곤: 방패병 대응 완료. 속도보다 버티는 게 우선인 병과입니다.
- `STORY_D13_RESULT_WIN_011` (ko)
  - 원문: 두 번째 승급은 아직 보류하겠습니다. 대신 성 자체를 키울 준비가 필요합니다.
  - 아르곤: 두 번째 승급은 잠시 미루죠. 다음엔 성 자체를 넓힐 준비부터 해야 합니다.
- `STORY_D13_RESULT_WIN_012` (ko)
  - 원문: 내일부터는 무서운 이야기를 하겠습니다. 성 업그레이드 비용 이야기입니다.
  - 아르곤: 내일은 정말 무서운 이야기를 하겠습니다. 성 업그레이드 비용입니다.

### data/campaign_days.json#/day_13/combat_start_lines · 변경 0/3

- `85dd8c0eb4e28933dc2d0f3e::ko` (ko)
  - 원문: 아이리스: 신규 대응 병과 투입. 방패병은 진입 속도보다 버티는 시간을 우선 기록하겠습니다.
  - 아르곤: 아이리스: 신규 대응 병과 투입. 방패병은 진입 속도보다 버티는 시간을 우선 기록하겠습니다.
- `아이리스: 신규 대응 병과 투입. 방패병은 진입 속도보다 버티는 시간을 우선 기록하겠습니다.` (en)
  - 원문: Iris: Deploying a new counter unit. For shieldbearers, I'll prioritize recording endurance over entry speed.
  - 아르곤: Iris: Deploying a new counter unit. For shieldbearers, I'll prioritize recording endurance over entry speed.
- `아이리스: 신규 대응 병과 투입. 방패병은 진입 속도보다 버티는 시간을 우선 기록하겠습니다.` (zh_CN)
  - 원문: 艾莉丝：投入新的应对兵种。盾兵的记录以坚守时长为主，而非进入速度。
  - 아르곤: 艾莉丝：投入新的应对兵种。盾兵的记录以坚守时长为主，而非进入速度。

### data/campaign_days.json#/day_13/management_lines · 변경 8/9

- `6c337e945dde61eeb48812fb::ko` (ko)
  - 원문: 바티: 왕국이 어제 승급 기록을 봤습니다. 오늘은 느리고 단단한 방패병을 붙여 전열을 오래 묶어둘 겁니다.
  - 아르곤: 바티: 왕국이 어제 승급 기록을 봤습니다. 오늘은 느리고 단단한 방패병으로 전열을 오래 묶어 둘 겁니다.
- `6c00a7525ac07ae032ab6c0d::ko` (ko)
  - 원문: 바티: 두 번째 승급은 아직 보류합니다. 자료가 부족한 상태에서 문어발 승급을 열면 전선 판단이 흐려집니다.
  - 아르곤: 바티: 두 번째 승급은 아직 보류입니다. 자료도 없이 문어발 승급을 열면 전선부터 꼬입니다.
- `ee16ecf93a45f0ca1f1eaa0b::ko` (ko)
  - 원문: 골딘: 느린 적이라고 방치하면 수리비가 길게 늘어납니다. 감시초소와 가시복도 사용을 권합니다.
  - 아르곤: 골딘: 느린 적이라고 방치하면 수리비는 빠르게 불어납니다. 감시초소와 가시복도를 권합니다.

### data/campaign_days.json#/day_13/result_lines · 변경 0/6

- `ddaf0097c4b2d5047a744b9e::ko` (ko)
  - 원문: 신규 적 확인: 왕국 방패병은 느리고 단단한 전열 카운터다. (shieldbearer_class)
  - 아르곤: 신규 적 확인: 왕국 방패병은 느리고 단단한 전열 카운터다. (shieldbearer_class)
- `ce182f892d4099cab023181f::ko` (ko)
  - 원문: 승급 기록: 두 번째 승급은 DAY23 계획까지 보류하고, 2장 초반은 승급 1명 기준으로 조정한다. (second_promotion_deferred)
  - 아르곤: 승급 기록: 두 번째 승급은 DAY23 계획까지 보류하고, 2장 초반은 승급 1명 기준으로 조정한다. (second_promotion_deferred)
- `승급 기록: 두 번째 승급은 DAY23 계획까지 보류하고, 2장 초반은 승급 1명 기준으로 조정한다. (second_promotion_deferred)` (en)
  - 원문: Promotion record: The second promotion is deferred until the DAY23 plan; early Chapter 2 is tuned for 1 promoted monster. (second_promotion_deferred)
  - 아르곤: Promotion record: The second promotion is deferred until the DAY23 plan; early Chapter 2 is tuned for 1 promoted monster. (second_promotion_deferred)

### STORY_D14_COMBAT_01 · 변경 0/12

- `STORY_D14_COMBAT_01_001` (ko)
  - 원문: 전열 고정! 조사관의 기록 시간을 확보한다!
  - 아르곤: 전열 고정! 조사관의 기록 시간을 확보한다!
- `STORY_D14_COMBAT_01_002` (ko)
  - 원문: 기록할 내용 하나 추가해. 방패 옆은 잘 탄다고.
  - 아르곤: 기록할 내용 하나 추가해. 방패 옆은 잘 탄다고.
- `STORY_D14_COMBAT_01_003` (ko)
  - 원문: 밀리진 않아요! 조금… 납작해질 뿐이에요!
  - 아르곤: 밀리진 않아요! 조금… 납작해질 뿐이에요!

### STORY_D14_COMBAT_02 · 변경 0/12

- `STORY_D14_COMBAT_02_001` (ko)
  - 원문: 네! 원래도 둥글어서 티 안 나요!
  - 아르곤: 네! 원래도 둥글어서 티 안 나요!
- `STORY_D14_COMBAT_02_002` (ko)
  - 원문: 후방 도둑 접근! 저들이 들고 가는 건 금화가 아니라 내일의 벽입니다!
  - 아르곤: 후방 도둑 접근! 저들이 들고 가는 건 금화가 아니라 내일의 벽입니다!
- `STORY_D14_COMBAT_02_003` (ko)
  - 원문: 금화 몇 개 훔치는데 왜 이렇게 거창해?
  - 아르곤: 금화 몇 개 훔치는데 왜 이렇게 거창해?

### STORY_D14_COMBAT_03 · 변경 0/12

- `STORY_D14_COMBAT_03_001` (ko)
  - 원문: 그럼 너무 무겁잖아!
  - 아르곤: 그럼 너무 무겁잖아!
- `STORY_D14_COMBAT_03_002` (ko)
  - 원문: 그러니까 내려놓고 가!
  - 아르곤: 그러니까 내려놓고 가!
- `STORY_D14_COMBAT_03_003` (ko)
  - 원문: 방어 병력의 금고 집착도, 매우 높음.
  - 아르곤: 방어 병력의 금고 집착도, 매우 높음.

### STORY_D14_MANAGEMENT · 변경 0/36

- `STORY_D14_MANAGEMENT_001` (ko)
  - 원문: 소마왕성 승격 심사는 금화 720, 악명 720의 보유 자격을 확인합니다. 지출은 없습니다.
  - 아르곤: 소마왕성 승격 심사는 금화 720, 악명 720의 보유 자격을 확인합니다. 지출은 없습니다.
- `STORY_D14_MANAGEMENT_002` (ko)
  - 원문: 잠깐. 악명도 지불하는 거야? 악명은 어디에 보관하는데?
  - 아르곤: 잠깐. 악명도 지불하는 거야? 악명은 어디에 보관하는데?
- `STORY_D14_MANAGEMENT_011` (ko)
  - 원문: 오늘 돈을 잃지 않아야 내일 벽이 바뀝니다.
  - 아르곤: 오늘 돈을 잃지 않아야 내일 벽이 바뀝니다.

### STORY_D14_PRECOMBAT · 변경 0/45

- `STORY_D14_PRECOMBAT_001` (ko)
  - 원문: 가짜 간판으로 성장하는 마왕은 되지 않겠다.
  - 아르곤: 가짜 간판으로 성장하는 마왕은 되지 않겠다.
- `STORY_D14_PRECOMBAT_002` (ko)
  - 원문: 어제까지 왕좌를 화장실로 바꾸자고 하셨던 분의 선언이라 더 감동적입니다.
  - 아르곤: 어제까지 왕좌를 화장실로 바꾸자고 하셨던 분의 선언이라 더 감동적입니다.
- `STORY_D14_PRECOMBAT_011` (ko)
  - 원문: 내일 심사관이 왕좌까지 도달하면 후보에서 탈락합니다.
  - 아르곤: 내일 심사관이 왕좌까지 도달하면 후보에서 탈락합니다.

### STORY_D14_RESULT_WIN · 변경 2/48

- `STORY_D14_RESULT_WIN_004` (ko)
  - 원문: 내일 실제 보스가 옵니다. 기분을 너무 일찍 사용하지 마십시오.
  - 아르곤: 내일 진짜 보스가 옵니다. 그 기분은 아껴 두십시오.
- `STORY_D14_RESULT_WIN_004` (zh_CN)
  - 원문: 明天才有真正的首领。请不要提前用完这种心情。
  - 아르곤: 明天才有真正的首领。这心情请先省着点用。
- `STORY_D14_RESULT_WIN_001` (ko)
  - 원문: 전투는 끝났습니다. 이제 남은 금화와 악명부터 다시 세겠습니다.
  - 아르곤: 전투는 끝났습니다. 이제 남은 금화와 악명부터 다시 세겠습니다.

### data/campaign_days.json#/day_14/combat_start_lines · 변경 0/3

- `824574e29d49607f9caa273c::ko` (ko)
  - 원문: 바티: 심사 전날의 침입은 늘 장부를 노립니다. 오늘 목표는 승리와 비용 보전입니다.
  - 아르곤: 바티: 심사 전날의 침입은 늘 장부를 노립니다. 오늘 목표는 승리와 비용 보전입니다.
- `바티: 심사 전날의 침입은 늘 장부를 노립니다. 오늘 목표는 승리와 비용 보전입니다.` (en)
  - 원문: Bati: Invasions on the eve of inspection always target the ledger. Today, we need victory and our funds intact.
  - 아르곤: Bati: Invasions on the eve of inspection always target the ledger. Today, we need victory and our funds intact.
- `바티: 심사 전날의 침입은 늘 장부를 노립니다. 오늘 목표는 승리와 비용 보전입니다.` (zh_CN)
  - 원문: 巴蒂：审查前夜的入侵总是瞄准账本。今天的目标是获胜并保住资金。
  - 아르곤: 巴蒂：审查前夜的入侵总是瞄准账本。今天的目标是获胜并保住资金。

### data/campaign_days.json#/day_14/management_lines · 변경 6/9

- `2c6bb2868117a5d0488cefd3::ko` (ko)
  - 원문: 골딘: Stage 02 성 심사에는 금화 720, 악명 720을 보유해야 합니다. 지출은 없지만 보물 손실로 자격이 흔들릴 수 있습니다.
  - 아르곤: 골딘: Stage 02 성 심사엔 금화 720, 악명 720을 보유해야 합니다. 안 쓰지만 보물을 털리면 자격부터 흔들립니다.
- `98fff2d6f4d20fe53ef35479::ko` (ko)
  - 원문: 바티: 오늘은 성을 바꾸는 날이 아니라 심사 필요 보유 자원을 맞추는 날입니다. 실제 전환은 내일 셀렌의 점검을 통과한 직후입니다.
  - 아르곤: 바티: 오늘은 성을 고치는 날이 아니라 심사 자원을 모으는 날입니다. 진짜 전환은 내일 셀렌의 점검을 통과한 직후고요.
- `골딘: Stage 02 성 심사에는 금화 720, 악명 720을 보유해야 합니다. 지출은 없지만 보물 손실로 자격이 흔들릴 수 있습니다.` (en)
  - 원문: Goldin: The Stage 02 review requires holding 720 gold and 720 Infamy. Neither is spent, but treasure losses can affect eligibility.
  - 아르곤: Goldin: Stage 02 review needs 720 gold and 720 Infamy on hand. Nothing is spent, but lost treasure can still sink our eligibility.

### data/campaign_days.json#/day_14/result_lines · 변경 0/6

- `9ddeb97715cf59c574515ff2::ko` (ko)
  - 원문: Stage 02 준비: 심사 필요 보유 자원을 지켰다. DAY 15 셀렌 점검을 통과하면 성 외형이 실제로 전환된다. (stage_two_transition_armed)
  - 아르곤: Stage 02 준비: 심사 필요 보유 자원을 지켰다. DAY 15 셀렌 점검을 통과하면 성 외형이 실제로 전환된다. (stage_two_transition_armed)
- `183eed2e96c45075abd2a223::ko` (ko)
  - 원문: 운영 기준: DAY14는 두 번째 승급 없이 첫 승급 1명과 시설 배치로 비용을 지키는 날이다. (stage_two_review_day)
  - 아르곤: 운영 기준: DAY14는 두 번째 승급 없이 첫 승급 1명과 시설 배치로 비용을 지키는 날이다. (stage_two_review_day)
- `Stage 02 준비: 심사 필요 보유 자원을 지켰다. DAY 15 셀렌 점검을 통과하면 성 외형이 실제로 전환된다. (stage_two_transition_armed)` (en)
  - 원문: Stage 02 preparation: Protected the required resource holdings. Passing Selen's DAY 15 inspection will change the castle's appearance. (stage_two_transition_armed)
  - 아르곤: Stage 02 preparation: Protected the required resource holdings. Passing Selen's DAY 15 inspection will change the castle's appearance. (stage_two_transition_armed)

### STORY_D15_COMBAT_01 · 변경 6/12

- `STORY_D15_COMBAT_01_001` (ko)
  - 원문: 방패병 막았어요! 하지만 셀렌이 뒤에서 들어와요!
  - 아르곤: 방패병 막았어요! 근데 뒤로 셀렌이 들어와요!
- `STORY_D15_COMBAT_01_002` (ko)
  - 원문: 중간 도둑을 먼저 확인하십시오. 보스만 보면 금고가 빕니다.
  - 아르곤: 중간 도둑부터 잡으십시오. 보스만 보면 금고가 먼저 빕니다.
- `STORY_D15_COMBAT_01_001` (en)
  - 원문: I've stopped the shieldbearer! But Selen is coming in behind him!
  - 아르곤: I stopped the shieldbearer! Wait, Selen's coming in behind him!

### STORY_D15_COMBAT_02 · 변경 3/12

- `STORY_D15_COMBAT_02_002` (en)
  - 원문: We are currently passing that item! Gob, faster!
  - 아르곤: We're passing that item right now! Gob, faster!
- `STORY_D15_COMBAT_02_002` (zh_CN)
  - 원문: 这一项正在合格！戈布，再快点！
  - 아르곤: 这一项马上合格！戈布，再快点！
- `STORY_D15_COMBAT_02_003` (en)
  - 원문: I can see a gap in Selen's armor. Pudding, hold her for three more steps.
  - 아르곤: I see a gap in Selen's armor. Pudding, hold her for three more steps.

### STORY_D15_COMBAT_03 · 변경 1/12

- `STORY_D15_COMBAT_03_001` (zh_CN)
  - 원문: 史莱姆的黏着力高于报告记载。
  - 아르곤: 史莱姆比报告写的还要黏。
- `STORY_D15_COMBAT_03_001` (ko)
  - 원문: 슬라임 점착력이 보고서보다 높습니다.
  - 아르곤: 슬라임 점착력이 보고서보다 높습니다.
- `STORY_D15_COMBAT_03_002` (ko)
  - 원문: 레온 보고서는 늘 핵심이 빠져.
  - 아르곤: 레온 보고서는 늘 핵심이 빠져.

### STORY_D15_COMBAT_04 · 변경 0/9

- `STORY_D15_COMBAT_04_001` (ko)
  - 원문: 점검표는 살아 돌아가서 고치면 됩니다. 부상자를 길로 쓰진 않습니다.
  - 아르곤: 점검표는 살아 돌아가서 고치면 됩니다. 부상자를 길로 쓰진 않습니다.
- `STORY_D15_COMBAT_04_002` (ko)
  - 원문: 그렇다면 제가 직접 수정하겠습니다.
  - 아르곤: 그렇다면 제가 직접 수정하겠습니다.
- `STORY_D15_COMBAT_04_003` (ko)
  - 원문: 마음대로 적어. 대신 이 성에서 배운 건 빠짐없이 가져가!
  - 아르곤: 마음대로 적어. 대신 이 성에서 배운 건 빠짐없이 가져가!

### STORY_D15_MANAGEMENT · 변경 0/36

- `STORY_D15_MANAGEMENT_001` (ko)
  - 원문: 소마왕성 임시 심사관, 성기사 견습 셀렌입니다. 점검표에 따라 진행하겠습니다.
  - 아르곤: 소마왕성 임시 심사관, 성기사 견습 셀렌입니다. 점검표에 따라 진행하겠습니다.
- `STORY_D15_MANAGEMENT_002` (ko)
  - 원문: 보통 보스는 자기소개하면서 검부터 뽑지 않나?
  - 아르곤: 보통 보스는 자기소개하면서 검부터 뽑지 않나?
- `STORY_D15_MANAGEMENT_011` (ko)
  - 원문: 제가 자주 지나가서 조금 미끄러울 수도 있어요.
  - 아르곤: 제가 자주 지나가서 조금 미끄러울 수도 있어요.

### STORY_D15_PRECOMBAT · 변경 0/36

- `STORY_D15_PRECOMBAT_001` (ko)
  - 원문: 셀렌은 후반에 들어옵니다. 먼저 조사관, 방패병, 도둑을 정리하십시오.
  - 아르곤: 셀렌은 후반에 들어옵니다. 먼저 조사관, 방패병, 도둑을 정리하십시오.
- `STORY_D15_PRECOMBAT_002` (ko)
  - 원문: 레온 선배의 보고서에는 ‘작지만 절차가 의외로 많음’이라고 적혀 있었습니다.
  - 아르곤: 레온 선배의 보고서에는 ‘작지만 절차가 의외로 많음’이라고 적혀 있었습니다.
- `STORY_D15_PRECOMBAT_011` (ko)
  - 원문: 사전 확인 완료. 이제 왕좌 도달 가능성을 실전으로 점검하겠습니다.
  - 아르곤: 사전 확인 완료. 이제 왕좌 도달 가능성을 실전으로 점검하겠습니다.

### STORY_D15_RESULT_WIN · 변경 0/42

- `STORY_D15_RESULT_WIN_001` (ko)
  - 원문: 실전 점검 종료. 왕좌 도달 실패, 방어 연계 유지 확인.
  - 아르곤: 실전 점검 종료. 왕좌 도달 실패, 방어 연계 유지 확인.
- `STORY_D15_RESULT_WIN_002` (ko)
  - 원문: 보물 방까지 온전히 보존됐습니다. 후방 대응도 합격입니다.
  - 아르곤: 보물 방까지 온전히 보존됐습니다. 후방 대응도 합격입니다.
- `STORY_D15_RESULT_WIN_011` (ko)
  - 원문: 보완 권고입니다. 탈락 사유는 아닙니다.
  - 아르곤: 보완 권고입니다. 탈락 사유는 아닙니다.

### data/campaign_days.json#/day_15/combat_start_lines · 변경 0/6

- `b3890da07e833af62e4697a7::ko` (ko)
  - 원문: 셀렌: 레온 선배의 보고서에는 '마왕성은 작지만 의외로 절차가 많음'이라고 적혀 있었습니다.
  - 아르곤: 셀렌: 레온 선배의 보고서에는 '마왕성은 작지만 의외로 절차가 많음'이라고 적혀 있었습니다.
- `5fd68b613254f9380c81f0be::ko` (ko)
  - 원문: 바티: 보스는 후반에 들어옵니다. 중반 도둑을 놓치지 말고, 셀렌 전까지 전열을 정리하세요.
  - 아르곤: 바티: 보스는 후반에 들어옵니다. 중반 도둑을 놓치지 말고, 셀렌 전까지 전열을 정리하세요.
- `바티: 보스는 후반에 들어옵니다. 중반 도둑을 놓치지 말고, 셀렌 전까지 전열을 정리하세요.` (en)
  - 원문: Bati: The boss arrives late. Don't miss the mid-battle thief, and steady the front line before Selen arrives.
  - 아르곤: Bati: The boss arrives late. Don't miss the mid-battle thief, and steady the front line before Selen arrives.

### data/campaign_days.json#/day_15/management_lines · 변경 0/9

- `2c3bfe861ea04c5701791807::ko` (ko)
  - 원문: 셀렌: Stage 02 임시 심사관 성기사 견습 셀렌입니다. 점검표 17번, 왕좌 앞 미끄럼 방지 항목부터 확인하겠습니다.
  - 아르곤: 셀렌: Stage 02 임시 심사관 성기사 견습 셀렌입니다. 점검표 17번, 왕좌 앞 미끄럼 방지 항목부터 확인하겠습니다.
- `d15dca1e0e0c9c75f201b3f2::ko` (ko)
  - 원문: 바티: DAY 14 비용을 마련하지 못했다면 오늘 심사는 시작할 수 없습니다. 준비된 비용은 계속 보존됩니다.
  - 아르곤: 바티: DAY 14 비용을 마련하지 못했다면 오늘 심사는 시작할 수 없습니다. 준비된 비용은 계속 보존됩니다.
- `cb299df28cae665ee0f7ea8c::ko` (ko)
  - 원문: 바티: 두 번째 승급은 아직 열지 않습니다. 오늘은 첫 승급 1명과 시설 배치로 보스 심사를 통과하는 날입니다.
  - 아르곤: 바티: 두 번째 승급은 아직 열지 않습니다. 오늘은 첫 승급 1명과 시설 배치로 보스 심사를 통과하는 날입니다.

### data/campaign_days.json#/day_15/result_lines · 변경 0/6

- `7bc40d02998281b0bd610859::ko` (ko)
  - 원문: 2장 보스 격퇴: 성기사 견습 셀렌의 Stage 02 점검을 통과했다. (selen_boss_clear)
  - 아르곤: 2장 보스 격퇴: 성기사 견습 셀렌의 Stage 02 점검을 통과했다. (selen_boss_clear)
- `395069065a776045d2d2bba7::ko` (ko)
  - 원문: 성 진화 승인: 신생 마굴이 소마왕성으로 확장되며 모든 기본 방의 외형이 교체된다. (stage_two_visual_enabled)
  - 아르곤: 성 진화 승인: 신생 마굴이 소마왕성으로 확장되며 모든 기본 방의 외형이 교체된다. (stage_two_visual_enabled)
- `2장 보스 격퇴: 성기사 견습 셀렌의 Stage 02 점검을 통과했다. (selen_boss_clear)` (en)
  - 원문: Chapter 2 boss defeated: Passed Apprentice Paladin Selen's Stage 02 inspection. (selen_boss_clear)
  - 아르곤: Chapter 2 boss defeated: Passed Apprentice Paladin Selen's Stage 02 inspection. (selen_boss_clear)

### STORY_D16_COMBAT_01 · 변경 5/12

- `STORY_D16_COMBAT_01_001` (ko)
  - 원문: 성이 커지니까 통로가 넓어졌는데, 적도 더 당당하게 들어오네요!
  - 아르곤: 성이 커져서 통로가 넓어지니까 적들도 당당히 들어오네요!
- `STORY_D16_COMBAT_01_001` (en)
  - 원문: The bigger castle has wider corridors, but the enemies seem more confident too!
  - 아르곤: The bigger castle has wider halls, so the enemies are marching right on in!
- `STORY_D16_COMBAT_01_001` (zh_CN)
  - 원문: 城变大了，走廊也宽了，可敌人进来的时候也更理直气壮了！
  - 아르곤: 城变大了，走廊也宽了，敌人闯进来都更理直气壮了！

### STORY_D16_COMBAT_02 · 변경 6/12

- `STORY_D16_COMBAT_02_002` (ko)
  - 원문: 오늘은 네 뒤에 뭐가 오는지 이미 다 알아!
  - 아르곤: 네 뒤에 누가 오는지도 다 알고 기다렸지!
- `STORY_D16_COMBAT_02_003` (ko)
  - 원문: 예상보다도 늦어. 우리가 먼저 길을 읽으니까 전투가 이렇게 달라지는구나.
  - 아르곤: 적어 둔 시간보다도 늦네. 길을 먼저 읽으니까 싸움이 훨씬 편하잖아.
- `STORY_D16_COMBAT_02_003` (en)
  - 원문: They're even later than expected. Reading the route first really changes a battle.
  - 아르곤: Even later than I wrote down. Reading the route first really changes a fight.

### STORY_D16_COMBAT_03 · 변경 0/12

- `STORY_D16_COMBAT_03_001` (ko)
  - 원문: 조사관이 없는 동안 기록할 흔적도 태워둘게.
  - 아르곤: 조사관이 없는 동안 기록할 흔적도 태워둘게.
- `STORY_D16_COMBAT_03_002` (ko)
  - 원문: 로로의 지도대로군요. 빈길로 빠진 조사관은 잊고, 눈앞의 경계대만 밀어내십시오.
  - 아르곤: 로로의 지도대로군요. 빈길로 빠진 조사관은 잊고, 눈앞의 경계대만 밀어내십시오.
- `STORY_D16_COMBAT_03_003` (ko)
  - 원문: 수레를 그렇게 요란하게 몰고 가면 누가 못 따라가!
  - 아르곤: 수레를 그렇게 요란하게 몰고 가면 누가 못 따라가!

### STORY_D16_COMBAT_04 · 변경 0/6

- `STORY_D16_COMBAT_04_001` (ko)
  - 원문: 내가 여기 직원이야?
  - 아르곤: 내가 여기 직원이야?
- `STORY_D16_COMBAT_04_002` (ko)
  - 원문: 지금부터 퇴사 처리해 줄게!
  - 아르곤: 지금부터 퇴사 처리해 줄게!
- `STORY_D16_COMBAT_04_001` (en)
  - 원문: Do I work here now?
  - 아르곤: Do I work here now?

### STORY_D16_MANAGEMENT · 변경 0/36

- `STORY_D16_MANAGEMENT_001` (ko)
  - 원문: 셀렌 점검표 사이에서 보급로 지도를 찾았어. 왕국 수레가 두 갈래로 움직여.
  - 아르곤: 셀렌 점검표 사이에서 보급로 지도를 찾았어. 왕국 수레가 두 갈래로 움직여.
- `STORY_D16_MANAGEMENT_002` (ko)
  - 원문: 일부러 흘린 함정 아닐까?
  - 아르곤: 일부러 흘린 함정 아닐까?
- `STORY_D16_MANAGEMENT_011` (ko)
  - 원문: 네가 지도를 찾았으니 네 생각부터 듣고 싶어.
  - 아르곤: 네가 지도를 찾았으니 네 생각부터 듣고 싶어.

### STORY_D16_PRECOMBAT · 변경 30/36

- `STORY_D16_PRECOMBAT_001` (ko)
  - 원문: 원정대는 돌아왔습니다. 이제 저들이 바꿔 놓은 길을 우리 방어선으로 이어야 합니다.
  - 아르곤: 원정대가 돌아왔습니다. 이제 저들이 바꾼 길을 우리 방어선에 이어야 합니다.
- `STORY_D16_PRECOMBAT_002` (ko)
  - 원문: 선택한 건 나지만, 성공시킨 건 원정대야. 돌아온 모두가 헛수고하지 않게 막자.
  - 아르곤: 결정은 내 몫, 성공은 원정대 몫이지. 다들 헛걸음 안 되게 확실히 막자!
- `STORY_D16_PRECOMBAT_011` (ko)
  - 원문: 잘됐네. 뛰고 싶어서 발이 간지러웠거든.
  - 아르곤: 잘됐다! 안 그래도 발이 근질거렸는데.

### STORY_D16_RESULT_WIN · 변경 6/36

- `STORY_D16_RESULT_WIN_001` (ko)
  - 원문: 우리가 먼저 길을 건드리니, 놈들도 우리가 고른 모양으로 왔군요.
  - 아르곤: 우리가 먼저 길을 손보니, 놈들도 딱 우리가 짠 대로 들어왔군요.
- `STORY_D16_RESULT_WIN_002` (ko)
  - 원문: 이제 기다렸다가 막기만 하는 성은 아니네.
  - 아르곤: 이제 앉아서 막기만 하는 성은 아니네.
- `STORY_D16_RESULT_WIN_001` (en)
  - 원문: By acting on the routes first, we made them approach on our terms.
  - 아르곤: By taking the routes first, we made them come in on our terms.

### data/campaign_days.json#/day_16/combat_start_lines · 변경 0/3

- `197d372fcded82694e6ee5cf::ko` (ko)
  - 원문: 바티: 선택한 보급로 계획이 적용됐습니다. 원정 보고와 적 도착 순서를 확인하십시오.
  - 아르곤: 바티: 선택한 보급로 계획이 적용됐습니다. 원정 보고와 적 도착 순서를 확인하십시오.
- `바티: 선택한 보급로 계획이 적용됐습니다. 원정 보고와 적 도착 순서를 확인하십시오.` (en)
  - 원문: Bati: Your supply route plan is in effect. Check the expedition report and enemy arrival order.
  - 아르곤: Bati: Your supply route plan is in effect. Check the expedition report and enemy arrival order.
- `바티: 선택한 보급로 계획이 적용됐습니다. 원정 보고와 적 도착 순서를 확인하십시오.` (zh_CN)
  - 원문: 巴蒂：选定的补给线计划已生效。请确认远征报告与敌人到达顺序。
  - 아르곤: 巴蒂：选定的补给线计划已生效。请确认远征报告与敌人到达顺序。

### data/campaign_days.json#/day_16/management_lines · 변경 9/9

- `c5e46fcfe61b28a386281332::ko` (ko)
  - 원문: 로로: 셀렌이 떨어뜨린 지도에 왕국 보급로가 두 갈래로 표시돼 있습니다. 한쪽만 건드려도 오늘 밤 바로 반응이 올 겁니다.
  - 아르곤: 로로: 셀렌이 흘린 지도에 왕국 보급로가 두 갈래로 나와 있습니다. 한쪽만 찔러도 오늘 밤 바로 답장이 올 겁니다.
- `90e1fe36d933c8d7d3ed02e5::ko` (ko)
  - 원문: 바티: 안전하게 정찰할지, 보상을 노리고 창고를 칠지 하나만 고르십시오. 둘 다 챙기려다간 원정대가 돌아오지 못합니다.
  - 아르곤: 바티: 안전하게 정찰할지, 보상을 노리고 창고를 칠지 하나만 고르십시오. 둘 다 욕심내면 원정대만 못 돌아옵니다.
- `ece39def64d02b4bdb79c764::ko` (ko)
  - 원문: 골딘: 정찰은 장부를 지키고, 급습은 장부를 채웁니다. 어느 쪽이든 결과는 오늘 방어에 남습니다.
  - 아르곤: 골딘: 정찰은 장부를 지키고, 급습은 장부를 채우죠. 대신 계산서는 오늘 방어전으로 날아옵니다.

### data/campaign_days.json#/day_16/result_lines · 변경 0/6

- `b8f62c1667c2a5288ecbf458::ko` (ko)
  - 원문: 3장 시작: 보급로 원정 선택이 실제 방어 구성에 반영됐다. (chapter_three_supply_route)
  - 아르곤: 3장 시작: 보급로 원정 선택이 실제 방어 구성에 반영됐다. (chapter_three_supply_route)
- `7bff48c27acbd24a0ced8b64::ko` (ko)
  - 원문: 소마왕성 가동: Stage 02 방 외형과 보급로 작전이 함께 적용됐다. (stage_two_visual_active)
  - 아르곤: 소마왕성 가동: Stage 02 방 외형과 보급로 작전이 함께 적용됐다. (stage_two_visual_active)
- `3장 시작: 보급로 원정 선택이 실제 방어 구성에 반영됐다. (chapter_three_supply_route)` (en)
  - 원문: Chapter 3 begins: The supply route expedition choice changed the actual defense lineup. (chapter_three_supply_route)
  - 아르곤: Chapter 3 begins: The supply route expedition choice changed the actual defense lineup. (chapter_three_supply_route)

### STORY_D17_COMBAT_01 · 변경 0/12

- `STORY_D17_COMBAT_01_001` (ko)
  - 원문: 첫 번째, 간다. 이건 예고편이야!
  - 아르곤: 첫 번째, 간다. 이건 예고편이야!
- `STORY_D17_COMBAT_01_002` (ko)
  - 원문: 예고편부터 상영 중지다!
  - 아르곤: 예고편부터 상영 중지다!
- `STORY_D17_COMBAT_01_003` (ko)
  - 원문: 잠깐, 왜 고블린이 입구가 아니라 여기서 기다려?
  - 아르곤: 잠깐, 왜 고블린이 입구가 아니라 여기서 기다려?

### STORY_D17_COMBAT_02 · 변경 0/12

- `STORY_D17_COMBAT_02_001` (ko)
  - 원문: 첫 침입 막았다. 아직 자리를 풀지 마!
  - 아르곤: 첫 침입 막았다. 아직 자리를 풀지 마!
- `STORY_D17_COMBAT_02_002` (ko)
  - 원문: 방어 병력 재배치 확인. 두 번째 침투 가능 경로를 기록합니다.
  - 아르곤: 방어 병력 재배치 확인. 두 번째 침투 가능 경로를 기록합니다.
- `STORY_D17_COMBAT_02_003` (ko)
  - 원문: 남의 시험 중에 답안 훔쳐보지 마.
  - 아르곤: 남의 시험 중에 답안 훔쳐보지 마.

### STORY_D17_COMBAT_03 · 변경 0/12

- `STORY_D17_COMBAT_03_001` (ko)
  - 원문: 두 번째 발소리, 들리나?
  - 아르곤: 두 번째 발소리, 들리나?
- `STORY_D17_COMBAT_03_002` (ko)
  - 원문: 들려. 첫 번째보다 발이 무겁네!
  - 아르곤: 들려. 첫 번째보다 발이 무겁네!
- `STORY_D17_COMBAT_03_003` (ko)
  - 원문: 발소리만 듣고 어떻게 알아?
  - 아르곤: 발소리만 듣고 어떻게 알아?

### STORY_D17_MANAGEMENT · 변경 0/36

- `STORY_D17_MANAGEMENT_001` (ko)
  - 원문: 좋은 아침, 마왕성 보안 담당 여러분.
  - 아르곤: 좋은 아침, 마왕성 보안 담당 여러분.
- `STORY_D17_MANAGEMENT_002` (ko)
  - 원문: 보안 담당은 저희고, 당신은 보안 사고입니다.
  - 아르곤: 보안 담당은 저희고, 당신은 보안 사고입니다.
- `STORY_D17_MANAGEMENT_011` (ko)
  - 원문: 한 번 막았다고 축하하지 마십시오. 오늘 금고는 두 번 살아남아야 합니다.
  - 아르곤: 한 번 막았다고 축하하지 마십시오. 오늘 금고는 두 번 살아남아야 합니다.

### STORY_D17_PRECOMBAT · 변경 0/36

- `STORY_D17_PRECOMBAT_001` (ko)
  - 원문: 도둑이 남의 금고에 등급을 매기는 게 정상인가?
  - 아르곤: 도둑이 남의 금고에 등급을 매기는 게 정상인가?
- `STORY_D17_PRECOMBAT_002` (ko)
  - 원문: 맛집 평가는 요리사가 아니라 손님이 하잖아.
  - 아르곤: 맛집 평가는 요리사가 아니라 손님이 하잖아.
- `STORY_D17_PRECOMBAT_011` (ko)
  - 원문: 첫 번째를 잡은 곱이 입구에서 싸움 구경을 시작하면 두 번째는 놓칩니다.
  - 아르곤: 첫 번째를 잡은 곱이 입구에서 싸움 구경을 시작하면 두 번째는 놓칩니다.

### STORY_D17_RESULT_WIN · 변경 0/42

- `STORY_D17_RESULT_WIN_001` (ko)
  - 원문: 두 차례가 다 끝날 때까지 긴장을 놓지 않은 건 제법이야.
  - 아르곤: 두 차례가 다 끝날 때까지 긴장을 놓지 않은 건 제법이야.
- `STORY_D17_RESULT_WIN_002` (ko)
  - 원문: 그래서 등급은 무엇입니까?
  - 아르곤: 그래서 등급은 무엇입니까?
- `STORY_D17_RESULT_WIN_011` (ko)
  - 원문: 보호자까진 모르겠고… 너희가 다치면 제일 먼저 화나는 사람은 맞아.
  - 아르곤: 보호자까진 모르겠고… 너희가 다치면 제일 먼저 화나는 사람은 맞아.

### data/campaign_days.json#/day_17/combat_start_lines · 변경 3/6

- `4b0c211909b51a3ca4c53097::ko` (ko)
  - 원문: 바티: 도둑 둘은 함께 오지 않습니다. 첫 침투를 막은 뒤 추격 병력을 다시 확인하십시오.
  - 아르곤: 바티: 도둑 둘은 따로 옵니다. 첫 예고편부터 막고 추격 병력을 다시 보십시오.
- `바티: 도둑 둘은 함께 오지 않습니다. 첫 침투를 막은 뒤 추격 병력을 다시 확인하십시오.` (en)
  - 원문: Bati: The two thieves won't arrive together. Recheck your pursuit troops after stopping the first infiltration.
  - 아르곤: Bati: The two thieves won't arrive together. Stop the first preview, then recheck your pursuit troops.
- `바티: 도둑 둘은 함께 오지 않습니다. 첫 침투를 막은 뒤 추격 병력을 다시 확인하십시오.` (zh_CN)
  - 원문: 巴蒂：两名盗贼不会一起到来。挡住第一次渗透后，请重新确认追击兵力。
  - 아르곤: 巴蒂：两名盗贼不会一起来。先挡住第一场预告，再确认追击兵力。

### data/campaign_days.json#/day_17/completed_raid_management_lines · 변경 0/6

- `933620f78db6d9912b1f40dc::ko` (ko)
  - 원문: 니아: 능선에서 발자국을 숨겼더라. 조용한 길이 어디로 이어지는지 확인하러 왔어.
  - 아르곤: 니아: 능선에서 발자국을 숨겼더라. 조용한 길이 어디로 이어지는지 확인하러 왔어.
- `e8c01407af4a59a3708c23f6::ko` (ko)
  - 원문: 니아: 보급창고를 그렇게 시끄럽게 털었으니, 가져간 물건이 어디에 쌓였는지 확인하러 왔어.
  - 아르곤: 니아: 보급창고를 그렇게 시끄럽게 털었으니, 가져간 물건이 어디에 쌓였는지 확인하러 왔어.
- `니아: 능선에서 발자국을 숨겼더라. 조용한 길이 어디로 이어지는지 확인하러 왔어.` (en)
  - 원문: Nia: You hid your tracks on the ridge. I came to see where that quiet path leads.
  - 아르곤: Nia: You hid your tracks on the ridge. I came to see where that quiet path leads.

### data/campaign_days.json#/day_17/completed_raid_summary_lines · 변경 0/6

- `79dc85aef3814605e000110a::ko` (ko)
  - 원문: 니아가 숨겨 둔 능선 정찰 흔적을 따라왔다.
  - 아르곤: 니아가 숨겨 둔 능선 정찰 흔적을 따라왔다.
- `2fb9745a54ca0a05b1a4d73b::ko` (ko)
  - 원문: 니아가 털린 보급창고의 운반 흔적을 따라왔다.
  - 아르곤: 니아가 털린 보급창고의 운반 흔적을 따라왔다.
- `니아가 숨겨 둔 능선 정찰 흔적을 따라왔다.` (en)
  - 원문: Nia followed the hidden traces of the ridge scouting mission.
  - 아르곤: Nia followed the hidden traces of the ridge scouting mission.

### data/campaign_days.json#/day_17/management_lines · 변경 0/9

- `4a33db70ce06776d53d528bb::ko` (ko)
  - 원문: 니아: 오늘은 한 번으로 끝내지 않을게. 두 번째 발소리까지 들을 수 있는지 보자.
  - 아르곤: 니아: 오늘은 한 번으로 끝내지 않을게. 두 번째 발소리까지 들을 수 있는지 보자.
- `16b23bf42e4503e6b54b591f::ko` (ko)
  - 원문: 골딘: 한 번 막았다고 장부를 덮지 마십시오. 오늘은 도둑이 서로 다른 시간에 들어옵니다.
  - 아르곤: 골딘: 한 번 막았다고 장부를 덮지 마십시오. 오늘은 도둑이 서로 다른 시간에 들어옵니다.
- `97eb5a78294f7138700a49c0::ko` (ko)
  - 원문: 고브: 입구 싸움은 푸딩에게 맡겨. 보라색 후드가 보이면 내가 끝까지 쫓는다.
  - 아르곤: 고브: 입구 싸움은 푸딩에게 맡겨. 보라색 후드가 보이면 내가 끝까지 쫓는다.

### data/campaign_days.json#/day_17/result_lines · 변경 0/3

- `defbad5c18d0386f3ba1093a::ko` (ko)
  - 원문: 니아의 재평가 완료: 실제 침투와 약탈 기록으로 등급을 판정했다. (day17_security_review_complete)
  - 아르곤: 니아의 재평가 완료: 실제 침투와 약탈 기록으로 등급을 판정했다. (day17_security_review_complete)
- `니아의 재평가 완료: 실제 침투와 약탈 기록으로 등급을 판정했다. (day17_security_review_complete)` (en)
  - 원문: Nia's reassessment complete: Grade determined by actual infiltration and looting records. (day17_security_review_complete)
  - 아르곤: Nia's reassessment complete: Grade determined by actual infiltration and looting records. (day17_security_review_complete)
- `니아의 재평가 완료: 실제 침투와 약탈 기록으로 등급을 판정했다. (day17_security_review_complete)` (zh_CN)
  - 원문: 妮娅复评完成：根据实际渗透与掠夺记录判定评级。(day17_security_review_complete)
  - 아르곤: 妮娅复评完成：根据实际渗透与掠夺记录判定评级。(day17_security_review_complete)

### STORY_D18_COMBAT_01 · 변경 0/12

- `STORY_D18_COMBAT_01_001` (ko)
  - 원문: 어느 쪽을 골라도 앞은 막을게요!
  - 아르곤: 어느 쪽을 골라도 앞은 막을게요!
- `STORY_D18_COMBAT_01_002` (ko)
  - 원문: 숫자보다 역할을 봐! 오늘 우리가 남긴 위협이 뭔지 기억해!
  - 아르곤: 숫자보다 역할을 봐! 오늘 우리가 남긴 위협이 뭔지 기억해!
- `STORY_D18_COMBAT_01_003` (ko)
  - 원문: 그리고 보물 방도 기억해 주십시오!
  - 아르곤: 그리고 보물 방도 기억해 주십시오!

### STORY_D18_COMBAT_02 · 변경 0/12

- `STORY_D18_COMBAT_02_001` (ko)
  - 원문: 가짜 장부가 먹혔어! 조사관은 빈 창고로 빠졌어!
  - 아르곤: 가짜 장부가 먹혔어! 조사관은 빈 창고로 빠졌어!
- `STORY_D18_COMBAT_02_002` (ko)
  - 원문: 왕국 도장은 속여도 우리 코는 못 속이지.
  - 아르곤: 왕국 도장은 속여도 우리 코는 못 속이지.
- `STORY_D18_COMBAT_02_003` (ko)
  - 원문: 알아. 그래서 코보다 먼저 네 발목을 보고 있었어!
  - 아르곤: 알아. 그래서 코보다 먼저 네 발목을 보고 있었어!

### STORY_D18_COMBAT_03 · 변경 3/12

- `STORY_D18_COMBAT_03_003` (ko)
  - 원문: 밀어주지 마. 저 상태가 제일 방어하기 편해.
  - 아르곤: 밀어 주지 마! 걸려 있어야 굽기 제일 편해.
- `STORY_D18_COMBAT_03_003` (en)
  - 원문: Don't help push it through. It's easiest to defend against right there.
  - 아르곤: Don't help push it through. A stuck shield practically roasts itself.
- `STORY_D18_COMBAT_03_003` (zh_CN)
  - 원문: 别帮他推。卡在那里最好守。
  - 아르곤: 别帮他推，卡着正好烤他。

### STORY_D18_MANAGEMENT · 변경 0/36

- `STORY_D18_MANAGEMENT_001` (ko)
  - 원문: 왕국 봉쇄대가 세관 장부 길과 밀수 갱도를 동시에 조이고 있습니다.
  - 아르곤: 왕국 봉쇄대가 세관 장부 길과 밀수 갱도를 동시에 조이고 있습니다.
- `STORY_D18_MANAGEMENT_002` (ko)
  - 원문: 둘 다 막으면 안 돼?
  - 아르곤: 둘 다 막으면 안 돼?
- `STORY_D18_MANAGEMENT_011` (ko)
  - 원문: 네가 쓰던 갱도를 우리가 막아도 괜찮겠어?
  - 아르곤: 네가 쓰던 갱도를 우리가 막아도 괜찮겠어?

### STORY_D18_PRECOMBAT · 변경 0/36

- `STORY_D18_PRECOMBAT_001` (ko)
  - 원문: 좋아. 완벽하게 안전한 답은 없다. 우리가 감당할 수 있는 위협을 남긴다.
  - 아르곤: 좋아. 완벽하게 안전한 답은 없다. 우리가 감당할 수 있는 위협을 남긴다.
- `STORY_D18_PRECOMBAT_002` (ko)
  - 원문: 우리가 어느 길을 끊느냐에 따라, 오늘 정문으로 몰려올 얼굴도 달라집니다.
  - 아르곤: 우리가 어느 길을 끊느냐에 따라, 오늘 정문으로 몰려올 얼굴도 달라집니다.
- `STORY_D18_PRECOMBAT_011` (ko)
  - 원문: 로로가 썼지.
  - 아르곤: 로로가 썼지.

### STORY_D18_RESULT_WIN · 변경 20/36

- `STORY_D18_RESULT_WIN_001` (ko)
  - 원문: 선택한 적 역할에 맞춰 수비 조합을 바꾸며 봉쇄선을 돌파했습니다.
  - 아르곤: 남겨 둔 적 역할에 맞춰 수비를 바꿔 봉쇄선을 뚫었습니다.
- `STORY_D18_RESULT_WIN_002` (ko)
  - 원문: 적을 줄이는 것보다 어떤 적을 남길지 고르는 게 더 어렵네.
  - 아르곤: 적을 줄이는 것보다 누굴 남길지 고르는 게 더 어렵네.
- `STORY_D18_RESULT_WIN_011` (ko)
  - 원문: 봉쇄대가 후퇴하면서 명령서 하나를 잃어버렸어. 문제는 원본을 우리가 주웠다는 거야.
  - 아르곤: 봉쇄대가 물러나면서 명령서 하나를 흘렸어. 문제는 우리가 주운 게 원본이야.

### data/campaign_days.json#/day_18/combat_start_lines · 변경 0/3

- `e4db8aad5fff152982109a2a::ko` (ko)
  - 원문: 바티: 선택한 봉쇄 대응이 적용됐습니다. 적 숫자가 아니라 남긴 적의 역할을 확인하십시오.
  - 아르곤: 바티: 선택한 봉쇄 대응이 적용됐습니다. 적 숫자가 아니라 남긴 적의 역할을 확인하십시오.
- `바티: 선택한 봉쇄 대응이 적용됐습니다. 적 숫자가 아니라 남긴 적의 역할을 확인하십시오.` (en)
  - 원문: Bati: Your blockade response is in effect. Check the roles of the enemies left, not just their numbers.
  - 아르곤: Bati: Your blockade response is in effect. Check the roles of the enemies left, not just their numbers.
- `바티: 선택한 봉쇄 대응이 적용됐습니다. 적 숫자가 아니라 남긴 적의 역할을 확인하십시오.` (zh_CN)
  - 원문: 巴蒂：选定的封锁应对已生效。请关注留下敌人的职责，而不只是数量。
  - 아르곤: 巴蒂：选定的封锁应对已生效。请关注留下敌人的职责，而不只是数量。

### data/campaign_days.json#/day_18/management_lines · 변경 0/9

- `c95b869ffaa96b610c5023dc::ko` (ko)
  - 원문: 바티: 왕국 봉쇄대가 장부 길과 밀수 갱도를 동시에 막고 있습니다. 한쪽을 속이면 다른 쪽 병력은 그대로 옵니다.
  - 아르곤: 바티: 왕국 봉쇄대가 장부 길과 밀수 갱도를 동시에 막고 있습니다. 한쪽을 속이면 다른 쪽 병력은 그대로 옵니다.
- `de6a359786425ec84d10ddfa::ko` (ko)
  - 원문: 로로: 가짜 장부를 흘리면 조사관은 빠지지만 도둑 둘이 옵니다. 갱도를 막으면 도둑 하나가 빠지고 방패병이 하나 늘어납니다.
  - 아르곤: 로로: 가짜 장부를 흘리면 조사관은 빠지지만 도둑 둘이 옵니다. 갱도를 막으면 도둑 하나가 빠지고 방패병이 하나 늘어납니다.
- `08660c997059d89be7735127::ko` (ko)
  - 원문: 바티: 어제 등급과 현재 몬스터 조합을 보고, 우리가 상대하기 편한 위협을 남기십시오.
  - 아르곤: 바티: 어제 등급과 현재 몬스터 조합을 보고, 우리가 상대하기 편한 위협을 남기십시오.

### data/campaign_days.json#/day_18/result_lines · 변경 0/3

- `92c1f8f33fe2a7e63d629ce9::ko` (ko)
  - 원문: 봉쇄선 돌파: 선택한 적 역할에 맞춰 수비 조합을 바꾸며 왕국 보급 추적을 끊었다. (day18_blockade_broken)
  - 아르곤: 봉쇄선 돌파: 선택한 적 역할에 맞춰 수비 조합을 바꾸며 왕국 보급 추적을 끊었다. (day18_blockade_broken)
- `봉쇄선 돌파: 선택한 적 역할에 맞춰 수비 조합을 바꾸며 왕국 보급 추적을 끊었다. (day18_blockade_broken)` (en)
  - 원문: Blockade broken: Adapted the defense lineup to the chosen enemy roles and disrupted the kingdom's supply tracking. (day18_blockade_broken)
  - 아르곤: Blockade broken: Adapted the defense lineup to the chosen enemy roles and disrupted the kingdom's supply tracking. (day18_blockade_broken)
- `봉쇄선 돌파: 선택한 적 역할에 맞춰 수비 조합을 바꾸며 왕국 보급 추적을 끊었다. (day18_blockade_broken)` (zh_CN)
  - 원문: 突破封锁线：按所选敌人的职责调整防守组合，切断了王国的补给追踪。(day18_blockade_broken)
  - 아르곤: 突破封锁线：按所选敌人的职责调整防守组合，切断了王国的补给追踪。(day18_blockade_broken)

### data/campaign_days.json#/day_18/security_grade_management_lines · 변경 0/12

- `c65b12c983332d7b7c27b1aa::ko` (ko)
  - 원문: 니아: A면 추격은 됐지만 문 앞까지 내줬어. 오늘 도둑을 남길지는 신중히 골라.
  - 아르곤: 니아: A면 추격은 됐지만 문 앞까지 내줬어. 오늘 도둑을 남길지는 신중히 골라.
- `a7e57a67522dd832a6025e87::ko` (ko)
  - 원문: 니아: 보물까지 손이 닿았던 C야. 밀수 갱도를 닫으면 도둑 하나는 돌려보낼 수 있어.
  - 아르곤: 니아: 보물까지 손이 닿았던 C야. 밀수 갱도를 닫으면 도둑 하나는 돌려보낼 수 있어.
- `11ee27b2a04f37decaedf665::ko` (ko)
  - 원문: 니아: D를 받고도 도둑 둘을 남기면 장부가 아니라 보물창고가 비게 될걸.
  - 아르곤: 니아: D를 받고도 도둑 둘을 남기면 장부가 아니라 보물창고가 비게 될걸.

### data/campaign_days.json#/day_18/security_grade_summary_lines · 변경 0/12

- `020d17911486746a7b9c0fc7::ko` (ko)
  - 원문: 지난 보안 평가 A: 도둑 대응은 가능하지만 보물 방 길목을 다시 확인해야 한다.
  - 아르곤: 지난 보안 평가 A: 도둑 대응은 가능하지만 보물 방 길목을 다시 확인해야 한다.
- `9b3cb3fca3d6b367192fbdbb::ko` (ko)
  - 원문: 지난 보안 평가 C: 도둑 수를 줄이는 작전이 유리하다.
  - 아르곤: 지난 보안 평가 C: 도둑 수를 줄이는 작전이 유리하다.
- `1878cc7f8bf703026dd94fa9::ko` (ko)
  - 원문: 지난 보안 평가 D: 밀수 갱도를 막아 도둑부터 줄이는 편이 안전하다.
  - 아르곤: 지난 보안 평가 D: 밀수 갱도를 막아 도둑부터 줄이는 편이 안전하다.

### STORY_D19_COMBAT_01 · 변경 3/12

- `STORY_D19_COMBAT_01_001` (ko)
  - 원문: 초반 선발대 진입! 어제 남긴 흔적대로 구성이 달라졌어!
  - 아르곤: 선발대 진입! 어제 흘린 미끼를 물고 구성을 바꿔 왔어!
- `STORY_D19_COMBAT_01_001` (en)
  - 원문: Opening vanguard entering! Their formation reflects the traces we left yesterday!
  - 아르곤: Vanguard's in! They took the bait we left yesterday and changed their lineup!
- `STORY_D19_COMBAT_01_001` (zh_CN)
  - 원문: 开场先锋进来了！他们的组合根据我们昨天留下的痕迹变了！
  - 아르곤: 先锋进来了！他们咬了我们昨天留下的饵，换阵容了！

### STORY_D19_COMBAT_02 · 변경 1/12

- `STORY_D19_COMBAT_02_002` (en)
  - 원문: Understood. Purple hood spotted!
  - 아르곤: Got it. Purple hood spotted!
- `STORY_D19_COMBAT_02_001` (ko)
  - 원문: 안 돼. 다음 발소리는 전열이 아니야. 숨 한번 고르면 회수 도둑이 들어와.
  - 아르곤: 안 돼. 다음 발소리는 전열이 아니야. 숨 한번 고르면 회수 도둑이 들어와.
- `STORY_D19_COMBAT_02_002` (ko)
  - 원문: 알았어. 보라색 후드 확인!
  - 아르곤: 알았어. 보라색 후드 확인!

### STORY_D19_COMBAT_03 · 변경 0/12

- `STORY_D19_COMBAT_03_001` (ko)
  - 원문: 모욕은 나중에 받아. 회수대장도 따라온다.
  - 아르곤: 모욕은 나중에 받아. 회수대장도 따라온다.
- `STORY_D19_COMBAT_03_002` (ko)
  - 원문: 회수대장 접근. 추격을 끝낸 병력부터 입구 전열로 복귀시키십시오.
  - 아르곤: 회수대장 접근. 추격을 끝낸 병력부터 입구 전열로 복귀시키십시오.
- `STORY_D19_COMBAT_03_003` (ko)
  - 원문: 곱은 돌아오고, 푸딩은 한 걸음만 더 버텨! 핀은 대장에게 화력을 모아!
  - 아르곤: 곱은 돌아오고, 푸딩은 한 걸음만 더 버텨! 핀은 대장에게 화력을 모아!

### STORY_D19_MANAGEMENT · 변경 2/36

- `STORY_D19_MANAGEMENT_012` (ko)
  - 원문: 맞습니다. 초반 전열에 힘을 다 쓰지 않는 것이 중요합니다.
  - 아르곤: 맞습니다. 초반 전열에 힘을 다 빼지 마십시오.
- `STORY_D19_MANAGEMENT_012` (zh_CN)
  - 원문: 没错。重要的是，不要在开场的阵线上耗尽力量。
  - 아르곤: 没错。别在开场的阵线上把力气全耗光。
- `STORY_D19_MANAGEMENT_001` (ko)
  - 원문: 어제 주운 봉쇄 명령서 원본, 지금 보물 보관실에 있어.
  - 아르곤: 어제 주운 봉쇄 명령서 원본, 지금 보물 보관실에 있어.

### STORY_D19_PRECOMBAT · 변경 0/36

- `STORY_D19_PRECOMBAT_001` (ko)
  - 원문: 처음 오는 병력은 어제 선택에 맞춰 막는다. 곱은 후반 추격할 힘을 남겨.
  - 아르곤: 처음 오는 병력은 어제 선택에 맞춰 막는다. 곱은 후반 추격할 힘을 남겨.
- `STORY_D19_PRECOMBAT_002` (ko)
  - 원문: 종이 훔치는 도둑도 도둑은 도둑이지.
  - 아르곤: 종이 훔치는 도둑도 도둑은 도둑이지.
- `STORY_D19_PRECOMBAT_011` (ko)
  - 원문: 오늘은 저희가 종이도 골딘도 같이 지킬게요.
  - 아르곤: 오늘은 저희가 종이도 골딘도 같이 지킬게요.

### STORY_D19_RESULT_WIN · 변경 4/36

- `STORY_D19_RESULT_WIN_001` (en)
  - 원문: Blockade order secured. The kingdom's tracking route has also been cut off.
  - 아르곤: Blockade order secured. The kingdom's tracking route is cut off too.
- `STORY_D19_RESULT_WIN_010` (en)
  - 원문: You came back at exactly the right time today, though.
  - 아르곤: You came back at the exact right time today, though.
- `STORY_D19_RESULT_WIN_012` (en)
  - 원문: Field report forms are being damaged repeatedly. I will conduct the next inspection myself.
  - 아르곤: Field report forms keep getting damaged. I will conduct the next inspection myself.

### data/campaign_days.json#/day_19/combat_start_lines · 변경 0/3

- `ddccca457d84d5d16a9cdc66::ko` (ko)
  - 원문: 바티: 선발대, 회수 도둑, 회수대장 순서입니다. 첫 교전 뒤 고블린의 위치를 다시 확인하십시오.
  - 아르곤: 바티: 선발대, 회수 도둑, 회수대장 순서입니다. 첫 교전 뒤 고블린의 위치를 다시 확인하십시오.
- `바티: 선발대, 회수 도둑, 회수대장 순서입니다. 첫 교전 뒤 고블린의 위치를 다시 확인하십시오.` (en)
  - 원문: Bati: Vanguard, retrieval thief, retrieval captain—in that order. Check the goblins' positions again after the first engagement.
  - 아르곤: Bati: Vanguard, retrieval thief, retrieval captain—in that order. Check the goblins' positions again after the first engagement.
- `바티: 선발대, 회수 도둑, 회수대장 순서입니다. 첫 교전 뒤 고블린의 위치를 다시 확인하십시오.` (zh_CN)
  - 원문: 巴蒂：顺序是先遣队、回收盗贼、回收队长。首次交战后，请重新确认哥布林的位置。
  - 아르곤: 巴蒂：顺序是先遣队、回收盗贼、回收队长。首次交战后，请重新确认哥布林的位置。

### data/campaign_days.json#/day_19/combat_timed_lines/0 · 변경 0/3

- `d555bca33d5e5ed54532b107::ko` (ko)
  - 원문: 니아: 다음 발소리는 전열이 아니야. 명령서를 노리는 회수 도둑이 6초 뒤 들어와.
  - 아르곤: 니아: 다음 발소리는 전열이 아니야. 명령서를 노리는 회수 도둑이 6초 뒤 들어와.
- `니아: 다음 발소리는 전열이 아니야. 명령서를 노리는 회수 도둑이 6초 뒤 들어와.` (en)
  - 원문: Nia: Those next footsteps aren't frontline troops. A retrieval thief after the orders arrives in 6 seconds.
  - 아르곤: Nia: Those next footsteps aren't frontline troops. A retrieval thief after the orders arrives in 6 seconds.
- `니아: 다음 발소리는 전열이 아니야. 명령서를 노리는 회수 도둑이 6초 뒤 들어와.` (zh_CN)
  - 원문: 妮娅：下一阵脚步声不是前线部队。瞄准命令书的回收盗贼，6秒后就会进来。
  - 아르곤: 妮娅：下一阵脚步声不是前线部队。瞄准命令书的回收盗贼，6秒后就会进来。

### data/campaign_days.json#/day_19/combat_timed_lines/1 · 변경 0/3

- `6dbcd627cf9a7f35481c20c0::ko` (ko)
  - 원문: 바티: 회수대장 접근. 도둑 추격을 끝낸 병력부터 입구 전열로 복귀시키십시오.
  - 아르곤: 바티: 회수대장 접근. 도둑 추격을 끝낸 병력부터 입구 전열로 복귀시키십시오.
- `바티: 회수대장 접근. 도둑 추격을 끝낸 병력부터 입구 전열로 복귀시키십시오.` (en)
  - 원문: Bati: Retrieval captain approaching. Return troops to the entrance front line as soon as they finish chasing the thief.
  - 아르곤: Bati: Retrieval captain approaching. Return troops to the entrance front line as soon as they finish chasing the thief.
- `바티: 회수대장 접근. 도둑 추격을 끝낸 병력부터 입구 전열로 복귀시키십시오.` (zh_CN)
  - 원문: 巴蒂：回收队长正在接近。请让完成盗贼追击的兵力先返回入口前线。
  - 아르곤: 巴蒂：回收队长正在接近。请让完成盗贼追击的兵力先返回入口前线。

### data/campaign_days.json#/day_19/completed_raid_combat_start_lines · 변경 0/6

- `38d13eb3b5e25982f532f90f::ko` (ko)
  - 원문: 아이리스: 가짜 좌표는 끝입니다. 조사관 둘이 길을 확인하며 들어갑니다.
  - 아르곤: 아이리스: 가짜 좌표는 끝입니다. 조사관 둘이 길을 확인하며 들어갑니다.
- `0e91af1ca90fe1d8fa64f21e::ko` (ko)
  - 원문: 바티: 예상대로 정문 방패병이 둘입니다. 한곳에 묶인 사이 후발대를 놓치지 마십시오.
  - 아르곤: 바티: 예상대로 정문 방패병이 둘입니다. 한곳에 묶인 사이 후발대를 놓치지 마십시오.
- `바티: 예상대로 정문 방패병이 둘입니다. 한곳에 묶인 사이 후발대를 놓치지 마십시오.` (en)
  - 원문: Bati: As expected, two shieldbearers at the front gate. Don't miss the reinforcements while you're tied down there.
  - 아르곤: Bati: As expected, two shieldbearers at the front gate. Don't miss the reinforcements while you're tied down there.

### data/campaign_days.json#/day_19/completed_raid_enemy_notice_lines · 변경 0/6

- `863d96b3e1ca60916fd93e7d::ko` (ko)
  - 원문: 출현: 조사관 2 + 회수 도둑 + 회수대장
  - 아르곤: 출현: 조사관 2 + 회수 도둑 + 회수대장
- `bfb289f8ff38ddf7c4f31e92::ko` (ko)
  - 원문: 출현: 방패병 2 + 회수 도둑 + 회수대장
  - 아르곤: 출현: 방패병 2 + 회수 도둑 + 회수대장
- `출현: 방패병 2 + 회수 도둑 + 회수대장` (en)
  - 원문: Enemies: 2 Shieldbearers + Retrieval Thief + Retrieval Captain
  - 아르곤: Enemies: 2 Shieldbearers + Retrieval Thief + Retrieval Captain

### data/campaign_days.json#/day_19/completed_raid_management_lines · 변경 0/6

- `70cff31f42a3a974ec5abf9f::ko` (ko)
  - 원문: 아이리스: 세관 기록이 전부 가짜였군요. 이번에는 조사관 둘이 직접 명령서를 회수하겠습니다.
  - 아르곤: 아이리스: 세관 기록이 전부 가짜였군요. 이번에는 조사관 둘이 직접 명령서를 회수하겠습니다.
- `70ad642a5ed4485d1d06ab6c::ko` (ko)
  - 원문: 바티: 무너뜨린 갱도 대신 왕국 방패병이 정문을 굳혔습니다. 회수대가 그 벽 뒤에서 접근합니다.
  - 아르곤: 바티: 무너뜨린 갱도 대신 왕국 방패병이 정문을 굳혔습니다. 회수대가 그 벽 뒤에서 접근합니다.
- `바티: 무너뜨린 갱도 대신 왕국 방패병이 정문을 굳혔습니다. 회수대가 그 벽 뒤에서 접근합니다.` (en)
  - 원문: Bati: With the tunnel collapsed, Kingdom Shieldbearers have fortified the front gate approach. The retrieval squad advances behind that wall.
  - 아르곤: Bati: With the tunnel collapsed, Kingdom Shieldbearers have fortified the front gate approach. The retrieval squad advances behind that wall.

### data/campaign_days.json#/day_19/completed_raid_result_lines · 변경 0/6

- `343e471be6f9ecd9822761aa::ko` (ko)
  - 원문: 가짜 장부 후속전: 역추적 조사관과 명령서 회수대를 모두 격퇴했다. (day19_manifest_aftermath)
  - 아르곤: 가짜 장부 후속전: 역추적 조사관과 명령서 회수대를 모두 격퇴했다. (day19_manifest_aftermath)
- `d293cfacea9a73dfa9cb42f4::ko` (ko)
  - 원문: 갱도 봉쇄 후속전: 정문 방패대와 명령서 회수대를 모두 격퇴했다. (day19_tunnel_aftermath)
  - 아르곤: 갱도 봉쇄 후속전: 정문 방패대와 명령서 회수대를 모두 격퇴했다. (day19_tunnel_aftermath)
- `가짜 장부 후속전: 역추적 조사관과 명령서 회수대를 모두 격퇴했다. (day19_manifest_aftermath)` (en)
  - 원문: False ledger aftermath: Repelled both the backtracking investigators and the orders retrieval squad. (day19_manifest_aftermath)
  - 아르곤: False ledger aftermath: Repelled both the backtracking investigators and the orders retrieval squad. (day19_manifest_aftermath)

### data/campaign_days.json#/day_19/completed_raid_summary_lines · 변경 0/6

- `bffdad5304756fa8a297c9fb::ko` (ko)
  - 원문: 가짜 장부에 속았던 조사관 둘이 선발대로 온다.
  - 아르곤: 가짜 장부에 속았던 조사관 둘이 선발대로 온다.
- `408a3077882b6bb3dc62c56a::ko` (ko)
  - 원문: 막힌 갱도를 포기한 방패병 둘이 정문으로 온다.
  - 아르곤: 막힌 갱도를 포기한 방패병 둘이 정문으로 온다.
- `가짜 장부에 속았던 조사관 둘이 선발대로 온다.` (en)
  - 원문: The two investigators fooled by the false ledger arrive as the vanguard.
  - 아르곤: The two investigators fooled by the false ledger arrive as the vanguard.

### data/campaign_days.json#/day_19/management_lines · 변경 0/9

- `e15d96b757f2c4c54d5c29a0::ko` (ko)
  - 원문: 니아: 왕국 봉쇄 명령서 원본이 보물 보관실에 있어. 오늘 보라색 후드는 금화보다 그 종이를 먼저 노릴 거야.
  - 아르곤: 니아: 왕국 봉쇄 명령서 원본이 보물 보관실에 있어. 오늘 보라색 후드는 금화보다 그 종이를 먼저 노릴 거야.
- `c8878465acad6bf6ad24cbde::ko` (ko)
  - 원문: 바티: 전날 선택 때문에 초반 선발대만 달라집니다. 후반 회수 도둑과 대장의 도착 순서는 같습니다.
  - 아르곤: 바티: 전날 선택 때문에 초반 선발대만 달라집니다. 후반 회수 도둑과 대장의 도착 순서는 같습니다.
- `24996610ba575c7706c99887::ko` (ko)
  - 원문: 바티: 전열을 모두 입구에 묶지 마십시오. 36초부터 보물 방 추격 병력이 필요합니다.
  - 아르곤: 바티: 전열을 모두 입구에 묶지 마십시오. 36초부터 보물 방 추격 병력이 필요합니다.

### data/campaign_days.json#/day_19/result_lines · 변경 0/3

- `2ab50252c4c0fc71feb04d5a::ko` (ko)
  - 원문: 봉쇄 명령서 수호: 전날 작전의 후속대를 막고 왕국의 추적 경로를 끊었다. (day19_recovery_team_defeated)
  - 아르곤: 봉쇄 명령서 수호: 전날 작전의 후속대를 막고 왕국의 추적 경로를 끊었다. (day19_recovery_team_defeated)
- `봉쇄 명령서 수호: 전날 작전의 후속대를 막고 왕국의 추적 경로를 끊었다. (day19_recovery_team_defeated)` (en)
  - 원문: Blockade orders protected: Repelled the follow-up force from yesterday's operation and cut off the kingdom's pursuit route. (day19_recovery_team_defeated)
  - 아르곤: Blockade orders protected: Repelled the follow-up force from yesterday's operation and cut off the kingdom's pursuit route. (day19_recovery_team_defeated)
- `봉쇄 명령서 수호: 전날 작전의 후속대를 막고 왕국의 추적 경로를 끊었다. (day19_recovery_team_defeated)` (zh_CN)
  - 원문: 守护封锁命令：拦住前一天作战引来的后续部队，切断了王国的追踪路线。(day19_recovery_team_defeated)
  - 아르곤: 守护封锁命令：拦住前一天作战引来的后续部队，切断了王国的追踪路线。(day19_recovery_team_defeated)

### STORY_D20_COMBAT_01 · 변경 0/12

- `STORY_D20_COMBAT_01_001` (ko)
  - 원문: 첫 공병이 전선에서 빠졌습니다. 어느 방으로 향하는지 보십시오.
  - 아르곤: 첫 공병이 전선에서 빠졌습니다. 어느 방으로 향하는지 보십시오.
- `STORY_D20_COMBAT_01_002` (ko)
  - 원문: 작동 시설 확인. 무력화 작업 시작!
  - 아르곤: 작동 시설 확인. 무력화 작업 시작!
- `STORY_D20_COMBAT_01_003` (ko)
  - 원문: 남의 시설 만지기 전에 사용 신청서부터 써!
  - 아르곤: 남의 시설 만지기 전에 사용 신청서부터 써!

### STORY_D20_COMBAT_02 · 변경 4/12

- `STORY_D20_COMBAT_02_004` (ko)
  - 원문: 지금 전열을 살리는 시설부터 지켜! 놓친 쪽은 작동이 돌아올 때까지 버틴다!
  - 아르곤: 전열 살리는 시설부터 지켜! 놓친 쪽은 다시 돌아갈 때까지 몸으로 버텨라!
- `STORY_D20_COMBAT_02_003` (zh_CN)
  - 원문: 两个往不同地方去了。魔王大人，先打哪边？
  - 아르곤: 两个分头走了。魔王大人，先烤哪边？
- `STORY_D20_COMBAT_02_004` (en)
  - 원문: Protect the facility keeping our front alive! Hold out until the one we missed comes back online!
  - 아르곤: Save the room keeping our front alive! If we miss the other, hold out till it's back online!

### STORY_D20_COMBAT_03 · 변경 0/12

- `STORY_D20_COMBAT_03_001` (ko)
  - 원문: 곧 지휘선에 합류합니다. 부상 보고서와 방어 물자는 제 양식대로 다시 배부합니다.
  - 아르곤: 곧 지휘선에 합류합니다. 부상 보고서와 방어 물자는 제 양식대로 다시 배부합니다.
- `STORY_D20_COMBAT_03_002` (ko)
  - 원문: 회복에도 양식이 필요해?
  - 아르곤: 회복에도 양식이 필요해?
- `STORY_D20_COMBAT_03_003` (ko)
  - 원문: 미작성자는 지급 대상에서 제외됩니다.
  - 아르곤: 미작성자는 지급 대상에서 제외됩니다.

### STORY_D20_MANAGEMENT · 변경 27/36

- `STORY_D20_MANAGEMENT_001` (ko)
  - 원문: 왕좌 공격 기록보다 병영과 감시초소 작동 시간을 먼저 조사했습니다.
  - 아르곤: 왕좌 공격 기록보다 병영과 감시초소 가동 시간부터 조사했습니다.
- `STORY_D20_MANAGEMENT_002` (ko)
  - 원문: 남의 집 시설 사용 시간까지 적어갔어?
  - 아르곤: 남의 성 시설 쓰는 시간까지 적어갔어?
- `STORY_D20_MANAGEMENT_012` (ko)
  - 원문: 글자로 공격하는 보스면 나는 어떡하지?
  - 아르곤: 글자로 때리는 보스면 난 뭘로 막지?

### STORY_D20_PRECOMBAT · 변경 0/36

- `STORY_D20_PRECOMBAT_001` (ko)
  - 원문: 첫 공병이 시설로 빠지고, 전열이 흔들릴 때쯤 두 번째가 다른 방을 노릴 겁니다. 움직이는 방향을 놓치지 마십시오.
  - 아르곤: 첫 공병이 시설로 빠지고, 전열이 흔들릴 때쯤 두 번째가 다른 방을 노릴 겁니다. 움직이는 방향을 놓치지 마십시오.
- `STORY_D20_PRECOMBAT_002` (ko)
  - 원문: 한 명을 놓치면 시설이 계속 멈춰요?
  - 아르곤: 한 명을 놓치면 시설이 계속 멈춰요?
- `STORY_D20_PRECOMBAT_011` (ko)
  - 원문: 개별 적이 아니라 전투 순서를 보고 계시는군요.
  - 아르곤: 개별 적이 아니라 전투 순서를 보고 계시는군요.

### STORY_D20_RESULT_WIN · 변경 0/42

- `STORY_D20_RESULT_WIN_001` (ko)
  - 원문: 공병 연락 두절, 방호 물자 소진, 지휘선 붕괴… 수치가 맞지 않는군요.
  - 아르곤: 공병 연락 두절, 방호 물자 소진, 지휘선 붕괴… 수치가 맞지 않는군요.
- `STORY_D20_RESULT_WIN_002` (ko)
  - 원문: 싸움이 늘 장부대로 끝나진 않거든.
  - 아르곤: 싸움이 늘 장부대로 끝나진 않거든.
- `STORY_D20_RESULT_WIN_011` (ko)
  - 원문: 마왕님, 성이 움직여요. 벽도, 시설도 전부 달라지고 있어요!
  - 아르곤: 마왕님, 성이 움직여요. 벽도, 시설도 전부 달라지고 있어요!

### data/campaign_days.json#/day_20/combat_start_lines · 변경 0/3

- `82ce4882fd1dbd0ab1580aa2::ko` (ko)
  - 원문: 바티: 공병이 시설을 목표로 정했습니다. 목표 표시를 보고 추격할 부하를 돌리십시오.
  - 아르곤: 바티: 공병이 시설을 목표로 정했습니다. 목표 표시를 보고 추격할 부하를 돌리십시오.
- `바티: 공병이 시설을 목표로 정했습니다. 목표 표시를 보고 추격할 부하를 돌리십시오.` (en)
  - 원문: Bati: An engineer has selected a facility. Check the target marker and redirect a minion to pursue.
  - 아르곤: Bati: An engineer has selected a facility. Check the target marker and redirect a minion to pursue.
- `바티: 공병이 시설을 목표로 정했습니다. 목표 표시를 보고 추격할 부하를 돌리십시오.` (zh_CN)
  - 원문: 巴蒂：工兵已选定目标设施。请查看目标标记，调派部下追击。
  - 아르곤: 巴蒂：工兵已选定目标设施。请查看目标标记，调派部下追击。

### data/campaign_days.json#/day_20/combat_timed_lines/0 · 변경 0/3

- `dc9aae5f7c6d7b939a0b7248::ko` (ko)
  - 원문: 바티: 첫 공병이 5초 뒤 진입합니다. 지도에 표시된 목표 시설을 확인하십시오.
  - 아르곤: 바티: 첫 공병이 5초 뒤 진입합니다. 지도에 표시된 목표 시설을 확인하십시오.
- `바티: 첫 공병이 5초 뒤 진입합니다. 지도에 표시된 목표 시설을 확인하십시오.` (en)
  - 원문: Bati: The first engineer enters in 5 seconds. Check the target facility marked on the map.
  - 아르곤: Bati: The first engineer enters in 5 seconds. Check the target facility marked on the map.
- `바티: 첫 공병이 5초 뒤 진입합니다. 지도에 표시된 목표 시설을 확인하십시오.` (zh_CN)
  - 원문: 巴蒂：首名工兵将在5秒后进入。请确认地图上标出的目标设施。
  - 아르곤: 巴蒂：首名工兵将在5秒后进入。请确认地图上标出的目标设施。

### data/campaign_days.json#/day_20/combat_timed_lines/1 · 변경 0/3

- `e4a9d675949a6e63f39e59d7::ko` (ko)
  - 원문: 아이리스: 두 번째 공병이 5초 뒤 진입합니다. 이미 멈춘 시설은 건너뛰고 다른 시설을 찾을 겁니다.
  - 아르곤: 아이리스: 두 번째 공병이 5초 뒤 진입합니다. 이미 멈춘 시설은 건너뛰고 다른 시설을 찾을 겁니다.
- `아이리스: 두 번째 공병이 5초 뒤 진입합니다. 이미 멈춘 시설은 건너뛰고 다른 시설을 찾을 겁니다.` (en)
  - 원문: Iris: The second engineer enters in 5 seconds. They'll skip disabled facilities and find another.
  - 아르곤: Iris: The second engineer enters in 5 seconds. They'll skip disabled facilities and find another.
- `아이리스: 두 번째 공병이 5초 뒤 진입합니다. 이미 멈춘 시설은 건너뛰고 다른 시설을 찾을 겁니다.` (zh_CN)
  - 원문: 艾莉丝：第二名工兵5秒后进入。他会跳过已停运的设施，寻找另一座。
  - 아르곤: 艾莉丝：第二名工兵5秒后进入。他会跳过已停运的设施，寻找另一座。

### data/campaign_days.json#/day_20/combat_timed_lines/2 · 변경 0/3

- `c7b782bafb08546332ac7b7f::ko` (ko)
  - 원문: 로만: 5초 뒤 지휘선에 합류합니다. 부상 보고서와 방어 물자는 제 양식대로 다시 배부합니다.
  - 아르곤: 로만: 5초 뒤 지휘선에 합류합니다. 부상 보고서와 방어 물자는 제 양식대로 다시 배부합니다.
- `로만: 5초 뒤 지휘선에 합류합니다. 부상 보고서와 방어 물자는 제 양식대로 다시 배부합니다.` (en)
  - 원문: Roman: Joining the command line in 5 seconds. Injury reports and defense supplies will be reissued using my forms.
  - 아르곤: Roman: Joining the command line in 5 seconds. Injury reports and defense supplies will be reissued using my forms.
- `로만: 5초 뒤 지휘선에 합류합니다. 부상 보고서와 방어 물자는 제 양식대로 다시 배부합니다.` (zh_CN)
  - 원문: 罗曼：5秒后加入指挥线。伤情报告和防御物资将按我的表格重新发放。
  - 아르곤: 罗曼：5秒后加入指挥线。伤情报告和防御物资将按我的表格重新发放。

### data/campaign_days.json#/day_20/management_lines · 변경 0/12

- `422ea1152fc7e39c6b3fbd00::ko` (ko)
  - 원문: 아이리스: 왕좌 공격 기록보다 병영과 감시초소의 작동 시간을 먼저 조사했습니다. 오늘은 왕국 공병이 그 장치를 멈출 겁니다.
  - 아르곤: 아이리스: 왕좌 공격 기록보다 병영과 감시초소의 작동 시간을 먼저 조사했습니다. 오늘은 왕국 공병이 그 장치를 멈출 겁니다.
- `81f3fd6915998d9a878054fb::ko` (ko)
  - 원문: 바티: 공병은 가장 가까운 작동 중 시설을 목표로 삼습니다. 목표 시설은 전투 지도와 시설 효과 패널에 즉시 표시됩니다.
  - 아르곤: 바티: 공병은 가장 가까운 작동 중 시설을 목표로 삼습니다. 목표 시설은 전투 지도와 시설 효과 패널에 즉시 표시됩니다.
- `6472a01c368597edd972fa10::ko` (ko)
  - 원문: 바티: 첫 공병은 15초, 두 번째는 36초입니다. 한 명을 놓치더라도 무력화는 10초 뒤 자동으로 풀립니다.
  - 아르곤: 바티: 첫 공병은 15초, 두 번째는 36초입니다. 한 명을 놓치더라도 무력화는 10초 뒤 자동으로 풀립니다.

### data/campaign_days.json#/day_20/result_lines · 변경 0/12

- `60c7fb8fb63261bda7a23077::ko` (ko)
  - 원문: 왕국 공병 격퇴: 시설 교란 부대를 막고 방어 기능을 복구했다. (day20_engineers_repulsed)
  - 아르곤: 왕국 공병 격퇴: 시설 교란 부대를 막고 방어 기능을 복구했다. (day20_engineers_repulsed)
- `c38bbe342672b36924455437::ko` (ko)
  - 원문: 보급 지휘 격파: 로만의 회복·방호 명령을 끊고 장기전 계획을 무너뜨렸다. (day20_roman_supply_broken)
  - 아르곤: 보급 지휘 격파: 로만의 회복·방호 명령을 끊고 장기전 계획을 무너뜨렸다. (day20_roman_supply_broken)
- `9dc1d13a010f72c2e0b86294::ko` (ko)
  - 원문: 3장 클리어: 왕국은 마왕성을 전투 요새로 재분류했다. (chapter_three_clear)
  - 아르곤: 3장 클리어: 왕국은 마왕성을 전투 요새로 재분류했다. (chapter_three_clear)

### STORY_D21_COMBAT_01 · 변경 8/11

- `STORY_D21_COMBAT_01_001` (ko)
  - 원문: 셀렌의 지휘 표식이 켜졌습니다. 왕국군 전체 속도가 상승합니다.
  - 아르곤: 셀렌의 지휘 표식이 켜져, 왕국군 전체가 빨라집니다.
- `STORY_D21_COMBAT_01_003` (ko)
  - 원문: 곱, 셀렌을 물어. 푸딩은 방패병을 붙잡고, 핀은 방패 뒤를 쏴.
  - 아르곤: 곱, 셀렌을 물어! 푸딩은 방패병을 잡고, 핀은 방패 뒤를 쏴!
- `STORY_D21_COMBAT_01_004` (ko)
  - 원문: 드디어 전부 신나도 되는 시간이네!
  - 아르곤: 진짜 깨물어도 되는 거야?!

### STORY_D21_COMBAT_02 · 변경 0/12

- `STORY_D21_COMBAT_02_001` (ko)
  - 원문: 방패가 무거운 건 알겠는데, 왜 나한테 기대는 거야!
  - 아르곤: 방패가 무거운 건 알겠는데, 왜 나한테 기대는 거야!
- `STORY_D21_COMBAT_02_002` (ko)
  - 원문: 밀리지 않으려면 앞으로 기대야 하니까!
  - 아르곤: 밀리지 않으려면 앞으로 기대야 하니까!
- `STORY_D21_COMBAT_02_003` (ko)
  - 원문: 그건 네 사정이잖아!
  - 아르곤: 그건 네 사정이잖아!

### STORY_D21_COMBAT_03 · 변경 0/12

- `STORY_D21_COMBAT_03_001` (ko)
  - 원문: 추격과 전열을 즉석에서 분리했군요. 로만의 보고보다 반응이 빠릅니다.
  - 아르곤: 추격과 전열을 즉석에서 분리했군요. 로만의 보고보다 반응이 빠릅니다.
- `STORY_D21_COMBAT_03_002` (ko)
  - 원문: 보고서는 어제의 성을 적는 거야. 우리는 오늘도 바뀐다.
  - 아르곤: 보고서는 어제의 성을 적는 거야. 우리는 오늘도 바뀐다.
- `STORY_D21_COMBAT_03_003` (ko)
  - 원문: 방패병, 곧 합류한다. 곱의 진입로를 막아라.
  - 아르곤: 방패병, 곧 합류한다. 곱의 진입로를 막아라.

### STORY_D21_COMBAT_04 · 변경 0/12

- `STORY_D21_COMBAT_04_001` (ko)
  - 원문: 쓰러뜨리면 특별 수당을 검토하겠습니다.
  - 아르곤: 쓰러뜨리면 특별 수당을 검토하겠습니다.
- `STORY_D21_COMBAT_04_002` (ko)
  - 원문: 진짜?
  - 아르곤: 진짜?
- `STORY_D21_COMBAT_04_003` (ko)
  - 원문: 검토만 합니다.
  - 아르곤: 검토만 합니다.

### STORY_D21_COMBAT_05 · 변경 4/12

- `STORY_D21_COMBAT_05_001` (ko)
  - 원문: 셀렌의 지휘가 남아 있다면 기록 회수도 빨라집니다.
  - 아르곤: 셀렌의 지휘가 남아 있으면 기록 회수도 빨라집니다.
- `STORY_D21_COMBAT_05_001` (en)
  - 원문: If Selen's command remains active, record retrieval will be faster too.
  - 아르곤: As long as Selen stays in command, they'll snatch the records faster.
- `STORY_D21_COMBAT_05_001` (zh_CN)
  - 원문: 若瑟伦的指挥还在，记录回收也会加快。
  - 아르곤: 只要瑟伦还在指挥，记录回收也会更快。

### STORY_D21_COMBAT_06 · 변경 0/3

- `STORY_D21_COMBAT_06_001` (ko)
  - 원문: 지휘 종료 배달 왔습니다!
  - 아르곤: 지휘 종료 배달 왔습니다!
- `STORY_D21_COMBAT_06_001` (en)
  - 원문: Special delivery: command terminated!
  - 아르곤: Special delivery: command terminated!
- `STORY_D21_COMBAT_06_001` (zh_CN)
  - 원문: 指挥终止，送货上门！
  - 아르곤: 指挥终止，送货上门！

### STORY_D21_MANAGEMENT · 변경 0/42

- `STORY_D21_MANAGEMENT_001` (ko)
  - 원문: 어젯밤 로만의 공병대는 물러났습니다. 다만 오늘 침입 명단 맨 위에 익숙한 이름이 있군요.
  - 아르곤: 어젯밤 로만의 공병대는 물러났습니다. 다만 오늘 침입 명단 맨 위에 익숙한 이름이 있군요.
- `STORY_D21_MANAGEMENT_002` (ko)
  - 원문: 설마 로만이 장부 들고 직접 오는 건 아니지?
  - 아르곤: 설마 로만이 장부 들고 직접 오는 건 아니지?
- `STORY_D21_MANAGEMENT_011` (ko)
  - 원문: 전열을 지킬지, 셀렌부터 끊을지 정해야겠군.
  - 아르곤: 전열을 지킬지, 셀렌부터 끊을지 정해야겠군.

### STORY_D21_PRECOMBAT · 변경 0/39

- `STORY_D21_PRECOMBAT_001` (ko)
  - 원문: 선발 탐험가가 먼저 들어옵니다. 셀렌은 그 뒤를 따라 진입합니다.
  - 아르곤: 선발 탐험가가 먼저 들어옵니다. 셀렌은 그 뒤를 따라 진입합니다.
- `STORY_D21_PRECOMBAT_002` (ko)
  - 원문: 처음부터 전부 쏟지 마. 셀렌이 보일 때 추격할 힘을 남겨.
  - 아르곤: 처음부터 전부 쏟지 마. 셀렌이 보일 때 추격할 힘을 남겨.
- `STORY_D21_PRECOMBAT_011` (ko)
  - 원문: 그건 딱 한 번이었거든!
  - 아르곤: 그건 딱 한 번이었거든!

### STORY_D21_RESULT_WIN · 변경 0/48

- `STORY_D21_RESULT_WIN_001` (ko)
  - 원문: 셀렌의 지휘 표식이 꺼졌습니다. 왕국군 강화가 해제됐습니다.
  - 아르곤: 셀렌의 지휘 표식이 꺼졌습니다. 왕국군 강화가 해제됐습니다.
- `STORY_D21_RESULT_WIN_002` (ko)
  - 원문: 전군 후퇴. 오늘 기록은 충분합니다.
  - 아르곤: 전군 후퇴. 오늘 기록은 충분합니다.
- `STORY_D21_RESULT_WIN_011` (ko)
  - 원문: 북쪽 감시탑에 두 번째 봉화가 올랐습니다. 왕국 정찰대가 다음 단계로 넘어갑니다.
  - 아르곤: 북쪽 감시탑에 두 번째 봉화가 올랐습니다. 왕국 정찰대가 다음 단계로 넘어갑니다.

### data/campaign_days.json#/day_21/combat_start_lines · 변경 0/3

- `5d10de852b849939ce80b592::ko` (ko)
  - 원문: 바티: 셀렌의 지휘 표식을 확인했습니다. 셀렌을 쓰러뜨리면 모든 진군 강화가 해제됩니다.
  - 아르곤: 바티: 셀렌의 지휘 표식을 확인했습니다. 셀렌을 쓰러뜨리면 모든 진군 강화가 해제됩니다.
- `바티: 셀렌의 지휘 표식을 확인했습니다. 셀렌을 쓰러뜨리면 모든 진군 강화가 해제됩니다.` (en)
  - 원문: Bati: Selen's command marker confirmed. Defeat her to remove all advance buffs.
  - 아르곤: Bati: Selen's command marker confirmed. Defeat her to remove all advance buffs.
- `바티: 셀렌의 지휘 표식을 확인했습니다. 셀렌을 쓰러뜨리면 모든 진군 강화가 해제됩니다.` (zh_CN)
  - 원문: 巴蒂：已确认瑟伦的指挥标记。击倒瑟伦即可解除所有进军强化。
  - 아르곤: 巴蒂：已确认瑟伦的指挥标记。击倒瑟伦即可解除所有进军强化。

### data/campaign_days.json#/day_21/combat_timed_lines/0 · 변경 0/3

- `41e9638200ab6c82b20088e6::ko` (ko)
  - 원문: 바티: 5초 뒤 셀렌이 진입합니다. 지휘관을 끊을 추격 준비를 하십시오.
  - 아르곤: 바티: 5초 뒤 셀렌이 진입합니다. 지휘관을 끊을 추격 준비를 하십시오.
- `바티: 5초 뒤 셀렌이 진입합니다. 지휘관을 끊을 추격 준비를 하십시오.` (en)
  - 원문: Bati: Selen enters in 5s. Prepare a pursuit force to cut off the commander.
  - 아르곤: Bati: Selen enters in 5s. Prepare a pursuit force to cut off the commander.
- `바티: 5초 뒤 셀렌이 진입합니다. 지휘관을 끊을 추격 준비를 하십시오.` (zh_CN)
  - 원문: 巴蒂：瑟伦5秒后进入。请准备追击，截住指挥官。
  - 아르곤: 巴蒂：瑟伦5秒后进入。请准备追击，截住指挥官。

### data/campaign_days.json#/day_21/combat_timed_lines/1 · 변경 0/3

- `f1c77d697630dfc7bba7b1af::ko` (ko)
  - 원문: 셀렌: 방패병은 5초 뒤 합류한다. 전열을 고정하고 진군한다.
  - 아르곤: 셀렌: 방패병은 5초 뒤 합류한다. 전열을 고정하고 진군한다.
- `셀렌: 방패병은 5초 뒤 합류한다. 전열을 고정하고 진군한다.` (en)
  - 원문: Selen: The Shieldbearer joins in 5s. Hold formation and advance.
  - 아르곤: Selen: The Shieldbearer joins in 5s. Hold formation and advance.
- `셀렌: 방패병은 5초 뒤 합류한다. 전열을 고정하고 진군한다.` (zh_CN)
  - 원문: 瑟伦：盾兵5秒后加入。稳住阵形，继续进军。
  - 아르곤: 瑟伦：盾兵5秒后加入。稳住阵形，继续进军。

### data/campaign_days.json#/day_21/combat_timed_lines/2 · 변경 0/3

- `601b06f2850ea91346ec7303::ko` (ko)
  - 원문: 아이리스: 조사관이 5초 뒤 진입합니다. 지휘가 남아 있다면 속도가 더 빠릅니다.
  - 아르곤: 아이리스: 조사관이 5초 뒤 진입합니다. 지휘가 남아 있다면 속도가 더 빠릅니다.
- `아이리스: 조사관이 5초 뒤 진입합니다. 지휘가 남아 있다면 속도가 더 빠릅니다.` (en)
  - 원문: Iris: An Investigator enters in 5s. They will be faster if the command buff is still active.
  - 아르곤: Iris: An Investigator enters in 5s. They will be faster if the command buff is still active.
- `아이리스: 조사관이 5초 뒤 진입합니다. 지휘가 남아 있다면 속도가 더 빠릅니다.` (zh_CN)
  - 원문: 艾莉丝：调查官5秒后进入。若指挥仍在生效，速度会更快。
  - 아르곤: 艾莉丝：调查官5秒后进入。若指挥仍在生效，速度会更快。

### data/campaign_days.json#/day_21/management_lines · 변경 0/9

- `637f71b952ef7d056a0c11d0::ko` (ko)
  - 원문: 셀렌: 공병 장치가 멈춘 시간보다 마왕군이 목표를 바꾸는 시간을 기록했습니다. 이번에는 제가 그 틈을 지휘합니다.
  - 아르곤: 셀렌: 공병 장치가 멈춘 시간보다 마왕군이 목표를 바꾸는 시간을 기록했습니다. 이번에는 제가 그 틈을 지휘합니다.
- `b5795503a206f3991a595db7::ko` (ko)
  - 원문: 바티: 셀렌이 살아 있는 동안 다른 왕국군의 발과 공격이 빨라집니다. 지휘관을 먼저 노리면 강화는 즉시 풀립니다.
  - 아르곤: 바티: 셀렌이 살아 있는 동안 다른 왕국군의 발과 공격이 빨라집니다. 지휘관을 먼저 노리면 강화는 즉시 풀립니다.
- `cffe5529c7687dfe6da2b9ce::ko` (ko)
  - 원문: 바티: 셀렌은 11초에 들어오고 방패병은 22초에 합류합니다. 추격과 전열 중 어느 쪽을 먼저 세울지 정하십시오.
  - 아르곤: 바티: 셀렌은 11초에 들어오고 방패병은 22초에 합류합니다. 추격과 전열 중 어느 쪽을 먼저 세울지 정하십시오.

### data/campaign_days.json#/day_21/result_lines · 변경 0/3

- `ebebdf2e198ee15dacd59452::ko` (ko)
  - 원문: 셀렌의 현장 지휘 저지: 공병 실패를 보완한 왕국 선발대의 진군 체계를 끊었다. (day21_selen_rally_stopped)
  - 아르곤: 셀렌의 현장 지휘 저지: 공병 실패를 보완한 왕국 선발대의 진군 체계를 끊었다. (day21_selen_rally_stopped)
- `셀렌의 현장 지휘 저지: 공병 실패를 보완한 왕국 선발대의 진군 체계를 끊었다. (day21_selen_rally_stopped)` (en)
  - 원문: Selen's Field Command Stopped: Disrupted the Kingdom vanguard's advance, devised to make up for the sappers' failure. (day21_selen_rally_stopped)
  - 아르곤: Selen's Field Command Stopped: Disrupted the Kingdom vanguard's advance, devised to make up for the sappers' failure. (day21_selen_rally_stopped)
- `셀렌의 현장 지휘 저지: 공병 실패를 보완한 왕국 선발대의 진군 체계를 끊었다. (day21_selen_rally_stopped)` (zh_CN)
  - 원문: 阻止瑟伦现场指挥：切断了王国先遣队为弥补工兵失败而建立的进军体系。(day21_selen_rally_stopped)
  - 아르곤: 阻止瑟伦现场指挥：切断了王国先遣队为弥补工兵失败而建立的进军体系。(day21_selen_rally_stopped)

### STORY_D22_COMBAT_01 · 변경 0/12

- `STORY_D22_COMBAT_01_001` (ko)
  - 원문: 조사관이 곧 들어옵니다. 기록을 완성하기 전에 끊으십시오.
  - 아르곤: 조사관이 곧 들어옵니다. 기록을 완성하기 전에 끊으십시오.
- `STORY_D22_COMBAT_01_002` (ko)
  - 원문: 전열 이동 확인. 후방 시설 대응이 늦어질 가능성 높음.
  - 아르곤: 전열 이동 확인. 후방 시설 대응이 늦어질 가능성 높음.
- `STORY_D22_COMBAT_01_003` (ko)
  - 원문: 그 계산에 내가 갑자기 네 쪽으로 뛰는 건 들어 있어?
  - 아르곤: 그 계산에 내가 갑자기 네 쪽으로 뛰는 건 들어 있어?

### STORY_D22_COMBAT_02 · 변경 0/12

- `STORY_D22_COMBAT_02_001` (ko)
  - 원문: 더 나빠졌는데.
  - 아르곤: 더 나빠졌는데.
- `STORY_D22_COMBAT_02_002` (ko)
  - 원문: 잡을 확률 말고 사고 칠 확률인가 봐.
  - 아르곤: 잡을 확률 말고 사고 칠 확률인가 봐.
- `STORY_D22_COMBAT_02_003` (ko)
  - 원문: 곱은 조사관. 핀은 공병 경로. 푸딩은 탐험대를 묶어.
  - 아르곤: 곱은 조사관. 핀은 공병 경로. 푸딩은 탐험대를 묶어.

### STORY_D22_COMBAT_03 · 변경 0/12

- `STORY_D22_COMBAT_03_001` (ko)
  - 원문: 활성 시설 확인. 무력화 장치 설치 시작.
  - 아르곤: 활성 시설 확인. 무력화 장치 설치 시작.
- `STORY_D22_COMBAT_03_002` (ko)
  - 원문: 설치 위치 보였어. 장치부터 부술게.
  - 아르곤: 설치 위치 보였어. 장치부터 부술게.
- `STORY_D22_COMBAT_03_003` (ko)
  - 원문: 시설을 멈추면 수익도 멈춥니다. 핀에게 오늘만큼은 탄약 제한을 해제하겠습니다.
  - 아르곤: 시설을 멈추면 수익도 멈춥니다. 핀에게 오늘만큼은 탄약 제한을 해제하겠습니다.

### STORY_D22_COMBAT_04 · 변경 6/12

- `STORY_D22_COMBAT_04_002` (ko)
  - 원문: 공병 뒤로 늦은 탐험가가 하나 더 합류합니다. 도둑은 그 다음에 보물실로 향합니다.
  - 아르곤: 공병 뒤로 늦은 탐험가가 하나 더 붙고, 도둑은 그 틈에 보물실로 갑니다.
- `STORY_D22_COMBAT_04_004` (ko)
  - 원문: 발소리 가볍고 오른쪽으로 치우쳤어. 후배네. 금고까지 가기 전에 두 번 망설일 거야.
  - 아르곤: 발소리 가볍고 오른쪽으로 쏠렸어. 내 후배네. 금고 가기 전에 두 번은 망설일걸.
- `STORY_D22_COMBAT_04_002` (zh_CN)
  - 원문: 工兵后面还会跟来一个迟到的探险者。之后，盗贼会前往宝库。
  - 아르곤: 工兵后面又跟来个迟到的探险者，盗贼随后就奔宝库去了。

### STORY_D22_COMBAT_05 · 변경 2/12

- `STORY_D22_COMBAT_05_001` (en)
  - 원문: Pudding, hold the line. Gob, head rearward when you've dealt with the investigator.
  - 아르곤: Pudding, hold the line. Gob, finish the investigator and head back to the rear.
- `STORY_D22_COMBAT_05_004` (en)
  - 원문: Thief's route is open. I'll pin them down first.
  - 아르곤: Thief's path is open. I'll pin them down first.
- `STORY_D22_COMBAT_05_001` (ko)
  - 원문: 푸딩은 전열 유지. 곱, 조사관 정리되면 후방으로 돌아.
  - 아르곤: 푸딩은 전열 유지. 곱, 조사관 정리되면 후방으로 돌아.

### STORY_D22_COMBAT_06 · 변경 0/3

- `STORY_D22_COMBAT_06_001` (ko)
  - 원문: 후방 배송 갑니다!
  - 아르곤: 후방 배송 갑니다!
- `STORY_D22_COMBAT_06_001` (en)
  - 원문: Express delivery to the rear!
  - 아르곤: Express delivery to the rear!
- `STORY_D22_COMBAT_06_001` (zh_CN)
  - 원문: 后方急送，来了！
  - 아르곤: 后方急送，来了！

### STORY_D22_MANAGEMENT · 변경 12/45

- `STORY_D22_MANAGEMENT_013` (ko)
  - 원문: 조사관은 길을 읽고 공병은 시설을 멈춥니다. 둘을 붙게 두면 도둑이 보물실로 빠질 틈이 생깁니다.
  - 아르곤: 조사관은 길을 읽고 공병은 시설을 멈춥니다. 둘이 붙으면 도둑이 보물실로 빠질 틈이 생깁니다.
- `STORY_D22_MANAGEMENT_008` (ko)
  - 원문: 조사관 아이리스는 감시초소의 사각과 병력 교대 시간을 함께 기록하고 있습니다.
  - 아르곤: 조사관 아이리스는 감시초소의 사각과 병력 교대 시간을 함께 적고 있습니다.
- `STORY_D22_MANAGEMENT_001` (en)
  - 원문: Trouble! I found a royal document listing our rotation times!
  - 아르곤: Trouble! I found a royal note with our shift schedule on it!

### STORY_D22_PRECOMBAT · 변경 1/39

- `STORY_D22_PRECOMBAT_005` (en)
  - 원문: The ink consumption suggests complete domination.
  - 아르곤: The ink bill does suggest complete domination.
- `STORY_D22_PRECOMBAT_001` (ko)
  - 원문: 탐험대 뒤로 조사관이 들어오고, 곧 공병이 시설 쪽으로 빠집니다.
  - 아르곤: 탐험대 뒤로 조사관이 들어오고, 곧 공병이 시설 쪽으로 빠집니다.
- `STORY_D22_PRECOMBAT_002` (ko)
  - 원문: 저도 저쪽 정찰표를 만들어 왔어요.
  - 아르곤: 저도 저쪽 정찰표를 만들어 왔어요.

### STORY_D22_RESULT_WIN · 변경 0/60

- `STORY_D22_RESULT_WIN_001` (ko)
  - 원문: 기록 회수 실패. 마왕군의 교대 방식이 전투 중 변경됐습니다.
  - 아르곤: 기록 회수 실패. 마왕군의 교대 방식이 전투 중 변경됐습니다.
- `STORY_D22_RESULT_WIN_002` (ko)
  - 원문: 시간표는 훔칠 수 있어도 우리 생각까지 가져가진 못해.
  - 아르곤: 시간표는 훔칠 수 있어도 우리 생각까지 가져가진 못해.
- `STORY_D22_RESULT_WIN_011` (ko)
  - 원문: 언제 들어갔습니까?
  - 아르곤: 언제 들어갔습니까?

### data/campaign_days.json#/day_22/combat_start_lines · 변경 0/3

- `28d274cfd3488a61792a895d::ko` (ko)
  - 원문: 바티: 정찰대가 들어옵니다. 감시초소 예고를 확인하고 공병과 도둑의 갈림길을 지키십시오.
  - 아르곤: 바티: 정찰대가 들어옵니다. 감시초소 예고를 확인하고 공병과 도둑의 갈림길을 지키십시오.
- `바티: 정찰대가 들어옵니다. 감시초소 예고를 확인하고 공병과 도둑의 갈림길을 지키십시오.` (en)
  - 원문: Bati: Scouts incoming. Check the Watch Post's warning and guard the fork between the Sapper's and Thief's routes.
  - 아르곤: Bati: Scouts incoming. Check the Watch Post's warning and guard the fork between the Sapper's and Thief's routes.
- `바티: 정찰대가 들어옵니다. 감시초소 예고를 확인하고 공병과 도둑의 갈림길을 지키십시오.` (zh_CN)
  - 원문: 巴蒂：侦察队正在进入。请确认瞭望哨预告，守住工兵与盗贼路线的岔口。
  - 아르곤: 巴蒂：侦察队正在进入。请确认瞭望哨预告，守住工兵与盗贼路线的岔口。

### data/campaign_days.json#/day_22/combat_timed_lines/0 · 변경 0/3

- `b5ca6fa3d42fe99cc7960970::ko` (ko)
  - 원문: 아이리스: 조사관이 5초 뒤 진입합니다. 기록을 완성하기 전에 끊어야 합니다.
  - 아르곤: 아이리스: 조사관이 5초 뒤 진입합니다. 기록을 완성하기 전에 끊어야 합니다.
- `아이리스: 조사관이 5초 뒤 진입합니다. 기록을 완성하기 전에 끊어야 합니다.` (en)
  - 원문: Iris: An Investigator enters in 5s. Stop them before they finish their records.
  - 아르곤: Iris: An Investigator enters in 5s. Stop them before they finish their records.
- `아이리스: 조사관이 5초 뒤 진입합니다. 기록을 완성하기 전에 끊어야 합니다.` (zh_CN)
  - 원문: 艾莉丝：调查官5秒后进入。必须在他完成记录前截住。
  - 아르곤: 艾莉丝：调查官5秒后进入。必须在他完成记录前截住。

### data/campaign_days.json#/day_22/combat_timed_lines/1 · 변경 0/3

- `391262f9409f0650ea4a64de::ko` (ko)
  - 원문: 바티: 도둑이 5초 뒤 보물실로 향합니다. 시설 방어 병력을 전부 빼지 마십시오.
  - 아르곤: 바티: 도둑이 5초 뒤 보물실로 향합니다. 시설 방어 병력을 전부 빼지 마십시오.
- `바티: 도둑이 5초 뒤 보물실로 향합니다. 시설 방어 병력을 전부 빼지 마십시오.` (en)
  - 원문: Bati: A Thief heads for the Treasury in 5s. Do not pull every defender away from your facilities.
  - 아르곤: Bati: A Thief heads for the Treasury in 5s. Do not pull every defender away from your facilities.
- `바티: 도둑이 5초 뒤 보물실로 향합니다. 시설 방어 병력을 전부 빼지 마십시오.` (zh_CN)
  - 원문: 巴蒂：盗贼5秒后将前往宝库。请勿抽走所有设施守军。
  - 아르곤: 巴蒂：盗贼5秒后将前往宝库。请勿抽走所有设施守军。

### data/campaign_days.json#/day_22/management_lines · 변경 0/9

- `06340709f6310ae6beed6c60::ko` (ko)
  - 원문: 아이리스: 북쪽 감시탑의 두 번째 봉화는 발견 신호가 아닙니다. 교대 시간을 기록했다는 신호예요.
  - 아르곤: 아이리스: 북쪽 감시탑의 두 번째 봉화는 발견 신호가 아닙니다. 교대 시간을 기록했다는 신호예요.
- `aac7f4a3eb51f254b69d22cd::ko` (ko)
  - 원문: 바티: 조사관은 길을 읽고 공병은 시설을 멈춥니다. 둘이 붙기 전에 어느 쪽부터 끊을지 정하십시오.
  - 아르곤: 바티: 조사관은 길을 읽고 공병은 시설을 멈춥니다. 둘이 붙기 전에 어느 쪽부터 끊을지 정하십시오.
- `cfd6c7ca6a2fc9c6c7e4e22e::ko` (ko)
  - 원문: 바티: 오늘까지 승급 인원은 한 명입니다. 두 번째 승급 심사는 내일 열립니다.
  - 아르곤: 바티: 오늘까지 승급 인원은 한 명입니다. 두 번째 승급 심사는 내일 열립니다.

### data/campaign_days.json#/day_22/result_lines · 변경 0/6

- `1dc080cebbe4fec96e196753::ko` (ko)
  - 원문: 감시탑 정보전 승리: 왕국 정찰대가 마왕성의 교대 시간을 기록하지 못했다. (day22_watchtower_intel_secured)
  - 아르곤: 감시탑 정보전 승리: 왕국 정찰대가 마왕성의 교대 시간을 기록하지 못했다. (day22_watchtower_intel_secured)
- `7a6a7d39f5e9f48747dcb1b2::ko` (ko)
  - 원문: 성장 보고: 두 번째 승급 심사에 필요한 전투 기록이 준비됐다. (day23_second_promotion_preview)
  - 아르곤: 성장 보고: 두 번째 승급 심사에 필요한 전투 기록이 준비됐다. (day23_second_promotion_preview)
- `감시탑 정보전 승리: 왕국 정찰대가 마왕성의 교대 시간을 기록하지 못했다. (day22_watchtower_intel_secured)` (en)
  - 원문: Watchtower Intelligence Victory: Prevented Kingdom scouts from recording the Demon Castle's troop rotation times. (day22_watchtower_intel_secured)
  - 아르곤: Watchtower Intelligence Victory: Prevented Kingdom scouts from recording the Demon Castle's troop rotation times. (day22_watchtower_intel_secured)

### STORY_D23_COMBAT_01 · 변경 0/12

- `STORY_D23_COMBAT_01_001` (ko)
  - 원문: 탐험대 뒤로 방패병과 조사관, 공병이 이어지고, 늦은 탐험가와 도둑까지 따라옵니다. 새 조합을 한곳에 몰지 마십시오.
  - 아르곤: 탐험대 뒤로 방패병과 조사관, 공병이 이어지고, 늦은 탐험가와 도둑까지 따라옵니다. 새 조합을 한곳에 몰지 마십시오.
- `STORY_D23_COMBAT_01_002` (ko)
  - 원문: 첫 승급자는 전열, 두 번째 승급자는 갈림길. 나머지는 둘 사이를 메워.
  - 아르곤: 첫 승급자는 전열, 두 번째 승급자는 갈림길. 나머지는 둘 사이를 메워.
- `STORY_D23_COMBAT_01_003` (ko)
  - 원문: 첫 시험부터 손님이 너무 많아!
  - 아르곤: 첫 시험부터 손님이 너무 많아!

### STORY_D23_COMBAT_02 · 변경 0/12

- `STORY_D23_COMBAT_02_001` (ko)
  - 원문: 선물 대신 무기 들었어.
  - 아르곤: 선물 대신 무기 들었어.
- `STORY_D23_COMBAT_02_002` (ko)
  - 원문: 전열 고정!
  - 아르곤: 전열 고정!
- `STORY_D23_COMBAT_02_003` (ko)
  - 원문: 방패에 전부 붙지 마. 뒤의 조사관 길을 봐.
  - 아르곤: 방패에 전부 붙지 마. 뒤의 조사관 길을 봐.

### STORY_D23_COMBAT_03 · 변경 0/12

- `STORY_D23_COMBAT_03_001` (ko)
  - 원문: 기록 제목은 ‘오늘도 실패’로 해 둬.
  - 아르곤: 기록 제목은 ‘오늘도 실패’로 해 둬.
- `STORY_D23_COMBAT_03_002` (ko)
  - 원문: 결론은 마지막에 씁니다.
  - 아르곤: 결론은 마지막에 씁니다.
- `STORY_D23_COMBAT_03_003` (ko)
  - 원문: 공병이 곧 진입합니다. 시설 수비를 분리하십시오.
  - 아르곤: 공병이 곧 진입합니다. 시설 수비를 분리하십시오.

### STORY_D23_COMBAT_04 · 변경 7/12

- `STORY_D23_COMBAT_04_002` (ko)
  - 원문: 도둑도 뒤따라옵니다. 성장 축하금은 보물실 안에 있습니다.
  - 아르곤: 도둑도 뒤따라옵니다. 성장 축하금은 보물실에 모셨습니다.
- `STORY_D23_COMBAT_04_004` (ko)
  - 원문: 가장 빠른 동기 부여 방법이었습니다.
  - 아르곤: 제일 빠른 동기 부여니까요.
- `STORY_D23_COMBAT_04_001` (en)
  - 원문: Don't worry about your back. I'll hold your position too.
  - 아르곤: Don't worry about your back. I'll hold your spot too.

### STORY_D23_COMBAT_05 · 변경 0/12

- `STORY_D23_COMBAT_05_001` (ko)
  - 원문: 저 사람, 가끔 나보다 도둑을 잘 다뤄.
  - 아르곤: 저 사람, 가끔 나보다 도둑을 잘 다뤄.
- `STORY_D23_COMBAT_05_002` (ko)
  - 원문: 전열 유지. 도둑은 돌아오는 길목에서 잡는다.
  - 아르곤: 전열 유지. 도둑은 돌아오는 길목에서 잡는다.
- `STORY_D23_COMBAT_05_003` (ko)
  - 원문: 길목 조준 완료.
  - 아르곤: 길목 조준 완료.

### STORY_D23_MANAGEMENT · 변경 4/48

- `STORY_D23_MANAGEMENT_003` (ko)
  - 원문: 두 번째 장점은 심사에서 제외하겠습니다.
  - 아르곤: 간식 항목은 승급 심사에서 빼겠습니다.
- `STORY_D23_MANAGEMENT_003` (en)
  - 원문: The second advantage will be excluded from the review.
  - 아르곤: The snack advantage will be excluded from the review.
- `STORY_D23_MANAGEMENT_003` (zh_CN)
  - 원문: 第二项优势不计入考核。
  - 아르곤: 吃点心那条不计入考核。

### STORY_D23_PRECOMBAT · 변경 5/42

- `STORY_D23_PRECOMBAT_001` (ko)
  - 원문: 먼저 승급한 녀석과 겹치지 않는 역할을 고를 수도 있고, 같은 역할을 더 강하게 만들 수도 있다.
  - 아르곤: 먼저 승급한 녀석과 다른 역할을 고를 수도 있고, 같은 역할을 더 강하게 만들 수도 있지.
- `STORY_D23_PRECOMBAT_003` (ko)
  - 원문: 나도 안 뽑혀도 뛰긴 할 거야. 조금 크게 아쉬워할 뿐이지.
  - 아르곤: 나도 안 뽑혀도 뛰긴 할 거야. 조금 크게 투덜댈 뿐이지.
- `STORY_D23_PRECOMBAT_001` (zh_CN)
  - 원문: 可以选与第一位晋升者不同的职责，也可以把同一种职责强化得更强。
  - 아르곤: 可以选和第一位晋升者不同的职责，也可以把同一种职责强化得更强。

### STORY_D23_RESULT_WIN · 변경 2/48

- `STORY_D23_RESULT_WIN_003` (en)
  - 원문: Congratulations. Now we can share the hard jobs too.
  - 아르곤: Congrats. Now we can split the heavy lifting too.
- `STORY_D23_RESULT_WIN_004` (en)
  - 원문: Save the impressive expression. Help clean up first.
  - 아르곤: Save the cool pose for later. Help clean up first.
- `STORY_D23_RESULT_WIN_001` (ko)
  - 원문: 왕좌, 시설, 보물실 모두 방어했습니다. 두 번째 승급 운용을 정식 승인합니다.
  - 아르곤: 왕좌, 시설, 보물실 모두 방어했습니다. 두 번째 승급 운용을 정식 승인합니다.

### data/campaign_days.json#/day_23/combat_start_lines · 변경 0/3

- `3da17c7fe2730505862984c8::ko` (ko)
  - 원문: 바티: 두 번째 승급 결과를 확인하겠습니다. 첫 전열 뒤에 추격 병력을 남겨두십시오.
  - 아르곤: 바티: 두 번째 승급 결과를 확인하겠습니다. 첫 전열 뒤에 추격 병력을 남겨두십시오.
- `바티: 두 번째 승급 결과를 확인하겠습니다. 첫 전열 뒤에 추격 병력을 남겨두십시오.` (en)
  - 원문: Bati: Let us see the second promotion in action. Keep pursuers behind the initial front line.
  - 아르곤: Bati: Let us see the second promotion in action. Keep pursuers behind the initial front line.
- `바티: 두 번째 승급 결과를 확인하겠습니다. 첫 전열 뒤에 추격 병력을 남겨두십시오.` (zh_CN)
  - 원문: 巴蒂：来确认第二次晋升的效果吧。请在首道前线后留好追击兵力。
  - 아르곤: 巴蒂：来确认第二次晋升的效果吧。请在首道前线后留好追击兵力。

### data/campaign_days.json#/day_23/combat_timed_lines/0 · 변경 0/3

- `10a18fc7d8e09182aca66a69::ko` (ko)
  - 원문: 바티: 공병이 5초 뒤 진입합니다. 시설을 지킬 병력을 전열에서 분리하십시오.
  - 아르곤: 바티: 공병이 5초 뒤 진입합니다. 시설을 지킬 병력을 전열에서 분리하십시오.
- `바티: 공병이 5초 뒤 진입합니다. 시설을 지킬 병력을 전열에서 분리하십시오.` (en)
  - 원문: Bati: A Sapper enters in 5s. Detach troops from the front line to guard your facilities.
  - 아르곤: Bati: A Sapper enters in 5s. Detach troops from the front line to guard your facilities.
- `바티: 공병이 5초 뒤 진입합니다. 시설을 지킬 병력을 전열에서 분리하십시오.` (zh_CN)
  - 원문: 巴蒂：工兵5秒后进入。请从前线分出兵力保护设施。
  - 아르곤: 巴蒂：工兵5秒后进入。请从前线分出兵力保护设施。

### data/campaign_days.json#/day_23/combat_timed_lines/1 · 변경 0/3

- `75eb33fc7140b39019cfe4f5::ko` (ko)
  - 원문: 골딘: 도둑이 5초 뒤 도착합니다. 성장 축하금은 보물실 안에 있습니다.
  - 아르곤: 골딘: 도둑이 5초 뒤 도착합니다. 성장 축하금은 보물실 안에 있습니다.
- `골딘: 도둑이 5초 뒤 도착합니다. 성장 축하금은 보물실 안에 있습니다.` (en)
  - 원문: Goldin: A Thief arrives in 5s. Your promotion bonus is in the Treasury.
  - 아르곤: Goldin: A Thief arrives in 5s. Your promotion bonus is in the Treasury.
- `골딘: 도둑이 5초 뒤 도착합니다. 성장 축하금은 보물실 안에 있습니다.` (zh_CN)
  - 원문: 戈尔丁：盗贼5秒后到达。成长贺金可都在宝库里。
  - 아르곤: 戈尔丁：盗贼5秒后到达。成长贺金可都在宝库里。

### data/campaign_days.json#/day_23/management_lines · 변경 7/9

- `97bf155b7d8d0b1ba1993e4c::ko` (ko)
  - 원문: 푸딩: 한 명 더 커져도 돼? 그럼 누가 앞에 서고 누가 달려갈지 먼저 정하자.
  - 아르곤: 푸딩: 한 명 더 커져도 돼? 그럼 누가 앞을 막고 누가 달려갈지 먼저 정하자.
- `885dde811295ababe8bf2edd::ko` (ko)
  - 원문: 바티: 같은 역할을 겹쳐도 되지만, 오늘 침입은 왕좌·시설·보물실을 차례로 시험합니다.
  - 아르곤: 바티: 같은 역할을 겹쳐도 되지만, 오늘 침입은 왕좌·시설·보물실을 차례로 노립니다.
- `바티: 같은 역할을 겹쳐도 되지만, 오늘 침입은 왕좌·시설·보물실을 차례로 시험합니다.` (en)
  - 원문: Bati: You may double up on roles, but today's invasion tests the Throne, facilities, and Treasury in turn.
  - 아르곤: Bati: You may double up on roles, but today's invasion hits the Throne, facilities, and Treasury in turn.

### data/campaign_days.json#/day_23/result_lines · 변경 0/6

- `47e4ead60f1e4a2d1e89b39e::ko` (ko)
  - 원문: 두 번째 승급 운용 개시: 승급 몬스터를 총 2명까지 배치할 수 있게 됐다. (day23_second_promotion_unlocked)
  - 아르곤: 두 번째 승급 운용 개시: 승급 몬스터를 총 2명까지 배치할 수 있게 됐다. (day23_second_promotion_unlocked)
- `8a8ec020e52d7df8d3702d0c::ko` (ko)
  - 원문: 역할 조합 검증: 왕좌·시설·보물실의 세 갈래 압박을 막았다. (day23_growth_pair_proven)
  - 아르곤: 역할 조합 검증: 왕좌·시설·보물실의 세 갈래 압박을 막았다. (day23_growth_pair_proven)
- `두 번째 승급 운용 개시: 승급 몬스터를 총 2명까지 배치할 수 있게 됐다. (day23_second_promotion_unlocked)` (en)
  - 원문: Second Promotion Deployed: You can now field up to 2 promoted monsters. (day23_second_promotion_unlocked)
  - 아르곤: Second Promotion Deployed: You can now field up to 2 promoted monsters. (day23_second_promotion_unlocked)

### STORY_D24_COMBAT_01 · 변경 0/12

- `STORY_D24_COMBAT_01_001` (ko)
  - 원문: 전초대가 지도에 표시된 첫 경로로 들어옵니다.
  - 아르곤: 전초대가 지도에 표시된 첫 경로로 들어옵니다.
- `STORY_D24_COMBAT_01_002` (ko)
  - 원문: 지도대로 오게 둬. 우리가 기다리는 곳까지는.
  - 아르곤: 지도대로 오게 둬. 우리가 기다리는 곳까지는.
- `STORY_D24_COMBAT_01_003` (ko)
  - 원문: 최단 경로 확보!
  - 아르곤: 최단 경로 확보!

### STORY_D24_COMBAT_02 · 변경 0/12

- `STORY_D24_COMBAT_02_001` (ko)
  - 원문: 공병 움직였다. 지도 오른쪽 표시로 가!
  - 아르곤: 공병 움직였다. 지도 오른쪽 표시로 가!
- `STORY_D24_COMBAT_02_002` (ko)
  - 원문: 곱, 바로 추격. 핀은 방패 뒤 조사관을 봐.
  - 아르곤: 곱, 바로 추격. 핀은 방패 뒤 조사관을 봐.
- `STORY_D24_COMBAT_02_003` (ko)
  - 원문: 아직 각 없어. 푸딩, 반 걸음만 왼쪽.
  - 아르곤: 아직 각 없어. 푸딩, 반 걸음만 왼쪽.

### STORY_D24_COMBAT_03 · 변경 0/12

- `STORY_D24_COMBAT_03_001` (ko)
  - 원문: 반쯤 출렁여.
  - 아르곤: 반쯤 출렁여.
- `STORY_D24_COMBAT_03_002` (ko)
  - 원문: 그건 할 수 있어.
  - 아르곤: 그건 할 수 있어.
- `STORY_D24_COMBAT_03_003` (ko)
  - 원문: 공병이 곧 핵심 시설에 접근합니다.
  - 아르곤: 공병이 곧 핵심 시설에 접근합니다.

### STORY_D24_COMBAT_04 · 변경 3/12

- `STORY_D24_COMBAT_04_002` (ko)
  - 원문: 기존 지도와 실제 대응 불일치. 마왕군이 의도적으로 전열 위치를 변경했습니다.
  - 아르곤: 지도랑 실제 대응이 다릅니다. 마왕군이 일부러 전열 위치를 바꿨습니다.
- `STORY_D24_COMBAT_04_002` (en)
  - 원문: Actual responses differ from the existing map. Demon troops deliberately changed their front-line positions.
  - 아르곤: Actual responses don't match our map. Demon troops moved their front-line spots on purpose.
- `STORY_D24_COMBAT_04_002` (zh_CN)
  - 원문: 现有地图与实际应对不符。魔王军有意改变了阵线位置。
  - 아르곤: 实际应对跟旧地图对不上。魔王军故意换了阵线位置。

### STORY_D24_COMBAT_05 · 변경 0/3

- `STORY_D24_COMBAT_05_001` (ko)
  - 원문: 읽어 와. 우리는 또 바뀔 테니까.
  - 아르곤: 읽어 와. 우리는 또 바뀔 테니까.
- `STORY_D24_COMBAT_05_001` (en)
  - 원문: Come prepared. We'll change again.
  - 아르곤: Come prepared. We'll change again.
- `STORY_D24_COMBAT_05_001` (zh_CN)
  - 원문: 研究好了再来吧。我们还会再变。
  - 아르곤: 研究好了再来吧。我们还会再变。

### STORY_D24_MANAGEMENT · 변경 0/42

- `STORY_D24_MANAGEMENT_001` (ko)
  - 원문: 레온의 지도는 예상보다 정확합니다. 방 열한 곳은 아니지만 현재 요새의 핵심 경로는 전부 표시돼 있습니다.
  - 아르곤: 레온의 지도는 예상보다 정확합니다. 방 열한 곳은 아니지만 현재 요새의 핵심 경로는 전부 표시돼 있습니다.
- `STORY_D24_MANAGEMENT_002` (ko)
  - 원문: 여기 왕좌 옆에 그린 동그라미는 뭐지?
  - 아르곤: 여기 왕좌 옆에 그린 동그라미는 뭐지?
- `STORY_D24_MANAGEMENT_011` (ko)
  - 원문: 왼쪽 아래 얼룩 때문에 보물실 경로가 호수처럼 보입니다.
  - 아르곤: 왼쪽 아래 얼룩 때문에 보물실 경로가 호수처럼 보입니다.

### STORY_D24_PRECOMBAT · 변경 0/36

- `STORY_D24_PRECOMBAT_001` (ko)
  - 원문: 처음 왔을 때는 문부터 찾았습니다. 내일은 당신이 만든 길을 정면으로 통과하겠습니다.
  - 아르곤: 처음 왔을 때는 문부터 찾았습니다. 내일은 당신이 만든 길을 정면으로 통과하겠습니다.
- `STORY_D24_PRECOMBAT_002` (ko)
  - 원문: 최단 경로만 외우면 성을 안다고 생각하나?
  - 아르곤: 최단 경로만 외우면 성을 안다고 생각하나?
- `STORY_D24_PRECOMBAT_011` (ko)
  - 원문: 비슷한 사람끼리 만나서 그래.
  - 아르곤: 비슷한 사람끼리 만나서 그래.

### STORY_D24_RESULT_WIN · 변경 17/45

- `STORY_D24_RESULT_WIN_003` (ko)
  - 원문: 내 위치에는 별 세 개 그려 줘.
  - 아르곤: 내 자리엔 별 세 개 그려 줘.
- `STORY_D24_RESULT_WIN_005` (ko)
  - 원문: 수정된 기록까지 받았습니다. 내일 정오, 정식으로 재도전하겠습니다.
  - 아르곤: 고친 기록까지 다 받았습니다. 내일 정오, 정식으로 재도전합니다.
- `STORY_D24_RESULT_WIN_007` (ko)
  - 원문: 실제 돌진과 용기의 외침을 전술로 연결합니다. 기술 이름만 외치던 견습이 아닙니다.
  - 아르곤: 실제 돌진과 용기의 외침을 전술로 엮습니다. 기술 이름만 외치던 견습이 아닙니다.

### data/campaign_days.json#/day_24/combat_start_lines · 변경 0/3

- `88fed31bfd933ced082e677d::ko` (ko)
  - 원문: 바티: 레온의 지도에 표시된 경로로 전초대가 진입합니다. 내일도 같은 약점을 노릴 겁니다.
  - 아르곤: 바티: 레온의 지도에 표시된 경로로 전초대가 진입합니다. 내일도 같은 약점을 노릴 겁니다.
- `바티: 레온의 지도에 표시된 경로로 전초대가 진입합니다. 내일도 같은 약점을 노릴 겁니다.` (en)
  - 원문: Bati: The advance force is entering along the route marked on Leon's map. They will target the same weakness tomorrow.
  - 아르곤: Bati: The advance force is entering along the route marked on Leon's map. They will target the same weakness tomorrow.
- `바티: 레온의 지도에 표시된 경로로 전초대가 진입합니다. 내일도 같은 약점을 노릴 겁니다.` (zh_CN)
  - 원문: 巴蒂：前哨队正沿里昂地图上标出的路线进入。明天也会瞄准同样的弱点。
  - 아르곤: 巴蒂：前哨队正沿里昂地图上标出的路线进入。明天也会瞄准同样的弱点。

### data/campaign_days.json#/day_24/combat_timed_lines/0 · 변경 0/3

- `e3a697a71712dfc1dfc2943f::ko` (ko)
  - 원문: 바티: 공병이 5초 뒤 진입합니다. 레온이 표시한 핵심 시설을 지키십시오.
  - 아르곤: 바티: 공병이 5초 뒤 진입합니다. 레온이 표시한 핵심 시설을 지키십시오.
- `바티: 공병이 5초 뒤 진입합니다. 레온이 표시한 핵심 시설을 지키십시오.` (en)
  - 원문: Bati: A Sapper enters in 5s. Protect the key facility Leon marked.
  - 아르곤: Bati: A Sapper enters in 5s. Protect the key facility Leon marked.
- `바티: 공병이 5초 뒤 진입합니다. 레온이 표시한 핵심 시설을 지키십시오.` (zh_CN)
  - 원문: 巴蒂：工兵5秒后进入。请保护里昂标出的核心设施。
  - 아르곤: 巴蒂：工兵5秒后进入。请保护里昂标出的核心设施。

### data/campaign_days.json#/day_24/combat_timed_lines/1 · 변경 0/3

- `25510b5caae0895fe1097e9e::ko` (ko)
  - 원문: 셀렌: 조사관은 5초 뒤 기록을 회수한다. 마지막 경로를 확인한다.
  - 아르곤: 셀렌: 조사관은 5초 뒤 기록을 회수한다. 마지막 경로를 확인한다.
- `셀렌: 조사관은 5초 뒤 기록을 회수한다. 마지막 경로를 확인한다.` (en)
  - 원문: Selen: The Investigator recovers the records in 5s. Confirm the final route.
  - 아르곤: Selen: The Investigator recovers the records in 5s. Confirm the final route.
- `셀렌: 조사관은 5초 뒤 기록을 회수한다. 마지막 경로를 확인한다.` (zh_CN)
  - 원문: 瑟伦：调查官5秒后回收记录。确认最终路线。
  - 아르곤: 瑟伦：调查官5秒后回收记录。确认最终路线。

### data/campaign_days.json#/day_24/management_lines · 변경 0/9

- `f6d47d7886379a9c0fb745ee::ko` (ko)
  - 원문: 셀렌: 레온이 재도전서를 냈습니다. 이번에는 지도를 거꾸로 들지 않았고, 마왕성 방 배치를 전부 외웠습니다.
  - 아르곤: 셀렌: 레온이 재도전서를 냈습니다. 이번에는 지도를 거꾸로 들지 않았고, 마왕성 방 배치를 전부 외웠습니다.
- `eed151c638c0a5a7a7be40ff::ko` (ko)
  - 원문: 레온: DAY 03에는 문부터 찾았지만, 내일은 당신이 만든 길을 정면으로 통과하겠습니다.
  - 아르곤: 레온: DAY 03에는 문부터 찾았지만, 내일은 당신이 만든 길을 정면으로 통과하겠습니다.
- `bba1fe9b2afd84df3e098bd6::ko` (ko)
  - 원문: 바티: 조롱할 단계는 지났습니다. 오늘 전초대를 상대로 짧은 경로와 후방 시설을 모두 점검하십시오.
  - 아르곤: 바티: 조롱할 단계는 지났습니다. 오늘 전초대를 상대로 짧은 경로와 후방 시설을 모두 점검하십시오.

### data/campaign_days.json#/day_24/result_lines · 변경 0/6

- `2f3815431fefae82758425fe::ko` (ko)
  - 원문: 레온의 전초 지도 무효화: 기록된 짧은 경로를 방어 배치로 막아냈다. (day24_leon_route_countered)
  - 아르곤: 레온의 전초 지도 무효화: 기록된 짧은 경로를 방어 배치로 막아냈다. (day24_leon_route_countered)
- `d0389e6bccf64847084e8b9c::ko` (ko)
  - 원문: 라이벌전 예고: 레온의 정식 재도전이 DAY 25로 확정됐다. (day25_leon_rematch_ready)
  - 아르곤: 라이벌전 예고: 레온의 정식 재도전이 DAY 25로 확정됐다. (day25_leon_rematch_ready)
- `라이벌전 예고: 레온의 정식 재도전이 DAY 25로 확정됐다. (day25_leon_rematch_ready)` (en)
  - 원문: Rival Battle Announced: Leon's formal rematch is set for DAY 25. (day25_leon_rematch_ready)
  - 아르곤: Rival Battle Announced: Leon's formal rematch is set for DAY 25. (day25_leon_rematch_ready)

### STORY_D25_COMBAT_01 · 변경 1/12

- `STORY_D25_COMBAT_01_004` (ko)
  - 원문: 우리도 외치자! 다들… 더 세게 해!
  - 아르곤: 우리도 외치자! 다들… 더 세게 쳐!
- `STORY_D25_COMBAT_01_001` (ko)
  - 원문: 두려워하지 마라! 우리가 길을 연다!
  - 아르곤: 두려워하지 마라! 우리가 길을 연다!
- `STORY_D25_COMBAT_01_002` (ko)
  - 원문: 전진!
  - 아르곤: 전진!

### STORY_D25_COMBAT_03 · 변경 0/12

- `STORY_D25_COMBAT_03_001` (ko)
  - 원문: 공병은 시설로! 나는 왕좌로 간다!
  - 아르곤: 공병은 시설로! 나는 왕좌로 간다!
- `STORY_D25_COMBAT_03_002` (ko)
  - 원문: 어제 지도에서 제일 크게 표시한 의자가 그거냐?
  - 아르곤: 어제 지도에서 제일 크게 표시한 의자가 그거냐?
- `STORY_D25_COMBAT_03_003` (ko)
  - 원문: 의자가 아니라 당신이 지키려는 곳입니다.
  - 아르곤: 의자가 아니라 당신이 지키려는 곳입니다.

### STORY_D25_COMBAT_04 · 변경 0/12

- `STORY_D25_COMBAT_04_001` (ko)
  - 원문: 공병 내가 갈까, 레온 붙을까?
  - 아르곤: 공병 내가 갈까, 레온 붙을까?
- `STORY_D25_COMBAT_04_002` (ko)
  - 원문: 시설은 곱. 레온은 푸딩과 핀이 맡아. 네가 돌아올 때까지 버틴다.
  - 아르곤: 시설은 곱. 레온은 푸딩과 핀이 맡아. 네가 돌아올 때까지 버틴다.
- `STORY_D25_COMBAT_04_003` (ko)
  - 원문: 알았어. 이번엔 묻지도 않고 믿을게.
  - 아르곤: 알았어. 이번엔 묻지도 않고 믿을게.

### STORY_D25_COMBAT_05 · 변경 8/12

- `STORY_D25_COMBAT_05_002` (ko)
  - 원문: 공병 뒤로 조사관도 따라붙습니다. 레온에게 시선이 쏠려 기록을 내주지 마십시오.
  - 아르곤: 공병 뒤에 조사관도 붙었습니다. 레온만 보다 기록까지 털리지 마십시오.
- `STORY_D25_COMBAT_05_003` (ko)
  - 원문: 핀은 레온을 묶으면서 조사관 길도 닫아. 마지막까지 셋을 따로 본다!
  - 아르곤: 핀은 레온을 묶으면서 조사관 길도 닫아. 끝까지 셋 다 따로 본다!
- `STORY_D25_COMBAT_05_001` (en)
  - 원문: Leon is setting up a second charge.
  - 아르곤: Leon's setting up a second charge!

### V130R_JOIN_RIVER_FROG · 변경 8/10

- `V130R_JOIN_RIVER_FROG_001` (ko)
  - 원문: 마왕님, 오늘도 왕좌에 젖은 종이가 붙어 있습니다.
  - 아르곤: 마왕님, 왕좌에 또 젖은 종이가 접수됐습니다.
- `V130R_JOIN_RIVER_FROG_004` (ko)
  - 원문: 그럼 세입자로 하죠. 월세는 다리 지키기로 내겠는데요.
  - 아르곤: 그럼 세입자 하죠. 월세는 다리 지키기로 낼 건데요.
- `V130R_JOIN_RIVER_FROG_005` (ko)
  - 원문: 집세보다 먼저 확인할 것이 있습니다. 물길을 메우겠다는 왕국 공문입니다.
  - 아르곤: 월세 전에 보실 게 있습니다. 물길을 메우겠다는 왕국 공문입니다.
