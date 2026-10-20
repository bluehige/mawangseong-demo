# V131 전투 타격감 진단·시제품 — 0140 / 2026-10-20

목표: 1.3.1 최우선 단계0. **사용자 확인 대기**. 다음0141~0145·밸런스0135·난이도0136·출시0137은 실행하지 않는다.

## 1. 기준과 진단 방법

- `codex/v131`, 작업트리 `C:/Users/blueh/Documents/Codex/2026-10-11/task-2/mawangseong-v131`.
- 지정 기준 `codex/v130-final` / `f048a2b2c870b30c878d56ffab7061e1bb0cd9e5`에서 새 작업트리·브랜치 생성. 로컬 main 없음, origin/main은 `0ac9fdc7f1a5f3d2e8cc23ca2ec771873094c53b`. 원격 조회/fetch 없이 최신 권위 미확정, 사용자 명시 기준을 따른다.
- 먼저 읽은 계획: `C:/Users/blueh/Desktop/진행중인프로젝트/_orchestra/plans/V131_COMBAT_FEEL_PLAN.md`.
- `V131CombatFeelAudit.gd`로 런타임 병합 후 **몬스터24종·적33종=57종**의 실제 SpriteFrames를 조회했다. 몬스터는 `data/v130r/upkeep.json` 모집 대상, 적은 `DataRegistry.enemies` 전부다. 별도 실제 ID인 roman/의회 로만/셀렌2종/의회 챔피언을 합치지 않았다.
- 아래는 **기본 공격**의 계약이다. 전용 스킬·특수 행동은 별도 경로를 사용한다. 고브·탐험가만 시트에서 세 번째 타격 포즈를 직접 확인했다. 나머지는 타격 프레임 메타데이터가 없어 미지정/미판독으로 기록하며, 57종 그림을 전수 열람했다고 주장하지 않는다.
- [상세 전수 CSV](V131_COMBAT_FEEL_AUDIT_2026-10-20.csv), 로컬 원시 결과 `tmp/v131_feel/audit-rows.json`.

## 2. 핵심 진단과 호출 경로

| 요소 | 실제 변경 전 동작 | 무게감이 약해지는 원인 |
|---|---|---|
| 공격 | 모든 기본 공격4프레임/10fps=400ms, 행동타이머420ms. 몬스터24종은 SE/NE 각각4프레임 | 근접 피해는 F1 시작 즉시. 고브·탐험가 타격 포즈 F3는200ms부터여서200ms 어긋남 |
| 앞내딛기 | `Unit._apply_visual_pose`에 예비0~24%/전진24~52%/복귀52~100%, -3.5→11px가 이미 있음. 정점218.4ms | 계획서 추정과 달리 예비·전진·후딜 자체는 구현됨. 판정·소리보다 뒤에 오며 Approved 크기 정규화·지상 y 제한으로 더 약해짐 |
| 피격 R |180ms, 방향9px,가로+8%/세로-8%,색(1.45,1.15,1.15). 전용 피격 시트 없음 | 흰색 실루엣이 아닌 약한 색 변화. 히트스톱 없음. Approved 크기 정규화도 변형을 줄임 |
| 기본 VFX S/I |근접 slash4프레임18fps/수명100ms, 투사체 impact4프레임16fps/수명160ms. 기존 GPT 래스터 연결됨 | 계획의 VFX0 추정은 틀림. 전체 길이222/250ms보다 빨리 제거되어 마지막 프레임까지 못 보여줌 |
| 사운드 A |접촉 콜백에서 무기군3변형+재질1층. down/critical은 재질 대신 결과층. pitch .94~1.07,공격55ms/재질45ms 간격 제한 | 피해·숫자·피격·소리는 동시지만 그 시점이 F1. 새 종 다수가 기본 blade/body로 분류됨 |
| 숫자 |`ApprovedBattleController.spawn_damage_number`:22px/600ms/30px상승·투명화,피해색2개 | 확장된 공용 CombatDamagePresentation 대신 단순 지도 어댑터. 팝/강타·막힘 구분 없음 |
| 사망 D |모두 down2프레임/7fps=285.7ms 비반복,이동종료·이름표숨김. Unit.modulate 어둡게 설정 | 쓰러짐은 존재하지만 별도 소멸/먼지·연기/fade 없음. 재부모화된 map_visual에 Unit 색이 그대로 전파된다고 단정하지 않음 |
| 흔들림 |강타/피해30+/처치에서 inherited camera_kick 호출,100ms제한,reduce면생략 | 구 combat_camera 경로이며 지도 view.set_camera와 별개. 이번 일반타 시제품 신규 흔들림0 |

