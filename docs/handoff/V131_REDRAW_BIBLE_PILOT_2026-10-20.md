# V131 캐릭터 바이블 파일럿 / 0147a / 2026-10-20

**사용자 확인 대기.** 바이블3종·SE 공격 원본 한 줄3종·원작 대비1장과 간이 측정표를 준비했다. 보관 무결성은 TARGETED_PASS, 고정6칸 분할 가능성은3종 모두FAIL, 전체 상태는 **partial**이다. 런타임 채택·전체 애니 제작·연결 완료가 아니다.

## 1. 메타데이터

- 작성일: 2026-10-20 KST
- 목표 버전: 1.3.1 / 0147a. project·manifest·태그 버전 변경 없음.
- WORKSTREAM_ID: V131_REDRAW_BIBLE_PILOT_0147A
- 작업 브랜치: `codex/v131-art`
- 작업트리: `C:/Users/blueh/Documents/Codex/2026-10-11/task-2/mawangseong-v131-art`
- 기준 브랜치 및 SHA: `codex/v131`, `5e3906d9e6ae8701ff81d4e4de2436eb837d788b`
- 마지막 아트·검증 커밋 SHA: `76990108fd6c38f4f6d406368ee01ee8d9944b8a`. 이후 커밋은 docs/handoff만 변경한다. 종료 문서 커밋의 정확한SHA는 이 브랜치의 git log로 확인한다.
- 아트 추가 커밋: `5b08aeb530881d8ccb4e3a48e83f98779940c1cd`; 출처 문서 끝 빈줄 정리: `76990108`.
- 원격 푸시 여부: 없음. fetch·원격 조회·PR·merge·태그·Release·Steam 없음.
- 시작 tuple: main/origin/main 모두 `d0e9436ff030ac2b3df330d0f4b9e6cdd0532b67`; v1.2.5 `f757ffa9f9e962158f2123856c8568a3163ecb6c`. 원격 서버 최신성은 직접 조회하지 않아 미확정.
- main의 정책·CURRENT를 읽었다. 실제 작업 범위와 분기점은 최신 사용자 지시가 우선한다. 기존 v131의 혼합 변경은 가져오거나 수정하지 않았다.

## 2. 이번 세션 목표

사용자 2026-10-20 15:45 결정에 따라 고브(goblin/mon_core_gob)·핀(imp)·다리 트롤(bridge_troll)의 원작 정체성을 유지한3방향 바이블과 공격 가능성 시험을 만든다.

계획서 `C:/Users/blueh/Desktop/진행중인프로젝트/_orchestra/plans/FUTURE_SPRITE_REDRAW_PLAN.md`를 가장 먼저 읽었고, 특히1장의432후보 실패·기존 윤곽의 픽셀 일치 강요 금지와4장의 바이블·256칸·한 줄 생성·네이티브 알파를 적용했다. 공격 줄은 바이블 승인 전 가능한지 보는 시험으로만 생성했다. 사용자 요청이 이 제한된 시험을 명시적으로 허용한다.

범위 제외: Godot/게임 실행, 런타임 assets/sprites·scripts·data·씬 변경, 0143 병행 작업, 전체 애니메이션, 0147b 연결, 전투 검증, push·출시. 사용자 원본·세이브·다른 작업트리 수정 없음.

## 3. 완료한 작업

- 공통 기준: 256×256칸, 발 기준점(128,232), 아래24px, 머리 위 최소24px. 고브·핀 소형152px / 트롤 대형208px; 중형 가이드176px도 제공했다.
- 배경 팔레트: 동굴 #22232C, 바닥 #39323A, 청록 물 #023B4B, 석재 #555A5E, 도로 #86655D, 횃불 난색 참고 #9D7C5B.
- 참조: 0146a 인계와 원래 v131의 tmp/v131_color/gif-reference.png·comparison.png B. 이 두 임시 파일은 읽기만 하고 새 작업트리에 축소 참고 사본을 만들었다.
- 원작 확인: DataRegistry의 quarter_final 선택, 종별 SE/NE 시트 첫 칸과 기존 초상. 원작 참고판은 그림을 새로 그리지 않고 크롭·배치했다.
- 바이블: 정면·SE·NE3방향,7색 견본, 특징 목록, 크기 등급. 고브의 목수건·모히칸·단검, 핀의 뿔·날개·꼬리·로브·지팡이, 트롤의 돌 피부·이끼·앞치마·통행판을 유지했다.
- 핀 첫 바이블은 가운데SE가 왼쪽으로 읽히고 피부가 너무 밝아 GPT image_gen으로1회 수정했다. 첫 후보도 보존했다. 생성 이미지의 작은 견본 글자 오기는 README의 정확한7색 텍스트를 기준으로 한다.
- SE 공격: 각 종1호출, 예비2/타격1/후딜3, 한 줄 전체 생성. 재생성·프레임 교체·개별 크기/발 맞춤은 하지 않았다.
- 코드·게임 데이터·스토리·밸런스·저장·UI 변경0. source 폴더의 보조 Python은 참고판·가이드·기존 출력 조립·측정·무결성 확인만 한다.

