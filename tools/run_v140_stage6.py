"""Stage-6 targeted checks. All generated files and isolated app data stay in tmp/v140_stage6d.

legacy-fixtures: materialize unchanged 29990e4c product files and call its real writer.
save: continue the three historical fixtures for one day each and reload.
ui-matrix: ko/en/zh_CN x three font sizes x two PC sizes and Android 2340x1080.
ui-supplement: the same matrix for selected traits, records, difficulty chrome and DAY29.
ui-facilities: visible facility upgrades at all levels, actual upgrade and close.
capture: native viewport PNGs in Korean at normal text size, then two contact sheets.
Never exports packages or accesses player app data. Godot is serial and guarded by
run_v140_stage1's ownership / whole-PC capacity checks.
"""
import json, os, sys, subprocess, hashlib
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/os.environ.get('MAWANG_QA_OUTPUT','tmp/v140_stage6d')
FROZEN_DIFFICULTY_SHA256='07c16de0b42343e3ac899dceb995d8b053575c1f1dbf252af94ba6cf9c03eae5'
UNCHANGED_DIFFICULTIES_REVISION='875a8784'

def run_with_capacity_retry(runner,scene,args):
    import time
    began=time.monotonic()
    while True:
        status=runner.run(scene,args)
        result=json.loads((runner.OUT/scene/'latest.json').read_text(encoding='utf-8'))
        if not result['capacity_overflow']:return status
        if time.monotonic()-began>=3600:raise TimeoutError('Capacity interruptions exceeded 60 minutes')
        print('Capacity stop excluded; retrying after 60 seconds',flush=True)
        time.sleep(60)

def prepare_legacy():
    import io, json, hashlib, re, shutil, subprocess, zipfile
    from pathlib import Path
    root=ROOT; target=OUT/'legacy133'; sha='29990e4c'
    target.mkdir(parents=True,exist_ok=True)
    raw=subprocess.check_output(['git','archive','--format=zip',sha,'scripts','data','scenes','project.godot','tools/tests'])
    with zipfile.ZipFile(io.BytesIO(raw)) as archive:
        archive.extractall(target)
        provenance={n:hashlib.sha256(archive.read(n)).hexdigest() for n in archive.namelist() if not n.endswith('/') and not n.startswith('tools/')}
    imports=set()
    for name in subprocess.check_output(['git','ls-tree','-r','--name-only',sha,'assets']).decode().splitlines():
        if name.startswith('assets/source/'):continue
        output=target/name; output.parent.mkdir(parents=True,exist_ok=True)
        if not output.exists():
            source=root/name
            if source.exists():shutil.copy2(source,output)
            else:output.write_bytes(subprocess.check_output(['git','show',sha+':'+name]))
        if output.suffix=='.import':imports.update(re.findall(r'res://(\.godot/imported/[^"\n]+)',output.read_text(encoding='utf-8')))
    for name in imports:
        source=root/name; output=target/name
        if source.exists():output.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(source,output)
    cache=(root/'.godot/global_script_class_cache.cfg').read_text(encoding='utf-8')
    def keep(match):
        path=re.search(r'"path": "res://([^"]+)"',match.group())
        return match.group() if path is None or (target/path.group(1)).exists() else ''
    (target/'.godot').mkdir(exist_ok=True)
    (target/'.godot/global_script_class_cache.cfg').write_text(re.sub(r'\{[^{}]*\},?',keep,cache),encoding='utf-8')
    shutil.copy2(root/'.godot/uid_cache.bin',target/'.godot/uid_cache.bin')
    for extension in ['gd','tscn']:shutil.copy2(root/('tools/tests/V140Stage6Legacy133Fixture.'+extension),target/('tools/tests/V140Stage6Legacy133Fixture.'+extension))
    assert all(hashlib.sha256((target/n).read_bytes()).hexdigest()==digest for n,digest in provenance.items())
    (OUT/'legacy133_provenance.json').write_text(json.dumps({'revision':subprocess.check_output(['git','rev-parse',sha]).decode().strip(),'product_files':provenance,'product_files_unchanged':True},indent=2),encoding='utf-8')
    print('Historical product files verified:',len(provenance))

