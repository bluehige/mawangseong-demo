"""Promote the adopted design values to the live catalog without balance tuning."""
import json
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
DESCRIPTIONS = {
'expedition_captain': ('Successful expedition: base gold +12%; surviving companions gain +15% expedition EXP.', '远征成功：基础金币+12%，生还同伴获得15%远征经验。'),
'thousand_tracks': ('Send up to five ordinary enemies along three false paths for 3 seconds.', '引导最多5名普通敌人沿3条假路走3秒。'),
'rescue_lantern': ('Approach wounded allies and mend every 6 seconds.', '靠近受伤伙伴，每6秒施放再生。'),
'shelter_cap': ('Stay at the post and cleanse every 10 seconds.', '留守岗位，每10秒净化。'),
'wall_colossus': ('Root in place, block a safe lane and widen stone pulses while guarding.', '扎根守路，守护期间扩大石脉波范围。'),
'rolling_boulder': ('Roll up to two cells; hit and push each ordinary enemy once.', '滚动最多2格，每名普通敌人仅受击并被推开一次。'),
'marching_maestro': ('Hasten allies; empower their next attack on the fourth beat.', '加快伙伴攻击，第四拍强化下一次普攻。'),
'thunder_drum': ('Push a line of ordinary enemies with a forward thunder beat.', '向前敲出雷鸣节拍，推开一列普通敌人。'),
'full_moon_sniper': ('Focus one marked elite or boss with stronger basic shots.', '锁定一名精英或首领，以更强普攻集中射击。'),
'constellation_guide': ('Mark up to three enemies for the whole team.', '标记最多3名敌人，引导全队攻击。'),
'golden_vault': ('Lure enemies in a wider area and briefly guard yourself.', '扩大诱敌范围，并短暂保护自己。'),
'surprise_box': ('Briefly swallow one ordinary enemy; never isolate bosses.', '短暂吞下一名普通敌人，不隔离首领。'),
'cheese_knights': ('Complete three hits to bind a surviving thief and seize half its carried gold.', '完成三连击后束缚生还盗贼，收缴其一半赃款。'),
'grand_union': ('Lunge half a cell and strike up to five enemies for 60% of the three-hit total.', '跃进半格，攻击最多5名敌人，造成三连击总量的60%。'),
'labyrinth_blueprint': ('Misdirect explorers and two other ordinary enemies for 4 seconds.', '误导探险者及另外2名普通敌人4秒。'),
'paper_crane_flight': ('Carry one chosen ally up to two cells in 0.8 seconds.', '用0.8秒运送一名选定伙伴，最远2格。'),
'pond_king': ('Bind waterside enemies for 2.5 seconds; bosses receive only a mild slow.', '束缚水边敌人2.5秒，首领仅受到轻微减速。'),
'monsoon_singer': ('Guard allies and create temporary waterside terrain for 5 seconds.', '保护伙伴，并制造持续5秒的临时水边区域。'),
'castle_snail': ('Retreat into the shell and protect two allies behind you for 4 seconds.', '缩壳时保护后方两名伙伴4秒。'),
'rainbow_trail': ('Leave sticky puddles on travelled road cells; at most four remain.', '在实际走过的道路留下黏液，最多保留4格。'),
'nightmare_captain': ('After 3 seconds hidden, frighten nearby ordinary enemies when revealed.', '连续隐身3秒后，现身时恐吓附近普通敌人。'),
'shadow_assassin': ('After 4 seconds hidden, ambush a healer or mage with a 2.4x strike.', '连续隐身4秒后，以2.4倍伤害伏击治疗者或法师。'),
'queue_plank': ('Guard the busiest approach; taunt nearby enemies every 8 seconds.', '守住敌人最多的路口，每8秒嘲讽附近敌人。'),
'shelter_plank': ('Escort the most wounded nearby ally; taunt every 9 seconds.', '护送附近伤势最重的伙伴，每9秒嘲讽。'),
'chandelier': ('Splash wax on four enemies and reveal the area for 4 seconds.', '向4名敌人泼蜡，并照亮该区域4秒。'),
'blue_soulflame': ('Burn one foe for 4 ticks; erode holy barriers without spilling into HP.', '灼烧单个敌人4次，侵蚀神圣护盾但不溢出至生命。'),
'curse_seamstress': ('After 1 second, spread half-strength curses to two ordinary enemies.', '1秒后向两名普通敌人传播半强度诅咒。'),
'plush_guardian': ('Share 20% damage from three allies, then stitch back 25% of actual loss.', '分担3名伙伴的20%伤害，结束后缝合实际损失的25%。'),
'drill_foreman': ('On landing, interrupt nearby foes and undermine engineers and shields.', '落地时打断附近敌人，并破坏工兵及盾兵。'),
'tunnel_railway': ('Open one two-way tunnel for 12 seconds; allies cross one at a time.', '开启一对持续12秒的双向隧道，伙伴逐一通过。'),
'throne_paladin': ('Reassemble twice per battle, at least 12 seconds apart; taunt on activation.', '每战重组两次，间隔至少12秒，发动时嘲讽。'),
'ghost_swordmaster': ('Duel one strong enemy for 5 seconds; boss actions remain intact.', '与一名强敌决斗5秒，不中断首领行动。'),
}

