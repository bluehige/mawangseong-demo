# V131 푸딩 채도 조정 / 사용자 확인 대기

## 1. 메타데이터

- 작성일: 2026-10-21 KST. 목표 버전: 1.3.1. 공개 버전 변경 없음.
- WORKSTREAM_ID: V131_PUDDING_SATURATION_20261021.
- 브랜치·작업트리: codex/v131 · worktrees/v131 한 곳.
- 시작 SHA: 9e4ca93b4378e994ffb97155a1081e5dd481dd04.
- 구현·검증 SHA: d29d280b347a8f77531672b9f10839993fd309a9. 이후 변경은 docs/handoff 문서뿐이다.
- main/origin/main 로컬 기록: d0e9436ff030ac2b3df330d0f4b9e6cdd0532b67. main:AGENTS/CURRENT 확인. 실제 merge base: f048a2b2c870b30c878d56ffab7061e1bb0cd9e5.
- 원격 조회/fetch/push/PR/main 변경/태그/Release/Steam: 없음. 서버 최신성 미확정.

## 2. 목표와 승인

사용자 10/21 08:42 “푸딩채도 조금만 낮추자”. 이번 건에 한해 README의 색 필터 금지에 명시 예외를 적용한다. 대상은 푸딩(slime) 재제작 시트의 런타임 표시뿐이며 모리 등 다른 유닛에는 적용하지 않는다.
목표 중앙 채도 61~64%, 주변 대비 +14~17%p. H(색상)·V(명도)·알파·외곽선 보존, S(채도)만 일정 비율 감소.

## 3. 구현

redraw_profiles.slime.saturation=0.87 한 필드만 추가했다. 개별 표시 셰이더와 기존 전장 색조 셰이더의 마지막 단계에 동일한 HSV S 연산을 연결해 색조 옵션 ON/OFF를 모두 지원한다. 기존 색조 셰이더가 개별 재질을 교체하므로 두 경로가 필요하다.
같은 종의 전투 중 몸체 교체 시에도 현재 프로필을 다시 읽어 원작·승급 아트에 계수가 남지 않게 한다.
연산은 max(rgb)+(rgb-max(rgb))*0.87이며 최대 채널 V와 채널 간 비율 H를 유지한다. 알파·UV·좌표·외곽선·프레임·스탯·공격 시계는 변경하지 않는다. 원작 복귀 프로필에는 계수가 없다.

## 4. 변경 파일

- data/unit_visual_profiles.json
- scripts/units/ApprovedBattleUnit.gd
- scripts/units/profile_saturation.gdshader 및 .uid
- scripts/combat/V131ColorHarmony.gd
- scripts/combat/v131_color_harmony.gdshader
- tools/tests/V131RedrawPilotTest.gd
- 본 인계, V131_REDRAW_CONNECT_2026-10-21.md 11절, CURRENT.md

## 5. 자산과 실제 EXE 결과

이미지 생성·PNG 변경·파생본·SOURCE.md 변경 없음. 원본 보존. 푸딩/모리 양방향 PNG 4개를 시작 HEAD 바이트·SHA256과 대조했다. JSON은 푸딩 계수 한 필드 외 전체 동일하다.
0147d와 같은 실제 Windows release EXE·지도·카메라·idle SE F0, 원본 alpha≥224 투영 및 화면 V≥0.15 조건으로 tools/measure_v131_redraw_colors.py를 사용했다. 전후 모두 재제작 57종 enabled=true다.

- 푸딩 중앙 S: 72.059% → 62.617%, 목표 통과.
- 주변 중앙 S: 47.041% → 47.041%, 차이 +25.018 → +15.576%p.
- 모리 중앙 S: 62.087% 불변. 모리 전후 화면 전체 픽셀 동일.
- 고브·핀·트롤 중앙 S·p90·표본 수 불변.
- [전](../../tmp/v131_redraw/final/pudding_sat/before.png) / [후](../../tmp/v131_redraw/final/pudding_sat/after.png): 각 960×540, 직접 열람 완료.
- 전후 color-metrics.json·color-samples.json: tmp/v131_redraw/final/pudding_sat/before/ 및 after/.
- comparison.json, protected-assets.json, hsv-alpha-preservation.json도 같은 폴더에 보존.

