# V131 전투 타격감 단계0 인계 — 0140

## 1. 메타데이터

- 작성일: 2026-10-20 KST
- 목표 버전: 1.3.1 최우선 단계0, WORKSTREAM_ID `V131_COMBAT_FEEL_0140`
- 브랜치/작업트리: `codex/v131` / `C:/Users/blueh/Documents/Codex/2026-10-11/task-2/mawangseong-v131`
- 지정 기준: `codex/v130-final` / `f048a2b2c870b30c878d56ffab7061e1bb0cd9e5`
- 마지막 제품·검증 커밋: `3825a030426fae39b1f032ad1c090e491e994c9c`. 이후 커밋은 이 인계·진단표·CURRENT 등 `docs/handoff/`만 포함한다. 최종 문서 커밋은 `git log -1`로 식별한다.
- 원격 push/fetch/PR/태그/main/Steam 조작: 모두0. 로컬 main 부재, origin/main 최신성 미확정. 사용자 지정 기준에서만 진행했다.
- 보존: v131-patch의0135잔여, mawangseong-v130-final, Steam-1.3.0-Ready, 기존 action 혼합 작업트리, 사용자 세이브를 수정하지 않았다.

## 2. 목표와 완료 조건

계획서를 먼저 읽고 24종 몬스터·적 전 종류의 실제 기본 공격 계약을 진단, 참고작 방향을 바탕으로 수치 제안, 고브와 모험가1종만 시제품화, 실제 EXE의 같은 전투 장면 전후 증거·FPS 확보가 범위다. 다음0141~0145/0135/0136/0137은 **사용자 확인 후 헤드 투입**이며 자동 진행하지 않았다.

완료물: [진단·사양표](V131_COMBAT_FEEL_AUDIT_2026-10-20.md), [57행 CSV](V131_COMBAT_FEEL_AUDIT_2026-10-20.csv), 플래그로 분리한 시제품, 전후 GIF/각12장PNG, 실측 JSON. **단계0 TARGETED_PASS · 사용자 확인 대기.**

## 3. 완료 내용

- 런타임 병합 후 몬스터24·적33종 전수 조회. 모두 기본 공격4프레임/400ms·행동420ms, down2프레임/285.7ms. 실제 타격 프레임 메타데이터는 없으며 고브·탐험가만 그림 F3를 직접 판독했다. 나머지 그림 타격 위치는 미판독으로 명시했다.
- 계획의 '예비·내딛기/VFX 없음' 추정을 정정했다. 기존 움직임·색 피격·무기/재질 음향·일반 VFX는 이미 있으나, 근접 피해는 F1에 들어가고 연출 정점218.4ms와 어긋난다. 기존 VFX는 전체 시트보다 수명이 짧다.
- `mon_core_gob`의 goblin과 explorer(탐험가, 일반 모험가로 선택) **상호 기본 근접 공격**만160ms F3로 지연. 예비→타격→회복, -3→+10px내딛기,70ms양자지역정지,흰색45ms래스터오버레이,180ms±16%찌그러짐·7px밀림복귀,새접촉시트1종,숫자팝. 소리는 기존 무기군3변형+body층을 같은 접촉에 재사용한다.
- 피해 계산식·공격력/방어력·사거리·기본 공격주기 값·충돌좌표·세이브 형식·스토리 변경0. 지역 정지와 판정 지연 때문에 실제 전투시간·상호 처치순서는 달라질 수 있으며 밸런스 불변을 선언하지 않는다.
- 다른 종과의 접촉은 기존 즉시 경로. `combat_feel_prototype=false`로 취소/해제 가능. reduce_combat_effects면 흰색숨김·찌그러짐±7%·접촉크기65%. 새 설정/화면 버전/출시 패키지 변경0.

## 4. 변경 파일

