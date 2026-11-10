# V131 타격감 단계2 — 0142 / 사용자 확인 대기

## 1. 메타데이터

- 작성일: 2026-10-20 KST. 목표 버전: 1.3.1, 표시 버전/manifest 변경 없음.
- WORKSTREAM_ID: `V131_COMBAT_FEEL_STAGE2_0142`.
- 브랜치/작업트리: `codex/v131`, `task-2/mawangseong-v131`.
- 세션 시작 SHA: `5e3906d9e6ae8701ff81d4e4de2436eb837d788b`.
- 기준 브랜치/SHA: `codex/v130-final`, `f048a2b2c870b30c878d56ffab7061e1bb0cd9e5`.
- 마지막 제품·도구·검증 커밋: `8aeedd12d985d739c09f527d42ec0543bd329e8d`. 이후 변경은 본 인계/CURRENT만이다. 마지막 문서 커밋은 `git log -1`로 식별한다.
- 시작/종료 local main와 origin/main: 모두 `d0e9436ff030ac2b3df330d0f4b9e6cdd0532b67`. v1.2.5 `f757ffa9f9e962158f2123856c8568a3163ecb6c` 유지. 원격 직접 조회/fetch 없이 최신성은 미확정이다.
- main 정책/CURRENT, 지정 계획서, 0141 인계, 최신 강화 A 인계를 읽었다. 계획서의 과거 B 결정은 이번 사용자의 **1.4배·강화 A** 지시로 대체한다.
- 영어 로컬 커밋만. push/PR/태그/main/Steam/사용자 세이브 수정 0.

## 2. 이번 세션 목표

네이티브 투명 GPT 시트 약10종, 무기군/재질/결과의 단일 연결표, 핀 투사체 꼬리, 적 사망과 회복형 아군 다운 구분, 풀링/동시 상한/접근성 축소, 실제 Windows EXE 혼전 전후 GIF와 접촉 시트까지 구현·검증한다. 0143 모션 보강, 0144 결정타, 밸런스/난이도/패키지/출시는 제외한다.

## 3. 완료한 작업

- GPT 내부 image_gen **10회**, 모두 `transparent_background=true`. 베기·둔기·할퀴기/물기·마법탄 피격·화염·빙결·독/산성·일반/큰 강타 스파크·착지/밀림 먼지·사망 연기, 각각 2×2의 **4프레임**, 총40프레임이다.
- 강화 A의 어두운 청록·따뜻한 석재 배경에 맞춘 저채도 외곽/따뜻한 밝은 타격 중심. 1.4배 유닛의 실제 표시 높이를 기준으로 스케일을 계산한다. 금속의 작은 스파크와 강타의 큰 스파크는 같은 전용 원화 시트를 서로 다른 크기로 재생한다.
- `data/v131_combat_effects.json` 한 곳에서 시트·수명·크기·CombatAudioProfile family·종별 원소·재질·강타/막힘/사망·투사체 꼬리·축소값을 연결한다. 실제 새 얼음 공격/판정은 만들지 않았다. 빙결 시트는 명시적인 ice/frost/freeze 접촉 분류에 연결돼 있고 직접 검사와 실제 EXE 부하 장면에서 렌더했다.
- 스프라이트48개와 시트별 SpriteFrames를 전투 시작에 한 번 준비해 재사용한다. 프레임은 전투의 일시정지/배속 시계를 따른다. 접촉마다 노드/프레임/트윈을 생성하지 않는다. 투사체 몸체도 풀을 사용하고 꼬리 방출기는12개로 제한한다. 재사용 식별자로 예전 투사체 꼬리가 새 효과를 따라가는 것을 차단한다.
- 풀이 가득 차면 그림만 생략하며 원래 **120ms 도착 콜백**은 유지한다. 기존 피해/쿨다운/타격160ms/지역 정지/이동·길찾기 좌표/게임 난수는 바꾸지 않는다.
- 적은 기존 down 시트의1·2프레임을 각100ms 보여준 뒤 연기를 재생하고350ms 동안 표시 몸체만 페이드한다. 전투 불능/보상/승패 처리는 원래 시점 그대로다. 몬스터는 먼지와 별도 다운 톤으로 몸체를 남겨 회복 둥지 복귀형임을 구분하며 영구 사망 연기를 재생하지 않는다. 새 회복·부활 판정은 없다.
- 밀림/강타/쓰러짐에 먼지, 핀의 기존120ms 투사체에 생성 화염과 꼬리를 연결했다. `reduce_combat_effects`는 크기65%, 밝기 기여(알파)55%로 축소한다.
- 스토리/능력치/밸런스/세이브/오디오 자산 변경 없음. 기존1.4배·강화 A 그대로다.

