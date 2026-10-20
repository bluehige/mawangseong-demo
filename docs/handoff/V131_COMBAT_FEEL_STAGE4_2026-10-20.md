# V131 타격감 단계4 — 스킬·결정타 / 사용자 확인 대기

## 1. 메타데이터

- 작성일: 2026-10-20 KST. 목표 버전: 1.3.1. 표시 버전·manifest 불변.
- WORKSTREAM_ID: `V131_COMBAT_FEEL_STAGE4`.
- 작업 브랜치/작업트리: `codex/v131`, `task-2/mawangseong-v131`.
- 시작 SHA: `2d46f32d83b0cb89345bcd9b9bec6ca83ad4d7c3`.
- 정책 기준 브랜치/SHA: `codex/v130-final`, `f048a2b2c870b30c878d56ffab7061e1bb0cd9e5`.
- 마지막 제품·도구·검증 커밋: `d4406f8b612dc4fdac9d7d39ce3ae7ece01dbc46`. 이후 커밋은 인계/CURRENT 문서만이다.
- local main/origin/main: `d0e9436ff030ac2b3df330d0f4b9e6cdd0532b67`, v1.2.5: `f757ffa9f9e962158f2123856c8568a3163ecb6c`. 원격 조회·fetch 없이 서버 최신성 미확정.
- 영어 로컬 커밋만. push·PR·태그·main·Steam 조작·사용자 세이브 수정0.

## 2. 이번 세션 목표

외부 `C:/Users/blueh/Desktop/진행중인프로젝트/_orchestra/plans/V131_COMBAT_FEEL_PLAN.md` 단계4와 사용자의 세부5항을 구현한다. 외부 계획서는 읽기만 했다. 구현 범위의 회귀·DAY30 FPS·실제 Windows EXE 전후 GIF까지 확인한다. 단계5 전체 튜닝, 재제작 그림, 밸런스·난이도·출시는 자동 진행하지 않는다.

## 3. 완료한 작업

- `V131SkillPresentation`: 전투당 Node1개·정적 표식 Sprite16개·대기 시전16건·시전당 추가 타격 표현 최대6곳. 기존0142 동적 이펙트48개 상한을 그대로 사용한다. 실제 판정 콜백을 저장하거나 실행하지 않는다.
- 기본·신규·왕관 **50개 액티브 ID**를 기존 베기·둔기·화염·독·마법·할퀴기·연기 등의 조합에 명시적으로 연결했다. 기존 스킬별 고유 그림·보호/치유/투사체는 유지한다. 미등록 ID의 기본 마법 표시와 빈 ID 무표시를 지원한다.
- 시전 바닥 표식300ms·차징140ms 뒤 추가 효과를 표시한다. 즉시 판정 스킬은 기존 시점에 판정하며, 추가 효과만140ms 늦춘다. 바닥 원은 장식용 시전 영역으로 **정확한 충돌/피해 반경을 보장하지 않는다**. 기존 대상 미리보기·대상 선정이 권위다. 성공한 시전만 표시하고 같은 시전의 중복 통지를 합친다.
- 스킬 피격140ms·강타125ms의 추가 표시 프레임 고정. 기존70/110ms 로컬 정지 시계·공격 잠금·160ms 타격·420ms 공격 창·120ms 투사체 도착은 불변이다. 추가 고정은 공격/상태/쿨다운 진행을 막지 않는다.
- 강타·치명은 지도 표시 변환에120ms·최대3% 줌 펀치. 기존 지도 흔들림을 사용한다. 논리 카메라 배율/중심을 덮어쓰지 않아 최대 확대·사용자 확대/이동을 보존한다. HUD는 확대하지 않는다.
- 살아 있는 적이0이고 다음 출현이400ms보다 멀거나 출현 완료일 때 마지막 적의 실제 down 신호로 강조한다. 연출 시계만400ms 동안0.25배다. 일시적으로 빈 출현 묶음·도주에는 적용하지 않는다. 마지막 웨이브는 전투를 즉시 종료/정지하고 정산 기록 시간을 고정한 뒤, 결과 화면 앞에서 연출만 최대400ms 유지한다. 효과 부모는 이때까지 지도에 두고 이후 복귀한다.
- 실제 옥좌 피해 경로에 붉은 가장자리500ms 펄스·기존 포포 경보음을 연결했다. 둘을1.25초로 함께 제한한다. 기존 오디오 카탈로그·SFX 버스·음량 설정을 사용하고 피치는1.0으로 고정해 게임 난수를 추가 소비하지 않는다.
- 보스/성기사·지정 특수 적은650ms 도착 후광과 화면 상단 이름을 표시한다. 화면 밖 출현도 이름으로 알리며800ms 중복 간격, 입력 차단/건너뛰기/등장 판정 지연은 없다.
- `reduce_combat_effects`에서 추가 줌·추가 프레임 고정·슬로모션을 끄고, 경고 최대 알파를.65→.22로 낮춘다. 표식 크기/밝기를 줄이고 기존0142 축소/감광을 따른다. 정지 중 시계와 종료 시 자원을 정리한다.
- 스토리·능력치·피해량·쿨다운·저장 형식·게임 난수 변경 없음.

