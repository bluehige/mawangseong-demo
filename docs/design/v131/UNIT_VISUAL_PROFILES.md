# 유닛 시각 프로필과 새 스프라이트 연결

`data/unit_visual_profiles.json`의 `units.<종ID>`가 전투 표시의 선언값이다.
현재 57종은 그림과 전투 수치를 바꾸지 않고 이관했다. 프레임 번호는 모두 **0부터** 센다.
프로필이 없거나 미등록 승급 그림이면 기존 규칙으로 처리한다.

| 필드 | 의미 |
|---|---|
| `source_path` | 종 데이터에서 받은 그림 경로. 미등록 승급 그림의 오인 방지 |
| `display_height` | 월드 좌표 표시 높이. 기존 `96 × 등급배율 × 1.4`, 최대192 유지 |
| `hp_offset` | 머리 기준 HP·이름 묶음의 화면 px 오프셋. 기본 `[0,-6]` |
| `name_offset` | HP 묶음 안의 이름표 위치. 기존 `[3,-22]` |
| `base_name_offset` | 구 Unit 단독 화면의 머리 기준 이름 위치. 기존 `[-100,-32]` |
| `directions.SE/NE.sheet` | 방향별 시트. 좌우는 뒤집기로 처리 |
| `grid` | `columns`, `rows`, `cell_size:[가로,세로]`. 새 시트는192 또는256 권장 |
| `pivot` | 셀 안의 발 기준점(px). 기본 칸 아래24px 등 직접 지정 |
| `body_height/body_width` | 선언한 본체 높이/너비. 투명 여백에 영향받지 않음 |
| `animations.<slot>` | `frames`, `fps`, `loop`. 프레임 목록은 행 우선 셀 번호 또는 개별 PNG 경로 |
| `attack.strike_frame/projectile_frame` | 애니 목록 안의 타격/발사 위치. 발사 없음은 null |
| `attack.frame_seconds` | 선택적인 프레임별 시간. 없으면 `1/fps` |
| `attack.phases` | 예비·타격·후딜 목록을 기록하는 제작용 메타데이터 |

슬롯: idle, move, attack, skill, hit, death, vanish, down. hit가 없으면 기존 피격 변형을,
death/vanish가 없으면 down을 유지한다. 회복형 아군의 down이 없으면 death 그림을 사용하지만
아군을 영구 사망 처리하지 않는다. vanish는 선택이며 사망 그림 뒤에 표시된다.
그림 슬롯의 재생은 판정·보상·피해·쿨다운 상태를 바꾸지 않는다.

예제: `tools/tests/fixtures/unit_visual_redraw_example.json`의 가상 종. SE·NE 각각
idle4/move6/attack6(예비2·타격1·후딜3)/skill6/hit2/death4, 256칸을 선언한다.
직접 검사는192칸도 메모리 안의 합성 텍스처로 읽는다. 예제는 게임 종에 등록되지 않는다.

기존 압축 시트의 `frame_geometry`에는 원래 region/margin, 프레임별 bounds/pivot/outline과
이미지 바이트 해시를 고정했다. 새 시트는 이 필드 없이 공통 pivot·본체 크기만 선언해도 된다.
기존 종은 애니 프레임마다 바뀌던 발 기준과 크기를 그대로 보존한다.
`legacy_pose`는 기존 절차적 흔들림을 보존한다. 프레임별 `head_coverage`는 기존 HP 위치의
선형 보간 결과를 보존하는 사전 선언 커버리지(width/height/zlib 압축 base64)다.
프로필 경로에서는 텍스처 알파를 읽지 않으며, 선언된 커버리지를 화면에 투영한다.
크기·발 기준·외곽선도 선언값만 사용한다. 새 시트는 `head_coverage` 없이 선언된 본체 위쪽을
머리 기준으로 사용한다. 텍스처 알파 경계 추출은 프로필 없는 종의 하위 호환에만 남는다.
정확한 구형 HP 위치를 보존하는 커버리지 때문에 현 이관 파일은 약22.3MB다.
신규 재제작 프로필은 공통 pivot·본체 크기를 선언하므로 이 호환 자료가 필요 없다.

