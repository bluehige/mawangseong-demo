# V131 색 조화 A 강화 / 사용자 확인 대기

## 1. 메타데이터
- 작성일: 2026-10-20. 목표 버전: 1.3.1, 표시/manifest 변경 없음.
- 작업 브랜치/작업트리: `codex/v131`, `task-2/mawangseong-v131`.
- 시작 SHA: `97c1ce1a7f37ed5b3e714bba990e3e50ada480fa`.
- 마지막 제품·검증 SHA: `2b0e8f434ae59acafa6e4aefebb89344536d3a3f`. 이후에는 인계/CURRENT만 문서 커밋한다.
- 정책 비교 기준: `codex/v130-final` `f048a2b2c870b30c878d56ffab7061e1bb0cd9e5`.
- 시작 tuple: main `f048a2b2c870b30c878d56ffab7061e1bb0cd9e5`, origin/main `0ac9fdc7f1a5f3d2e8cc23ca2ec771873094c53b`, v1.2.5 `f757ffa9f9e962158f2123856c8568a3163ecb6c`.
- main/origin 불일치·원격 최신성 미확정. main 정책/CURRENT·0146a를 읽었다. fetch/push/main/태그/PR/Steam 조작 없음.
- WORKSTREAM_ID: `V131_COLOR_A_STRONG_20261020`. 영어 로컬 커밋만.
- 종료 시 로컬 main/origin/main은 모두 `d0e9436ff030ac2b3df330d0f4b9e6cdd0532b67`로 갱신돼 있었다. reflog는 `Synchronize main after PR #110 merge`와 `fetch origin: fast-forward`를 표시한다. 본 세션에서 실행한 동기화가 아니며 정책 AGENTS 차이는 없다. 지정 제품 브랜치/기준 SHA를 유지했고 원격을 직접 조회하지 않았다.

## 2. 이번 세션 목표
사용자 10/20 15:04 **A 강화** 결정에 따라 0146a B의 낮은 채도/밝기·깊은 그림자에 렌더 보정으로 접근한다. 원본 그림 보존·기본 ON·3언어 OFF 옵션·실제 EXE/4분할/DAY27/FPS까지 구현했다. 이전 A 기본 OFF/방식 선택 대기를 대체한다. B 후보 제품 연결·출시·전체 캠페인·다른 작업은 제외한다.

## 3. 완료한 작업
- 전 종 몸체에 환경색 곱, 채도 .63, 대비 1.08, 감마 1.06, 밝기 1.06, 하이라이트 압축 .28. 어두운 부분은 동굴/청록, 밝은 부분은 따뜻한 석재색 쪽으로 기울인다. 원래 그려진 명암을 살리며 새 노이즈/질감 이미지를 만들지 않았다.
- 지도 원화의 횃불 5곳을 기준으로 가까운 방향의 따뜻한 내부 림광(.25, 거리 감쇠). 기존 A의 추정 광원이며 물리적 차폐/법선 기반 조명은 아니다.
- 현재 원본 프레임 알파를 납작하게 투영한 발밑 그림자 농도 .26→.42. NE/아틀라스·좌우 방향을 유지한다.
- 상위10종의 채도/밝기 배수·팔레트 기울기를 데이터 한 곳에 모았다: 꼬깃, 모리, 수련생 용사, 녹녹, 숯불 정령, 파파, 푸딩, 두둠, 느릿, 장부 구속술사. 비교용 기존 약한 A도 유지한다.
- UI·데미지 숫자·별도 타격 VFX·0141 흰 플래시에 적용하지 않는다. OFF 시 원래 재질을 복원한다.
- **그래픽: 색 조화 / Graphics: Color harmony / 图形：色彩协调**, 켜기/끄기 3언어. 기본 ON, 즉시 미리보기·적용 저장·취소 복원·화면 항목 초기화 ON. 구 설정 키 누락 시 ON.
- 스토리/밸런스/판정·피해 계산·쿨다운 코드와 데이터·원본 스프라이트 변경0. 기존 `settings.cfg`에 표시 설정 키 하나만 추가, 캠페인 저장 스키마 변경0.