| 경로 | 목적 |
|---|---|
| `scripts/game/CombatSceneController.gd` | 기존 즉시 근접 처리 본문을 보존하며 지연 훅 분리 |
| `scripts/game/ApprovedBattleController.gd` | 정확한 두 대상 플래그·지연 접촉·숫자팝·새 VFX 연결 |
| `scripts/units/ApprovedBattleUnit.gd` | 양자 지역 정지·표시 이동/변형 조립 |
| `scripts/combat/V131CombatFeel.gd` | 프레임/정지/복귀·래스터 오버레이·시트 조립 |
| `scripts/combat/V131CombatFeel.gd.uid` | Godot 리소스 식별자 |
| `assets/sprites/effects/v131_combat_feel_atlas.png` | GPT 원본과 바이트 동일한 런타임 시트 |
| `assets/sprites/effects/v131_combat_feel_atlas.png.import` | 시트 가져오기 설정 |
| `assets/source/imagegen/v131_combat_feel/generated_atlas.png` | 생성 원본 |
| `assets/source/imagegen/v131_combat_feel/SOURCE.md` | 프롬프트·출처·네이티브 알파·미채택 기록 |
| `data/v131_combat_feel_atlas.json` | 원본 셀 영역·정렬용 알파 경계,픽셀변경0 |
| `tools/run_v131_combat_feel.py` | 직렬 실행·프로필 격리·전후 사본·export/launch |
| `tools/tests/V131CombatFeelAudit.gd` | 57종 런타임 시트 조회 |
| `tools/tests/V131CombatFeelAudit.gd.uid` | 리소스 식별자 |
| `tools/tests/V131CombatFeelAudit.tscn` | 전수 조회 진입점 |
| `tools/tests/V131CombatFeelProbe.gd` | 실제 EXE 비교용 임시 autoload/통제된 전투 |
| `tools/tests/V131CombatFeelProbe.gd.uid` | 리소스 식별자 |
| `tools/tests/V131CombatFeelTest.gd` | 실제 컨트롤러 경로 직접26검사 |
| `tools/tests/V131CombatFeelTest.gd.uid` | 리소스 식별자 |
| `tools/tests/V131CombatFeelTest.tscn` | 직접 검사 진입점 |
| `docs/handoff/V131_COMBAT_FEEL_AUDIT_2026-10-20.md` | 24+33전수표·경로추적·수치사양·제한 |
| `docs/handoff/V131_COMBAT_FEEL_AUDIT_2026-10-20.csv` | 전체 ID/자산경로/프레임·음향 원자료 |
| `docs/handoff/V131_COMBAT_FEEL_HANDOFF_2026-10-20.md` | 이 세션 인계 |
| `docs/handoff/CURRENT.md` | 단계0 진입점·사용자 확인 경계 |

## 5. 그래픽·오디오

GPT 내부 image_gen만 사용, transparent_background=true. 네이티브 RGBA1774×887·알파0~255·완전투명1,231,703픽셀 확인. 원본/런타임 SHA256 `5d8fb8e31d02435d79ce678a1b2ebd6158f03fa3811a903cd63d79d4cddd11a3` 동일. 코드 그림·셰이더·색/알파 필터·배경제거0. AtlasTexture 영역과 위치·크기·프레임만 조립했다. 첫 잡음 후보는 미채택/tmp만 보관, 채택 시트도 잔여 가장자리 잡음·포즈 일치에 사용자 판단이 필요하다. [전체 출처](../../assets/source/imagegen/v131_combat_feel/SOURCE.md).

음원 변경0. 접촉 타이밍과 재생 경로를 코드/이벤트로 확인했으며 사람의 주관적 청취 검수는 하지 않았다. GIF는 무음이다.

## 6. 검증과 실제 EXE 증거

| 명령/방법 | 결과 | 근거 (`tmp/v131_feel/`) |
|---|---|---|
| `python tools/run_v131_combat_feel.py audit` |24+33=57행,오류0 |`audit.json`, `audit-rows.json` |
| `python tools/run_v131_combat_feel.py test` |26검사 PASS,오류0/경고0 |`test.json` |
| `python tools/run_v131_combat_feel.py related` |접촉23·음향프로필43·재생라우팅9=75검사 PASS |`ContactFeedbackSyncTest.*`, `CombatAudioProfileTest.*`, `CombatAudioDirectorRoutingTest.*` |
| `prepare/export --label before/after` |전후 Windows release EXE export 성공,오류0/경고0 |`export-before.json`, `export-after.json` |
| `launch --label before/after --manual --auto-close`, Computer Use F6 |실제 EXE 정상 실행·전투 재생·종료0,오류0/경고0 |`exe-before.json`, `exe-after.json` |
| 캡처시각·동일수치·소스 대조 |각12장,간격95.7~104.4ms. 전후 수치 동일. 제품4스크립트는 줄바꿈 정규화 후 최종 소스와 EXE QA 사본 동일 |`comparison.json`, `before-result.json`, `after-result.json` |
| `git diff --check` / 의도한 파일 명시 스테이징 |PASS. 자동 생성 import/uid는 이 새 작업트리에서 만든 것만 정리 |Git 로컬 커밋 |
| 전체 회귀/전체 플레이/별도 전체 검수 |NOT_REQUESTED/미실행 |이번 요청 범위 밖 |

전후 같은 DAY1 맵·같은 기본 수치의 두 유닛을 실제 제품 컨트롤러/렌더러/사운드로 실행했다. **QA 사본만** 웨이브/AI 예약을 멈추고 시작 위치·공격 호출을 통제했다. 따뜻한 재생 후 HP를 각자의 실제 max_hp로 되돌리는 것은 이 격리 샘플의 재현 절차다. 자연스러운 웨이브 전체 플레이나 밸런스 실측이 아니다. 창900×506/viewport1920×1080,증거PNG960×540. APPDATA/LOCALAPPDATA는 `tmp/v131_feel/profiles/`로 격리하고 MAWANG_DISABLE_STEAM=1.