1. `ApprovedPlacementView._physics_process → ApprovedBattleController.physics_process → try_attack → CombatSceneController._perform_standard_attack`.
2. `DamageService.compute`와 기존 지시/시설/개인 배율 계산 → 기존 cooldown 값 설정 → `Unit.play_attack`.
3. 기준 근접은 같은 호출에서 `target.receive_damage → _record_damage_contribution → _complete_melee_hit → _apply_combat_hit_feedback → _show_combat_hit_feedback`.
4. 이 콜백이 `Unit.play_hit`, `_spawn_contact_damage_number → ApprovedBattleController.spawn_damage_number`, `_play_contact_attack_sfx → CombatAudioProfile.attack_family/attack_event_for_family`, `impact_material/impact_event`, `spawn_slash`를 실행한다.
5. 핀 기본 투사체: `spawn_projectile → 120ms 이동 → _resolve_typed_projectile_contact → _resolve_projectile_damage → _complete_projectile_hit`. 도착과 피해/소리는 동기지만 발사 포즈와의 동기는 별개다.
6. `scripts/audio/CombatAudioProfile.gd`는 매핑 담당. 실제 재생은 `CombatSceneController._play_profile_event → AudioDirector.play_event → AudioVoiceAllocator`. 기존 발음 할당·간격·피치 변화를 재사용하며 새 음원0.

## 3. 몬스터24종 — 변경 전 전수표

F는1부터 센다. R/A/S/I/D는 위 공통 실제 동작. A의 앞은 무기군3변형, 뒤는 재질층이며 치명/사망은 결과층으로 바뀐다. 표의 사망 D는 모두2프레임/285.7ms다.

| ID · 이름 | 공격 SE/NE · 시트/행동길이 | 피해 / 그림 타격 | 피격 | 공격/피격 음향 | VFX | 사망 |
|---|---|---|---|---|---|---|
| `armored_beetle` · 톡톡 | 4/4 · 400/420ms | F1(0ms) / 미지정·미판독 | R | A blunt_shield/metal | S | D |
| `bat_courier` · 포포 | 4/4 · 400/420ms | F1(0ms) / 미지정·미판독 | R | A blade/body | S | D |
| `bridge_troll` · 벙벙 | 4/4 · 400/420ms | F1(0ms) / 미지정·미판독 | R | A blade/body | S | D |
| `candle_wisp` · 녹녹 | 4/4 · 400/420ms | F1(0ms) / 미지정·미판독 | R | A blade/body | S | D |
| `crumpled_map` · 꼬깃 | 4/4 · 400/420ms | F1(0ms) / 미지정·미판독 | R | A blade/body | S | D |
| `curse_doll` · 누비 | 4/4 · 400/420ms | F1(0ms) / 미지정·미판독 | R | A blade/body | S | D |
| `ghost_housemaid` · 베베 | 4/4 · 400/420ms | F1(0ms) / 미지정·미판독 | R | A blade/body | S | D |
| `glue_snail` · 느릿 | 4/4 · 400/420ms | F1(0ms) / 미지정·미판독 | R | A blade/body | S | D |
| `goblin` · 고블린 | 4/4 · 400/420ms | F1(0ms) / F3(200ms) | R | A blade/body | S | D |
| `graveyard_hound` · 코코 | 4/4 · 400/420ms | F1(0ms) / 미지정·미판독 | R | A claw_bite/body | S | D |
| `hollow_armor` · 텅텅 | 4/4 · 400/420ms | F1(0ms) / 미지정·미판독 | R | A blade/body | S | D |
| `imp` · 임프 | 4/4 · 400/420ms | 도착120ms / 미지정·미판독 | R | A fire_magic/body | I+fireball | D |
| `kobold_scout` · 로로 | 4/4 · 400/420ms | F1(0ms) / 미지정·미판독 | R | A claw_bite/body | S | D |
| `mimic_porter` · 미미 | 4/4 · 400/420ms | F1(0ms) / 미지정·미판독 | R | A blunt_shield/body | S | D |
| `mole_digger` · 파파 | 4/4 · 400/420ms | F1(0ms) / 미지정·미판독 | R | A blade/body | S | D |
| `moon_tracker` · 루미 | 4/4 · 400/420ms | F1(0ms) / 미지정·미판독 | R | A claw_bite/body | S | D |
| `rat_union` · 찍찍단 | 4/4 · 400/420ms | F1(0ms) / 미지정·미판독 | R | A blade/body | S | D |
| `river_frog` · 퐁당 | 4/4 · 400/420ms | F1(0ms) / 미지정·미판독 | R | A blade/body | S | D |
| `slime` · 슬라임 | 4/4 · 400/420ms | F1(0ms) / 미지정·미판독 | R | A blunt_shield/body | S | D |
| `spider_tailor` · 실키 | 4/4 · 400/420ms | F1(0ms) / 미지정·미판독 | R | A blade/body | S | D |
| `spore_healer` · 모리 | 4/4 · 400/420ms | F1(0ms) / 미지정·미판독 | R | A claw_bite/body | S | D |
| `stone_sentinel` · 돌콩 | 4/4 · 400/420ms | F1(0ms) / 미지정·미판독 | R | A blunt_shield/stone | S | D |
| `under_bed_shadow` · 쉿 | 4/4 · 400/420ms | F1(0ms) / 미지정·미판독 | R | A blade/body | S | D |
| `war_drummer` · 두둠 | 4/4 · 400/420ms | F1(0ms) / 미지정·미판독 | R | A blunt_shield/body | S | D |