def main():
    live_path = ROOT/'data/evolution_rules.json'
    live = json.loads(live_path.read_text(encoding='utf-8'))
    draft = json.loads((ROOT/'data/v140/evolution_rules_new.draft.json').read_text(encoding='utf-8'))
    profiles = json.loads((ROOT/'data/unit_visual_profiles.json').read_text(encoding='utf-8'))['units']
    contracts = {'spore_healer','stone_sentinel','war_drummer','moon_tracker','mimic_porter'}
    for form, spec in draft.items():
        keys = ('id','monster_id','branch','display_name','display_name_en','display_name_zh_CN','role_tag','role_summary','implementation_grade','stage','required_level','required_bond','required_flags','cost','stat_multipliers','stat_bonuses','unlock_day','nominal_join_day_draft')
        rule = {k:spec[k] for k in keys if k in spec}
        rule['unlock_from_join_day'] = True
        rule['behavior_id'] = spec['branch']
        rule['behavior_status'] = 'implemented_0189b' if spec['monster_id'] in contracts else 'implemented_0189a'
        if live.get(form, {}).get('behavior_status') in ('implemented_0189a','implemented_0189b'):
            rule['behavior_status'] = live[form]['behavior_status']
        rule['ai_behavior'] = 'default'
        profile = profiles[form]
        rule.update(combat_sprite=profile['directions']['SE']['sheet'], portrait=profile['portraits']['base'], portrait_variants={k:profile['portraits'][k] for k in ('victory','wounded')}, icon=profile['portraits']['base'])
        upgrade = spec['skill_upgrade']
        rule['skill_upgrade'] = {'skill_id':upgrade['skill_id'], 'summary':upgrade['summary']}
        rule['behavior_parameters'] = upgrade.get('draft_parameters', {}).copy()
        if spec['branch'] in ('queue_plank', 'shelter_plank'):
            rule['behavior_parameters']['cooldown_override'] = 8 if spec['branch']=='queue_plank' else 9
        if spec['monster_id'] == 'spore_healer':
            rule['skill_upgrade']['cooldown_reduction'] = 1 if spec['branch']=='rescue_lantern' else 2
        en, zh = DESCRIPTIONS[spec['branch']]
        rule['role_summary_en'], rule['role_summary_zh_CN'] = en, zh
        rule['skill_upgrade'].update(summary_en=en, summary_zh_CN=zh)
        rule['balance_note'] = '0189 adopted design values; balance review in stage 5.'
        live[form] = rule
    live_path.write_text(json.dumps(live,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
    print('Registered',len(draft),'forms')

if __name__ == '__main__': main()