셰이더 연산 검사는 SE/NE 전체 1,039,712 가시 픽셀에서 V 오차 0, S 비율 오차 <1e-12, 채널 순서·알파·형상 보존을 확인했다. 화면 RGB 측정은 축소 보간·반투명 합성·8비트 반올림을 포함하므로 H/V 픽셀 완전 동일을 주장하지 않는다. 투영 표본의 H 차이 중앙 0.283도/p99 8도, V 차이 중앙 0/최대 6단계이며 원본/셰이더 H/V 보존과 구분한다. V≥0.15 경계에서 푸딩 표본 1개 차이가 있다(7,699→7,698).

## 6. 검증

- Windows release export 전후: exit0, 오류/경고0.
- 최종 실제 EXE 푸딩·모리 및 기준 EXE 전후 4회: 모두 exit0, 오류/경고0.
- V131RedrawPilotTest: 11,637 PASS, 오류/경고0. 57종·양방향·전체 동작, 푸딩/모리 색조 ON/OFF·원작 복귀·동일 종 몸체 교체 포함.
- V131CombatEffectsTest: 816 PASS, 오류/경고0.
- JSON 변경 격리·PNG 해시·HSV/알파/형상 검사: PASS.
- git diff --check: PASS.
- 전체 회귀·전체 수동 플레이·별도 전체 검수: NOT_REQUESTED.
- 저장소 정책 게이트: main 기준 PASS/exit0, 최종 2,862파일·108커밋 검사.

### 정책 필드

- Review task ID: NOT_REQUESTED
- Reviewed SHA: d29d280b347a8f77531672b9f10839993fd309a9
- Review range: f048a2b2c870b30c878d56ffab7061e1bb0cd9e5..d29d280b347a8f77531672b9f10839993fd309a9
- Remaining P1/P2: N/A
- Final review result: TARGETED_PASS

## 7. 실패 시도와 제한

최초 개별 재질만 적용한 EXE는 전장 색조 재질에 덮여 수치가 그대로였다. 해당 결과는 attempts/initial-material-overwritten/after/에 미채택 보존했다. 이후 전장 최종 단계에 연결해 최종 EXE를 다시 export·촬영했다.
효과 검사 첫 실행은 격리 경로 이름에 필수 v131_feel 문자열이 없어 검사를 시작하지 못했다. v131_feel-CombatEffectsTest 격리 경로로 재실행해 816 PASS했다. 첫 로그도 보존했다.
정책 첫 실행도 새 인계가 아직 커밋되지 않아 검사 대상에 포함되지 않고 실패했다. 인계 커밋 후 실제 정책을 다시 실행했다. 정책 파일은 변경하지 않았다.
인계 초안 저장 시 PowerShell→Python 파이프의 문자 인코딩으로 한국어가 물음표가 된 문제를 발견해 UTF-8로 복원했다. 기존 문서의 이전 내용은 보존하며 새 절만 교정했다.
기존 대사 폭 수정·정책 통과 상태는 CURRENT의 직전 세션을 따른다. 이번 작업에서 대사/모리/밸런스 수정 없음.

## 8. 다음 작업

사용자 확인 대기. 취향 승인·추가 채도 조정 여부만 남았다. push/main/태그/Steam은 금지 상태다.

## 9. 작업트리

기존 미추적 assets/ui/kit/surface.gdshader.uid 보존. 이번 export로 생성된 미사용 구 시트 import 4개만 정리했다. EXE/PCK/캡처/격리 저장/로그는 tmp/v131_redraw/final/pudding_sat/에만 보관하며 커밋하지 않는다. 모든 게임 실행은 MAWANG_DISABLE_STEAM=1 및 격리 APPDATA/LOCALAPPDATA를 사용했다. 사용자 저장 수정 없음.

## 10. 종료 기록

구현·관련 검사 완료. 이후 문서만 커밋한다.

- powershell.exe -NoProfile -File tools/ci/ValidateRepositoryPolicy.ps1 -BaseRef main -HeadRef codex/v131: PASS/exit0, 2,862파일·108커밋. 검사 HEAD는 0aa174cf이며 구현·검증 d29d280b 이후 문서 변경만 포함한다. 근거: tmp/v131_redraw/final/pudding_sat/repository-policy.log.
- Godot/Mawang 프로세스 전체 0개. git diff --check 및 기존 인계 내용 보존·새 한국어 UTF-8 검사 PASS.
- 최종 미커밋 제품 변경 없음. 기존 미추적 assets/ui/kit/surface.gdshader.uid만 보존하며 문서 종료 커밋 SHA는 git log -1로 확인한다.
- 로컬 커밋만 완료. 원격 push·main·태그·Steam 변경 없음.
- 사용자 확인 대기.