## 4. 적33종 — 변경 전 전수표

일반 모험가 시제품으로 `explorer`(탐험가)를 선택했다. 모든 적 기본 공격 시트4프레임/400ms·행동타이머420ms. 전용 특수 행동·스킬까지 같은 타격 시점이라고 판정한 표가 아니다.

| ID · 이름 | 공격 · 시트/행동길이 | 피해 / 그림 타격 | 피격 | 공격/피격 음향 | VFX | 사망 |
|---|---|---|---|---|---|---|
| `anti_magic_archer` · 파마 궁수 | 4 · 400/420ms | F1(0ms) / 미지정·미판독 | R | A blade/body | S | D |
| `bounty_tracker` · 현상금 추적자 | 4 · 400/420ms | F1(0ms) / 미지정·미판독 | R | A blade/body | S | D |
| `bronze_automaton` · 청동 자동병 | 4 · 400/420ms | F1(0ms) / 미지정·미판독 | R | A blunt_shield/metal | S | D |
| `choir_exorcist` · 성가 퇴마사 | 4 · 400/420ms | F1(0ms) / 미지정·미판독 | R | A blade/body | S | D |
| `coal_spark` · 숯불 정령 | 4 · 400/420ms | F1(0ms) / 미지정·미판독 | R | A blade/body | S | D |
| `combat_alchemist` · 전투 연금술사 | 4 · 400/420ms | F1(0ms) / 미지정·미판독 | R | A blade/body | S | D |
| `dusk_courier` · 황혼 전령 | 4 · 400/420ms | F1(0ms) / 미지정·미판독 | R | A blade/body | S | D |
| `engineer` · 왕국 공병 | 4 · 400/420ms | F1(0ms) / 미지정·미판독 | R | A blunt_shield/metal | S | D |
| `explorer` · 탐험가 | 4 · 400/420ms | F1(0ms) / F3(200ms) | R | A blade/body | S | D |
| `guild_commissioner_roman` · 길드 총감사관 로만 | 4 · 400/420ms | F1(0ms) / 미지정·미판독 | R | A blade/body | S | D |
| `investigator` · 왕국 조사관 | 4 · 400/420ms | F1(0ms) / 미지정·미판독 | R | A blade/body | S | D |
| `ledger_binder` · 장부 구속술사 | 4 · 400/420ms | F1(0ms) / 미지정·미판독 | R | A blade/body | S | D |
| `monster_binder` · 마물 구속병 | 4 · 400/420ms | F1(0ms) / 미지정·미판독 | R | A blade/body | S | D |
| `official_hero_leon` · 정식 용사 레온 | 4 · 400/420ms | F1(0ms) / 미지정·미판독 | R | A blade/metal | S | D |
| `official_paladin_selen` · 정식 성기사 셀렌 | 4 · 400/420ms | F1(0ms) / 미지정·미판독 | R | A blade/body | S | D |
| `reliquary_guard` · 성물 수호기사 | 4 · 400/420ms | F1(0ms) / 미지정·미판독 | R | A blade/body | S | D |
| `rival_brassa_council_champion` · 철종 공방마왕 브라사 | 4 · 400/420ms | F1(0ms) / 미지정·미판독 | R | A blade/body | S | D |
| `rival_mirella_council_champion` · 안개정원 마왕 미렐라 | 4 · 400/420ms | F1(0ms) / 미지정·미판독 | R | A blade/body | S | D |
| `rival_vesper_council_champion` · 야간우편 마왕 베스퍼 | 4 · 400/420ms | F1(0ms) / 미지정·미판독 | R | A blade/body | S | D |
| `roman` · 길드 조사대장 로만 | 4 · 400/420ms | F1(0ms) / 미지정·미판독 | R | A blade/body | S | D |
| `root_tender` · 뿌리 정원사 | 4 · 400/420ms | F1(0ms) / 미지정·미판독 | R | A blade/body | S | D |
| `royal_field_medic` · 왕실 야전의무관 | 4 · 400/420ms | F1(0ms) / 미지정·미판독 | R | A blade/body | S | D |
| `royal_scout` · 왕실 정찰병 | 4 · 400/420ms | F1(0ms) / 미지정·미판독 | R | A blade/body | S | D |
| `royal_strategist_evelyn` · 왕실 전략가 에블린 | 4 · 400/420ms | F1(0ms) / 미지정·미판독 | R | A blade/body | S | D |
| `seal_chainbearer` · 봉인 사슬병 | 4 · 400/420ms | F1(0ms) / 미지정·미판독 | R | A blade/body | S | D |
| `selen_trainee_paladin` · 성기사 견습 셀렌 | 4 · 400/420ms | F1(0ms) / 미지정·미판독 | R | A blade/metal | S | D |
| `shadow_duelist` · 그림자 결투사 | 4 · 400/420ms | F1(0ms) / 미지정·미판독 | R | A blade/body | S | D |
| `shieldbearer` · 왕국 방패병 | 4 · 400/420ms | F1(0ms) / 미지정·미판독 | R | A blunt_shield/metal | S | D |
| `spore_doll` · 포자 인형 | 4 · 400/420ms | F1(0ms) / 미지정·미판독 | R | A blade/body | S | D |
| `supply_raider` · 보급 약탈병 | 4 · 400/420ms | F1(0ms) / 미지정·미판독 | R | A blade/body | S | D |
| `thief` · 도둑 | 4 · 400/420ms | F1(0ms) / 미지정·미판독 | R | A blade/body | S | D |
| `trainee_hero` · 수련생 용사 | 4 · 400/420ms | F1(0ms) / 미지정·미판독 | R | A blade/metal | S | D |
| `ward_breaker` · 결계 파쇄병 | 4 · 400/420ms | F1(0ms) / 미지정·미판독 | R | A blunt_shield/metal | S | D |