이관 재현: `python tools/run_v131_stage3.py inventory`로 지정 시작 SHA의 격리 렌더러에서
자료를 추출하고, `migrate`로 JSON을 쓴다. 표시 높이는 원래 배율 계산의64비트 소수점
표현을 보존한다. 프로필 작성 후에는 `test`와 관련 검사·실제 EXE 확인이 필요하다.

타격 엔진은 공격 프로필의 프레임 시간과 타격 위치를 읽는다. 이번 기존57종은 모두
160ms 접촉·420ms 공격 창, 핀 투사체120ms 도착을 유지한다. 향후 재제작에서 타격 위치나
시간을 바꾸면 별도로 측정해야 한다. `projectile_frame`은 제작/검수 선언이며 현재 투사체를
별도로 다시 발사하는 트리거가 아니다(중복 발사를 만들지 않는다).

## 새 시트 검수

```powershell
python tools/sprite_sheet_qa.py <sheet.png> --profile <one-direction.json> --output tmp/sprite-qa
# 허용된 미세 알파 정리: 원본 보존, 별도 alpha-cleaned.png와 전후 해시/통계
python tools/sprite_sheet_qa.py <sheet.png> --profile <one-direction.json> --output tmp/sprite-qa-clean --clean-alpha 8
```

표(Markdown), 원시 JSON, 최대960px 접촉 시트를 만든다. 높이 편차는 불투명 본체(alpha≥128)의
`(최대-최소)/최대`, 발 흔들림은 선언 pivot과의 차이(px), 팔레트 거리는 알파 가중 최근접
RGB 유클리드 거리(0~441.67)다. 기준색은 `palette:[[r,g,b],...]`로 준다. 없으면 N/A다.
점프·넉백은 `foot_exempt_frames`에 애니 내 번호를 기록한다. 높이 idle/move4%, attack12%,
발3px를 검토 기준으로 표시한다. 테두리 잡음은 셀 테두리의 저알파 픽셀 수와 본체에서
1px 이상 떨어진 저알파 후보 수를 함께 보고한다. 발광과 연기는 오탐 가능하다.
칸 경계에 닿으면 넘침 의심이며, 이미 잘린 그림의 밖 픽셀 존재까지 증명할 수 없다.
타격 포즈의 그림상 적합성과 캐릭터 정체성은 사람 검토가 필요하다.

알파 정리는1~32 임계값만 허용하고 `0<alpha≤임계값`을0으로 쓴다. RGB·나머지 알파는
그대로 보존한다. 원본 덮어쓰기·재채색·형태 수정·필터 보정은 하지 않는다.
임계값은 파일럿에서 선택하며 기존 게임 그림에는 이번에 적용하지 않았다.

## 출처 생성

```powershell
python tools/write_imagegen_source.py --source assets/source/imagegen/<asset>/original.png --prompt assets/source/imagegen/<asset>/PROMPT.txt --runtime assets/sprites/<asset>.png --output assets/source/imagegen/<asset>/SOURCE.md --version v1.3.1 --date 2026-10-20 --processing "Actual assembly steps" --write
```

여러 경로는 인자를 반복한다. 실제 생성 날짜를 입력해야 한다. 기본은 미리보기이며
기존 SOURCE.md는 덮어쓰지 않는다. `--cleanup-audit <report.json>`이면 전후 알파 처리 통계와
해시를 SOURCE.md에 포함한다. 실제 파일·출처 중복·경로를 확인하고, 임시 Git 저장소에서
수정하지 않은 실제 정책 검사기를 실행한 뒤에만 출력한다. 제품 Git index/ref는 변경하지 않는다.
최종 커밋 이후 본 저장소의 지정 범위 정책 검사도 실행해야 한다.