## 4. 변경 파일과 헤드 전달 경로

모든 아래 경로는 **새 art 작업트리 기준**이다.

| 경로 | 목적 | 상태 |
|---|---|---|
| `assets/source/imagegen/v131_redraw/{goblin,imp,bridge_troll}/bible-original.png` | 바이블3종 GPT 원본 | 사용자 확인 대기 |
| `.../imp/bible-first.png` | 핀 첫 미채택 후보 | 보존 |
| `.../{species}/attack-original.png` | GPT 공격 한 줄 원본3종 | 가능성 시험·미채택 |
| `.../{species}/attack-assembled.png` | 1536×256 등분 조립 시험 | 분할FAIL·연결 금지 |
| `.../{species}/SOURCE.md`, `*prompt.txt` | 출처·정확한 프롬프트·후처리 | 기록 완료 |
| `.../README.md`, `generation-calls.json` | 규격·특징·7호출 이력 | 완료 |
| `.../measurements.json`, `.csv`, `verification.json` | 18칸 측정·해시·무결성 | 완료·품질FAIL 별도 명시 |
| `.../prepare_reference.py`, `assemble_pilot.py`, `verify_pilot.py` | 재현용 작업 보조 코드 | Godot 사용 없음 |
| `docs/handoff/V131_REDRAW_BIBLE_PILOT_2026-10-20.md` | 본 인계 | 완료 |
| `docs/handoff/CURRENT.md` | art 작업트리 진입점 | 본 작업만 추가 |

### 필수 사용자 검토본7장 — tmp, 커밋하지 않음

- [고브 바이블](../../tmp/v131_redraw/pilot/goblin-bible.png)
- [핀 바이블](../../tmp/v131_redraw/pilot/imp-bible.png)
- [트롤 바이블](../../tmp/v131_redraw/pilot/bridge_troll-bible.png)
- [고브 공격 원본 한 줄](../../tmp/v131_redraw/pilot/goblin-attack.png)
- [핀 공격 원본 한 줄](../../tmp/v131_redraw/pilot/imp-attack.png)
- [트롤 공격 원본 한 줄](../../tmp/v131_redraw/pilot/bridge_troll-attack.png)
- [원작 대비 비교](../../tmp/v131_redraw/pilot/original-vs-pilot.png)

추가 전달: [공통 가이드](../../tmp/v131_redraw/pilot/common-guide.png), [공격 원본3줄 검토판](../../tmp/v131_redraw/pilot/attack-original-review.png), [등분 잘림 확인판](../../tmp/v131_redraw/pilot/attack-review.png). 최종 비교판960×900, 바이블960×640 또는960×540, 공격 원본 사본960×320. 직접 열람13회, 모두 최대변960px 이하. 더 이상의 직접 이미지 열람은 하지 않았다.

## 5. GPT 생성과 후처리

- GPT 내부 image_gen만 총7호출: 바이블3 + 핀 바이블 수정1 + 공격3. 모든 호출 `transparent_background=true`.
- 원본 출력 크기: 고브 바이블1536×1024, 핀·트롤 바이블1672×941; 공격3줄2172×724. 사용자 지시의 열람 상한은 축소 사본에 적용했다.
-7개 GPT 출력 전부 원본 바이트 그대로 복사·SHA256 일치. 원본 및 프롬프트를 assets/source/imagegen/v131_redraw에 보관했다.
- RGBA 실제 알파 확인: 고브 바이블0~254, 나머지0~255. 고브 알파 최대254도 정상적인 거의 불투명한 출력으로 인정하며 수정하지 않았다. 투명 픽셀 비율·해시는 verification.json에 기록했다.
- 허용한 미세 알파 정리만 공격 조립 시험에 적용: alpha1~8→0. 고브44,721 / 핀52,042 / 트롤44,302픽셀. 원본과 필수 사용자 한 줄 검토본은 정리하지 않았다.
- 조립: 알파 정리 후 완전히 투명한 위아래 여백만 잘라 동일6열·공통배율·공통세로오프셋 적용. 프레임별 위치/크기/색 보정 없음. 실제 변환은 measurements.json의 assembly.
- 로컬 배경 제거·재채색·새 캐릭터 코드 그리기·외부 생성기0. 가이드 선·색 견본 작업 보조물과 검토판 배치만 코드로 만들었다.

## 6. 측정·검증 결과