## 5. 참고작과 제안 사양

[Legend of Keepers 공식 Steam](https://store.steampowered.com/app/978520/Legend_of_Keepers_Career_of_a_Dungeon_Manager/), [Kingdom Rush 제작사](https://www.ironhidegames.com/Games/kingdom-rush), [Dungeon Maker 제작사 등록 페이지](https://play.google.com/store/apps/details?id=com.GameCoaster.DungeonMaker&hl=en).

이 링크는 공식 소개·스토어이며 프레임별 내부 수치 자료가 아니다. 아래는 **마왕성에 제안하는 수치**로 참고작에서 역추출한 값이 아니다. 방향은 명확한 예비·접촉·회복(Legend of Keepers 참고 제안), 작은 몸체의 짧고 선명한 접촉 신호(Kingdom Rush 참고 제안), 밀집 전투의 가독성(Dungeon Maker 참고 제안)이다. 세 게임의 실제 히트스톱/음향층 수는 측정하지 않았다.

| 요소 | 일반타 제안·이번 시제품 | 강타·차기 제안 | 조건/제한 |
|---|---|---|---|
| 공격 |F1 0~80ms/F2 80~160ms 예비→F3 160~260ms 타격→F4 260~420ms 회복 |큰 무기 예비200~280ms/후딜200~320ms |고브↔탐험가 기본 공격만,기존 공격력·방어·판정 계산·공격주기 값 유지 |
| 히트스톱 |70ms 실제 시간,양쪽만 |80~90ms |전역 time_scale 변경0,일시정지 중 진행0. 고속에서도 정지 길이 유지 |
| 흰색 번쩍임 |45ms,GPT 흰색 래스터 실루엣 |60ms 이하 |셰이더/필터/코드 그림0,reduce면숨김. 모든 포즈·NE 정밀 마스크는 차기 자산 단계 |
| 찌그러짐 |180ms 가로+16%/세로-16%→복귀 |+20%/-18%·220ms |reduce면±7%,표시만 변형 |
| 앞내딛기 |예비 -3px→접촉+10px→420ms복귀 |근접12px/원거리4px반동 |visual_body만 이동 |
| 밀림 |7px→180ms복귀 |10px→220ms |충돌/길찾기 위치 불변 |
| 흔들림 |일반타 새 흔들림0 |강타2px/80ms,스킬3px/100ms,옥좌4px/120ms |특수접촉만,reduce면0,100ms제한. 이번 신규 구현 제외 |
| 숫자 팝 |26px,72%→128%(65ms)→100%(85ms),좌우14px분산/32px상승/약590ms |강타32px/막힘18px/회복22px |실제 피해 숫자. 전역 분류는0141 |
| 접촉 VFX |1종4프레임/24fps=166.7ms,셀 표시폭96px(실그림약34~67px) |베기64/둔기72/할퀴기56/마법80px |몸체기준,reduce면65%,기존slash와중복0 |
| 사운드 |기존 blade3변형+body층을 접촉F3에동기,pitch .94~1.07 |전용예비·무게층은0141/0142 |기존 공격55ms/재질45ms 제한재사용,새음원0 |
| 사망 |이번변경0 |다운2~4프레임200~330ms→연기4프레임240ms→소멸180ms |보상판정과분리,0142/0144 |

## 6. 시제품 범위와 검증

`ApprovedBattleController.combat_feel_prototype`와 유닛별 `combat_feel` 플래그를 사용한다. `mon_core_gob`의 goblin과 적 explorer만 켜지며 **둘 다 선택된 기본 근접 접촉**만 강화한다. 다른 종과의 접촉은 기존 즉시 판정이다. `set_combat_feel_prototype(false)`로 진행 중 콜백을 취소하고 기존 표현으로 복귀한다. 새 저장 설정 필드·출시 버전 변경0.

기존 계산은 공격 시작에 수행하고 피해/대상을160ms까지 보관한다. 공격자·대상이 죽거나 대상이 무효가 되면 재지정 없이 취소한다. 기존 사거리 검사는 시작 시점 그대로다. 앞내딛기·밀림은 충돌 좌표를 바꾸지 않는다. 두 몸체의 이동·애니메이션·로컬 타이머만 멈추므로 공격주기 **수치**가 같아도 실제 경과시간/상호 처치 순서는 달라질 수 있다. 밸런스 불변 판정이 아니며0135 관찰점이다.

- `python tools/run_v131_combat_feel.py audit`:57행,오류0.
- `python tools/run_v131_combat_feel.py test`:26검사 PASS. 타격시점/동일피해·쿨다운/중복0/충돌좌표불변/지역70ms/접근성/일시정지/비대상·플래그해제/DAY29.
- [원본·프롬프트·네이티브 알파·미채택 기록](../../assets/source/imagegen/v131_combat_feel/SOURCE.md). 원본과 런타임 PNG는 바이트 동일. 정렬용 알파 경계 계산만 했으며 픽셀 수정·배경 제거·필터0.
- 실제 EXE·FPS·영상·최종 SHA: [세션 인계](V131_COMBAT_FEEL_HANDOFF_2026-10-20.md).

## 7. 남은 제한과 승인 경계

사용자가 무게감·흰색 실루엣 취향을 확인해야 한다. 흰색 오버레이는 두 포즈 참고 실루엣이므로 모든 타격 프레임/NE방향과 정밀 일치하지 않는다. 전체57종의 그림 타격 포즈 판독·전용 스킬/사망 확장·밀집 전투/자연 전투시간 비교·모든 배속/지원효과 조합은 다음 단계다. 전체 회귀·전체 플레이·별도 전체 검수는 NOT_REQUESTED/미실행이다.

**사용자 확인 대기. 헤드는 확인 후0141~ 투입 여부를 결정한다.**