## 4. 변경 파일
| 경로 | 목적 |
|---|---|
| `data/v131_color_harmony.json` | 전역 강/약 A·상위10종 단일 표 |
| `scripts/combat/V131ColorHarmony.gd` | 설정 신호·종별 보정·현재 프레임/그림자 |
| `scripts/combat/v131_color_harmony.gdshader` | 환경 톤·감마·하이라이트·그림자 |
| `scripts/core/UISettings.gd` | 기본 ON·저장/로드·미리보기/취소/초기화 |
| `scripts/game/GameRoot.gd` | 3언어 그래픽 옵션 |
| `tools/tests/V131ColorHarmonyProbe.gd` | 새 기본값·기존 약한 A 재현 |
| `tools/tests/V131ColorAStrongProbe.gd` 및 `.gd.uid` | 57종·설정·EXE·GPU 비교 |
| `tools/tests/V131ColorAStrongTest.tscn` | 직접 검사 진입점 |
| `tools/run_v131_color_a_strong.py` | 직렬·격리 테스트/export/EXE/수집 |
| `tools/analyze_v131_color_a_strong.py` | 4분할·알파/색/플래시·DAY27 대조 |
| `docs/handoff/V131_COLOR_A_STRONG_2026-10-20.md` | 본 인계 |
| `docs/handoff/CURRENT.md` | 최신 결정/구현 진입점 |

## 5. 그래픽 및 오디오 자산
새 그림/이펙트/음원 생성 없음. image_gen 호출0·원본 PNG/import/기존 SOURCE.md 변경0. 새 이미지 자산이 없어 새 SOURCE.md/프롬프트도 없다. 아래 PNG는 렌더 캡처와 검수용 합본이며 게임 자산이 아니다. B는 기존 `tmp/v131_color/*-generated.png`를 격리 QA EXE에서만 읽으며 제품 연결/복사0.

- [4분할960×640](../../tmp/v131_color_a2/comparison.png): 좌상 원본, 우상 기존 약한 A, 좌하 강화 A, 우하 B 목표. 같은 위치/자세/프레임/카메라.
- [DAY27 강화 A960×540](../../tmp/v131_color_a2/day27-strong/scale-scene.png), [원본 대조](../../tmp/v131_color_a2/day27-original/scale-scene.png).
- [검토 모음](../../tmp/v131_color_a2/REVIEW.md), [측정 JSON](../../tmp/v131_color_a2/analysis.json).

## 6. 테스트 및 검수
근거 `tmp/v131_color_a2/`. `python tools/run_v131_color_a_strong.py <stage>` 사용. APPDATA/LOCALAPPDATA를 하위 profiles에 격리, `MAWANG_DISABLE_STEAM=1`, 캠페인 저장 비활성화. 사용자 세이브 수정0. Godot 직렬1/최종0.

| 검사 | 최종 결과 |
|---|---|
| `test` |3,014 PASS·오류/경고0. 57종 프레임/상태/복원/플래시·3언어 옵션 콜백·설정 저장/로드/취소/초기화 |
| `related` |크기70 + 공용 타격572 = 642 PASS·오류/경고0 |
| `timing` OFF/ON |각4 PASS, 둘 다 DAY1 19.2333333333335초·1,154틱·승리·성 HP1500 |
| `prepare` / `export` |Windows release 종료0·오류/경고0. 격리 QA 제품5경로와 작업트리 SHA256 일치 |
| 최종 실제 EXE / Computer Use |정지4방식974 PASS·한국어 실제 설정 행 확인·DAY27 OFF/ON 각3 PASS. 세 EXE 종료0·오류/경고0 |
| `python tools/analyze_v131_color_a_strong.py` |15종 실루엣100%·대표6종 주요색6/6·흰 플래시·DAY27 상태 동일 assertion PASS |
| Python 구문 / `git diff --check` |PASS |
| `tools/ci/ValidateRepositoryPolicy.ps1 -BaseRef codex/v130-final -HeadRef codex/v131` |PASS, 출처 오류0 (최초156 final files/16 commits, 후속 문서 커밋 재확인) |
| 전체 회귀/전체 플레이/별도 전체 검수 에이전트 |NOT_REQUESTED·미실행 |

실제 Windows EXE / Godot4.6.3 / Vulkan Forward+ / RTX3060Ti / 창900×506·논리1920×1080. 직접 열람 총8회·모두960px 이하(참조1·EXE/설정4·합본2·DAY27 EXE1). 소스 아틀라스 직접 열람0.

### 색과 종 구분성
0146a와 같은 몸체 사각형·배경 포함 화면 대리 지표(HSV 채도/밝기 %):

| 원본 | 기존 약한 A | 강화 A | B 목표 |
|---:|---:|---:|---:|
|55.792 / 42.307|50.212 / 38.998|47.539 / 35.802|45.748 / 36.464|

별도 투명 GPU 렌더는 대표6종+상위10종 중 중복 푸딩을 뺀15종이다. 실루엣 교집합/합집합(IoU) **15/15 모두100%**, 대표6종 최근접 원본 팔레트 **6/6**. 12색상+무채색 히스토그램의 Jensen–Shannon 거리×100으로 구한 최소 색분리 점수는 대표6종18.006→12.820, 전체15종 .529→1.946이다.