## 4. 변경 파일

| 경로 | 변경 목적 |
|---|---|
| `scripts/combat/V131SkillPresentation.gd` / `.gd.uid` | 단계4 표시 전용 시계·표식·줌·경고·도착·마지막 적 |
| `scripts/game/ApprovedBattleController.gd` | 실제 성공 시전·피격·옥좌·출현·down·종료에 연결 |
| `scripts/combat/V130RMonsterSkills.gd` | 신규 몬스터 성공 시전 통지1줄 |
| `data/v131_skill_presentation.json` | 50개 스킬 조합·표식·특수 적 ID |
| `assets/sprites/effects/v131_stage4/presentation.png` / `.png.import` | 네이티브 투명 GPT4칸 아틀라스 |
| `assets/source/imagegen/v131_combat_feel_stage4/presentation_generated.png` | 무변경 생성 원본 |
| `assets/source/imagegen/v131_combat_feel_stage4/PROMPT.txt` | 실제 전송 프롬프트 |
| `assets/source/imagegen/v131_combat_feel_stage4/SOURCE.md` | 고정 필드·경로·전후 처리 |
| `assets/source/imagegen/v131_combat_feel_stage4/alpha_cleanup.json` | 알파 정리·해시 감사 |
| `tools/run_v131_stage4.py` | 직렬 격리·비교·검사·export·EXE·GIF 수집 |
| `tools/tests/V131SkillPresentationTest.gd` / `.tscn` |155개 직접 검사·종료 대기 측정 |
| `tools/tests/V131CombatFeelStage4Probe.gd` | 실제 DAY30 FPS와 별도 대표 장면 기록 |
| `docs/handoff/V131_COMBAT_FEEL_STAGE4_2026-10-20.md` / `CURRENT.md` | 통합 인계 |

## 5. 그래픽 및 오디오 자산

- 생성 모델: **GPT internal image generation**, 내장 `image_gen`, `transparent_background=true`로1회 생성.1254×1254 RGBA,627×627 네 칸: 바닥 원·차징·붉은 테두리·도착 후광.
- 원본/정확한 프롬프트/런타임/출처/전후 감사는 위 표의 실제 경로에 함께 보관한다. 별도 생성기·배경 제거·색/형태 보정·필터 보정은 사용하지 않았다.
- 원본 알파0~253, 완전 투명580,079px. 사용자10/20 15:39 허용에 따라 **1~8/255만0으로** 정리해430,292px 변경, 정리 후 완전 투명1,010,371px. RGB와8초과 알파는 바이트 동일, 리사이즈·크롭 없음. 실제 알파와 원본/런타임 SHA-256은 `alpha_cleanup.json`에 있다.
- 기존0142 원본·그림·SOURCE.md는 수정하지 않았다. 새 음원 생성 없이 `assets/audio/sfx/update4/contract_monsters/sfx_popo_alarm.ogg`를 재사용했다. 청취 취향과 최종 화면 취향은 사용자 확인 대기다.

## 6. 테스트 및 검수

모든 Godot/EXE는 직렬1개. APPDATA/LOCALAPPDATA는 `tmp/v131_feel/stage4/profiles/` 하위이며 `MAWANG_DISABLE_STEAM=1`이다. QA 저장은 기존 `tmp/v130r_b04/v13_final/checkpoints/`의 사본만 사용했다.

| 검증 | 결과 | 근거 |
|---|---|---|
| `python tools/run_v131_stage4.py test` | **155 PASS**, 오류/경고0 | `tmp/v131_feel/stage4/V131SkillPresentationTest.{log,json}` |
| `python tools/run_v131_stage4.py related` | **2,000 PASS**, 오류/경고0 | 공통 타격572·0142효과812·크기70·피드백23·음향43·교전244·명령236 |
| `python tools/run_v131_stage4.py timing --label before/after` | 각373 PASS·네 날짜 판정 시간/옥좌 HP/승패 동일 | `tmp/v131_feel/stage4/timing-comparison.json` |
| Windows Desktop release export 전/후 | 양쪽 exit0·오류/경고0 | `tmp/v131_feel/stage4/export-before.json`, `export-after.json` |
| 실제 EXE 전/후·Computer Use F6 재생 | 양쪽 부팅·실전 재생·별도 대표 장면·정상 종료 | `tmp/v131_feel/stage4/exe-before.json`, `exe-after.json` |
| DAY30 FPS | 전60.2376 / 후60.1623, p95 전17.146 / 후17.167ms, 실제 적 최대9·17종 | `tmp/v131_feel/stage4/fps-comparison.json` |
| Python 컴파일·알파 불변·Git 공백 | PASS | 실행기 py_compile, alpha_cleanup.json, git diff --check |
| `tools/ci/ValidateRepositoryPolicy.ps1 -BaseRef codex/v130-final -HeadRef codex/v131` | **PASS·출처 오류0**,242 final files/28 commits 검사. 최종 문서 커밋 뒤 같은 명령 재확인 | `tmp/v131_feel/stage4/repository-policy.log` |

