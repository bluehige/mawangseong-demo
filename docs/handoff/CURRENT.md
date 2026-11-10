## 2026-11-11 0184m / Local main merge of 1.3.3

### 1. Metadata
- Target version: 1.3.3; branch/worktree: main / worktrees/main-merge.
- Base SHA: d0e9436ff030ac2b3df330d0f4b9e6cdd0532b67.
- Source SHA: 29990e4cec982e14584637c311e718d63e0ce540 (codex/v133).
- Final commit: the merge commit containing this record (git log -1 main).
- Remote push: NO; origin/main remains at the base SHA. No PR or tag created.

### 2. Goal and authorization
- User instruction, 2026-11-11 06:53 KST: merge 1.3.3 before continuing work.
- This explicit local-merge instruction supersedes the usual main full-review/PR gate for this task.
- No fetch, push, tag, Godot execution, tests, builds, or other worktree modifications.

### 3. Completed work
- Merge codex/v133 with --no-ff; retain main-only PR #110/#111 provenance recovery.
- Use the v133 CURRENT content as the current product state; preserve the old main-only prefix below as historical records.
- No additional implementation, story/data, balance, UI, save-format, graphics, or audio changes.

### 4. Changed files
- docs/handoff/CURRENT.md: sole conflict resolution and consolidated session handoff.
- All other file changes come from the two existing parent histories.

### 5. Assets
- No generation or postprocessing; preserve committed provenance documents and original assets.

### 6. Verification scope
- Check diff codex/v133..main is limited to the old main-only provenance paths and CURRENT.md.
- Check both original tips are ancestors of main, project version is 1.3.3, protected branch tips are unchanged, and the merge worktree is clean.
- Full regression, full playthrough, independent full review: NOT_REQUESTED.
- Review task ID: NOT_REQUESTED
- Remaining P1/P2: N/A
- Final review result: TARGETED_PASS (Git integration checks only; no product validation claim)

### 7. Remaining risks
- Android ARM64 AAB execution: NOT_RUN / unverified. Prior 0180 SIGSEGV is not declared resolved.
- Remote freshness is not checked because fetch is explicitly forbidden.
- dev-work-hub prepare failed: registered source repository differs from actual origin; no configuration changed.

### 8. Next
- Leave worktrees/main-merge clean for the head agent; no publication or further development in this task.

### 9. Worktree / remote
- Existing worktrees and their uncommitted changes are preserved; only local main advances.

---

## 2026-11-02 0181r / 대화창 왼쪽 넘침 수정·10304 재빌드 · TARGETED_PASS

[최종 원인·검사·빌드 인계](V133_DIALOGUE_OVERFLOW_0181.md), [실제 렌더 QA](../qa/0181_DIALOGUE_RENDER.md), [Android 전후](../qa/0181_android_before_after.jpg). `codex/v133`, 제품/QA `5bd264fb1b6ef5f0f9493d583be979e72ab0d609`. **1.3.3 / Android10304**, 이름1.3.3 유지.

전투 정산 뒤 공통 프레임 변환이 전용 여백을12px로 덮어쓴 것이 원인이다. 프레임이 여백을 소유하도록 고쳐 본문/화자를 안쪽에 유지하고 자동/로그/넘기기/메뉴를 한 줄로 표시한다. 튜토리얼/대화 본문·정산 상세·업적 이름의 공통 여백도 보완했다. **0172h·0179·0179b·0180b의 기존 대화창 ‘넘침0’ 판정은 무효다.** 다른 기능 검증의 취소는 아니다.

네 실제 해상도 Windows1280×720/1920×1080·Android2316×1080/450dpi·3088×1440/600dpi, ko/en/zh_CN×글자3단계 **1,281,776 PASS·오류/실패0**, 실제 DAY1 새 게임·3명 배치·자연 승리·바티 대사139 PASS. 최종 렌더 글자 픽셀 침범0. 전후 캡처/정확한 방법·기존 검사 누락을 QA에 기록했다.

외부 `release/Android-1.3.3-Test/mawangcastle-1.3.3-10304-release.aab` **417,018,529bytes**, SHA256 `f4da39135080d812262ec4690192878304059e69c74b020decde756eceaf5cb6`. 기존 업로드 키/DPAPI 서명·이전 인증서 일치·CRC·bundletool·분할 서명 PASS. 10303 AAB/근거는 `_10303_backup/` 보존. `Steam-1.3.3-Ready`도 기존 전체를 `_0181_backup`으로 옮긴 뒤 재생성했으며 Content/PCK/PE/ZIP 및 두 해상도 실제 EXE 부팅 PASS. 3언어 수정 노트 포함.

**STATUS success / 요청 범위 TARGETED_PASS**. S23 미연결·설치/입력/세이브 조작0. Android 실제 ARM64 AAB 실행은 NOT_RUN이고 이전0180 SIGSEGV의 해결 판정도 아니다. 전체 회귀/전체 캠페인/별도 전체 검수 NOT_REQUESTED. 로컬 영어 커밋만, push/태그/main/Play/Steam0. 기존 혼합 변경5개/다른 프로젝트 보존, 소유 Godot/EXE/AVD/자식0. **다음: 사용자가 실제 S23 장면을 확인한다. 공개 업로드는 이 세션에서 하지 않았다.**

---

## 2026-11-02 0180b / Steam 1.3.3 로컬 패키지 · TARGETED_PASS

[Steam 준비 인계](V133_STEAM_READY.md). 0180c 아이콘 3번과 정식 이름을 적용한 1.3.3 패키지 및 SteamAssets를 준비했다. 1.3.2는 미업로드 상태이며 1.3.3이 대체한다. 지정된 3난이도 DAY3, 1.3.1/1.3.2 QA 저장, 3언어·3단계 넘침, 업적·스탯, EXE 창/전체화면 스모크가 통과했다. Steam 로그인·업로드·Steamworks 조작은 하지 않았다. 업로드와 아이콘 적용은 사용자 몫이다.

---

## 2026-11-02 0180c ? 1.3.3 ??? ?? 3

[?? ? ?? ??](V133_ICON_0180C_2026-11-02.md). ??? ?? ?? 3 ??, AAB 417017881 bytes / SHA-256 `e573c7895faacaf72d2f6d784fe769bf53e9c18dcfc00735b1aea058e1ca1d4a`; ??? ? ???????? ? Windows QA ??? ??. ? 2? AAB ??. ?? ?? ??, 0180 ARM64 ?? ?? ???? ??. ?? ?? ??.

---

## 2026-11-01 0180 / V133 귀여운 앱 아이콘·정식 이름·서명 AAB / PARTIAL

[0180 인계](V133_ICON_NAME_AAB_0180.md), [날짜별 기록](V133_ICON_NAME_AAB_0180_2026-11-01.md), [후보·OS 캡처·검증](../qa/ICON_NAME_AAB_0180.md). `codex/v133`, 시작 `1221c45d`, 최종 제품/QA `bd7a7cc39b5a035f7e0b189becba2706bc3f0226`. **0179·0179b를 포함한 1.3.3 / Android10303 / PE1.3.3.0.**

GPT 내부 생성 후보4개 중 왕관 푸딩+작은 성(2번)을 앱 PNG/ICO·Android 일반/적응형·Play512에 적용했다. 악명 UI 그림은 그대로다. Android 이름을 정식 제목으로 바꾸고 en/zh 이름도 등록했다. 3언어 Play·Steam·게임 내 노트 준비.

외부 `마왕성/release/Android-1.3.3-Test/mawangcastle-1.3.3-10303-release.aab`와 노트·Play 아이콘 준비. AAB 417,069,887bytes / SHA256 `6437054e674a50125f7dfea289f40bdd591e55dc7d0287aeb1d2b6ef37fe5f92`. DPAPI 메모리 서명, 실제 JKS/기존 업로드 인증서 일치, CRC·jarsigner·bundletool·split 서명/이름/아이콘 PASS. Windows QA 실제 EXE·새 창/작업표시줄 아이콘 확인, Windows PCK **30/30**, 동일 소스 x86_64 Android QA **30/30**, 런타임 오류0.

**실제 ARM64 AAB는 x86 에뮬레이터 ARM 번역 환경에서 타이틀·새 게임·DAY1 관리 뒤 배치 조작 중 SIGSEGV. 원인은 미확정이며 AAB 실행 검수 PASS가 아니다.** x86 QA 통과는 대체 검수가 아니다. 다음은 헤드의 실제 ARM64 확인 또는 원인 해소. 순간 전투/업적 알림이 상세/설정 일부와 겹친 캡처도 인계에 남겼다. S23 미연결·읽기만, 사용자 세이브/기존 릴리스 보존. 로컬 영어 커밋만, push/태그/main/Steam/Play0. 전체 회귀/전체 플레이/전체 검수 NOT_REQUESTED. 미해결 필수 검수 때문에 최종 판정 **PARTIAL**.

## 2026-10-31 0179b / V133 공통 글자 확대·3단계 설정 / TARGETED_PASS

[구현·검증·보존 인계](V133_FONT_0179b.md), [실효 px 분포·전체 노드·대사 의미 조사·비교 6장](../qa/FONT_SIZE_0179b.md). `codex/v133`, 시작 `a20fc6bf` / 제품·도구·QA `1f3e4c378efa0a1e8b3250077cab499daf9c1f55`. **1.3.3 준비 작업이며 제품 1.3.2/10302 유지**.

보조 22px·본문/숫자/버튼 26px 이상, 보통/크게1.15×/아주크게1.3×와 Android 추가1.15×. HUD·카드·명령·화자 이름·툴팁·설정·도감·업적 글자를 키우고 영역/줄바꿈/스크롤·대비를 함께 조정했다. 대화 본문은 PC40/Android56px 이상으로 유지·확대했다. 설정 저장/재로드·적용·취소 통과. 실제 스토리 의미 변경0, 합성 0179 시험 대사 1항목(3언어)만 매뉴얼 의미로 복원.

Windows1920×1080 **52,512**, 1280×720 **52,512**, 실제 Android2340×1080 **50,691**: 각각3언어×3단계, 넘침/겹침/실패0. 기존 대사배치342조건 **132,480/넘침0**, 0179 정산·업적·입력 **3,471 PASS**, Python9/9. 캡처6장 모두960px이하. 원격 최신성 미조회, 로컬 main=origin/main d0e9436f. 전체 게임 회귀/전체 플레이/별도 전체 검수 NOT_REQUESTED.

기존0178b 미커밋 인계1개 보존·커밋 제외. 사용자 세이브·릴리스 폴더·다른 프로젝트 보존, S23 미연결·설치/입력0. 소유 Godot 직렬최대1/종료0 및 전용 AVD 종료, 기존ADB5039 유지. 로컬 영어 커밋만, push/태그/main/Steam/Play0. **다음: 헤드가 비교 화면을 제시하고 피드백을 모은다. 버전 인상/묶음 빌드/실기기는 별도 지시 이후.**

---

## 2026-10-31 0179 / V133 텍스트·정산 알림 — TARGETED_PASS

[구현·검수·보존·다음 작업](V133_TEXT_POPUP_0179.md), [전수 텍스트 표·비교 캡처4장](../qa/TEXT_QA_0179.md). 사용자 지정 최신 `codex/v132-ux=8967e674`에서 `codex/v133`을 만들었다. 제품·도구·QA `f05fb477a6a4ba1998d519091c7ae8d6630fbfbf`. **1.3.3 준비 작업이며 제품 버전1.3.2/10302 유지**다.

식량 등식을 창고 적용 전 `30+15−3=42`로 바로잡고 한도30·보관30·12버려짐을 ko/en/zh에서 분리 표시했다. 꾸밈 평가의 `/10`도 상한 표기로 명확히 했다. 대화 정산은 초상 사이 상단 버튼→탭 상세/초상·자동 재생 복원, 6초 접힘·큰 본문·금색 숫자·불투명 배경·입력 분리를 적용했다. 업적 알림은 대화/대상 선택 중 보류·가변 높이, 트레이는 끝 페이드·이동 화살표와 마지막 카드 도달을 확인했다.

258파일54,320문자열·번역 키/토큰17,288·실제 수식180·Python9검사 PASS. 확정 기계 오류0, 문체/길이 등1,432위치는 사용자 판단 표에 남겼다(완전한 언어 교정 보증 아님). 대사·관련UI117,432검사/228조건 넘침0. Windows1280×720창·1920×1080전체화면 **각2,535 PASS**, 실제 Android OS2340×1080 **2,548 PASS·오류0**; 3언어×글자1.0/1.15·전체 업적 이름100개 포함. 캡처4장 최대960px, 직접 열람5/15장. QA가상기기 셰이더 캐시 헤더 오류4건은 그 전용 패키지 캐시만 보존·분리한 최종 재실행에서0건이다.

S23 지정5039/시리얼은 미연결로 설치·입력·저장 접근0. 기존0178b 미커밋 인계1개를 보존·커밋 제외했고 Steam/Android 릴리스 폴더·사용자 저장·동급생 미수정. 소유 Godot 직렬1/종료0·전용 AVD 종료. 로컬 main=origin/main d0e9436f이나 원격 최신성 미조회. 영어 로컬 커밋만, push/태그/main/Steam/Play0. 전체 게임 회귀·전체 플레이·별도 전체 검수 NOT_REQUESTED. **다음: 헤드가 비교 화면과 문체 후보를 제시하고 피드백을 모은 뒤, 별도 1.3.3 묶음 빌드 지시를 받는다.**

---

## 2026-10-30 0178 PC/Steam 1.3.2 / PARTIAL · 로컬 패키지 생성 · 실제 EXE 검증 잔여

[패키지·축소 회귀·보존·미완료 인계](V132_STEAM_READY_2026-10-30.md). 사용자21:21 결정으로 **PC/Steam1.3.2 먼저, Android 지인 피드백은 이후1.3.3**. `codex/v132-ux`, 시작 `88232b68`, 제품·도구 `9745067be8fa6f6d356052e74dfc474fcfd26d52`. PC/PE1.3.2/1.3.2.0, Android10302/1.3.2 유지. 3언어 공지·게임 내 안내와 PC 배경 클릭·우클릭 대상 취소·구 저장 반환형을 수정했다.

쉬움/어려움 각130401 DAY3 각51검사, 보통130401 DAY30·후기881검사와 별도 재시작14검사 PASS. 보통 첫 시도28승·DAY28 일반 재도전1승·DAY29 무전투. 1.3.1 QA 저장6종42·마우스 UX282·대화 클릭16·재사용237·새 안내46·대화입력41검사 PASS, 3언어228조건/117432검사 넘침0. API100/스탯20·Python6검사 통과. 새 외부 `release/Steam-1.3.2-Ready` Content10파일·PCK5355·PE·공식DLL·ZIP975844073bytes/전엔트리 검증과 Content EXE headless 부팅 종료0·오류0. 기존 Steam/Android948파일·사용자 저장708파일 해시 동일.

**전체 STATUS partial**: Computer Use 네이티브 pipe os error2·브라우저 host unavailable이 대체 연결·새 실행 세션·최종 재조회에서도 지속되어 **실제 EXE의1920×1080창/전체화면·1280×720 조작과 PC 크기 판정 NOT_RUN**. 자동 입력/부팅을 네이티브 검증으로 대체하지 않는다. 직접 이미지0/15, 최종 소유 Godot/게임0·다른 프로젝트 미조작. 영어 로컬 커밋만, push·태그·main·Steam 로그인/업로드/Steamworks0. 전체 회귀·전체 플레이·별도 전체 검수 NOT_REQUESTED. **다음: 연결 복구 후 동일 Content의 필수 실제 EXE 검증→인계 판정 갱신. Steam 조작은 사용자 몫. Android 피드백은1.3.3에서.**

---

## 2026-10-27 Android 0177 / TARGETED_PASS ? Play ?? ??? AAB ?? ??

[??????S23 ?? ????? ?? ??](ANDROID_0177_INTERNAL_TEST_2026-10-27.md). `codex/v132-ux`, ?? `8d78efe9`, ????? `521624235a59bf5bc02148a908885d190e219304`. Android? **1.3.2/10302**, PC/Steam ???Steam-1.3.1-Ready??? ??/???/?? ??. ??0173b PS1/DPAPI ??? ? release AAB? ????. ?? `release/Android-1.3.2-Test/mawangcastle-1.3.2-10302-release.aab` **416,901,346 bytes**, SHA256 `da43fa9949a4e28595d83c0dfb6228e2e51e44e817929e077a515a7f8e922fec`. ??? `cc29af5c?6aa232fc`?0173b? ??. jarsigner?bundletool validate?apksigner7??CRC/manifest PASS, S23 ?? ?? ?? ???? **414,643,687 bytes**. ??6/6???749????? ?? ko/en/zh-CN ?162/307/100? PASS. ?? ??? ??????Evidence ??.

**STATUS success / ?? ?? TARGETED_PASS**. ?? ?? ???, push????main?Play ??/?????? ??0. ?? Godot ??1/??0, ?? ?? ?? ??; ??? Godot ???. ?? ??? ???, ?? ??/???/?? ?? NOT_REQUESTED. **??: ???? Play ?? ???? ???? ? S23?? ? ?? ?? Play ????? ?? ???? UI? ????.** ?? ? ?? ??? Play ??? ?? ???? ???. ??0176c ?? ???? ?? ?? debug ?? ??? ????, ?? AAB ??? ??? ?? ??? ???? ???.

---

## 2026-10-26~27 V132 UX-3 0176c / PARTIAL · S23 설치 서명 불일치

[명령 알림 언어 수정·빌드·S23 인계](V132_UX_0176c_2026-10-26.md). `codex/v132-ux`, 기준 `9bac0564`, 제품 커밋 `207367d7ec85526d2b906b619358e0ede373ddd3`. 알림4종×3언어 고정 키와 언어 변경 신호로 중국어 잔류를 수정했다. 수정 전 언어 전환24실패 재현, 최종 실제 Windows EXE286·Windows 모바일 입력303검사 PASS, 신규237문자열 혼입0·3언어 넘침0. 일반 debug APK·EXE/PCK·QA/0172h 성능 측정 빌드는 `tmp/v132_ux_c/`에 생성했고 일반 APK 서명/CRC/QA 제외·519파일 양 플랫폼 소스 대조와 일반 EXE 부팅을 통과했다.

S23 SM-S918N/API36은 `adb -P 5039 -s R3CW10TRNGK`만 사용한 1분 간격 대기60회/3543초(59분3초) 뒤 연결됐다. 홈/알림창이 전면이라 입력하지 않았다. 지정 게임의 기존1.3.1/10301 APK만 읽기 전용으로 가져와 서명을 비교했고 기존 `e38eda47…` 대 새 debug `f774ce90…` 불일치를 확인했다. 데이터 보존과 서명 불일치 중단 지시를 사전 적용해 **install-r 시도·삭제·기기 입력·저장 변경0**으로 중단했다. 실제 설치 실패를 실행한 결과가 아니다. 기존 배포용 앱은 run-as 접근 불가여서 사용자 저장 해시도 미측정이다.

**전체 STATUS partial / 코드·PC 표적 검사 TARGETED_PASS**. S23 흐름·dp/mm·오터치·회귀·실기기 screencap5장·600초 FPS/발열·새 일반 APK 설치·타이틀 종료는 NOT_RUN이다. 기존 설치와 현재 화면을 보존했고 Godot/게임/대기 자식 프로세스0, 기존 adb5039 PID18376 유지. 영어 로컬 커밋만, push·태그·main·원격 변경0. 전체 회귀/전체 캠페인/별도 전체 검수 NOT_REQUESTED. **다음: 헤드가 기존 설치와 같은 서명으로 업데이트할 수 있는 검증 경로를 결정한다.** 삭제/재서명/스토어 작업으로 우회하지 않는다. 아래0176b 기록은 이전 완료 범위이며 S23 검증으로 해석하지 않는다.

---

## 2026-10-26 V132 UX-2 0176b·0176b2 / TARGETED_PASS · 요청 범위 완료

[명령 4개·단계 UX 보완·실제 에뮬레이터·빌드·제한 인계](V132_UX_0176b_2026-10-26.md). 20:12 사용자 승인, 연결 오류로 중단된 미커밋14파일과 `tmp/v132_ux_b/`를 그대로 재개했다. `codex/v132-ux`, 기준 `d9d93058`, 최종 구현·검증 `7c97406f4808a9b32d9103b75226d2472f7905f4`. 모여/공격/지켜/후퇴의 상시 이름·설명·200×160(모바일×1.2) 명령, 차분한 금색·대상/즉시 표식, 대상 배너·지도 강조·취소·실제 Android Back, 6초 원형 타이머·지도 표식·알림·속도 분리 완료. CTA·단계 강조·지도 카메라·전체 배경·큰 고스트/배치 칸 보완. lure_retreat는 UI만 제거하고 내부 호환 유지, 동적 회복 둥지 후퇴 수정. Android 소개3언어 시설 가동 문구 제거·Steam 수정 제안만 작성.

실제 Windows EXE **139 PASS**, 전용 Android OS **144 PASS**, 양쪽 건설→배치→전투/네 명령·취소→정산→저장·재로드, 3언어 넘침0. 구 저장 사본30검사 재사용·원본6개/사본6개 초기 해시 보존, Python4검사·diff/문법 통과. Windows5장960×540·Android 실제2340×1080의 사본3장960×443. 일반 EXE/PCK·debug APK **471,262,207bytes** export/서명/CRC/부팅 정상, 양 플랫폼 런타임458파일 소스 일치·자동QA 제거. 산출물 `tmp/v132_ux_b/MawangCastle-UX0176b.exe`·동명PCK·동명APK, `Run_UX0176b.cmd`로 격리 실행.

**STATUS success / 요청 범위 TARGETED_PASS**. 공개1.3.1/10301 유지, 영어 로컬 커밋만. push/fetch/PR/태그/main/Steam/Play/사용자 저장 변경0. 기존 main/origin/main은 d0e9436f로 일치하지만 원격 최신성 미조회. 작업 소유 Godot/게임/전용 AVD5582/adb5047 최종0, 기존 adb5039 PID18376 보존. **S23·실기기FPS는 사용자 지시로 다음 작업**, 전체 회귀·전체 캠페인·별도 전체 검수 NOT_REQUESTED. 외부 Store의 기존 Privacy EN/KO checksum2건은 별도 잔여이며 전체 Store package PASS가 아니다. 다음은 사용자 확인 후 지정한 S23 작업이며 임의 배포하지 않는다. 아래0176의 Android OS 미검증 제한은 이번 에뮬레이터 증거로 해소됐고 실기기 제한은 유지한다.

---

## 2026-10-26 V132 UX-1 0176 / PARTIAL · Android OS 검증 잔여

[단계 CTA·공통 카드 트레이·빌드·예상도 비교·제한](V132_UX_0176_2026-10-26.md). 사용자10/26 12:51 승인. `codex/v131-android2=518b3e86`에서 새 `codex/v132-ux`, 최종 코드/도구 `5acab02d1bf96929f8191156e7f09a6d505fdae6` (게임 코드62ed8a9a). 우하단 단계·큰 CTA, 양 플랫폼 큰 카드/가로 관성·스냅/탭·드래그 배치, 위 고스트·유효 칸, 상단 우측 미니맵·안전 영역·튜토리얼 연결. 기존 GPT UI·NEXON Maplestory, 새 이미지/스토리/밸런스/저장 형식 변경0.

실제 QA EXE PC84·모바일 입력96, DAY1→DAY2 특화/전투/저장, 변경 UI3언어 넘침0·사본v1~v6 30검사 PASS. 일반 EXE/PCK와 debug APK471,249,493bytes(arm64+x86_64/target36/서명·CRC정상), 정규화263스크립트 일치·원본6저장 해시 보존. Windows4장+모바일 **미리보기**3장960px, 직접12/15장. **Android OS 에뮬레이터 실행/캡처 NOT_RUN**: adb모든호출 실기기시리얼 제한의 예외 미응답. S23미연결/FPS NOT_TESTED. 전체 회귀/전체 캠페인/별도 전체 검수 NOT_REQUESTED. **STATUS partial / 최종 종료1**, 전체 PASS 아님.

산출물 `tmp/v132_ux/MawangCastle-UX0176.exe`·동명PCK·동명APK. 로컬 영어 커밋만, push/PR/태그/main/Steam Ready/PC브랜치/동급생/기존 에뮬레이터 변경0, 최종 작업소유 Godot0. 다음은 헤드의 전용 에뮬레이터 adb시리얼 예외 결정→실제 Android 검증; 폰 연결 시에만 S23 확인. 기존 아래 기록은 역사 자료로 보존한다.

---

## 2026-10-24 Android 0173b release AAB / TARGETED_PASS · 사용자 확인 대기

[설치·서명·용량·Play 업로드 안내 인계](ANDROID_0173b_AAB_2026-10-24.md). `codex/v131-android2`, 시작 `a05a1a59`, 구현·검증 `8a4ac27fa16bff1d02b2ba3b3b3746b21d9e9445`. 사용자10/24 00:51 승인과0173b 명세로 NDK29.0.14206865·SDK 라이선스·공식 bundletool1.18.3 설치를 완료했다. 사용자 입력용 새 콘솔만 띄우고 입력하지 않았다. 키/DPAPI 존재 여부를5분 간격으로 확인해10분째 준비 완료, 비밀번호는 기존 DPAPI→메모리 경로만 사용했다. 키 복사·이동·삭제·재생성0.

0172h 최종 게임 코드를 유지해 `1.3.1/10301`, min24/target36·arm64 AAB를 Gradle로 빌드하고 업로드 키로 서명했다. 최종 `release/Android-1.3.1-Store/AAB/mawangcastle-1.3.1-release.aab` **416,879,070bytes**, SHA256 `1a434b1fa737528298af2ef20b44a064da6d598c258c6d957795190f1107e48e`. 업로드 인증서 SHA256 `cc29af5c2a59b1eec1da2e031d6ea4ed20c4ca33e001dfea48aa61296aa232fc`. jarsigner·bundletool validate·분할 APK7개 apksigner·CRC/manifest 검증 PASS. 대표420dpi→xxhdpi/API36/arm64/한·영·중 기준 다운로드 **base26,702,164 / 자산팩387,920,942 / 전체414,623,106bytes**, base ZIP압축26,662,565bytes. base500MB 미만·기존 install-time 자산팩 유지.

실제 bundletool CLI가 지원하지 않는 `env:` 인자를 공식 Java API의 메모리 비밀번호 공급 방식으로 수정하고 자산팩 값의 base 중복 계산을 교정했다. 관련6검사·Java/PS1·등록 자료 checksum PASS. 외부 AAB START_HERE에 최종 로그·지문·Play 내부 테스트 순서·짧은 재서명 명령을 정리했다. S23은 지정5039/serial 전후 미연결로 설치/타이틀 SKIPPED. 소유 Godot 최대1/종료0, 기존ADB 서버2개 유지·다른 작업 미조작. 영어 로컬 커밋만, push·태그·main·Play 로그인/업로드0. 전체 회귀/플레이/별도 검수 NOT_REQUESTED, **host exit0. 다음: 사용자 확인 대기.**

---

## 2026-10-23~24 Android 0174 Play 등록 자료 / TARGETED_PASS · 사용자 확인 대기

[문구·그래픽·양식·방침·검증 인계](ANDROID_0174_STORE_2026-10-23.md). `codex/v131-android2`, 시작 `88a2f1aa`, 자료·검증 `535e6516b2a07cfabf4a3637c519d55984fa924b`. 사용자 지시로0173 PARTIAL과 독립적으로 진행했다. 외부 `release/Android-1.3.1-Store/START_HERE_KO.md`에 입력 순서를 정리했다. 한국어·영어·중국어 이름/짧은/상세 설명은 각17/57/834,28/79/1644,8/38/527자로 제한 통과. 아이콘512²·피처1024×500은 기존 그림 기반 GPT image_gen2호출, 폰한/영각6장·태블릿2장은 전용API36 에뮬레이터의 실제 게임 화면이다. 폰2340×1080 원본→좌우 여백만 잘라1920×1080 등록용, 태블릿2560×1600 원본 유지. 생성 원본·프롬프트·미채택 후보도 외부 폴더에 보존했다.

기존 최종APK 권한0·백업false 및 통신·SDK·로컬 저장 조사로 데이터 보안 **수집/공유 없음 초안**, 판타지 폭력·약한 욕설을 반영한 IARC·대상13세 이상 제안·광고 없음·한/영 방침 초안을 작성했다. 이름/진행/설정/업적/첫 플레이 관찰의 기기 저장을 명시했다. **운영자·이메일·시행일·문의 보관 기준·방침 URL과 앱내 연결·최종 등급/연령은 사용자 확인 필요**, 중국어 그래픽은 기본 한국어 세트 사용 초안이다.0173의NDK/bundletool/AAB 미생성 차단은 유지한다.

등록 PNG16개 규격·장수·알파/용량·화면비·원본 크롭 픽셀·73개 체크섬 검증 PASS/exit0, validator 구문 PASS. 촬영 fixture의 날짜 갱신/영어 번역 경로를 교정해 해당7장을 재촬영했고 제품 코드 변경0. 최종 영어 대화는 제품 표시 문자열·OCR 일치, 런타임 오류0. 직접 이미지15/15장·모두960px 이하. 소유 Godot/에뮬레이터0, 다른 작업 Godot2개 미조작·기존ADB5039/PID22412 유지·폰/삭제/서버 재시작0. 자료·도구/인계만 영어 로컬 커밋, 캡처/빌드 Git 미포함. push·태그·main·Steam·STOVE·Play 로그인/입력/제출0. 전체 회귀·전체 플레이·별도 전체 검수 NOT_REQUESTED. **다음: 사용자 확인 대기. 이번 완료는 등록 자료 제작 범위이며 공개/심사/AAB 완료가 아니다.**

---

## 2026-10-23 Android 0173 AAB·내부 테스트 준비 / PARTIAL · 사용자 확인 대기

[도구·차단 근거·재개 명령·사용자 체크리스트](ANDROID_0173_AAB_2026-10-23.md). `codex/v131-android2`, 시작 `ce902e97`, 구현/검증 `e55056199a0990658a1fe3c44db8c14db27bd80a`. 0172h 최종 TARGETED_PASS/exit0 확인 후 사용자 지시로 진행했다. Android 프리셋을 Gradle/AAB·min24/target36·arm64·1.3.1/10301로 준비하고 업로드 키 경로/별칭만 설정했다. `_orchestra/ANDROID_서명키_만들기.bat`와 PS1 사본은 작성만 했으며 **미실행/키 생성0**. 사용자 숨김 입력·RSA4096/10000일·기존 파일 보호·DPAPI 저장·인증서 지문/백업 안내를 준비했다.

빌드 스크립트는 무서명 export 뒤 DPAPI 비밀번호를 환경변수로만 전달해 jarsigner 서명·bundletool 분할/다운로드 크기·APK apksigner 확인으로 이어진다. **실제 선행 검사는 NDK29.0.14206865 부재로 exit3**. SDK/NDK 설치·라이선스 동의0, 독립 bundletool-all JAR도 준비 필요. **현재 AAB/분할 APK 미생성·서명 미실행·base500MB/다운로드 크기 미판정**이며 도구 구문/단위 통과를 AAB 성공으로 해석하지 않는다. 설치 템플릿의 install-time pack 구성은 확인했다. 신규 검사6/6·기존3+1 PASS, PS 구문·외부 사본 일치·인자 왕복 PASS. 이번 Godot 실행0/작업 소유 최종0·기존 debug 키2개 해시 불변. 영어 로컬 커밋만, push/태그/main/Play/다른 작업/ADB 조작0. **다음: 사용자 확인 대기. 사용자의 NDK/bundletool 준비 뒤 시험 AAB 실측, 사용자 키 생성/백업 뒤 release, Console 조작은 전부 사용자 몫.**

---

## 2026-10-23 Android 0172h 최적화·깜빡임·대화 터치 / TARGETED_PASS

[최종 원인·실기기·APK·검증 인계](ANDROID_0172h_OPT_2026-10-23.md). `codex/v131-android2`, 제품/검수 `0c091d82ad653e467c3f7270a41d9e74c585f655`. S23 Ultra DAY1 **59.97FPS**, DAY27 **60.03FPS**, 활성600초 **57.77FPS/p95 23.88ms**, 이후30초 **53.28FPS/p95 28.33ms**, 두 지속 구간50FPS 이상. 기존0172f는10분50.22/이후34.75였다. 정리39회 노드/CanvasLayer/GPU 증가0·효과/Tween/전투루트0. 부하 온도36.3→39.2°C/열0→1.

모바일 중단 풀/라벨/루트와 정상/중단 컷인 계층 정리, 셰이더 실제 알파·프레임 동기화·중복 uniform 생략·효과16개 제한, HP 외곽선 계산·배치30Hz를 적용했다. 자원 누적 제거만으로49.44/이후38.46FPS였던 실패 후보를 보존하고 CPU 계산 절감 뒤600초를 다시 통과했다. 최종20초 1177프레임/26368표본에서 불일치·플래시·숨김·알파0·누락 전부0, GPU 알파5709 유지. FPS와 깜빡임 원인을 구분했다.

실제 Android OS 탭·버튼/홀드/드래그 분리·공통 여백·툴팁·정상 결과·셰이더 캐시 **28/28 PASS**, 글자1.35배·한/영/중+최장149문자 대표4장 확인. Windows 최종 EXE 기본Vulkan 대화·전투·8검사 PASS/오류0. 일반 debug APK **471,241,122bytes**, `tmp/android_0172h/mawangcastle-1.3.1-0172h-debug.apk`; arm64/CRC·측정 코드 제외·install-r 복구·실제 타이틀 확인 뒤 종료 완료. 사용자 캠페인6/설정/업적2/배치, 총10파일 해시 불변. 직접 열람15/15장·모두960px 이하, 소유 Godot/EXE/기기 앱0. 원본 자산·PC 브랜치·Steam Ready·main·태그·push·다른 작업·ADB 서버 변경0. 영어 로컬 커밋만; 전체 회귀/별도 검수 에이전트 NOT_REQUESTED. **다음: 사용자 실사용 확인. 0173 자동 시작 없음.**

---

## 2026-10-23 Android 0172f S23 Ultra 실기기 / TARGETED_PASS · 사용자 확인 대기

[실기기 성능·메모리·발열·화면 인계](ANDROID_0172b_DEVICE_2026-10-23.md). `codex/v131-android2`, 제품 기준 `e23a871ca7b93b6335e16a6161afa4fd19a207d3`. 5043의 unauthorized 기기가 인증 뒤5039에서 나타나, 이후 전부 `-P 5039 -s R3CW10TRNGK`로 측정했다. adb 서버 종료·재시작0. S23 Ultra 국내형 SM-S918N / Android16 / SM8550 / MemTotal10.79GiB / 설정1080×2316·120Hz, 앱 상한60FPS다.

DAY1 **60.07FPS / p95 21.11ms**, 초기 DAY27급 **59.09FPS / p95 20.78ms**, 각 활성30초 이상. 초기만 보면「성능 작업 불필요」지만 DAY27급 반복 부하 활성600.029초 후 **34.75FPS / p95 40.37ms(-41.18%)**로, **지속 부하 기준 최종 권고는「가벼운 최적화 권장」**다. 배터리 설치 전29.1°C→부하 시작31.9°C→종료37.3°C, OS 열 상태0→1. 그리기 호출1490→2083·PSS1940.98→2215.23MiB도 늘어 발열과 반복 fixture 누적의 원인 분리가 필요하다. 단일 웨이브10분이 아닌 반복 전투의 활성 프레임 누적이며 재진입은 FPS에서 제외했다. 일반 APK 첫 Activity 시작1.121초와 probe 타이틀 준비6.172초를 구분했다. 메모리·홈 복귀·gfxinfo·4장 캡처는 인계에 기록했다.

타이틀·배치·DAY27 핀치 확대·길게 누르기 설명 **4장 직접 확인/960×448**, tooltip 실제 표시. 전면 조회 첫 실패는 Android16 조회 대체로 해결하고 최종 exit0. 기존 arm64 APK 재사용·Godot 실행0/소유0, 일반 APK 복구 설치·앱 종료 완료. 원본 자산·PC·Steam Ready·다른 앱/설정/파일·서명키·Play·main·태그·원격 변경0, uninstall/데이터 초기화0. 대상 인계2개만 영어 로컬 커밋. 전체 회귀/전체 플레이/별도 검수 에이전트 NOT_REQUESTED. **사용자 확인 대기. 0173 자동 시작 없음.**

---

## 2026-10-23 Android 0172 성능·용량 / TARGETED_PASS · 사용자 확인 대기

[구현·전후 상위20·API36 성능·화질·제한 인계](ANDROID_0172_PERF_2026-10-23.md). 사용자10/23 09:53 「진행해」 승인으로 `codex/v131-android2`의0171 최종 `6367139f` 이후 진행했다. 구현/표적 검증 `0aa5fdc099983f802c002f4b180b0f369162fbf4`. 고정173개를 실제 목록 계산(현재201개)으로 바꾸고 산출물/README를1.3.1로 갱신했다. Android 사본에서만 큰 지도10개 ETC2, PNG796개 손실 압축 및 일러스트/타이틀 긴 변1280을 적용했다. 자산 추가 제외0·텍스처2110개 보존·원본/PC 설정8342파일 해시 불변이다.

일반 debug APK `tmp/android_0172/mawangcastle-1.3.1-0172-after_debug.apk` **471,237,026bytes(449.41MiB)**, 기존824,447,344bytes 대비 **42.84% 감소/500MB 이하**. 서명·CRC·16KB ZIP 정렬·일반 부팅 PASS. 기존 모바일 unittest3/3 및 Android 프로필 검사 PASS. 두 probe의 코드·데이터·씬744항목 동일, 일반 APK741항목 동일. API36 2340×1080/420dpi의 DAY1 평균32.57→33.86FPS, DAY27급19.72→20.73FPS·VRAM1562.05→1468.37MiB. **첫 타이틀 준비7.782→8.013초, DAY27 PSS424.01→430.37MiB로 로딩/PSS는 줄지 않았고 60FPS 달성도 아니다.** 독립 일일 편성 비교이며 캠페인 정상 진행/실기기 성능 검증으로 세지 않는다.

지도·전투·대화 초상·타이틀4쌍 직접 비교에서960px 기준 눈에 띄는 텍스처 열화 미발견. 일반 APK 실제 타이틀 포함 직접 열람9/15장/모두960px 이하. OGG131개/73.64MB·96~224kbps 점검, 재인코딩0. **초기 소유 Godot2개 중첩1회는 인계에 명시했고 신규 소유 엔진만 종료·빌드 잠금 추가 후 직렬화했다.** 최종 소유 Godot/앱/에뮬레이터0, 동급생 작업 간섭0·Computer Use0. 원본 사용자 세이브·PC 브랜치·Steam Ready·release 키·Play·원격 Git 변경0. 전체 회귀/전체 플레이/검수 에이전트 NOT_REQUESTED, 실기기/AAB/새 Windows export 미실행. **다음: 사용자 확인 대기. 0173 자동 시작 없음.** 아래는 이전 세션 기록이다.

---

## 2026-10-23 Android 0171 터치·화면 비율 / TARGETED_PASS · 사용자 확인 대기

[구현·검증·APK·캡처·제한 인계](ANDROID_0171_TOUCH_2026-10-23.md). 사용자10/23 06:42 「진행해」 승인으로 `codex/v131-android2`의 `06c0658a` 이후 구현했다. 제품/표적 검증 `32bc237374fd1f12361d03b74615d9c6aae7db59`. Android/mobile_touch_ui에 두 손가락 확대·축소/이동, 0.45초 누르기 설명, 48dp 판정·간격, 안전 영역, 배치 취소/입구 방향 회전/확정, 명령 취소·뒤로가기를 연결했다. 4:3 가로 입력 차단과 모바일 TextureButton 효과음 오류도 수정했다.

API36 2340×1080·2400×1080·2560×1600·2048×1536 각43개/총172개 PASS, 3언어 1.35배 측정 미달/세로 넘침0. 일반 APK 새 게임→DAY1 배치→전투의 실제 OS 두 포인터102개, 길게 누르기, 홈/복귀/뒤로가기, 안전 체크포인트 보존·게임 오류0. Windows 실제 EXE/Vulkan25개·관전 카메라 PC66/모바일69개 PASS. 기존 컷씬 on Tween 오류1개는 시작점에서도 재현돼 별도 인계했고 PC 코드는 보존했다.

일반 debug APK `tmp/android_0171/mawangcastle-1.3.1-0171-android_debug.apk` 824,447,344bytes, arm64+x86_64/API36/debug 서명·CRC·제외 경로 PASS. `tmp/android_0171/evidence/` 캡처7장. 직접 열람15장/긴 변960px 이하. 전용 AVD의 해상도·밀도4구성이며 실기기는 미검증이다. 기존173/201 계약과 성능/AAB/서명/스토어 준비는 후속 범위다.

영어 로컬 커밋만, push/태그/main/PC브랜치/Steam Ready/원본 사용자 세이브 변경0. 소유 Godot/EXE/Android 게임0, 전용 에뮬레이터만 종료. 동급생 작업 간섭0·Computer Use0. 전체 회귀/전체 플레이/검수 에이전트 NOT_REQUESTED. **다음: 사용자 확인 대기. 0172 자동 시작 없음.**

---

## 2026-10-22 Android 0170 현황 점검 / PARTIAL · 사용자 확인 대기

[환경·키·APK/PCK·출시 점검표·0171~0174 추정](ANDROID_0170_STATUS_2026-10-22.md). 최신 `codex/v131`의 `61045eaf`에서 별도 `codex/v131-android2` 작업트리를 만들었다. **사용자10/22 10:13: 보통 DAY27 실패 시드 수용·추가 밸런스 조정 없음, Steam-1.3.1-Ready 완성본 수정 금지.** 이번 Android 조사에서는 패키지/제품을 변경하지 않았다.

임시 사본 debug APK **796,266,544 bytes(759.38MiB)**, 비교 PCK **780,126,072 bytes(743.99MiB)** 생성 성공. API36/min24/arm64/debug 서명·CRC·ELF64/16KB 정렬·제외 경로 검사 통과. 기존 도구의 고정173개와 현재201개가 달라 모바일 unittest **2PASS/1FAIL**; 사본 빌드 프로세스에서만 실제201개를 적용했고 제품/테스트 수정0. SDK 라이선스 조회7/8 미수락·동의0, release keystore 미발견(새로 만들어야 함·사용자 결정), 기존 debug 키 위치/해시 보존. 과거 AAB는 무서명이며 install-time asset pack 구성 확인. 현재 AAB/실기기/화면비·터치·성능은 미검증이며 과거0063/0065 증거와 구분한다.

0171~0174 초기7~13작업일 및 계정/등록비/키/테스트/스토어 사용자 항목을 인계했다. 코드/자산/저장/Steam 변경0, 설치·로그인·업로드·제출·push·태그·main0. Godot 직렬1/최종0, 직접 이미지0/15, Computer Use0·동급생 작업 간섭0. 실제 실패를 보존해 **PARTIAL/종료1**. **다음: 사용자 확인 대기. 0171 자동 시작 금지.** 아래는 이전 세션 기록이다.

---

## 2026-10-22 V131 출시 점검·Steam 0137 / PARTIAL · 로컬 패키지 준비 · 사용자 확인 대기

[최종 인계·실행 범위·제한](V131_STEAM_READY_2026-10-20.md). `codex/v131`, 세션기준`70dddaaa`, 제품/준비 도구`372522a052d04ba8dedf5ceac1b9b1b1cd2f98ca`. 버전1.3.1/PE1.3.1.0과3언어 패치노트·게임 내 안내를 갱신했다. 새 `release/Steam-1.3.1-Ready`의Content10파일·PCK5346항목·manifest·VerifyContent·Desc·Upload_1.3.1.cmd·안내·ZIP을 생성/대조했다. Steam 실행·로그인·업로드·Steamworks0, 기존Steam-1.3.0-Ready수정0.

3난이도 각130401의30일·DAY29무전투·후기 저장/별도 재시작은 모두통과(쉬움843+14/보통881+14/어려움914+14, 일반재도전0/1/2회). 직접 회귀·en/zh228조건 넘침0·로컬 API100/스탯20 통과. **0121c 보통3시드도 실행했으나130403이DAY27에서첫시도·일반재도전모두패배했다(799검사중완주실패1·exit1). 합계5회차시도중4완주·147일관측·143전투일·DAY29무전투4건·후기별도재시작56검사/동일대조통과. 실패시드DAY28~30·후기는미도달.**

실제Content EXE 기본Vulkan/Forward+에서 Computer Use로 새게임·보통선택→DAY1승리→성장선택/확인→DAY2특화팝업·Pudding특화→전투→전체화면1920×1080→수동저장→저장하고종료0 확인. v6DAY2/dialogue·normal·slime_gate_keeper·fullscreen설정 보존, 원본 사용자 저장 수정0. 직접열람15장/모두960px 이하, 추가관찰은OCR만. 오류0/기존guardian경고1, EXE창종료0개. 새export는오류0/UID재생성경고137, 새메타145개정리·기존surface UID보존.

보통0135곡선11/27 PARTIAL·G01출시저장출처·G02실계정업적 미검증은 유지한다. 과거1.3.0 원문/해시 검증기36건FAIL을 현행 데이터의 분기/넘침 통과와 구분한다. 원격최신성미확정·영어로컬커밋만·push/태그/main0. **최종: 회귀 실행·실제EXE·로컬패키지 증빙을 보존하되 전체 판정 PARTIAL과 비0 종료를 유지한다. 정책 검사 결과·최종 문서HEAD·소유Godot/EXE0은 패키지 Evidence/final-head-checks.json 참조. 다음: 사용자 확인 대기. 공개 배포·다른 작업 자동 시작 금지.**

---

## 2026-10-22 V131 난이도 0136 / TARGETED_PASS · 사용자 확인 대기

[최종 인계](V131_DIFFICULTY_2026-10-20.md). 제품·검증 `4533fc838e429e8de29094fb276f9054bd354b4d`, 브랜치 `codex/v131`. 쉬움1차10/10 무재도전·최종/승리전투최저HP100% 보존. 어려움1차1/10·재도전8/10에서 한 차례만 조정해 **2차 무재도전4/10·재도전7/10**으로 목표 충족(8,948검사 실패0). 마지막 중단 시드는 DAY24 RNG 복원으로 이어가 기존 측정을 반복하지 않았다. 보통0135의9/10·무재도전4/10·곡선11/27 PARTIAL과 보호26파일·중립배율6개를 그대로 유지한다.

최종 실제3언어/글자1.5배 포함 직접597·업적2682/긍정300·구v1~v6저장48·웨이브177·0121b228조건 넘침0·HP계산6검사 통과. Windows release EXE export 후 Computer Use로 어려움 선택→DAY1 승리→저장/정상종료→재시작/이어하기→설정 `난이도 · 어려움` 확인, 필수900×506캡처3장과 대응JSON 보관. 두 실행 오류0/종료0·작업Godot최종0. 직접 이미지 누적15장 한도, 실제 사용자 프로필9파일 해시 불변. 생성 메타데이터143개만 정리하고 원래surface UID는 보존했다. 정책 `-BaseRef main` PASS(2,916파일·121커밋). 영어 로컬 커밋만, push/태그/main/Steam/보호 출시 폴더 변경0. 전체 검수 NOT_REQUESTED. **다음: 사용자 확인 대기. 0137 자동 진행 금지.**

---

### 과거 체크포인트 — 아래 난이도 진행 기록은 위 최종 결과로 대체됨

## 2026-10-21 V131 난이도 0136 / 진행 중 · 사용자 확인 대기

쉬움1차10/10 무재도전 완주·최종/승리전투최저HP100%·DAY29무전투10/10으로 목표PASS. 어려움1차10시드 실행 중이며 전체0136 완료 판정은 아직 보류한다.

재부팅 후 재개: 기존 완료4시드 보존·5번째DAY23 정확RNG복구·6번째새게임완주, 쉬움6/10 무재도전·최종HP100%. 시드별 엔진 종료로 자원 누적을 제한한다. 다음회차고정·설정표시·한줄설명 보완 후 직접597·업적2682/긍정300·구저장48·웨이브·0121b228조건 넘침0 통과. 남은 쉬움4/어려움10과 최종EXE3장·정책·최종커밋은 진행 중이다. 아래 초기 체크포인트와 역사적 실패는 보존한다.

[진행 인계](V131_DIFFICULTY_2026-10-20.md). 중앙 배율·새 게임 선택·설정/일시정지 표시·v1~v6 저장 호환·3언어 구현. 직접381·구세이브48·업적1698·0121b228조건 넘침0 통과. 표시 보완 후 직접 검사 재실행 필요. 1차10시드×쉬움/어려움 측정 중이며 미판정이다. 실제 EXE는 난이도 화면/이름 입력까지 확인했고 Computer Use 시간 초과로 DAY1 전투·저장·재시작 미완료다. 보통0135 미달 상태는 보존한다. 구현 체크포인트 `d9400471`, 최종 완료/PASS가 아니다. push/main/태그/Steam/사용자 세이브/보호 출시 폴더 변경0. 진행 중 Godot1개, 종료 전0개 확인 필요. **사용자 확인 대기.**

---

## 2026-10-21 V131 보통 밸런스 0135 / PARTIAL · 사용자 확인 대기

[인계](V131_BALANCE_BASE_2026-10-20.md), [증거JSON](V131_BALANCE_BASE_EVIDENCE_2026-10-21.json), [변경25경로](V131_BALANCE_BASE_FILES_2026-10-21.txt).

두 조정 라운드 완료. 재제작54종·1.4배 유닛·최종 타격감 기준 새 게임10시드에서 **완주9/10(무재도전4/10), 곡선11/27로 목표24일 미달**이다. DAY30 추천8/9·HP82.69%=집중8/9·HP82.69%, 전열/최종선 몰아넣기0/9다. DAY30 목표60~80%·HP35~55%보다 쉬우므로 보통 기준은 미확정이다.

정산 전HP/당일 순피해 분리, 퐁당 판정 구분(18전투 실제 무응답/몸체 관통0), DAY30 합법 추천, 0136용1배 불변 배율 접점을 적용했다. 저장·B01 두 시드·명령24전투·교전18전투 및 실제EXE 조작을 확인했다. 실제EXE는 승패/HP/148.45초가 같으나 스킬66 대67 차이를 남겼다. 코드 SHA `72a22d55fd4e7119dc5bf6f9fdd8b7b5e206559a` 이후 인계 문서만 변경한다.

저장소 정책 `-BaseRef main` PASS/exit0(06a4c895 기준2,891파일·116커밋). 이는 밸런스 목표 FAIL을 대체하지 않는다. 한글 인코딩은 인계 문서만 UTF-8로 수정했다.

**NEXT: 추가 조정 또는 목표 변경을 헤드가 결정. 사용자 확인 대기. 0136/0137 자동 시작 보류. 전체 PARTIAL/최종 목표 판정exit1.** 로컬 커밋만 사용했고 push/Steam/main/태그/사용자 세이브/보호 출시 폴더 변경0. DAY29 전투없음, 보호 데이터·글꼴24파일 불변, 종료 Godot/EXE0개. 별도 전체 검수는NOT_REQUESTED.

---

## 2026-10-21 V131 타격감 단계5 최종 / 사용자 확인 대기

[최종 인계](V131_COMBAT_FEEL_FINAL_2026-10-20.md), [0135 수치·순서 전달 JSON](V131_COMBAT_FEEL_FINAL_EVIDENCE_2026-10-21.json).
효과 우선순위/공간·동시 상한,180ms 같은 종류 숫자 묶기,3언어 타격 효과 강도(끄기/보통/강하게)·접근성 우선·설정 복원/취소를 적용했다. 그림/음원/수치/쿨다운 변경0. 같은 DAY30 C 단계5 전후173.3500초·HP845·승리·14개 down 목록/시각/순서 동일. 제품·도구 SHA `584b395c52b258bf86683a75d4562d1c433ddee3` 이후 인계 문서만 변경한다.
직접·관련1721 PASS, 최종 import 오류/경고0. 실제 EXE DAY27 D/C·DAY30 D/C에서 전체 추적과 같은 최대 적11/10/11/8을 측정했다. 기본 Vulkan DAY30 C60.029/D59.997FPS, p95 17.628/17.055ms. DAY30 D 동기화 해제144.370FPS/p95 11.166ms로 처리 여유 확인.0134 DAY27 문서59.89FPS/p95 36.96ms는 다른 조건/원시 부재를 명시했다.
같은 DAY30 C 튜닝 전→후 효과26→10·숫자18→13·번쩍임5→4·몸 중심 효과 사각형 최대16→4층.1.3.0 f048a2b2 대비 일반/대규모 GIF2개는 `tmp/v131_feel/final/`에 있다. 실제 EXE 설정 목록·강하게 미리보기·취소 복귀 확인, 직접 이미지10장/960px 이하. 자연 C30 외 D/27일은 QA 부하 장면이며 밸런스 성적으로 쓰지 않는다.
정책 main 기준 PASS/exit0(2871파일·112커밋), 출처 오류0. 검사 후 인계 문서만 변경했다. 로컬 커밋만, main/태그/push/Steam/사용자 세이브 수정0. 전체 검수 NOT_REQUESTED. 기존 surface UID 보존·종료 Godot0 확인. 다음: **사용자 확인 대기**, 이후0135는 헤드 명시 투입.

---

## 2026-10-21 V131 푸딩 채도 0.87 / 사용자 확인 대기

[최신 푸딩 조정·검증](V131_PUDDING_SATURATION_2026-10-21.md), [0147d 인계 추가 11절](V131_REDRAW_CONNECT_2026-10-21.md).
사용자 08:42 명시 예외로 푸딩 재제작 프로필만 런타임 채도 0.87. 원본 PNG·모리·다른 유닛 보존. 실제 EXE 0147d 동일 조건: 푸딩 72.059%→62.617%, 주변 47.041%, 차이 +15.576%p. 모리 62.087% 불변·캡처 픽셀 동일.
전후 캡처 각960×540은 tmp/v131_redraw/final/pudding_sat/before.png·after.png. 직접 열람·관련11,637+816검사·HSV/알파/형상·PNG해시 PASS. 구현/검증 SHA d29d280b347a8f77531672b9f10839993fd309a9, 이후 문서만 변경. 전체 검수 NOT_REQUESTED.
main 기준 저장소 정책 PASS/exit0(2,862파일·108커밋), Godot/Mawang 종료0개. 로컬 커밋만, push/main/태그/Steam 없음. 기존 surface UID 보존, 원격 최신성 미확정. 다음: 사용자 확인 대기.

---

## 2026-10-21 V131 Claude 폭 교체·통합 정책 PASS / 사용자 확인 대기

[최신 결과 11절](V131_DIALOGUE_CLAUDE_APPLY_2026-10-21.md), [입력·검증 증거 width_fix](V131_DIALOGUE_CLAUDE_EVIDENCE_2026-10-21.json).
지정 width_fix.json 7문장을 UTF-8 바이트 그대로 적용하고 미러 4개 동기화, provenance=claude_width_fix. Codex 대사 작성·수정 0자, Gemini/외부 API 0회.
verify 오류 0, 실제 원문 대비 폭 188,848배치 초과 0·0121b 넘침 0, 분기 216장면/768경우/19,469확인·Python 20개 PASS. 이전 0160e와 0147d의 대사 폭 차단은 해소됐다.
텍스트 제품·도구 `41045536`, 텍스트 최종 `2ecdbc83`을 0147d `37c80003` 위 codex/v131에 병합했다. 통합 검증 SHA `e9b34367d005d2b367b5a2695cf1c4a4ba7423fa`.
`./tools/ci/ValidateRepositoryPolicy.ps1 -BaseRef main`: PASS/exit 0, 2,859파일·103커밋. 이후 인계 문서만 수정했다. Final review result: TARGETED_PASS, 전체 검수 NOT_REQUESTED.
기존 text .import 3개와 v131 미추적 surface UID 보존. Godot 종료 0개. 로컬 커밋만, push/main/태그/Steam 조치 없음. 원격 최신성은 조회하지 않았다.
다음: 사용자 확인 대기. 아래 이전 PARTIAL 기록은 역사적 결과이며 최신 폭·정책 상태는 이 절을 따른다. 0147d 아트/GIF의 사용자 취향 확인까지 대신 완료한 의미는 아니다.

---


---

## 2026-10-21 V131 ??? 54? ????? ?? / PARTIAL ? ??? ?? ??

[??????EXE??????? ??](V131_REDRAW_CONNECT_2026-10-21.md), [?? ?? GIF](../../tmp/v131_redraw/final/comparison.gif), [?? ?? ??](V131_REDRAW_CONNECT_FILES_2026-10-21.txt). `codex/v131`, ??108b8c53, ??/?? `ec32476899e30283a29674bdae5a24a74612e7e4`. art7117a474? text68afd138? merge commit?? ????. batch3 completion-index?54?+???3?=57?/114?? ??, ??57????enabled ?? ??. ???c3 ??5? ????? ?? skill2? ?? ??? ????. ?? ?? ??? ??/?? ??? ?? ??? ????.

??12??14,996?????DAY1/10/20/30 ??8?746?? PASS. ?? ?? JSON ?? ??, DAY30 FPS60.1584?60.1862/p95 17.075?17.225ms. ?? EXE ?? ??124???/??0, GIF14,667,296bytes?60?????? ?? ?? ??. ?? ?? EXE2?/??0??1?, ??72.059%???62.087%???47.041%? +25.018/+15.046%p, ? ?? ??0. ???989??SOURCE58? ? ??114??? ?? ??0.

**?? ??179 UTF-8 ???Python20???19,469 PASS??, ?? ? ??7 UID/??5 UID68??(??11px)? ?? ???? ?? PARTIAL??.** ?? ??0. ?? ??? ?? UI? ?? CSV? ??54?? ?? SHA? ??? ?? ????. ?? ?????? ??0. PARTIAL? TARGETED_PASS? ??? ??? ?? ??? ??? ??? ???. ?? ?? ??/?? ?? ??/?? ?? ??? ?? ?? ObjectDB ??? ?? ??? ????.

?? surface UID???? ?? ??, ?? ??1/??0. ?? ?? ????push/fetch/PR/main/??/Steam0, ?? ??? ???. ?? ??/?? ?? ???/?? ???? NOT_REQUESTED. **??: ??7? ?? ?? ? GIF??? ?? ??? ?? ??.**

---

## 2026-10-21 V131 스프라이트 재제작 배치3 / TARGETED_PASS

[배치3 인계](V131_REDRAW_BATCH3_2026-10-21.md): 신규 적 후반부·보스·특수17종과 앞 배치 미완료5종을 제작했다. 비활성 후보22종·44시트·264줄·1,232프레임, 제작 미달0줄이다. 비파일럿54종·108시트의 최신 채택 위치는 `assets/source/imagegen/v131_redraw_batch3/completion-index.json`에 모았다. Godot·런타임 연결·다른 worktree 수정·push 없음. 직접 열람15장, 최대변960px. 포자 인형 교체 스킬2줄은 수치 크기 검사에 통과했으며 열람 한도로 헤드의 최종 시각 확인이 필요하다. 다음은 헤드 검토 후0147d 연결·게임 검증이다. 아트 SHA `7a08a4c704bfd9bf698ccaebe6641b8a6297d4a5`.

종료 저장소 정책도 PASS/exit0(783파일·3커밋)이다. 관련12테스트, 원본303개·프레임1232개·보호51파일 검사 통과. 검증 SHA 이후 변경은 핸드오프 문서뿐이며 기존 미커밋 파일은 보존했다.

---

## 2026-10-21 V131 스프라이트 재제작 배치2 / PARTIAL · 적14종 완성 / 2종2줄 인계

[배치2 제작·검증·제약 인계](V131_REDRAW_BATCH2_2026-10-21.md), [원작/바이블16종 묶음](../../tmp/v131_redraw/batch/batch2/bibles-review.png), [로컬 검토 안내](../../tmp/v131_redraw/batch/batch2/REVIEW.md), [비활성 프로필 초안](../../assets/source/imagegen/v131_redraw_batch2/profile-draft.json). `codex/v131-art`에서 로컬 v131 최신108b8c53을482077d5로 먼저 병합했다. 아트·도구·검증 SHA `7c6e0e7b4a940e56855f778acc5047c25b55872d`. 원본244장·줄 후보228개 중190줄/884프레임 통과, 적14종 양방향 완성·후보시트30장/840프레임. 기존 라이브 JSON 유지, 신규 연결0·Godot0·v131 worktree 수정0. 연결은0147d다.

미달은 explorer SE attack(높이19.8675%>12%)과 royal_scout SE skill(몸체에서20px 넘게 떨어진 조각), 각각 초기1+재생성3회 소진이다. 두 종의 NE 시트만 보관하고 incomplete_profiles의 등록 적격을 false로 뒀다. 장부 SE공격 몸체 축소는 첫 후보를 영구 미채택하고 attempt2를 확대 확인해 해결했다. SOURCE16종·관련12테스트·원본244해시/알파·초안/시트 검증 PASS, 발 오차·셀 경계·저알파 잡음0. 직접열람14장/모두960px 이하. 실제 게임·전체 회귀/플레이/별도 전체 검수는 미실행이다.

영어 로컬 커밋만, push/fetch/PR/태그/main/Steam0, 원격 최신성 미확정. 기존 font import·배치1 찍찍단 미커밋 원본 등51파일 해시 보존. 이번 배치 새 원본은 모두 커밋했다. **다음: 헤드 검토·0147d 연결 검증, 배치3 적17종과 이번 미달2줄. 기존 배치1 미달3종4줄은 별도 이월이며 재시도하지 않았다.**

---

## 2026-10-21 V131 스프라이트 재제작 배치1 / PARTIAL · 18종 완성 / 3종4줄 인계

[배치1 제작·검증·제약 인계](V131_REDRAW_BATCH1_2026-10-21.md), [원작/바이블 묶음](../../tmp/v131_redraw/batch/batch1/bibles-review.png), [로컬 검토 안내](../../tmp/v131_redraw/batch/batch1/REVIEW.md), [비활성 프로필 초안](../../assets/source/imagegen/v131_redraw_batch1/profile-draft.json). `codex/v131-art`에서 사용자10/20 22:21 지시에 따라 `codex/v131`의7623ad83을 fast-forward 병합하고 동료21종 제작을 시도했다. 콘텐츠/도구 검증 SHA `82b30522b5ea16e084135ecc6a5b27c4d4089cd5`. 원본352장·줄 후보330개 중248줄/1,156프레임 통과, 완성18종·후보 시트38장. 기존 live JSON·게임 코드·데이터 동일, 신규 프로필 연결0·Godot0·v131 worktree 수정0. 연결은0147d다.

미달은 미미SE대기·찍찍단SE/NE공격·푸딩SE대기4줄이며 각 초기1+재생성3회 소진했다. 다음 배치로 넘기고 기준을 낮추거나 미달 포즈를 채택하지 않았다. 출처20종·Python12·통과 줄/시트 검증 PASS, 전체 배치 판정은PARTIAL이다. 쉿 SE대기 마지막 프레임의 뒷모습 오류는 마지막 허용 후보로 수정·직접 확인했다. 직접 열람15장 중 초기가이드1장1536px 크기 이탈을 기록했고 이후14장은960px 이하. 실제 게임 재생·flip·크기/타이밍·전체 플레이/전체 검수는 미실행이다.

영어 로컬 커밋만, push/fetch/PR/태그/main/Steam0. 기존 font import 변경 보존. 완성 방향 시트가 없는 찍찍단22원본은 허위 Runtime 출처를 붙이지 않고 이 worktree에 미커밋 보존하며 `rat-union-carryover.json`으로 인계한다. 적33종은 배치2 일반16 / 배치3 17(보스·특수 포함) 명세만 준비했다. **다음: 헤드의18종 검토·0147d 연결 검증, 미달3종4줄 다음 배치 재설계.**
---

## 2026-10-20 V131 0147b 캡처 비율 교정 / TARGETED_PASS · 사용자 확인 대기

[원인·단계별 측정표·일반 EXE·이전 자료 영향 인계](V131_CAPTURE_ASPECT_2026-10-20.md), [수정 비교 GIF](../../tmp/v131_redraw/pilot2/comparison_fixed.gif), [원작 정지](../../tmp/v131_redraw/pilot2/still_fixed_before.png) / [재제작 정지](../../tmp/v131_redraw/pilot2/still_fixed_after.png). `codex/v131`, 시작 `7623ad83`, 구현·검증 `2679dd96372daffddf8ece23a2e1a2ce1ae82c8a`. 0147b가 별도 공격 객체를 만들어 실제 유닛의 시계는 -1인 채 옛 찌그러짐/회전을 재적용한 것이 원인이다. 기존 고브 비율 최대 원작1.337/재제작1.339배, 수정 후1.000배. 900×506→899×506의 약0.062% 캡처 비율 차이는 부차적이었다.

실제 유닛 시계로 촬영하고 창1280×720·비율 유지 축소를 적용했다. 일반 Main/GameRoot release EXE에 계측 관찰 노드만 부착해 **1280×720 창·1920×1080 전체화면, 원작/재제작 모두 시트 비율1.000000** 확인. 게임 유닛/프로필/셰이더/쿼터뷰 코드 수정0. 직접876+기존599 PASS, 11개 스크립트 파싱PASS, 최종 export2종·EXE8조건 종료0/오류·경고0, 1,152개 측정. GIF960×294·48프레임·10,535,119bytes, 같은 장면 정지2장960×540. 이전 stage1~4/color_a2/scale은 작은 캡처 반올림 영향만 공유하며 재촬영하지 않았다. **기존0147b GIF의 형태 판단은 새 GIF로 대체한다.**

초기 계측 실패와 일반 EXE 관찰자 시작 실패는 인계에 분리 기록했다. 직접 열람4장/최대960px·엔진 직렬1/최종0. 기존 미추적 shader UID 보존, 영어 로컬 커밋만. push/fetch/PR/태그/main/Steam·사용자 저장 수정0, 원격 최신성 미확정. 전체 회귀/전체 플레이/전체검수 NOT_REQUESTED. **다음: 새 GIF·정지2장으로 파일럿 사용자 확인 대기. 54종·다른 패킷·출시 자동 진행 금지.**

---

## 2026-10-20 V131 스프라이트 재제작 파일럿2 / TARGETED_PASS · 사용자 확인 대기

[완료·검증·출처·54종 추정 인계](V131_REDRAW_PILOT_ANIM_2026-10-20.md), [실제 EXE 원작/재제작 GIF](../../tmp/v131_redraw/pilot2/comparison.gif), [제작 규격](../../assets/source/imagegen/v131_redraw/PILOT2.md). 사용자 바이블 승인 17:23을 적용해 고브·핀·다리 트롤 36줄/168프레임·SE/NE 시트6장을 연결했다. art `c5ab283e` → v131 merge `21f5e1f7`, 최종 제품/도구/검증 `1caaee984232f19d547573291c604b9d2287dce9`. 알파 연결 영역 분할·256칸·발232·원본/프롬프트/출처·원작6시트 보존·종별 enabled 한 줄 복귀. 트롤은 판자 내려치기, 43후보/최종 미달0. 0147a의 승인대기·분할/출처 실패는 이번 파일럿에서 해소했다.

직접599·관련 회귀2,539·Python12 PASS. 실제 전후 Windows EXE 각12검사·48캡처·종료0·오류/경고0, 3종 능력치/쿨다운/사거리/160ms 타격/420ms 공격 구간/1.4배 높이 동일. 동일 시드 DAY1/10/20/30 총8회 완주, 시간·단계·승패 전후 완전 일치. 시간 도구의 종료 ObjectDB 경고는 DAY1/20/30 전후 각1건으로 별도 기록했다. 전체 플레이/전체 캠페인/별도 전체검수 NOT_REQUESTED. 직접 열람10장/최대960px, 이 작업 엔진 직렬1/종료0.

저장소 정책 PASS(163 final files/10 commits)·출처 오류0. 로컬 영어 커밋만, push/fetch/PR/태그/main·Steam·사용자 저장 수정0. 기존 v131 미추적 shader UID와 art의 기존 font import 변경 보존. 원격 최신성 미확정. 나머지54종은648줄·약774호출(계획700~900)/3~5근무일 추정이며 자동 제작하지 않는다. **다음: 사용자 확인 대기.** [검토 안내](../../tmp/v131_redraw/pilot2/REVIEW.md)의 비교 GIF와3종 전 애니 접촉 시트를 보고 헤드가 수용·54종 착수를 결정한다.

---

## 2026-10-20 V131 캐릭터 바이블 파일럿(0147a) / PARTIAL · 사용자 확인 대기

[바이블·공격 줄·측정·미해결 인계](V131_REDRAW_BIBLE_PILOT_2026-10-20.md), [원작 비교](../../tmp/v131_redraw/pilot/original-vs-pilot.png), [공격 원본3줄](../../tmp/v131_redraw/pilot/attack-original-review.png). 별도 `codex/v131-art` / `mawangseong-v131-art`, 기준 `5e3906d9`, 아트·검증 `76990108fd6c38f4f6d406368ee01ee8d9944b8a`. 고브·핀·다리 트롤의 원작 외형 기반 정면/SE/NE 바이블3종·7색·특징·크기, 256칸 가이드, SE 공격6프레임 한 줄3종을 GPT 내부 image_gen으로 만들었다. 바이블3+핀 방향/채도 수정1+공격3=7호출, 전부 native transparent alpha. 공격은 종당1회만 생성했다.

필수 검토본7장·직접 열람13회/최대960px, 원본7해시·알파10PNG·단일 출처10이미지·18칸 측정 무결성PASS. 높이 편차8.955/5.442/5.509%, 발 대리값 범위3/2/3px. 그러나 원본 등분선 점유396/648/759px로 **고정6칸 분할3종 모두FAIL**이며 조립 시험에는 이웃 프레임 조각이 보인다. 해당 시험 시트는 미채택·연결 금지. SOURCE.md는 실제 런타임이 없어N/A를 기록했고 현행 정책은 source-only를 지원하지 않는다. 전체 상태partial, 보관 무결성만TARGETED_PASS. Godot·게임·런타임/scripts/data·push/fetch/PR/태그/Steam0. **사용자 확인 대기.** 바이블 승인 뒤 헤드가0147b를 투입하며 분할 실패·정책 제약을 먼저 해결한다. 다른 진행 작업은 자동 재개하지 않는다.

---
## 2026-10-21 V131 ?? ?? ?? ?? ?? / PARTIAL ? ??? ?? ??

[????? UID???](V131_DIALOGUE_CLAUDE_APPLY_2026-10-21.md), [?? CSV](V131_DIALOGUE_FULL_COMPARISON_2026-10-21.csv), [????? ? ??](V131_DIALOGUE_CLAUDE_EVIDENCE_2026-10-21.json), [? ?? 7 UID](V131_DIALOGUE_CLAUDE_ISSUES_2026-10-21.json).

??? 10/21 ??? ?? ??? ?????? ??? ????. **Gemini/?? API ??, ??? ?? ??, Codex ?? ????? 0?.** ?? 46??? 169??? argon_fix 10??? ??? ????. ?? 11,076? ??? ?? ??? ?? 2,790?? ????. ??? pending 7,042?? reviewed_keep, ?? ? ?? ?? 3,855?? reviewed_ok. ?? ?? 528?? ?? 10?? ??? ??? ??? 518??. ?? ? ?? 28?? ??? ?? ???? ????.

????? SHA `e22ed301e8f686fe4c2083820171e747a2ffb267`, ?? `72ca0f43664c5f6e25927289b2dabfca47a0eb79`. ?? 179 UTF-8 ?????/??/???/ID ?? ? ??? ?? ?? ??. Python 20????? 216??/768??/19,469????? EXE 37?? PASS, 960?540 ? ?? 2? ?? ??. **0121b 188,848?? ? 5 UID/68???? ?? ?? ? ??(?? 11px), ?? 0. ?? ???? 7 UID ??? ?? PARTIAL. ?? ????? TARGETED_PASS ??.** ?? ??? FAIL/??1: ? ?? ??? PARTIAL? ????? ??? PASS/TARGETED_PASS ?? ??? ???? ???. ?? ?? ????? ?? ?? ????2? ???.

?? ???. ?? import 3? ??, Godot ?? ?? 1/?? 0. ?? ??? ?? ?? ??. push/main/??/Steam/codex/v131 ?? ??. **?? ?? ?? ??. ??? ?? UID? ? ??? ????, ??? 0147d?? ?? ????. ??? ?? ??.**

---

## 2026-10-21 V131 대사 전체 적용 / PARTIAL · 크레딧 충전·사용자 확인 대기

[전체 결과·장면별 비교](V131_DIALOGUE_FULL_2026-10-21.md), [전체 대조 CSV](V131_DIALOGUE_FULL_COMPARISON_2026-10-21.csv), [응답 원문·해시 증거](V131_DIALOGUE_FULL_EVIDENCE_2026-10-21.json), [남은 7,211개](V131_DIALOGUE_FULL_REMAINING_2026-10-21.csv).

`codex/v131-text`, 시작 `4d8dd2176b1fcdc5975f2e65597161dbaaaea0b3`, 최종 제품·도구/검증 `6a4ab18b2bec6ec472b8f6e75d9737453a26df32`. 사용자 10/21 00:20 승인대로 `models/gemini-4-argon`만 작성, Codex 대사 작성·편집 0자. 최초 인벤토리 보충 포함 11,076개 중 **3,865개 적용 / 7,211개 미처리**. 변경 528개·원문 유지 3,337개(처리분 13.66%/86.34%). 0160a2 원문 복원 후 승인 0160d 30개 전부 적용. 316회 호출·7,759,292토큰, 캐시 할인 반영 추정 **$17.505651**.

최종 적용분 길이·토큰·용어·원문 응답 SHA 오류 0, 실제 0121b 188,848배치/폭 초과·넘침 0, 스토리 216장면/768분기 19,469확인·대화 소유권 172확인·Python 20검사 PASS. 실제 Windows EXE 25확인/오류 0·960×540 캡처6장 직접 열람. 전체 자연 캠페인 완주는 미확인: 동일 자동 배치/시드로 변경 전·후 모두 DAY5 두 번 패배했고 승패/HP투영이 같다. 기존 통합 검사 58단언은 양쪽 PASS이나 종료 리소스 1개 경고/오류도 양쪽 동일하다.

**전체 완료 아님.** HTTP 402 선불 크레딧 소진이 8회 지수 재시도 후 지속됐다. 실제 글꼴 폭이 늘어난 간체 6개는 원문으로 복원했고, 재요청 여유가 남은 3개는 미처리에 포함했다. 충전 확인 후 남은 범위를 같은 작성자로 재개하고 추가 적용 후 관련 검증을 갱신한다. 처리분만 TARGETED_PASS이며 위 SHA에만 유효하다. 기존 import 3개 보존. 로컬 커밋만 수행했으며 push/병합/태그/Steam/개인 저장 변경 0. 전체 회귀·전체 실플레이·별도 전체 검수는 NOT_REQUESTED. **사용자 확인 대기.** 병합은 헤드 별도 지시.

---

## 2026-10-20 V131 대사 파일럿 3차 — 아르곤 단독 / 사용자 확인 대기

[한국어 20줄·영어/중국어 각 5줄의 원문/3차 비교](V131_DIALOGUE_PILOT3_2026-10-20.md),
[실제 프롬프트·생성 응답 원문·각 줄 SHA-256·사용량](V131_DIALOGUE_PILOT3_EVIDENCE_2026-10-20.json).
`codex/v131-text`, 기준 `ecd1a7bad28ea12989db346a86c655363b25bc18`.
사용자 10/20 23:50 결정에 따라 자연스러움 1순위·위트 2순위, 모든 대사 문장은 `models/gemini-4-argon` 출력 그대로다.
Codex 대사 수정 0자. 이전 0160c의 Codex 재편집과 B 추천은 이번 결정으로 대체한다.

세 장면 전체 문맥·캐릭터 성격·0160c 아르곤 초안의 좋은 예/editorial 나쁜 예를 프롬프트에 제공했다.
장면 단위 3회 호출, 자동 실패 0·재요청 0·실패 후 원문 대체 0. 원문 그대로 반환한 7줄도 그대로 채택했다.
30키 동일·각 언어 길이 제한·숫자·고유명·토큰·개행 검사와 실제 응답/보고서 문자열·SHA-256 대조 통과.
입력 51,793/출력 1,368/합계 53,161토큰, 공식 단가 기반 추정 $0.117266 (청구서 확인값 아님).

Godot·게임·빌드 실행 0, 게임 데이터 적용 0. 전체 회귀·전체 플레이·별도 전체 검수 NOT_REQUESTED.
이번 docs/handoff 3파일만 로컬 커밋, 기존 import3개 보존. push/fetch/PR/main/태그/Steam 변경 없음.
로컬 main=origin/main만 확인했으며 원격 최신성은 미확정이다.
**사용자 확인 대기. 전체 적용 0160b는 사용자 확인 후.**

---

## 2026-10-20 V131 대사 파일럿 2차 — 개그 강화 / 사용자 확인 대기

[한국어 20줄 원문·1차·A·B 비교와 5줄 선택 요약](V131_DIALOGUE_GAG_PILOT_2026-10-20.md),
[캐릭터 개그 성격표](../design/v131/character_comedy.md),
[후보 50개·정적 글꼴 폭 검증](V131_DIALOGUE_GAG_CHECKS_2026-10-20.json).
codex/v131-text, 시작 d554202cf8d4219c54174ae2bcd640de7423f131,
구현·표적 검증 bfd782ee28ac88a617207661f56809ccbb22fc0e.
DAY1 첫 회의 8줄·니아 첫 등장 6줄·퐁당 연못/월세 6줄을 A(보통)/B(강하게)로 작성했고 영어·간체 B 각 5줄을 포함했다.
지정 Gemini 4 Argon 초안을 Codex가 새 펀치라인과 장면 안 되받아치기로 편집했다.
기본 추천 B. 한국어 “첫 도난은 내가. 넌 피해자.”, “내 위엄은 방수다!”→망토 반격처럼 변화가 보이는 후보를 비교한다.

글자 수·고유명·숫자·토큰·개행·지원 문자·기존 원문 출처 검사, 동봉 글꼴 18~46px 1,450비교 초과0,
Python 직접 검사13개 PASS. 정적 글꼴 폭만 확인했고 Godot 조판·실제 UI는 미검수다.
**Godot 실행0, 빌드0, 2차 게임 데이터 적용0. 사용자 A/B 선택 전 0160b는 헤드 투입 대기.**
로컬 구현·문서 커밋만, push/PR/main/태그/Steam 변경 없음. 기존 import3개 보존.
이 항목은 지정 로컬 분기의 파일럿 기록이다. main=origin/main은 로컬 참조만 같으며 원격 최신 조회는 하지 않았다.
전체 회귀·전체 플레이·별도 검수 에이전트 NOT_REQUESTED. **사용자 확인 대기.**

---


## 2026-10-20 V131 ?? ??? ??? / TARGETED_PASS ? ??? ?? ??

[3?? ????????? ??](V131_DIALOGUE_PILOT_2026-10-20.md), [?? ??](V131_DIALOGUE_PILOT_CHECKS_2026-10-20.json). codex/v131-text, ?? 0031361f6452540a25307df854601c19ed05b71f, ????? 82364ab461d4ef2129da323fd7de1a454c711518. ?? ??104? ????? ??0. ?? ??400? role ????? ??, ?? ?? ?? ??? ?? ? ??(156/156). ??115%??1px ??? ??1??? ?? ??, ??103??/53?? ??. 3??????2,388?0121b ??912/??0?Python9??? ??156??? ??, Windows release EXE12??/??3?960?540/??0. ?????59,114? ???????????/??/?? ??, ? ??0. ?? ?? ????push/PR/??/Steam/???? ??0, ?? import3?? ??. ?? ????? ?????? ?? NOT_REQUESTED. **??? ?? ??. ?? ??0160b? ?? ? ??? ??.**

---

## 2026-10-20 V131 타격감 단계4 / TARGETED_PASS · 사용자 확인 대기

[스킬·결정타 연출과 검증 인계](V131_COMBAT_FEEL_STAGE4_2026-10-20.md), [실제 EXE 대표 GIF](../../tmp/v131_feel/stage4/after-showcase.gif), [DAY30 GIF](../../tmp/v131_feel/stage4/after-day30.gif). `codex/v131`, 시작 `2d46f32d`, 최종 제품·출처 `d4406f8b612dc4fdac9d7d39ce3ae7ece01dbc46`(기능·검증 `c89e4e5a`). 스킬50ID·바닥/140ms 차징·추가 표시 히트스톱·3%/120ms 지도 줌·400ms 표시 슬로모션·옥좌 붉은 경고/기존 경보음/1.25초 제한·650ms 특수 적 표시와 reduce를 연결했다. 새 GPT 투명 아틀라스1장과 원본/정확한 프롬프트/SOURCE.md/알파1~8 정리 전후 감사를 보존했다.

직접155·관련2,000 PASS, 동일 저장/시드 DAY1·10·20·30 비교373개씩 PASS. 전투 기록 시간·옥좌HP·승패 차이0, 결과 화면 추가 대기 실측406.903ms. 즉시 스킬의 판정은 유지하고 추가 효과만140ms 뒤 표시한다. 바닥 원은 장식용이며 기존 대상 미리보기가 권위다. 실제 EXE 전후125/127검사·export·정상 종료는 오류/경고0. 최종 DAY30 FPS 전60.2376→후60.1623, p95 전17.146→후17.167ms. 자연 전투 FPS와 별도 대표 장면을 분리했고 촬영용 정지 때문에 길게 남은 번쩍임은 촬영 시계 수정 후 양쪽 EXE를 다시 기록했다.

출처 문서의 버전 접두사 형식과 인계 한국어 인코딩을 정정했다. 지정 범위 출처 정책 **PASS·오류0**. 영어 로컬 커밋만, push/태그/main/Steam/사용자 세이브 변경0, 작업트리 clean·Godot 직렬1/종료0. 전체 회귀·전체 플레이·전체 검수는 NOT_REQUESTED. **다음: 사용자 확인 대기.** 단계5·밸런스·난이도·출시는 자동 진행하지 않는다. 이전 단계3 기록은 아래에 보존한다.

---

## 2026-10-20 V131 타격감 단계3 / TARGETED_PASS · 사용자 확인 대기

[시각 프로필 엔진·57종 이관·검증 인계](V131_COMBAT_FEEL_STAGE3_2026-10-20.md), [스키마와 도구](../design/v131/UNIT_VISUAL_PROFILES.md), [전 캡처](../../tmp/v131_feel/stage3/before.png) / [후 캡처](../../tmp/v131_feel/stage3/after.png). `codex/v131`, 시작 `3119da15`, 제품·검증 `ff8553dde03610783b663ec257200b1c55a01bf9`. 사용자10/20 15:39·15:45 지시에 따라 그림 없는 엔진 준비를 완료했다. 57종·81방향·1,296프레임의 시트/애니/타격·발사/pivot/표시 높이/HP·이름 선언, 미등록 하위 호환, hit/death/vanish 선택 슬롯, 새192/256 규격의 가상 종을 지원한다. 기존1.4배·강화 A·160ms 타격/420ms 공격 창·120ms 투사체 도착·피해/쿨다운/세이브는 불변이다. 새 그림·기존 그림 보강·타격 프레임 재판독0.

직접 **68,500 PASS**, 요청 범위 회귀 **2,318 PASS**, Python **8 PASS**. 12,960자세의 최대 좌표 차이는5.12e-13px(허용0.0001px), 기존 프레임 바이트 일치. 실제 EXE 전후124검사씩·오류/경고0, 원시79픽셀·최대1/255 차이지만 채널 허용1/255 초과0·앵커22개 일치다. 동일 변경 전 EXE 재실행에도 최대2/255 차이가 있어 원시 차이를0이라고 주장하지 않는다. FPS60.1745→60.1532(별도10초). 프로필 경로는 선언 형상/커버리지를 사용하고 텍스처 알파 추출은 미등록 대체에만 남는다. 구형 HP 위치 보존 자료로 현재 JSON은22.3MB이며 재제작 프로필에서는 해당 자료를 생략할 수 있다.

QA 표/접촉 시트/선택 알파 정리와 SOURCE.md 생성·실제 정책 자가 검증 도구를 완료했다. 기존 자산에는 알파 정리를 적용하지 않았다. 지정 범위 정책 **PASS·출처 오류0**. 영어 로컬 커밋만, 전체 회귀/전체 플레이/전체 검수·push/PR/태그/main/Steam/사용자 저장 수정0, Godot0. 계획서3장 완료 표시용 요약은 인계8절이다. **사용자 확인 대기**. 다음 몬스터·적 전체 재제작은 별도 작업이며 자동 시작하지 않는다.

---

## 2026-10-20 V131 타격감 단계2(0142) / TARGETED_PASS · 사용자 확인 대기

[이펙트·출처·검사·실제 EXE/FPS 인계](V131_COMBAT_FEEL_STAGE2_2026-10-20.md), [접촉 시트](../../tmp/v131_feel/stage2/contact-sheet.png), [전 GIF](../../tmp/v131_feel/stage2/before.gif) / [후 GIF](../../tmp/v131_feel/stage2/after.gif). `codex/v131`, 시작 `5e3906d9`, 제품·검증 `8aeedd12d985d739c09f527d42ec0543bd329e8d`. 사용자 지정 **유닛1.4배·강화 A** 기준으로 GPT 네이티브 투명10종×4프레임을 생성해 원본/정확한 프롬프트/SOURCE20개 path 필드·런타임10시트를 함께 커밋했다. 무기군·원소·재질·강타/막힘/사망 단일 데이터, 큰 강타 스파크, 핀 꼬리, 다운2프레임→적 연기/페이드·아군 회복형 몸체 유지. 고정 풀48/꼬리12·재사용·reduce 크기65%/밝기 기여55%. 판정/피해/쿨다운/120ms 투사체 도착/게임 난수/세이브 변경0.

직접812+기존708=**1,520 PASS**. 전후 실제 Windows release EXE/Computer Use F6·124/127검사·정상 종료0·최종 오류/경고0. DAY30 같은 위치·배율·최대 적9/관측17종, 캡처 없는10초 FPS **60.155→60.185**, p95 **17.426→17.315ms**. 새 효과 최대19·누락0, 별도48효과 부하10초 **60.177 FPS**. 짧은 표본이며 모든 장면의60FPS 보장은 아니다. 전후 GIF 각60프레임960×540·접촉 시트960×800, 실제EXE 사망/축소 확인. 초기 QA 컴파일/프로필 가드 수정·간헐 기존 접촉 검사 종료 자원 경고와 재실행 내역은 인계에 기록했다. 직접6회/960px 이하·Godot직렬1/종료0. **정책 검사 PASS·출처 오류0**, 최초 문서 커밋 `dfbbe72e`에서208 final files/20 commits 검사. 이후에는 정책 결과 문서만 갱신했다.

영어 로컬 커밋만, push/fetch/PR/태그/main/Steam/사용자 세이브 수정0. main/origin 로컬 기록은 둘 다 `d0e9436f`, 원격 직접 조회는 없음. 전체 회귀/전체 플레이/별도 전체 검수 NOT_REQUESTED. **다음: 사용자 확인 대기. 0143 이후·0135/0136/0137·출시/Steam 자동 진행 금지.**

---

## 2026-10-20 V131 색 조화 A 강화 / TARGETED_PASS · 사용자 확인 대기

[강화 A 구현·검증·제한](V131_COLOR_A_STRONG_2026-10-20.md), [4분할](../../tmp/v131_color_a2/comparison.png), [DAY27 혼전](../../tmp/v131_color_a2/day27-strong/scale-scene.png). 사용자 **15:04 “A 강화”**가 이전 방식 선택 대기를 대체한다. `codex/v131`, 시작 `97c1ce1a`, 제품·검증 `2b0e8f434ae59acafa6e4aefebb89344536d3a3f`. 원본 그림 그대로 환경색/채도/대비/감마·하이라이트 압축·횃불 방향 림광·강화 접지 그림자·상위10종 단일 표. **기본 ON**, 설정 **그래픽: 색 조화 켜기/끄기** 3언어·미리보기/취소/초기화/저장/로드. UI/숫자/VFX/0141 흰 플래시 제외. 판정·피해·쿨다운·캠페인 저장 변경0. B 제품 미연결.

직접3,014·크기/타격642·DAY1 OFF/ON 각4·EXE 비교974/각DAY27 3 PASS. 최종 EXE3회 종료0/오류·경고0. 원본/약A/강A/B 화면 채도·밝기 **55.79/42.31 → 50.21/39.00 → 47.54/35.80 / B45.75/36.46%**. GPU15종 실루엣100%, 대표6종 색 판별6/6. 15종 원본 팔레트 최근접13/15(녹녹/파파 기울기), 최소 분리 .529→1.946. 사람의 전종 인식 검증은 아니며 취향 확인 대기. 흰 플래시 합성 핵심99.948% RGB245이상·최대차4/255. DAY1 둘 다19.233333초·1,154틱·승리, DAY27 같은20초 HP/능력치/좌표 일치. DAY27 FPS59.829→59.773, p95 20.663→21.716ms, 최대 적9. 전체 검수 NOT_REQUESTED.

초기 전수 GPU fixture 네이티브 종료2회는 fixture 분리 후 최종3회 정상 종료로 재확인했고 인계에 기록했다. 정책 검사 PASS·출처 오류0. 직접 열람8회/960px 이하·Godot 직렬1/종료0. 영어 로컬 커밋만, 본 세션 push/fetch/PR/태그/main/Steam/사용자 세이브 수정0. 시작 main/origin 불일치였으나 종료 시 외부 동기화로 둘 다 `d0e9436f`를 가리킨다(본 작업 기준 유지·직접 원격 조회 없음). **다음: 사용자 확인 대기. 다른 작업·출시 자동 진행 금지.**

---

## 2026-10-20 V131 B ?? ?? ???(0146b) / ?? TARGETED_PASS ? ??0/144 ? ??partial ? ??? ?? ??

[??? ???????????51???](V131_COLOR_B_PILOT_2026-10-20.md). ???14:19 ?? **?? ??1.4 ???? ??B(?? ???) ??**? ?? ???? ????. ??0146a? A/B/C ?? ??? ? ???? ????. `codex/v131`, ??`9cebd76b`, ???????SHA `d6c73e41b314692fce2854cddae289f0c9d41b0e`, ????SHA `17953073df59dd4d91e3153c4bd05d304b21ec15`(?? ??SOURCE.md ??????? ????).

6?? ???SE/NE6??+???3??=144???????. ?? ??? ??? image_gen ????RGBA ???27??(???3?), ??????????????????? ??? ????. **432?? ?????, ??0/144?????144/144**. IoU??69?? ?????? ???? ???. ??9????27????????27?SOURCE?????1:1?????CSV? `assets/source/imagegen/v131_color_b_pilot/`? ?? ????. ?? PNG9/import? ????????????? ????. B ??? ????? A? ?? ????? ???.

??7???????144???1294?????/??642???WindowsEXE1306 PASS. EXE????/1.4/??ON ??/B2??? ???1????? `tmp/v131_color_b/`. **B ??? ?????? ??? ???? ??? ???.** ??13????960px, Godot??1/??0, EXE/export????0. import? ????UID??123(????????UID124???). ??????PASS??????????0. ???? NOT_REQUESTED. ???????, push/PR/??/main/Steam/????????0?????????.

??51??71??/72????, ??213~216????3~6?? ????. ???????100%? ????? ????? ???? ??? ???? ???. **??: ??? ?? ??. ???? ??? ??/??? ?? ?? ?? ?? ??? ?? ??? ?51?/0142??/Steam ???? ??.**

---

## 2026-10-20 V131 캐릭터–배경 색 조화 시제품(0146a) / A TARGETED_PASS · B/C 미채택 · 사용자 확인 대기

[색 조화 인계·제한·검증](V131_COLOR_HARMONY_PROTO_2026-10-20.md), [57종 팔레트 순위](V131_COLOR_HARMONY_PALETTE_2026-10-20.csv), [원본/A/B/C 비교](../../tmp/v131_color/comparison.png). `codex/v131`, 시작 `b3f02296`, 제품·검증 `b747f48ba2441f5693fd07d491b5fd062d3894f2`. 전체 적용 전 시제품이므로 A는 기본OFF(`debug/v131_color_harmony_prototype`). 원본 이미지 그대로 공통 ambient·채도/대비·래스터 접지 투영·추정 횃불 방향 림광을 조립했다. 해제 시 원래 재질로 복원한다. 게임 수치·판정·쿨다운·저장·원화 변경0.

0140 GIF의256색 양자화는 유닛 주변 채도를 약5%p 줄였다. 최종6종 비교의 평균 채도는 원본55.79→A50.21%, 색상 대리 판별6/6 유지. GPT 네이티브 투명 B6종은 `tmp/v131_color/`에만 보관하며 제품 미연결. **B/C 실루엣 겹침 평균78.24%(고브52.76·푸딩64.64)로 외형 보존 조건 미달, C 색상 판별5/6. 전체 요청은partial이며 B/C는 미채택 후보다.**

직접981·기존 크기/타격642·실제 Windows EXE 비교1,789검사 PASS. 원본/A DAY1은 모두19.233333초·1,154틱·승리. 정지6종2초 표본 FPS는 원본61.175/A61.384이며 밀집 성능 보장은 아니다. 최종export/EXE 오류·경고0/정상 종료0. 캡처960×540·합본960×640, 보수적 직접15장 이하·Godot직렬1/종료0. 영어 로컬 커밋만, push/fetch/PR/태그/main/Steam·사용자 세이브 수정0. main/origin 불일치·원격 최신성 미확정. 전체 회귀/전체 캠페인/별도 전체 검수 NOT_REQUESTED.

**다음: 사용자 확인 대기. 헤드가 A/B/C·강도를 선택한 뒤0146b 전체 적용을 별도 투입한다. B/C 선택 시 외형·알파·NE 재생성/검수가 먼저다. 이번 후보를 제품에 연결하거나0142/0135 이후·Steam을 자동 진행하지 않는다.**

---

## 2026-10-20 V131 유닛 크기·전투 카메라 단계1.5(0141s) / TARGETED_PASS · 사용자 확인 대기

[구현·비교 EXE·FPS/시간·회귀·가림 인계](V131_UNIT_SCALE_2026-10-20.md), [57종 원본 해상도 목록](V131_UNIT_SCALE_RESOLUTION_2026-10-20.csv), [1.3/1.5배 각2장 비교](../../tmp/v131_scale/REVIEW.md). `codex/v131`, 시작 `d8ca3ee8`, 제품·QA `87e4d9c9ff10e6a02fb3ed406904b78c6b726dc7`. 전투 표시만 기본1.4배/상수1곳, 일반·대형·보스 비율/목표 높이 상한192, 근접 군중 표시 분산·머리 HP/이름표의 화면 내 배치·확대 몸체 클릭·첫 교전 중심 최소0.86 시작 줌을 구현했다. 관리 크기·충돌32/48·경로·능력치/피해/쿨다운 데이터·수동 줌/미니맵/전체보기·세이브·그림/음원은 유지한다. 새 원화·필터0.

직접70·공용 타격/접촉/음향647=717검사 PASS. 기존 Step4 전투385검사 중4실패는 수정 전 원본에서도 동일 재현했다. 네 배율 Windows release export/총8장면 실행·종료0/오류·경고0. 기본1.4 평균 FPS DAY1 **59.960**, DAY27 최대 적9명 **59.828**, p95 **22.097ms**; 같은 배치의 기존 크기 대조군59.705/p95 21.033ms. 대조군에도 약100ms 단발 지연이 있어 전 프레임60fps를 보장하지 않는다. 같은 시점 HP/능력치/위치는 네 배율 모두 일치, 실제 DAY1 완료는 대조군/1.4 모두 **19.233333초·승리**다. 1.4 EXE의 아군 선택·집중 공격 대상·휠 줌·전체보기·문/다리 정지 배치 확인, 표시 바 화면 이탈/상호·몸체 사각형 겹침0. 캡처960×540·직접15장 이하·Godot직렬1/최종0.

영어 로컬 커밋만, push/fetch/PR/태그/main/Steam/사용자 세이브 조작0. main/origin 불일치·원격 최신성 미확정. 전체 회귀·전체 캠페인·별도 전체 검수 NOT_REQUESTED. 기본 줌의 소폭 원본 확대 후보7종은 목록만 남겼다. **다음: 사용자 확인 대기. 헤드가1.3/1.5 비교 후 기본1.4 유지/조정을 결정한다. 0146/0142/0143·0135/0136/0137·Steam 자동 진행 금지.**

---

## 2026-10-20 V131 공용 타격 시스템 단계1(0141) / TARGETED_PASS · 사용자 확인 대기

[57종 타격 프레임·구현·40쌍 시간표·실제 EXE/FPS 인계](V131_COMBAT_FEEL_STAGE1_2026-10-20.md). `codex/v131`, 시작 `4c92d67a`, 제품 `4ea5c36d`, 최종 QA/검증 `22679912706fbeed981d39f88f240bfef1512694`. 0140 사용자 승인(11:03) 뒤 전 종 공용 F3·임프 발사 동기·70/110ms 지역 정지/최대8유닛·현재 프레임 알파 흰색·찌그러짐/복귀·완주 VFX·분산 숫자/강타·막힘·회복·무기군 누락·지도 카메라를 연결했다. 은신 기본 공격 대체·왕관 연쇄도 실제 접촉과 동기화했다. 능력치/피해 계산/사거리/쿨다운 데이터·웨이브·세이브 스키마·그래픽/음원 파일 변경0. 원화 미판독55종은 명시적 F3 기본값이다.

관련3,301검사(직접572·교전244·저장1912+구42·B01 172+48·명령236·접촉/음향75) PASS. 10시드×DAY1/10/20/30 전후80전투 완료·오류/시간 초과0, 원본 시각 계산 대조8전투 일치. x1 평균초는 DAY1 **21.52→19.23**, DAY10 **145.57→158.17**, DAY20 **117.01→128.61**, DAY30 **182.83→180.88**. DAY30 승리4/10→8/10 등 결과도 바뀌므로 밸런스 불변/완료를 뜻하지 않는다. 0135 자료만 남겼다.

전후 Windows release EXE 실제 Computer Use F6 재생·종료0·오류/경고0. DAY30 적 최대8→9·관측 종16→17, 별도10초 FPS **60.140→60.172**, p95 **20.734→18.548ms**. 서로 다른 교전 중심의 짧은 표본이며 전역 성능 보장은 아니다. 전후 각60프레임 GIF와 원시 JSON은 `tmp/v131_feel/stage1/`에 있다. 직접8장/최대960px, 엔진 직렬1/종료0. [전 GIF](../../tmp/v131_feel/stage1/before.gif) · [후 GIF](../../tmp/v131_feel/stage1/after.gif).

영어 로컬 커밋만. push/fetch/PR/태그/main/Steam/사용자 세이브 조작0, 0135 잔여·다른 작업트리 보존. main/origin 불일치로 원격 권위 미확정. 전체 회귀·전체 캠페인·별도 전체 검수 NOT_REQUESTED. **다음: 사용자 확인 대기. 헤드 승인 뒤0141s→0146a 사용자 선택→0146b→0142 이후 투입. 0135/0136/0137·Steam 자동 진행 금지.**

---

## 2026-10-20 V131 전투 타격감 단계0(0140) / TARGETED_PASS · 사용자 확인 대기

[진단57종·수치 사양](V131_COMBAT_FEEL_AUDIT_2026-10-20.md), [실제 EXE·FPS·GIF·전체 변경 목록/인계](V131_COMBAT_FEEL_HANDOFF_2026-10-20.md), [전수 CSV](V131_COMBAT_FEEL_AUDIT_2026-10-20.csv). 사용자 지정 `codex/v130-final f048a2b2`에서 새 `codex/v131` / `task-2/mawangseong-v131` 생성. 제품·검증 `3825a030426fae39b1f032ad1c090e491e994c9c`. 고브 `mon_core_gob`와 일반 탐험가 `explorer` 상호 기본 공격만160ms F3판정·70ms양자지역정지·흰색GPT래스터·찌그러짐/7px밀림·1종접촉시트·숫자팝을 플래그로 분리했다. 기존 피해계산/쿨다운 값/충돌좌표/사용자 세이브 변경0.

몬스터24·적33종 실제 SpriteFrames 조회,직접/접촉/음향101검사 PASS. 전후 Windows release EXE에서 Computer Use F6 재생·정상 종료0/오류0,같은 통제된 DAY1 두 유닛 장면 FPS59.995→59.998·피해15/4동일. `tmp/v131_feel/before.gif`, `after.gif`,각12장PNG/간격약96~104ms·JSON. 짧은 두 유닛 측정으로 밀집 성능이나 자연 전투시간 검수를 대신하지 않는다. 직접열람14개/모두960px이하,Godot직렬1/종료0. 전체57종 그림 타격 위치와 전용 스킬·사망 확대는 미완료로 명시했다.

원래 v131-patch0135잔여·v130-final·Steam Ready·action혼합 작업트리 보존. 영어 로컬 커밋만,push/fetch/PR/태그/main/Steam0. 로컬 main부재·원격최신성미확정. 전체 회귀/전체 플레이/별도 전체 검수 NOT_REQUESTED. **다음: 사용자 확인 대기. 사용자 확인 후 헤드가0141~ 투입하며0135/0136/0137 자동 진행 금지.**

---

## 2026-10-20 Steam 1.3.0 최종 패키지 / TARGETED_PASS · 사용자 확인 대기

[최종 패키지·표적 회귀·실제 EXE·0135 보존 인계](V130_FINAL_PACKAGE_2026-10-20.md). 사용자 결정 **“0134까지가1.3.0 완성”**에 따라 `codex/v130-final` 새 worktree에서 `e70e04c24b61b65b493b48baa1285556170dc47f` 그대로 clean 확인·새 import·Windows Steam export했다. 제품/PE1.3.0/1.3.0.0, Content10파일·manifest·VDF Desc·SHA ZIP·3언어 최종 패치노트·Evidence6장 갱신. 기존 ZIP/Evidence는 `_old/` 보존, 업적122파일·START_HERE 바이트 유지와 API100/스탯20 대조 PASS.

저장1912·구QA저장42·B01 172+48·명령236·0130팝업84·UI1917·튜토리얼87·초상360·대화237·0121b116832/넘침0·입력41·숨은UI10검사 PASS. 실제 Content EXE 새 게임→DAY1 승리→DAY2 특화 팝업/선택→전투·니아 투명 초상/대화→설정 전체화면1920×1080→저장→종료0. DAY1 교전은 QA 복사본 재현/OCR(웨이브3/3·적2·10.5초)로 보완했으며 추가 직접 열람하지 않았다. 증거6장·직접15장/960px 이하, Godot직렬1/종료0. 기존 guardian 경고1·UID 재생성 경고와 검사 fixture 첫 준비 누락/재검증은 인계에 기록했다.

0135 중단 잔여13파일 상태·해시 보존, 빌드 미포함. 사용자 저장 원본·Steam 로그인/업로드/Steamworks·push/태그/main0. 로컬 main 부재·원격 최신성 미확정. 전체 회귀/전체 캠페인/전체 검수 NOT_REQUESTED, 기존 G01/G02 등은 유지한다. **다음: 사용자 확인 대기.** 0135 자동 재개·Steam 조작 금지.

---

## 2026-10-20 V131 최적화 점검 / TARGETED_PASS · 사용자 확인 대기

[전후 실측·이미지/PCK·코드 위험도·EXE 인계](V131_OPTIMIZATION_2026-10-20.md), [전체 PNG1,878개 CSV](V131_OPTIMIZATION_IMAGES_2026-10-20.csv). `codex/v131-patch`, 기준 `f3a0c617`, 제품·검증 `7f1a4d224587bc6fa7fef1ea74fd143b1d7b03b1`. 0066은 보류·대체 유지. 숨긴 전투 UI의 시각 갱신 가드3행만 변경했다. 설정4초의 위치/체력표/상태 갱신 **240/240/34→0/0/0**, 같은 전투 복귀·비시각 알림·DAY29 무전투 유지. 이미지/import·게임 데이터·0133 대화 코드 변경0.

1920×1080 release EXE 타이틀/관리/DAY27(최대 적9)/의회 DAY2(적4) 등7장면 전후 비교. FPS약60으로 비슷하고 메모리 감소는 확인하지 못했다(Working Set peak872.79→909.11MiB). QA PCK819,351,896→819,352,200bytes, 첫 타이틀5.637→5.662초. 이미지1,878개 전수 목록·중복22묶음/여분68개·참조 미발견853개·관측 초과23개를 기록했다. 전역 표시 상한과 동적 참조 미확정 항목을 미사용/축소 안전으로 단정하지 않았다. ObjectDB 종료 경고가 일부 실행에 남아 있다.

직접10·기존 UI1,917·대화 재사용237검사 통과. 0133 기존 QA EXE 재측정에서 넘김121회 평균0.571/p951.083/최대2.240ms, 프레임 최대24.505ms·기능70검사 통과(대화 제품 코드 동일 확인). 새 전후 EXE에서 Computer Use로 배치 탭 실제 클릭·전투 확인, 정상 종료0. 직접 이미지7/15장·모두960px 이하, 전체 캡처20장 이내. Godot 직렬1/종료0·새 격리 프로필만. 영어 로컬 커밋만, push/fetch/PR/태그/main/Steam0. Steam Ready·원래 혼합 작업트리·사용자 저장 원본 보존. 로컬 main 부재·원격 최신성 미확정. 전체 회귀/전체 플레이/전체 검수/Android 재빌드 미실행. **다음: 사용자 확인 대기.** 0135 이후 자동 진행하지 않는다.

---

## 2026-10-20 V131 대화 넘김 성능 / TARGETED_PASS · 사용자 확인 대기

[원인·전후 표·기능 회귀·실제 EXE 인계](V131_DIALOGUE_PERF_2026-10-20.md). `codex/v131-patch`, 기준 `085a32f2`, 제품·검증 `4ef749badb4bd0aa70ecefe4e5d198ea74a9db1d`. 대화 중 화면/테마 재생성을 제거하고 초상·배경·바티 기준선은 진입 때 준비, 본문·버튼·초상 노드와 페이지 측정을 재사용한다. Windows release EXE/Vulkan/Forward+/1920×1080, 전후 각 독립2기동·실제 넘김242회. 정지 평균/p95/최대 **43.439/49.914/59.917→0.577/1.274/2.167ms**, 프레임 최대 **63.393→26.600ms**. 줄 넘김 중 이미지 읽기248→0회·테마 복제484→0회.

최종 재사용237검사·0121b336,076배치/116,832검사·입력41검사 통과, 넘침0. 실제 EXE Space로 동일 초상→긴 대사4페이지→니아 초상 변경 확인, 정상 종료0·오류0. 직접 이미지8/15장·960px 이하 사본. Computer Use의 물리 키 코드 불일치는 QA 새 게임 전제로 분리했고 제품 키 설정 변경0. **첫 진입 약176ms와 로그 창 열기 약71ms는 별도 잔여 비용**이다. 최종 반복 run3의 종료 ObjectDB 경고는 전/후 각1회로 보존한다.

NEXON MapleStory·DAY29 무전투·스토리/밸런스/저장 형식 유지. 원래 혼합 작업트리·Steam-1.3.0-Ready·사용자 세이브 수정0. Godot/EXE 직렬1·최종0, 영어 로컬 커밋만, push/fetch/PR/태그/main/Steam0. 로컬 main 부재·원격 최신성 미확정. 전체 회귀/전체 플레이/별도 전체 검수 NOT_REQUESTED. **다음: 사용자 확인 대기.** 0134 이후는 자동 진행하지 않는다.

---

## 2026-10-20 V131 ?? ?? ?? ?? / TARGETED_PASS ? ??? ?? ??

[????? ???EXE??? ??](V131_PORTRAIT_ALPHA_2026-10-20.md). `codex/v131-patch`, ?? `c23a64c0`, ????? `7d1020275938793592d8b1093f4755490db5999c`. 0125 ??? ??21????5?? GPT image_gen ???? ?? ???? ????. ?? ??/teasing ??, ?????? ???? ??, ??????0. ?6?? ?? ??? AtlasTexture??, ??/?? ??30??, ?? ?????? ?? ?? ??? ????. ?? ?? ??? 0125c ?? ?? ???NEXON MapleStory?DAY29 ?????????? ?? ??.

[?? ?? CSV](V131_PORTRAIT_ALPHA_2026-10-20.csv): PNG/AtlasTexture ?? ??154?? ??, ????/??? ??? ?? ?? ??0. ? ??? ????? ???360?? ??0. ?? Windows EXE? ?? ?? ????????? Computer Use? ?? ?? ??/??/??, ?? ?? ??0???0. ?? ??13/15????960px ??. ?0125 ??128?124??/?? ??4??? ??0131?14px? ?40px ?? ?????, ??SHA? ?? ?? ??? ??? ?? ? ?? ???? ???. ?? ????? ?????? ?? NOT_REQUESTED.

??1.3.0 ??????Steam Ready??? ??? ??. Godot ??1/??0. ?? ?? ???, push/fetch/PR/??/main/Steam0. ?? main ????? ??? ???. ??: **??? ?? ??.**

---

## 2026-10-20 V131 UI 피드백 / TARGETED_PASS · 사용자 확인 대기

[구현·검증·EXE·제한 인계](V131_UI_FEEDBACK_2026-10-20.md). 별도 `codex/v131-patch` worktree, 0130 최종 `2d31e7aa`에서 시작, 제품·검증 `fbc22f8632ad0227f3bb3098bbc31ebb93bcab6a`. 내용 높이 툴팁·상세 패널, 상단 탭240×96/아이콘48/글자24, DAY1~3 버튼 안내 GPT 투명 이미지 맥동·클릭 해제를 구현했다. 기존 카드 스타일·NEXON MapleStory·DAY29 무전투 유지, 데이터·밸런스·저장 형식 변경0.

직접 UI1,917·실제 DAY1~3 흐름87·대사 입력41검사 PASS. 0121b335,896배치/116,760검사·넘침0. 세 해상도 GUI 렌더·입력 및 최종 QA EXE1280×720/1920×1080/2560×1440 각각 독립 기동·렌더 크기 일치·Computer Use 종료0. EXE 전후 패널·탭·글로우·탭 아래 툴팁 확인, 직접 이미지13회(합성 화면 각각 계산15장)·최대960px. 제품 코드14파일 export 사본과 바이트 일치.

과거 Step14검사의5실패는 원본0130에서도 동일 재현했다. **중간 QA F7 연속 해상도 전환 접근 위반1건은 원인 미확정**이다. 기존 게임 디버그 키와 겹친 QA F7/F8을 제거하고 독립 기동으로 재검증했으며, 연속 전환 충돌이 해결됐다고 주장하지 않는다. 전체 회귀·전체 플레이·별도 전체 검수 NOT_REQUESTED. 로컬 main 부재, 시작 시 원격 main 조회는 origin/main0ac9fdc7과 일치.

원래 혼합 worktree·Steam-1.3.0-Ready·사용자 세이브 보존. 새 테스트 프로필만, Godot 직렬1/최종0. 영어 로컬 커밋만, push/PR/태그/main/Steam 로그인·업로드·Steamworks 조작0. 공개 버전 메타데이터1.3.0 유지. **다음: 사용자 확인 대기.** F7 진단 충돌 추가 조사와0132 이후 작업은 자동 진행하지 않는다.

---

## 2026-10-20 V130R DAY 2 전투 버튼 긴급 수정 / TARGETED_PASS · 사용자 확인 대기

[재현·구현·회귀·EXE·패키지 인계](V130R_HOTFIX_BATTLE_BUTTON_2026-10-20.md). 지정 브랜치 `codex/v130r-defense-layout`, 시작 `abea779292b0967d1702a780c89a5381ad94369e`, 제품·검증 `6d3f0a133209b8111a687266f3a7b567e64824cf`. 이후 변경은 인계/CURRENT뿐이다. DAY 2 특화0명 조건이 전투를 막으면서 몬스터 **훈련 화면**으로 조용히 이동하는 현상을 실제 EXE로 재현했다. 사용자 `Lv.1→1`, `27/50`은 훈련 미리보기와 일치한다. 특화1명 후 기존 EXE에서도 실제 전투가 시작되므로 지속 차단 루프는 재현되지 않았다.

전투 차단 시 중앙 이유+특화 이동/닫기 팝업, 툴팁·상태, 3언어 안내를 구현했다. 확인 후에만 스킬·특화 탭을 열고 DAY 2~3 요구를 상단에 표시한다. 첫 승급·원정·의회 차단도 명시적 결정 방식이며 DAY 2~3 필수1명·DAY 29 무전투는 유지한다. 기존 GPT UI 자산 조립·NEXON MapleStory 유지, 새 그림/필터·밸런스·저장 형식 변경0.

신규84·B01 172+48·저장1,912+42·명령236검사 PASS. 새 문구 포함0121b 335,896배치/116,760검사·넘침0. 수정판 배포 Content EXE를 새 프로필로 **새 게임→DAY 1 승리→DAY 2 팝업→특화 선택1/1→실제 DAY 2 전투 시작**까지 Computer Use로 확인하고 정상 종료0. 캡처3장, 오류0·기존 guardian 아이콘 경고1(수정 전에도 재현). 직접 이미지13/15장 중 첫 자동 전달1장이1282px인 크기 제한 이탈을 기록했고 이후12장은960px 이하 사본만 열람했다.

동일 Desktop `Steam-1.3.0-Ready`의 Content·manifest·새 SHA ZIP·app_build Desc·3언어 핫픽스 패치노트·Evidence를 재생성한다. 정확한 최종 문서 HEAD/ZIP/SHA256·실제 조작한 런타임9파일 바이트 일치는 외부 `Evidence/final-head-checks.json`에 기록한다. 이전 ZIP/Evidence는 `_old`에 보존하고 업적122파일·START_HERE·기존 import1,307개를 유지한다. 사용자 세이브 원본 접근/수정0·테스트 프로필만, Godot직렬1/종료0. 영어 로컬 커밋만, push/fetch/PR/태그/main/Steam 로그인·업로드·Steamworks 조작0. 로컬 main 부재·원격 최신성 미확정. 기존 출시 게이트와 전체 검수 NOT_REQUESTED는 유지한다.

**다음: 사용자 확인 대기.**

---

## 2026-10-20 V130R Steam Ready 재생성 / TARGETED_PASS · 사용자 확인 대기

[0125·0125b 반영 패키지 인계 11절](V130R_STEAM_READY_2026-10-19.md#11-01250125b-반영-재생성-2026-10-20). `codex/v130r-defense-layout`, 시작 `8884d973`, 패치노트 검증 `1fce849b1265168bfa47ae2ccc5debc2373f18af`. 동일 Desktop `Steam-1.3.0-Ready`에 최종 문서 HEAD의 Windows Steam Content10파일·PE1.3.0.0·새 manifest/Desc/ZIP·Evidence를 갱신한다. 정확한 최종 HEAD·ZIP/SHA256은 외부 `Evidence/final-head-checks.json`과 manifest가 기록한다. 이전 ZIP/Evidence는 `_old` 보존, 업적122파일·START_HERE 바이트 유지, 게임 API100/스탯20만 재대조한다. 3언어 패치노트에 초상/툴팁·일반 적 교전 수정을 추가했다.

배포 Content EXE를 Computer Use로 실제 실행: 새 게임→DAY1 자동 배치3명→적·몬스터 교전/승리 대사→Alt+Enter 전체화면→격리 저장→정상 종료0, stderr0. 직접 열람15장·960px 이하 사본, 사용자 세이브 접근/수정0, DAY29 빈 웨이브·NEXON MapleStory 유지. 최종 export 후 실제 조작한 실행9파일과 바이트 일치를 확인한다. Godot직렬1/최종0, 영어 로컬 커밋만, push/fetch/PR/태그/main/Steam 로그인·업로드·Steamworks 조작0. 로컬 main은 없고 origin/main `0ac9fdc7`은 이번 읽기 전용 원격 main 조회와 일치했다.

이 판정은 패키지와 요청된 EXE 경로에만 적용한다. 아래 적 교전 작업의 난도 곡선·DAY30 배치 비교 미달, 과거 충돌/초상 기록과 기존 G01/G02 제한은 유지한다. 전체 회귀·전체 플레이·별도 전체 검수 NOT_REQUESTED. **다음: 사용자 확인 대기.**

---

## 2026-10-20 V130R 적 교전 수정 / PARTIAL · 사용자 확인 대기

[구현·전후 교전·10시드 곡선/완주·배치·회귀·EXE 인계](V130R_FIX_ENEMY_ENGAGE_2026-10-19.md). 지정 브랜치 `codex/v130r-defense-layout`, 시작 `83e8e535`, 구현/검증 `5745f4ebd171af38b0192c34130ebb0f4a504e50`. 일반 적의 목표 우선 우회를 제거하고 근접 교전·공격 대기/돌진 관통 차단을 적용했다. 데이터93필드를0으로 정리하고 도둑20·공병12행만 목표 우선을 유지한다. 전후18전투의 무교전 통과 접촉은82→26쌍, DAY1·5·15는0쌍이다. 남은26쌍은 모두 퐁당 접촉이며 고유 적 통과 수/근접 차단률로 해석하지 않는다.

새 게임 연속10시드 **정상 엔딩9/10·무재도전5/10**(0119c처럼 날짜당 정상 재도전1회 허용). 시간 초과0·DAY29 준비일10회. 수량/간격/경유지38필드의2차안으로 조정 종료했고6시간 경계 전에 고정했다. **기존 난도 곡선27개 전투일 미달, 추천≥집중은 7/8일 PASS(미달 DAY: 30). 전체 요청 PARTIAL**이며 추가 조정하지 않았다.

직접244·저장1,912+42·B01 172+48+48·명령236+2,615검사 통과. 명령은 실제 두 명령 수락9회/위기 미발생3회를 구분하고, B01의 기존 특화·선언·계속 진행 전제 누락은 기준 코드에서도 재현한 뒤 검사만 보완했다. 실제 Forward+/Vulkan EXE DAY1·5는 별도 프로세스로 승리→정상 종료0·진단0, 선정 전투 캡처3장·직접 이미지13/15장·모두960px 이하. 최초 승리 대사 중 진단 사본 전환의 접근 위반1회와 기존 초상 중복 신호(전후6/6·최종 코호트106건)는 보존/미해결이다. 일반 제품의 사본 전환/엔진 충돌 해결이나 출시 PASS로 확대하지 않는다.

몬스터/건물 기본 수치·능력치 배율·그림·NEXON MapleStory 폰트·사용자 저장 원본 변경0. Godot 직렬1/최종0, 초기 혼합 작업트리 보존, 영어 로컬 커밋만. push/fetch/PR/태그/main/Steam0, 로컬 main 부재·원격 최신성 미확정. 전체 회귀·전체 수동 플레이·별도 전체 검수 NOT_REQUESTED. **다음: 사용자 확인 대기.**

---

## 2026-10-19 V130R 0125 Computer Use 재확인 / TARGETED_PASS · 사용자 확인 대기

[같은 인계 9절: Computer Use 재확인](V130R_FIX_PLAYTEST_UI_2026-10-19.md#9-computer-use-재확인-2026-10-19). 사용자 재허용 뒤 실제 Windows EXE에서 바티+몬스터3종/골딘, 자동 오버 툴팁·켜짐/꺼짐, 골딘 투명 배경, 설정·Alt+Enter·최대화 각5왕복을 확인했다. **총15왕복/30전환, 기대 모드 불일치0·크래시0.** 작은 몸체로 남던 푸딩의 거의 투명한 여백을 크기 계산에서만 제외하고 툴팁 장식 여백을 수정했다. 원본 이미지·전체화면 코드·렌더러는 그대로다.

시작 `d70e8a14`, 제품/실제 조작 `28894c28`, 최종 HEAD/export 검증 `f5644419983b237805539f0acbb77cd5650779b5`. 마지막 변경은 구버전 비교 검사 호환 보존뿐이며 재export EXE/PCK의 SHA256이 실제 조작한 바이너리와 모두 동일하다. 최종 GUI128검사·기준 렌더, Windows export, Vulkan/Forward+ 실제 EXE 정상 종료0·진단0. 1280×720·1920×1080·2560×1440 창 확대/배치 확인. 큰 창은1920×1080 모니터 밖으로 나가므로 전체 EXE viewport PNG를 CU F8로 캡처했으며 별도 물리 모니터 검수는 아니다. 직접 열람15장·모두960px 이하 사본, 사용자 세이브 접근/수정0·APPDATA 격리, Godot직렬1/종료0. 기존 추적 import1307·미추적 import64 보존. 영어 로컬 커밋만, push/fetch/PR/태그/main/Steam0. 로컬 main 부재·원격 최신성 미확정 유지. 전체 회귀·전체 플레이·별도 검수는 NOT_REQUESTED.

**이번 요청 네 항목은 완료, 다음: 사용자 확인 대기.** 아래0125의 다른 불투명 초상21개/합본5개·미채택 후보 교체는 이번 범위 밖이며 이전 PARTIAL 기록을 유지한다. 과거 접근 위반 원인의 해결/출시 전체 PASS로 확대하지 않는다.

---

## 2026-10-19 V130R 사용자 실플레이 UI·이미지·전체화면 / 최초0125 PARTIAL · 재확인은 위 항목 참조

[수정·검증·재개 인계](V130R_FIX_PLAYTEST_UI_2026-10-19.md), [배경 후보29개 CSV](V130R_PLAYTEST_ALPHA_2026-10-19.csv). 기준 `39f1da31`, 제품·표적검증 `195d12e4d417d2f7fcdafdd6a71041f9e9312038`. 24종+골딘 초상을 바티의 실제 높이/하단 기준선에 맞추고 자동 체크·켜짐/꺼짐 설명·대화 툴팁을 수정했다. 골딘2개를 GPT 네이티브 투명 출력으로 재생성·연결했고 원본/프롬프트를 보존했다. GUI·최종123검사, 0121b 335,416배치/넘침0·116,568검사, 입력41·레이아웃108검사 통과.

**Computer Use가 사용자 Escape로 중단되어 실제 EXE 전체화면 재현·수정/5왕복 검증은 미완료다.** 기준 export/Vulkan 부팅만 확인했으며 실제 UI 캡처는 무효다. 전체화면 제품 코드/렌더러/창 크기/stretch는 미수정. 다른 불투명 초상21개·합본5개 미교체, 생성 후보6개는 tmp 보존/미채택이다. 개인 저장 변경0, DAY29 무전투 유지, 직접 이미지9장/960px 이하, 최종 Godot0. 로컬 영어 커밋만·push/fetch/태그/main/Steam0. 기존 혼합 변경 보존, 로컬 main 부재·원격 최신성 미확정. **다음: 사용자 확인 대기.**

---

## 2026-10-19 V130R Steam 1.3.0 출시 패키지 준비 / TARGETED_PASS · 사용자 확인 대기

[준비 결과·검증·사용자 작업](V130R_STEAM_READY_2026-10-19.md). `codex/v130r-defense-layout`, 시작 `73227dcb`, 구현/표적검증 `6ea21a7ad3d0e596e588574999e119031f53d697`. 출력 `C:/Users/blueh/Desktop/진행중인프로젝트/Steam-1.3.0-Ready/`. 공식 Windows Steam export, PE1.3.0.0, Content10파일·공식DLL·licenses·manifest·HTTP ZIP·업로드cmd·3언어 패치노트. 업적100/스탯20/아이콘100/추가세트7 자동대조와 ID7개 입력→CSV3종 생성/잘못된 입력 거부 PASS. 행정CSV keep 확인 및 export 제외. Steam 차단변수 없이 격리 EXE 타이틀→새 게임→DAY1→정상 종료0, 캡처3장·stderr0. 최종 패키지 SHA/해시는 외부 manifest/Evidence에 기록한다.

**다음: 사용자 확인 대기.** 집에서 업적 등록·게시 → 업로드cmd → 원할 때 default·공지. Steam 로그인/업로드/Steamworks 편집/게시·default는 사용자 몫이며 이번 실행0. 사용자 세이브 접근/수정0, 기존 import1307·미추적자료 보존, 로컬 영어 커밋만, push/fetch/태그/main0. Godot/게임 동시1·종료0. 전체 회귀/전체 플레이/전체 검수 에이전트는 미요청/미실행. 로컬 main 부재·원격 최신성 미확정 및 기존0121c 잔여 게이트 유지.

---

## 2026-10-19 V130R 영어·중국어 기계 교정 / TARGETED_PASS · 사용자 확인 대기

[교정18필드·키별 전후 표·24종/인물/건물 표기표·검증](V130R_TEXT_PROOF_2026-10-19.md). `codex/v130r-defense-layout`, 기준 `b1fb963b`, 제품·검증 `004536417aeddf869d201771921ed60c5bd6d03f`. 영어11·중국어7필드의 관사/호칭·시설명 대소문자/날짜·레벨 잔존 영문/감시초소 표기만 교정했다. 47파일24,381필드 후보 추출, 현재 번역 키 누락0·손상 토큰0, 0121b 넘침0·실패0, 스토리73,027·몬스터2,408·맵164키·검증기13테스트 통과. 보호 해시 갱신 불필요. 한국어·의미·밸런스·사용자 세이브 변경0. 구형 UIUX 검사의 portrait 구조 실패는 기준 b1fb963b에서도 재현되어 별도 기록했다.

영어 로컬 커밋만, push/fetch/태그/Steam/main0. Godot 직렬1/종료0, 기존 혼합 변경 보존. 로컬 main 부재·원격 최신성 미확정 유지. 전체 회귀·전체 플레이·검수 에이전트·출시 빌드 미실행. **다음: 사용자 확인 대기.**

---

## 2026-10-19 V130R 0121c 최종 출시 표적 재점검 / TARGETED_PASS · 조건부

[V130R_RELEASE_AUDIT_0121C_2026-10-19](V130R_RELEASE_AUDIT_0121C_2026-10-19.md), [최종 감사·해소 표](../../_mockup/release_audit_v130c/RELEASE_AUDIT.md). 제품 기준 `a1a753549084d1cd68f11c16ccb144134fef9f2b`, 검수 증거 `7fa3ce130818bec09575a3af2ad9366dee18fd62`. 시드130401~130403 각29승·DAY29 무전투·DAY30 후기 저장/별도 재시작 복원819+14검사, 구v1~v6 42검사, en/zh 설정·알림108검사, 0121b·데이터 무결성·새 Windows export/실제 EXE 흐름 통과. 오류0/경고0.

제품/밸런스/원본 사용자 저장 변경0. 기존 근거 재사용, 이미지12/12장·모두960px 이하 사본, Godot직렬1/종료0. 로컬 영어 커밋만, push/fetch/태그/Steam/main0. 로컬 main 부재/원격 최신성 미확인 유지. 전체 회귀·전체 EXE 수동30일·별도 전체 검수 에이전트 미요청/미실행.

**최종 출시 판정: 조건부. 사용자 확인 대기.** B04 곡선·집중 배치·명령 손해는 비차단/권장으로 유지. 실제 출시 세이브 출처 미확보와 G02 사용자 단계(App5267750 업적100개 업로드 확인→게시→실계정1개 해제)는 별도다. 공개 출시 권한을 부여하지 않는다.

---

## 2026-10-19 V130R 대사 UI 넘침 수정 / TARGETED_PASS · 사용자 확인 대기

[수정·전체 UI×언어×해상도 표·전후 캡처·EXE 확인](V130R_FIX_DIALOGUE_OVERFLOW_2026-10-19.md). `codex/v130r-defense-layout`, 기준 `0141647b`, 구현·검증 `733ca7f402833c0e35dc1d1871e3e1c85e8f6073`. 131소스/14,370텍스트 필드를 모아 19 UI×3언어×2해상도×2배율 **335,236배치 후보**를 실제 글꼴로 측정했고 **154,728→0건**, 원문 보존116,496검사·입력41검사 PASS. 상자 안전 여백·9분할·페이지 넘김·전투 패널 높이·업적명 전체 표시·로그/첫날/결산을 수정했다. 원문·밸런스·DAY29·폰트·이미지 원본 변경0.

전후 캡처 각6장960×540, 실제 EXE 긴 대사 Computer Use 확인. EXE 창 크기만 제한한 임시 autoload는 소스 커밋에 포함하지 않았다. 개인 세이브 미접근/격리 세이브만, Steam 비활성, 최종 Godot0. 기존 import1,307개·미추적 파일 보존. 영어 로컬 커밋만. push/fetch/태그/Steam/main0. 로컬 main 부재·원격 최신성 미확정은 유지한다. 전체 회귀·전체 플레이·별도 검수 에이전트는 미요청/미실행.

**다음: 사용자 확인 대기.**

---

## 2026-10-19 V130R 0120b 출시 차단 수정 / TARGETED_PASS · 사용자 확인 대기

[수정·검증·제한 인계](V130R_FIX_RELEASE_BLOCKERS_2026-10-19.md). 브랜치 `codex/v130r-defense-layout`, 기준 `a5ab80ec`, 검수 대상 `58cab224928f3ffb57c4973d95bdcd34b51582b1`. 제품 수정 `2595c854`, 실제 디스크 저장 검증 보강 `58cab224`를 로컬 영어 커밋으로 남겼다. 이후 제품 변경 없이 문서만 갱신한다. 로컬 main 부재·원격 최신성 미확인 유지.

신규 10종 v1 변환표와 자유 배치 출전 인원의 구형 저장 한도 기록을 수정했다. 24종 v1~v6 왕복 **1,912검사**, 기존 v1~v6 사본 **42검사**, en/zh_CN 설정·toast **108검사** 통과. 기억·유대·전문화·전직·부상·식량 상태를 보존한다. 감사 CSV 번역 수입, export 초상화의 일반 파일 검사, 승리 후 키 입력 복구를 수정했다. Windows export·실제 EXE 새 게임→DAY1 저장→종료→재시작 Continue, 승리 대사 Space/Escape가 정상이며 오류/경고0. waves는 0119c 최종과 동일하고 보호 해시만 갱신했다. 스토리73,027검사·검증기13테스트 통과.

seed130401은 **연속 29승+DAY29 무전투 준비→DAY30 엔딩→실제 후기 v6 저장(819검사)→별도 프로세스 복원(14검사)** 통과. 엔딩 monster_family_castle·HP845/2500·재시도0. 날짜/자원/식량·허기/동료/배치/후기 등 11개 영역 동일, 최종 실행 오류/경고0, Godot0. 저장 쓰기가 꺼졌던 중간 진단은 폐기했으며 최종 파일 생성·내용·재시작 증거와 구분한다.

DAY29 무전투·waves/스탯 불변·사용자 세이브 원본 미접근·격리 사본만 사용. 직접 이미지12장 중 첫 Computer Use 원본1장이 1282px로 자동 전달된 제한 이탈을 인계에 명시했다. 이후960px 이하 사본/OCR만 사용했다.

**다음: 사용자 확인 대기.** 이번 결과는 공개 출시·Steam·원격·태그·main 승인이나 기존 난도/배치/명령 손해 수용을 대신하지 않는다. 로컬 영어 커밋만, push/fetch/PR/Steam/태그/main 조작0. 전체 회귀·별도 검수 에이전트 미요청·미실행.

---

## 2026-10-19 V130R 0120 출시 재점검 재개 / 출시 불가 · 사용자 확인 대기

[인계·검수 SHA·제한](V130R_RELEASE_REAUDIT_0120_RESUME_2026-10-19.md), [0112 차단 해소 표·전체 결과](../../_mockup/release_audit_v130b/RELEASE_AUDIT.md). 제품 기준 `e40eb91c4902e72237783508105004be7e4d989e`, 감사 결과 커밋 `f532302d773fa9d66e16b72db0be003d2aec3bcf`. 이후에는 이 인계/CURRENT만 변경한다. 로컬 main 부재·원격 최신성 미확정 유지.

현재 제품 SHA에서 3회 캠페인은 모두29전투 승리+DAY29 준비로 엔딩에 도달했다. B01/B02/B03/B05 원래 결함은 표적 증거로 해소됐지만, 신규 `rat_union`의 v1 저장 변환 규칙 누락으로 자동/후기 저장이 실패한다. **후기 저장0/3·프로세스 재시작3/3이 DAY4로 복귀하므로 P1 출시 차단**이다. G01 실제 출시판 저장 출처와 G02 Steam 실서버 증빙도 미해소다.

기존 C DAY30 성능 실행은 정상 완료돼 재사용했다(평균38.57FPS/P99 81.04ms, DAY29 준비 조건 확인). EXE 일반 Main을 Computer Use로 실제 조작해 새 게임→DAY1 승리→DAY2 저장→저장하고 종료0을 확인했다. 구 세이브 사본v1/v4/v5의 미완료 전문화 관문 뒤 전투도3/3 승리했다. EXE 빈 res:// 오류4회·승리 후 키 입력 문제·설정 겹침은 권장 잔여다. 직접 이미지 확인12장/최대960px, 제품 기존9,497파일 해시 차이0, 사용자 저장 수정0, 최종 Godot0.

**다음: 사용자 확인 대기.** 저장 수정 범위와 난도/몰아배치/명령 편차 수용을 결정한다. 이 세션은 점검 전용이며 제품 수정·원격 조회/push·PR·main·태그·Steam0이다. 출시/수정 권한을 새로 부여하지 않는다.

---

## 2026-10-19 V130R 전투 명령 수명·효과 정리 / PARTIAL · 사용자 확인 대기

[구현·5종 효과·24전투 표·실제 캡처3장·제한](V130R_FIX_COMMANDS_2026-10-18.md). 브랜치 `codex/v130r-defense-layout`, 0119 이후 기준 `2db8a384`, 구현·검증 `e7e896092c0e022964813ca6f2036eae0046cac8`. 이후는 인계/CURRENT 문서만 변경한다.

전투 시작·6초 만료·교체·종료 시 defense 복귀와 일점사 대상/이동 상태 정리, 저장 캡처/과거 이어하기 정규화, 기존 명령 아이콘의 남은 초/만료 강조 표시를 구현했다. 일점사는 공격×1.15와 기존 사수 보호×0.50·안전 AI를 유지하고 긴급후퇴는×0.90/×0.45다. 0119 웨이브·기본 스탯·DAY29 무전투 불변, 신규 그림0.

최종 단위236검사·v6 실제 시험 사본 저장/이어하기·다음 전투 초기화 PASS. 24전투는 모두 승리했으나 **DAY15 시드130401 성 HP-26/생존-1, DAY30 시드130403 HP-234**로 비교 수용 조건 FAIL이다. DAY15 시드130402는 자연 위기 미발생으로 명령을 쓰지 않아 사용 검증1쌍이 빠졌다. 이 동일 결과를 명령 통과로 세지 않는다. 최종 비교2619검사와 상세12쌍CSV는 인계 참조. 단독 명령별 손실 원인은 미확정이다.

실제 렌더108검사 PASS·명령 중2장/만료 후1장 PNG1280×720 직접 확인. 기존2070파일·데이터226파일 해시 보존, 개인 저장 원본 미접근/미수정, 격리 프로필만 사용. Godot 동시1/종료0. 영어 로컬 커밋만 하며 push·fetch·PR·main·태그·Steam0. 전체 회귀·전체 플레이·출시 export·Computer Use 입력·별도 검수는 미요청/미실행이다. 로컬 main 부재·원격 최신성 미확정은 유지한다.

**다음: 사용자 확인 대기.** 명령 누수 수정 채택과 남은 전술 손해를 해소할 행동 변경 범위를 헤드가 결정한다. 현재 상태를 전체 요구 충족·B04 해소·출시 PASS로 기록하지 않는다.

---

## 2026-10-19 V130R B04 0119 복구 / PARTIAL · 사용자 확인 대기

[최종 인계·완주·곡선·배치 표](V130R_REBALANCE_2026-10-18.md). 브랜치 `codex/v130r-defense-layout`, 최종 검증 SHA `0dec2aacda020cd0c76a3c5358a3ecb760ed5294`. 이후는 인계/CURRENT 문서만 변경한다.

최종 새 게임10시드 1회에서 정상 재도전 포함 **10/10 완주**, 재도전 없이9/10이다. 시드130410 DAY30 첫 패배만 정상 재도전해 통과했다. **DAY15~28 곡선과 DAY5·15·27 추천 배치 HP 열세가 남아 B04 해소·출시 PASS가 아니다.**

후보는2회, 최초3시간 안에 종료했다. 두 수량/간격 후보는 목표를 개선하지 못해 폐기하고 v8을 유지했다. 대표8일 320전투와 실패5일 각1회 200전투 뒤 **DAY10·27·30 경유만 채택**했다. DAY5는 초반HP 상한 위반, DAY15는 배치 격차 악화로 원복했다. DAY10·30 추천 우위는 확보했고 DAY27 승률 열세는 해소했으나 HP1.16%p 열세가 남는다.

기본 수치/보호198파일·능력계수366개·DAY29 무전투 유지. 최종Godot0개. 로컬 영어 커밋만 했으며 push·태그·Steam·main·개인 세이브 변경 없음. 기존 import1307개와 미추적494개는 보존했다. 실제 렌더·Computer Use·전체 회귀·G01/G02는 미실행이다.

**다음: 사용자 확인 대기.** 잔여 편차 수용 또는 새 조정 범위/예산 판단 전에는 추가 후보·전체 검수·공개 작업을 하지 않는다. 최종 증거는 `tmp/v130r_b04/v13_report/`, 자세한 제약과 원본 보존은 인계서를 따른다.

---

## 이전 세션 기록 (현재 작업 지시가 아닌 역사 자료)

## 2026-10-18 V130R B05 지도·시작 흐름 번역 / TARGETED_PASS · 사용자 확인 대기

repository-policy PASS: `47955995` 기준 변경22경로·2커밋(`c23eac26`) 검사. 이후 결과 기록은 인계 문서만 변경한다.

[전체 변경22경로·검증·제한](V130R_FIX_B05_2026-10-18.md). 브랜치 `codex/v130r-defense-layout`, 0117 기준 `47955995`, 제품·검증 `21af9390d35b2f0fa5dc5dd6a444bb254134d933`. 우선144후보 전수 분류, 지도·건설·식량·전투·합류 문구164키×3언어 연결, 지정 스킬3개 en/zh 설명을 추가했다. 동료 상세 이름+레벨·정산 이름·언어 선택기와 영어 시설명/카드 폭을 수정했고 0089a 24종 이름 대응을 보존했다.

최종 직접10,934·실제렌더10,972검사 PASS, 대표11화면×en/zh PNG22장1280×720 확인, 검사 범위 한국어0·글자 넘침0·오류/경고0. 기존 중국어1,866·B02/B03 380검사, 정적 키/치환 토큰/이름·스토리 검증기13테스트 PASS. DAY29 무전투 유지. 전체 회귀·전체 플레이·정식 EXE/export·Computer Use·원어민 교정은 미실행이다.

보호 해시 day_01·waves는 의도된 후속 변경의 커밋 기준으로 갱신하고 사유를 기록했다. **기존 STEP10C 미커밋 waves를 포함하지 않은 데이터 사본은 스토리73,027검사 PASS. 현재 혼합 작업트리는 그대로 보존한 STEP10C waves drift 1건 FAIL**이다. 해당 작업이 확정될 때 별도 보호 기준 갱신이 필요하다. 이번 결과는 B05 표적 PASS이며 B04/G01/G02·출시 전체 PASS가 아니다.

기존2,066파일 해시 불변, 개인 세이브 접근/수정0·격리 프로필만, Godot동시1/종료0. 영어 로컬 커밋만, push·fetch·main·태그·Steam·PR0. 로컬 main 없음·원격 최신성 미확정 유지. **다음: 사용자 확인 대기.**

---

## 2026-10-18 V130R B02·B03 기존 시스템 연결 / TARGETED_PASS · 사용자 확인 대기

[구현·18개 변경 경로·0112 전 항목 재판정](V130R_FIX_B02_B03_2026-10-18.md). `codex/v130r-defense-layout`, 0116 기준 `21279110`, 제품/검증 `d5f23cff7e87e903a4e62d5b435ec221a017756d`. 구/신 전투가 공통 최종 능력치·유닛 신호·전투 준비/웨이브 선택을 사용하며, 날짜는 기존 관리 진입을 거쳐 새 지도와 동기화한다. 다음 회차 지도 초기화·DAY29 선언/무전투 결산·의회 DAY3→4 튜토리얼 플래그 오인 방지와 원정/기록실 진입을 연결했다.

최종 직접380·기존 관련7종403단언 PASS, 실제 렌더379단언/8캡처 확인. 24종×Lv1/5/12=72개·왕관6종 최종 수치 일치, 전선3종·원정/칙령·의회·격리 저장/새 GameRoot Continue·기존6합동기 J 입력/효과/중복/다운 확인. 직접/렌더 로그 오류·경고0. 구 길드 검사에는 종료 ObjectDB 경고1개가 있어 별도 명시했다. 초기 옛 전선 인원 기대값은 현재 편성에 맞춰 갱신했고 웨이브 JSON은 변경하지 않았다. repository-policy는18경로 PASS이며 최종 제품 이후 변경은 인계 문서뿐이다.

사용자 세이브 접근/수정0, 시험 APPDATA만 사용, Godot 각 실행1/종료0. 기존 혼합 변경 보존, 영어 로컬 커밋만 수행. push·태그·Steam·PR·main/원격 조회 없음, 로컬 main 부재/원격 최신성 미확정 유지. 전체 캠페인·전체 출시 회귀·별도 검수 에이전트·정식 EXE 검수 미실행. Steam 응답 누락 P2와 B04/B05/G01/G02 출시 보류는 남아 있다. 의회 목표는 기존 임시 안전 시설 방식이며 별도 확장 부지 자격을 부여하지 않는다. **다음: 사용자 확인 대기.**

---

## 2026-10-18 V130R B01 전투 대사 닫기 / TARGETED_PASS · 사용자 확인 대기

[인계·옛 경로 전수표·실행 근거](V130R_FIX_B01_2026-10-18.md). 브랜치 `codex/v130r-defense-layout`, 기준 `1df81e4c`, 구현 `0bcb15eb`, 최종 검증 `0d77147e`. 전투 오버레이 완료의 같은 화면 재생성을 제거하고 Approved 지도/HUD·스프라이트를 대사·설정 복귀에서도 보존했다. 입력 우선권·이전 일시정지·완료 tween·정산 전 유닛 정지도 보완했다. 데이터·웨이브·자산 변경 0, DAY29 무전투 유지.

시드 13011/13012 DAY3 재시도까지 각57검사, 대사 종류별188검사·실제 렌더190검사, DAY1~10 시험87검사 통과. 최종 각 실행의 SCRIPT ERROR/ERROR/경고 0. 긴 시험은 B04 생존 차단용 옥좌HP100000 및 B03 경계 격리용 DAY3 튜토리얼 완료 상태를 사용해 DAY11 관리까지 진행했다. **무수정 자연 연속 캠페인 통과는 아니며 B02/B03/B04·출시 불가 판정은 별도다.** 실제 입력은 Godot 자동 입력, 캡처1280×720 확인, Computer Use 0. 사용자 저장 접근·수정0/격리 시험만, 기존1,785파일 보존, Godot동시1·종료0. 영어 로컬 커밋만/push·태그·Steam·main 변경0, 로컬 main 부재·원격 최신성 미확정 유지. 다음: **사용자 확인 대기**.

---

## 2026-10-18 V130R Step13B 도전과제 UI / TARGETED_PASS · 사용자 확인 대기

repository-policy PASS: c1286cfa에서24파일/4커밋. [인계·정확한24경로](V130R_STEP13B_ACH_UI_2026-10-18.md), [검수 이미지5장·결과](../../_mockup/game_step13b_ach_ui/verification.md). 브랜치 codex/v130r-defense-layout, 기준 cf6d295b, 제품 c09abddf/출처 메타데이터 포함 검증 c363c409.  타이틀 GPT 흑요석 패널/버튼과 HP C 프레임 재사용,8세트 진행도·원본35%그레이스케일+GPT 잠금배지·숨김???/새GPT물음표·해제일·n/N 구현. 최종124검사/실패0,3언어×8세트 글자 넘침0,잠금GPU225픽셀 최대 명도오차0.003412 미만/채도0. APPDATA 격리/사용자 저장 수정0,Godot 동시1/종료0. 전체 회귀·전체 플레이·export·별도 검수 미요청/미실행. 로컬 영어 커밋만/push·태그·Steam·main 변경0. 로컬 main 없음·원격 최신성 미확정 유지. 다음은 외형 사용자 확인 대기.

---

## 2026-10-17 V130R Step10B D/C 유료 건설·경유 / PARTIAL · 사용자 확인 대기

repository-policy PASS: `2130d958`에서 변경10파일/3커밋 검사. 이 결과 기록은 인계 문서만 변경하며 Reviewed SHA `e9900413`의 소스는 그대로다.

[인계·변경 목록](V130R_STEP10B_DC_SPREAD_2026-10-17.md), [최종400행 비교·예산·미달](../../_mockup/game_step10b_dc_spread/result_table.md), [D 추천 건설](../../_mockup/game_step10b_dc_spread/d_recommended_buildings.png), [C 두 문](../../_mockup/game_step10b_dc_spread/c_split_gates.png). 실제 작업10/18. 브랜치 `codex/v130r-defense-layout`, 기준 `18931a116c5562c2bddd12be08da76882e6c1921`, 제품·검증 `e99004132bc6753e79d9aed429d5d57d66e0e8a1`. 이 로컬 브랜치 인계이며 로컬 main 없음·원격 최신 권위 미확정 상태는 유지한다.

추천 비교에 실제 비용을 지불한 D10/C12개 건물을 사용했다. DAY19 시험 금1200/마나600에서 정산한 조건부 기준 경로이며 개인 세이브 잔액이 아니다. 지도 전용 날짜 이동은 추가 금32/마나18을 주지 않는다. 이를 잘못 추가한 초기 실험은 폐기 보관하고 기준선400회를 새로 측정했다. 건설 후 D1574/434, C5896/122, DAY28은6688/246, DAY29·30은7480/254다.

DAY21·26의 기존 진격병 첫 갈래에 감시탑 II 경유만 추가했다. 수치·수량·간격·기존 다른 갈래·옥좌 공격 레인은 유지한다. **전체 목표는 PARTIAL**이다. DAY21은 추천80%/55.04로 HP 개선, 집중①90%/59.81은 여전히 우위다. DAY26은 추천90%/45.43 대 집중①90%/33.18로 집중①을 해소했지만 집중②100%/48.38이 남는다. 추천 동시 우위 미달20·21·26, 곡선 미달22·23·30을 그대로 기록했다. DAY24·27은 건설·정산 보정만으로 전체 조건을 충족했다. DAY29 무전투 유지, 추천 배치 알고리즘·몬스터·건물 수치는 변경하지 않았다.

기준선400·조사관 후보60·진격병 후보90회, 새 실행 원래 경로3회×18필드 일치, 경제 기준10회 재생성·직접1027검사 및 실제 렌더497검사 실패0. 캡처2회×18필드가 최종 표와 일치하며 PNG2장1920×1080을 확인했다. 원본1751파일 해시 보존, 두 경유 필드 외 웨이브 값 불변, Godot 동시1/종료0. 전체 회귀·전체 플레이·export·별도 검수는 미요청/미실행이다. 영어 로컬 커밋만 하며 push·main·태그·Steam·개인 세이브 수정 없음.

**다음: 표·캡처·조건부 예산의 사용자 확인 대기. 남은 날짜는 추가 경유 조합 탐색 또는 핵심 수비를 보존하면서 새 부지를 채우는 추천 우선순위 조정을 선택한다. 후자는 이번에 수정하지 않았다. 공개 조치 승인은 없다.**

---

## 2026-10-17 V130R Step13 도전과제 100개 / TARGETED_PASS · 사용자 확인 대기

repository-policy PASS: cbcdcebb에서 최종677경로/3커밋 검사. 이후 정책 결과 기록은 핸드오프 문서만 변경하며 Reviewed SHA 8ac1fce9의 제품은 그대로다.

[인계·정확한 변경 목록·사용자 Steam 절차](V130R_STEP13_ACHIEVEMENTS_2026-10-17.md), [100개 판정](../../_mockup/game_step13_ach/unit_tests.md), [오프라인](../../_mockup/game_step13_ach/offline_test.md), [소급](../../_mockup/game_step13_ach/retro_unlock_test.md), [Windows DLL/export](../../_mockup/game_step13_ach/export_dll_check.md). 기준 `82fec09596abd45bf2c0b723d6a0ab9f96d7720b`, 최종 제품·검증 `8ac1fce9cbd249eabfa94eb0943bbf2c31cddaf7`. 브랜치 codex/v130r-defense-layout, 0114 위. 실제 작업일 10/18. 로컬 main 없음/원격 최신 권위 미확정. 영어 로컬 커밋만 했다.

지정 100개·8세트·숨김8·3언어 아이콘/기획을 가져와 AchievementService/실제 효과 카운터/고유 기록/실패 큐/세이브 소급/메뉴/토스트를 연결했다. 공식 GodotSteam4.23.1·SDK1.65·Godot4.6.3, Windows x64 debug/release DLL과 출처·SHA-256 인계. Steam 없이 타이틀 정상, 원격 stat 최고치/저장 확인·진행 팝업 콜백 분리. 개발 리셋은 debug만. 신규 GPT 그림1(네이티브 투명 프레임), 기존100개 그림 재생성0. 원문 trigger 보존, 기억74개, 바티는 소비한 표시100회. 새 소스에 공식 archive나 빌드 실행 파일은 커밋하지 않았다.

직접636·오프라인640·실제화면/실전649·산출물631검사 실패0, 100개 양성/음성/중복 전수 통과. 실제 DAY1은 고정 시드130013 자연 승리. 난수 미고정1패 후 시험만 고정했고 밸런스 전수 통과를 주장하지 않는다. v1/v5 DAY2 시험 사본·합성 완료 기록·이전 저장으로 패배/굶주림이 지워지지 않는 것 검사. Windows release export/부팅 성공, DLL2개 해시 일치/PCK5024항목에 steam_appid.txt와 원본/검수 자료 없음. 필수4PNG 각각1280×720. 실제 사용자 저장 미접근/미수정, 격리 APPDATA/시험 사본만, Godot동시1/종료0. 기존 .import1307개 미커밋 유지. 전체회귀/전체캠페인/성능/별도검수 미요청·미실행. push/main/태그/Steam 업로드/게임 저장소 fetch0. **다음: 화면·토스트와 실제 Steam 클라이언트 해제 사용자 확인 대기. Steam 세트 실제 ID 등록/정의 게시/계정 해제는 사용자 후속 절차다.**

---

## 2026-10-17 V130R Step14 시작 흐름 / TARGETED_PASS · 사용자 확인 대기

[인계·전체 변경 목록](V130R_STEP14_START_2026-10-17.md), [수정 전 진단](../../_mockup/game_step14_start/diagnosis.md), [수정 후 순서표·캡처 안내](../../_mockup/game_step14_start/flow_after.md). 기준 `8d8d42f48e8beee6924d804afebe5b219b74314d`, 제품·검증 커밋 `7c77ac4cc2b1a3e1315e9fa2e917b7ff56d988cb`. 브랜치 `codex/v130r-defense-layout`. 사용자 10/17 19:39 요청, 실제 작업일 10/18. 로컬 main 없음/원격 최신 권위 미확정이며 영어 로컬 커밋만 했다.

타이틀 시작+언어→5개 메뉴→세 언어 7문장 프롤로그→바티 질문2턴→이름 입력/확인1턴→본편 관리 대사→조건부0111→지도·건설·3인 배치·전투/명령 안내→전투 직전 본편→첫 전투·승리 대사를 연결했다. 중복 오프닝/구 방 안내를 새 지도에서 제외하고 스페이스 버튼 포커스 막힘도 수정했다. 기존 GPT 그림·프레임/넥슨 폰트 재사용, 신규 생성0. 저장 요약/덮어쓰기 확인/안내 재보기/기본 전투 속도/전투 설정 복귀, 구 저장 대표 복사본 및 새 v6 이어하기를 검사했다.

직접113·실제 렌더113·산출물42검사 실패0, editor import/일반 Main 실기 정상 종료, 최종 stderr0. 자연 DAY1 승리·본편 전투 직전/승리 대사·보유 화자0111 순서 확인. 필수11PNG는 각각1280×720, 건설2단계는 빈 부지 시험 변형이며 기본 지도에서는 이미 지어져 정상 생략한다. 옛 저장 모든 버전·DAY 전수 검사는 아니다. 사용자 저장 원본 미접근/미수정, 격리 APPDATA/시험 복사본만, Godot동시1/종료0. 전체 회귀·전체 플레이·성능·export·별도 검수 미요청/미실행. push/main/태그/Steam/PR/원격 조회0. **다음: 시작 문장·바티 말투·안내 위치에 대한 사용자 확인 대기. 도전과제 실제 연결은0113b.**

---

## 2026-10-17 V130R Step12 HP바 C안 / TARGETED_PASS · 사용자 확인 대기

[인계·변경 목록·검수5장](V130R_STEP12_HPBAR_2026-10-17.md), [성능표](../../_mockup/game_step12_hpbar/performance.md). 기준0111 `0e08fd1c82005a5968a297079b902610da380d6e`, 제품·검증 커밋 `6b4012ffa5328017e4c3f733bcfac821476de63d`. 브랜치 `codex/v130r-defense-layout`. 로컬 main 없음/원격 최신 권위 미확정이며 영어 로컬 커밋만 했다.

사용자10/17 18:22 선택 C를 지정 브랜치 경로에서 가져와 원형 초상+단일 이름 리본+64×8 바/피해0.4초 잔상/회복 초록/보호막/상태 받침/레벨/보스 장식으로 연결했다. 몬스터24·적33종(전용 초상20+단일 자세13), 64px 캐시. 0097 크기/보스1.35·0099 겹침/머리6px/연결선·0100 자세 윤곽 유지. 생존10명 이상 배지만0.85, 설정 비전투 HP바 숨김 기본 끄기/Apply/Cancel/초기화 연결. 웨이브/밸런스/스토리 변경0, DAY29 무전투 유지.

직접732·실제 렌더15항목/실패0, editor import0/stderr0, 알파49개·기존 혼합1637파일 바이트 보존. 같은29유닛/1920/60fps 제한/18초 측정에서59.885→60.031fps(p95 20.748ms). 평균60 유지이며 고정 프레임 시간 보장은 아니다. 요청5PNG·개별 축소본·성능표 완료. 사용자 세이브 미접근/미수정, APPDATA 격리 시험만, Godot 동시1/종료0. 신규 그림 생성0, 선택된 GPT C 원본 재사용. 전체 회귀/전체 플레이/export/별도 검수 미요청·미실행. push/main/태그/Steam/원격 조회 없음. **다음: HP바 화면·혼잡 가독성에 대한 사용자 확인 대기.**

---

## 2026-10-17 V130R Step11 대본·합동기 / TARGETED_PASS · 사용자 확인 대기

[인계·전체 변경 목록](V130R_STEP11_STORY_2026-10-17.md), [감정511턴](../../_mockup/game_step11_story/emotion_table.md), [신규10개 효과·게이지](../../_mockup/game_step11_story/duo_table.md), [320전투 비교](../../_mockup/game_step11_story/balance_table.md). 기준 88cde1418139aded1898d89349d3a9732c532c73, 브랜치 codex/v130r-defense-layout. 구현 ba752d96, 최종 제품·검수표 e147125e396dd377f07c9263cd91dc49947cfd2e. 영어 로컬 커밋만이며 main 권위 갱신/원격 최신성 확정이 아니다.

세 언어 각930턴의 본문을 보존하고 감정511턴을 조정했다. 기존 합류 조건·마지막 대화 후 지급, 실제 보유 화자 블록, 원래 관리 앵커 선행, 첫 출전,7상황 대사(동일25시뮬레이션초), 기억 회상72개, 합동기 장면16개를 기존 UI에 연결했다. 신규10개는45/기억1/함께3일/역할조합5, 최대2장착·멤버 중복 금지·게이지100·전투당1회와 실제 피해/속박/표식/회복/방호/회수를 구현했다. DAY29 준비일·무전투 유지. 새 그래픽/오디오 생성0, 기존 초상화/변형·효과 재사용. Claude 제공 지적을 반영했으며 별도 Claude 재검수는 도구/CLI 부재로 미실행이다.

정적73,027검사·오류 주입13개·Godot직접237·대표1920 화면41검사 실패0, editor import0. 요청6PNG와 개별960축소본 확인. 관련320전투(각4일×4배치×10시드×OFF/ON) 완주·최종 재개5,834검사 실패0. OFF160은 기존0108b 시드별5지표 차이0. ON은 신규10개를 기해금한 가정으로 실제 출전 두 멤버가 있는 ID사전순 최대2개를0게이지부터 자연 충전, 총46회 발동했다. 추천 ON은 D20 80%/50.6%, D24 90%/56.5%, D27 70%/42.3%, D30 80%/48.5%로 목표 범위 안이다. **D30 집중①은50%/25.4%→40%/17.1%로 악화**했고 D20/24/27 집중 우위도 보존했다. 수치 추가 보정0. 모든 자연 해금 경로/모든 조합의 상한/전체 캠페인 검수는 아니다.

기존 확인1,566파일 바이트 보존, 개인 세이브 미접근/미수정(격리 APPDATA·시험 복사본만), 이 작업 Godot 동시1/최종 전역0. 로컬 캡처·상세JSON은 소스 커밋 제외. push/main/태그/Steam/PR/원격 조회0. 전체 회귀·전체 플레이·export·별도 검수 에이전트 미요청/미실행. **다음: 대사 톤·기존 표정 매핑·효과표·DAY30 집중 악화 및 충전 빈도에 대한 사용자 확인 대기.**

---

## 2026-10-17 V130R Step10 D/C 지도 / TARGETED_PASS · 추천 우위 일부 미충족

[인계](V130R_STEP10_DC_2026-10-17.md), [400회 비교표](../../_mockup/game_step10_dc/balance_dc.md), [구현 차이·화면 확인](../../_mockup/game_step10_dc/implementation_notes.md). 사용자 지정0107 `648f46c7c334d62ea231ab9afaa0100b7d9014f8` 위에서 구현했다. 구현 `4ed8bc22be05d5338ca607eeb545e5cb5112ab82`, 최종 코드·자료 검수 `b738a4b66c48401dfb0a2c3cd43c2f0d99d46b8e`. 브랜치는 `codex/v130r-defense-layout`이며 로컬 영어 커밋만 했다. main 권위 갱신이나 원격 최신성 확정이 아니다.

0108a 설계의 D40×20/C48×22·도로206/268·전체 수비22/26·C 옥좌 두 문을 동적으로 조립했다. 내부 image_gen5회로 돌다리·관문·석축·두 문 프레임·고유 바닥을 생성/연결했다. 원본과 프롬프트는 `_mockup/assets_v8_dc/`, 정식 출처는 `assets/source/imagegen/v130r_step10/SOURCE.md`다. DAY20 E→D, DAY27 D→C 이전과 정원D+2/C+3, 소유 건물·병력·함정·자원 보존, 같은 시작 배율과 관련 전투/API를 구현했다. 새 부지는 빈자리다. 전체 화면은 유료 건설10/12개 예시이며 전투 비교는 E8건물 이전·소유20칸이다. DAY29 전투 없는 준비일 유지.

직접3,784검사 실패0, 실제 촬영101검사 실패0, 요청12PNG 축소본 개별 확인을 완료했다. 최종400회(추천100+합법 집중300)에서 모든 날짜의0104/0106 추천 승률·평균HP·금고 손실 곡선을 충족했다. 시간 초과·불법 배치·중복·측정/실제 웨이브 불일치0이다. 기존 웨이브 필드를 보존한 D/C 전용 grade_routes만 추가했다. E6회와 실제 데이터 로더 D22/C30의2회는12필드 대응 차이0, 실제 렌더링2회는11필드 차이0이다.

**추천 우위는 DAY20/21/22/23/24/26/27에서 미충족이다.** 승률 또는 평균HP에서 집중 배치가 더 강한 결과를 그대로 기록했다. 예: DAY20 추천80%/50.6%, 집중①90%/58.9%. DAY25/28/30은 추천의 두 지표가 집중3종 이상이다. 우위만 맞추기 위한 추가 수치 보정은 하지 않았다. **다음: 사용자 확인 대기 — 이 차이를 인정할지, 해당 날짜의 경유·목표부터 추가 보정할지 헤드 판단.**

기존1,449파일 바이트 보존, 개인 세이브 미접근/미수정(격리 APPDATA·테스트 복사본만), Godot 동시1/종료0. 검수 PNG·축소본·상세JSON은 정책상 로컬 산출물로만 유지하며 Markdown·코드·게임 그래픽만 커밋했다. push/main/태그/Steam/PR/원격 조회 없음. 전체 회귀·전체 캠페인·export·별도 검수 에이전트 미요청/미실행. 원격 최신성·main 권위 미확정.

---

## 2026-10-17 V130R Step9 전문화 실제 효과 / TARGETED_PASS · 일부 기획 미완료

[인계](V130R_STEP9_SPEC_2026-10-17.md), [48개 효과·검사 표](../../_mockup/game_step9_spec/spec_table.md), [추천 배치 재측정](../../_mockup/game_step9_spec/balance_with_spec.md). 사용자 지정0106 `9d1e9bf7` 기반, 구현/검증 `57bc8ada1eaceed678f01866a30204c5123be556`. 같은 브랜치의 다른 세션 지도 설계 전용3fda22dc/81199a78(8문서·설계 경로)은 보존했으며 전문화 파일과 겹침0이다. 정책 범위 기준은 직전 부모 `81199a7808c9a9bfe4b6b75ccff44322a20f2c25`다. main 권위 갱신이나 공개 제품 완료를 뜻하지 않는다.

기존12+update4 4+신규/보충32=24종×2를 공통 스탯·스킬·조건/시간·명중/정산 처리기로 연결했다. 기존 DAY2/팀1명(DAY2~3)/DAY4 추가 선택을 재사용하므로 Lv3 대체 규칙은 사용하지 않았다. 배치 정보창의 GPT 아이콘2개 선택, 즉시 테스트 복사본 저장·복원, 구 필드 누락·잘못된 ID·F→E 전환 보존, 명칭·배지·수치 화살표·실제 클릭을 확인했다. 구조 점액의 호위 이동을 적 추격으로 치환하던 지도 어댑터도 보완했다. **직접331·화면76검사 실패0**,1920×1080 검수3PNG와 개별 축소본, 네이티브 투명 GPT 공통 배지2개 및 출처를 보관한다.

60Hz·같은10시드의 DAY15/24/30×미적용/첫안/둘째안90전투를 측정했다. 미적용30행은0106과 승패/옥좌HP/시간/금고손실/생성수가 모두 일치하고 waves.json 불변이다. 첫안 DAY15는100%/72.9%로 승률100% 보고 대상,평균 옥좌90%↑ 없음. 첫안 DAY24·30은70%/51.2%,70%/30.9%로 미적용보다 약해졌고 둘째안 DAY24는90%/87.7%로 강해졌다. 결과를 그대로 기록했으며 웨이브를 조정하지 않았다. DAY29 준비일·전투 없음 유지.

**부분 미완료: 로로 원정 위험−1은 표시·결과 기록 단계만 감소한다.** 기존 원정에 실패/피해 판정이 없어 새 실효 규칙은 만들지 않았다. 악명 추가10%는 실제 적용한다. 해당 데이터는 partial_risk_display_only이며 질문을 남겼다. 베베 기존+30%의 계수 해석, 리듬 범위 기준·화상 피해·배지2개 공유 등도 효과 표에 명시했다. **다음: 사용자 확인 대기 — 이 위험 감소를 표시로 인정할지 실제 규칙을 별도로 정할지 결정.**

기존1425파일 바이트 보존,개인 세이브 미접근/미수정(격리 APPDATA·테스트 copies만),Godot 동시1/종료0. 영어 로컬 커밋만, push/main/태그/Steam/PR/원격 조회 없음. 전체 회귀·전체 캠페인·export·별도 검수 에이전트 미요청/미실행. 원격 최신성·main 권위 미확정.

---

## 2026-10-17 V130R Step8B 합법 집중·경로 분산 / TARGETED_PASS

[인계](V130R_STEP8B_SPREAD_2026-10-17.md), [결과 표](../../_mockup/game_step8b_spread/result_table.md). 기준0105 `414c8881b7f7664563e8843f29e8c4adc8286602`, 검수 `cb6841452e315d25831959f600ea9ff0d0f8b4d0`. E 지도·시설Lv1, 실제 API·정원·식량 안의 집중9/6/5명을 비교했다. 최초160회에서 DAY27/30 평균HP 역전을 재현하여 적 목표·경유를 분산했다. DAY17 investigator 행4: waypoint_room_id=bait_treasure; DAY19 investigator 행3: waypoint_room_id=watchtower; DAY21 investigator 행6: waypoint_room_id=recovery_nest; DAY26 engineer 행5: target_room_id=barracks; DAY27 engineer 행6: target_room_id=recovery_nest; DAY28 investigator 행3: waypoint_room_id=watchtower; DAY28 engineer 행5: target_room_id=ward_core; DAY30 engineer 행7: target_room_id=watchtower.

최종750회에서 추천 승률·평균HP가 합법3종 이상,0104 곡선 이탈0건. 경로 직접78검사, 기존 계산 대응16회씩 두 묶음,75개 배치와 DAY29 시작 차단, 실제 화면2장을 확인했다. 시설 손실은 일시 무력화다. DAY29 준비일·전투 없음 유지. 과밀·새 범위 공격 미적용. 강화 이후 최대 정원은 미검증이며 범위 확인을 사용자에게 요청한 상태다.

기존 1414파일 보존·세이브 미수정·Godot 동시1/종료0. 로컬 영어 커밋만. push/main/태그/Steam/PR 없음. 원격 최신성 미확인. 전체 회귀·전체 플레이·export·검수 에이전트 미요청/미실행. **다음: 사용자 확인 대기.**

---

## 2026-10-17 V130R Step8 후속 — DAY 29 준비일 복원 / TARGETED_PASS

사용자 09:08 지시에 따라 0104 `8ee2908c` 위에서 DAY 29 웨이브만 원본의 빈 배열로 되돌렸다. 제품/검증 커밋 `db507a8686e6019c32b1385f218e5ce38f5b77b3`, 브랜치 `codex/v130r-defense-layout`. [Step8 인계 §11](V130R_STEP8_BALANCE_2026-10-17.md#11-day-29-준비일-복원--2026-10-17-후속-작업)에 근거와 변경 파일을 기록했다.

DAY 29 실제 관리일 진입 직접 시험 1개/7확인 PASS. DAY 28·30 추천 배치 각10회(60Hz, seed130800~130809)의 승패·HP·시간 등은 0104와 일치: DAY28 승률90%/평균 옥좌HP42.7%, DAY30 80%/38.7%. DAY 29는 **준비일(전투 없음)**으로 표기하고 변경 수치 목록에서 제거했다. 다른 날짜 데이터 불변, 기존1397파일 해시 보존, 개인 세이브 미접근/미수정, Godot 최대1/최종0. 영어 로컬 커밋만, 원격/push·태그·Steam·main 변경0. 전체 검수·빌드/export 미요청·미실행. DAY29 전투 추가 확인 대기는 종료하며, 아래 DAY29 전투 수치는 0104 당시 역사 기록이다.

---

## 2026-10-17 V130R Step8 — 꼬깃0103·난이도 재조정 / TARGETED_PASS

[Step8 인계·전체 변경·30일 결과·성장 가정](V130R_STEP8_BALANCE_2026-10-17.md). 사용자 지정0102 `35de2147fb75e097abefa5abf5d5436e627b8771` 위 `codex/v130r-defense-layout`. 최종 구현/검증 **acc253c8a4908a3803652db2e74d7f97c14738d7 / TARGETED_PASS**. 꼬깃은0103 `a34444eb342d5525a8dca22637d5524690d47d33`의 요청 디렉터리를 그대로 채택했다. 런타임PNG4·선택 생성 원본3의 SHA/실제 알파0..255·활성 출처 단일 연결과4방향·96월드px·이름표를 확인했다. 옛0102 조립기의 덮어쓰기는 거부한다.

DAY1~30 추천/몰빵 각10시드, 전후 각600행을 **기본60Hz**에서 측정했다. 추천30/30일의 승률·평균 옥좌 HP가 요청 범위이며 실제 금고 순손실도 발생한다. 원본 추천300회는 전부 승리·HP100%였다(DAY29는 무전투). 웨이브 HP/공격/병력/생성·진격 확률과 추천 최종 수비를 조정했으며 **몬스터 기본·스킬 수치 변경0**. 도둑·조사관의 경로를 분산하고 진격 병력에도 강제 도발은 유지했다. 초기15Hz 후보는30Hz 대조에서 차이가 확인돼 폐기했고 최종 표에 섞지 않았다.

직접 몬스터 런타임 **1821**·Step8 목표/도발/방향/이름 **27** 실패0, 전후1200행 시간초과0·최종 웨이브 일치. 외부 및 작업트리 `_mockup/game_step8_balance/`의 비교표·변경 수치·원자료·꼬깃+DAY7/15/30 화면4장과 개별 축소본 확인. Lv=1+floor((DAY−합류DAY)/3), 모리/돌콩 DAY1 계약, 전문화·기억·진급·유대 보너스 없음, F1~14/E15~30·옥좌1500 가정이다. 몰빵은 중복 슬롯을 허용한 시험 배치이며 실제 누적 캠페인 승률이 아니다. 원본이 비어 있던 DAY29 전투 추가는 사용자 확인 대기.

기존1397파일은 보존 체크포인트 해시와 불변·개인 세이브 미접근/미수정·Godot최대1/최종0. 영어 로컬 커밋만; push·main·태그·Steam·PR·배포0. 로컬 main 부재/원격 최신성 미확정. 전체 회귀·전체 플레이·별도 검수·성능/export 미요청·미실행. **다음: 꼬깃 화면·30일 곡선·성장/계약 가정에 대한 사용자 확인 대기.** 아래는 이전 기록이다.

---

## 2026-10-17 V130R Step7 — 몬스터24종 통합 / TARGETED_PASS

[Step7 인계·전체362경로·차이/가정·전투 표](V130R_STEP7_MONSTERS_2026-10-17.md). 사용자 지정0100 `5fa96c43c8556662667a70309d5948a19da313ba` 위 같은 `codex/v130r-defense-layout`. 최종 구현/검증 **b4bc17544751b8e9147f2ac3949e4cda3a5276c3 / TARGETED_PASS**. 신규10+기존14 데이터·24명 명단·SW/NE/반전4방향·신규30스킬·join_day 대화 후 합류·유지비24종48을 승인 지도에 연결했다. 기존 계약/전선/의회 조건 우선,0097 크기·0099/0100 이름표/실루엣 유지. 꼬깃은 기존 최종본 부재로 GPT2회 중32포즈 v2를 새로 조립했고 native alpha0..254다.

데이터2737·직접1821·실제1920 화면100+합류보완8·6일×10전투60·48시트 알파/기존1391파일 보존 PASS, 최종stderr0. 전DAY 승률100%/옥좌100%로 **너무 쉬움** 표시만 했고 수치 조정0. DAY30 공병 시설 무력화 후 정체는 옥좌 이동으로 수정. 외부 `_mockup/game_step7_monsters/` 필수13파일·축소본 개별 확인. 방향/크기/스킬은 명시한 실제 게임 시험 상황, 시뮬레이션은 날짜 독립 Lv1이며 전체 캠페인 승률 아님.

전문화32개는 데이터 등록/소유 연결 범위(빈 효과 필드 추정/별도 핸들러 미구현). D/C 도면 미정으로 E 유지. 꼬깃 한 펼치기 자세의 등판 노출·감정3슬롯 정규화·지급 순서는 인계에 기록했다. 영어 로컬 커밋만, main/원격/태그/Steam 변경0. 개인 세이브 미접근·Godot최대1/최종0. 로컬 main 부재·원격 최신 권위 미확정. 전체 회귀/전체 플레이/성능/export/검수 에이전트 미요청·미실행. **다음: 헤드의 검수판·난이도 표 확인.** 아래는 이전 세션 기록으로 보존한다.

---

## 2026-10-16 V130R Step4E — 가림 윤곽·수비 분산, 사용자 확인 대기

[V130R_STEP4E_SILHOUETTE_2026-10-16.md](V130R_STEP4E_SILHOUETTE_2026-10-16.md). 기준0099 `29dd21ce` 위, 동일 `codex/v130r-defense-layout`. 구현·검증 `ee108a99e06cf82c809b53b7edec7f35d2fdf251` / TARGETED_PASS. 가려진 몸에만 채움 없는2화면px·불투명도40% 하늘색/붉은색 윤곽, 실제 자세/Atlas 경계 일치. 병영 등각2×2의 고정 home을 칸 안에서 분산해 최근접 발 간격64→88월드px. 교전 이동 코드는 유지.

직접1106·실제 화면322·기존 전투385 checks 실패0/stderr0. 25개 렌더의 본체 일치·빈 내부·가림/줌0.5/0.75/1/적 색상 검사 PASS. 외부 `_mockup/game_step4e_silhouette/` 요청3장과 최종 축소본을 한 장씩 확인. 기존1394파일 SHA256 불변·개인 세이브 미접근/미수정·Godot최대1/종료0. 영어 로컬 커밋만; push/merge/태그/Steam0. main부재/원격 최신 권위 미확정. 전체 회귀/플레이/성능/export 미요청·미실행. 로로는 실제 구조물 뒤 일부 윤곽이며 기존 이름표 비킴 유지. **사용자 확인 대기.** 아래 기록은 역사로 보존한다.

---

## 2026-10-16 V130R Step4D — 전투 이름표·가림 수정, 사용자 확인 대기

[Step4D 인계·전체13경로·거리/가림 실측](V130R_STEP4D_LABELS_2026-10-16.md). 사용자 지정0097 `4188da2a88e40cf82994c74ebc4324487c1cc56c` 위 같은 `codex/v130r-defense-layout`. 구현·검증 **545b8d84b637104ec472a49f1268cf2512ab3d67 / TARGETED_PASS**. Atlas 그림의 투명 여백 좌표를 복원해 실제 발 위치와 머리를 맞췄다. 현재 자세·화면 알파 top−6px, 자기 몸 X 유지·위아래 충돌 회피·비켜난 박스 연결선, 전투 때만 건물/문 아치와 공통 발Y 깊이를 활성화하고 앞 구조물에 가려진 몸 부분만 기존 하이라이트 색조 반투명 윤곽으로 표시한다. 0097 몸 높이/대형/보스 배율 유지·수치/그림/저장 변경0.

직접 **1042**·실제 E/F 화면/가림 **384**·기존 크기 **949** 검사 실패0·최종stderr0. 외부 `_mockup/game_step4d_labels/` 요청4장·거리 표·JSON/투명 보조 렌더, 최종 축소본4장을 한 장씩 확인했다. 실제 알파32개 모두 화면내·충돌 전 **6~7px**, 앞턱 뒤 실루엣2094px/실제 몸 영역 변화2068px·뒷벽 앞 길 대조0px. E/F는14명 시험 해금+원본 웨이브 첫 접촉이고 가림 대조는 실제 길 칸 일시정지 배치다. 충돌 이동Y 약−129~+172px는 연결선으로 표시하며 취향은 사용자 확인 대기. 전체 플레이/FPS·모든 조합 검증 아님.

기존 혼합1394파일 해시 불변·개인 세이브 미접근/미수정·앞 단계 시험 저장3개 바이트 불변, Godot최대1/종료0. 영어 로컬 커밋만·push/merge/태그/Steam0. 로컬 main 부재·원격 최신 권위 미확정. 전체 회귀·전체 플레이·별도 검수·export 미실행. **다음: 사용자 확인 대기.** 아래 Step4C는 크기 기준을 보존하되 이름표 위치/깊이 처리는 이번 수정이 우선한다.

---

## 2026-10-16 V130R Step4C — 유닛 실제 확대 재작업, 사용자 확인 대기

[Step4C 인계·전체12경로·24개 알파 실측·성능](V130R_STEP4C_SCALE_2026-10-16.md). 사용자 지정0095 `0ef246e074d126351a32d9e64cc5d4d354207535` 위 같은 `codex/v130r-defense-layout`. 최종 코드 **6c74f18236e2b0b32e84c6814d4eba36f97c3ff9 / TARGETED_PASS**. 폭 제한을 제거하고 공통 몸 높이96월드px(시작0.75에서72px), 기존 large×1.15·보스×1.35, 실제 알파 발 중심·자세 높이 보정·발Y 정렬, 이름/HP 충돌 회피·스킬/피해 숫자 줌 비례를 연결했다. 전투 수치/데이터/그림 원본 변경0. 아래 Step4B의76×88 폭 제한/보스1.25 기준은 이번 작업으로 대체한다.

직접 **949**·실제1920 화면 **227**·성능 **5**·기존 E전투 **385**, 실패0·최종stderr0. 외부 `_mockup/game_step4c_scale/`에 `place_scale.png`, `battle_e_day7.png`, `battle_f_day3.png`, `crowd.png`, `size_table.md`, `performance.md`와 측정 보조 증거. 최종 축소본4장 한 장씩 확인. 같은 실제 프레임/화면 변환의 투명 보조 렌더 알파>0 외곽을 측정한 **각6종/총24개 모두 PASS**: 일반65–77px, 대형82–83px, 보스97px. 초기63/81px 실패는 자세 보정 후 재측정했다. E/F는 원본 웨이브 첫 접촉, crowd는 보스·대형 적 포함19명 일시정지 합성 배치다.

동일18대10 새 성능: 평균 **60.0126fps**, P95 **19.988ms**, P99 **27.239ms**. 단일18초 표본이며 지속60fps·개선 확정 아님. 기존 혼합1394파일 해시 불변·개인 세이브 미접근/미수정·앞 단계 시험 JSON3개 불변, Godot최대1/종료0. 영어 로컬 커밋만·push/merge/태그/Steam0. main 부재·원격 최신 권위 미확정. 전체 회귀/전체 플레이/별도 검수/export 미실행, 쓰러진 자세/모든 순간·조합·다른 기기/장시간 성능은 미검수. **다음: 사용자 확인 대기.** 아래 기록은 이전 세션 이력으로 보존한다.

---

## 2026-10-16 V130R Step6 — 식량·합류, 사용자 확인 대기

[Step6 인계·전체32경로·충돌/합류 조건·가정·검사](V130R_STEP6_FOOD_2026-10-16.md), [DAY1–30 추천/풀 배치 표](V130R_STEP6_FOOD_SIMULATION_2026-10-16.md). 사용자 지정0093 `898cbae8` 위 같은 `codex/v130r-defense-layout`, 구현·검증 **8fcc8eef39895180d4e60520b999facafdb4c6d3 / TARGETED_PASS**. 기존14 배치 유지비/대기0·부족 개체 다음 전투 공격×0.8/회복 둥지 차단·정산 내역, DAY구간 수입15/23/30/34·창고30/45/60/75, 병영 식2/포식 심장 별도 식2 제거를 연결했다. 원정·칙령 보상/수입 보너스는 유지한다. 기존2계약 선택·전선/엔딩·의회 조건 우선, 승인 지도 합류 대화 후 명단 추가·계약쌍 재열기 보존. 신규10 제외.

직접 **195**·실제1920 화면/합류 **21**·기존 E전투 **385**·포식 심장 **40**, 총 **641** 검사 실패0·최종stderr0. 외부 `_mockup/game_step6_food/`에 요청4장·축소본 한 장씩 검토·60행 시뮬레이션/CSV·JSON·감사. 표는 DAY1부터14전원 시험 해금·E수비칸·보상0의 경제 부하 시험이고 실제 합류 일정/전체 플레이가 아니다. 결과는 검증용 승리 콜백 후 실제 DAY8 전투다. v5/v6 고정 시험 복사본 Continue·기존 명단 보존·새 굶주림 v6 재열기 확인, 개인 1.2.12/1.3.0 원본 출처 검증은 아니다.

기존1394파일 해시 불변·개인 세이브 미접근, Godot최대1/종료0. 영어 로컬 구현/문서 커밋만·push/merge/태그/Steam0. main 부재·원격 최신 권위 미확정. 수입→고정순 부분 지급→창고, 완납/대기는 다음 정산 해제는 기획 미명시 가정. 기존 결과 우측 패널 덧붙임·짧은 합류 대사·승인 지도/개인 캠페인 전체 통합 경계·전체 회귀/플레이/export 미실행은 인계에 기록했다. **다음: 사용자 확인 대기.** 아래 Step4B/Step5는 이전 작업 기록으로 보존한다.

---

## 2026-10-16 V130R Step4B — 전투 크기·가독성, 사용자 확인 대기

[Step4B 인계·전체11경로·크기/정렬·검사·성능](V130R_STEP4B_SCALE_2026-10-16.md). 사용자 지정0093 이후 `3b224657937b97186cdcbef565b92492234b543c` 위 같은 `codex/v130r-defense-layout`. 구현·검증 **59ef4d651cc0f9beca2ef159034ae29819bc6eb3 / TARGETED_PASS**. 배치/전투 공통76×88월드px·시작0.75에서 최대57×66px(푸딩57×40.5px 일치), 적 동일·레온/셀렌1.25배, 발Y 정렬, 이름/HP 별도 충돌 회피·선택 스킬창 회피, GPT 밝은 조각 HP 녹/적색, 피격·스킬/투사체·Tween 비례 확대를 연결했다. 데이터/전투 수치·그림 원본 변경0.

직접 **308**, 실제1920 화면 **247**, 성능 **5**, 기존 E전투 **385**·F진행 **357** 검사 실패0·최종stderr0bytes. 동일18대10 평균 **59.9968fps**, P95 **19.843ms**, 기존 mean_physics_ms **12.0461ms**. 이 필드는 Godot1초 최대 물리시간 반복 평균이며 실제 틱 평균이 아니다(공식 소스/별도 진단은 인계). 성능 개선 확정 없음. 외부 `_mockup/game_step4b_scale/` 요청3장·performance.md·원본/JSON·최대1000×600축소본 한 장씩 확인. 비교는 같은 카메라 동일영역, contact는 실제 DAY7·crowd는 보스 포함 합성 겹침 배치.

기존1391파일 해시 불변·Step4B 전후 시험 JSON3개 불변(추가 Step5 직접 검사는 자기 시험 복사본만 재기록), 개인 세이브 미접근, Godot최대1/종료0. 영어 로컬 커밋만·push/merge/태그/Steam0. main 부재/원격 최신 권위 미확정. 전체 회귀·전체 플레이·별도 검수·export 미실행. 혼잡 이름이 머리에서 멀어질 수 있음·다른 기기/모든 보스 조합은 미검수. **다음: 사용자 확인 대기.** 아래 Step5/Step4는 역사 기록으로 보존한다.

---

## 2026-10-16 V130R Step5 — F 지도·등급 진행, 사용자 확인 대기

[Step5 인계·전체29경로·이전 규칙·검사·차이](V130R_STEP5_GRADE_F_2026-10-16.md). 사용자 지정0091 `0185aa1a889e4599f31e371e47bea672cdc6d7ec` 위 같은 `codex/v130r-defense-layout`. 구현·검증 **9a0a20b9d52ae02655c536bdebb8c03034024dac / TARGETED_PASS**. F22×16을 기존 assets_v7d GPT 조각으로 동적 조립하고, 길74·물44·다리8·함정4·수비15칸을 도면과 대조했다. stage_01 DAY1–14=F, stage_02 DAY15부터=E, stage_03/04는 도면 미정으로 E 유지. 건물 ID/강화/정원/자원 보존, 같은 종류 기본 자리→빈 자리, 몬스터 같은 건물 슬롯→초과 대기, 함정 가까운 마른 길, 공간 부족 전체 거부를 연결했다. 결과 다음 날 콜백에서 지도 교체/배치 유지도 확인했다.

직접 **357**, 실제1920 화면 **23**, 기존 E 전투 **385** 검사 실패0·최종stderr0bytes. F DAY3 원본 탐험가3/도둑1/수습 용사1을 기본4명 Lv1로 **149.22초 방어 성공**, 함정1·스킬44·금화손실0. DAY14 웨이브는 플레이하지 않았고 시험 날짜14의 실제 다음 날 콜백으로15/E를 검증했다. 외부 `_mockup/game_step5_gradeF/` 요청5장·비교·differences.md·transition_rules.md·JSON, 최대1000×600 축소본 한 장씩 최종 확인. 0087 같은 화면당 칸 수(1920에서0.75/96×48), F중심(2112,1120). 시작 옥좌 위·외부 다리 일부가 잘리는 점, E 옥좌/금고 그림 재사용·F별도 누수 그림 없음, E에서 회복/결계핵 무료 지급 없음은 그대로 기록했다.

기존1390파일 해시 불변·기존 step2/3 시험 저장 불변·개인 세이브 미접근, Godot 최대1/종료0. 영어 로컬 구현/문서 커밋만, push/merge/태그/Steam0. main 부재/원격 최신성 미확정 유지. 개인 캠페인/스토리/식량 정산 통합·D/C 도면·전체 회귀/플레이·export는 미실행. 수동 F 시작은 `tools/run_v130r_step5.ps1 -Fresh`(파일 삭제 없이 이전 시험복사본 무시), 생략하면 step5 복사본 이어가기. **다음: 사용자 화면·이전 규칙 확인 대기.** 아래 Step4 기록은 보존한다.

---

## 2026-10-16 V130R Step4 — 실제 지도 전투, 사용자 확인 대기

[Step4 인계·전체 변경 파일·방→범위 매핑/API·검사·차이·성능](V130R_STEP4_BATTLE_2026-10-16.md). 사용자 지정0089 `eaf0eeac409d6a5b814af3d6203752b881637631` 위 같은 `codex/v130r-defense-layout`. 최종 구현·검증 **76fde6a887dea2c547f5891fec09ae93d3fcd22f / TARGETED_PASS**. 기존 CombatSceneController/Unit/웨이브·스킬·결과를 재사용하는 지도 어댑터로 도로A*·건물 목표·수비 칸 목줄·길/임시 함정·6태그 API·5건물 효과·아이콘 전술/속도/인접 스킬·직접 조종을 연결했다. 원본 전투/유닛/웨이브/적 데이터 수정0.

직접 **385**, 화면 **22**, 성능4 검사 실패0·최종stderr0bytes. 실제 DAY7 탐험가4/도둑2, 고유7명 Lv1로 **89.65초 방어 성공**, 함정10회·실제 스킬25회·금고 손실0. 별도18 대10 합성 부하1920×1080은 평균 **60.00fps**, P95 **20.17ms**이며 지속적60fps 보장은 아니다. 외부 `_mockup/game_step4_battle/` 요청6장·비교·differences.md·performance.md·JSON, 최대1000×600 축소본 한 장씩 확인. GPT 신규1회 직접조종v2 네이티브 알파0..255, 명령/속도는 승인 GPT 재사용.

기존1383파일·앞 단계 시험 저장 바이트 불변, 개인 세이브 접근/수정0. Godot 전0/우리 실행 최대1/최종0, 외부 Godot 감지 때 실행 거절·타 작업 종료0. 영어 로컬 커밋만, push/merge/태그/Steam0. main 부재·원격 최신성 미확정. 설계서3-1/3-3 원문 미확인, 감시탑1.18 사거리·범위+수비 칸·목줄3칸/명령6초·기존 결과 프레임 밀도는 사용자 확인 대기. 개인 캠페인 저장/신규10종/식량 정산 통합·전체 회귀/모든 보스·조합 검수는 이번 미실행. 다음: Step4 화면과 가정 확인, 신규 몬스터는 인계3절 API 사용. 아래 Step3 기록은 보존한다.

---

## 2026-10-16 V130R Step3 — 몬스터 배치, 사용자 확인 대기

[Step3 인계·전체 변경 파일·검사·차이 표](V130R_STEP3_PLACEMENT_2026-10-16.md). 사용자 지정0088 `b1297e02e431d3b8e9c4209bbd88ef28b605670e` 위 같은 `codex/v130r-defense-layout`. 구현·검증 **6ca4c895b121a50b58ae15c1c729c9aeccda6fd4 / TARGETED_PASS**. 건설↔배치,14개체 하단 명단/잠금/전원시험해금, GPT 그림 드래그·수비 칸 하이라이트·교체/해제, 개체 바로 옆 정보창, 역할 추천 자동·전부 해제, 식량 합계/굶주림 경고, 별도 step3 JSON 저장·실제 재열기까지 연결했다. 자동11명22/일, 전원 수동14명29/일은 E등급23/일 초과 경고. 실제 식량 차감은0095 후속.

직접172·실제 화면/입력56 checks 실패0, 요청1920×1080 캡처6장+비교/차이 표·축소본 개별 확인. 외부 `C:/Users/blueh/Desktop/진행중인프로젝트/_mockup/game_step3_place/`. 기존1,383파일 해시변경0·이전 시험 저장 불변·개인 저장 미접근·Godot 최대1/종료0. 전체 회귀/플레이/별도 검수/export·push·merge·태그·Steam 미실행. 로컬 main 부재/원격 권위 미확정 유지. 기본 시트에 사선 방향이 없어 좌우 반전, 초기14명 Lv1·기본4명/나머지 잠금(시험 `-UnlockAll`), 로로는 새 기획 배치 허용, 캠페인 합류/전투/정산 미연결, 설계서3-3 원문 미확인. **사용자 확인 대기.**

---

## 2026-10-16 V130R 2E — 원형 메뉴 축소, 사용자 확인 대기

[2E 인계·반지름·캡처·검증](V130R_STEP2E_RADIAL_2026-10-16.md). 0087 `7d28603d1fe792043525dfaafa1871e907c19a06` 위 같은 `codex/v130r-defense-layout`에서 진행했다. 구현·검증 **7edacee99619bb0e757f174da4fd1f2893c9d88c / TARGETED_PASS**. 시설 알파 외곽 중심/반경+8px와 아이콘 최소 간격을 사용한다. 시작 배율0.75에서 병영173px·감시탑143px·금고116.75px, 원판도 같은 반지름이다. 방 바닥/벽 전체를 크기 기준에서 제외했다. 가장자리에서는 안쪽180도 호 우선, 불가하면0.28초 카메라 이동. 정보창은 원 옆 반지름+56px이다. 0087 카메라·폰트 유지.

직접2,523·실제 화면/입력709·독립 감사220 checks 실패0. 외부 `C:/Users/blueh/Desktop/진행중인프로젝트/_mockup/game_step2e/`에 실제1920×1080 `radial_barracks.png`, `radial_watchtower_edge.png`, `radial_vault.png`, `info_upgrade.png`와 축소본/근거 저장, 최종 축소본4장을 개별 확인했다. 기존 혼합1,386파일 해시변경0·세이브 미수정·Godot최대1/종료0. 전체 회귀/플레이/별도 검수·export·push·merge·태그·Steam 미실행. 로컬 main 부재·원격 권위 미확정. 병영은 본체 외곽165px로 예상150px보다 조금 크며 금고는 반원 간격 부족으로 원 배치다. **사용자 확인 대기.**

---

## 2026-10-16 V130R 2D — 시작 카메라·한글 폰트, 사용자 확인 대기

[2D 인계·계산표·캡처·검증](V130R_STEP2D_CAMERA_FONT_2026-10-16.md). 사용자10/16 18:33 지시에 따라 0086 완료 `056d3c5a2a5e20485ae2c9d62588cc84e0815471` 위, 같은 `codex/v130r-defense-layout`에서 진행했다. 구현·검증 **31f051d5ec7b71bd3abc93a8390ce894f0309aa4 / TARGETED_PASS**. 이후 인계/CURRENT만 영어 로컬 문서 커밋한다. 로컬 main 부재·원격 최신 권위 미확정 유지.

시작은 승인된 `game_step2b/radial_edge.png` 직전 카메라 **중심(1930,1390), 1920×1080 배율0.75**다. 다른 해상도는 `0.75×min(폭/1920,높이/1080)`,1280×720=0.5로 같은 지도 범위를 유지한다. 종횡비가 다르면 긴 축에 칸을 추가 표시한다. 키2 복귀·F 전체·미니맵 사각형 갱신을 확인했다. 0085 옥좌·입구 맞춤 계산은 시작 기본값에서 제외하고 함수는 보존했다. 제목/이름은 기존 MapleStory Bold, 수치/본문/툴팁은 Light로 바꿨고 정보 제목 폭을 조절했다.

직접 **5,184**, 실제 화면/입력 **5,192**, 캡처·보존 감사 **11 checks**, 실패0. `C:/Users/blueh/Desktop/진행중인프로젝트/_mockup/game_step2d/`에 `start_1920.png`, `start_1280.png`, `compare_start.png`, `font_info.png`, `font_bar.png`와 축소본/근거를 저장했다. 축소본5장을 한 장씩 확인했고 기준 지도 패치는 픽셀100% 일치했다. 기존 혼합1,386파일 해시변경0, 사용자 세이브 미사용, 시험 배치 바이트 비변경, Godot시작0·동시최대1·종료0. **push·merge·태그·Steam·전체 회귀·전체 플레이·별도 검수·export 미실행. 사용자 확인 대기.** 아래2C의 원형/인접 정보창 규칙은 유지하며2B의 시작 맞춤/기존 폰트는 이번 지시로 대체한다.

수동 재현: `powershell -ExecutionPolicy Bypass -File tools/run_v130r_step2d.ps1`. 기존 Godot이 있으면 실행을 거절하며 개인 APPDATA/LOCALAPPDATA를 격리한다.

---

## 2026-10-16 V130R 2단계 보정 2 — 원형 메뉴·인접 정보창, 사용자 확인 대기

[2C 인계·수정 규칙·필수 캡처·검증](V130R_STEP2C_RADIAL_2026-10-16.md). 사용자 지시에 따라0085 `40c1c8d602388a19530f3060998b0b37c9f8a3ca`에서 같은 `codex/v130r-defense-layout`을 계속했다. 구현·검증 **307537d5bff87a58ba42fad4d01b1b85aa057cb8 / TARGETED_PASS**, 이후 인계/CURRENT만 영어 로컬 문서 커밋한다. main 부재·원격 최신 권위 미확정 유지. push·merge·태그·Steam 조치 없음.

5개 아이콘을 **건물 중심·고정 반지름·동일 각도 간격의 단일 원/호**로 묶었다. 지도 그림과 겹침을 허용하고 UI/화면 경계를 피하도록 전체 회전·호 전환 또는0.28초 카메라 이동을 적용했다. 기존 GPT 흑요석 반투명 원판과 칸 하이라이트 금빛 둘레를 표시한다. 정보창은 원 바깥 좌/우의 **반지름+56px** 거리에 붙이며, 왼쪽 아래 작은 그림은 우상단 `닫기`로 옮기고 실행 그림에 `강화 확인`/`해체 확인` 이름을 붙였다. 새 이미지 생성0·원본 수정0.

직접 **1,124**, 실제1920 화면/입력 **339**, 독립 기하·캡처·보존 감사 **277 checks**, 최종 실패0. **`C:/Users/blueh/Desktop/진행중인프로젝트/_mockup/game_step2c/`**에 요청한 `radial_barracks.png`, `radial_watchtower_edge.png`, `radial_throne_near_ui.png`, `info_upgrade.png`, `info_dismantle.png`5장을 실제1920×1080으로 저장하고1000px 이하 축소본을 한 장씩 확인했다. 상단 경계 검사는 옥좌 쪽 결계핵을 실제로 UI 가까이에 둔 후 회피시킨다.

수동 재현: `powershell -ExecutionPolicy Bypass -File tools/run_v130r_step2c.ps1`. 사용자 세이브 미사용·APPDATA 격리·기존 시험 배치 바이트 비변경, 기존 혼합1,386파일 해시변경0. Godot시작0·최대1·종료0. **전체 회귀·전체 플레이·별도 검수·배포 미실행. 사용자 확인 대기.** 아래2B의 개별 메뉴 분산/먼 빈자리 정보창 배치와 해당 품질 판단은 이번 수정으로 대체하며, 나머지 시작 구도·비용·탭/HUD·미니맵 구현은 유지한다.

---

## 2026-10-16 V130R 2단계 보정 — 시작 카메라·건설 UI, 당시 기록

[2단계 보정 인계·계산식·해상도 표·UI 검증·차이](V130R_STEP2B_UI_2026-10-16.md). 사용자10/16 16:33 지시에 따라 같은 `codex/v130r-defense-layout`, 기준 `03728d71c615a5ba353540c3640d7f33a4ba7550`에서 계속했다. 구현·검증 **99ff71b3723273f418570982381f03570aabf6cf / TARGETED_PASS**, 후속은 이 인계/CURRENT만 영어 로컬 문서 커밋한다. main 부재·원격 권위 미확정 유지. push·merge·태그·Steam 업로드 없음.

시작 화면은 옥좌 의자/계단·입구 문 전체 알파 외곽이 모든 실제 UI와 분리되는 최대 확대를 화면 크기로 계산한다. **1920×1080 배율0.591951(기존0.43 대비37.663% 확대), 중심(1779.441,995.305)**.1280×720=0.394631,2560×1440=0.789271,1920×1200(16:10)=0.721062. 키2 복귀·F 전체. 정보창의 이름/레벨·정원/영향 효과·강화 전후 비교/환불, 비용 자원그림+숫자 동일 줄·부족 표시, 원형 메뉴의 이름/강조·충돌 회피, 상단 비활성 단계 탭·자원 HUD, 실제 조립 맵 축소 미니맵/화면 GPT 프레임·클릭 이동을 구현했다. 기존 GPT 출처 있는 조각 재사용, 새 생성0·새 그림0.

직접 **2,004** / 실제 화면·입력 **375** / 캡처·기존파일 보존 **87 checks**, 실패0. **`C:/Users/blueh/Desktop/진행중인프로젝트/_mockup/game_step2b/`**에 필수 순수/QA 시작·3해상도+16:10·강화/환불·가장자리·부족 비용·미니맵 이동 캡처, 좌우 비교·차이CSV·카메라 수치/좌표·로그를 저장했다. 미리보기는1000px 이하로 한 장씩 확인했다. 목업과 하단 가로 바·GPT 판/실제 수치·충돌 회피 시 벌어진 메뉴 등의 차이는 인계에 그대로 기록했다.

수동 실행: `powershell -ExecutionPolicy Bypass -File tools/run_v130r_step2b.ps1`. 개인 세이브 경로 미사용·APPDATA 격리·기존2단계 시험 배치 바이트 비변경, 기존 혼합1,386파일 해시변경0. Godot시작0·최대1·종료0. **전체 회귀·전체 플레이·별도 검수·배포 미실행. 몬스터 배치 UI·전투 연결 미진행. 사용자 확인 대기.** 아래2단계의0.43·미니맵/단계 탭 미구현 기록은 이번 보정으로 대체하며 역사 기록으로 보존한다.

---

## 2026-10-16 V130R 게임 반영 2단계 — 사용자 확인 대기

[동적 지형·건물 배치·GPT 건설 UI·시험 저장·필수 캡처·차이표 인계](V130R_STEP2_PLACEMENT_2026-10-16.md). 사용자 OK10/16 13:34 “1단계 통과, 2단계로”에 따라 같은 `codex/v130r-defense-layout`에서 `68010529613cd4a03d1a67851cc4d410570214b7`을 이어 작업했다. 구현·검증 **3d8c49661041cf47f855e536e1826bf6224a2317 / TARGETED_PASS**, 이후에는 인계 문서만 영어 로컬 커밋한다. push·merge·태그·Steam 업로드 없음. 로컬 main 부재·원격 최신 권위 미확정 유지.

실제 관리 화면의 별도 안전 진입점에서 칸 아틀라스·이중 격자 경계 조립, 드래그/클릭 건설, A* 길·방향별 문·자동 다리·정원 수비 칸·영향 칸, 하단7 GPT 아이콘·건물 둘레5아이콘·건물 옆 정보/확인창, 길 위1칸 함정, `tmp/v130r_step2/copies/layout_test.json` 저장·재진입 복원을 연결했다. 승인plan의 길 전체·문·수비18칸 동일. 직접 **2,762**, 실제1920×1080 GUI **263**, 캡처/알파/아이콘/보존 감사 **46 checks**, 모두 실패0. 1단계 art-only 평균 RGB차이 **0.0407285/255**, 대표10영역 이동량0. 내부 GPT 투명 칸 그림1회 생성, 원본·프롬프트는 외부 `ui_icons_v2/`와 저장소 출처 폴더에 보존했다.

산출물은 **`C:/Users/blueh/Desktop/진행중인프로젝트/_mockup/game_step2/`**. 필수9상태 캡처, `regress_vs_step1.png`, `compare_ui_vs_mockup.png`, 차이CSV·감사JSON·로그를 확인한다. **엄밀한 기본2배0.75는 양 끝 동시 표시가 불가능해0.43 안전 맞춤으로 대체했으며 이 요구와의 차이가 남아 있다.** 하단 바는 세로형 목업과 다르고, 설계서4-3 원문은 경로 미제공으로 대조하지 못했다. 개별 함정 가격·50% 환불·시각 오라·시험 상태와 성 건설 수 해석도 인계서에 구분했다.

안전 수동 실행: `powershell -ExecutionPolicy Bypass -File tools/run_v130r_step2.ps1`. 개인 세이브 대신 v5/v6 추가 사본으로 Continue했고, APPDATA/LOCALAPPDATA도 격리했다. 기존 변경1,383파일 해시변경0, Godot시작0·최대1·종료0. **전체 회귀·전체 플레이·별도 검수·배포 미실행. 몬스터 편성 UI·전투 연결 미진행. 사용자 확인 대기.** 아래1단계의 “2단계 자동 진행 금지”는 이번 사용자 승인으로 대체하며 과거 기록으로 보존한다.

---

## 2026-10-16 V130R 맵 반영 1단계 — 사용자 통과 (당시 인계 보존)

[구현·필수 캡처·목업 차이표·안전한 테스트 진입 인계](V130R_STEP1_MAP_2026-10-16.md). 사용자 확정10/16 12:42의 `assets_v7d/final`·피벗 표·조립 규칙과 `plan_E_cells.txt`를 실제 GameRoot 관리 화면의 선택형 미리보기에 반영했다. 같은 `codex/v130r-defense-layout`, 기준 `acc7f048d3bd9141c6511d7f99561ec3efeb277c`, 구현·검증 **40c857b3f7ec72d35ea0e00e87bd856bb4c81bfc / TARGETED_PASS**. 이후 인계 문서만 영어 로컬 커밋한다. push·merge·태그·Steam 업로드 없음. 로컬 main 부재는 유지되며, 원격 main 조회 SHA는 캐시 origin/main과 같은 `0ac9fdc7f1a5f3d2e8cc23ca2ec771873094c53b`다. 이 항목은 브랜치 로컬 세션 진입점이다.

E32×18·고정3/건물5·내부 다리3·입구 다리·18수비칸,128×64 투영·옥좌 위 꼭짓점, 승인53조각+기하조립56개·335이미지 노드, 기본96×48칸·이동/확대·경계 제한을 구현했다. 건물 드래그·전투·캠페인 저장 이관은 미연결이다. `powershell -ExecutionPolicy Bypass -File tools/run_v130r_step1.ps1`로 사용자 저장/설정과 분리된 실제 관리 화면을 연다.

직접1,893 / 실제 GUI1,916 checks 실패0, 기존 v5/v6 파일 **복사본** Continue PASS. `C:/Users/blueh/Desktop/진행중인프로젝트/_mockup/game_step1/`에 **game_full.png·game_zoom2x.png 각1920×1080, compare_game_vs_mockup.png 3840×1080**, 차이CSV·검증JSON·최종 로그를 저장하고 직접 열어 확인했다. 대표10영역 이동오차0px, 원본53조각 해시/피벗 동일. 남은 차이는 조작 UI와 축소 필터(art-only 평균 RGB오차1.967/255), 확대 시 화면 밖 일부다. 버튼/메뉴 겹침은 수정·재캡처했다. **설계서3-1~3-3·4-4 원문 위치 미제공으로 원문 자체 대조는 미실행**이며 명시 조건·확정 조립 규칙을 우선 재현했다.

기존 사용자 파일887개·import/UID5,498개 SHA변경0, 시작 혼합 변경1,386엔트리 보존·제외. Godot시작0·최대1·종료0. 이미지 생성·배포·전체 회귀·전체 플레이·별도 검수 없음. 다음은 필수 캡처와 차이표의 **사용자 확인 대기**이며2단계로 자동 진행하지 않는다. 아래0068/0069 기록은 역사 자료로 보존한다.

---

## 2026-10-15 V130R 회색 박스 2차 — (가)/(나) 방어선 비교 · 사용자 확인 대기

[구현·고정 좌표·배치 불가 근거·검증·캡처·재실행 인계](V130R_GRAYBOX2_2026-10-15.md). 0068 결과 `a10372fb807f152fbb7598d5df0967c15f541714`에서 같은 `codex/v130r-defense-layout`을 이어서 작업했다. 최종 코드·검증 SHA **47826664f000eebab38e0dd57d64d52b7c6e8cc1 / TARGETED_PASS**, 이후 인계/CURRENT만 영어 로컬 문서 커밋한다. 로컬 main 부재·원격 최신 권위 미확정 유지. push·merge·태그·배포·이미지 생성 없음.

실제 관리 화면에 (가)18×16 / (나)30×18, 1차→2차→최종 방어선, 평평한 용암 수로 폭2·고정 다리3개·옥좌/금고 뜰 분리·같은 구역 가지길·몬스터1칸 빨간 네모를 연결했다. **(가)는 5개 배치, 병영/회복 둥지/결계핵 각4×4 배치 불가(각288좌표 유효0). (나)는 요청8개 모두 배치**한다. 건물 축소나 전투·저장 이관·밸런스 변경은 없다.

직접 **233,058 checks / 실패0**, 서로 다른 무작위 **(가)100+(나)100=200개 연결100%**, 용암 위 건물/길·떨어진 길·가지길 구역 이탈0. 실제 관리 화면 GUI **2,360 checks / 실패0**. `C:/Users/blueh/Desktop/진행중인프로젝트/_mockup/graybox2/`에 **defense_ga/defense_na PNG각1920×1080+TXT, compare_ga_na.png 3840×1080**, 검증JSON3을 준비했다. 캡처/덤프636칸·몬스터5/12칸 대조 PASS. 사용자 파일887개·기존 import/UID5498개 SHA변경0. 기존 혼합 변경1384개 보존·커밋 제외, Godot 시작0·최대1·종료0. 전체회귀·전체플레이·별도검수 미요청/미실행.

다음: 두 크기안과 방어선 모양을 사용자에게 제시한다. **사용자 확인 대기**이며 크기 선택이나 후속 아트·전투 연결로 자동 진행하지 않는다. 아래 0068 및 이전 기록은 역사 자료로 보존한다.

---
## 2026-10-15 V130R 수비 배치 회색 박스 — 사용자 확인 대기

[규칙·변경 파일·직접 검사·실제 캡처·재실행 인계](V130R_GRAYBOX_2026-10-15.md). 사용자 지정 `codex/v131-android` HEAD `8a3aa44e8828e4128d3d5401b5471248c622991e`에서 `codex/v130r-defense-layout`을 생성했다. 최종 코드·검증 SHA **bfc547f4407941cfa9813d8824c0aeda0eee5ad0 / TARGETED_PASS**. 이후 이 문서와 인계만 영어 로컬 문서 커밋한다. 원격 최신 권위 미확정 유지, push·merge·태그·Steam/Play 업로드·출시 폴더 수정 없음.

실제 관리 화면의 기본 꺼짐 디버그 플래그로 18×16 직사각형, 고정 입구/옥좌/금고, 자동 2칸 도로, 4면 문 선택, 드래그·오라·수비 점·막힘 거부를 연결했다. 자유 도형 장식 비활성화, GameRoot.gd 수정·이미지 생성·밸런스·기존 저장 변경 없음. 총 8개는 고정3+이동5, 임시 건물 2×2로 해석했다. 정식 전투/저장 이관은 이 단계 범위 밖이다.

직접 **237,981 checks**, 서로 다른 무작위 유효 배치 **200개**의 주 경로400/400·문1600/1600 연결, 길 조각/폭/짧은 직선/가림0, 정원 일치 PASS. 후보466 중264거부·2중복을 구분 기록했다. 실제 GUI28 및 기존 자동길105,137 PASS. `C:/Users/blueh/Desktop/진행중인프로젝트/_mockup/graybox/`에 정확1920×1080 **A/B/C/drag/reject PNG5 + TXT5**, 검증JSON3. A/B/C 바닥·길768칸 픽셀/덤프 일치·수비 점 각12 확인. 격리 APPDATA, 사용자 파일698 SHA변경0, Godot 최대1·종료0. 전체회귀·전체플레이·별도검수 미요청/미실행. 기존 혼합 변경1,384개 보존·커밋 제외.

다음: 사용자에게 5장과 칸 덤프를 보여주고 구조·8개 구성·임시 크기를 확인받는다. **사용자 확인 대기**이며 다음 아트/출시 단계로 자동 진행하지 않는다. 아래 기록은 보존한다.

---
## 2026-10-15 Android 첫 테스트 APK·AAB 준비 (0065)

[산출물·설치 경로·도구·검증·제한·S23 인계](ANDROID_BUILD_V131_2026-10-15.md). 0064 핸드오프 커밋과 OGG131개를 확인하고 `2f2439b`에서 같은 `codex/v131-android`를 계속 사용했다. 구현·검증 SHA **1113dcc53db067951406ec11cb030e7db0ae9b57 / TARGETED_PASS**, 제품 1.3.0 유지. 이후 인계/CURRENT만 로컬 영어 문서 커밋한다. push·merge·태그·Steam·Play 업로드·릴리스 키 생성 없음.

`C:/Users/blueh/Desktop/진행중인프로젝트/_android/`에 **mawangcastle-1.3.0-test.apk 511,279,349bytes**, **무서명 AAB 508,466,477bytes**, `README_설치방법.txt`를 준비했다. JDK17·공식 Godot4.6.3 Android 템플릿·SDK/에디터 경로 설정, arm64·mobile_touch_ui·Android60fps·가로·기존 mobile 렌더 프로필·격리 일러스트173개/1280px 적용. 배경 전환 전체 정지+안전저장, 복귀 메뉴, 뒤로가기 기존 취소, 전투 화면 켜짐을 추가했다. 전투 강제 종료 시 마지막 안전 체크포인트부터 복원하는 기존 제한은 유지한다. 패키지 후보 `com.dklee.mawangcastle`은 가정, 출시5,000원은 이번 빌드에 결제 설정하지 않았다.

AndroidLifecycle41/v6저장212/StageOne41/모바일정책3 PASS, 실제173개 크기·APK 서명/CRC·AAB bundletool validate/unsigned PASS. **API36 임시 에뮬레이터의 ARM64 변환 지원을 확인하고 실제 APK 설치·한국어 타이틀/설정·HOME/HOT 복귀·시스템 BACK·앱 내부 settings.cfg 저장 PASS**. SwiftShader 한계는 호스트 GPU로 전환했으며 초기 로딩 오류0, 화면 전환 can_process 기존 유형 진단2건은 별도 기록했다. **S23 실기는 미실행**이다. Windows 비교 export·실제 타이틀v1.3.0·창 닫기·stderr0 확인, GUI누적5/20·대표3장. 기존1382 import/UID SHA 일치·Steam 준비35파일 크기/시각·기존 프리셋 보존. 기록된 Godot 전0·최대1·후0, 가상 기기/앱도 종료·최종0. 추가 실행한 구형 continuity89검사중6실패는 시작SHA에서도 동일 재현, 구형 저장 smoke는 삭제된 상층 상수 parse error이며 PASS로 기록하지 않았다. 기존 테스트 기대값 변경0, 전체회귀/전체플레이/별도검수 미요청·미실행. 로컬main 부재·원격 최신 권위 미확정 유지.

다음: S23에서 설치 안내대로 첫 화면·소리·터치·홈/뒤로가기·이어하기를 확인한다. 사용자 제공 S23 2340×1080·1920×1080게임/좌우210px·48dp≈126px 정보는 기록만 했고 여백·버튼·핀치·툴팁 수정은 별도 작업이다. 구형 검사 이관·최종 패키지명·릴리스 키도 별도 결정이다. 아래 0064/0063/Steam 기록은 보존한다.

---

## 2026-10-15 V131 오디오 OGG 공통 전환 완료 (0064)

[131개 품질 표·루프·Windows PCK 비교·인계](V131_OGG_AUDIO_2026-10-15.md). 사용자 확인 0063 측정 `956c01c`·인계 `de371ed` 이후 `codex/v131-android`에서 완료했다. 구현·검증 SHA **4e93eb7ee38f3b86ca978e96ee0657c5d708b9a8 TARGETED_PASS**, 제품 1.3.0 유지.

WAV 131개 532,432,444bytes → OGG 131개 73,643,914bytes로 **86.17% 감소**했다. BGM 21개·앰비언스 4개는 q7/스테레오 44.1kHz, 효과음·짧은 큐 106개는 q5/모노 44.1kHz다. 길이 차이 0초·샘플 peak ≤ -1.314604dBFS·클리핑 샘플 0개·LUFS 차 ±0.5 이내다. 기존 2초 가공 루프 25개의 접합부 검사와 무작위 5곡 스펙트로그램 비교를 완료했다.

import UID·동적 반복·0.65초 MusicRotation·현행 참조·Lyria 승격/coverage와 테스트를 OGG로 이관했다. U5F 5572 / StageOne 41 / AudioManifest 16 / Python 파이프라인 32 / 카탈로그 13 / release-validator 11 PASS. Godot import 1회·Windows Steam preset export 1회 성공(출력 tmp), PCK 662,020,948 → 629,823,432bytes로 **4.86% 감소**했다. OGG 131개·WAV/이전 sample 0개다. 기존 WAV가 이미 PCK에서 압축되어 있어 소스 감소율과 다르다.

기존 Steam-1.3.0-Ready 35파일·assets/source·v05/v122 역사 매니페스트는 불변이다. 무관한 기존 import/uid 1382개는 보존하고 커밋에서 제외했다. Godot 전 0개·최대 1개·후 0개, GUI 캡처 0개, Sweep·갤러리·이미지 생성 0회다. 전체 회귀·전체 플레이·검수 에이전트·직접 청취·Android 실기는 미실행이다. 로컬 main 부재로 원격 최신 권위는 미확인이다. **로컬 영어 커밋만 수행했으며 push·merge·태그·Steam 배포는 없다.**

다음: 헤드가 커밋·품질 표를 검토한 뒤 같은 브랜치의 Android 후속 작업에 연결한다. 초기 실패·수정 내역·측정 정의·샘플 피크와 dBTP 차이는 인계 문서를 참고한다.

---


## 2026-10-15 Android 전환 1단계: 화면 측정 완료 — TARGETED_PASS

[화면별 전체 표·마우스 전용 조작·대표 캡처·재실행·세션 인계](ANDROID_TOUCH_AUDIT_2026-10-15.md). 사용자 지정 `9befdd2afc32bbf1f0a231bae5bd840b09d33cfe`에서 `codex/v131-android`를 새로 만들었다. 측정 도구 구현·검토 SHA는 **956c01c**이며 이후에는 handoff/CURRENT만 문서 커밋한다. 현재 제품 1.3.0·화면·스토리·데이터·자산·출시 파일 변경0, 로컬 영어 커밋만 수행한다. push·merge·태그·export·Steam 변경 금지 유지.

터치 모드·한국어·1920×1080·글자 배율1.0으로 **34상태, 최종107검사/실패0**, JSON/커버리지·불량 증거6종 거부 검사 PASS. 입력 영역518관측 중467크기 미달(활성487중439), 버튼만457중448미달·버튼 사이20px 미만282쌍. Label/RichTextLabel486중30px 미만101·36px 미만389. 모두 상태별 중복을 포함한 관측 수이며 고유 결함 수가 아니다. 맵은 관리104/전투96 world px 반경·카메라 변환·유닛 겹침과 실제 picker8px 격자 근사를 분리했다. 관리 지도 가운데 드래그/전투 휠 확대·축소/hover 설명 의존을 목록화했다. **미달 수정은 이번 범위 밖**이다.

증거 `tmp/android_audit/audit.json`, `summary.json`, 화면별JSON, 대표PNG **누적12/20장·직접 확인12장**, 최초 캡처 상태JSON은 `capture_run/`에 보존했다. 보완 재측정은 추가 촬영0. 최종 실행은 Godot 전0·최대1·후0·stderr0bytes. 초기 콘솔 실행은 엔진1+보조1프로세스였고 이후 직접GUI 실행으로 교정했으며 초기부터 엄격한1프로세스를 지켰다고 기록하지 않는다. 초기 실패와 의회 선행 조건/인자 오류 로그 보존·기대값 약화0. 기존1498파일 바이트 보존, Steam-1.3.0-Ready35파일 크기/시각 보존 확인. 무관 import·UID 커밋0. 실기Android·20:9 렌더·모든 해금/언어 조합·전체회귀·전체플레이·검수에이전트 미실행. 병렬 에이전트는 읽기 전용 입력 소스 조사만 수행했다. 로컬 main 부재·원격 최신성 미확정은 계속 명시한다.

다음: 헤드가 보고서와 대표 화면을 검토하고 별도 2단계에서 128/20/36/30 기준 UI 수정 우선순위와 모바일 대체 입력을 결정한다. 아래 Steam 1.3.0 출시 준비 기록은 보존하며 이 브랜치를 출시 승인으로 해석하지 않는다.

## 2026-10-15 V130 BGM15곡·출시 후보 폴더 완료 — TARGETED_PASS

[최종 인계·17파일 목록·관련 검사표·빌드/ZIP·실패 재개 기록](V130_RELEASE_BUILD_2026-10-15.md). 시작f4f4367, 제품/빌드/검증 `74f175365d77dbb67619099a160ee1821147946b`. 누락곡 귀환의 난롯가(Hearth of Return/归来的炉火)를 사용자 승인 추가1회에 성공해 신규15곡·runtime131 active·장면5/5/5/5/5 연결 완료. 누적17요청(성공15/기존거절2), SDK자동재시도0, 추정USD1.20·실청구 미조회. U5F5572/manifest15/pipeline29/catalog13/launcher5 PASS, 테스트 기대값 변경0. 사용자 청취 전 상태 보존.

패치노트3언어 실제15곡, 기존 문서 공백3건만 수정. 공식Godot4.6.3/Windows Steam export exit0, 최종EXE 실제 입력 새게임→DAY01관리·정상종료 PASS, KO/EN/ZH_CN1920×1080 v1.3.0 캡처 직접 확인. Content7파일/PCK3705·신규15곡/ZIP CRC·원본바이트 PASS. `C:\Users\blueh\Documents\Codex\2026-10-13\task\Steam-1.3.0-Ready`의 ZIP `MawangCastle-v1.3.0-SteamContent-74f1753.zip`: **689415304bytes**, SHA256 `50284b446f56c63807a658293c9a5f8f6ae3b580622b0c85b3af0e91462a413b`. Evidence·패치노트3개·HTTP업로드 안내 포함,1.2.12 사전 기준35파일 해시 일치.

로컬 영어 제품 커밋74f1753, 이후 handoff만 커밋. push·merge·태그·Steam 업로드/Commit/default/공지0. Godot/EXE최대1·전후0·최종0, 기존import1423/UID31 제외·보존. 로컬main 부재, origin/main과 읽기 원격main 일치. 전체회귀·전체플레이·별도검수·실청취·Steam실설치·2PC Cloud 이번 미실행. repository-policy **PASS(892파일/166커밋, 검사HEAD4484f72)**. 기존1454파일 바이트 보존 PASS, Godot 신규UID44개도 제외(최종미추적75). 다음은 헤드의 후보 인수이며 공개조치는 현재 승인 범위 밖이다. 아래 PARTIAL/대기 문구는 이전 단계 기록이다.

## 2026-10-15 V130 버전·승격 안내 정리 — PARTIAL / 출시 빌드 차단

[출시 빌드 준비 인계·완료/미완료 범위·검증·재개 순서](V130_RELEASE_BUILD_2026-10-15.md). `codex/v130-map-overhaul`, 시작 `8d4023e`, 구현·표적 검증 `ea44d080fd5775924289a28526f6a323c818eb71`. 프로젝트/Windows 설정/게임 내 버전·공지를 1.3.0/1.3.0.0으로 바꾸고, 금화720·악명720은 보유 자격이며 차감하지 않는다는 안내를 KO/EN/ZH 대사·관리·전투 시작 메시지에 반영했다. 사용자 09:33 질문1~4 권장안 확정과 [1.5.0 DLC 백로그](../design/plans/V150_DLC_BACKLOG_2026-10-15.md)를 기록·연결했다. 수치·자원 판정·장식 전투 효과 변경0.

버전 검사85·의회1층303(720 미차감 추가)·StageTwo1126·depot validator 도구 테스트11·격리 소스 공지 GUI25 PASS. 소스1920 3언어 공지·정확한v1.3.0·영어 잘림 수정 확인. 버전 고정 테스트 기대값은1.3.0으로 갱신했고 기대값 약화0. 소스 표적 TARGETED_PASS는 최종 EXE나 통합 출시 PASS가 아니다.

**BGM 커밋은 존재하지만 실제14/15·엔딩1곡 미생성 및 기존 필수 검사 실패가 남아 있다.** 사용자에게 15곡 완료 대기/14곡 범위 변경을 질문했으나 답변 미수신. 추가 생성·검사 완화·15곡 완료 표기0. 요청한15곡 패치노트 항목, 공식 export·manifest·최종 EXE 스모크·Steam-1.3.0-Ready·ZIP·Evidence/업로드 안내는 **미완료**다. 기존1.2.12 폴더는 읽기만 했다. 다음은 BGM 완료 SHA 또는 사용자 범위 변경 확인 후 인계8절 순서로 재개한다.

영어 로컬 커밋만 수행, push·merge·태그·Steam 변경0. 기존import1423·UID31 보존·제외. Godot 최대1·최종0. 로컬main 부재·원격 최신 권위 미확정. 아래 BGM/QA 기록은 과거 단계 증거로 유지한다.

마지막 origin/main 기준 repository-policy는 기존 기획 문서2개의 공백3건으로 FAIL이다(상세는 출시 빌드 인계7절). 이번 작업범위 `8d4023e...HEAD`의 diff --check는 PASS. 기존 문서를 추가 수정하거나 정책 실패를 PASS로 바꾸지 않았다.

## 2026-10-15 V130 BGM 실제14곡 연결 — PARTIAL / 추가 승인 필요

[실제 생성·음량 표·요청 원장·검증 실패·재개 인계](V130_BGM_2026-10-15.md). 구현 `46f602a9e8925103afc701ff8a88ccab3823a9e5`: Lyria 성공14곡/HTTP400거절2회, 총16요청·실패곡 재시도1·SDK자동재시도0, 추정$1.12(실청구 미조회). `공성전 뒤의 집`1곡은 최초/허용 재시도 모두 입력 거절돼 추가 승인 전 호출 금지다. 추가1회 승인을 요청했지만 답변을 받지 않았다.

14곡 길이109.778~142초/기존 장면 LUFS 일치/피크≤-3.22/2초 루프/자동점검 PASS, SOURCE는 **사용자 청취 전**. 장면5/5/5/5/4, runtime131선언(active130/planned1)·WAV130 coverage validate PASS. MusicRotation/0.65초 전환 유지. Godot import1회·StageOne41 PASS, U5F5566중1실패·매니페스트15중1실패·pipeline29중2실패1오류·catalog13중2실패는 누락1곡 때문에 남았다. 목표15곡 및 지정 전체PASS는 **미완료**, 안정판 병합/배포 후보가 아니다.

로컬 영어 구현/문서 커밋, push0. Godot 매실행 전후0·최대1·최종0. 기존import1423/UID31 제외, 새오디오import14 포함. 다음은 헤드의 누락곡 추가1회 승인 여부 결정 후 해당1곡만 생성·연결·실패 검사 재실행이다. 아래 BGM 준비·기존 QA는 이전 세션의 기록이다.

## 2026-10-15 V130 BGM 15곡 생성 준비 완료

[생성 준비 인계·실행 파일·실패 재개·render/promote/연결 절차](V130_BGM_PREP_2026-10-15.md). 사용자 지정 `codex/v130-map-overhaul`, 기준 `b4a99cc9789f5e4a55a0cf85aff4441bb2bd3a36`에서 **구현/표적 검증 `a28a10432d0393a8831e970f5d1fe40ebb068603` TARGETED_PASS**. 타이틀3·관리3·전투2·결과3·최종/엔딩4의15곡 컨셉과 `tools/audio/lyria_v130_manifest.json`을 준비했다. 기존 v05/v122 전체 coverage·기본 입력은 유지한다. 제품 버전1.2.12/실제 음원·playlists·카탈로그는 보존한다.

**오프라인 plan15요청·후보1·예상USD1.20**(기존 단가이며 최신 청구 미확인). validate PASS, pipeline27/launcher5 PASS, doctor는 google.genai/miniaudio 미설치·키NOT_SET를 사실대로 보고한다. `C:\Users\blueh\Desktop\진행중인프로젝트\_orchestra\BGM_생성_1.3.0.bat` 생성 완료. 15곡/비용 표시→Y 확인→기존 setup→run의 보안 키 입력→generate --execute→키 가림 진행/결과 로그→pause 순서다. 실제 BAT/setup/유료 생성은 실행하지 않았다.

네트워크/API/키입력/음원생성/Godot/이미지생성/push0, 기존 import1423·무관UID31 커밋 제외. 로컬main 부재·원격 최신 권위 미확정. 다음: 사용자가 BAT를 실행해 Y·키를 직접 입력하고 실제 run-id/로그를 전달한다. 후속 세션에서 원본보존·preview채택·render/promote·전체131개 runtime manifest/카탈로그·장면당5곡 연결·표적 검증을 수행한다. 아래 전체 QA 결과는 **BGM 추가 전 제품 SHA의 이력**이며 앞으로 새 오디오 연결의 검증으로 재사용하지 않는다.

## 2026-10-15 V130 최종 QA 전 다듬기·요청 전체 회귀 완료

[최종 QA 인계·전체47묶음 결과표·실패/재검증·검토 SHA](V130_FINAL_QA_2026-10-15.md). 사용자 지정 `codex/v130-map-overhaul`, 시작 HEAD `e7c708e8383763c9393868d8cfa51a7e7284fe99` 확인. 소스·검사·제안서·패치노트26파일을 **84a54abb9b6bf50d2790f28df3845dd4bdd7dbbd / 요청 범위 PASS**로 영어 로컬 커밋했다. 이후 인계/CURRENT만 커밋한다. **push 금지**, 버전 메타데이터 **1.2.12 유지**, 배포·태그·Release0.

관리 기본 카메라는 배치된 방+건설 여백에 맞추며 기존 `지도 전체`는 잠긴 구역까지 유지한다. DAY1/실제 DAY15 확장 기본 방 크기는 전체 지도 대비 약1.97/1.98배다. 잠금 면 명암·투영 빗금·경계를 강화하고 자물쇠 위치를 유지했다. 설정3언어 직접 버튼·행 아이콘·패배 픽스처 보상+0·기존 알파 전투 아이콘·사수/기본 아이콘을 정리했다. 터치 영문 문구 폭 부족은 아이콘 간격4로 보정했다. 게임 수치·데이터·스토리·저장 스키마·전투 M5 카메라/미니맵 제어 소스는 변경하지 않았다.

**전체 회귀47/47 PASS**, 최종 새 게임→DAY1 필수 배치→첫 방어 승리→결산 GUI98, 1280 네이티브 터치 다듬기89, 독립 정적 검토 미해결 P1/P2 0. StageOne41/S1Followup131/StageTwo1126, U5-A280/B3319/C1115·touch1129/D11613/E19409/F5480, Perf9, M0 200회105137, M1 481×2, M2 DAY1 14929·DAY12 28046, M3 mouse111/touch116, M4 direct516/GUI518/투영14445, M5 mouse/touch66씩·길이3표본, M6 212·v5이관37, 의회1층GUI302·시즌286 및 관련 목표/엔딩/지원/오디오 계약이 포함된다. 초기 U5-B·구 현지화 기대값과 실제 터치 영문 표시 문제는 수정·재검증했으며 기대값 약화0, 초기 실패 로그 보존. 최종 진입 JSON은 `tmp/v130_qa/final_results.json`이다. 기존 can_process 진단7건은 구분 기록했다.

[밸런스 제안서](../design/v20_map_builder/V130_BALANCE_PROPOSAL.md)는 길 길이 측정·실제 건설 칸·성장 자격·장식 평가를 구분하고 현행 수치 유지안을 권고한다. [KO](../release/PATCH_NOTES_1.3.0_KO.txt)·[EN](../release/PATCH_NOTES_1.3.0_EN.txt)·[ZH_CN](../release/PATCH_NOTES_1.3.0_ZH_CN.txt) 패치노트는1.2.12 노트 형식의 **배포 전 초안**이다.

대표4장: `tmp/v130_qa/day1_default_1920.png`, `day15_expanded_default_1920.png`, `settings_languages_1920.png`, `first_defense_1920.png`. 생성 누적 **19/20**, 확인용 패배/전체 지도2파일 정리·덮어쓰기 이력은 capture_manifest에 기록했다. Godot 최대1·각 실행 전후0·종료0. 이미지 생성/Sweep·갤러리/export/자연30일 완주/실기 터치/공개 배포0. 기존 import1423·무관UID31 보존·커밋 제외. 로컬 main 부재, origin/main과 실제 원격 main이0ac9fdc7로 일치하는 읽기 조회만 했다. 최신 정책 권위 확정 대신 사용자 지정 범위를 따랐다.

다음: 헤드가 로컬 커밋·대표4장·결과표를 검토한다. 사용자가 수치 유지·720 보유 자격 안내·장식 역할 및1.3.0 메타데이터 적용 여부를 결정한 후 별도 버전 적용·출시 후보 빌드로 진행한다. E18 기존 두 층 구도 그림은 보존했고 교체는 후속 지시 범위다. repository-policy도28파일 범위 **PASS**, 결과는 `tmp/v130_qa/repository_policy.log`에 남겼다. 아래 기록은 이전 단계의 역사적 근거로 유지한다.

## 2026-10-15 V130 M4 부지 투영 보정·지정 회귀 완료

[M4 인계 11절: 0048c 재개·투영 보정·검증 표·대표 3장](V130_MAP_M4_2026-10-15.md). `codex/v130-map-overhaul`, M4 구현 e2f8606 확인, M5 정책 인계 `4a6cc321d703215b973a6891ddf30a6695f4bef0`에서 관련 미커밋 3파일을 이어서 사용했다. 코드·검증 **9813f6922c12bc3b8d1b28bb773fb2761044c76b TARGETED_PASS**, 제품 표기1.2.12 유지. 이후 인계/CURRENT만 영어 로컬 커밋한다. 로컬 repository-policy도 5파일·코드/문서 2커밋 기준 PASS, 최종 로그는 `tmp/v130_m4fix/repository_policy_final.log`.

기존 돌 타일을 방·길과 같은 쿼터뷰 마름모 바닥에 투영했다. 뒤쪽 두 사선 변에 낮은 성벽·기둥·기존 화로, 같은 사선 변을 공유하는 어두운 잠긴 바닥·중앙 자물쇠·연속 기단/경계를 적용했다. A1 밝은 포장길과 A5 소마왕성 문구 유지. 전투 경로/판정/수치·게임 데이터·실제 부지/해금·저장 형식·새 이미지/음원 변경0. 넓어진 시각 경계는 실제 이동/건설 칸을 늘리지 않는다.

투영 GUI14,394(4등급·DAY15실제확장·1920/1280·칸포함·연접/중앙·전투/자원불변), M0 200회105,137/M1 481/M2 DAY1 14,865·DAY12 28,009/M3 mouse111·touch116/M4 direct504·GUI506/M6 212/의회302, StageOne41/S1Followup131/StageTwo1,101/U5-A280/B3,259/C1,027/D11,613/E19,400/F5,420/Perf9/저장이관37/영어API16 **모두 이번 재개에서 PASS**. 기존 검사 기대값 변경·약화0. 기존 S1Followup 엔진 진단7건은 분리 기록. 전체 회귀·자연 완주·별도 검수 에이전트·export NOT_REQUESTED.

대표 `tmp/v130_m4fix/day1_1920.png`, `day15_expanded_1920.png`, `day1_1280.png` **3장 유지**, 이전 시도까지 보수적으로 누적 상한12/12·재개6장·전후 합성0. Godot 최대1·매 실행 전후0·종료0. 기존 import1423/무관UID31 보존·커밋 제외. push/fetch/원격조회/PR/태그/배포/이미지생성/Sweep·갤러리0. 로컬 main 부재·원격 최신 권위 미확정.

다음: 헤드가 코드/문서 커밋과 대표 3장을 검토/통합한다. 이전 M5 인계의 ‘별도 미커밋 시각 오버레이’는 이 코드 SHA로 확정됐다. 아래 M5/M4 최초 구현/의회/M6 기록은 해당 시점의 역사적 검증이며 유지한다. 출시/배포는 별도 범위, push 금지 유지.

## 2026-10-15 V130 M5 관전 화면·길 길이 측정 완료

[M5 인계·검증 표·실제 높이/비율·길 길이 결과·삭제 목록](V130_MAP_M5_2026-10-15.md). `codex/v130-map-overhaul`, M4 0048 구현 e2f8606/인계271ab7a/정책76465fc 확인 후 시작했다. 구현·검증 **32251f61038ef32c1ed2d7f8a72e5d5c9c877ec2 TARGETED_PASS**, 프로젝트/manifest 1.2.12 유지. 이후 docs/handoff만 영어 로컬 커밋한다.

물리 몸체 크기를 유지하는 기본 줌, 피해/공격/스킬/왕좌 위협의 자동 카메라·유닛 추적, 드래그/휠/5초 복귀·자동/수동 및 설정, 실제 벽 알파/깊이의 진영별 실루엣, U5-C 정책/즉시 행동/CP/선택 상세를 유지하는 40+88 HUD, 방/길·적/아군 점·시야/클릭/터치 미니맵을 연결했다. GUI에서 발견한 얇은 스타일 자기 교차와 건설 드래그의 이름표 스냅도 수정했다. 게임 수치·밸런스·스토리·새 이미지/음원 변경0.

1920/1280 mouse/touch 4장: 실제 몸체 **87.05~112.62px**, 상·하단 고정 띠의 합 **128px/85.33px = 11.85%**. 미니맵·모드 버튼·펼친 상세는 별도 영역으로 측정했다. 미니맵 클릭/네이티브 터치·자동/수동·중복 입력·버튼 경계·GPU PASS. M5 mouse GUI52/최종 직접57/touch GUI62, U5-C mouse1027/touch1045 포함 지정 기존 표적 검사 전부 PASS. 기존 검사 19파일 기대값 변경0·130 JSON 데이터 동일. 자연30일/전체 회귀/별도 검수 에이전트/export NOT_REQUESTED.

M6 측정은 첫 적의 실제 출발/다음 방/왕좌를 관측하고 같은 정의·속도·실제 경로의 비교전 Unit 완주를 따로 확인했다. 가까움/기본/멀리 **9.23/9.80/10.37초**, 왕좌 진입8.52/9.08/9.65초. 실제 전투 첫 적은 모두 왕좌 도착 전 격퇴·종료25.57초 유지. 수치 변경0, 상세 결과는 인계 표에만 기록했다.

`tmp/v130_m5/` GUI **20/20장**, 대표4장 유지/초안16장 삭제·원장 기록. Godot 최대1·매 실행 전후0·종료0. 기존 import/무관UID와 별도 작업 `PlotPresentation.gd`, `V130PlotProjectionTest.gd/.tscn` 3파일을 보존·M5 커밋 제외했다. 캡처의 부지 배경에는 이 미커밋 시각 오버레이가 포함되어 있으므로 M5 검증 SHA와 구분한다. push/fetch/PR/태그/배포/Sweep·갤러리/이미지 생성0. 로컬 main 부재; origin/main 서버·캐시 일치 조회만 확인했다.

다음: 헤드가 M5 로컬 커밋·대표4장과 별도 부지 배경 작업을 함께 검토/통합한다. 버전 적용·E18 그림·정식 출시 검수/배포는 별도 범위다. 아래 M4/의회/M6 기록은 완료된 이전 세션이다.

## 2026-10-15 V130 M4 꾸미기·맵 가독성 보정 완료

[M4 인계·A1~A6 전후·기대값 이전·검증·삭제 목록](V130_MAP_M4_2026-10-15.md). `codex/v130-map-overhaul`, 의회 1층 0047 구현391c543/인계4c34d7e를 확인하고 시작했다. 구현·검증 **e2f86062be700f4c0763b6d6188e18411c23bd6a TARGETED_PASS**, 프로젝트/manifest 1.2.12 유지. 코드 SHA 이후 인계/CURRENT만 문서 커밋한다.

밝은 돌 포장길·하나의 석조 바닥/부지 경계·미해금 잠금·부지 폭 뒷벽·확장 후 전체 맞춤·3언어 성 이름/내부 결과 태그 정리·첫날 병영 이름표 회피를 완료했다. 기존 타일/화로·절차적 그리기만 사용, 이미지/음원 생성0. 전투 길·수치·자원·승급 조건·부지 해금 변경0.

6종 장식 팔레트·빈칸 클릭/네이티브 터치·가능/불가 미리보기·취소/제거/되돌리기·위압감·F~S 화면 평가, v6 배치/Continue·승급 좌표 보존을 연결했다. 성장 기본0/20/40/60 + 꾸밈 최대10의 표시 평가만 추가했고 실제 graph 등급/전투/해금에는 쓰지 않는다. 필수 승급의 새 방/길과 충돌하는 장식은 장식만 빈칸으로 옮긴다. 선행 의회 전환의 구 저장 현재/복원 스냅샷 지표 누락도 수정하여 실제 개인 v1~v5 복사본 Continue와 원본 보존을 회복했다.

표적 PASS: StageOne41/S1Followup131/StageTwo1091/U5-A280/B3259/C996/D11613/E19400/F5384/Perf9/M0 200회105137/M1 481/M2 DAY1 14928·DAY12 28041/M3 GUI 마우스111·터치116/M6 212/의회302/v5이관37/영어API16/M4 직접502·최종GUI506. M2의 폐기된 ‘의회 구 맵’ 기대값 1개를 실제 1층 그래프/경로 검사로 이전했으며 약화0·다른 기대값/원본 복사본 변경0이다. 전체 회귀·자연30일·별도 검수 에이전트 NOT_REQUESTED.

`tmp/v130_m4/` GUI 누적20/20, 실제 전후 비교 대표4장만 유지·원본/초안20장 삭제 목록/원장 기록. Godot 최대1·매 실행 전후0·종료0. 기존 import1423/무관UID31 보존·커밋 제외. push/fetch/PR/태그/배포/Sweep·갤러리0, 서버 main 읽기 조회1. 로컬 main 부재, origin/main 서버·캐시 일치만 확인했다.

다음: 헤드가 로컬 커밋·대표4장 검토/통합. M5 관전/미니맵·E18 그림·제품 버전 적용·정식 출시 검수/배포는 별도 범위다. 아래 의회/M6 및 이전 내용은 완료된 역사 기록이다.

## 2026-10-15 V130 의회 1층 서사·상층 제거 완료

[의회 1층 적용·검색 표·기대값 이전·검증·다음 작업 인계](V130_COUNCIL_1F_2026-10-15.md). `codex/v130-map-overhaul`, M6 `4be55fa`/`deb6d94` 확인 후 사용자 제안6절을 그대로 먼저 `4df43c1`로 커밋했다. 구현·검증 **391c5435e6eb1d0fb71bc3444acad661a2757bbe TARGETED_PASS**, 프로젝트/manifest 1.2.12 유지.

의회를 M6 자유 배치·폭2 자동 길에 연결했다. DAY16 보조 목표 개방, 등급 미달/포화 부지 임시 배치·진행 유지, 기존 등급 자격에 따른 +6칸 확장·실제 해금 날짜·확장 구역 이전을 적용했다. 상층3배치·계단 큐·층 탭/전환 키는 제거했다. 왕관실 실제 HP/억제/복구, 금고3초 경고/4초 수거와 기존 손실/회수, 베스퍼 실제 연결 경로를 검증했다. 새 속도/게임 수치/그림0.

E18 “넓어진 땅, 하나의 왕좌”: 개체별 출전 담당 구역 고정, 왕관실HP비율80·확장 생존비0.25·각1·실패0 유지. 내부 ID/E18/기존 보상·그림 보존. v6 구 층 큐/위치 폐기·HP/보상 이관·과거 실적 미환산·원본 보존·실제 DAY18 저장/Continue PASS. ko/en/zh_CN 연결 서사·목표 UI/경보·기록 이전 완료. 사용자 노출 잔존0, ID/경로64·숫자형식 오탐4.

의회 최종GUI **302 PASS**, 기존 30일 선택 서비스286, E17~E19 48/E20~E22 53, 데이터14/모드20/목표18/저장v5 37/전초26/포포19/베스퍼20/U5-B3145/C996/F5372/시설120/왕관이동202/기본지원253/절도190/연대기24/오디오9/그림60/관리행동·StageOne41 PASS. 통과한 기존 결과는 재사용하고 새로운 연결/실패/화면만 확인했다. 전체 회귀·자연30일전투완주·검수 에이전트 NOT_REQUESTED.

대표4장 `tmp/v130_council/`, 누적8/20·초안4장 삭제 목록. 최종포커스 재검사 추가캡처0. Godot 최대1·매실행 전후0·종료0. 기존 import/무관UID 보존·제외. **push/fetch/원격조회/PR/태그/배포/이미지생성/Sweep·갤러리0**. 로컬 main 부재·원격 최신 권위 미확정.

다음: 헤드 검토/통합, E18 새 1층 그림은 별도 후속 제작. M4·M5·정식 출시 검수는 별도 지시 범위다. 아래 M6 및 이전 내용은 완료된 역사 기록이다.

## 2026-10-15 V130 M6 저장 v6·부지 확장 완료

[M6 구현·개인 세이브 원본 보존·검증·길이별 측정·다음 작업 인계](V130_MAP_M6_2026-10-15.md). 사용자 지정 `codex/v130-map-overhaul`, M3 이력/인계 확인 후 `dbeb8c8`에서 시작. 코드·검증 SHA `4be55fac177e52d2dbd38e90a40c0dedff7554f0` **TARGETED_PASS**. 프로젝트/manifest 1.2.12 유지.

v6 우선 Continue, v1~v5 자동 변환, 부지 크기·자유 좌표/회전·해금 이력 저장, 자동 폭 2 길 재생성 완료. 손상 좌표/누락 왕좌는 원본 아카이브 후 안전 배치로 복원하며 정상 해금 날짜를 유지한다. 반복 실패마다 원본을 보존하고 v6 쓰기 실패/중단 복구·설정 프로필 전용 편집·새 게임 삭제를 연결했다. 기존 성 진화/요구치로 30×20→36×20→42×20→48×20, 기존 배치 보존·신규 구역 판정과 ko/en/zh_CN 안내를 제공한다.

실제 개인 v1~v5 5개는 tmp 복사본에서 Continue PASS, 사용자 원본 SHA256 변경0. M6 direct212/GUI209, StageOne41/S1Followup131/StageTwo1061/U5-A280/B3145/C997/D11613/E19400/F5480/Perf9, M0 200회105137/M1 481/M2 DAY1 14789·DAY12 27966/M3 마우스111·터치116 PASS. 기존 테스트 기대값 변경0. 전체 회귀·전체 플레이·별도 검수 에이전트 NOT_REQUESTED.

DAY1 동일 시드/수치/웨이브로 경로 991.74/1051.85/1111.95px 측정: 모두 25.57초 방어 성공(첫 교전2.03초, 왕좌 도달 전 격퇴). 게임 수치·밸런스 변경0, 후반 밸런스 결론으로 확대하지 않는다. 대표 캡처 `tmp/v130_m6/` 4장, 누적8/20·초안4장 삭제 목록 기록. Godot 단일/매 실행 전후0, 종료0. 기존 import1423/uid31/의회 제안 변경 보존·커밋 제외. **push/fetch/원격 조회/PR/태그/배포/이미지 생성/Sweep·갤러리0**. 로컬 main 부재·원격 최신 권위 미확정.

다음: 헤드 검토/통합 및 확정 의회 1층 서사 적용. M6는 상층/의회 상태를 보존하고 기존 의회 그래프를 선행 변경하지 않았다. 의회 적용에서 v6 해금 구역·등급 미달 임시 시설·상층 제거·E18 보상 기록을 연결/검증한다. M4 꾸미기·M5 관전 및 출시 검수/배포는 별도 범위다. 아래는 이전 작업의 역사 기록이다.

## 2026-10-15 V130 M3 배치 UI·첫날 튜토리얼 완료

[M3 구현·검증·캡처·다음 작업 인계](V130_MAP_M3_2026-10-15.md). 사용자 지정 `codex/v130-map-overhaul`, 기준 `be39d0a`; M0/M1/M2 포함 확인 후 작업. 코드·검증 SHA `f85510dab7a81872ae83e5420d5fbff3c475ecbb` **TARGETED_PASS**.

U5-B 카드/상세 재사용, 자유 좌표 고스트·실시간 자동 길의 녹색/불가 빨강, 즉시 설치+취소+1회 되돌리기, 이동·2방향 회전·철거 완료. S3-03 후보 위치 강조와 S3-04 실제 전투 탐지 구역 표시 흡수. 단계/필수 행동 13개를 보존하고 ko/en/zh_CN 안내를 현재 배치에 연결했다. 빈 건설 구역을 자유 위치로 옮겨 설치하며 기존 시설 제한·비용·HP/강화/정원/효과는 유지한다.

최종 실제 GUI 마우스111/터치116, 이동한 첫날 대상→첫 방어 시작 3언어×2입력 PASS. StageOne41/S1Followup131/StageTwo1061/U5-A280/B3145/C997/D11613/E19400/F5480/Perf9, M0 200회105137/M1 481/M2 DAY1 14823·DAY12 27974 PASS. S1Followup 기존 엔진 진단7건은 별도 기록. 전체 회귀/전체 플레이/별도 검수 에이전트 NOT_REQUESTED.

단일 Godot·매 실행 전후0·60FPS·격리 APPDATA. 캡처 누적 **7/20**, `tmp/v130_m3/` 대표4장만 유지·초안3장 삭제 목록 기록. 기존 import1423/uid31/의회 스토리 제안 변경 보존·커밋 제외. **push/fetch/PR/태그/배포/이미지 생성/Sweep·갤러리0**. 로컬 main 부재; origin/main의 정책/CURRENT 대체 조회와 원격 main SHA 일치를 확인했으며 이 CURRENT는 지정 브랜치의 상태 기록이다.

다음: 헤드 검토·통합, 별도 의회 상층→1층 전환, M4~M6. 배치는 런타임 source만 유지하며 Continue/v6 이관·재시작 복원·편집 부지의 등급 확장 연결은 M6 범위다. 아래는 이전 작업의 역사 기록이다.

## 2026-10-15 V130 ? ?? M0?M2 ??

[V130 ????????? ?????? ?? ??](V130_MAP_M0_M2_2026-10-15.md). ??? ?? `600f936`?? `codex/v130-map-overhaul` ??. M0 ?2 ?? ??200/200?105137 checks, M1 1920/1280 ?485, M2 DAY1/DAY12 ?? ????? ?? ? ??10? **TARGETED_PASS**. ??? ?? SHA `4038067586916b7c4ad95f63b35500bbe136ed2f`; ?? ?? ??? ????. ??4??/??17?, Godot ??0. **push ??**.

??: M3 ?? ?? UI?????, ??? ?? ??? ??? ?? ? ?? ??, M4~M6. ?? ????? ?????? ?????? ?????? ?? ??0. ?? ?? Continue/?????? ?? ???. ?? main ??/?? ??? ???. ?? ?? ?? ??28??/3???? PASS. origin/main ?? ??? ?? ?? ?? ?? ??3??? ?? FAIL(??7?), ?? main PR ? ?? ??. ??? ?? ??? ?? ??.

## 2026-10-14 V1213 U5-F · 설정·기록 + S5-05 BGM 순환 완료

[상세 인계·테스트 표·대표5장·삭제14목록](V1213_U5F_SETTINGS_2026-10-14.md). `codex/v1213-fix-plan` / 시작 `437a83803790bd94cd707ccf465c9e49da1048de` → 구현·검증 **41bb5c5c03d45711483f53a9f81b1621c199d17b TARGETED_PASS**. 제품1.2.12 유지. 이후 인계/CURRENT만 영어 로컬 문서 커밋한다. 문서 포함 최종 SHA는 git log/대화에서 확인한다. **push 금지 유지**.

B 설정5분야·기존 왕좌 배경/반투명 카드/기존 그림, 연대기 접근성 편집 제거→같은 설정 바로가기. 일반 설정은 settings.cfg, 접근성은 기존 캠페인 프로필의 draft→적용/취소·실패 재시도·재실행/원래 메뉴 복귀. 타이틀은 저장된 v5 프로필의 접근성만 바꾸고 active_run/다른 프로필/기록은 보존한다. 저장 없는 첫 실행은 기존 캠페인 접근 조건을 유지하고 새 게임 후 조절 안내; 일반 설정은 바로 적용. 읽기 전용 엔딩/연대기 기록실·동료 기억/도감/선택 위치 복귀, 미해금 기록/엔딩 이름·본문·그림 비노출, 반복 로그/기록 읽기 이벤트 재실행0. 게임 메뉴는 기존 행동의 이름 있는 B 버튼이다.

S5-05: data/audio 후보 데이터 + 기존 장곡만 타이틀2/관리2/전투3/일반 결과2/최종 엔딩1곡, 5곡 대비 부족3/3/2/3/4. 같은 파일 연속 선택 방지·종료 전0.65초 크로스페이드·재구성/전투 갱신 유지·정지 복귀/종료 정리. 최종 단곡 native loop. 신규 음원/이미지 생성·상층 화면·게임 규칙·저장 스키마·버전 변경0.

지정 headless **10종 PASS**: StageOne41 / S1Followup131 / StageTwo1053 / U5-A280 / U5-B3115 / U5-C997 / U5-D11613 / U5-E19400 / PerfFreeze8 / 신규 U5-F5480. 기존 can_process 진단7건과 의도한 저장 실패 WARNING 구분. U5-A 종료 자원 오류는 오디오 정리·효과음 차단·짧은 종료 유예 후 일반 실행2회 오류0으로 해결했다. 기록실 복귀 컨텍스트의 마지막2줄 보정은 신규 U5-F/최종 GUI로 검증했다. 최종 GUI **5399 PASS**, ko/en/zh_CN ×1920/1280 변경 화면·본문/목록 tail·메뉴·첫 실행 안내 확인. 오디오는 headless 순서/전환 로그만, 실제 소리 측정 미실행.

단일 Godot·각 실행 전후0·max-fps60·격리 APPDATA. GUI 누적 **19/20장**, 대표 **5장 유지/14장 삭제**(`tmp/v1213_u5f/`). 로그/JSON/PNG 미추적. 기존 import1423/uid31 보존·커밋 제외. 로컬 main 부재; origin/main 정책·CURRENT 및 서버 main 일치를 읽기 확인했으며 지정 HEAD에서 작업. Sweep/갤러리/전체 플레이·추가 전체 회귀/Q·별도 검수 에이전트/export/Steam/푸시0. 읽기 전용 곡 조사 보조만 실행했다.

다음: 헤드가 구현16경로+인계2경로/대표5장/검증 SHA 검토·통합. push 금지 유지. S5-03/04·Q·상층 제거·음원 추가/출시는 별도 범위다. 아래 U5-E/D 등은 완료된 과거 기록이다.

## 2026-10-14 V1213 U5-E · 결과 화면 시안 대비 시각 보정 완료

[보정4항목·지정9종·대표4장·삭제8경로](V1213_U5E_RESULT_2026-10-14.md#u5e-polish). 사용자 지정 HEAD `e1d798ea148e1e95bdfa79aed14a84f12a98e204`(U5-E 구현33656cd/인계06f7b46 및 U5-D 보정 포함)에서 시작, `codex/v1213-fix-plan` / 제품1.2.12 유지. 최종 구현·검증 **81685384e820c9f5d696c5a99aed2a06f41cb847 TARGETED_PASS** (`Polish combat result visuals to match the approved mockup`). 이후에는 인계/CURRENT2파일만 영어 로컬 문서 커밋한다. 최종 문서 SHA는 git log/대화에서 확인한다.

기존 U5-D 왕좌 배경·반투명 패널/패배 어두운 톤, 중앙 큰 DAY/결과 제목·왕좌 피해/생존 한 줄, 기존 최대 해상도 입상3종·금화/마력/악명 아이콘 숫자 카드. 성과를 동료/피해/회복/보호/합동기/EXP/비고7열로 바꾸고 0은—·영구 EXP 전후/증가량·선택됨 칩/예약 DAY효과를 표시한다. 방어막/대신 받은 피해/시설/공유·활약 EXP/지원 숙련/Lv/돌파 구간은 툴팁·상세 기록에 보존한다. 하단은 같은 동료 훈련의 금화30/EXP+20/다음 DAY 실행 카드·성장 확인·큰 다음 DAY/엔딩 버튼, 최종/패배와 기록 없는 준비 성공의 안내를 유지한다. **보상·EXP·집중성장·훈련/저장·대화/날짜/엔딩/재도전 흐름·게임 수치·스토리·자산 바이트·이미지 생성 변경0**.

지정 headless9종 S1 **41** / S1Followup **131** / S2 **1041** / U5-A **280** / U5-B **3115** / U5-C **997** / U5-D **11613** / U5-E **19400** / PerfFreeze **8** 전부 PASS. S1Followup 기존 can_process 진단7건 구분. S1/S1Followup은 버튼 여백·빈 기록 안내 보정 전 결과 재사용, 그 뒤 S2/U5-E를 재검사했다. 최종 GUI **12891 PASS**, ko/en/zh_CN ×1920×1080·1280×720의 승리/선택/확인/패배/최종·상세/목록 끝 라벨 잘림·조작 요소 겹침·번역잔여0. 첫 영어 최종 제목 경계3건 및 S2 간체 상세 버튼 여백1건은 수정·재검사하고 실패 로그를 보존했다. 자연 전체 플레이·추가 전체 회귀·검수 에이전트/export/Steam은 미실행.

단일 Godot/각 실행 전후0·max-fps60·격리 APPDATA. `tmp/v1213_u5e_polish/` GUI 누적 **12/12장**, 대표 **4장만 유지 / 8장 삭제**. 한국어 확인 완료 대표1장은 마지막 상세 버튼8px 여백 보정 전이며 나머지3장은 최종 코드 캡처; 현재 코드의 여백/경계는 최종 GUI에서 모두 확인했다. 보상 고정 fixture와 캡처 시점 차이는 인계에 명시했다. 기존 캡처·import1423/uid31 보존·커밋 제외, 로그/JSON/PNG 추적0. 로컬 main 없음/원격 최신 권위 미확정 유지, 캐시 origin/main 문서를 읽고 지정 HEAD에서 진행. **push/원격 조회/fetch/PR/tag/새 이미지/Sweep·갤러리/배포0**.

다음: 헤드가 이번 보정5경로·검증 SHA·대표4장을 검토/통합. push 금지 유지. 다른 U5·기본형 새 승리 그림·출시는 별도 지시 범위다. 아래 U5-D 및 최초 U5-E 기록은 역사로 보존한다.

## 2026-10-14 V1213 U5-D · 시안 대비 시각 보정 완료

[보정5항목·지정9종·대표5장·삭제10경로](V1213_U5D_MONSTER_2026-10-14.md#u5d-polish). `codex/v1213-fix-plan` / 시작 HEAD06f7b46816e3c290609ea36e756d853e94b5ea12 → 최종 구현·검증 **7aecca00c3c2622d78c1dc88518e501c7ba08a14 TARGETED_PASS**. 영어 로컬 구현 커밋 뒤 인계/CURRENT2파일만 후속 영어 로컬 커밋한다. 제품1.2.12 유지. git log로 사용자0036 U5-E 구현33656cd/인계06f7b46 이후임을 확인했으며 결과 화면과 U5-E 파일은 보존했다.

기존 대화용 왕좌 배경·반투명 표면, 큰 현재형 초상/받침과 이름·역할·Lv·유대 블록, EXP 전후/능력치3행/금화·EXP·횟수 카드와 성장/준비효과 칩·불가 사유 부제의 큰 고정 훈련 버튼. 전직 후보별 미리보기와2열 충족/미충족 조건 칩·요구유대0 숨김·항상 보이는 확정 버튼, 스킬·합동기·기억·도감 카드/칩 문법을 보정했다. 기존 실행 콜백·게임 기능/수치/해금/저장·스토리/데이터/자산 픽셀·버전·이미지 생성 변경0. 축약 상세는 접근 가능한 툴팁으로 보존한다.

최종 headless9종 S1 **41** / S1Followup **131** / S2 **1041** / U5-A **280** / U5-B **3115** / U5-C **997** / U5-D **11613** / U5-E **11697** / PerfFreeze **8** 전부 PASS. S1Followup 기존 can_process 진단7건 구분. 실제 최종 GUI **7017 PASS**; ko/en/zh_CN ×1920×1080·1280×720 변경6화면의 라벨/고정 버튼/탭·본문/큰 초상 경계 및 기본 전직 조건 전체 표시·번역잔여/대체문자 문제0. 정상 장문/목록 스크롤은 구분. 자연 전체 플레이/추가 전체 회귀/검수 에이전트/실기 터치/장시간 성능/export/Steam 미요청·미실행.

단일 Godot/각 실행 전후0·max-fps60·격리 APPDATA. `tmp/v1213_u5d_polish/` GUI 누적 **15/16장**, 최종 대표 **5장만 유지 / 초안10장 삭제**; 재검사 캡처0. 기존 U5-D 캡처 및 `.import`1423·`.uid`31 보존·커밋 제외. 추가 초상 검사 대상 오류60건과 전직완료 fixture의 중복 안내에 따른 조건 공간9건은 수정·최종 재검증했으며 실패 이력을 인계/로컬 로그에 보존했다. 로컬 main 없음/원격 최신 권위 미확정, 현재 지정 HEAD에서 진행. **push/원격 조회/fetch/PR/tag/이미지 생성/Sweep·갤러리/배포0**.

다음: 헤드가 대표5장·관련7경로·검증 SHA를 검토/통합. U5-E 결과→같은 동료 훈련은 아래 기록대로 완료 상태이며 별도 지시 시 U5-7 설정·기록. 아래 U5-E 및 이전 U5-D 기록은 완료된 과거 작업으로 보존한다.

## 2026-10-14 V1213 U5-E · 결과 연결 화면 교체 완료

사용자 지정 `codex/v1213-fix-plan` 기준37a30ea에서 IA U5-6/D-U2-06/S5-01/02 완료. [상세 인계](V1213_U5E_RESULT_2026-10-14.md). 제품1.2.12/버전 태그 보존. 구현·검증 SHA `33656cd1c6f2aa350c9e9e2d8afdbe6305adc167` (영어 로컬 커밋); 이후 인계/CURRENT만 후속 커밋한다.

기존 승리/초상과 Style B 동료 성과·공격/회복/보호/방어막/대신 받은 피해/합동기·EXP 전후 바 → 집중성장+8 → 수동 성장 확인 → 기존 다음 DAY 대화·관리 → 같은 동료 훈련 탭1클릭 연결. 결과에서는 금화30/EXP+20·준비 DAY의 미리보기만 제공하고 실제 훈련은 원래 몬스터 관리 상태에서 실행한다. 새 계산·보상/EXP/비용/저장 구조/이미지 생성 변경0. 기본형 푸딩/곱/핀 승리 전용 variant 없음은 기존 초상으로 대체해 인계에 목록 기록. 최종전 집중성장/다음 DAY 훈련 약속 없음, 패배 재도전 경로 보존.

지정 headless9종 S1 41/S1후속131/S2 1041/U5-A280/U5-B3115/U5-C997/U5-D3740/Perf8/신규 U5-E11697 PASS. S1후속 기존 can_process 진단7건 구분. 최종 변경 GUI11656 PASS; ko/en/zh_CN ×1920/1280/2560 결과·선택/확인/상세/패배/최종 및 스크롤 아래 동료의 줄/글자·버튼·주요 패널 겹침·외국어 한글 잔여/깨짐0. 실제 날짜 대화와 엔딩·훈련30/+20/당일 횟수·준비 DAY 직접 확인. 자연 전체30일/전체 회귀/Q/검수 에이전트/export/Steam은 미요청·미실행.

모든 Godot 실행 단일1개/전후0·max-fps60·격리 APPDATA. GUI 총10/20장 후 `tmp/v1213_u5e/final/capture/` 대표4장만 유지, 앞선6장 삭제 목록은 인계 및 `tmp/v1213_u5e/deleted_capture_files.txt`. 관련7경로 영어 로컬 구현 커밋 후 문서2경로만 후속 커밋, **push 금지**. 기존 import1423/uid31 보존·커밋 제외. 로컬 main 없음; origin/main 정책/CURRENT를 읽고 `git ls-remote`로 서버 main=캐시0ac9fdc 확인, 요청 브랜치 서버 ref 없음. fetch/PR/태그/배포0. 이 CURRENT는 지정 브랜치의 상태 기록이다.

다음은 헤드 U5-E 대표4장/관련9경로 검토·통합, 별도 지시 시 IA U5-7 설정·기록. S5-03/04/05 및 Q는 별도 범위. 아래 U5-D 이후 기록은 과거 진행 기록으로 보존한다.

## 2026-10-14 V1213 U5-D · 몬스터·동료 Workspace 교체 완료

[구현·지정 검사·대표6장·삭제19개·그림 대체 목록](V1213_U5D_MONSTER_2026-10-14.md). 사용자 지정 `codex/v1213-fix-plan` 최신 시작 `8ec51b425c6a5b86dbe06ade6eac7a18dee95dba` → 구현/검증/체크리스트 **dde3506dbefc6e6e34e0fb5f0a56307ab011d32e TARGETED_PASS**, 제품1.2.12 유지. IA U5-5 및 S4-01~09: 좌측 고정 보유/도감 목록·우측 훈련/스킬/전직/합동기/기억5탭, 실제 EXP바/횟수/장 상한/최근 훈련 결과, 해금 전 기존 진화·합동기 데이터/현재 조건·승급 누적 총원과 다음 확대, 유료+20/무료 집중성장+8와 다음 DAY 준비 구분. 실제 유대 기억·회차 계승의 파일 저장/새 GameRoot 복원, 합동 기억 누적 조건→해금→편성 signal 및 계약 선택/취소/예비 전환을 검증했다. 미해금 다음 회차5종은 기존 초상의 실루엣·역할·조건만 노출하며 이름/서사/엔딩과 첫 회차 인원 증가0. 기존 비용·해금·저장 스키마·성장 함수/튜토리얼 계약 유지.

지정 headless8종: S1 41/S1후속131/S2 1039/U5-A280/U5-B3115/U5-C997/Perf8/U5-D 마우스3740·터치3488 PASS. S1후속의 기존 can_process 진단7건 구분. 실제 변경 GUI3659/3419, 영어1280 터치 도감3419 PASS; ko/en/zh_CN ×1920/1280/2560 줄/글자·버튼·부모 경계 및 목록/탭/본문 겹침0, 번역 잔여/깨진 문자0. 정상 스크롤의 부분 행 가림은 구분. 실제 PNG에서 발견한 영어 도감/목록 버튼/계약 카드 경계 초과와 EXP 툴팁/왕관 확장 설명 번역은 보정 후 재검증했다.

Godot 모든 실행 단일1개/전후0·60FPS 상한·격리 APPDATA. GUI25/30장 생성 후 tmp/v1213_u5d/ 대표PNG6장만 유지·19장 삭제 목록 기록. 소스/검증/체크리스트12경로 영어 로컬 커밋 후 인계/CURRENT2경로만 후속 커밋. **push 금지**, fetch/원격 조회/PR/태그/이미지 생성/Sweep·갤러리/전체 검수/전체 플레이/export/배포0. 기존 import1423·uid31 보존·커밋 제외, 로컬main 부재/원격 최신 권위 미확정 유지. 다음은 헤드의 U5-D 검토 및 별도 지시 시 IA U5-6 결과 연결이다. 아래는 과거 U5-C 등 기록이다.

## 2026-10-14 V1213 U5-C · 전투 HUD/관리 안내 시안 보정 완료

[보정6항목·기존 아이콘 대체·검증·대표6장·삭제11개](V1213_U5C_COMBAT_HUD_2026-10-14.md#u5c-polish). 사용자 지정 **3cc86a0426ac56667c4a27eb060917b4880ad106**에서 시작, 최종 구현·검증 도구 **4b4b49f3eb8769774cb918ef95b2c096fc1bebca TARGETED_PASS**, codex/v1213-fix-plan / 제품1.2.12 유지. 하단을 정책 칩2개+정사각형 즉시 행동 한 줄로 통합하고 CP비용·흐림/자물쇠, 기존 그림의 행동별 아이콘과 미장착 합동기 잠금을 표시했다. 상단 설정·메뉴/저장/기록3아이콘, 큰 초상/이름/HP바/고정 대표 스킬과 접힌 상세, 실제 전투를 어둡게 깐 반투명 Style B 컷신 띠/버튼을 보정했다. U5-B 일반 건설의 클릭·드롭 즉시 설치/되돌리기 동작은 기존대로이며 안내를 ko/en/zh_CN 즉시 설치 의미로 수정했다. 별도 시설 교체 확정 경로와 전투 중 저장 거절/마지막 체크포인트 계약은 보존한다. 게임 규칙·비용·명령 효과·AI·저장·새 이미지 변경0.

최종 headless S1 41/S1후속131/S2 1027/U5-A280/U5-B3115/U5-C 마우스997·터치1024/Perf8 PASS. S1후속의 기존 can_process 진단7건 구분. 실제 최종 GUI HUD936/963·관리172 PASS. 자동 줄 수 검사에서 놓친 CP라벨 누출을 직접 캡처로 발견하고 라벨 경계 검사·최소 높이 재배치·긴 문구 공간으로 해결했다. 새 GUI16/16장, tmp/v1213_u5c_polish/에 **정상 최신5장+기존 HEAD 비교본1장**만 보존; 삭제11경로 목록/실패 이력 기록. 비교본은 기존 PNG 복사이며 새 캡처가 아니다. 모든 실행 단일 Godot/전후0·60FPS 상한. 독립 깃발/달리는 인물/개별 기술·합동기 전용 아이콘은 없어 감시탑 깃발·속도 화살표·기존 계열 그림으로 대체했다.

관련 구현·도구11파일 영어 로컬 커밋, 이후 인계/CURRENT만 후속 로컬 커밋. push/원격 조회·fetch/PR/태그/이미지 생성/Sweep·갤러리/전체 검수·전체 플레이/장시간 측정/export/배포0. 기존 import1423·uid31·v20 자료/원래 tmp/v1213_u5c 캡처 보존, 로컬main 부재/원격 최신 권위 미확정 유지. 다음은 헤드의 시안·대표6장·아이콘 대체 검토/통합이며 다른 U5/배포는 별도 지시 범위다. 아래는 최초 U5-C 및 과거 기록이다.

## 2026-10-14 V1213 U5-C · 전투 HUD 실제 교체 완료

[구현·관련 검사·대표 6장·운영 제한](V1213_U5C_COMBAT_HUD_2026-10-14.md). 오케스트라 0031 / 사용자 지정 시작 **0213a5f3f8447a6dad883b9da102b2dfe7b650bd**, 최종 구현·검증 도구 **9a6019d899f11619cf04828dda9fe8a2a100864a TARGETED_PASS**, codex/v1213-fix-plan / 제품 1.2.12 유지. 0030은 U5-B 작업 번호이며 e758e76 구현·0213a5f 인계를 포함한 HEAD에서 시작했다. U5-B/U4 공통 부품으로 상단 HP/명령/마력/남은 적, 펼침형 성 전체·이 방 정책, 하단 명령/선택 스킬/심장·합동기, 우측 제한 높이 상세, 고정 정지·배속·층 버튼을 교체했다. 실제 HUD 입력 경계·다른 층 선택 정리·중복 메뉴 제거·튜토리얼 ID 연결, 로그 이전 정지 복원, 컷신 Canvas40과 HUD/지원 알림 숨김·피해 숫자 표시/풀 복귀를 검증했다. 기존 비용/대상/스킬 효과/자동 AI/밸런스/저장/자산 바이트 변경 없음.

지정 headless S1 41/S1후속131/S2 991/U5-A280/U5-B3115/Perf8, 신규 U5-C 마우스808·터치815 전부 PASS. S1후속 기존 can_process 진단7건 구분. 최종 GUI755+762 PASS, ko/en/zh_CN·1920/1280의 관련 표시·고정 조작 겹침0; 긴 내용/다수 행동은 정상 스크롤이다. 기본 마우스 HUD 차감 가시 면적80.3117%; 열린 상세·터치에서80%를 주장하지 않는다. GUI 누적15장/상한30, tmp/v1213_u5c/에 대표 PNG6장만 유지하고 초안9장 삭제 목록 보관. 단일 Godot·실행 전후 tasklist0·60FPS 상한, 실제 창 성능 측정0회. 초기 실패/발견·보정은 인계에 보존했다.

관련 구현10파일 영어 로컬 커밋, 이후 인계2파일만 변경한다. push/PR/태그/이미지 생성/전체 Sweep·갤러리/2560 GUI/전체 검수/전체 플레이/export/배포0. 기존 혼합 import1423·uid·v20 자료 보존, 로컬main 부재/원격 최신 권위 미확정 유지. 다음은 헤드의 U5-C 검토·통합이며 새 구현은 별도 지시 시 IA U5-5로 이어간다. 아래는 U5-B 및 과거 제품 기록이다.

## 2026-10-14 V1213 U5-B · 지도·건설 상세 시각 보정 완료

[보정 원인·변경 파일·최종 검사·대표 4장](V1213_U5B_MANAGEMENT_2026-10-14.md#11-시안-대비-지도건설-상세-보정--2026-10-14). 사용자 지정 기준 b9a29872c73e68f9313e2afa213a0c098b8b4512, 최종 게임·검증 도구 **e758e7674cd7276ea03380c831cb1d9baddef696 TARGETED_PASS**, codex/v1213-fix-plan / 제품1.2.12 유지. 관리 동굴 배경의 월드 좌표 고정 사각형을 전체 viewport 표시로 보정하고 지도 카메라와 분리했다. 기본 지도 전체 렌더 범위는1690.038×874로 확대·중앙 맞춤, 기본 가시 면적85.6462%(HUD 가림 합집합 차감), 기본 방 바닥/HUD와 선택 상세/HUD 겹침0. 건설 카드 선택 상세에 기존 시설 그림·실제 이름/비용·효과 한 줄·배치 현재/최대·즉시 설치 안내를 ko/en/zh_CN로 표시하며 기존 경로/경고·유효 대상 강조·고스트 유지. 건설 도구를 열 때 좌측 공간을 예약해 대상 그림이 팝업 밖에 보이게 했다.

지정 headless S1 41/S1후속131/S2 977/U5-A280/U5-B3115/Perf8 전부 PASS. S1후속 기존 can_process7건은 구분; 초기 팝업 입력 차단·튜토리얼 카메라 재맞춤 회귀와 일시적 테스트 입력 실패 기록을 보존하고 최종 재검증했다. GUI360 PASS, 캡처4+4=누적8장(상한12), tmp/v1213_u5b_polish/에 최종 대표PNG4장만 유지·초안 삭제 목록 기록. 단일 Godot/매 실행 전후0개·60FPS 상한 준수. 게임 규칙·비용·밸런스·저장·스토리·이미지 생성·Sweep·갤러리·export·전체 검수·push0. 다음은 헤드의 보정·대표4장 검토/통합; U5-4 전투 HUD나 배포는 이번 범위 밖이다. 기존 혼합 import/uid/v20 자료 보존, 로컬main 부재/원격 최신 권위 미확정 유지. 이 SHA 뒤에는 인계 문서2파일만 변경한다. 아래는 최초 U5-B 및 이전 제품 기록이다.

## 2026-10-14 V1213 U5-B · 관리·출진 Workspace 교체 완료

[완료 조건·파일·표적 검사·가시 면적·남은 차이](V1213_U5B_MANAGEMENT_2026-10-14.md). 사용자 지정 codex/v1213-fix-plan / 기준2fb7f8c, 최종 게임·검증 도구 SHA **c0200cfe37b60f0c65bd3c1d53caa8c9473183d1 TARGETED_PASS**. 제품1.2.12 유지. 실제 기본 Workspace를 Style B 자원 바·5항목 독·접이식 작업/상세로 교체했다. 비용/효과/실제 경로/고유 시설 이전 영향을 먼저 표시하고 위치 클릭/드롭/Enter는 기존 확정 함수로1회 설치한다. 기존 정원·비용·경로·되돌리기·고정/DAY1 제한 유지. 자동 침입 예고 통합, 전체 예고 읽기 진입 보존, 출진3초 지도 위 띠/취소/입력 잠금, ESC 취소/초점 복원과 튜토리얼 ID 유지.

S1 41/S1후속131/S2 977/U5-A280/Perf8/U5-B2289 PASS. S1후속의 기존 can_process7건은 구분했다. 기본 지도 가시 면적 **85.6462%**(실제 HUD/버튼 가림 합집합 차감); 카드/상세 펼침은75.73/66.66% 등 별도 기록이다. ko/en/zh_CN ×1920·1280 관련 표시 검사, 관리 GUI 누적30장/대표PNG6장만 유지. 영어 상세 폭·경로 글자 보정 및 긴 내용 스크롤 구분. tmp/v1213_u5b/에 증거를 두며 전체Sweep·갤러리·2560GUI·장시간 측정·전체회귀·새이미지·export·push0. 최초 콘솔 런처 동반 프로세스 발견 후 본체 직접 실행으로 변경했고 이후 단일 엔진/전후0개 확인.

다음은 헤드의 U5-B 검토·통합과 IA U5-4 전투 HUD다. 이번에는 로컬 커밋만 한다. 이전 UI 계약의 V122ManagementInteractionTest는 향후 별도 전체 회귀 통합에서 갱신해야 한다. 로컬main 없음/원격 최신 권위 미확정·기존 혼합 import/uid와 v20 미추적 자료 보존. 아래의 이전 제품/성능 기록을 현재 U5-B 결과로 덮어 해석하지 않는다.

## 2026-10-14 긴급 P1 성능 조사 · 보호 수정 / 환경 판정 분리

[전후 수치·1초 기록·표적 검사·남은 제약](V1213_PERF_FREEZE_2026-10-14.md). `codex/v1213-perf`, base/HEAD `a21556c1155a6bceec084c1796ea33bdd58db89b`, 제품1.2.12 유지, 새 커밋·push·원래 작업본 수정0. VSync해제 무제한4200FPS/GPU86%를 측정하고 기본120/비활성30FPS 상한 및 동일 tutorial 재사용을40줄로 수정. 동등Vulkan/--disable-vsync/--max-fps60에서 관리60·전투약59.6FPS 유지, 고정 HUD 생성 호출당 비용92.9% 감소·반복label fitting0. S1 41/S1FU131/S2 907/신규8 PASS, desktop29/49·touch29/50 Sweep 및 표시스캔0지적. Native120→30→120 exit0/잔류0. 이후 Vulkan/VSync1FPS는 수정 전 및 최소엔진에도 재현돼 기본VSync 최종 정상판정과 원사용자 PC멈춤 유일원인 확정은 **PARTIAL**. 초기 수집기 종료 race와 최종 재검증은 보고서에 구분. 다른 writer의 GUI/headless는 종료하지 않고 시작 거부/대기, 최종GUI동시1개. 헤드는 정상디스플레이/VSync 재확인 뒤 patch 통합 및 제품SHA 바인딩. 로컬main 없음/원격최신권위미확정 유지. 아래 기존 인계 보존.
## 2026-10-14 V1213 U5-A · 타이틀·대화 완료

[완료·검증·제한 인계](V1213_U5A_TITLE_DIALOGUE_2026-10-14.md). `codex/v1213-fix-plan`, 미검증 WIP `cd9cd8f` 위에서 구현 `3cf3b2b`·검증 `58124ebce2cc5afdc203bfe4c0e2817b67e748aa` TARGETED_PASS. 제품1.2.12/브랜치 유지. 중앙 메뉴 폭520·글자36·큰 아이콘, 우하단 지구본+즉시 저장 언어 묶음, 작은 업데이트 내역/흐린 버전. 대화3계통은 본문40(하한32)/화자28(하한26)·큰 좌우 그림·자리 유지·청자0.5·가슴 높이 바티·도구 라벨/자동 강조/미독 자물쇠·반투명 띠/중앙·모서리 보석으로 마감했다. 버튼 스크립트의 실행 시점 로드와 안전한 지연 초점으로 종료 자원 진단/제거된 버튼의 초점 오류도 수정했다.

U5-A281/S1 41/S1후속131/S2 919/키트75 PASS, 후속의 기존 can_process7건은 구분. 3해상도×3언어45캡처 및 데스크톱/터치29화면씩49+50캡처 표시 스캐너 오류0. 새 게임→DAY1 관리 실제8클릭, 전체 첫DAY/30일 클릭 목표 달성으로 확대하지 않는다. 비교 `tmp/v1213_u5a/compare_title.png`, `compare_dialogue.png`; 가로1280 이하 JPG12장만 확인했고 큰 PNG를 직접 열지 않았다. [별도 입상 미보유29개와 기존 초상 대체](../design/v1213_uiux/U5A_PORTRAIT_FALLBACKS.md). 바티8종 실제 알파 확인·구 런타임 참조0. Godot 전부 종료, project.godot/.import 변경0, 기존 미추적v20_map_builder 보존. 전체 캠페인·전체 회귀·export·배포·push 없음.

다음은 헤드의 U5-A 통합 및 IA 순서의 U5 관리 화면이다. 개별 신규 입상/엔딩 배경은 후속 자산 범위이며 이번 종료 조건이 아니다. 로컬 main 참조는 없지만 origin/main `0ac9fdc7`과 원격 main 일치는 확인했다. 이 브랜치 기록을 공개 제품의 main CURRENT로 간주하지 않는다. 아래는 이전 시점 기록을 보존한다.

최종 기준 SHA는 `3aa052d5b83e5d7fe8f0f588c0f6240871b3e3aa`다. 검증 도구/게임의 마지막 변경은 위 `58124eb`이며, 뒤에는 저장소 정책 검사를 위한 기존 시안 문서4개/CURRENT 끝 빈 줄7개, 출처5문서의 버전/경로 형식과 원본4개의 바이트 동일 보존 사본을 정리했다. 런타임 기능/그림/도구는 그대로다. 이후에는 docs/handoff/ 문서만 변경한다.

`ValidateRepositoryPolicy.ps1 -BaseRef origin/main -HeadRef codex/v1213-fix-plan`도 PASS(601파일·108커밋, e86c71b 기준). 검사 뒤에는 이 통과 결과를 docs/handoff/에만 추가 기록했다.

## 2026-10-14 V1213 U4 fidelity · 시안 B 크기·표면·실제 아이콘 보정

[측정·보정·검증 SHA·잔여 차이](V1213_U4_FIDELITY_2026-10-14.md), [새 토큰표·사용법](../design/v1213_uiux/U4_UI_KIT.md). 사용자 지정 `codex/v1213-fix-plan`, 기준42b5b77/제품1.2.12 유지. 구현 **`e02bc45004635562c4db900d67c211cd21e9550f` TARGETED_PASS**. 기존51b54be의 작은 크기/임시SVG/평면 표면과4페이지 축소 비교를 대체한다. 네 시안1920 측정 원장, 버튼70·탭78·독96·본문26·아이콘56/타일84·HP/EXP24px, 저비용 단일 패스 세로 보라 그라데이션/glow/이중선/상단 하이라이트·선택 다이아/모달 보석. 실제 GPT32종64/128 PNG64개636452bytes 매핑·SOURCE Runtime64경로·임시SVG5개 제거. 기존 화면 UIStandard의 원래 치수/atlas·게임/저장/UIFont는 보존했다.

실제1920×1080 한 화면 kit/관리strip/상태 렌더와 전체3840×1080 좌우 비교, 두 차례 이상 직접 보정. **38치수/최대오차6.38%·75부품 계약 실패0**, S1 41/S1후속131/S2 907·Sweep29화면×2 49/50캡처 스캐너0. 엔진FPS60, 짧은120프레임 elapsed 계산약61.02(경계 오차 포함); 장치전체GPU32표본0~22%/중앙13%, 전용 Godot 사용률 아님. 근거 **`tmp/v1213_u4/fidelity/compare_kit.png`**, **`compare_management_strip.png`** 및 같은 폴더 로그/JSON. 빈 툴팁 경고1회·S1후속 기존진단7회는 구분했다. 전체회귀/전체플레이/export/개인세이브/push0. 초기 GPU표본은 성능 작업자의 실행과 겹쳐 제외하고, 이후 단일 GUI 시작 차단/대기로 최종 검증했다. 이 작업본의 Godot 종료; 다른 성능 worktree/프로세스 보존.

남는 시각 차이는 배경·마스코트·타이틀 아트·미세 문양/폰트 외곽선·시설 그림·아이콘 형태/배색·HP 빨간 미충족 구간이며 인계/키트 문서에 명시했다. 기하/기능 통과를 픽셀 동일성으로 해석하지 않는다. 다음은 헤드의 잔여 장식/기호 범위 결정과 **U5 실제 화면 연결**, 별도 성능 수정 독립 통합이다. 기존 미추적v20_map_builder 보존. 로컬main 부재/원격 최신성 미확정 유지. 아래는 이전 시점 기록이다.

## 2026-10-14 V1213 U4 공통 UI 부품 · 스타일 B

[U4 구현·검증·제한](V1213_U4_UI_KIT_2026-10-14.md), [부품 API·토큰표](../design/v1213_uiux/U4_UI_KIT.md). `codex/v1213-fix-plan`/제품1.2.12 유지, 구현 `51b54beaa77d661cd47a1cbf3f7897e7db387de0` TARGETED_PASS. 단일 토큰/아이콘 매핑·실제 StyleB Theme·13개 Container 기반 부품·레이어/컷신 HUD 복구 함수 완료. 기존 UIStandard/UIUXTheme 호출·UIFont·HUD 생성기·화면·게임 로직 보존. 격리1920×1080/1280×720 × 기본/터치1.35 × ko/en/zh_CN의12조합,102캡처/1284내용 요소 전체 표시·0줄/겹침0. 실제 입력·높이·폰트·모달 초점·툴팁·HUD 복구·토스트72검사 PASS, 기존 S1 41/S1 후속131/S2 907 및 데스크톱/터치Sweep29화면49+50캡처 스캐너0. 비교 `tmp/v1213_u4/final/kit_B_comparison.png`; 실행 도구 tools/ui_kit/. 빈 아이콘 툴팁 경고1회는 의도한 검사, S1 후속 headless 기존 로그7회는 동일. 다음은 U3/최종 자산 승인 결과를 받아 IA §8 순서의 **U5 실제 화면 교체**이며 이번 U4를 화면 개편 완료로 해석하지 않는다. 다른 작업자의 u3/·imagegen/v1213_*와 기존 미추적 보존, 개인 세이브·전체 회귀·검수 에이전트·export·push0. 로컬main 부재/원격 최신성 미확정 유지. 아래는 이전 기록이다.

## 2026-10-14 V1213 병합 확인 · D01~D09 표시 수정

[재측정·수정·검증·제한](V1213_UIUX_DISPLAY_FIX_2026-10-14.md). `codex/v1213-fix-plan`/제품1.2.12 유지, 구현 `dcd5743efb1d25a25b5f7ce2bc02bd97996affef` TARGETED_PASS. c57400c 병합 검사 및 변경 뒤 S1 41/S1 후속131/S2 907 PASS. D01·D02는 S2 포함 상태에서 미재현; 남은 Container 제목/행 충돌은 공통 최소 높이·18px 하한·행 공간으로 해결. 터치 도크/팔레트·상세 스크롤 공간, 컷신 배속/첫 보호 알림 숨김·복구, 무테 마스크와 지역 카드 경계 보완. 격리1920×1080 데스크톱/터치29화면+변형99캡처의 0줄/의도치 않은 겹침/지역 넘침/마스크 테두리 모두0. 근거 `tmp/v1213_uiux_fix/verified_desktop_final/`, `verified_touch/`; 스캐너와 재실행 절차는 tools/ux_audit/. S1 후속 headless 터치의 기존 can_process 로그7회는 baseline과 동일하며 인계에 구분. 기존 미추적3폴더와 외부 문서 전용 f258253 보존, 개인 세이브·전체 회귀·push·배포0. 다음은 별도 승인된 UI/UX 개편이며 이번 표시 수정과 혼동하지 않는다. 로컬main 부재/원격 최신성 미확정 유지. 아래는 이전 기록이다.

## 2026-10-14 1.2.12 수정판 · S2 공통 UI 표적 결과

[S2 결과·33개 변경 경로·검사·캡처 제한](V1213_S2_FIX_RESULTS_2026-10-14.md), [체크리스트](../plans/V1213_FIX_CHECKLIST_2026-10-14.md), [공통 UI 기준](../design/V1213_UI_STANDARD.md). `codex/v1213-fix-plan`/제품1.2.12 유지, 최종 구현 `08a6cd46e921053f09053be69af7bfed7bdb5e88`(공통 기반 `a738101`, 타이틀/대화 `c02a712`) TARGETED_PASS. 지정8개 S2와 S1 추가 완료: 글자/버튼/아이콘/툴팁 기준·세 언어 설명, 자국어 언어 목록, 타이틀 선표시, 번호 제거, 비율 유지21:9, 건설 문구 영역 공유·활성 강화 설명. 마지막 픽셀 확인의 영어 Location/값 겹침도 보완했고 버튼/선택기/슬라이더 툴팁 폭560px 공유. 격리 최종 headless907/1920 GUI1090/2560 GUI1108 PASS, 화면 관찰237/컨트롤2989에서 빈·18px 미만·자동 잘림0. 대표PNG252장 `tmp/v1213_s2/`; 2560은 실제 창의1920 콘텐츠 원본+좌우320px 여백 재구성을 구분, OS/실제21:9 하드웨어 캡처 아님. 개인 세이브·전체 회귀·전체 플레이·export·push·배포0. 다음은 헤드의 S2-06 시안 확인/별도 그림·대화 개편 배정 및 필요 시 S1-04 원 조작 특정. 새 그림·대화창 개편·3단계·맵 구조·네이티브21:9 전체폭 미진행. 미추적 디자인3폴더 보존, 로컬main 없음/원격 최신성 미확정 유지. 중간 c02a712 문서 판정은 이번 최종 SHA로 대체하며 아래는 이전 기록이다.
## 2026-10-14 UI/UX 감사 완료 · 감사 worktree 전용

[전수 화면 진단·측정·동선·교체 단위](../design/v1213_uiux/UX_AUDIT_2026-10-14.md), [감사 인계](V1213_UIUX_AUDIT_2026-10-14.md). `codex/v1213-uiux-audit`, 제품 기준 `45eb92541edb4e8bf7bb840a0fb13e1e1296a741`, 감사 artifact `6669a576b518c8dffebca0d9f82cc0cf21d07892`. 제품코드/데이터/씬/런타임자산 수정0, 제품1.2.12 유지. 격리 APPDATA 실제 GUI 화면29/29종, 원본 PNG147장·102상태 측정·대표960px JPG12장, 첫 방어 승리→집중성장→DAY2·감사 저장/별도 Continue 확인. 핵심 첫날 관찰경로51클릭·대화36회; 실제 훈련 직후 다른 동료 선택은143/144로 재확인. 우선 문제: 데스크톱 건설 이름5개/성장 이름·제목4개/터치 성장18개 라벨 소실, 터치 탭·Inspector·배속 및 컷신 알림 중첩. 수정하지 않았으며 다음은 헤드의 소실 선행 수정과 관리/성장/결과 정보구조·타이틀/대화 시안 결정. 직접 draw 글자는 Control 통계와 분리, 후기/확장/엔딩은 합성 진입, 전체30일·회귀·음악·21:9·실제기기 NOT_RUN. 원래 mawangseong-action은 지정 자료만 읽고 변경/실행0. 영어 로컬 커밋만, push/배포0, 감사 산출물 TARGETED_PASS이며 게임 품질 PASS 아님. 로컬main 없음; origin/main 캐시와 원격조회SHA 일치 확인, main 권위는 미확정. 아래 기존 제품/S1 기록을 보존한다.

## 2026-10-14 1.2.12 수정판 · S1-02~S1-07 표적 결과

[항목별 원인·검사·커밋·제한](V1213_S1_FIX_RESULTS_2026-10-14.md), [단일 체크리스트](../plans/V1213_FIX_CHECKLIST_2026-10-14.md). `codex/v1213-fix-plan` 유지, 구현 SHA `60629a0ea067120b6ec70e0dc1ad92d6bab527bd`/저장 수정 `be98a27`. 기존 저장 읽기 실패의 오류·종료 재시도 누락, 실제 구역 배치 인원 표시, 바닥 밖 건설 문구 클릭, 강화 재료 부족 활성/사유 없음 수정. 격리 APPDATA 저장 잠금 headless9/GUI11, 첫 승리 fresh14→별도 Continue6, S1 표적 headless41/GUI56 PASS. 1920×1080 PNG17장 `tmp/v1213_s1/`, 개인 세이브 변경0. S1-03 최근 DAY2 점유 목표는 기수정 확인; S1-04 훈련·승급 뒤 동료 선택 재현 불가로 미완료 사유 유지·추측 변경 없음. 다음은 헤드의 S1-04 원 화면/조작 특정. 제품버전1.2.12 유지, S2 이후·전체 회귀·전체 플레이·별도 검수·push·배포0, TARGETED_PASS. 기존 미추적 디자인 폴더2개 보존. 로컬main 없음/원격권위 최신성 미확정 유지. 아래는 이전 기록이다.

## 2026-10-13 HTTP 업로드 성공·향후 AI 배포 목표

[HTTP 성공과 AI업데이트 절차](STEAM_HTTP_AI_WORKFLOW_2026-10-13.md). 부모실제픽셀 확인 전달: 새DK웹업로드탭에서1.2.12 ZIP7파일 실제전송/Commit 성공, Build25899210/Manifest7910548240097529409/branchNone. 옛완료화면은파일명만바뀌고옛ID/Commit없음; 완료빌드먼저확인→새탭전송을스킬에반영. Builds는옛default25870353, ChangePreview는25870353→25899210/4.3MB; 실제default완료/모바일완료/7파일서버대조/공지미확인. 향후사용자업데이트요청시AI가업로드·Commit·공개적용·재조회진행하고필수휴대폰승인만사용자에게모으는목표,상시새출시권한아님. 현재자동브라우저준비완료미확인;복구담당01a13395별도. 기록담당은스킬/인계만수정,제품·브라우저·새배포·로그인0/기존검사반복0. 갱신목록에스킬표시·skills.read성공관찰,AGENTS직접링크유지. 아래는이전시점기록이다.

## 2026-10-13 Steam 성공 경로·재사용 스킬 기록

[성공 기록과 설치 검증](STEAM_SUCCESS_SKILL_2026-10-13.md). 개인 스킬 $mawangseong-steam-release 설치·AGENTS 진입점 연결.1.2.11은 사용자 DK Chrome ZIP 업로드/Commit→부모 서버대조·공개절차→사용자 모바일승인→default25870353 재확인 성공이며 SteamCMD 설치보다 앞섬. 기존공식SteamCMD 중첩경로/Valve서명/동일해시/+quit exit0 확인.1.2.7/1.2.9 브라우저 성공·1.2.10 업로드 증거와 공개 공지 API 근거도 기록. 오늘1.2.12 AUTH_BLOCKED와 성공 경로를 구분; 후보9f0/기존공개1.2.11 상태는 아래 인계 유지. 이번조사 Steam업로드/default/로그인/공지게시0·제품/세이브변경0. 실제사용자 원격작업과 중복배포금지. 문서3개만 로컬커밋으로 보존하며 제품원격push0; 비공개허브0a75b41c의 Work ledger checks/ deterministic-checks SUCCESS 확인. 다음세션 자동스킬목록 반영 미확인이지만 AGENTS 직접링크 접근 검증. 아래는 기존 인계를 그대로 보존한다.

## 2026-10-13 최종Steam1.2.12 · 업로드인증차단/원격인계완료

[최종파일·검증·업로드1회·재개](STEAM_V1212_UPLOAD_HANDOFF_2026-10-13.md). 최종제품소스9f0be3be3642eaa18a45bfca2679e187e2077d7a, 버전1.2.12. 공식anonymousSteamCMD fresh조회로현재공개Build25870353/Depot5267751 Manifest5824439082666467035=기존1.2.11확인. 이전‘SDK없음/공개버전미확정’기록을대체: 기존SteamPipe runtime설치찾음/Valve서명확인/새설치0. 새product는2df검증본에서version·KOENZH공지뿐; 새fullPCK3421중project.binary/PlayerContinuityUI.gdc만차이2, 나머지동일. WindowsSteam export0/PE1.2.12.0/최종EXE세언어1920×1080공지읽기·잘림없음·ERROR0/depotSETUP_PASS, 기존8스킬·성장·저장통과검사재실행0. 최종판정TARGETED_PASS이며전체campaign/재미·Steam설치/2PCCloud/사용자DAY30 NOT_RUN.

기존UploadSteamBuild.ps1 실제업로드한번은Cached credentials not found/password요구에서차단; 자격증명입력0/SteamCMDexit5/uploaderexit1/contentbuild시작0/새BuildID없음/프로세스종료. 잘못된사용자password라고단정하지않음. 현재공개1.2.11유지, default/패치노트게시0. C:/Users/blueh/Documents/Codex/2026-10-13/task/Steam-1.2.12-Ready 폴더에최종Content7파일·Upload.cmd·VDF·무결성검사·KOENZHpatchnotes·START_HERE_KO.md·안전증거준비. 사용자가기존Google원격으로DK→Upload.cmd직접인증→새BuildID/default확인→세언어공지게시; 부모와중복공개하지않고불확실업로드는먼저조회. 비밀번호/토큰파일0/개인세이브동봉0/Google원격·Cloud설정변경0/Library호출0/pushmerge태그0. 마지막개인698보존근거재사용, 새boots격리APPDATA. 현재main부재/원격권위최신성미확정. 다음턴은사용자지시에따라gpt-6.1-sol/high/일반속도로부모가생성하며현재turn설정변경주장없음. 아래는시점별역사기록이다.

## 2026-10-13 요구사항 판정 완료 · Steam 공개출시 승인/환경차단

최신 사용자02:17UTC 원문은필수검수뒤Steamapp5267750 업데이트/default공개/패치노트게시를명시승인했다. Library첨부중단, 이전‘Steam공개금지’범위는역사기록으로대체되며동일승인재요청0. [요구사항별SHA·검사·영향·출시gate](FINAL_PATCH_REQUIREMENT_MATRIX_2026-10-13.md). 제품 `2dfbaeea2e28b4d8d04631689eee24c9ef7b0800` 그대로,8스킬효과/공통모드/왕관·성장/배치/저장·Continue·정상및실패Quit은기존표적증거재사용. 빠진오류해결후Retry성공경계만추가: 실제같은Retrycallback→gold1475→1492·roster동일·정상Quitexit0; 후처리inspect인자오류INVALID보존, 성공Save/Quit반복0; 이미쓴5checkpointvalid+별도Continue자원/KokoEXP13bond44 보존 PASS. 개인698hash변경0, source/data/assets변경0.

현재공개default BuildID/version 직접확인은CUA초기화 `MXC launcher: cannot locate required Windows platform directory: HRESULT 0x80070003`로차단. 기존SDK/SteamCMD/설치appmanifest없음, 재사용browserdebugport없음. 공식공개News APIHTTP200은1.2.10기사1개만확인한것으로default증명아님. 높은새patchSemVer/releaseSHA 미확정, upload/default/패치노트게시 NOT_RUN/BLOCKED, 새BuildID/공개URL없음. 검증runtime는올바른depotroot로workspace스테이징하고KO/EN/ZH미게시초안준비; 현재public확인전업로드금지. 기존사용자승인은유효하고필요한것은포털제어가능한인증환경이다. 신규login/OTP/계정비밀/Cloud설정변경0. 실제사용자DAY30/전체campaign/자연두번째전투/사람재미/Steam설치/2PCCloud/downgrade실행은미검증. 새EXE부팅을wholeQA로승격0. Library실패action `mcp__codex_apps__library_prepare_uploads` / helper `prepare_uploads`, 오류 `Library prepare_uploads is not available`, tools/list발견단계/쓰기전실패로전송finalize0; 최신지시뒤호출0/우회0. 다음은제어가능한기존Steamworks환경에서현재default직접조회→높은version→그metadata영향만검수→공식upload/서버대조/설치관련경계/default재조회/패치노트URL확인이다. 원격pushmerge태그Release0, main권위최신성미확정유지.

## 2026-10-13 독립 Windows 검토 완성본

제품 `2dfbaeea2e28b4d8d04631689eee24c9ef7b0800` 그대로, 구현/데이터/자산/저장경로 추가변경0. [최종 인계 section12](FINAL_PATCH_SAVE_QUIT_2026-10-13.md#12-독립-windows-검토-빌드-추가--2026-10-13). 새WindowsSteam releaseEXE+전체PCK+Play.cmd+고지/공식GodotCOPYRIGHT를30entry ZIP에 동봉, 설치Godot/옛base/patch필요0. 새exportPCK는 검토fullPCK와 byte-identical/3421resource차이0. 수정없는Main1920×1080 타이틀/첫실행안내·정상quit-after exit0/resource-scriptERROR0. 초기 미지원외부script INVALID 보존, 기존통과save/gameplay 반복0. 개인698hash mismatch0. 로컬 `standalone-review/Mawang-Standalone-Windows-Review-2dfbaee.zip`,615708233B/hash952bc549f44dc68797c2623eb7abe94241f08f0395e03166887cb5181a4df0b8. Library 공식helper는 prepared action 미노출로 준비 전 실패해 **새Library 저장 미완료**; 옛델타Library와 구분. 실제사용자DAY30미수신·사람재미/전체캠페인/자연두번째전투/Steam2PCCloud NOT_RUN. 공개/원격변경0. 다음은 로컬독립완성본 사람검토·정상helper호스트 전달/실제DAY30복사본 좁은검증. 아래base+patch 안내는 이전전달의 역사기록이다.

## 2026-10-13 최종 검토 후보 · DAY30 코코 변환/안전 종료

제품 `2dfbaeea2e28b4d8d04631689eee24c9ef7b0800`, branch `codex/fresh-v5-result-save-fix`. [최종 범위·실패 보존·정확한 패키지](FINAL_PATCH_SAVE_QUIT_2026-10-13.md). DAY30 graveyard_hound 오류는 이전 Council P1과 별도이며 v1→v2 정상5종 매핑 누락을 보완했다. 정상14종 v1~v5/Continue와 모든 입력필드 의미비교 불일치0, unknown 거부/5primarybytes 보존, 명시 실패Quit PASS13/0·exit0. 오류/손실/취소/재저장/저장없이종료 유지, 자동 데이터 폐기0. DAY1 전열푸딩/후열핀 표식·카드·완료 문구와 기존 시설 측정3행/알림 동시 표시, KOENZH 보완. 최종 notice4 PASS. 최초 종합 하네스 실패와 경계 보정은 전부 기록했으며 literal one-process PASS/전체 QA를 주장하지 않는다. 기존 firstsave15/7/12+부모CUA·곱24·성장/스킬 통과검사 재실행0. 최종803base+통합16리소스는 full3421과 모두 일치; Library `libfile_0d8ab26307308191ba8917bc99b797b9` 검토ZIP 저장 succeeded. 개인698→698 mismatch0. 실제 local5save는 DAY2이며 사용자 첨부DAY30 live save/실행SHA 미수신; 첨부OCR는 일치하나 공식 수신Windowsxattr 실패로 원본픽셀 미확인. 새 사람재미/자연2번째전투/Steam실설치/2PCCloud NOT_RUN. 공개Steam/Cloud설정/원격pushmerge0, 로컬main부재/원격최신성미확정. 다음은 부모의 새 통합patch 검토 및 실제DAY30 복사본의 좁은 Save/Quit 경계다.

## 2026-10-13 첫 정상 승리 v5 저장 P1 최소 수정

제품 `b1a9e502cafc8a18d6161c4757fec9bdc1ebf96f`, branch `codex/fresh-v5-result-save-fix`. [원인·diff·경계·Library 패키지](FIRST_VICTORY_SAVE_P1_2026-10-13.md). NativeObjectiveRuntime이 모든 결산에 의회전용 native_1f_objectives를 넣어 LEGACY호환 첫회차의 v5 validator가 올바르게 거부했던 로컬 저장 P1. Council metric은 Council에서만 직렬화하고 New Game의 Update4 context/v5 cache 정리; next-cycle earned profile 보존. 생산7줄 삽입, validator/회차분류/세이브경로/Cloud 설정 변경0. 정확한803base+최종compiled4resource overlay에서 정상첫승리저장15/별도실행로드7/관련레거시12 PASS, Bootstrap90frames exit0. 다른 whole skill tests 재실행0, 개인698+백업 mismatch0. 약2.1MB 최소후속패키지 개인Library libfile_76ff7a9ba2d88191a1bd63db120e2e89 저장성공. Cloud진단ZIP 공식수신은Windowsxattr에서최종설치실패(우회/재시도/원본변경0). 실제실패stack과소스호출순서에 SteamAPI/Cloud 의존없음; 무시할 Cloud통신문제아님. 부모 Linux Cloud native CUA에서 새격리 천둥남작/곱전열 정상DAY1승리→자동RESULT저장→마지막자동저장 정상Quit→별도프로세스 Continue→메뉴Save PASS. 전후monsters/game_state/result/checkpoint/screen 동일, gold1443mana300 EXP22/20/19 bond6/5/3 보존·보상중복0·기존실패프로필보존. DK 새검사0/제품코드추가변경0. 부모DAY2/성장표시 약7분검토 결과대기; 자연재미/전체QA/실제SteamCloud2PC·공개배포 NOT_RUN. Steam공개/원격작업0, 로컬main부재/원격최신성미검증 유지.

## 2026-10-13 지원 툴팁·곱 자동 경계와 Library 초반 검토 패키지

제품 `80335024f813bf0b5052251714185d000fa76932`, branch `codex/skill-tooltip-auto-boundary`. [핸드오프](SKILL_TOOLTIP_AUTO_BOUNDARY_2026-10-13.md). night_relay/royal_emergency_plating 툴팁을 실제 승인된1F 범위로 ko/en/zh 동기화. 실제 곱 수동/자동 한 경계 PASS24/0(툴팁6 포함), 새PCK 문구6·private/native0·실제OpenGL main180frames 확인. 다른7스킬 전체 검사 재실행0. 개인698+백업 mismatch0. 최신PCK와 실행/조작/정상새게임 안내를 개인 Library Part1/Part2 두 파일로 저장 성공; ID·해시·격리 Linux 안내는 핸드오프. Windows xattr helper 미지원은 별도 identity JSON에 보존; Library 저장 실패 아님. Linux 실제 부팅/자연10–20분 선택·가독성·재도전 검토는 부모 다음 단계, 사람 재미/자연해금/전체QA/Cloud NOT_RUN. 실제2F·새밸런스·Steam공개/원격 작업0. 로컬main 부재/원격 최신성 미검증 유지.

## 2026-10-12 성장 대표·지원 기여 검토 빌드 고정

제품 `d7f662b845399f4946bc3f7d0d4e7dc69864f8b4`, branch `codex/growth-support-feedback`. [결과](GROWTH_SUPPORT_RECOVERY_2026-10-12.md), [계약](GROWTH_SUPPORT_SPEC_2026-10-12.md). 기존 푸딩 두 분기 실제 방패/경로 목표 차이 확인→선택 설명/첫 유효 보호→실제 회복·보호 적용·공유 합동기/actual redirect HP 비용→기존 최종 다음 선택 연결. 새 기본 AI/능력치/해금일/적 수/보상 변경 없음. baseline9/sourceclock8+8/v5read-titlecontinue7/새PCK15/editor-export-EXE180 PASS. 독립 소스11hash0/0. 초기72/6·14/2·16/2 FAIL은 전체 PASS로 승격 안 함. 개인698/이전9패키지27hash/원래자료 보존. 자연 전체 플레이·재미·밸런스·Cloud 현재 읽기/두 PC·전체 QA는 NOT_RUN. 승인된 대표 구현/검토 빌드까지 완료; Steam/원격 공개 작업은 하지 않았다. 실제1F 긴급전령 대체·핀 효율1.06/base24·28·16 등 이전 답변 수정도 포함한다. 출시 전체 PASS나 실제2F 확장 완료를 주장하지 않는다.

## 2026-10-12 지원 숙련·의회 보유 편성 고정

제품 `efc7aa12e58f5064016edd0ba67dc2f7c94ca8d9`, branch `codex/earned-support-progression`. [결과](EARNED_SUPPORT_RECOVERY_2026-10-12.md), [계약](EARNED_SUPPORT_SPEC_2026-10-12.md). 실제 성과→승리 숙련, 기존 획득 소유권→예비 편성, 빈 편성 차단, v5/continue/next-cycle 연결. 새 경계9/저장10/터치4/continuity89/PCK8/보이는 locale UI3/editor-export-EXE180 PASS. 독립 소스19hash P1/P2=0/0; 자연 전체 획득/재미/Cloud NOT_RUN. 초기39/1 FAIL과 script error는 전체 PASS로 세지 않았다. 기존8개 구현 패키지24hash/개인698 불변. 다음 승인 작업: 푸딩 DAY12 두 분기 행동 비교·지원 기여·기존 다음 회차 선택. Steam/원격 공개 작업 없음.

# 2026-10-12 Echo/native1F recovery frozen

[실제 경보·전령 가방·1층 목표 복구](ECHO_OBJECTIVE_RECOVERY_2026-10-12.md), productbdf886a. GUI190/0·desktop/touch9+9·컷씬34/합동기GUI70·독립 compiled touch5/0·18 source해시/6PNG TARGETED_PASS. 이전40b2 핵심24와 기존 Basic/Gob/Pynn/body/continuity는 SHA·범위를 재사용; 통합29 PASS 주장없음. PCK2F8FE046...584530580/EXE0, 개인698/이전7패키지21hash/40b중간본 보존. 사용자리셋뒤 디스크 복구·독립P2 터치가림 해결 완료. 정상 earned roster/mastery/왕관·승인 성장 작업은 다음, 전체완료 아님. Steamworks fresh읽기 실행기오류/두PCCloud NOT_RUN; 공개변경0.

## 2026-10-12 latest authorized skill implementation checkpoint

[곱 왕명·실제연쇄 복구](CROWN_GOB_RECOVERY_2026-10-12.md), product8b15d27: GUI112/0·CD0약화중재사용6/0·desktop/touch각9·native13·Basic253/Pynn220/Feedback136/continuity89·실제PCK19/독립19/추가contest22/EXE180frame0·오류0. 실제표식/기본간격2타·보행귀환·첫접촉use/debt1·반격callback·독립DEF.85/4s·실제함정/절도중단과화면수동버튼을구현했다. 세P2닫음/TARGETED_PASS·현재4PNG/개인698 mismatch0/이전6패키지18hash보존. 최초420빌드는중간본,최종별도gob패키지E602D706...불변. 다음메아리실제채널/회수·정상영입/숙련도·승인성장. 자연획득/사람밸런스/전체캠페인·Steamworks/두PCNOT_RUN;전체완료아님.

[핀 마나효율·삼색 복구](CROWN_PYNN_RECOVERY_2026-10-12.md), productdc22af2: GUI220/0·desktop/touch실제입력각8/0·기존livebody1051/basic253/continuity89·실제PCK18/독립18/EXE180frame0·최종오류0. 자기일반/왕관mana효율1.06/실지출·모드별NEW가격23/26/15·실제projectile/area/독립curse·일반→Royal세종이력→두번째할인을구현했다. 새확장inspector클릭world누수·auto효용0·contact봉쇄지적수정. 별도불변pynn패키지/현재8PNG·이전5패키지15hash/개인698변경0. 사용자두답처리완료. 다음곱실제연쇄/왕명·메아리실제공개/채널·정상영입/mastery·승인성장. 전체완료아님; 자연진행·실제상층·사람밸런스·Steamworks/두PCNOT_RUN. 추가필수질문은부모로보고.

[실제 방 긴급전령·젤 계승 복구](CROWN_MOBILITY_RECOVERY_2026-10-12.md), producta83460d: 최종GUI202/0·기본253/0·continuity89/0·순수계약29·실제PCK18/0·EXE180frame0·최종runtime오류0. 저장한Pudding승급에실제중앙보행/DEF3 또는안전구조44, 사용자답에따라Royal전령.20simulation방간이동→도착후아군6초/최초실제방진입CD회복을구현했다. 상층구현 아님. 별도불변mobility개발패키지와현재3PNG, 이전4패키지/개인698변경0. 다음핀마나효율/삼색비용·곱연쇄·메아리실제효과·정상영입/mastery·승인성장 계속. 미완료잔여3액티브/정상해금/사람밸런스/Steamworks·두PCNOT_RUN, 전체완료주장없음. 두사용자답승인완료; 새필수설계질문은부모로보고.

[최신 왕관body/외형 복구](CROWN_LIVE_STAT_RECOVERY_2026-10-12.md), productd9de8a7: 실제GUI1051/0+desktop8/touch8·오류0, 기존native140/대화373 기대값유지, 실제PCK15. 억제시기존base외형/성장능력치,복구시crown/기존배율; HP자동회복·부활0, 벽깊이/chroma/현재inspector갱신. 아래시설/모리/기본패키지모두보존. 최신사용자답 urgent상층대신다른밸런스 재설계(실제방간지원방향명시), 핀마나효율/비용재설계승인: 둘의선택대기종료·재질문0, 다음구현중. 추가설계결정은부모대화로질문/권장안/영향보고. 정상mastery/영입·잔여4액티브/계승·성장은미완료,전체완료아님. 아래‘상층/최대마나답pending’은이전시설freeze시점기록이다.

최신 사용자 승인 ‘이름에 맞게 스킬구현하고 컷신도 만들자’는 앞선5설계보류/DLC후보판단을 대체한다. [명세](SKILL_COMPLETION_SPEC_2026-10-12.md). 단층 실밥/보행중계 제품5f8554f, 모리우산/성찬6869de8, 톡톡실제시설15d5efb를 별도브랜치·불변개발패키지로보존. [최신 시설검증](ROYAL_FACILITY_RECOVERY_2026-10-12.md): GUI120/기본253/모리119/석골34/continuity89/PCK14 PASS, 독립TARGETED_PASS. 현재1F시설의최종30%수리cap/8초.30방호·실제lastHP-loss제련/실제배치art·HP컷신. 실제상층과핀최대마나모델은구체선택답pending, 그외잔여4액티브/젤계승/왕관body억제·정상영입/mastery를계속한다. 성장개발은스킬묶음뒤. 전체완료·정상해금/실제2F·사람밸런스·두PCCloud PASS 주장없음. 개인698·기존빌드/사용자프로세스보존, Steam공개설정/push/merge/홍보변경0. 아래는역사기록이며보류판단을현작업중단근거로사용하지않는다.

## 2026-10-12 remaining skill decisions, bounded balance probe and DAY2 fix

[기술별 이번패치/DLC/보류 자료와 DAY2 최소수정](SKILL_DECISION_DAY2_2026-10-12.md). Product979adcd44be41cc3583ff28a9ed597bafb4d94ba, codex/day2-room-selection. 점유된필수방 클릭이몬스터선택으로끝나는원인재현→목표방선택우선·management강조canvas변환. GUI61/0, 안내설정PASS/연습22/continuity89, 새export0/실제PCK스킬14/방선택110→120·메뉴callback120→130. 사람OS·nativePopup·전체DAY2방어NOT_RUN. 별도불변aabPCK8전투/동일조건40PASS, 구조·왕관발동0이라지원강도NOT_MEASURED. 기본문턱/단층중계이번복구권장; 나머지계약/실전기반보류, 새다층콘텐츠DLC후보. 의회DAY1합류는전선30완주뒤다음회차; Mori/TokTok/Popo왕관masteryproducer없어정상profile해금막힘. [전체결정표](REMAINING_SKILL_DECISION_AUDIT_2026-10-12.md)/[실전제한](LIMITED_ROLE_BALANCE_PROBE_2026-10-12.md). 성장코드미착수; 8처리방침/출시게이트뒤기존승인순서. 기존aab검토빌드·개인저장·Hubbaseline보존, 공개Steam/원격Git/홍보없음.

## 2026-10-12 private skill runtime connection and next growth plan

[두 효과의 실제 연결·검증·남은 범위](SKILL_RUNTIME_CONNECTION_2026-10-12.md). Product aab19e40edc77b5b9baa52e47cdd360232e578a4 / codex/skill-runtime-connection. 실키 응급 실밥과 왕관 푸딩 기본6초 방어·흡수 연결; 기존 현재 외형 컷신·수동/자동·off/once/always. GUI126/0, roster1030/0, manual124/auto56/lifecycle34/continuity89, 실제 새 PCK14/0·EXE180frame exit0·독립 TARGETED_PASS. 남은8스킬/왕관 분기 계승·패시브 전부 통합은 미완료. 개인698+백업/기존5산출물 보존. 새 desktop 검토 폴더만 생성, 기존 실행 빌드 유지. [기존6618 첫 방어 검토](FIRST_DEFENSE_REVIEW_2026-10-12.md)는 새 빌드 결과와 별개: 실제 선택 차이 확인, DAY2 TUT110 자동 입력 반복 정지 원인·사람 재현 미확정. [승인된 다음 성장 작업](GROWTH_APPEAL_NEXT_PLAN_2026-10-12.md)은 푸딩 두 승급 행동→지원 기여→다음 회차 선택 순서; 사용자 원문 보존, 이번 턴 구현 미착수. 사람 재미/자연OS/자연 영입/두PC Cloud NOT_RUN. 출시 차단 확인과 낮은 우선순위 미완 구분; 외부 홍보/Steam/push 없음.

## 2026-10-12 full playable-roster action audit (private)

[Full inventory, confirmed coverage, gaps and direct-test start](SKILL_ACTION_ROSTER_AUDIT_2026-10-12.md). Product6618c09. Fourteen species/26 appearances audited; linked24activeIDs:92controller/automatic cases, six duoIDs:52appearance routes; realGUI144action+3availability captures,1012checks PASS. Ordinary skills use production auto decision; five specialist paths use their real request helpers. Four simultaneous-two-crown routes are fixture-only. Current-appearance fallback0. Data-only Silky/Popo4actives and6royals remain unintegrated; fake success/cost/view-history blocked and actual native HUD informed. No new skill/art/balance. User can use updated isolated desktop shortcut; natural campaign/human feel are NOT_RUN. Next first10–20min meaningful choice/result review belongs to parent after this task; no broad UI/balance rewrite started.
## 2026-10-12 private character action cutscene review

[Implementation, fresh targeted tests, independent review and development build](SKILL_ACTION_CUTSCENE_2026-10-12.md). Isolated codex/skill-action-cutscenes worktree mawangseong-action, product748001f. About1s manual/automatic/two-member action with prepared targets and once(default)/always/off policies; history reset/persistence; saved-frame and pause-owner safety. Source127/56/11/70/30/34, continuity89, save246, actual PCK36 and EXE isolated boot exit0 PASS. Independent review findings corrected. Existing saves698/backup and old packages preserved. Full campaign/all form combinations/human feel/two-PC Cloud NOT_RUN. Public1.2.11 and remote/public settings unchanged. Hub baseline remains sibling mawangseong/562f0d1; do not confuse it with this implementation checkout.
## 2026-10-12 native contract-monster verification / four old assertions resolved

[Actual native actor/progression GUI, corrected contract and requested duo still](NATIVE_CONTRACT_PROFILE_RESOLUTION_2026-10-12.md). Test-only SHAcd8aea7; product4f425f0 and existing development package unchanged. Verified actual Silky/Popo native frames, tactical specialization handlers and Popo DAY23 crown/suppression. GUI140, corrected profile contract, services24+20, crown29, presentation37 PASS. The prior4 failures were obsolete legacy-path expectations and are now resolved with stronger own-native-frame assertions. Actual preserved-PCK Molten Carapace (핀+톡톡) impact still at0.119902s saved separately; no extra visual/balance changes or Library retry. Personal698 files, public/private ZIP/PCK and original17 screenshots preserved. Unrelated concurrent dev-work-hub AGENTS/README edits remain unstaged and preserved. Whole/low-end/human/full-campaign/Steam install/two-PC checks remain NOT_RUN. No public deployment or push.

## 2026-10-12 combat presentation / private development verification

[Implemented combat presentation, actual GUI/PCK results and recovery](COMBAT_PRESENTATION_FINAL_2026-10-12.md). Product4f425f0 on local `codex/combat-presentation-prototype`: missing contact feedback, readable bounded Maple damage numbers, representative x1/x3 skill visuals, optional current-form cutins, reduced-effects/settings persistence implemented. Final GUI317, continuity89, Duo92, actual new PCK25+44 and Windows EXEexit0 PASS. Existing visual-profile4-assertion failure reproduces in unchanged baseline; whole regression/independent review/human-feel/low-end/full campaign/actual Steam install/two-PC Cloud NOT_RUN. Personal698 files and immutable public ZIP unchanged. Private prototype uses isolated launcher; no new version, push/merge, Steam upload/default or account changes. SteamCMD login remains separate.

## 2026-10-12 combat presentation development / stages1–2 (completed checkpoint)

[Damage feedback and readable impact numbers](COMBAT_PRESENTATION_STAGES12_2026-10-12.md). Local branch `codex/combat-presentation-prototype`, codeca7d42b. Real GUI191, contact23, boss31, duo92, anchor12, corrected old GUI fixture122 PASS.698 personal files backed up. Numeric font/popup/screen size/merge/overflow implemented; no balance/version/public package changes. Representative skills/x3 VFX and optional cutins are the next approved steps. Low-end PC/human-feel/full-campaign NOT_RUN. No push/public deployment; SteamCMD login remains a separate user-confirmation workflow.

## 2026-10-11 1.2.11 final verification / approved Steam release

[Final implementation, regression evidence and release coordination](V1211_FINAL_VERIFICATION_2026-10-11.md). Product2786be4: actual reply portraits follow six promotion branches and six active crown forms; GUI373, continuity89, catalog1082/216scenes/1622cues, Steam PCK44, touch80, EXEexit0 PASS. First full run156/162 FAIL is preserved; fresh clean-source full run162/162 PASS,0failures,exit0. Public Steam1.2.11 approved; upload/default NOT_RUN here, parent owns portal. Remote push and Library ZIP delivery were rejected by automatic approval review; no workaround. Two-PC Cloud/earned continuous campaign/human balance NOT_RUN. Public1.2.10 Build25808943 is rollback baseline.

## 2026-10-11 private 1.2.11 candidate

[Version, prior-save compatibility, exported build verification and release limits](V1211_VERSION_REVIEW_2026-10-11.md). Product b0e0a79; version/labels/notes 1.2.11, Windows metadata 1.2.11.0. Public 515ed745 hotfix preserved. GUI62 / speed309 / input136 / save246 / prior-save11 / local-Cloud26 / exported-PCK14 and EXE boot PASS. Personal 698 file hashes unchanged. Parent observed public Steam Build25808943 remains 1.2.10. Actual Steam client/two-PC/offline-conflict tests NOT_RUN. No source push/merge or public game deployment.

## 2026-10-11 local save + Auto-Cloud follow-up

[Final local compatibility and two-PC release gates](V1210_AUTOCLOUD_LOCAL_COMPATIBILITY_2026-10-11.md). Product 386f29d unchanged. Default paths/six-file contract26, continuity58, campaign246 PASS. Parent confirmed settings published/developer-only0; store feature and real two-PC test remain incomplete. No local Steamworks changes or remote/public build actions.

## 2026-10-11 private continuity review (not publicly released)

[Implementation, tests, Cloud blockers and recovery point](V1210_CONTINUITY_REVIEW_2026-10-11.md). Branch codex/v1210-safety-dialogue-review, product 386f29d. Source GUI58 / speed309 / rapid-input136 / save246 / story58 and Windows EXE/PCK checks PASS. Current Steamworks and two-PC Cloud NOT_RUN. No remote push/merge or public Steam changes. See the dated handoff before continuing.

# 현재 작업 핸드오프

최종 갱신: 2026-10-09 (1.2.10 첫날 피드백 Build25808943 공개 default 적용·서버6파일 검증·출시 후 핫픽스 3언어 공지 공개 완료)

**최근 완료 작업:** [1.2.10 첫날 피드백 수정 및 공지](V1210_DAY1_FEEDBACK_HOTFIX_2026-10-09.md). 사용자의 수정·Steam 공개 업데이트·출시 후 공지 게시 요청을 완료했다. codex/v1210-day1-feedback의 제품 SHA515ed745d4ce731f7bafb31ee1f9381470794d72에서 이름40개/언어, 설명·자원·지도 태그 표시, 필수 성장 직접 안내, 전투 속도 유지 옵션을 수정했다. 최종 GUI/실제 PCK 각각323checks, 관련 기존5종, EXE exit0, ZIP6파일 검증 PASS. 버전1.2.10/1.2.10.0 유지. ZIP은 builds/steam/windows/MawangCastle-v1.2.10-SteamContent-hotfix-20261009.zip(615477902bytes). **공개 default Build25808943/Manifest7359545829337152740, 서버6파일 크기·SHA1 일치, Set live public 이력(서버8Oct9:42am)을 확인했다.** 시작 default25803750/Manifest2614967785369199063은 롤백 기준이다. 다운로드3.5MB. 사용자는 도구 오류로 웹 확인창 조작만 직접 처리했고 추가 재승인·휴대폰 작업 없이 반영됐다. **[출시 후 핫픽스 공지](https://store.steampowered.com/news/app/5267750/view/678511862081390358)**를 2026-10-09 01:53KST 공개했다. 한국어·영어·간체, 소규모 업데이트/패치 노트 유형, 새 빌드 연결, 라이브러리 상세 노출 켜기. 다운로드 패치 노트·뉴스·커뮤니티에서 확인할 수 있으며 라이브러리 검토 지연은 가능하다. 고객용 공지 본문과 공개 상태를 확인했다. 전체 회귀·전체 캠페인·Steam 실설치는 이번 요청 범위에서 미실행이며 TARGETED_PASS다. 소스 main 병합·원격push·태그 없음. 다음 필수 작업은 없으며 별도 요청 시 통합한다. 아래10월8일 기록은 앞선 수정본의 완료 이력이다.

이 문서는 **최신 `main`에서 지금 필요한 사실·활성 작업·다음 진입점만** 제공한다. 과거 진행 기록은 `docs/handoff/archive/current/README.md`에서 날짜와 버전 순서로 찾는다.

## 1. 권위 기준

- 작업 정책의 권위는 `main:AGENTS.md`, 제품 현재 상태의 권위는 `main:docs/handoff/CURRENT.md`다.
- 현재 작업트리가 `main`이 아니면 작업트리의 `CURRENT.md`를 제품 현재 상태로 사용하지 않는다.
- 비-`main` 작업트리에서는 아래를 먼저 확인한다.

```powershell
git rev-parse --show-toplevel
git branch --show-current
git rev-parse HEAD
git rev-parse main
git rev-parse origin/main
git show main:AGENTS.md
git show main:docs/handoff/CURRENT.md
```

- `main`과 `origin/main`이 다르거나 원격 최신성을 확인하지 못했으면 현재 권위를 확정하지 말고 보고한다.
- 과거 브랜치의 `CURRENT.md`에 적힌 `현재`, `다음 작업`, `최신 안정판`은 그 브랜치가 작성된 당시의 기록일 뿐이다.
- 작업트리가 더럽다면 브랜치를 전환하지 말고 `git show main:...` 또는 `git worktree list`로 확인한 깨끗한 `main` 작업트리를 사용한다.
- 현재 지시 검색에서는 `docs/handoff/archive/**`, `tmp/**`, `output/**`, `builds/**`, `web_Demo/**`를 제외한다.

## 2. 현재 제품 기준선

- 최신 제품 소스·Steam 기본 배포 빌드: **1.2.9** (2026-09-30 02:44 KST Valve 애플리케이션 승인 메일 확인).
- 불변 태그·제품 SHA: `v1.2.9` / `4076e099202f440c85a30699268d1c887c26c903`. [PR #104](https://github.com/bluehige/mawangseong-demo/pull/104) merge commit으로 main 반영. 이전 v1.2.8 태그는 보존한다.
- [PR #100](https://github.com/bluehige/mawangseong-demo/pull/100) merge commit으로 main 반영. DAY 1–30 전체 영어화, 한국어·영어 설정 선택, UI·저장 호환 검증 완료.
- [1.2.9 태그 Windows 자동 빌드](https://github.com/bluehige/mawangseong-demo/actions/runs/35676690799): SUCCESS, 별도 Windows 환경 export·실행·artifact 보관 완료.
- 기존 GitHub 공개 Release는 [1.2.7](https://github.com/bluehige/mawangseong-demo/releases/tag/v1.2.7)을 보존한다. 이번 요청은 Steam 배포이며 별도 GitHub Release는 만들지 않았다.
- [공개 Web](https://bluehige.github.io/mawangseong-demo/web_Demo/)는 기존1.2.6. 재배포하지 않았다.
- 이전 태그·Release·출시 바이너리는 변경하지 않는다.

## 3. 현재 활성 작업

- **2026-10-08 Steam 수정 배포 완료:** 공개 default가 **25803750**, Depot5267751 Manifest **2614967785369199063**으로 변경됐고 Set live BuildID25803750 for branch public 이력을 확인했다(서버 표시8Oct5:43am). 주인공 최대 일러스트·창모드/전체화면·대화창 클릭 수정 ZIP의 서버6파일 크기/SHA1은 모두 일치한다. **제품 버전1.2.10 유지, 추가 사용자 인증 처리 없음.** 이전 default25780940/Manifest1499837472719962438은 롤백 기준으로 보존한다. 모바일 승인 직후 목록이 잠시 기존default를 표시했으나 미리보기의 Current and next BuildID are identical(25803750), 이어 Builds의 default/이력으로 완료를 확인했다. 아래 승인 대기와 파일 선택 대기 기록은 완료 상태로 대체됐다. 결과 캡처 tmp/player_feedback/steam-default-25803750-applied.jpg. 소스 main 병합/원격push는 미실행이며 별도 통합 요청 시 진행한다. Steam 클라이언트 실설치·전체 회귀는 새로 수행하지 않았다.

- **2026-10-08 Steam 최신 후속:** 사용자가 수정 ZIP을 직접 선택하고 업로드했다. 새 Build **25803750**, Depot5267751 Manifest **2614967785369199063**를 등록했고 서버6파일의 크기/SHA1이 최종 수정 ZIP과 모두 일치함을 확인했다. default25780940/Manifest1499837472719962438에서 새 빌드로 적용하는 미리보기의 다운로드 크기는4.1MB다. 승인된 Set Build Live Now와 확인창을 처리하자 Steam Mobile authenticator의 **Confirmations 승인** 요구 화면이 나타났다. 공개 적용 완료는 아직 확인하지 않았다. 사용자가 휴대폰 Steam 확인에서 빌드25803750 적용 요청을 승인한 뒤 Builds의 default와 이력을 확인한다. 추가 업데이트 재승인은 불필요하다. 대기 탭과 ignored 캡처 steam-mobile-confirmation-required.jpg를 보존했다. 아래 파일 선택 대기 기록은 이 후속으로 해소됐다.

- **2026-10-08 Steam 후속:** 사용자가 열어둔 Chrome Steamworks에서 수정 빌드 업로드·업데이트를 명시적으로 승인했다. 앱은 Released, 현재 default **25780940**, Depot5267751 Manifest **1499837472719962438**, 설명은 기존1.2.10이다. Web Uploads의 Standard 업로드 화면에서 최종 수정 ZIP 선택을 시도했으나 `input.files=[]`로 파일이 전달되지 않았다. 공식 Chrome 업로드 안내의 확장 `Allow access to file URLs` 설정 또는 사용자 직접 ZIP 선택이 필요하다. 업로드·신규 Build 생성·default 변경은 아직 실행되지 않았다. 현재 업로드 탭을 handoff로 보존했다. 파일이 선택되면 추가 업데이트 재승인 없이 upload→서버6파일 대조→default 적용→전후Build/Manifest 보고를 이어간다. 기존 default는 롤백 기준으로 보존한다.

- **2026-10-08: [1.2.10 사용자 피드백 수정 빌드 완료](V1210_PLAYER_FEEDBACK_HOTFIX_2026-10-08.md).** fetch된 origin/main@0ac9fdc에서 새 codex/v1210-player-feedback 작업선으로 시작했다. 주인공 최대 크기·공통 하단 일러스트, 창모드/전체화면·Alt+Enter·설정 저장/취소, 일반·전투 대화창 클릭을 구현했다. 버전은 **1.2.10/1.2.10.0 유지**, 제품 SHA feb230dda34b77b971081bf986a683bcb88c2d43; manifest는 기존 불변 태그를 가리키지 않고 tag=null/build_kind=same_version_hotfix다. 소스 GUI145·headless136·관련 기존3종·validator11·최종 PCK GUI145·실제 EXE headless exit0·PCK3385/금지경로0·ZIP6파일 일치 PASS. 업로드 ZIP은 저장소 루트 `builds/steam/windows/MawangCastle-v1.2.10-SteamContent-hotfix-20261008.zip` (614425126bytes/SHA256 be7f77a92095f8382334b1ae021287010c1c80696acff2b829a6464520fe0523). **소스 main 병합·원격 push·Steam 업로드/default는 미실행이며 사용자가 업로드할 예정이다.** 기존 개인 저장·원래 작업 폴더·태그/Release는 보존한다. 전체 회귀/전체 플레이/별도 QA는 NOT_REQUESTED. 아래 10-07 원본 패키지는 과거 산출물로 유지하며, 이번 세 요청 수정본은 이 ZIP이다.

- **2026-10-07: [1.2.10 정식 간체 Steam 업데이트 진행](V1210_ZH_CN_STEAM_UPDATE_2026-10-07.md).** 사용자가 새 SemVer1.2.10을 확정했고 업데이트는 이미 승인됐다. 실제 서버 default25450324/Manifest1103993226303809008, 양쪽Approved for release, Visible/Prerelease, 최단8Oct, 미게시 앱 설정0, MawangCastle.exe/Windows64를 확인했다. 누적48소스+버전4경로 제품 commit e24a651b2c9a12f760760b5461b08503e1ecacaa의 관련6종·카탈로그·그래픽·새 Windows export/PCK·출시 EXE headless3언어 부팅을 표적 검증했다. 새 PCK는3389엔트리 중 project.binary만 버전 갱신; 원본후보 및 승인1.2.9 보존. PR108/main98a0ebe0·새 불변v1.2.10 태그·정식6파일ZIP(614419325bytes/SHA2562d624e4215747dc95dd5a247212b9d8f236cc441aad9b72e8940beb968937b33) 완료. 브라우저 자동파일선택 후 input.files=[]이므로 사용자의 최종ZIP 선택 대기; Steam upload/서버대조/default는 아직 미실행. 선택 후 추가 업데이트 재승인 없이 계속한다. 기존 접근불가 기록은 이번 실제 브라우저 조회로 해소. Release App·가격·일정·권한 변경 금지. 새 전체30일/원어민/Steam실설치/2PC Cloud 미완료.


- **2026-10-07: [Steam 실행 명령문 전달 완료](ZH_CN_STEAM_TRANSFER_2026-10-07.md).** 사용자 최신지시로 본세션의Steam직접추가시도를중단하고작업트리루트 handoff.txt에복사용명령문을저장했다. 최종SteamZIP615467464bytes/SHA256 b96f82e9…와6엔트리bytes/SHA256/SHA1을재검증PASS,제품48파일해시불변. 실제원본/ZIP/DELIVERY/UploadSteamBuild경로와6파일SHA1/PCKhash·실제serverread→정식commit/사용자확정SemVer/tag검증→공식upload→서버6파일대조→default적용→전후Build/Manifest보고순서를명시했다. 승인v1.2.9/rollback·개인save보존,ReleaseApp/가격/계약/권한별도,비밀번호/토큰출력금지. **Steam업데이트는사용자가지정한기존실행가능세션의후속이며아직미실행.** 새버전으로파일이바뀌면원본ZIP보존후별도정식ZIP·새해시/표적검증필요.

- **2026-10-07: [Steam 접근 경로 추가 확인](ZH_CN_STEAM_ACCESS_2026-10-07.md).** 직접 Browser/CUA·Chrome확장/IAB 도구와 관련skill은 노출되지 않았고 Native2 bridge는 승인된turn연결정보가 없다. Chrome프로세스는 존재하지만 명령환경에서Win32창0/foreground0·UIA자식0이므로 기존브라우저화면/현재로그인상태를읽지못한다. SDK/SteamCMD는프로젝트metadata·PATH·SDK설정3·표준6경로에서찾지못했으며다른PC경로의부재는단정하지않는다. 공개업로드스크립트와공식문서의CMD/GUI경로는확인. **currentdefault/manifest/approval/readiness 미조회, upload/default 미완료**; 부모의로그인브라우저제어가능성을추측하지않는다. 다음은브라우저/CUA지원세션에기존창연결또는사용자직접서버값확인·기존SDK경로제공이다. 로그인/SteamGuard는실제화면이나타날때사용자가직접처리. 기존source48/PCK/ZIP3/승인본유지;비밀파일조회·원격디버깅·다운로드·권한·Steamwrite0.

- **2026-10-07: [간체 최종후보·영문 동적 잔여 보완](ZH_CN_RELEASE_FINAL_2026-10-07.md).** 최신 사용자 지시로 전술/시설/보물/복도/지시피드백의 영문 한국어 잔여를 최소 수정하고 간체 기존4P2 보완을 유지했다. 관련6종 PASS396/1843·1794glyph/16/967·0issues/26/45 및 카탈로그3종 PASS. 동일정상DAY17 저장으로 한1080·영중720/1080, 상태25쌍·UI1240항목·영문 예정10텍스트 외 차이0·정확해상도50PNG를 확인했다. 최종PCK 정상DAY17승리→DAY18, 정상DAY30엔딩→후일담→엔딩→재부팅 PASS. **실제 후보EXE3언어1080p Continue/전술9PNG 직접확인, v1~v5 전체 재저장payload15쌍 승인1.2.9와 일치(시간2필드제외).** Noto GSUB ZHS와 실제TextServer1800한자/미지원0·ko대SC766glyph차이 확인; 원어민 승인은 미실행. 간체7capsule/logo+promo1 직접픽셀과 상점문장 의미 검토 완료, 서버 게시 미완. **TARGETED_PASS; 새전체30일·전체회귀·23엔딩·청취·Steam설치·2PC Cloud 미실행.** source48 지문 cea7cebda249… / PCK2a2372650dd3…·584255000bytes, tmp/zh_cn_release_final_20261007/windows_candidate_final/. 승인1.2.9/구후보·ZIP9·544캡처·원본저장 보존 PASS. 최신 지시는 Steam 업데이트 승인이나 현재 서버 read/업로드/default는 부모가 이어 수행한다. Git/SemVer 신규발급 없음, manifest의tag/source_commit=null이며 기존태그재사용/위조 안 함. Release App/가격/권한 변경0.

- **2026-10-07: [간체 정상플레이 P2 수정 새 로컬후보](ZH_CN_NATURAL_FIX_2026-10-07.md).** 사용자 수정승인에 따라 동적 전술/시설·보물/확장 복도 한국어 잔여와 닫기·확대 겹침4유형을 보완했다. 실제 정상DAY1→17 저장을 확보한 뒤 최종PCK로 동일저장720p·1080p 닫기/숨김/복원·전술/시설, DAY17 정상전투의 측문복도, 기존DAY30엔딩 로드→후일담→엔딩→재부팅을 확인했다. 관련6종 PASS(신규305·간체1843/1794glyph·영문958 등), 한영10화면491항목 예정된지도도구숨김 외 차이0, 의미상태20쌍 일치. 후보EXE 부팅2회 exit0이나 두Movie PNG는 실제1080p라 EXE720p로 계산하지 않는다. **간체표적 TARGETED_PASS; 새후보전체30일/전체회귀/검수에이전트 미실행.** 구영문에도 있던 전술 한국어잔여 BASELINE-EN-01은 미보완이며 원어민·KR Noto의 SC자형·홍보·새SemVer·채택은 별도다. 새후보는 `tmp/zh_cn_natural_fix_20261007/windows_candidate_natural_fixed/`, PCK `b59cecd7…`/584254504bytes, 최종46소스 지문 `544160cf…`. 승인1.2.9·구동결PCK·ZIP6·구544캡처·엔딩저장 해시보존. 아래 구30일보고서 OPEN은 구PCK 역사기록이며 이새후보에서4유형을 표적폐쇄했다. Steam/공개push/태그/권한변경0. 다음은 후보채택과 미실행승인범위 판단이다.

- **2026-10-07: [간체 DAY1–30 정상 플레이 완료](ZH_CN_FULL_PLAY_2026-10-07.md).** 같은 동결PCK의 정상 새 게임/UI 입력으로30/30일·29/29방어승리·DAY29준비·DAY30철벽마왕요새(E02)엔딩 도달, 패배/재도전0. 정상Continue6회 날짜·이름·자원·튜토리얼·왕좌 복원 확인. 실제1280×720캡처544장/대표18장/일별CSV는 `tmp/zh_cn_full_play_20261007/`에 있다. **품질 FAIL_OPEN_P2: 동적 전술/시설효과·보물경고/측문복도 한글잔재3유형, 닫기→지도확대 겹침1유형.** 제품을 고치지 않고 기록했으며 정상Escape 우회로 완주. 동일최종PCK를 공식Godot4.6.3+수동관측Node에서 정상Main/UI로 플레이했으므로 출시EXE 직접30일 자동화 주장과 구분. 소스40/후보8/승인6/기존ZIP4 해시 보존; 소스3fb94fed…·PCK4cbd9ea… 그대로. 전분기/23엔딩/후일담/NG+/청취/전체한영회귀/원어민·SC자형·홍보승인은 미완. 다음 결정은 네P2수정과 후보채택이며, 이번 Steam/공개push/태그/버전 변경0.

- **2026-10-07: [간체 검수 지적 수정 로컬 후보](ZH_CN_QA_FIX_2026-10-07.md).** 추가 검수의 도감 한글 발견23개·심장 영어부제/hunger·설정Compact/Standard·튜토리얼TUT표시·전투 보조줄 잘림6종을 간체에 한정해 수정했다. DAY/Stage/Lv는 第n天/第n阶段/n级, hunger는 饥饿值로 표시한다. 키·형식 토큰·실제 ID·단축키·개인 이름·게임 규칙/밸런스/저장은 보존했다. 간체1843검사/1794glyph, 정확1280×720와1920×1080 각각29재현화면/965텍스트/0문제, 한영 이전/새후보 각28고정화면/935기록 차이0, 실제 새후보EXE1920×1080 부팅exit0. PCK자산·게임 데이터·영문 카탈로그3002엔트리와 승인6·이전후보7·이전ZIP2 보존. 최신 후보/7497슬롯 대조/증거는 `tmp/zh_cn_fix_20261007/`, 소스40파일 지문3fb94fed82dbf4dfd95f0651f03aca95f930e7379728e8eafbc16059b3d2fd8c, PCK 4cbd9ea1538b3e17a250c27fd66521a70a5919db6f23c0bda2dcc51686e2dc6c이다. 아래 최초 후보는 역사 기록으로 보존한다. 이 시점의30일 실제완주 미실행은 위 새 정상완주 기록으로 대체한다. 전체회귀·원어민/SC자형·홍보승인·새SemVer는 미완이다. commit/push/Steam 변경 없이 미커밋 로컬 전달이며 승인1.2.9 공개 기준은 그대로다.

- **2026-10-07: [간체 추가 로컬 후보](ZH_CN_LOCAL_CANDIDATE_2026-10-07.md).** 사용자 지정 실제 최신 원본 `tmp/uiux_v2`에서 UI5344/5344·설정/이름/튜토리얼142/142·DAY1–30대사1741/1741·제목216/216·화자39/39·story UI9/9와 영어 장식제목2개를 실제 작성·연결했다. 감사 중복 제외 주요 원문7288/7288과 전체 슬롯7493은 다른 분모다. 기존 OFL Noto의1793종 중국어 글자·언어 선택/전환/취소/저장 관련1830검사 PASS. 실제1280×720와1080p요청 창(Windows실제1886×1061)의 화면/전 대사 표시0문제, 새 후보PCK+승인EXE의 정확1920×1080 간체제목 부팅exit0. 투명logo+capsule7종·별도promo·상점간체초안 준비. **원어민7493슬롯·상점/홍보 교정, KR패밀리 Noto의 SC지역자형·홍보취향 승인, 새SemVer는 미완이다.** 승인 v1.2.9/Build25450324/Manifest1103993226303809008과 배포6파일은 해시 일치로 보존했다. Steam업로드/default/지원언어 공개/출시/Git공개push0건. Git관리영역 읽기전용으로 브랜치/커밋은 만들지 못해 현재승인-status브랜치의 미커밋40소스+handoff2문서로 전달한다. Library필수공식도우미는 python3명령부재로 시작전 실패, 기존python/py도 찾지 못했으며 우회/설치/확인된ID없음. 검토5PNG/대조HTML/Windows후보와 파일해시는 `tmp/zh_cn_work_20261007/`에 있다. 다음 순서는 문장/자형/시각 검토, 새버전/채택 결정, 허용된writer의 실제SHA커밋 및 별도 공개 승인이다. 사용자확정2026-10-08출시와 후보채택을 구분한다. main병합 전 이 로컬 CURRENT는 공개 제품 상태의 권위가 아니다.

- **2026-09-30: [Valve 게임 빌드 승인 메일 확인](V129_BUILD_APPROVAL_2026-09-30.md).** 사용자가 열어둔 Chrome 네이버 메일에서 02:44 수신 애플리케이션 검토 결과를 읽었다. 게임 검토를 마쳤고 방해 요소나 문제가 없으며 기타 출시 조건 충족 후 자신의 일정에 따라 출시 가능하다고 명시한다. 컨트롤러 개발자 추천 설정·Remote Play 안내는 선택적 권고이며 실패/필수 수정/재제출 요구가 아니다. **이전 빌드 심사 대기 상태는 이 메일로 대체한다.** 사용자는 출시 일정 변경 없이 처리하라고 지시했다. 일정·Coming Soon 공개 상태·빌드·지원 기능 변경이나 추가 심사 제출은 하지 않았다. 사용자 로그인 후9월30일 Steamworks에서 상점·게임 빌드 모두 Approved for release, Store Presence: Visible, Prerelease와 최단일8Oct를 재확인했다. 기존 내부 예정일Sep28,2026 11:00PMGMT+9 및 공개Coming Soon 표시도 그대로다. Available worldwide로 한국 제외 제한이 없다. 선택 기능의 신규 구현을 출시 선행 조건으로 삼지 않는다.

- **2026-09-25: [상점 심사 승인 및 Coming Soon 공개 완료](V129_COMING_SOON_2026-09-25.md).** 네이버 메일 원문과 Steam 지원 답변에서 상점 승인만 확인했다. 사용자의 최단 출시 지시에 따라 상점을 최초 공개했고 Store Presence: Visible / App Release State: Prerelease를 확인했다. **당시 게임 빌드는 재심사 대기(9월30일 승인 메일로 해소)**, Steam 표시 기준 **Earliest possible release: 8 Oct (2026)**다. 공개일은 한국9월25일08:35 무렵(Steam 이력24Sep16:35)이다. 잠긴 기존9월28일 예정일 대신 공개 표시를 Coming Soon으로 바꾸고 Publish to public 성공 및 한/영 공개 상점에서 확인했다. 정확한 한국시간 판매 개시 시각은 확정하지 않았다. 추가 지원 메시지는 상점 승인 통지이며 새 수정 요구가 없다. 영어 공개 제목 Who Guards the Demon Castle?와 한/영 지원·12세 표시 정상. 상점 승인 메일 제목을 게임 빌드 승인으로 해석하지 않는다.

- **2026-09-22: [1.2.9 Steam 반려 수정 및 재심사 접수 완료](V129_STEAM_REVIEW_FIX_2026-09-22.md).** 사용자가 채팅에서 1.2.9 main 병합·태그·Steam 기본 빌드 교체·Valve 재심사 제출을 명시적으로 승인했다. 전체 화면 튜토리얼 Panel의 마우스 통과 설정을 무시한 입력 차단을 재현·수정하고 한/영 실제 시설 드래그·몬스터 배치·전투 진입을 검사했다. PR104 병합, v1.2.9 태그, 태그 Windows 빌드 성공. **Steam default25450324 / Manifest1103993226303809008**, 서버6파일 크기·SHA1 일치. 수정 원인과 새 게임 조작 순서를 포함해 빌드 재심사를 제출했고 랜딩의 **Game Build: in the review queue / Submitted for review on 21 Sep**를 확인했다(한국 작업일9월22일). 기존 반려 Build25423797을 현재 빌드로 해석하지 않는다.


- [한국 출시 증빙·등급 안내](V128_KOREA_RELEASE_2026-09-21.md): 사용자 제공 게임위 원본에서 Valve/Steam 유통 통보 정상 접수 및 통보 내용대로 운영 가능 회신을 확인했다. 한국 제외 제한 없음·KRW5,450. 한/영 상점에 12세 이용가·폭력성·STOVE 자체등급번호를 저장하고 BETA에서 확인했다. 에이전트의 확인란 클릭은 자동 승인 검토에서 차단됐으나, 이후 사용자가 직접 등록을 완료했다. 저장 성공 화면에서 KGRB 체크·등급12 및 STOVE/유통통보 근거 설명을 확인했으므로 현재 상태를 미등록으로 되돌려 해석하지 않는다. 지원 문의 전송/원본 첨부는 사용자 지시대로 하지 않고 초안만 보관한다.
- Steam Auto-Cloud: 용량0·미설정 상태를 확인해 10 MiB/50파일, 실제 캠페인 저장5종과 성 배치1종의 정확한 경로를 등록·게시했다. 개발자 테스트 모드 유지, Dynamic Sync 미사용, 상점 Cloud 지원은 미체크다. 두PC 실동기화와 Steam 클라이언트 실설치는 미완료다. 실행 경로 MawangCastle.exe/Windows64-bit 및 변경 전 미게시 앱 설정 없음도 확인했다.
- [최신 상점 마무리 세션](V128_STEAM_STORE_POLISH_2026-09-21.md): **BILINGUAL_VISUALS_SAVED / 당시 STORE_REVIEW_PENDING (9월25일 승인·공개 완료)** (당시1.2.8 기본 빌드는 아래1.2.9로 교체). [빌드 검증 근거](V128_STEAM_BILINGUAL_2026-09-21.md).
- Steam App **5267750**, Depot **5267751**, 현재 Build **25450324**, Manifest **1103993226303809008**.
- 서버 파일6개 크기·SHA1이 최종 로컬1.2.9와 일치한다. ZIP 무결성·manifest 검증 완료. EXE는 한/영1080p 부팅 확인한 후보와 동일하며, 최종 컴파일PCK 첫 플레이 회귀26개도 통과했다.
- Steam 서버의 default가 **25450324(1.2.9)**이고 Build history에 Set live 기록이 있다. Preview 확인창 도구 장애는 새 업로드 탭에서 default 지정 Commit 경로로 해결했다. 중간 Build25450138은 동일 Manifest를 사용하며 기본 빌드가 아니다.
- 업로드 폴더: `builds/steam/windows/v1.2.9/`. ZIP: `builds/steam/MawangCastle-v1.2.9-Windows-Steam.zip`, **614,172,557 bytes**. SHA256 `64df71332273f30027d324a9400734c636de3c770e05078bf9b01ba2321f1627`.
- 한국어·영어 상세 소개와 짧은 설명을 새로 저장했고 양쪽 Steam BETA 미리보기에서 실제 표시를 확인했다. 게임 내 설정에서 두 언어를 선택할 수 있음을 명시했다.
- Steam 영어 Interface·Subtitles 체크 저장 확인, Full Audio 미체크. 한국어 지원 유지. 영어 현지화 게임명 **Who Guards the Demon Castle?** 추가·게시 성공. 한국어 현지화 이름 유지.
- 상점은9월25일 승인 확인 후 Coming Soon으로 최초 공개했다. 기존9월28일 내부 예정일은2주 잠금 상태로 유지하며, 공개 날짜 표시만 Coming Soon으로 저장·게시했다. Steam 안내상 최소 대기 종료 후 내부 예정일과 무관하게 출시 버튼을 실행할 수 있다. 가격 변경 없음.
- 상점 심사는9월25일 승인됐다. 수정 빌드는21Sep 제출 후9월30일02:44 KST 승인 메일을 받았다. 중복 제출하지 않았다. Content Survey815414의 영어 Generative AI 설명도 미리보기에서 확인했다.
- 대표 이미지4종과 라이브러리 캡슐·헤더·로고3종을 한/영 각각 업로드·저장했다. 사용자는 드롭 입력만 도왔고 이후 분류·규격 확인·저장은 에이전트가 수행했다.
- 이전1.2.8에서 실제 한/영1080p 화면14장을 촬영했다. 갤러리는 구버전·중복 장면을 정리해 전투 우선 대표6장(한글3/영문3 공유 갤러리)으로 저장했다. 소개에는 전투·건설·동료성장3장씩을 언어별 자동 전환 및 대체 텍스트와 함께 연결했다.
- Steam BETA에서 한/영 헤더·설명 이미지 정상 로딩 및 갤러리 순서를 확인했다.9월25일 실제 공개 영어 상점에서 Who Guards the Demon Castle? 제목을 확인했으므로 과거 BETA의 한국어 제목 표시를 현재 문제로 취급하지 않는다. 공개 한국어 제목도 유지된다.
- Valve 랜딩의 제출 체크리스트는 완료 상태이며 상점 승인·공개 완료, 빌드도9월30일 승인 메일 확인 완료다. 최초 Coming Soon 공개 후 최소2주 요건 때문에 기존9월28일 출시는 불가하다. Steam 표시 최단일10월8일을 기준으로 출시 가능 여부를 확인해야 한다.
- [전체 영어화 근거](CONTENT_ENGLISH_FULL_DAY01_30_2026-09-21.md): 대사1,741개·장면216개·UI영문5,344항목. 73화면과 모든 대사 표시 검증. 게임 원문·ID·저장 형식·비용·보상 보존.
- 전체 번역 패키지 `tmp/MawangCastle-English-DAY01-30-20260921.zip`(25,236,693bytes)과 `tmp/english_full_delivery_20260921/dialogue-bilingual.html` 보존.
- Steam 실제 설치·삭제, 두PC Cloud, 성능 하한 측정은 완료한 검사가 아니다. Valve 상점 심사는9월25일, 게임 빌드는9월30일 승인 메일로 확인됐다. Valve 승인과 자체 실기기 검증을 구분한다. 기존 상점·등급 근거는 [v1.2.7 상점 기록](V127_STEAM_STORE_PROMOTION_2026-09-14.md), [등급 기록](V127_ENGLISH_PROMO_RATING_2026-09-14.md)에 있다.

## 4. 사용자 확정 방향

최신 UI·UX V2 요청(2026-09-12)은 이전 외형만 변경/현재 레이아웃 유지 제한을 대체한다. 아래의 과거 출시 지시는 출시 이력이며, 사용자의 계속 지시에 따라 U0~U3 보완과 U4/U5 구현·관련 직접 검사까지 이어갔다. 과거의 전체/8인 검수·출시 지시는 현재 실행 범위가 아니다.

1. 제품 매력 우선순위: `전술 지휘 쾌감 → 몬스터 애착 → 행정·상황 코미디`
2. 유효 명령은 최대 0.3초 안에 반응하고 지속시간 동안 평상시 AI보다 우선한다.
3. 수행 불가 시 대상 근처 이펙트와 비모달 소형 알림으로 `거부 이유 + 가능한 해결 행동`을 표시한다.
4. AI는 역할에 맞게 영리하되 독단적이지 않은 `예측 가능한 유능함`을 지향한다.
5. 기준 사용자는 전략게임 초보자이며 숙련 깊이는 별도 보조 기준으로 본다.
6. 한 화면 한 목적, 상시 핵심 행동 최대 3개, 중요 행동 2단계 이내를 지향한다.
7. 핵심 몬스터는 짧고 자주 반응하는 공동 주연이며 시스템 설명은 UI와 바티가 담당한다.
8. 마왕은 가벼운 허당미를 유지하되 후반 결정적 순간에는 신뢰받는 지휘관으로 성숙한다.
9. 기본 분위기는 계속 가볍게 유지하며, 마왕의 후반 성숙 장면만 진지함을 강화한다.
10. 미술은 실제 게임 크기에서 깨끗한 스타일라이즈드 2D를 우선하고 자글거림·계단·이동 중 shimmer를 결함으로 본다.
11. Windows PC가 품질 합격 기준이며 Web·모바일 등은 테스트 범위다.
12. 검수 대상은 타이틀부터 DAY 30까지의 전체 출시본이며, 실행 순서는 `핵심 전투·UI → 대사·그래픽 → 전체 캠페인`으로 나눈다.
13. 블라인드 검수단은 전략게임 초보 3명, 디자인 관심 게이머 2명, 스토리 관심 게이머 2명, 전략게임 숙련자 1명으로 구성한다.
14. 오디오·효과음·믹스를 검수 범위에 포함한다.
15. 검수 뒤 수정본의 목표 버전은 `v1.2.6`이며 기존 `v1.2.5` 태그는 보존한다.
16. 각 단계는 `검수 → 수정 → 재검수 통과`를 완료한 뒤에만 다음 단계로 넘어간다.
17. 역할별 AI 에이전트 8명의 단계별 검수·수정·재검수를 근거로 Codex가 `v1.2.6` 완성 판정을 내리고 완성품을 사용자에게 전달한다. 사용자와 지인의 테스트는 그 이후 진행하며, 새 피드백이 오면 별도 후속 개선 주기로 접수한다. 인간 테스트는 이번 완성 판정의 선행 게이트가 아니다.
18. 단계 게이트는 재현 가능한 P1/P2 0건, 독립 검수 8명 중 6명 이상 통과, 디자인 또는 스토리 담당 2명의 동일 핵심 결함 지적 시 보류로 한다. P3는 기록 후 다음 단계 진행이 가능하다.
19. 현재 수정 사항을 공통 런타임과 전체 캠페인 회귀에 적용해 `v1.2.6` 정식판으로 승격하고 `main`에 반영한다.
20. 정식 엔진은 Godot `4.6.3`으로 고정하고, 이번 출시는 Full·8인 역할 검수 대신 핵심 기능 표적 검수만 거쳐 `main`·`v1.2.6` 태그·Release로 등록한다. 이 최신 지시는 이번 출시의 4.5.2·Full 선행 요구를 대체한다.

## 5. 범위 경계와 교정 사항

- 이번 버전 오인의 직접 원인은 루트 안내가 `게임소스/`를 현재 구현 진입점으로 고정하고, 그 폴더의 과거 v20 브랜치 `CURRENT.md`가 자신을 단일 진입점으로 표시한 데 있다. 폴더명 대신 Git branch·HEAD·`main`·`origin/main`과 권위 문서 쌍을 확인하도록 루트·main·과거 작업트리 안내를 교정했다.
- 기존 `release/v2.0`과 `codex/v20-*`는 과거 DAY 1~5 실험·검증 참고선이다.
- 해당 브랜치의 UI·명령·AI 구현이나 `CURRENT.md`를 현재 제품으로 간주하지 않으며, 커밋 범위를 1.2.6에 그대로 이식하지 않는다.
- 이번 검수는 2.0 제품 개발 계획이 아니다. v20에서 얻은 아이디어는 비교 근거로만 사용하고 v1.2.5 기반의 1.2.6 런타임에서 다시 구현·확인했다.
- 목표 버전은 `1.2.6`으로 확정됐고 기존 `v1.2.5` 태그와 Release는 불변으로 보존한다.
- `INT-20260820-020`: Godot 4.6.3 정식 기준과 최소 표적 검수 출시가 `USER_CONFIRMED`됐으며, 이번 출시에 한해 과거 4.5.2 고정과 Full·8인 선행 게이트는 `SUPERSEDED`다.

## 6. 다음 작업 순서

- 간체제품최종검수는 [ZH_CN_RELEASE_FINAL_2026-10-07.md](ZH_CN_RELEASE_FINAL_2026-10-07.md), 최신담당이관은 [ZH_CN_STEAM_TRANSFER_2026-10-07.md](ZH_CN_STEAM_TRANSFER_2026-10-07.md)와작업트리루트 handoff.txt를따른다. 사용자가기존실행가능세션에전달하며본세션은Steam접근추가시도를하지않는다. 후속세션은실제currentdefault/readiness·rollback을읽고정식provenance요건처리후6종SteamContent만업로드·검증·default적용하고실제Build/Manifest를보고한다. 업데이트자체는승인됐으나새SemVer/실제SHA/tag는미발급;기존승인v1.2.9/태그/바이너리를보존하고ReleaseApp/가격/계약/권한은별도범위다.

0. [1.2.9 반영 완료 기록](V129_STEAM_REVIEW_FIX_2026-09-22.md)10절이 빌드 반영 결과다. 버전 승인은 받았으며 PR104/main·v1.2.9·Steam default25450324·재심사 접수까지 완료했다. 버전 승인을 다시 요청하거나 기존25423797로 되돌리지 않는다. 최신 현황은 [9월30일 게임 빌드 승인 기록](V129_BUILD_APPROVAL_2026-09-30.md)이며 출시 일정을 바꾸지 않고 최초 공개2주 대기와 최종 출시 절차를 처리한다.


1. [한국 출시 후속 기록](V128_KOREA_RELEASE_2026-09-21.md)과 [상점 마무리 세션](V128_STEAM_STORE_POLISH_2026-09-21.md)을 기준으로 이어간다. 게임위 원본 확인은 완료됐으므로 이전 유통통보 미확인 기록을 현재 상태로 사용하지 않는다. 한국 등급 안내는 상점 본문에 저장됐고 사용자가 별도 KGRB 12 등록까지 완료한 것을 확인했다. Cloud 정확한 경로6개도 개발자 테스트 모드로 게시했다. 지원 문의는 사용자 지시대로 초안만 보관한다. 기본1.2.9 활성화·전체 영어화·한영 소개·대표/라이브러리 이미지 업로드·갤러리 정리는 완료됐으므로 반복하지 않는다.
2. 상점 심사 승인·공개와 게임 빌드 승인 메일 확인을 완료했다. 컨트롤러·Remote Play 안내 때문에 추가 심사 제출이나 출시 일정 변경을 하지 않는다. 9월30일 로그인 복구 후 관리 화면의 양쪽Approved for release를 대조 완료했다.
3. 사용자는 무조건 최대한 빠른 출시를 지시했다. 9월30일 Steam에서 다시 확인한 최단일2026년10월8일을 기준으로 기존 일정과 출시 버튼 활성 여부를 확인한다. 빌드 승인 메일은 확인됐고9월30일 사용자 지시는 출시 일정 유지다. 기존 내부 예정일9월28일은 자동 출시나 출시 차단 조건이 아니다. 자동 출시 예약/정기 확인 작업은 아직 설정하지 않았으며 출시 가능해지면 Release App 절차를 실행해야 한다. 공개 영어 제목과 Coming Soon 표시는 확인 완료다.
4. Steam 실설치·실행·삭제 및 두PC Cloud 업로드/다운로드를 검증한다. 현재 도구는 브라우저 제어만 지원해 Steam 네이티브 클라이언트 조작은 수행하지 못했다. 두PC 검증 후 Cloud 개발자 테스트 제한을 해제·게시하고 상점 지원 기능을 켠다. 필요한 사양 확인, Valve 심사·공개 대기 요건 충족 후 사용자 지시에 따라 출시를 진행한다. 기존 태그·Release 파일은 보존하며 가격·할인·광고비는 임의로 변경하지 않는다.
5. 주 에이전트가 직접 수행한다. 서브에이전트·전체 캠페인·8인 검수를 자동 실행하지 않는다.
## 2026-10-12 actual skill completion — Group 1 checkpoint, continuing

[최신 승인·기술별 실행 명세와 다음 묶음](SKILL_COMPLETION_SPEC_2026-10-12.md). 사용자 ‘이름에 맞게 스킬구현하고 컷신도 만들자’로 앞선5설계보류/DLC후보 경계를 재승인. codex/basic-support-skill-recovery, product5f8554f3df4e63dc413f2f24de311041d4aa2102. 실제 문턱 거미줄4고유통과/화염제거, 포포 실제 보행 전달 후5초효과, 모리 현재왕관 치유배율, 푸딩 실제HP변화별첫40%방호 연결. GUI253/0·기존연결126/0·continuity89/0·DAY2선택headless61/0·editor0. 독립지적3건(억제치유배율/동일프레임방호/발사고정경로) 수정. 개발export/packed검증과남은메아리·왕관액티브·계승·passive/mastery정상경로 계속. 실제상층연결은 별도 범위 질문 대기; 그림/층라벨만을다층성공으로세지않음. 성장코드미착수. 개인698파일/이전aab·979빌드 보존, 원격Git·Steam·홍보없음. 사람OS/자연해금/재미·실제설치노출/두PC Cloud NOT_RUN. 전체기능완료 보고아님.

## 2026-10-12 actual skill completion — Mori royal support verified, continuing

[왕관모리실제우산·성찬연결](ROYAL_MORI_RECOVERY_2026-10-12.md). Product6869de87b9acb0684da935b9310380652282cb06 / codex/royal-support-skill-recovery. 실제전체정화·5초3/s재생·한명fatal직전HP1한번·종료후.85회복6초, 발신모리과회복50%/maxHP35%cap·독립TTL5초방호·실제소모와기여, 현재왕관컷신/자동·수동·사용표시 연결. 새재생크기·TTL·종료정책은명시NEW_DESIGN. GUI119/0, 기본지원회귀253/0·합동70/0·continuity89/0·editor/export0·실제PCK15/0·격리EXE180exit0, 독립읽기TARGETED_PASS. source/recipientqueued·즉시억제·단독skillseal·일반retaliation오인 수정, 실제HP1/life와overkill원피해분리. 현재1F실전,metadata가진짜2F증거아님. 정상영입/mastery·왕관body스탯억제/복귀와핀maxmana/저항의미후속, 남은5액티브·젤계승·passive/정상해금과성장계속. 새모리검토패키지분리, 이전5f/979/aab·개인698보존. DKChrome도구시작오류로실제Steamworks현재읽기NOT_RUN,과거parent보고와분리. Steam·원격Git·홍보없음.

## 2026-10-18 V130R 출시 감사 — 출시 불가 / 부분 검수

- [요청 인계](V130R_RELEASE_AUDIT_2026-10-17.md), [상세 보고서](../../_mockup/release_audit_v130/RELEASE_AUDIT.md). 제품 기준 a61404b8, 브랜치 codex/v130r-defense-layout. 제품 수정0·로컬 보고서 커밋만.
- 고정 시드3회 완주0: 2회 DAY3 전투 대사 종료 시 옛 HUD/해제 sprite 오류, 1회 DAY1 2연패. 성장·칙령/원정/전선/의회 연결 우회와 지도 번역 잔여도 출시 차단 목록에 기록.
- Windows export 생성·Steam DLL2종·EXE 타이틀/메뉴 확인. 사용자가 Esc로 Computer Use 중단; EXE 새 게임·전투·저장·정상 종료는 미검수. 이후 UI 제어 재개 없음.
- 저장3형식 사본 진행, 3언어18화면, E/D/C 실제1080p 측정, 데이터/오류/인계23문서 조사. 제품703·개인 원본5·시험 원본5 해시 불변. 미도달 DAY4~30·최소 사양·Steam 실계정·추가 표시 검수는 미완료.
- 다음: 헤드의 차단 수정 범위 결정 후 재검수. push·main·태그·Steam 미실행. 이번 결과는 PASS/TARGETED_PASS가 아닌 FAIL이며 출시 승인 아님.


---

## Historical main-only 1.3.0 provenance recovery (preserved verbatim)

The following records describe the historical PR #110 recovery, not the active 1.3.3 state. The associated PR #111/main-only files are retained by the merge.

## 2026-10-20 PR #110 ?? ???Step7 ?? / ??6?? PASS ? ?? push/?? ??

[?? ?? ??](V130_PR110_MERGE_2026-10-20.md), [?? ?? ?? ??](V130_PR110_MERGE_FILES_2026-10-20.csv). ??? ???? Step7 ?? PNG2?? ??? SOURCE.md? ?? ????? ????. ??2?? ?? v1.3.0/f048a2b2? Git ??? ???? SHA-256? ??? ????. ????? ?? ?? ??, ?? ?? ??? Step8 ??. ??491+30? ?? ?? PASS, ??22?? ??53? ???? ??6?? ?? ??? ????. ?? ??? ??4??? ??? _mockup? ?? ??10?? ?? ??? ??? ??? ????? ?? ?? CSV? ????. ???????????tools/ci?.github?????? ??0, Godot ??0. ?? workflow6??? PR/push ?? ?? ?? PASS(4246??/315???552??/3??). ?? push?PR ????? ????? merge commit??? main update-ref? ????. ?? PARTIAL ??? ?? ??? ???? ?? ???? Step7 ?? ??? ????.

---

## 2026-10-20 PR #110 원본 30개 SHA-256 복원 / PARTIAL · Step7 결정 필요

[복원 결과와 Step7 정책 판단](V130_PR110_SHA_RECOVERY_2026-10-20.md), [30개 전체 경로·해시 명세](V130_PR110_SHA_RECOVERED_FILES_2026-10-20.csv). 지정 Desktop `_mockup/monsters_v130r`에서 초상 원본 30/30개를 인계 표 SHA-256과 정확히 대조해 각 SOURCE 폴더에 원래 파일명으로 복원했다(52,377,109 bytes). 미발견 0개. 이전 복원 491개도 CSV 해시와 전부 일치해 보존됐다. 기존 SOURCE.md는 변경하지 않았다.

Step7 역사적 원본만 있는 SOURCE.md는 현재 검사기의 필수 런타임 필드를 사실대로 채울 수 없다. 두 PNG는 이미 `f048a2b2`와 유지할 `v1.3.0` 태그에 포함돼 있어 스테이징 제외만으로 해결되지 않는다. 새 삭제 커밋의 최종 D 상태는 매핑 대상에서 빠지지만 원본 보존·역사 기록 정합 판단이 필요하며, 태그의 원본은 그대로 남는다. 사용자 지시대로 제외 가능 여부만 확인했고 삭제·이동·허위 런타임·중복 소유는 추가하지 않았다.

정책 재실행은 Step7 generated_atlas.png 미매핑으로 FAIL/exit1(445행). Step7 미해결로 커밋·push·PR 수정·원격 검사 대기·머지·main update-ref 없음. 런타임·코드·데이터·tools/ci·.github·보호 규칙·태그 변경 및 Godot 실행 없음. HEAD/로컬 main/태그 대상 `f048a2b2`, 원격 main `0ac9fdc7` 유지. 다음은 Step7 원본 보존/제외 방식 결정 후 출처 경로 정합과 workflow 전체 검증이다. 이전 기록은 아래에 보존한다.

---

## 2026-10-20 PR #110 ?? ?? / PARTIAL ? ?? ?? ?? ??

[?? ???57????? ??30???? ??](V130_PR110_RESTORE_2026-10-20.md), [???491?? ??](V130_PR110_RESTORED_FILES_2026-10-20.csv). d8648efc?? ?? ??57???491??(252,377,941blob bytes, PNG198??SOURCE.md41?)? ????. ??7??? ??? ? quarter/Step8 ?? ? crumpled_map ??? ????. ?? ?? ?? Git ???PNG???? ???? ?? ??SOURCE? ????? ??? ????. ??0141t/0141u?11??? ??? ????.

**d8648efc? ??? ??? ?? ??? ??? ???? ???.** ??2696?????/2316??blob? SHA-256(LFS????oid) ???? ?? ??50?? ??? ??30?? ?????. ?? ??? ???? ? ?? ???, ?????? PNG? ??. final4?? raw?mockup?? ??SOURCE???? ???? ????. Step7????/????2????Step8??????????????. ??????+?????? ?? ?? ??? ??????????????????. ?????????????????.

??6?? ?5?PASS(13/11Python tests???????????12?????Steam SETUP_PASS/???????15), repository-policy FAIL/exit1/445?(Step7 generated_atlas.png ????). ????????????????????????. ?????????data/?tools/ci?.github????????0, Godot????. ??PASS???????commit/push/PR????/merge/main update-ref0. v1.3.0?HEAD???main?f048a2b2, origin/main?0ac9fdc7 ??. ??: ???????30??????????????????????. ??????????????.

---

## 2026-10-20 PR #110 출처 144개 증거 분류 / PARTIAL · 머지 중단

[0141t 후속: 전체144개 분류·추가 커밋·해시·출처 소유 문서](V130_PR110_PROVENANCE_2026-10-20.md). (a) 현재 원본·정확한 프롬프트 보존2개, (b) 정책용 원본·프롬프트 미반입142개, (c) 비생성물 정책 예외0개다. (b)142개는 모두 d8648efc의 동일 경로 blob 및 import_provenance.json의 SHA-256과 일치하며 역사적 SOURCE.md도 각각 하나 확인했다. 출처가 전혀 불명하거나 외부 원본이 소실됐다는 뜻이 아니다. 해당 정책용 원본·출처34폴더가 현재 출시 브랜치에 미반입돼 있다.

(a) 꼬깃 원본2개만 사실 근거로 SOURCE.md에 기록했다. 미채택/대체된 역사 자료라 현재 런타임의 원본으로 선언하지 않았다. 현행 정책은 원본만 기록한 SOURCE.md를 허용하지 않아 이2개도 정책 해결 완료가 아니다. 이미지 변경 금지 범위에서 원본을 추가하거나 런타임 소유권을 중복 선언하지 않았다. 최종 로컬 repository-policy는 exit1/445행으로 원래 generated_atlas.png 매핑 누락에서 실패했다(새 미추적 문서는 공식 후보 목록 밖). 144행·144해시·142개 원본 blob/목록 대조와 문서 변경 범위 검사는 PASS다. 따라서 커밋·push·PR 본문 갱신·원격 검사 대기·머지·main 갱신 없이 중단한다. HEAD/main/불변v1.3.0은 f048a2b2, fetch 후 origin/main은 0ac9fdc7 유지. 초기9파일 보존 + 새 문서2파일, 총11파일 미커밋. Godot·이미지·코드·데이터·tools/ci·.github·보호 변경0. 다음: 헤드가 원본 반입 및 역사적 원본의 보관 구조를 사용자와 결정한다. 아래는 이전 세션 기록이다.

---

## 2026-10-20 PR #110 GitHub main 반영 / PARTIAL · 출처 매핑 누락으로 중단

[PR #110 정책 검사·미매핑144개·후속 결정](V130_PR110_POLICY_2026-10-20.md). 0141r 후속으로 SOURCE.md6파일의 메타데이터14줄 형식만 정정했다(v 접두사·목록 표기). 지정6개 검사를 모두 실행했으며 repository-policy는 `assets/source/imagegen/v130r_step7_crumpled_map/generated_atlas.png`의 SOURCE.md 매핑 누락으로 FAIL, 나머지5개는 exit0(13/11 Python tests, 카탈로그, 정책12시나리오, Steam SETUP_PASS/외부미완료15)이다. 같은 정책 기준의 별도 대조에서 미매핑144개를 목록화했다. 사용자 지시 “형식 외 문제가 나오면 중단·보고”에 따라 출처 관계를 임의로 추가하지 않고 커밋·push·gh pr edit·머지·main 갱신 전에 중단했다.

기존 제품 검증은 e70e04c2의 역사적 TARGETED_PASS이며 이번 메타데이터 변경 head의 승인이 아니다. SOURCE.md를 커밋하면 검증 SHA 이후 docs/handoff/만 허용하는 정책에도 걸리므로, 출처 정합 범위와 변경/검증 후 인계 커밋 분리 여부를 헤드가 결정해야 한다. 로컬 HEAD/main/불변 v1.3.0 태그 대상 f048a2b2, origin/main 0ac9fdc7 유지. 미커밋9파일(인계3·SOURCE.md6), 이미지·코드·데이터·정책·workflow·보호 변경0, Godot/게임 실행0. Steam 배포·0135/0140 후속 개발·전체 검수는 이번 범위가 아니다. 아래 기록은 과거 세션 이력이다.

---
