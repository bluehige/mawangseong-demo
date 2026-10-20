# PIN / IMP / V131 redraw bible pilot

- Generation model: GPT internal image generation
- Generated date: 2026-10-20
- Target version: v1.3.1
- Source image path: assets/source/imagegen/v131_redraw/imp/bible-original.png
- Source image path: assets/source/imagegen/v131_redraw/imp/bible-first.png
- Source image path: assets/source/imagegen/v131_redraw/imp/attack-original.png
- Source image path: assets/source/imagegen/v131_redraw/imp/attack-assembled.png
- Runtime image path: N/A

## Purpose and status

사용자 확인 대기. 원작 정체성을유지한 캐릭터 바이블과SE 공격6프레임 가능성 시험. 런타임 미연결이며 기존 게임 자산을 대체하지 않았다. Runtime image path는 실제 파일이 없어 N/A로 기록한다. 현재 정책 검사기의 source-only 미지원은 상위 README와 인계에 명시한다.

## Prompts and calls

- Bible generation: `bible-prompt.txt`.
- Bible correction: `bible-revision-prompt.txt`. 첫 후보는 `bible-first.png`, 수정 결과는 `bible-original.png`. 가운데SE의 화면 오른쪽 방향과 피부의 낮은 채도를 요청했다. 수정은 GPT image_gen만 사용했다.
- Attack generation: `attack-prompt.txt`. 종당 한 번,6프레임 한 줄 전체 생성. 예비2·타격1·후딜3. 재생성·프레임 교체 없음.
- Every call: built-in `image_gen`, `transparent_background=true`. 외부 API·유료 생성 서비스·로컬 배경 제거 없음.
- Bible references: `tmp/v131_redraw/pilot/original-reference.png`(imp 행만 정체성), `color-comparison.png`(B 색감만), `common-guide.png`(규격·배경 팔레트만).
- Attack references: 이 폴더의바이블, `tmp/v131_redraw/pilot/six-cell-guide.png`, `common-guide.png`. 해당 바이블은 아직 사용자 승인 전이며 가능성 확인 줄에만 사용했다.
- Identity invariants: muted brick-red skin, two dark curved ringed horns, red swept forelock, golden slit eyes, large pointed ears, small red bat wings, thin spade-tipped red tail, dark muted violet robe with gold trim and diamond clasp, wooden staff in left hand topped with small orange flame; bare clawed feet; no sword.
- Size: SMALL; target height 152px in256px cell.
- Palette: #A65345 #633F3B #302F35 #514459 #8D744F #BD813E #C4B16E.

## Originals, alpha and assembly

GPT 출력PNG를 원본과 같은 바이트로 복사했으며 크기·알파·SHA256은 상위 `measurements.json`에 기록한다. 투명성은파일 확장자가 아닌 RGBA/alpha 최솟값0·실측최댓값(고브 바이블254, 나머지255)·실제투명픽셀 비율로 확인한다.

공격 조립본에만 미세알파1~8→0을 적용한다. RGB와나머지알파는 유지한다.6개 동일폭 열을 나누고 공통 세로영역·공통 배율로256×256 칸에 놓는다. 프레임별 크기·발 위치·색 보정, 누락부분 재그리기, 외부 배경제거 없음. 자세한변환과 정리픽셀 수는 `measurements.json`의 `imp.assembly`. 파생PNG는 원본에서 재현가능한 검토자료이며 런타임이 아니다.

`../../../../../tmp/v131_redraw/pilot/imp-bible.png`, `imp-attack.png`는960px 이하 검토 사본이며 커밋하지 않는다. 공통조립코드: `../assemble_pilot.py`. 정체성·색감·방향의최종 채택은 사용자 판단이다.