| 실측 항목 | 변경 전 | 변경 후 |
|---|---:|---:|
| 평균 FPS |59.9954 |59.9979 |
| 표본 프레임수 |288 |295 |
| 평균 프레임 ms |16.6680 |16.6672 |
| p95 프레임 ms |17.025 |20.820 |
| 최대 프레임 ms |21.371 |21.373 |
| 첫 고브 접촉 지연/그림 인덱스 |0.29ms /0(F1) |169.86ms /2(F3) |
| 첫 탐험가 접촉 지연/그림 인덱스 |0.27ms /0(F1) |173.35ms /2(F3) |
| 고브/탐험가 실제 피해 |15 /4 |15 /4 |
| 고브 HP·공격·방어·주기 |140·16·4·0.9 |동일 |
| 탐험가 HP·공격·방어·주기 |90·10·2·1.1 |동일 |

FPS는 약5초·두 유닛의 짧은 측정이며 전후 약60으로 비슷하다. p95는 후자가 약3.8ms 커져 성능 개선이나 밀집60fps 보증으로 확대하지 않는다. 물리 틱 때문에 명목160ms 접촉이 EXE에서는 약170~173ms다.

증거 절대 경로:

- 전 GIF: `C:/Users/blueh/Documents/Codex/2026-10-11/task-2/mawangseong-v131/tmp/v131_feel/before.gif`
- 후 GIF: `C:/Users/blueh/Documents/Codex/2026-10-11/task-2/mawangseong-v131/tmp/v131_feel/after.gif`
- 원래 PNG: `tmp/v131_feel/before/before_00.png`~`before_11.png`, `after/after_00.png`~`after_11.png`. 각12장/명목100ms. 재현 프로필 안의 PNG는 같은 이미지의 저장 위치다.
- 직접 확인한 대표: `tmp/v131_feel/review-6frames.png` (900×550,위 변경 전/아래 변경 후,각119~120/220/820ms). 네이티브 EXE 화면4회·참고2장·시트후보2장·합본6프레임을 보수적으로 합쳐 직접 열람14개/모두960px이하.
- 실제 QA EXE/PCK: `tmp/v131_feel/exe-before/`, `exe-after/`. 개인 프로필을 쓰지 않도록 EXE 더블클릭 대신 저장소에서 `python tools/run_v131_combat_feel.py launch --label after --manual --auto-close`로 실행하고 F6.
- PATH에서 ffmpeg를 찾지 못해 Pillow로 GIF 생성. PNG 압축이 간격을 늘린 최초 캡처는 폐기/덮어쓰고 메모리 수집 후 저장하는 방식으로 다시 측정했다. 최종 JSON과 GIF는 수정된 시각 기록만 사용한다.

### 정책 필드

- Review task ID: NOT_REQUESTED
- Reviewed SHA: 3825a030426fae39b1f032ad1c090e491e994c9c
- Review range: f048a2b2c870b30c878d56ffab7061e1bb0cd9e5..3825a030426fae39b1f032ad1c090e491e994c9c
- Remaining P1/P2: N/A
- Final review result: TARGETED_PASS

## 7. 제한·위험

흰색 래스터는 참고 포즈2개이므로 모든 공격/NE방향의 정확한 마스크가 아니다. 전체57종의 시각 타격 위치·전용 스킬·사망 개선은 미완료이며 단계0의 전수표에는 그 한계를 표시했다. 새 원화·무게감의 취향 승인,밀집 성능,배속/지원효과 조합,자연 전투시간/처치 순서 변화는 다음 단계다. 공용화나 출시 검수 PASS가 아니다.

## 8. 다음 순서

1. 사용자: before.gif/after.gif에서 타격감·흰색 실루엣·숫자 크기를 확인한다.
2. 헤드: 사용자 확인 후0141 공용 타격 시스템 투입 여부·수치 조정을 결정한다. 범위는 `scripts/combat/`, `scripts/units/`, 컨트롤러와 직접 검사다.
3. 이후0142 자산→0143 몬스터별 판독/보강→0144 결정타→0145 튜닝, 그 뒤0135/0136/0137. 이번 세션에서 진행하지 않는다.

**사용자 확인 대기.**

## 9. 작업트리·산출물

기준에서 새로 만든 깨끗한 작업트리만 수정했다. 기존 다른 작업트리 변경은 혼합하지 않았다. 임포트로 생성된 이 작업트리의 비대상 메타데이터는 제거/기준 바이트 복원했으며, Git 줄바꿈 차이는 LF로 정규화했다. 제품 커밋19경로,후속 문서4경로. tmp/빌드/PNG/GIF/EXE/PCK는 커밋하지 않는다. 영어 로컬 커밋만,원격 조치0. 마지막 문서 커밋 후 `git status --short --branch`와 Godot/게임0개를 확인한다.

## 10. 종료 체크리스트

- [x] 진단57종·사양·두 유닛 시제품·실제 EXE 전후 증거
- [x] 직접/접촉/음향101검사 PASS·관련 범위만 검증
- [x] GPT 출처·알파·코드 그림/필터 금지 준수 기록
- [x] 검증 SHA와 범위·전체 검수 미요청 명시
- [x] CURRENT 갱신·로컬 커밋만·다음 사용자 확인 경계