**제한:** 15종 최근접 원본 팔레트는13/15다. 녹녹/파파가 원본 장부 구속술사의 팔레트에 더 가까워졌다. 실루엣100%와 현재 종 간 최소 분리 상승을 함께 확인했으나 전종의 원본 색 분포 보존이나 사람의 인식 정확도 검증을 뜻하지 않는다. 취향/인식 최종 판단은 사용자 확인 대기다.

흰 플래시는 기존 독립 셰이더/스프라이트 그대로다. 겹친 완전 불투명 출력의99.948%가 RGB 모든 채널245 이상, 전후 합성값 최대차4/255. 반투명 가장자리의 바탕색 합성 때문에 RGB 완전 일치는 요구하지 않는다. 플래시에 색 조화 재질을 연결하지 않았다.

### FPS와 전투 상태
| 장면 | OFF | 강화 A ON |
|---|---:|---:|
| 정지6종 약3초 FPS |60.748|60.747|
| DAY27 2~20초 FPS |59.829|59.773|
| DAY27 p95 / 최대 ms |20.663 / 97.683|21.716 / 102.459|
| DAY27 최대 동시 적 |9|9|

DAY27 둘 다20.0000000000001초의 종/HP/maxHP/공격/방어/공격 간격/좌표가 정확히 일치한다. 양쪽100ms 안팎 단발 지연을 포함하므로 전 프레임60fps·최소사양 성능을 보장하지 않는다.

### QA 수정과 제한
초기 전체종 생성/프레임 교체/즉시 해제 GPU fixture에서 EXE 네이티브 종료 `3221226356`이2회 발생했다(GDScript 오류0). 엔진/드라이버 문제로 단정하지 않았다. 전수검사는 headless에서 지연 해제하고, 실화면 EXE는 비교 대상15종을 계속 유지하도록 분리했다. 이후 최종 정지/설정·DAY27 OFF·DAY27 ON 세 EXE가 정상 종료했다. 제품 전투 해제 동작 변경0. 초기 기록은 `native-initialization-failures.json`이다. 초기 설정 fixture 초기화/팝업 신호·테스트 프로필 이름도 최종 실행 전 수정했다.

문서 첫 저장 시 PowerShell 파이프에서 한글이 깨져, UTF-8 파일 작성 방식으로 본 인계/CURRENT 새 진입부/검토 모음을 바로잡았다. 이전 CURRENT 본문은 바이트 그대로 보존했다.

[CanvasItem 공식 근거](https://docs.godotengine.org/en/stable/tutorials/shaders/shader_reference/canvas_item_shader.html): 기존 COLOR의 modulate/텍스처 경로와 아틀라스 UV를 유지한다.

### 정책 CI용 필드
- Review task ID: NOT_REQUESTED
- Reviewed SHA: 2b0e8f434ae59acafa6e4aefebb89344536d3a3f
- Review range: f048a2b2c870b30c878d56ffab7061e1bb0cd9e5..2b0e8f434ae59acafa6e4aefebb89344536d3a3f
- Remaining P1/P2: N/A
- Final review result: TARGETED_PASS

## 7. 미해결 항목과 위험
사용자 취향 최종 승인 미완료. 15종 팔레트 대리 판별13/15와 짧은 성능 표본의 제한은 위와 같다. 전57종 모든 자세를 사람 눈으로 확대 검수하거나 전체 캠페인을 수행하지 않았다. 기존 B 외형 보존 실패/제품 미연결 상태는 그대로다. 공개 배포 승인 아님.

## 8. 다음 작업 순서
1. 4분할 강화 A와 DAY27 혼전 화면의 사용자 확인 대기.
2. 강도/기울기 조정 요청 시 단일 데이터 표와 관련 확인만 반복한다.
3. 0142 이후·0135/0136/0137·Steam·push·태그·main 자동 진행 금지.

## 9. 작업 트리 상태
시작 clean. 제품/QA11파일 영어 로컬 커밋 `2b0e8f434ae59acafa6e4aefebb89344536d3a3f`, 인계/CURRENT 후속 문서 커밋만. tmp 캡처/EXE/PCK/프로필/로그 미커밋. export가 assets junction에 만든 비관련 `surface.gdshader.uid` 한 개만 명시적으로 정리했다. 원래 그래픽·다른 작업트리·기존 B 출처 파일 보존.

## 10. 종료 체크리스트
- [x] 강화 A·상위10종·기본 ON·3언어 옵션
- [x] 직접/관련·상태/시간·EXE·4분할·DAY27·FPS·플래시 확인
- [x] 원본/출처 보존·정책 PASS·검증 SHA·CURRENT 기록
- [x] 로컬 영어 커밋·전체 검수 NOT_REQUESTED·원격/Steam/사용자 세이브 변경0
- [ ] 사용자 화면 취향 확인