def contact_sheets():
    from pathlib import Path
    from PIL import Image, ImageDraw, ImageFont
    import json, math
    root=ROOT;base=OUT/'shots'
    labels={
     'result_levels':'레벨업·성장 카드', 'result_trait_notice':'갈림길 도달 알림', 'result_bond':'유대·새 추억', 'growth_review_20':'DAY20 성장 돌아보기',
     'traits_slime':'성장 특성 선택', 'care_':'성격·돌보기', 'memory_':'추억 목록', 'personal_records':'별명·개인 전적',
     'memory_dialogue':'추억 대사', 'difficulty_badge':'관리 난이도 배지', 'difficulty_compare':'난이도 비교',
     'difficulty_lower':'난이도 낮추기 확인', 'defeat_retry':'패배 원인·재도전',
     'facility_barracks_1':'시설 강화·효과', 'facility_synergy_hospital':'연계: 야전 병원',
     'facility_synergy_watch_trap':'연계: 망루·함정', 'facility_synergy_decoy_spike':'연계: 미끼·가시',
     'promotion_choice_':'승급 분기 선택', 'promotion_scene_':'승급 장면'}
    font=ImageFont.truetype('C:/Windows/Fonts/malgun.ttf',24)
    for suite,title in [('shots_pc','PC 1920×1080 · 한국어 · 보통'),('shots_android','Android 대표 2340×1080 · 한국어 · 보통')]:
        info=json.loads((OUT/'stage6/ui'/f'{suite}_summary.json').read_text(encoding='utf-8'))
        shots=info['shots'];assert shots and not info['failures']
        frames=[]
        if suite=='shots_android':
            geometry=json.loads((OUT/'stage6/ui/shots_android_geometry.json').read_text(encoding='utf-8'))
            assert geometry['window']=='(2340, 1080)' and geometry['viewport']=='(1920.0, 1080.0)'
            assert 'window/stretch/aspect="keep"' in (ROOT/'project.godot').read_text(encoding='utf-8')
            for shot in shots:
                path=root/shot['path'].removeprefix('res://')
                source=Image.open(path).convert('RGB')
                if source.size==(1920,1080):
                    # Godot's viewport texture omits the Window's keep-aspect
                    # black bars. Preserve that original, then restore only
                    # the measured 210px margins; never repaint or rescale art.
                    original=path.parent/'viewport'/path.name
                    original.parent.mkdir(exist_ok=True);original.write_bytes(path.read_bytes())
                    frame=Image.new('RGB',(2340,1080),'black');frame.paste(source,(210,0));frame.save(path)
                else:assert source.size==(2340,1080)
                frames.append({'frame':str(path.relative_to(root)),'native_viewport':str((path.parent/'viewport'/path.name).relative_to(root)),'padding':[210,0,210,0]})
            (OUT/'android_frame_composition.json').write_text(json.dumps({'window':[2340,1080],'viewport':[1920,1080],'scale':1,'frames':frames},indent=2),encoding='utf-8')
        thumb_w=640;thumb_h=360 if suite=='shots_pc' else round(640*1080/2340)
        row_h=thumb_h+50;columns=3
        sheet=Image.new('RGB',(columns*(thumb_w+16)+16,76+math.ceil(len(shots)/columns)*row_h),(18,20,27));draw=ImageDraw.Draw(sheet)
        draw.text((20,18),title,fill='white',font=font)
        for i,shot in enumerate(shots):
            path=root/shot['path'].removeprefix('res://');image=Image.open(path).convert('RGB')
            assert image.size==((1920,1080) if suite=='shots_pc' else (2340,1080)),(path,image.size)
            image.thumbnail((thumb_w,thumb_h),Image.Resampling.LANCZOS)
            x=16+(i%columns)*(thumb_w+16);y=76+(i//columns)*row_h
            sheet.paste(image,(x,y));caption=labels.get(shot['id'],next((value for key,value in labels.items() if key.endswith('_') and shot['id'].startswith(key)),shot['id']))
            draw.text((x,y+thumb_h+6),f'{i+1:02} {caption}',fill='white',font=font)
        output=base/('PC_OVERVIEW.png' if suite=='shots_pc' else 'ANDROID_OVERVIEW.png');sheet.save(output)
        print(output,len(shots),sheet.size)

def main():
    os.chdir(ROOT)
    OUT.mkdir(parents=True,exist_ok=True)
    os.environ['MAWANG_QA_OUTPUT']=str(OUT.relative_to(ROOT))
    import run_v140_stage1 as runner
    before=json.loads(subprocess.check_output(['git','show',UNCHANGED_DIFFICULTIES_REVISION+':data/difficulty.json']))
    current=json.loads((ROOT/'data/difficulty.json').read_text(encoding='utf-8'))
    assert hashlib.sha256((ROOT/'data/difficulty.json').read_bytes()).hexdigest()==FROZEN_DIFFICULTY_SHA256, 'Use the explicitly measured 0192b difficulty input'
    assert all(current['levels'][x]==before['levels'][x] for x in ['easy','normal']), '0192a preserves easy and normal definitions'
    old_wave=subprocess.check_output(['git','show','0303ffb9:scripts/combat/WaveManager.gd'],cwd=ROOT)
    (OUT/'LegacyWaveManager.gd').write_bytes(old_wave.replace(b'class_name WaveManager',b''))
    command=sys.argv[1] if len(sys.argv)>1 else 'save'
    if command=='legacy-fixtures':
        prepare_legacy()
        # An interrupted writer must not leave an older PASS manifest active.
        manifest=OUT/'legacy_fixtures/manifest.json'
        if manifest.exists():
            import time
            manifest.rename(manifest.with_name('manifest_previous_'+str(time.time_ns())+'.json'))
        runner.ROOT=OUT/'legacy133';runner.OUT=OUT/'legacy_writer'
        (runner.ROOT/'tmp').mkdir(exist_ok=True)
        os.environ['STAGE6_FIXTURES']=str(OUT/'legacy_fixtures').replace('\\','/')
        status=runner.run('V140Stage6Legacy133Fixture')
        provenance_path=OUT/'legacy133_provenance.json'
        provenance=json.loads(provenance_path.read_text(encoding='utf-8'))
        assert all(hashlib.sha256((runner.ROOT/name).read_bytes()).hexdigest()==digest for name,digest in provenance['product_files'].items())
        provenance['product_files_unchanged_after_run']=True
        provenance_path.write_text(json.dumps(provenance,indent=2),encoding='utf-8')
        return status
    if command=='save':return runner.run('V140Stage6SaveTest')
    if command=='ui-facilities':
        # Reuse each loaded game for its nine locale/scale combinations, just
        # like ui-matrix. The scene resets facility state for every combination.
        # Engines remain serial; only capacity interruptions are retried.
        import time
        manifest=[];capacity_started=None
        for suite,size,extra in [('pc720','1280x720',[]),('pc1080','1920x1080',[]),('android','2340x1080',['--mobile-touch-ui'])]:
            args=['size='+size,'suite='+suite+'_facilities','facilities=true',*extra]
            while True:
                status=runner.run('V140Stage6UITest',args)
                run=json.loads((OUT/'V140Stage6UITest/latest.json').read_text(encoding='utf-8'))
                if not run['capacity_overflow']:break
                if capacity_started is None:capacity_started=time.monotonic()
                if time.monotonic()-capacity_started>=3600:raise TimeoutError('Capacity interruptions exceeded 60 minutes')
                print('Capacity stop excluded; retrying after 60 seconds',flush=True)
                time.sleep(60)
            manifest.append(dict(suite=suite+'_facilities',run=run))
            (OUT/'ui_facilities_manifest.json').write_text(json.dumps(manifest,indent=2),encoding='utf-8')
            if status:return status
        return 0
    if command in ['ui-matrix','ui-supplement']:
        manifest=[]
        for name,size,extra in [('pc720','1280x720',[]),('pc1080','1920x1080',[]),('android','2340x1080',['--mobile-touch-ui'])]:
            if command=='ui-supplement':name+='_supplement';extra=[*extra,'supplement=true']
            # Optional checkpoints for a PC shared with unrelated Godot jobs.
            # The scene and its coverage stay identical; each completed locale /
            # scale can finish before another project starts an engine.
            combinations=[(locale,scale) for locale in ['ko','en','zh_CN'] for scale in ['1.0','1.15','1.3']] if 'individual' in sys.argv else [(None,None)]
            for locale,scale in combinations:
                selection=[] if locale is None else ['language='+locale,'scale='+scale]
                status=run_with_capacity_retry(runner,'V140Stage6UITest',['size='+size,'suite='+name,*selection,*extra])
                manifest.append(dict(suite=name,locale=locale,scale=scale,run=json.loads((OUT/'V140Stage6UITest/latest.json').read_text())))
                manifest_name={'ui-matrix':'ui_matrix_manifest.json','ui-supplement':'ui_supplement_manifest.json'}[command]
                (OUT/manifest_name).write_text(json.dumps(manifest,indent=2),encoding='utf-8')
                if status:return status
        return 0
    if command in ['capture','capture-extra']:
        original=runner.subprocess.Popen
        def graphical(arguments,*args,**kwargs):
            arguments=list(arguments);arguments.remove('--headless')
            arguments[1:1]=['--position','20,20']
            return original(arguments,*args,**kwargs)
        runner.subprocess.Popen=graphical
        manifest=[]
        if command=='capture-extra':
            for locale in ['en','zh_CN']:
                for name,size,extra in [('pc','1920x1080',[]),('android','2340x1080',['--mobile-touch-ui'])]:
                    status=run_with_capacity_retry(runner,'V140Stage6UITest',['size='+size,'suite=shots_'+name+'_'+locale,'language='+locale,'scale=1','shots=true','capture_extra=true',*extra])
                    if status:return status
                    if name=='android':
                        from PIL import Image
                        summary=json.loads((OUT/'stage6/ui'/f'shots_android_{locale}_summary.json').read_text(encoding='utf-8'))
                        geometry=json.loads((OUT/'stage6/ui'/f'shots_android_{locale}_geometry.json').read_text(encoding='utf-8'))
                        assert geometry['window']=='(2340, 1080)' and geometry['viewport']=='(1920.0, 1080.0)'
                        for shot in summary['shots']:
                            path=ROOT/shot['path'].removeprefix('res://')
                            native=Image.open(path).convert('RGB');assert native.size==(1920,1080)
                            native_path=path.parent/'viewport'/path.name;native_path.parent.mkdir(exist_ok=True);native_path.write_bytes(path.read_bytes())
                            frame=Image.new('RGB',(2340,1080),'black');frame.paste(native,(210,0));frame.save(path)
            return 0
        suites=[('shots_pc','1920x1080',[]),('shots_android','2340x1080',['--mobile-touch-ui'])]
        if 'android-only' in sys.argv:
            manifest=[row for row in json.loads((OUT/'capture_manifest.json').read_text(encoding='utf-8')) if row['suite']=='shots_pc' and row['run']['exit_code']==0]
            assert len(manifest)==1
            suites=suites[1:]
        for name,size,extra in suites:
            capture_filter=['management_capture=true','quick=true'] if 'management-only' in sys.argv else []
            status=run_with_capacity_retry(runner,'V140Stage6UITest',['size='+size,'suite='+name,'language=ko','scale=1','shots=true',*capture_filter,*extra])
            manifest.append(dict(suite=name,run=json.loads((OUT/'V140Stage6UITest/latest.json').read_text())))
            (OUT/'capture_manifest.json').write_text(json.dumps(manifest,indent=2),encoding='utf-8')
            if status:return status
        contact_sheets()
        return 0
    raise ValueError('Use legacy-fixtures, save, ui-matrix, ui-supplement, ui-facilities or capture')

if __name__=='__main__':raise SystemExit(main())