### 타이밍

| DAY | 전/후 전투 기록 시간(초) | 차이 |
|---:|---:|---:|
| 1 |19.2333333333335 |0 |
| 10 |63.5999999999977 |0 |
| 20 |114.066666666661 |0 |
| 30 |173.35000000003 |0 |

시드130401,60Hz·1배, 날짜별 동일 입장 저장·AI/피해/상태/쿨다운을 썼다. 비교 도구의 fast actor는 **래스터/UI 배치만** 생략하며 제품 판정·이동·기존 히트스톱을 유지한다. 전체 캠페인 전수 검증은 아니다. 실제 일반 스킬 `wax_drip`는 단계4 연결 전/후 즉시 피해12·쿨다운8·다음 난수가 같았다.

추가 차징140ms는 표시 지연만 있으며 피해 판정 지연0ms다. 줌120ms·강타 표시 고정125ms·스킬 표시 고정140ms·시각 슬로400ms(0.25배). 최종 직접 검사에서 결과 대기 실측 **406.903ms**, 전투 시계는 고정됐다. 이전 중간 실행에서는450.142ms로 관측돼 프레임/타이머 양자화 변동이 있음을 함께 기록한다. 정산 화면 도달 벽시계만 늘며 능력/판정 시간을 늘리지 않는다.

### 실제 EXE 증거

- [적용 전 DAY30](../../tmp/v131_feel/stage4/before-day30.gif) / [적용 후 DAY30](../../tmp/v131_feel/stage4/after-day30.gif).
- [적용 전 대표 연출](../../tmp/v131_feel/stage4/before-showcase.gif) / [적용 후 대표 연출](../../tmp/v131_feel/stage4/after-showcase.gif).
- 실전 캡처60장·별도10초 무캡처 FPS 측정(전602/후601프레임) 뒤 대표 연출80장. 대표 GIF는20fps, 실전 GIF는 실제 캡처 간격을 반영하며 모두960×540 이하다. DAY30은 실제 자연 전투이며, 대표 연출은 같은 QA EXE에서 별도로 적/유닛을 고정한 시험 장면이다. 대표 장면을 자연 전투 FPS로 보고하지 않는다.
- 대표 장면0ms 실제 `quick_slash` 성공·500ms 강타 피드백·1150ms 실제 옥좌 피해 함수·1900ms 특수 적 표시·2700ms 실제 마지막 적 down·3300ms reduce를 분리했다. before/after 동일 시험 순서다.
- EXE 하드웨어: Windows/Vulkan Forward+, NVIDIA GeForce RTX3060Ti, 창900×506, 내부 캡처960×540. 다른 PC의 최소 사양 FPS 보증은 아니다.
- 직접 이미지 열람은 제한15장·최대960px 안에서 진행했다. 로그는 요약만 확인/보고했다. GIF·PNG·EXE·PCK·격리 프로젝트는 `tmp/` 전용이며 커밋하지 않는다.

### 수정·검사 중 기록

- 첫 실제 스킬 비교는 기존 공용 타격 전체 on/off와 음향 쿨다운까지 섞어 난수가 달랐다. **단계4 연결만** 비교하고 각 시험의 음향/스킬 준비 상태를 동일하게 맞춰 즉시 피해·쿨다운·난수 일치를 확인했다.
- 첫 비교 실행의 EXE용 자동 시작 스크립트가 타이밍 검사와 함께 시작해 상태 복원 검사를 실패시켰다. `--stage4-timing`으로 자동 시작만 끄고 격리 사본에서 직렬 재검사했다. 최종 전/후373개씩 통과했다.
- 마지막 적 연출 동안 효과 부모가 지도에 남도록 종료 정리 순서를 수정하고,155개 직접 검사와 최종 시간 비교를 다시 통과했다.
- 첫 root import는 기존 누락 UID의 캐시 복구 경고124건이었고 오류0이었다. 최종 root import는 오류/경고0이었다. 자동 생성 무관 UID126개를 정리하고 자체 UID3개를 보존했다.
- 대표 GIF의 정지 fixture에서 기존 피격 번쩍임이 길게 남는 촬영 문제를 발견해, fixture의 시각 시계를 진행하도록 수정했다. 양쪽 QA EXE를 다시 export·실행해 전125·후127검사와 최종 GIF를 수집했다. 제품 판정 코드는 변경하지 않았다.
- 첫 정책 검사는 새 SOURCE.md의 `Target version: 1.3.1`에 필요한 `v` 접두사가 없어 실패했다. `v1.3.1`로 정정한 메타데이터 전용 커밋이 `d4406f8b`이며, 실제 기능/테스트/그림은 검증한 `c89e4e5a`와 동일하다. 문서 갱신 PowerShell 파이프의 한국어 인코딩 손실도 문서 전용으로 정정했다.
- Computer Use의 `sharp` import는 도구 환경의 package.json 지원 문제로 실패했다. 실제 창이902×538임을 확인해 리사이즈 없이 도구 캡처를 직접 열람했다. 앱 검증에는 영향이 없다.