## 4. 변경 파일

제품·검증52경로와 종료 문서2경로다. 정확한52경로는 `git show --format= --name-only 8aeedd12`로 확인한다.

| 경로 | 목적 |
|---|---|
| `scripts/game/ApprovedBattleController.gd` | 공용 접촉/투사체/사망/전투 종료 연결 |
| `scripts/combat/V131CombatEffects.gd`, `.gd.uid` | 고정 풀·프레임·꼬리·사망 시계 |
| `data/v131_combat_effects.json` | 단일 연결표 |
| `assets/sprites/effects/v131_stage2/` | 최종 PNG10개와 import10개 |
| `assets/source/imagegen/v131_combat_effects_stage2/` | 원본10개·정확한 프롬프트10개·SOURCE.md |
| `tools/prepare_v131_stage2_assets.py` | 알파 검사·최적화·출처·접촉 시트 |
| `tools/run_v131_stage2.py` | 직렬·격리 검사/QA export/GIF |
| `tools/tests/V131CombatEffectsTest.gd`, `.gd.uid`, `.tscn` | 직접812검사 |
| `tools/tests/V131CombatFeelStage2Probe.gd`, `.gd.uid` | 실제 EXE/FPS/48개 부하/축소/사망 검사 |
| `docs/handoff/V131_COMBAT_FEEL_STAGE2_2026-10-20.md` | 본 인계 |
| `docs/handoff/CURRENT.md` | 최신 작업 진입점 |

## 5. 그래픽 및 오디오 자산

- 생성 모델: **GPT internal image generation**, 외부 서비스/API/배경 제거0.
- [SOURCE.md와20개 정확한 이미지 path 필드](../../assets/source/imagegen/v131_combat_effects_stage2/SOURCE.md). 각 `<id>_generated.png`에 대응하는 `<id>_PROMPT.txt`가 실제 호출 프롬프트다.
- ID: `slash`, `blunt`, `claw_bite`, `magic`, `fire`, `ice`, `poison`, `spark`, `dust`, `smoke`.
- 원본 RGBA 바이트 보존, 원본 합계12,898,568bytes. 모든 원본의 실제 알파 최소0, 최대240 이상, 완전 투명 픽셀43.5~77.5%. 화염 최대 알파254도 유효한 네이티브 투명 결과로 채택했으며255로 보정하지 않았다.
- 런타임은 시트 전체를 Lanczos로512×512에 축소/PNG 최적화만 했다(합계2,228,253bytes). 각256×256 셀을 잘라4프레임으로 읽는다. 재채색·합성 그림·로컬 배경 제거·알파 교체 없음.
- [접촉 시트960×800](../../tmp/v131_feel/stage2/contact-sheet.png), [알파/프레임/원본 해시](../../tmp/v131_feel/stage2/asset-audit.json).
- QA 접촉 시트의 배경/이름표는 검토용이며 런타임 그림이 아니다. PNG/GIF/EXE/격리 프로필은 tmp에만 두고 커밋하지 않았다.

## 6. 테스트 및 검수

