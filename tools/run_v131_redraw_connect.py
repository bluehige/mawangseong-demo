"""0147d: serial integration evidence with isolated saves and unchanged product AI."""
from pathlib import Path
import argparse
import json
import shutil
import re
import subprocess
import run_v131_redraw_verify as redraw

ROOT = redraw.ROOT
OUT = ROOT / 'tmp/v131_redraw/final'
redraw.OUT = OUT
redraw.common.OUT = OUT


def save(path, value):
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2)+'\n', encoding='utf-8')


def prepare(label):
    redraw.prepare(label)
    project = OUT / ('project-'+label)
    # The pilot runner's historical before snapshot predates the current engine.
    # Restore the current renderer: this comparison changes only enabled flags.
    for relative in ('scripts/units/UnitVisualProfiles.gd','scripts/units/ApprovedBattleUnit.gd'):
        shutil.copy2(ROOT/relative,project/relative)
    # Compare only the complete redraw switch. Dialogue, game logic and pilots'
    # source profiles are identical on both sides.
    data = json.loads((ROOT/'data/unit_visual_profiles.json').read_text(encoding='utf-8'))
    for profile in data['redraw_profiles'].values():
        profile['enabled'] = label == 'after'
    save(project/'data/unit_visual_profiles.json', data)
    shutil.copy2(ROOT/'tmp/v130r_b04/v13_final/checkpoints/130401_30.json',
                 project/'data/v131_stage1_qa_entry.json')
    for name in ('V130RB04Stacking', 'V130RB04Campaign', 'V130RB04RandomState',
                 'V131CombatFeelStage2Probe', 'V131RedrawConnectProbe','V131RedrawColorProbe'):
        (project/'scripts/qa'/(name+'.gd')).write_text(
            (ROOT/'tools/tests'/(name+'.gd')).read_text(encoding='utf-8')
            .replace('res://tools/tests/', 'res://scripts/qa/'), encoding='utf-8')
    config = project/'project.godot'
    config.write_text(config.read_text(encoding='utf-8').replace(
        'V131RedrawPilotProbe.gd','V131RedrawConnectProbe.gd'), encoding='utf-8')


def timing(label):
    project = OUT/('project-'+label)
    config = project/'project.godot'
    original = config.read_text(encoding='utf-8')
    config.write_text(re.sub(r'^RedrawProbe=.*\n','',original,flags=re.M),encoding='utf-8')
    results = []
    try:
        source = (ROOT/'tools/tests/V131CombatFeelDuration.gd').read_text(encoding='utf-8')
        scene = (ROOT/'tools/tests/V131CombatFeelDuration.tscn').read_text(encoding='utf-8')
        for day in (1,10,20,30):
            name = 'V131RedrawDuration'+str(day)
            (project/'tools/tests'/(name+'.gd')).write_text(source.replace(
                'for day in [1,10,20,30]:',f'for day in [{day}]:'), encoding='utf-8')
            (project/'tools/tests'/(name+'.tscn')).write_text(scene.replace(
                'V131CombatFeelDuration.gd',name+'.gd'), encoding='utf-8')
            run_label = f'v131_feel-duration-{label}-day{day}'
            redraw.common.run([redraw.common.engine(),'--headless','--path',str(project),
                'res://tools/tests/'+name+'.tscn','--','count=1','raster=full'],run_label,project,timeout=1200)
            files = list((OUT/'profiles'/run_label).rglob('durations.json'))
            assert len(files)==1
            results += json.loads(files[0].read_text(encoding='utf-8'))
        save(OUT/('duration-'+label+'.json'),results)
    finally:
        config.write_text(original,encoding='utf-8')