높이는 alpha>127 전체 실루엣(무기·소품 포함), 편차=(최대−최소)/평균. 발은 중앙50% 폭의 최하단 불투명 픽셀이라는 대리값이다. 실제 발과 같다는 보장은 없고, 등분선에 걸린 소품이 있어 이 값만으로 성공 판정하지 않는다.

| 종 | 높이 편차(안≤12%) | 발 흔들림(안≤3px) | 원본 분할 경계 점유합 | 조립 최종 칸 경계 점유 | 3px 이하 섬 | 반투명9~127 비율 |
|---|---:|---:|---:|---:|---:|---:|
| 고브 | 8.955% | 3px |396px / FAIL|0px|0|4.057~4.563%|
| 핀 | 5.442% | 2px |648px / FAIL|0px|1개·2px|4.427~5.590%|
| 트롤 | 5.509% | 3px |759px / FAIL|0px|0|2.297~2.634%|

**칸 밖 넘침0은 확인하지 못했다.** 원본 등분선에18칸 전부 불투명 픽셀이 있고, 등분하면 이웃 프레임의 단검·지팡이·꼬리·통행판 조각이 섞인다. 표의 경계 점유합은 각 칸 좌우 선의 픽셀 수이며 내부선 양측을 중복 집계한다. 실제 칸 밖 면적을 복원한 값이 아니다. 조립 최종 칸의 경계0은 패딩 효과일 뿐 정상 분할의 증거가 아니다. 코드로 조각을 지우거나 프레임을 개별 수선하지 않았다.

원본 한 줄에는6포즈가 보인다. 고브는 예비·타격·회복 변화가 읽힌다. 핀은 예비F2의 지팡이 손/위치 일관성, F3~4 타격·후딜 구분을 추가 확인해야 한다. 트롤의 통행판 밀기는 유지되지만 예비·타격의 동작 차가 작아 확장 제작 전 강화 여부를 결정해야 한다. 프레임의 단계 이름은 요청한 의미 부여이며 엔진 타격 프로필이나 실제 피해 검증이 아니다.

| 검수 | 결과 | 근거 |
|---|---|---|
| prepare_reference.py | PASS | 원작·B참조·공통 가이드 생성 |
| assemble_pilot.py | 실행 성공; 고정격자3종FAIL 검출 | measurements.json / csv |
| verify_pilot.py | 보관 무결성PASS | 원본7해시, 네이티브 알파10PNG, 단일 출처 소유10PNG,18프레임, 필수 검토본7장 |
| git diff --check 기준..HEAD | 최종 PASS | 최초 SOURCE 끝 빈줄3건 수정 후 재검증 |
| Repository policy | 실행 FAIL / exit1: source-only Runtime image path N/A 미지원 | 아래 정책 제약 |
| Godot·게임·빌드·UI/실플레이 | NOT_RUN / 사용자 금지 | 실행하지 않음 |
| 전체 회귀·전체 캠페인·별도 전체검수 | NOT_REQUESTED | 실행하지 않음 |

첫 검증의 alpha.max==255 가정은 고브 바이블254 때문에 실패했다. 실제 네이티브 투명성을 재확인하고 250이상으로 검증 조건만 정정했다. 이미지를 불투명화하지 않았다.

### 출처 정책 제약

SOURCE.md3개에 Generation model / Generated date / Target version / Source image path / Runtime image path 필드를 전부 작성했다. PNG10개는 실제 존재하는 Source image path에 정확히1회씩 연결했다. **Runtime image path: N/A**는 이번 미연결 범위의 사실이다.

현행 tools/ci/ValidateRepositoryPolicy.ps1:411 부근은 실제 런타임 경로를 요구하고 source-only를 지원하지 않는다. 허위 런타임 파일을 만들거나 기존 런타임의 소유권을 주장하지 않았다. 정책 파일은 수정하지 않았으며 병합 가능/정책PASS로 보고하지 않는다. 이는 사용자 요청대로 보관한 로컬 후보이다.

### 정책 필드 — 보관 무결성에만 유효

- Review task ID: NOT_REQUESTED
- Reviewed SHA: 76990108fd6c38f4f6d406368ee01ee8d9944b8a
- Review range: 5e3906d9e6ae8701ff81d4e4de2436eb837d788b..76990108fd6c38f4f6d406368ee01ee8d9944b8a
- Remaining P1/P2: N/A
- Final review result: TARGETED_PASS

이 표적 판정은 요청 산출물의 보관·알파·원본·출처 단일성 검증에 한정한다. 공격 품질·고정 격자·저장소 정책은FAIL/보류이며 전체 요청은partial다. 이 기록은 사용자 취향 승인·게임 연결 승인·PR 병합 승인이 아니다.