| 검사 | 최종 결과 | 근거 |
|---|---|---|
| `python tools/prepare_v131_stage2_assets.py` | 네이티브 알파10/10·유효40프레임·출처20경로 | `tmp/v131_feel/stage2/asset-audit.json` |
| `python tools/run_v131_stage2.py test` | **812 PASS**, 오류/경고0. 57종×재질/결과, 실제 타격/풀48상한/재사용/난수·HP·좌표·쿨다운 보존/도착 콜백/프레임 수명/사망/축소 | `V131CombatEffectsTest.{log,json}` |
| `related` 및 필요한 `--check` 재실행 | 공용타격572 + 크기70 + 접촉23 + 음향43 = **708 PASS**, 최종 오류/경고0 | `V131CombatFeelTest`, `v131_scale-related`, `ContactFeedbackSyncTest`, `CombatAudioProfileTest` 로그/JSON |
| Windows release export 전/후 | 각 종료0·오류/경고0. QA 제품3경로와 작업트리 바이트 일치 | `export-{before,after}.json` |
| 실제 EXE / Computer Use | 각각 F6로 재생, 준비/추가검사 전124·후127 PASS, 각 정상 종료0·오류/경고0 | `exe-{before,after}.json`, 격리 프로필 `visual-checks.json` |
| 실제 혼전 GIF | 각60프레임960×540, 실제 캡처 시각을 GIF 간격에 반영 | [전](../../tmp/v131_feel/stage2/before.gif) / [후](../../tmp/v131_feel/stage2/after.gif) |
| 실제 EXE 추가 장면 | 48개 부하·크기/밝기 축소·down2프레임·적 페이드/아군 몸체 유지 PASS | [사망/다운](../../tmp/v131_feel/stage2/death-and-down.png), `effect-stress.json`, `visual-checks.json` |
| Python 구문·`git diff --check` | PASS | `py_compile` 및 Git 검사 |
| 정책 | `tools/ci/ValidateRepositoryPolicy.ps1 -BaseRef codex/v130-final -HeadRef codex/v131` **PASS·출처 오류0**, 최초 종료 문서 커밋에서208 final files/20 commits 검사 | `tmp/v131_feel/stage2/policy.log` |
| 전체 회귀/전체 플레이/별도 전체 검수 | **NOT_REQUESTED**, 미실행 | 관련 범위만 실행 |

### 실제 FPS

RTX3060Ti / Vulkan Forward+ / 내부1920×1080 / 창900×506, 카메라 중심 `(1304.125,1318.937)`·배율1.05로 전후 동일. 보관된 QA DAY30 진입 복사본·시드130401·배속1, 원래 AI/수치로42초까지 준비한 뒤 자연 전투를 재생했다. GIF3초와 별도로 캡처/PNG 압축 없는10초를 측정했다.

| 항목 | 전 | 후 |
|---|---:|---:|
| 평균 FPS |60.155|60.185|
| p95 프레임 ms |17.426|17.315|
| 프레임 표본 |601|602|
| 최대 생존 적/관측 종 |9/17|9/17|
| 새 효과 최대 동시/누락 |해당없음|19/0|

후속 **48개 효과 전용10초 부하 장면**은 전투를 멈춘 별도 합성 부하이며 평균60.177 FPS·p95 17.144ms·602표본이다. 자연 전투 수치와 섞지 않는다. 모든10종이 실제 EXE에서 렌더됐고, 풀48상한/재사용과 무누락을 확인했다. 최종 재사용1,416회. 짧은 두 표본으로 모든 날/해상도/장비의60FPS를 보장하지 않는다.

### 검사 중 수정 및 일시 실패

- 첫 직접 검사에서 QA 변수의 추론 타입 오류1건을 명시적 int로 수정했다. 테스트의 잘못된 피해 메서드명도 기존 `receive_damage`로 맞췄다. 최종812 PASS다.
- 크기 검사의 `v131_scale` 격리 경로 가드를 새 도구가 처음 만족하지 않아 시작 전1항목에서 중단됐다. 실행 프로필 이름을 고쳐70 PASS다. 사용자 프로필은 쓰지 않았다.
- 접촉 검사23항목은 첫 실행도 통과했으나 종료 때 ObjectDB/8 resources 오류가 관측됐다. 변경 전 복사본 비교에서는 ObjectDB 경고1, 현재 상세 로그 재실행과 최종 일반 재실행은 모두0이었다. 종료 자원 경고의 간헐 재현 가능성은 남기며 제품/기존 접촉 검사는 이 때문에 수정하지 않았다.
- 후 QA export 첫 시도는 인계받은 테스트 기반에 `check` 함수가 없어 컴파일 전에 중단됐다. QA에만 검사 함수를 추가하고 최종 export/EXE를 재실행했다.
- root import 때 기존 UID 재생성 경고123건. 생성된 관련 없는 untracked UID124개만 정리하고 신규3개는 보존했다. 최종 export/실행은 경고0이다.