def report():
    from PIL import Image, ImageDraw
    results = {}
    frames = {}
    for label in ('before','after'):
        folder = next((OUT/'profiles'/('v131_feel-exe-'+label)).rglob('exe-result.json')).parent
        results[label] = json.loads((folder/'exe-result.json').read_text(encoding='utf-8'))
        frames[label] = [Image.open(p).convert('RGB') for p in sorted(folder.glob('frame_*.png'))]
        assert len(frames[label])==60 and all(im.size==(960,540) for im in frames[label])
        frames[label][0].save(OUT/(label+'-melee.png'))
        if label=='after':
            observations=[]
            for species in ('slime','spore_healer'):
                colors=next((OUT/'profiles'/('v131_feel-colors-'+species)).rglob('color-samples.json')).parent
                shutil.copy2(colors/('color-'+species+'.png'),OUT/('color-'+species+'.png'))
                observations+=json.loads((colors/'color-samples.json').read_text(encoding='utf-8'))
            save(OUT/'color-samples.json',observations)
        results[label]['duration'] = json.loads((OUT/('duration-'+label+'.json')).read_text(encoding='utf-8'))
    pairs = []
    for left,right in zip(frames['before'],frames['after']):
        frame = Image.new('RGB',(960,294),'#20292b')
        draw = ImageDraw.Draw(frame)
        draw.text((8,6),'ORIGINAL / DAY30',fill='white')
        draw.text((488,6),'REDRAW / DAY30',fill='white')
        # Identical central combat crop, at captured pixel scale. No anisotropic
        # resize or detached pose clock; full-map stills remain alongside it.
        frame.paste(left.crop((240,135,720,405)),(0,24))
        frame.paste(right.crop((240,135,720,405)),(480,24))
        pairs.append(frame)
    gif = OUT/'comparison.gif'
    pairs[0].save(gif,save_all=True,append_images=pairs[1:],duration=50,loop=0)
    assert gif.stat().st_size<30_000_000
    results['gif']={'bytes':gif.stat().st_size,'frames':60,'size':[960,294],
        'capture_crop_xyxy':[240,135,720,405],'panel_scale':[1,1],'frame_ms':50}
    results['capture_alignment']={
        'max_combat_seconds_difference':max(abs(a['combat_time']-b['combat_time']) for a,b in
            zip(results['before']['captures'],results['after']['captures'])),
        'same_camera':all(results['before'][key]==results['after'][key] for key in ('camera_center','camera_scale','window','viewport')),
        'same_species':results['before']['species']==results['after']['species']}
    results['timing_equal']=results['before']['duration']==results['after']['duration']
    save(OUT/'comparison.json',results)
    print(json.dumps({key:results[key] for key in ('gif','capture_alignment','timing_equal')},ensure_ascii=False))


def main():
    p=argparse.ArgumentParser()
    p.add_argument('mode',choices=('import','test','prepare','export','capture','colors','timing','report'))
    p.add_argument('--label',choices=('before','after'),default='after')
    p.add_argument('--check',default='')
    a=p.parse_args();OUT.mkdir(parents=True,exist_ok=True)
    if a.mode=='import':
        redraw.common.run([redraw.common.engine(),'--headless','--path',str(ROOT),'--editor','--import'],'import')
    elif a.mode=='test':
        names=('V131RedrawPilotTest','V131CaptureAspectTest','V130REngagementTest','V130SavePlotTest',
               'V130RFixB01Test','V130RCommandsTest','V131CombatFeelTest','V131UnitScaleTest',
               'V131CombatEffectsTest','V131SkillPresentationTest','ContactFeedbackSyncTest','CombatAudioProfileTest')
        for name in names:
            if a.check and name not in a.check.split(','):continue
            for folder in ('tmp/v130r_engage/unit','tmp/v130_m6','tmp/v130r_b01','tmp/v130r_commands/redraw'):
                (ROOT/folder).mkdir(parents=True,exist_ok=True)
            label={'V130RCommandsTest':'v130r_commands-redraw','V130REngagementTest':'v130r_engage-redraw',
                   'V130SavePlotTest':'v130_m6-redraw','V130RFixB01Test':'v130r_b01-redraw'}.get(name,'v131_scale-v131_feel-'+name)
            command=[redraw.common.engine(),'--headless','--path',str(ROOT),'res://tools/tests/'+name+'.tscn']
            if name=='V130RCommandsTest':command+=['--','unit=true','label=redraw']
            redraw.common.run(command,label,timeout=900)
    elif a.mode=='prepare':prepare(a.label)
    elif a.mode=='timing':timing(a.label)
    elif a.mode=='report':report()
    else:
        project=OUT/('project-'+a.label);target=OUT/('exe-'+a.label)/'MawangRedraw.exe'
        if a.mode=='export':
            for name in ('V131RedrawConnectProbe','V131RedrawColorProbe'):
                (project/'scripts/qa'/(name+'.gd')).write_text(
                    (ROOT/'tools/tests'/(name+'.gd')).read_text(encoding='utf-8')
                    .replace('res://tools/tests/','res://scripts/qa/'),encoding='utf-8')
            target.parent.mkdir(parents=True,exist_ok=True)
            redraw.common.run([redraw.common.engine(),'--headless','--path',str(project),'--export-release',
                'Windows Desktop',str(target)],'export-'+a.label,project)
        elif a.mode=='colors':
            for species in ('slime','spore_healer'):
                redraw.common.run([str(target),'--','--redraw-colors','--subject='+species],
                    'v131_feel-colors-'+species,target.parent,timeout=120)
        else:
            redraw.common.run([str(target),'--','--feel-'+a.label],'v131_feel-exe-'+a.label,target.parent,timeout=240)


if __name__=='__main__':main()