## 7. 미해결 항목과 위험

1. 사용자: 바이블의 정체성·색감·정면/SE/NE 방향·상대 크기를 확인해야 한다. 여전히 밝게 느껴지는 고브 피부와 핀 불꽃도 취향 확인 대상이다.
2. 헤드: 동일6열 경계를 지키지 못한 생성 줄을0147b에서 어떻게 다룰지 결정해야 한다. 이번의 잘린 등분 시험 시트를 런타임으로 가져가면 안 된다.
3. 잡음 합격선은 미확정이다. 임시 측정은 작은 연결성분/반투명 비율이며, 의도된 불꽃·이끼도 포함할 수 있다.
4. source-only 정책 처리는 헤드가 별도 범위로 결정한다. 이번 세션은 정책 변경·허위 런타임 추가를 하지 않는다.
5. Godot 실행을 금지했으므로 실제 렌더·애니 속도·전투 타격 시점·피해·성능은 검사하지 않았다.

## 8. 다음 작업 순서

1. **사용자 확인 대기**: 필수 검토본7장/원작 비교와 공격 한 줄3종을 헤드가 제시한다.
2. 바이블 승인 후에만 헤드가0147b를 별도 투입한다. 원작 정체성·색 견본·칸 규격과 이번 경계 실패를 함께 전달한다.
3. 고정6칸의 생성/조립 방식을 해결하고 관련 검사를 통과한 뒤 애니 전체 제작·연결을 검토한다. 이번 요청 범위를 넘어 자동 재생성·런타임 연결하지 않는다.
4. 정책 지원·병합·배포·push는 별도 범위다.

## 9. 작업 트리 상태

시작 clean, 아트 커밋28파일. 모든 추적 변경은 source/imagegen/v131_redraw와 docs/handoff뿐이다. tmp의 필수7장·참고·측정 검토판은 로컬에만 보관하고 커밋하지 않는다. 다른 v131 작업트리의 기존 혼합 변경은 보존했다. 스태시·브랜치 전환·원격 조작 없음. 종료 문서 직전 git status는 clean이었다. 실제 정책 결과와 최종 확인은 아래 종료 기록에 남긴다.

## 10. 종료 체크리스트

- [x] 계획서1·4장, main 정책·CURRENT,0146a 참조 확인
- [x] 별도 worktree/브랜치, 원작 정체성3종, 공통 가이드
- [x] 바이블3종 + 공격 원본 줄3종 + 원작 비교1장, 검토본960px 이하
- [x] GPT 네이티브 알파·원본·프롬프트·SOURCE, 원본 바이트 보존
- [x]18칸 간이 측정, 등분 실패와 제한 명시
- [x] Godot·런타임·push 금지 준수
- [x] 로컬 영어 아트 커밋·인계·CURRENT 갱신
- [ ] 고정6칸 분할 합격
- [ ] source-only 정책 호환
- [ ] 사용자 바이블 승인 /0147b
## 11. 실제 종료 검증

- 인계 최초 커밋: `0d2a75a2`. 이후 본 인계의 실제 검사 결과만 추가한다.
- `tools/ci/ValidateRepositoryPolicy.ps1 -BaseRef 5e3906d9e6ae8701ff81d4e4de2436eb837d788b -HeadRef codex/v131-art`: **FAIL / exit1**. 실제 오류 `image source and runtime path fields are required: assets/source/imagegen/v131_redraw/bridge_troll/SOURCE.md`, 검사기411행. 정책을 우회하지 않았다. 다른 두 종도 같은N/A 구조다.
- 아트 최종 SHA 이후 `verify_pilot.py` 재실행: 보관 무결성·알파·원본7해시·출처10이미지PASS, 고정격자·정책FAIL을 별도 표기. verification.json의 결과 바이트 변화 없음.
- `git diff --check 5e3906d9...HEAD`: PASS. 추적 변경30파일은 source/imagegen/v131_redraw 28파일 + docs/handoff 2파일뿐이다. tmp/·런타임·scripts/·data/ 변경 또는 빌드 파일 추가 없음.
- `git status --short --branch`: `## codex/v131-art`, 미커밋 추적 변경 없음. 이후 이 종료 기록만 영어 로컬 문서 커밋한다. tmp 검토본은 ignore 상태로 남긴다.
- 직접 이미지 열람은 총13회/모두960px 이하에서 종료. 추가 이미지 열람·Godot·게임·push·원격 조회0.
- 현재 마지막 아트/검증 SHA는 `76990108fd6c38f4f6d406368ee01ee8d9944b8a`로 고정되어 있다. 최종 문서 커밋은 `git log -1`로 식별하며 이번 후보를 정책 통과 또는 런타임 완성으로 해석하지 않는다.

**사용자 확인 대기.**