### 정책 CI용 최종 승인 필드

- Review task ID: NOT_REQUESTED
- Reviewed SHA: 8aeedd12d985d739c09f527d42ec0543bd329e8d
- Review range: f048a2b2c870b30c878d56ffab7061e1bb0cd9e5..8aeedd12d985d739c09f527d42ec0543bd329e8d
- Remaining P1/P2: N/A
- Final review result: TARGETED_PASS

## 7. 미해결 항목과 위험

- 색·크기·강타의 주관적인 타격감은 **사용자 확인 대기**다. GIF는256색 양자화이므로 원래 EXE 색과 완전히 같지 않다.
- 전투 종료 시에는 기존 결과 화면 전환을 우선하고 풀/잔여 연출을 정리한다. 마지막 처치의 별도 결정타/전환 연출은0144 범위다.
- 빙결 전용 새 유닛/스킬은 추가하지 않았다. 기존 게임의 공격 원소를 임의로 얼음으로 바꾸지 않는다.
- 전체 캠페인/모든 해상도/모든 사망 조합 검수와 밸런스 조정은 하지 않았다. 실제 FPS 한계는 위 표본 범위다.
- 첫 접촉 검사에서 관측한 간헐 종료 자원 경고는 최종 재현되지 않았다. 재발하면 `contact-verbose.log` 방식으로 독립 조사한다.

## 8. 다음 작업 순서

1. [전후 GIF](../../tmp/v131_feel/stage2/after.gif)와 [접촉 시트](../../tmp/v131_feel/stage2/contact-sheet.png)의 색·크기·가독성을 사용자가 확인한다. **사용자 확인 대기.**
2. 헤드가 승인한 경우에만0143a/b 모션 또는0144/0145를 별도 투입한다. 자동 진행하지 않는다.
3. 0135 밸런스/0136 난이도/0137 패키지/Steam은 미실행·자동 진행 금지다.

## 9. 작업 트리 상태

- 시작 clean, 기존 변경 없음. 제품52경로는 영어 로컬 커밋 `8aeedd12`에 고정했다.
- 본 인계/CURRENT 최초 문서 커밋 `dfbbe72e`, 정책 PASS 기록 후속 문서 커밋은 `git log -1`로 식별한다. 최초 문서 커밋 후 clean/Godot0 확인. 이후 제품 변경 없음. push/fetch/PR/태그/main 조작 없음.
- 사용자 세이브를 읽거나 수정하지 않았고 모든 APPDATA/LOCALAPPDATA는 `tmp/v131_feel/stage2/profiles/` 하위다. `MAWANG_DISABLE_STEAM=1` 유지.
- 산출물: `tmp/v131_feel/stage2/`의 두 GIF·접촉 시트·원시JSON·로그·QA EXE/복사본. 원본 생성 도구 경로는 `generated.json`에 보관하고 원본 자체/프롬프트는 저장소에 복사해 커밋했다.
- 직접 이미지 열람6회(Computer Use4·접촉 시트1·사망 캡처1), 모두 최대960px. Godot/EXE는 직렬1개, 종료0개다.

## 10. 종료 체크리스트

- [x] 10종/40프레임·공용 연결표·꼬리·사망/다운·고정 풀·축소 설정
- [x] 관련1,520검사·실제 EXE 전후·GIF·자연 전투/48효과 FPS
- [x] 원본/프롬프트/SOURCE20개 path 필드·런타임 연결
- [x] 제품 검증 SHA와 NOT_REQUESTED/TARGETED_PASS 기록
- [x] CURRENT 갱신·영어 로컬 커밋·사용자 확인 대기
- [x] 전체 검수/공개 조작/Steam/사용자 저장 수정 없음