### 정책 CI용 최종 승인 필드

- Review task ID: NOT_REQUESTED
- Reviewed SHA: d4406f8b612dc4fdac9d7d39ce3ae7ece01dbc46
- Review range: f048a2b2c870b30c878d56ffab7061e1bb0cd9e5..d4406f8b612dc4fdac9d7d39ce3ae7ece01dbc46
- Remaining P1/P2: N/A
- Final review result: TARGETED_PASS

사용자가 요청한 단계4 회귀·성능·EXE 범위를 수행했다. 전체 회귀/전체 플레이/별도 전체 검수 에이전트는 NOT_REQUESTED다. 읽기 전용 조사 에이전트1명은 계획서 위치·기존 효과·스킬 ID·음원 경로만 조사했으며 파일/Godot/앱/이미지 작업은 하지 않았다.

## 7. 미해결 항목과 위험

- **사용자 확인 대기.** 줌 크기·붉은 펄스·시전 표식·경보 음량의 취향은 GIF/EXE로 확인한다.
- 즉시 스킬에 실제 예비 판정 시간을 추가하지 않았다. 그러므로 바닥/차징은 즉시 판정과 함께 시작하고 추가 효과만140ms 뒤 나온다. 장식용 원을 정확한 공격 영역으로 오인하지 않아야 한다. 실제 선행 시전 시간 도입은 별도 밸런스/타이밍 결정이다.
- 스킬 범위는 데이터/특화에 따라 바뀌므로 기존 대상 미리보기가 권위다. 일반 원형 표식으로 방어선 전체/비원형 범위를 새 판정처럼 표현하지 않았다.
- 마지막 적은 현재 생성된 적0·다음 출현 간격으로 판단한다. 별도 wave ID가 없는 기존 스케줄을 바꾸지 않았다.400ms 안에 다음 출현이 있으면 강조를 생략한다.
- 새 생성 원본1장과 조립본1장만 추가했다. 전체 캐릭터 재제작·단계5 최종 튜닝·장시간 부하·최소 사양·전체 해상도 검수는 이번 범위 밖이다.

## 8. 다음 작업 순서

1. 위 실제 EXE GIF와 원하면 `tmp/v131_feel/stage4/exe-after/MawangFeel.exe`의 사용자 확인. 기록 도구 없이 배포할 본편 패키지는 아니다.
2. 헤드가 확인 결과와 재제작 연결 상태에 따라 단계5 튜닝 범위를 정한다. 이번 세션에서 자동 진행하지 않는다.
3. 그림 변경 시 같은 출처/알파 정책과 관련 회귀를 유지한다. 밸런스·난이도·패키지·Steam·push·태그·main 작업은 하지 않는다.

## 9. 작업 트리 상태

- 시작 clean. 제품/자산/도구/직접 검사만 명시적으로 스테이징해 영어 로컬 커밋, 이후 본 인계/CURRENT만 별도 문서 커밋한다. 최종 SHA는 `git log -1`로 확인한다.
- 모든 사용자 저장 원본 불변. 테스트 저장·설정·성능 자료는 격리 프로필 전용이다.
- 제품17경로 커밋과 출처 버전 형식만 정정한 커밋 완료. 이후에는 종료 문서만 커밋했다. 무관 UID126개 정리·자체 UID3개 보존, 작업트리 clean·Godot/EXE 종료0개 확인. 원격 push 없음.

## 10. 종료 체크리스트

- [x] 스킬·강타/치명·마지막 적·옥좌·특수 적과 reduce 연결.
- [x] 원본·정확한 프롬프트·SOURCE.md·알파 전후 감사.
- [x] 직접155·관련2,000·전후 시간373개씩 검증.
- [x] 실제 EXE 전후·FPS·GIF 최종 수집.
- [x] 지정 정책 출처 오류0·영어 로컬 커밋·문서 갱신·clean·Godot0.
