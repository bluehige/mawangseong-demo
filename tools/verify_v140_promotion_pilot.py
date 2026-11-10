"""0183 scoped, offline evidence checks; never invokes Godot or edits runtime."""
import json, subprocess, sys, hashlib, re
from collections import Counter
from pathlib import Path
import numpy as np
from PIL import Image
sys.path.insert(0,str(Path(__file__).resolve().parent))
import run_v140_promotion_pilot as pilot
import sprite_sheet_qa as qa

ROOT=pilot.ROOT
def read(path):return json.loads((ROOT/path).read_text(encoding='utf-8'))
def sha(path):return hashlib.sha256(path.read_bytes()).hexdigest()
def verify():
 rules=read('data/v140/evolution_rules_new.draft.json')
 base=read('data/monsters.json');base.update(read('data/v130r/monsters_new.json'))
 assert len(rules)==32 and len({v['monster_id'] for v in rules.values()})==16
 assert set(v['monster_id'] for v in rules.values())=={'kobold_scout','spore_healer','stone_sentinel','war_drummer','moon_tracker','mimic_porter','rat_union','crumpled_map','river_frog','glue_snail','under_bed_shadow','bridge_troll','candle_wisp','curse_doll','mole_digger','hollow_armor'}
 per_species=Counter();bonds=Counter()
 doc=(ROOT/'docs/design/v140/V140_PROMOTION_DESIGN.md').read_text(encoding='utf-8')
 for key,r in rules.items():
  assert r['id']==key and key==r['monster_id']+'_'+r['branch']
  assert re.fullmatch('[a-z]+(?:_[a-z]+)*',key)
  assert all(r[k] for k in ('display_name','display_name_en','display_name_zh_CN','role_summary','appearance_direction','role_tag'))
  assert r['required_level']==3 and r['unlock_day']==max(12,r['nominal_join_day_draft']+4)
  assert 0<len(r['stat_multipliers'])<=2 and all(1.04<=v<=1.20 for v in r['stat_multipliers'].values())
  assert not r.get('stat_bonuses')
  assert 100<=r['cost']['gold']<=140 and 40<=r['cost']['mana']<=100 and r['cost']['infamy']==20
  assert r['skill_upgrade']['skill_id'] in base[r['monster_id']]['skill_slots']
  assert r['draft_status']=='DRAFT_NOT_CONNECTED' and key in doc
  assert r['ai_behavior'] in ('','ally_guard','wounded_hunter','thief_hunter')
  assert not r['needs_new_ai'] or 2<=len(r['minimal_ai_rules'])<=3
  per_species[r['monster_id']]+=1
  if 'required_bond' in r:assert r['required_bond']==25;bonds[r['monster_id']]+=1
 assert all(n==2 for n in per_species.values()) and all(n<=1 for n in bonds.values())
 for asset,p in pilot.PILOTS.items():assert rules[asset]['appearance_direction']==p['appearance']
 profiles=read('data/v140/unit_visual_profiles_new.draft.json');summary=read('assets/source/imagegen/v140_promotion/qa-summary.json')
 calls=read('assets/source/imagegen/v140_promotion/generation-calls.json')
 assert len(calls)<=190 and not profiles['runtime_connection']
 original_paths=set();raw_alpha=[]
 for c in calls:
  path=ROOT/c['source'];original_paths.add(path.resolve())
  assert sha(path)==c.get('source_sha256',c['sha256'])
  a=np.array(Image.open(path).convert('RGBA'))[:,:,3]
  raw_alpha.append(dict(path=path.relative_to(ROOT).as_posix(),minimum=int(a.min()),maximum=int(a.max()),native=bool(a.min()==0 and a.max()>=250)))
  assert 1<=c['attempt']<=4
 owners=Counter();image_count=0;frame_count=0;profile_results=[]
 for asset,p in profiles['profiles'].items():
  assert not p['enabled'] and not p['runtime_connection']
  folder=pilot.SOURCE/asset;source=(folder/'SOURCE.md').read_text(encoding='utf-8')
  for field in ['Generation model: GPT internal image generation','Generated date: 2026-11-10','Target version: 1.4.0','Runtime image path: N/A']:assert field in source
  for declared in re.findall(r'^- Source image path: (.+)$',source,re.M):
   assert (ROOT/declared).is_file();owners[declared]+=1
  for path in folder.rglob('*.png'):
   image_count+=1;assert owners[path.relative_to(ROOT).as_posix()]==1
  for direction,entry in p['directions'].items():
   path=ROOT/entry['sheet'];assert path.is_file() and str(path).startswith(str(folder/'assembled'))
   assert entry['grid']==dict(columns=6,rows=6,cell_size=[256,256]) and entry['pivot']==[128,232]
   report=qa.inspect(Image.open(path),entry)
   for f in report['frames']:
    assert not f['empty'] and f['height_check']!='REVIEW' and f['foot_check']=='PASS'
    assert f['edge_pixels']==0 and f['fringe_noise_pixels']==0 and f['palette_distance']<=75
   frame_count+=len(report['frames'])
   assert entry['complete']==(not entry['missing_rows'])
   if entry['complete']:assert len(report['frames'])==28 and report['has_strike_frame']
   profile_results.append(dict(asset=asset,direction=direction,frames=len(report['frames']),complete=entry['complete'],max_palette=max((v['palette_distance'] for v in report['frames']),default=0),max_foot=max((abs(v['foot_delta']) for v in report['frames']),default=0),max_edge=max((v['edge_pixels'] for v in report['frames']),default=0)))
  for state,path in p['portraits'].items():
   im=Image.open(ROOT/path);a=np.array(im.convert('RGBA'))[:,:,3]
   assert im.size==(512,512) and a.min()==0 and a.max()>=250
  for chosen in read(f'assets/source/imagegen/v140_promotion/{asset}/assembly-audit.json')['selected']:
   assert sha(ROOT/chosen['source'])==chosen['source_sha256']
 comparisons=['spore_healer-branches.png','bridge_troll-branches.png','spore_healer-SE-animations.png','bridge_troll-SE-animations.png','half-size-comparison.png']
 for name in comparisons:assert max(Image.open(pilot.OUT/name).size)<=960
 assert (ROOT/'tmp/.gdignore').is_file()
 # Exact scope since the user's starting SHA; also examine untracked files.
 changed=subprocess.check_output(['git','diff','--name-only','dcaacb131bdcebb3502b7b8b69533174fb7263e9'],cwd=ROOT,text=True).splitlines()
 changed+=subprocess.check_output(['git','ls-files','--others','--exclude-standard'],cwd=ROOT,text=True).splitlines()
 allowed=('assets/source/imagegen/v140_promotion/','data/v140/','docs/design/v140/','docs/handoff/V140_PROMOTION_DESIGN_ART_PILOT_2026-11-10.md')
 tools={'tools/run_v140_promotion_pilot.py','tools/verify_v140_promotion_pilot.py','tools/write_imagegen_source.py','tools/tests/test_sprite_visual_tools.py'}
 assert all(path.startswith(allowed) or path in tools for path in changed),changed
 result=dict(evidence_checks='PASS',art_status=summary['status'],draft_forms=32,generation_count=len(calls),required_rows=48,passed_rows=summary['passed_rows'],missing=summary['missing'],assembled_frames=frame_count,images_mapped_once=image_count,raw_alpha=raw_alpha,profiles=profile_results,comparisons=comparisons,prohibited_changes=[],godot_run='NOT_RUN',full_review='NOT_REQUESTED',repository_policy='UNSUPPORTED_SOURCE_ONLY')
 pilot.dump(pilot.SOURCE/'verification.json',result)
 print(json.dumps({k:v for k,v in result.items() if k not in ('raw_alpha','profiles')},ensure_ascii=False))
if __name__=='__main__':verify()
