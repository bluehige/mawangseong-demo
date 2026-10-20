"""Serial pilot2 regressions and actual release EXE captures; isolated profiles only."""
from pathlib import Path
import argparse,json,re,shutil,subprocess,os
import run_v131_combat_feel as common
from run_v131_stage1 import junction
TOOLS=Path(__file__).resolve().parents[1]
ROOT=Path(os.environ.get('MAWANG_REDRAW_WORKSPACE',TOOLS))
OUT=ROOT/'tmp/v131_redraw/pilot2'
BASE='0031361f'
common.ROOT=ROOT;common.OUT=OUT
def idle():
 # One engine per this task. Other orchestrated worktrees are independent;
 # never terminate or claim ownership of their processes.
 prefix=ROOT.resolve().as_posix().lower().rstrip('/')
 live=[]
 for process in common.psutil.process_iter(['pid','name','cmdline']):
  if not (process.info['name'] or '').lower().startswith(('godot','mawangfeel')):continue
  arguments=[arg.replace('\\','/').lower().rstrip('/') for arg in (process.info['cmdline'] or [])]
  if any(arg==prefix or arg.startswith(prefix+'/') for arg in arguments):live.append(process.info['pid'])
 if live:raise RuntimeError('This task already owns an engine: '+str(live))
common.idle=idle
def prepare(label):
 common.idle();project=OUT/('project-'+label)
 if project.exists(): raise RuntimeError('Preserve evidence: project exists')
 for folder in ['scripts','scenes','data','addons','tools/tests']:
  shutil.copytree(ROOT/folder,project/folder)
 for name in ['project.godot','export_presets.cfg']:shutil.copy2(ROOT/name,project/name)
 for folder in ['assets','.godot/imported','tmp/v130r_b04']:junction(project/folder,ROOT/folder)
 for name in ['global_script_class_cache.cfg','uid_cache.bin']:shutil.copy2(ROOT/'.godot'/name,project/'.godot'/name)
 if label=='before':
  for rel in ['data/unit_visual_profiles.json','scripts/units/UnitVisualProfiles.gd','scripts/units/ApprovedBattleUnit.gd']:
   (project/rel).write_bytes(subprocess.check_output(['git','show',BASE+':'+rel],cwd=ROOT))
 target=project/'scripts/qa';target.mkdir(parents=True,exist_ok=True)
 for name in ['V131CombatFeelProbe','V131RedrawPilotProbe']:
  (target/(name+'.gd')).write_text((TOOLS/'tools/tests'/(name+'.gd')).read_text(encoding='utf-8').replace('res://tools/tests/','res://scripts/qa/'),encoding='utf-8')
 (project/'scenes/qa_empty.tscn').write_text('[gd_scene format=3]\n[node name="QA" type="Node"]\n',encoding='utf-8')
 p=project/'project.godot'
 s=re.sub(r'run/main_scene=.*','run/main_scene="res://scenes/qa_empty.tscn"',p.read_text(encoding='utf-8-sig'))
 p.write_text(s.replace('[debug]','RedrawProbe="*res://scripts/qa/V131RedrawPilotProbe.gd"\n\n[debug]',1),encoding='utf-8')
 print('FEEL_REDRAW_PREPARED',label)
def main():
 p=argparse.ArgumentParser();p.add_argument('mode',choices=['prepare','import','test','related','export','launch','timing','report']);p.add_argument('--label',default='after');a=p.parse_args()
 OUT.mkdir(parents=True,exist_ok=True);project=OUT/('project-'+a.label);target=OUT/('exe-'+a.label)/'MawangFeel.exe'
 if a.mode=='prepare':prepare(a.label)
 elif a.mode=='import':common.run([common.engine(),'--headless','--path',str(ROOT),'--editor','--import'],'import')
 elif a.mode in ['test','related']:
  names=['V131RedrawPilotTest'] if a.mode=='test' else ['V130REngagementTest','V130SavePlotTest','V130RFixB01Test','V130RCommandsTest','V131CombatFeelTest','V131UnitScaleTest','V131CombatEffectsTest','V131SkillPresentationTest','ContactFeedbackSyncTest','CombatAudioProfileTest']
  for name in names:
   folders={'V130REngagementTest':'tmp/v130r_engage/unit','V130RCommandsTest':'tmp/v130r_commands/redraw','V130SavePlotTest':'tmp/v130_m6','V130RFixB01Test':'tmp/v130r_b01'}
   if name in folders:(ROOT/folders[name]).mkdir(parents=True,exist_ok=True)
   label={'V130RCommandsTest':'v130r_commands-redraw','V130REngagementTest':'v130r_engage-redraw','V130SavePlotTest':'v130_m6-redraw','V130RFixB01Test':'v130r_b01-redraw'}.get(name,'v131_scale-v131_feel-'+name)
   cmd=[common.engine(),'--headless','--path',str(ROOT),'res://tools/tests/'+name+'.tscn']
   if name=='V130RCommandsTest':cmd+=['--','unit=true','label=redraw']
   common.run(cmd,label,timeout=600)
 elif a.mode=='export':
  target.parent.mkdir(parents=True,exist_ok=True)
  common.run([common.engine(),'--headless','--path',str(project),'--export-release','Windows Desktop',str(target)],'export-'+a.label,project)
 elif a.mode=='launch':common.run([str(target),'--','--feel-'+a.label],'v131_feel-exe-'+a.label,target.parent,timeout=180)
 elif a.mode=='timing':
  # Same frozen campaign entry, RNG, AI and 60Hz clock. Raster shortcut avoids capture cost.
  command=[common.engine(),'--headless','--path',str(project),'res://tools/tests/V131CombatFeelDuration.tscn','--','count=1']
  # The capture autoload owns and frees its own GameRoot; it must not also run
  # while the duration scene owns a different campaign instance.
  config=project/'project.godot';original=config.read_text(encoding='utf-8')
  config.write_text(re.sub(r'^RedrawProbe=.*\n','',original,flags=re.M),encoding='utf-8')
  try:common.run(command,'v131_feel-duration-'+a.label,project,timeout=600)
  finally:config.write_text(original,encoding='utf-8')
 else:
  from PIL import Image,ImageOps,ImageDraw
  results={}
  for label in ['before','after']:
   folder=next((OUT/'profiles'/('v131_feel-exe-'+label)).rglob('pilot-exe.json')).parent
   data=json.loads((folder/'pilot-exe.json').read_text());results[label]=data
   frames=[Image.open(path).convert('RGB') for path in sorted(folder.glob('capture-*.png'))]
   frames[0].save(OUT/(label+'.gif'),save_all=True,append_images=frames[1:],duration=45,loop=0)
   results[label]['captures']=len(frames)
  results['same_actor_stats']=results['before']['actors']==results['after']['actors']
  durations={}
  for label in ['before','after']:
   matches=list((OUT/'profiles'/('v131_feel-duration-'+label)).rglob('durations.json'))
   if matches:durations[label]=json.loads(matches[0].read_text())
  results['durations']=durations
  if len(durations)==2:
   results['timing_equal']=durations['before']==durations['after']
  (OUT/'comparison.json').write_text(json.dumps(results,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
  print(json.dumps({k:v for k,v in results.items() if k not in ['durations','before','after']}))
if __name__=='__main__':main()
