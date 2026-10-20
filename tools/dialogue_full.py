"""0160d exact-output scene workflow. No dialogue is authored by this program.

Resumable requests, mechanical rejection feedback, pointer-based application,
and exact UTF-8 response provenance. Credentials are never serialized.
"""
from __future__ import annotations
import argparse
import ast
import collections
import concurrent.futures
import csv
import datetime
import hashlib
from functools import lru_cache
import json
import os
from pathlib import Path
import re
import subprocess
import time
import urllib.error
import urllib.request
import unicodedata
import dialogue_rewrite as d

ROOT = d.ROOT
OUT = ROOT / 'tmp/v131_text/full'
DOC = ROOT / 'docs/handoff'
INVENTORY = DOC / 'V131_DIALOGUE_INVENTORY_2026-10-20.csv'
PILOT = DOC / 'V131_DIALOGUE_PILOT3_EVIDENCE_2026-10-20.json'
EVIDENCE = DOC / 'V131_DIALOGUE_FULL_EVIDENCE_2026-10-21.json'
COMPARISON = DOC / 'V131_DIALOGUE_FULL_COMPARISON_2026-10-21.csv'
SCOPE = DOC / 'V131_DIALOGUE_FULL_SCOPE_2026-10-21.csv'
REPORT = DOC / 'V131_DIALOGUE_FULL_2026-10-21.md'
REMAINING = DOC / 'V131_DIALOGUE_FULL_REMAINING_2026-10-21.csv'
MODEL = 'models/gemini-4-argon'
sha = lambda s: hashlib.sha256(s.encode('utf-8')).hexdigest()
now = lambda: datetime.datetime.now().astimezone().isoformat()


def save(path, value):
    path = Path(path)
    path.parent.mkdir(parents=True, exist_ok=True)
    tmp = path.with_suffix(path.suffix + '.writing')
    tmp.write_text(json.dumps(value, ensure_ascii=False, indent=2)+'\n', encoding='utf-8')
    tmp.replace(path)


def git(*args):
    return subprocess.check_output(['git', *args], cwd=ROOT, text=True, encoding='utf-8').strip()


@lru_cache(maxsize=1)
def frozen_template():
    evidence = d.read(PILOT)
    p = json.loads(evidence['calls'][0]['request']['contents'][0]['parts'][0]['text'])
    good = {}
    for call in evidence['calls']:
        good.update(json.loads(call['request']['contents'][0]['parts'][0]['text'])['good_examples_0160c_argon_draft'])
    return p, good


def is_target(row):
    src, ptr, kind = row['source'], row['pointer'], row['kind']
    key = row.get('key', ptr.rsplit('/', 1)[-1])
    if kind in ('historical_book', 'metadata', 'source_lookup_key', 'transcript_mirror', 'localization_reference'):
        return False
    if src.startswith('data/story/source/') or 'speaker_registry' in src:
        return False
    if src.startswith('data/localization/story_'):
        return ptr.startswith('/cues/')
    if '/story/' in src:
        return key in ('text', 'text_ko', 'memory_text', 'short_text', 'content', 'quote', 'ending_hint')
    if 'onboarding_flow_dialogue' in src:
        return key in ('text', 'instruction', 'content', 'prompt', 'description')
    if 'start_flow' in src:
        return key in ('prologue', 'name_talk', 'name_confirm', 'name_prompt', 'name_rules', 'name_keys', 'commands', 'guide_do', 'advance_hint', 'overwrite_body', 'no_save', 'old_time') or key.startswith('guide_') and key != 'guide_title'
    if 'memory_entries' in src:
        return key in ('summary', 'quote', 'memory_text', 'text')
    if src.startswith('data/localization/'):
        return '/tutorial.' in ptr or '/guide.' in ptr or key in ('feedback.specialization_required','name.placeholder') or src.endswith('/v130r_map_ui.json') and any(key.startswith('map.'+x) for x in ('anyone_hurt_','leave_the_entrance_','food_first_','i_ll_watch_','don_t_put_real_','supplies_and_defense_'))
    if src.endswith('.gd'):
        return False  # Selected as aligned loc() triples in prepare().
    if key in ('lines','dialogue','dialogues','dialogue_templates','barks','join_lines','result_lines','management_dialogue'):
        return True
    if src in ('data/campaign_days.json','data/raid_missions.json','data/regular_version/update3/fronts.json') and key=='summary':return True
    if src=='data/regular_version/update3/fronts.json' and ptr.endswith('/epilogue_card/text'):return True
    if src=='data/regular_version/update3/front_operations.json' and key=='description' and ptr.split('/')[1] in ('d28_holy_relic_registry_swap','d28_holy_pilgrim_detour','d28_guild_ledger_forgery','d28_guild_payroll_cut'):return True
    if any(s in ptr for s in ('dialogue', '_lines/', '/barks/', '/bark', 'battle_bark', 'victory_bark', 'defeat_bark', 'join_dialogue', 'quote', 'ending_hint', 'tutorial', '/instruction')):
        return key not in ('speaker', 'speaker_id', 'speaker_name', 'speaker_label', 'emotion', 'id', 'trigger', 'stage', 'title', 'display_name')
    if '/events/' in ptr or any(s in src for s in ('/events.json', '/duo_events_new.json', '/region_events.json', '/bond_events.json', '/crown_events.json', '/endings.json', '/council_endings.json', '/ending_rules.json')):
        return key in ('text', 'prompt', 'description', 'summary', 'quote', 'content', 'ending_hint') or key == 'label'
    return False


def spans(raw):
    """JSON value token spans by pointer; safely handles duplicate prose values."""
    decoder = json.JSONDecoder()
    result = {}
    def ws(i):
        while i < len(raw) and raw[i].isspace(): i += 1
        return i
    def parse(i, pointer):
        i = ws(i)
        if raw[i] == '{':
            i = ws(i+1)
            while raw[i] != '}':
                key, end = decoder.raw_decode(raw, i)
                i = parse(ws(end)+1, pointer+'/'+d.escaped(key))
                i = ws(i)
                if raw[i] == ',': i = ws(i+1)
                else: break
            return i+1
        if raw[i] == '[':
            i = ws(i+1); n = 0
            while raw[i] != ']':
                i = parse(i, pointer+'/'+str(n)); n += 1; i = ws(i)
                if raw[i] == ',': i = ws(i+1)
                else: break
            return i+1
        value, end = decoder.raw_decode(raw, i)
        if isinstance(value, str): result[pointer] = (i, end, value)
        return end
    parse(0, '')
    return result


def write_values(source, values):
    path = ROOT/source
    raw = path.read_bytes().decode('utf-8-sig')
    locations = spans(raw)
    edits = []
    for pointer, (expected, value) in values.items():
        a, b, old = locations[pointer]
        assert old == expected, (source, pointer, 'source drift')
        if old != value: edits.append((a, b, json.dumps(value, ensure_ascii=False)))
    for a, b, value in sorted(edits, reverse=True): raw = raw[:a]+value+raw[b:]
    if edits:
        assert isinstance(json.loads(raw), (dict, list))
        bom = b'\xef\xbb\xbf' if path.read_bytes().startswith(b'\xef\xbb\xbf') else b''
        path.write_bytes(bom+raw.encode('utf-8'))
    return bool(edits)


def loc_span(raw,row):
    literal=r'"(?:[^"\\]|\\.)*"'
    pattern=re.compile(r'\b(?:localized|loc)\(\s*('+literal+r')\s*,\s*('+literal+r')\s*,\s*('+literal+r')\s*\)',re.S)
    calls=[m for m in pattern.finditer(raw) if raw.count('\n',0,m.start())+1==int(row['pointer'].split(':')[1])]
    assert calls,'Inline localization call missing'
    # 0160a deduplicates (source, physical line, locale) by retaining the last
    # call on that line. Follow that frozen identity instead of picking the first.
    match=calls[-1];ordinal=d.LANGS.index(row['locale'])+1
    return match.start(ordinal),match.end(ordinal)


def prepare():
    if (OUT/'manifest.json').exists():
        print('Existing frozen manifest; resume instead of overwriting.', flush=True); return
    OUT.mkdir(parents=True, exist_ok=True)
    rows = list(csv.DictReader(INVENTORY.open(encoding='utf-8-sig', newline='')))
    originals = {r['uid']: r for r in d.read(d.SNAPSHOT)}
    detailed = {r['uid']: r for r in d.read(ROOT/'tmp/v131_text/inventory.json')}
    selected = {}
    classification = {}
    for row in rows:
        row = dict(row, key=detailed[row['uid']]['key'])
        if row['uid'] in originals: row.update(originals[row['uid']])
        classification[row['uid']] = 'outside_dialogue_story_tutorial'
        if is_target(row): selected[row['uid']] = row
    # All inventoried inline native-language triples in tutorial/dialogue functions.
    script_candidates = collections.defaultdict(list)
    for row in rows:
        if row['source'].endswith('.gd'): script_candidates[(row['source'], row['pointer'])].append(row)
    scripts = {}
    quoted = r'"(?:[^"\\]|\\.)*"'
    pattern = re.compile(r'\b(?:localized|loc)\(\s*('+quoted+r')\s*,\s*('+quoted+r')\s*,\s*('+quoted+r')\s*\)', re.S)
    for (source, pointer), triplet in script_candidates.items():
        raw = scripts.setdefault(source, (ROOT/source).read_bytes().decode('utf-8-sig'))
        line = int(pointer.split(':')[1])
        matches = [m for m in pattern.finditer(raw) if raw.count('\n', 0, m.start())+1 == line]
        for m in matches:
            ko = json.loads(m.group(1))
            context = raw[max(0, m.start()-900):m.end()+200].lower()
            explicit_help=(source,line) in {('scripts/ui/MonsterWorkspaceUI.gd',92),('scripts/map_builder/ApprovedPlacementView.gd',845),('scripts/ui/MonsterWorkspaceUI.gd',292),('scripts/ui/MonsterWorkspaceUI.gd',298),('scripts/ui/ResultWorkspaceUI.gd',222)}
            if not explicit_help and not any(t in context for t in ('tutorial', 'guide', 'onboarding', 'dialogue', 'prologue', 'name_talk')): continue
            if not explicit_help and (len(ko) < 10 or not any(c in ko for c in '.!?。！？\n')): continue
            for lang, literal in zip(d.LANGS, m.groups()):
                text = json.loads(literal)
                row = next((dict(r) for r in triplet if r['locale']==lang and r['text']==text), None)
                if row:
                    row.update(key='text', script_span=[m.start(d.LANGS.index(lang)+1),m.end(d.LANGS.index(lang)+1)])
                    selected[row['uid']] = row
    # Translation lookup catalogs are aligned aliases, never independent rewrites.
    ko_by_text = collections.defaultdict(list)
    for row in selected.values():
        if row['locale']=='ko': ko_by_text[row['text']].append(row)
    for rawrow in rows:
        row = dict(rawrow, key=detailed[rawrow['uid']]['key'])
        if row['kind'] != 'localization' or not row['source'].startswith('data/') or row['locale']=='ko': continue
        if row['pointer'].startswith(('/messages/', '/supplemental_messages/')):
            lookup = row['pointer'].split('/',2)[2].replace('~1','/').replace('~0','~')
            if lookup in ko_by_text:
                row['alias_ko_uid'] = ko_by_text[lookup][0]['uid']
                selected[row['uid']] = row
    # Invariant exclusion decisions are persisted for all 59,114 inventory rows.
    for uid in selected: classification[uid] = 'requested_text'
    for row in rows:
        if row['kind']=='transcript_mirror':
            text_uid=row['source']+'|'+row['pointer'].rsplit('/',1)[0]+'/text|'+row['locale']
            if text_uid in selected:classification[row['uid']]='structural_mirror_of_requested_text'
    manifest = []
    for row in selected.values():
        row = dict(row)
        row['chars'] = len(row['text'])
        row['output_key'] = sha(row['uid'])[:24]+'::'+row['locale']
        row['scene'] = row.get('scene') or ''
        if not row['scene']:
            if row['source'].endswith('.gd'): group = row['pointer']
            elif 'onboarding_flow' in row['source']:
                parts = row['pointer'].split('/'); group = '/'.join(parts[:3])
            elif 'start_flow' in row['source']:
                k = row['pointer'].split('/')[2]; group = 'prologue' if k=='prologue' else 'naming' if k.startswith('name') else 'guide'
            elif row.get('alias_ko_uid'):
                original = selected[row['alias_ko_uid']]; group = original.get('scene') or original['source']+original['pointer'].rsplit('/',1)[0]
            else:
                parts = row['pointer'].split('/')
                if '/locales/' in row['pointer']: group = re.sub(r'^/(locales/)?(ko|en|zh_CN)/', '', row['pointer']).split('.')[0]
                else: group = '/'.join(parts[:-1])
            row['scene'] = row['source']+'#'+group
        if row['source'].startswith('data/localization/story_') and row['pointer'].startswith('/cues/'):
            row['id'] = row['pointer'].split('/')[2]
        if re.search(r'STORY_D(\d\d)', row['scene']): row['chapter'] = 'DAY'+re.search(r'STORY_D(\d\d)',row['scene'])[1]
        elif row['source'].startswith('data/campaign_days') and re.search(r'/day_(\d+)',row['pointer']): row['chapter']='DAY'+re.search(r'/day_(\d+)',row['pointer'])[1].zfill(2)
        elif '/story/' in row['source']: row['chapter']='CAST_'+Path(row['source']).stem.replace('localization_story_en','translations').replace('localization_story_zh_cn','translations')
        elif 'onboarding' in row['source'] or 'start_flow' in row['source'] or 'tutorial' in row['pointer']: row['chapter']='TUTORIAL'
        else: row['chapter']='EXTRA_'+Path(row['source']).stem
        manifest.append(row)
    # Translated documents and lookup aliases join the original scene/chapter.
    by_uid={r['uid']:r for r in manifest}
    for row in manifest:
        if row['scene'].startswith('V130R_'):
            row['chapter']='CAST_'+row['scene'].split('_')[1]
    for row in manifest:
        if row.get('alias_ko_uid'):
            origin=by_uid[row['alias_ko_uid']]
            row['scene']=origin['scene'];row['chapter']=origin['chapter']
    # Shared Korean source aliases must receive the same requested result, so group
    # them with their original scene; only identical original+locale pairs dedup.
    unique = {}
    for row in manifest:
        signature=(row['scene'],row['locale'],row['text'])
        if signature in unique: row['duplicate_of']=unique[signature]['output_key']
        else: unique[signature]=row
    manifest.sort(key=lambda r:(0 if r['chapter'].startswith('DAY') else 1,r['chapter'],r['scene'],r['locale'],r['pointer']))
    current_documents={s:d.read(ROOT/s) for s in {r['source'] for r in manifest} if not s.endswith('.gd')}
    for row in manifest:
        current = d.pointer_get(current_documents[row['source']],row['pointer']) if not row['source'].endswith('.gd') else row['text']
        row['baseline_current'] = current
    source_files=sorted({r['source'] for r in manifest})
    save(OUT/'baseline_files.json',{p:sha((ROOT/p).read_bytes().decode('utf-8-sig')) for p in source_files})
    for source in source_files:
        dest=OUT/'original_files'/source; dest.parent.mkdir(parents=True,exist_ok=True)
        if not dest.exists():dest.write_bytes((ROOT/source).read_bytes())
    save(OUT/'manifest.json',manifest)
    template, good = frozen_template()
    ev={'workstream_id':'V131-DIALOGUE-FULL-ARGON-ONLY','requested_model':MODEL,'started_at':now(),'base_sha':git('rev-parse','HEAD'),'branch':git('branch','--show-current'),'max_retries_per_scene':2,'integrity_method':'SHA-256 of exact decoded JSON string UTF-8 bytes; no trim or normalization','inventory_sha256':hashlib.sha256(INVENTORY.read_bytes()).hexdigest(),'pilot3_sha256':hashlib.sha256(PILOT.read_bytes()).hexdigest(),'frozen_manifest_sha256':hashlib.sha256((OUT/'manifest.json').read_bytes()).hexdigest(),'rules_0160d':template['instructions'],'character_comedy':template['character_comedy'],'glossary':template['glossary'],'good_examples_0160c_argon_draft':good,'bad_examples_0160c_editorial_do_not_imitate':template['bad_examples_0160c_editorial_do_not_imitate'],'pricing':{'source':'https://ai.google.dev/gemini-api/docs/latest-model?hl=en','verified_date':'2026-10-21','input_usd_per_million':2,'output_usd_per_million':10,'note':'Usage-based estimate, not invoice. Cache discount not assumed.'},'calls':[],'selected':[],'chapters':[],'transport_errors':[],'checks':{}}
    save(EVIDENCE,ev)
    with SCOPE.open('w',encoding='utf-8-sig',newline='') as f:
        w=csv.DictWriter(f,fieldnames=['uid','source','pointer','locale','decision']);w.writeheader()
        for row in rows:w.writerow({**{k:row[k] for k in ('uid','source','pointer','locale')},'decision':classification[row['uid']]})
    print(json.dumps({'target_records':len(manifest),'unique_requests':sum(not r.get('duplicate_of') for r in manifest),'scenes':len({r['scene'] for r in manifest}),'chapters':collections.Counter(r['chapter'] for r in manifest),'languages':collections.Counter(r['locale'] for r in manifest)},ensure_ascii=False),flush=True)


def supplement():
    """Audit-discovered legacy lines/event prose; preserve all prior frozen rows."""
    old_manifest=d.read(OUT/'manifest.json');old_ev=d.read(EVIDENCE)
    (OUT/'manifest.json').rename(OUT/'manifest-v1.json')
    try:
        prepare()
        newer=d.read(OUT/'manifest.json');uids={r['uid'] for r in old_manifest}
        added=[r for r in newer if r['uid'] not in uids]
        # A second pass uses explicit supplemental chapters so prior completed
        # chapters are never silently reopened or mistaken for fully covered.
        for row in added:
            row['chapter']='SUPPLEMENT_'+row['chapter']
            row['scene']+=' #scope-supplement'
        merged=old_manifest+added
        old_ev.setdefault('scope_supplements',[]).append({'at':now(),'reason':'Inventory audit: generic /lines/ arrays and legacy event prose were missing from initial selector','added':len(added),'initial_manifest_sha256':old_ev['frozen_manifest_sha256']})
        save(OUT/'manifest.json',merged)
        old_ev['frozen_manifest_sha256']=hashlib.sha256((OUT/'manifest.json').read_bytes()).hexdigest()
    finally:save(EVIDENCE,old_ev)
    report()
    print('SCOPE_SUPPLEMENT '+str(len(added)),flush=True)


@lru_cache(maxsize=65536)
def widths(text,locale):
    return d.gag_widths(text,locale)


@lru_cache(maxsize=1)
def rejected_fragments_0160d():
    path=ROOT/'tmp/v131_text/pilot3/run.py'
    if path.exists():
        tree=ast.parse(path.read_text(encoding='utf-8-sig'))
        function=next(node for node in tree.body if isinstance(node,ast.FunctionDef) and node.name=='check_text')
        for node in ast.walk(function):
            if isinstance(node,ast.GeneratorExp):
                for generator in node.generators:
                    if isinstance(generator.target,ast.Name) and generator.target.id=='fragment' and isinstance(generator.iter,ast.Tuple):
                        return tuple(ast.literal_eval(generator.iter))
    if EVIDENCE.exists():return tuple(d.read(EVIDENCE).get('guard_fragments_0160d',[]))
    raise RuntimeError('0160d rejection guard unavailable')


@lru_cache(maxsize=1)
def bundled_glyphs():
    from fontTools.ttLib import TTFont
    glyphs=set()
    for name in ('NEXON_Maplestory_Light.otf','NEXON_Maplestory_Bold.otf','NotoSansCJKkr-Regular.otf'):
        font=TTFont(ROOT/'assets/fonts'/name)
        glyphs.update(font.getBestCmap());font.close()
    return glyphs


def errors(row, text, glossary):
    issues = d.static_errors(row,text,glossary)
    if not isinstance(text,str):return issues
    if any(fragment in text for fragment in rejected_fragments_0160d()):issues.append('0160d user-rejected forced phrase repeated')
    if any(ord(c)<32 and c not in '\n\t\r' for c in text): issues.append('control character')
    if any(unicodedata.category(c)=='Cf' and c not in row['text'] for c in text):issues.append('invisible formatting character inserted')
    if text!=row['text']:
        unsupported={ord(c) for c in text if c not in row['text'] and c!='\n' and ord(c) not in bundled_glyphs()}
        if unsupported:issues.append('unsupported bundled glyph: '+','.join(f'U+{c:04X}' for c in sorted(unsupported)))
        rejected=frozen_template()[0]['bad_examples_0160c_editorial_do_not_imitate']
        rejected_strings=[v for v in rejected.values() if isinstance(v,str)]
        if any(s in text for s in rejected_strings): issues.append('rejected editorial phrase')
        before=widths(row['text'],row['locale']);after=widths(text,row['locale'])
        over=[n for n in before if after[n]>before[n]+.001]
        if over:issues.append('font width exceeds own original at sizes '+','.join(map(str,over)))
        rejected_path=OUT/'runtime_rejections.json'
        if rejected_path.exists():
            for rejection in d.read(rejected_path).get(row.get('output_key',''),[]):
                if rejection['text']==text:issues.append(rejection['reason'])
    return issues


def request(payload, ev, scene, attempt, deadline, journal_path=EVIDENCE):
    key=os.environ.get('GEMINI_API_KEY','')
    if not key:raise RuntimeError('Missing GEMINI_API_KEY; value never recorded')
    for retry in range(8):
        if time.time()>deadline:raise TimeoutError('Six-hour deadline')
        req=urllib.request.Request('https://generativelanguage.googleapis.com/v1beta/'+MODEL+':generateContent',data=json.dumps(payload,ensure_ascii=False).encode('utf-8'),headers={'x-goog-api-key':key,'Content-Type':'application/json'})
        started=time.monotonic()
        try:
            with urllib.request.urlopen(req,timeout=min(600,max(1,deadline-time.time()))) as response: raw=response.read().decode('utf-8')
            if key in raw:raise RuntimeError('Credential present in response; refusing persistence')
            return raw,round(time.monotonic()-started,3)
        except urllib.error.HTTPError as exc:
            record={'scene':scene,'attempt':attempt,'transport_retry':retry,'http_status':exc.code,'at':now()}
            ev['transport_errors'].append(record);save(journal_path,ev)
            print('HTTP retry '+json.dumps(record),flush=True)
            if exc.code not in (402,408,429,500,502,503,504):raise RuntimeError('Nonretryable API HTTP '+str(exc.code)) from None
        except (urllib.error.URLError,TimeoutError,ConnectionError) as exc:
            ev['transport_errors'].append({'scene':scene,'attempt':attempt,'transport_retry':retry,'type':type(exc).__name__,'at':now()});save(journal_path,ev)
        # Background worker waits in small increments; the controlling agent polls.
        delay=min(120,2**(retry+1))
        until=min(time.time()+delay,deadline)
        while time.time()<until: time.sleep(min(1,until-time.time()))
    raise RuntimeError('API transport retries exhausted; scene remains pending')


@lru_cache(maxsize=128)
def evidence_file(path):
    return d.read(ROOT/path)


def expand_call(call):
    if 'evidence_path' not in call:return call
    path=ROOT/call['evidence_path']
    assert hashlib.sha256(path.read_bytes()).hexdigest()==call['evidence_file_sha256']
    full=dict(evidence_file(call['evidence_path'])['calls'][call['index_in_file']])
    full.update({k:v for k,v in call.items() if k not in ('evidence_path','evidence_file_sha256','index_in_file')})
    return full


def extract(call):
    call=expand_call(call)
    parsed=json.loads(call['raw_response_utf8'])
    assert parsed.get('modelVersion')=='gemini-4-argon','Unexpected model'
    candidate=parsed['candidates'][0]
    generated=''.join(p.get('text','') for p in candidate['content']['parts'] if not p.get('thought',False))
    values=json.loads(generated)['lines']
    assert candidate.get('finishReason')=='STOP','Incomplete response'
    assert len(values)==len({v['key'] for v in values}),'Duplicate keys'
    return {v['key']:v['text'] for v in values},generated


def run():
    manifest=d.read(OUT/'manifest.json');ev=d.read(EVIDENCE)
    deadline=datetime.datetime.fromisoformat(ev['started_at']).timestamp()+6*3600-300
    selected={r['key']:r for r in ev['selected']}
    for row in manifest:
        if row.get('duplicate_of') in selected and row['output_key'] not in selected:
            origin=selected[row['duplicate_of']]
            selected[row['output_key']]={**origin,'key':row['output_key'],'duplicate_of':row['duplicate_of']}
    ev['selected']=list(selected.values())
    if not ev.get('pilot_first_pass_restored'):
        restored=collections.defaultdict(dict)
        docs={r['source']:d.read(ROOT/r['source']) for r in d.read(d.SNAPSHOT)}
        for row in d.read(d.SNAPSHOT):
            source=row['source'];ptr=row['pointer'];current=d.pointer_get(docs[source],ptr)
            restored[source][ptr]=(current,row['text'])
            if '/story/' in source and ptr.endswith('/text'):
                cue=d.pointer_get(docs[source],ptr.rsplit('/',1)[0])
                if 'line' in cue:
                    prefix,sep,body=cue['line'].partition(': ')
                    assert sep and body==current
                    restored[source][ptr.rsplit('/',1)[0]+'/line']=(cue['line'],prefix+sep+row['text'])
        for source,values in restored.items():write_values(source,values)
        ev['pilot_first_pass_restored']={'at':now(),'records':156,'snapshot_sha256':hashlib.sha256(d.SNAPSHOT.read_bytes()).hexdigest()};save(EVIDENCE,ev)
        report()
        paths=list(restored)+['tools/dialogue_full.py',str(EVIDENCE.relative_to(ROOT)),str(COMPARISON.relative_to(ROOT)),str(SCOPE.relative_to(ROOT)),str(REPORT.relative_to(ROOT))]
        subprocess.run(['git','add','--',*paths],cwd=ROOT,check=True)
        subprocess.run(['git','commit','-m','Restore frozen pilot originals before Argon full application'],cwd=ROOT,check=True)
    pilot={r['key']:r for r in d.read(PILOT)['selected']}
    groups=collections.defaultdict(list)
    for row in manifest:
        if not row.get('duplicate_of'):groups[(row['chapter'],row['scene'])].append(row)
    for chapter in dict.fromkeys(r['chapter'] for r in manifest):
        chapter_rows=[r for r in manifest if r['chapter']==chapter]
        if chapter not in ev['chapters'] and all(r['output_key'] in selected for r in chapter_rows):
            apply_chapter(chapter,manifest,selected,ev)
    schema={'type':'object','properties':{'lines':{'type':'array','items':{'type':'object','properties':{'key':{'type':'string'},'text':{'type':'string'}},'required':['key','text'],'additionalProperties':False}}},'required':['lines'],'additionalProperties':False}
    template,good=frozen_template()
    def build_payload(scene,rows,requested,feedback):
        prompt={**template,'scene':scene,'full_scene_originals':rows,'good_examples_0160c_argon_draft':good,'requested':[dict(r,char_limit=len(r['text'])) for r in requested],'retry_feedback':feedback,'full_application_constraints':'Apply the same 0160d priorities. Display width in the bundled font at sizes 18..46 must also be <= the original. Preserve exact choices, actions, numbers and information. Keep originals if uncertain. Context rows, pointers and metadata are read-only.'}
        return {'contents':[{'role':'user','parts':[{'text':json.dumps(prompt,ensure_ascii=False)}]}],'generationConfig':{'responseMimeType':'application/json','responseJsonSchema':schema,'maxOutputTokens':max(8192,min(32768,len(requested)*150+4096)),'thinkingConfig':{'thinkingLevel':'medium'}}}
    def pilot_reused(row):
        pk=row['id']+'::'+row['locale']
        return pk in pilot and row['text']==pilot[pk]['original']
    def first_request(chapter,scene,rows):
        path=OUT/'pending'/(sha(scene)+'.json')
        if path.exists():return d.read(path)
        requested=[r for r in rows if r['output_key'] not in selected and not pilot_reused(r)]
        payload=build_payload(scene,rows,requested,[])
        scratch={'transport_errors':[]}
        raw,seconds=request(payload,scratch,scene,0,deadline,path.with_suffix('.errors.json'))
        saved={'raw':raw,'seconds':seconds,'payload':payload,'transport_errors':scratch['transport_errors']}
        save(path,saved)
        return saved
    work=list(groups.items());pool=concurrent.futures.ThreadPoolExecutor(max_workers=4)
    futures={};cursor=0
    def queue_next():
        nonlocal cursor
        while cursor<len(work) and len(futures)<4:
            (ch,sc),rs=work[cursor];cursor+=1
            if any(c['scene']==sc for c in ev['calls']):continue
            if not any(r['output_key'] not in selected and not pilot_reused(r) for r in rs):continue
            futures[sc]=pool.submit(first_request,ch,sc,rs)
    queue_next()
    for (chapter,scene),rows in work:
        if all(r['output_key'] in selected for r in rows):continue
        if time.time()>deadline:break
        requested=[]
        for row in rows:
            if row['output_key'] in selected:continue
            pilot_key=row['id']+'::'+row['locale']
            if pilot_key in pilot and row['text']==pilot[pilot_key]['original']:
                p=pilot[pilot_key];assert not errors(row,p['text'],ev['glossary'])
                selected[row['output_key']]={'key':row['output_key'],'text':p['text'],'source':'0160d_raw_response','pilot_key':pilot_key,'call_index':p['call_index'],'sha256_utf8':sha(p['text'])}
            else:requested.append(row)
        feedback=[];values={};last_index=None
        prior=[(i,c) for i,c in enumerate(ev['calls']) if c['scene']==scene]
        if prior:
            last_index,call=prior[-1];feedback=call.get('validation_failures',[])
            try:values,_=extract(call)
            except (AssertionError,KeyError,ValueError,TypeError,IndexError):values={}
        first_attempt=len(prior)
        if requested and (not prior or feedback):
            for attempt in range(first_attempt,3):
                if attempt==0 and scene in futures:
                    prefetched=futures.pop(scene).result();raw=prefetched['raw'];seconds=prefetched['seconds'];payload=prefetched['payload']
                    ev['transport_errors'].extend(prefetched['transport_errors']);queue_next()
                else:
                    payload=build_payload(scene,rows,requested,feedback)
                    raw,seconds=request(payload,ev,scene,attempt,deadline)
                parsed=json.loads(raw)
                if ev.get('provider_block'):
                    ev.setdefault('provider_recoveries',[]).append({'at':now(),'previous_block':ev.pop('provider_block')})
                call={'scene':scene,'chapter':chapter,'attempt':attempt,'request':payload,'raw_response_utf8':raw,'raw_response_sha256':sha(raw),'seconds':seconds,'modelVersion':parsed.get('modelVersion'),'usage':parsed.get('usageMetadata',{})}
                ev['calls'].append(call);last_index=len(ev['calls'])-1
                feedback=[];values={}
                try:
                    values,generated=extract(call);call['generated_json_text']=generated
                    if set(values)!={r['output_key'] for r in requested}: feedback.append({'reason':'exact keys/count mismatch'})
                    else:
                        for row in requested:
                            issues=errors(row,values[row['output_key']],ev['glossary'])
                            if issues:feedback.append({'key':row['output_key'],'rejected_text':values[row['output_key']],'issues':issues})
                except (AssertionError,KeyError,ValueError,TypeError,IndexError) as exc:feedback.append({'reason':'invalid/incomplete response','type':type(exc).__name__})
                call['validation_failures']=feedback;save(EVIDENCE,ev)
                print(f'ARGON {chapter} {scene} attempt={attempt} failures={len(feedback)} tokens={call["usage"].get("totalTokenCount")}',flush=True)
                if not feedback:break
        shape_failure=any('key' not in f for f in feedback)
        for row in requested:
            value=values.get(row['output_key']);issues=errors(row,value,ev['glossary'])
            fallback=shape_failure or bool(issues)
            text=row['text'] if fallback else value
            selected[row['output_key']]={'key':row['output_key'],'text':text,'source':'frozen_original_after_2_failed_retries' if fallback else 'argon_raw_response','call_index':None if fallback else last_index,'sha256_utf8':sha(text),'issues':issues}
        for row in manifest:
            if row.get('duplicate_of') in selected:
                origin=selected[row['duplicate_of']]
                selected[row['output_key']]={**origin,'key':row['output_key'],'duplicate_of':row['duplicate_of']}
        ev['selected']=list(selected.values());save(EVIDENCE,ev)
        # Chapter application is performed only once all its scenes are durable.
        chapter_rows=[r for r in manifest if r['chapter']==chapter]
        if all(r['output_key'] in selected for r in chapter_rows) and chapter not in ev['chapters']:
            apply_chapter(chapter,manifest,selected,ev)
    for chapter in dict.fromkeys(r['chapter'] for r in manifest):
        chapter_rows=[r for r in manifest if r['chapter']==chapter]
        if chapter not in ev['chapters'] and all(r['output_key'] in selected for r in chapter_rows):
            apply_chapter(chapter,manifest,selected,ev)
    pool.shutdown(wait=True)
    ev['selected']=list(selected.values());ev['updated_at']=now();save(EVIDENCE,ev)
    report()


def apply_chapter(chapter,manifest,selected,ev):
    files=collections.defaultdict(dict);scripts=collections.defaultdict(list)
    documents={s:d.read(ROOT/s) for s in {r['source'] for r in manifest if r['chapter']==chapter} if not s.endswith('.gd')}
    for row in manifest:
        if row['chapter']!=chapter:continue
        value=selected[row['output_key']]['text']
        assert sha(value)==selected[row['output_key']]['sha256_utf8']
        source=row['source'];pointer=row['pointer']
        if source.endswith('.gd'):
            scripts[source].append((row,value));continue
        current=d.pointer_get(documents[source],pointer)
        approved=[r['text'] for r in ev.get('runtime_replaced_selections',[]) if r['key']==row['output_key']]
        assert current in (row['baseline_current'],row['text'],value,*approved),(source,pointer,'unrelated modification')
        files[source][pointer]=(current,value)
        if '/story/' in source and pointer.endswith('/text'):
            parent=d.pointer_get(documents[source],pointer.rsplit('/',1)[0])
            if 'line' in parent:
                old=parent['line'];prefix,sep,body=old.partition(': ')
                assert sep and body==current,(source,pointer,'transcript does not match')
                files[source][pointer.rsplit('/',1)[0]+'/line']=(old,prefix+sep+value)
    changed=[]
    for source,values in files.items():
        if write_values(source,values):changed.append(source)
    for source,entries in scripts.items():
        # Locate literal by frozen call line, then locale ordinal. Never search /
        # replace arbitrary repeated text or alter surrounding executable code.
        path=ROOT/source;raw=path.read_bytes().decode('utf-8-sig');edits=[]
        for row,value in entries:
            a,b=loc_span(raw,row)
            old=json.loads(raw[a:b]);approved=[r['text'] for r in ev.get('runtime_replaced_selections',[]) if r['key']==row['output_key']]
            assert old in (row['text'],value,*approved)
            if old!=value:edits.append((a,b,json.dumps(value,ensure_ascii=False)))
        for a,b,v in sorted(edits,reverse=True):raw=raw[:a]+v+raw[b:]
        if edits:path.write_bytes(raw.encode('utf-8'));changed.append(source)
    ev['applied_keys']=sorted(set(ev.get('applied_keys',[]))|{r['output_key'] for r in manifest if r['chapter']==chapter})
    ev['chapters'].append(chapter);save(EVIDENCE,ev)
    report()
    paths=changed+['tools/dialogue_full.py',str(EVIDENCE.relative_to(ROOT)),str(COMPARISON.relative_to(ROOT)),str(SCOPE.relative_to(ROOT)),str(REPORT.relative_to(ROOT))]
    subprocess.run(['git','add','--',*paths],cwd=ROOT,check=True)
    subprocess.run(['git','commit','-m','Polish Argon dialogue: '+chapter],cwd=ROOT,check=True)
    print('CHAPTER_COMMITTED '+chapter+' '+git('rev-parse','HEAD'),flush=True)


def checkpoint_selected():
    """Apply durable passing responses and approved pilot rows without any API."""
    ev=d.read(EVIDENCE);manifest=d.read(OUT/'manifest.json');selected={r['key']:r for r in ev['selected']}
    by_key={r['output_key']:r for r in manifest};known={c['raw_response_sha256'] for c in ev['calls']}
    for path in sorted((OUT/'pending').glob('*.json')):
        saved=d.read(path)
        if 'raw' not in saved and 'transport_errors' in saved:
            existing={json.dumps(r,sort_keys=True) for r in ev['transport_errors']}
            ev['transport_errors'].extend(r for r in saved['transport_errors'] if json.dumps(r,sort_keys=True) not in existing)
        if 'raw' not in saved or sha(saved['raw']) in known:continue
        parsed=json.loads(saved['raw']);prompt=json.loads(saved['payload']['contents'][0]['parts'][0]['text']);rows=prompt['requested']
        call={'scene':prompt['scene'],'chapter':by_key[rows[0]['output_key']]['chapter'],'attempt':0,'request':saved['payload'],'raw_response_utf8':saved['raw'],'raw_response_sha256':sha(saved['raw']),'seconds':saved['seconds'],'modelVersion':parsed.get('modelVersion'),'usage':parsed.get('usageMetadata',{}),'recovered_from_completed_prefetch':True}
        values,generated=extract(call);call['generated_json_text']=generated
        feedback=[]
        if set(values)!={r['output_key'] for r in rows}:feedback.append({'reason':'exact keys/count mismatch'})
        else:
            for row in rows:
                issues=errors(row,values[row['output_key']],ev['glossary'])
                if issues:feedback.append({'key':row['output_key'],'rejected_text':values[row['output_key']],'issues':issues})
        call['validation_failures']=feedback;ev['calls'].append(call);known.add(call['raw_response_sha256'])
        if not feedback:
            for row in rows:
                value=values[row['output_key']]
                selected[row['output_key']]={'key':row['output_key'],'text':value,'source':'argon_raw_response','call_index':len(ev['calls'])-1,'sha256_utf8':sha(value),'issues':[]}
    pilot={r['key']:r for r in d.read(PILOT)['selected']}
    for row in manifest:
        pk=row['id']+'::'+row['locale']
        if row['output_key'] not in selected and pk in pilot and row['text']==pilot[pk]['original']:
            p=pilot[pk];assert not errors(row,p['text'],ev['glossary'])
            selected[row['output_key']]={'key':row['output_key'],'text':p['text'],'source':'0160d_raw_response','pilot_key':pk,'call_index':p['call_index'],'sha256_utf8':sha(p['text'])}
    for row in manifest:
        if row.get('duplicate_of') in selected:
            origin=selected[row['duplicate_of']];selected[row['output_key']]={**origin,'key':row['output_key'],'duplicate_of':row['duplicate_of']}
    applied=set(ev.get('applied_keys',[]))|{r['output_key'] for r in manifest if r['chapter'] in ev['chapters']}
    ev['applied_keys']=sorted(applied);ev['selected']=list(selected.values())
    rows=[dict(r,chapter='CHECKPOINT_PARTIAL') for r in manifest if r['output_key'] in selected and r['output_key'] not in applied]
    ev['provider_block']=d.read(OUT/'provider-error-detail.json') if (OUT/'provider-error-detail.json').exists() else {'http_status':402}
    save(EVIDENCE,ev)
    if rows:apply_chapter('CHECKPOINT_PARTIAL',rows,selected,ev)
    else:report()
    print('CHECKPOINT_APPLIED '+str(len(rows)),flush=True)


def sync_aliases():
    """Copy exact Argon strings to new Korean lookup keys; retain compatibility."""
    ev=d.read(EVIDENCE);manifest=d.read(OUT/'manifest.json');selected={r['key']:r for r in ev['selected']}
    by_original=collections.defaultdict(set)
    for row in manifest:
        if row['locale']=='ko' and row['output_key'] in selected:
            value=selected[row['output_key']]['text']
            if value!=row['text']:by_original[row['text']].add(value)
    additions=collections.defaultdict(dict);records=[]
    for row in manifest:
        if not row.get('alias_ko_uid') or row['output_key'] not in selected:continue
        lookup=row['pointer'].split('/',2)[2].replace('~1','/').replace('~0','~')
        parent=row['pointer'].rsplit('/',1)[0]
        for ko in by_original.get(lookup,()):
            value=selected[row['output_key']]['text']
            additions[(row['source'],parent)][ko]=value
            records.append({'source':row['source'],'parent':parent,'original_lookup':lookup,'lookup':ko,'text':value,'key':row['output_key'],'sha256_utf8':sha(value)})
    changes=[]
    for (source,parent),items in additions.items():
        path=ROOT/source;raw=path.read_bytes().decode('utf-8-sig');doc=json.loads(raw);target=d.pointer_get(doc,parent)
        missing={k:v for k,v in items.items() if k not in target}
        conflicts=[k for k,v in items.items() if k in target and target[k]!=v]
        if conflicts:raise RuntimeError('Lookup collision: '+source+' '+str(len(conflicts)))
        if not missing:continue
        locations=spans(raw)
        endpoints=[b for p,(a,b,v) in locations.items() if p.startswith(parent+'/') and '/' not in p[len(parent)+1:]]
        assert endpoints,'No lookup insertion point'
        at=max(endpoints)
        insertion=''.join(',\n    '+json.dumps(k,ensure_ascii=False)+': '+json.dumps(v,ensure_ascii=False) for k,v in sorted(missing.items()))
        raw=raw[:at]+insertion+raw[at:];assert json.loads(raw)
        path.write_bytes(raw.encode('utf-8'));changes.append(source)
    ev['lookup_aliases']=records;ev['checks']['lookup_aliases']={'added':len(records),'collisions':0};save(EVIDENCE,ev);report()
    if changes:
        subprocess.run(['git','add','--',*changes,str(EVIDENCE.relative_to(ROOT)),str(COMPARISON.relative_to(ROOT)),str(REPORT.relative_to(ROOT)),'tools/dialogue_full.py'],cwd=ROOT,check=True)
        subprocess.run(['git','commit','-m','Preserve translated lookups for Argon dialogue'],cwd=ROOT,check=True)


def repair_runtime():
    """Return actual layout failure reasons to Argon within the same retry cap."""
    metrics=d.read(OUT/'final_metrics.json');ev=d.read(EVIDENCE);manifest=d.read(OUT/'manifest.json')
    selected={r['key']:r for r in ev['selected']};by_uid={r['source']+'|'+r['pointer']+'|'+r['locale']:r for r in manifest}
    reject=d.read(OUT/'runtime_rejections.json') if (OUT/'runtime_rejections.json').exists() else {}
    keys={v['key']:'Godot shaped width exceeds own frozen original' for v in metrics['width_failures']}
    for v in metrics['violations']:
        locale=v['case'].split('|')[1];row=by_uid.get(v['source']+'|'+v['pointer']+'|'+locale)
        if row:keys[row['output_key']]='0121b rendered overflow: '+v['reason']
    for row in manifest:
        if row['output_key'] in keys and row.get('duplicate_of'):
            keys.setdefault(row['duplicate_of'],keys[row['output_key']])
    for row in manifest:
        if row.get('duplicate_of') in keys:
            keys.setdefault(row['output_key'],keys[row['duplicate_of']])
    affected=[]
    for row in manifest:
        if row['output_key'] not in keys:continue
        prior=selected[row['output_key']]
        if prior['text']==row['text']:continue
        reject.setdefault(row['output_key'],[]).append({'text':prior['text'],'reason':keys[row['output_key']]})
        ev.setdefault('runtime_replaced_selections',[]).append(prior)
        affected.append(row)
        del selected[row['output_key']]
        for call in reversed(ev['calls']):
            if call['scene']==row['scene']:
                call.setdefault('runtime_validation_failures',[]).append({'key':row['output_key'],'rejected_text':prior['text'],'issues':[keys[row['output_key']]]})
                call.setdefault('validation_failures',[]).append(call['runtime_validation_failures'][-1]);break
    ev['selected']=list(selected.values())
    ev['chapters']=[c for c in ev['chapters'] if c not in {r['chapter'] for r in affected}]
    save(OUT/'runtime_rejections.json',reject);save(EVIDENCE,ev)
    print('RUNTIME_REPAIR '+str(len(affected)),flush=True)
    if affected:run()


def defer_runtime_for_credit_block():
    """Restore failed candidates verbatim; unexhausted retries remain pending."""
    metrics=d.read(OUT/'final_metrics.json');ev=d.read(EVIDENCE);manifest=d.read(OUT/'manifest.json')
    selected={r['key']:r for r in ev['selected']};by_key={r['output_key']:r for r in manifest}
    rejected=d.read(OUT/'runtime_rejections.json') if (OUT/'runtime_rejections.json').exists() else {}
    keys=set(v['key'] for v in metrics['width_failures']);files=collections.defaultdict(dict)
    for key in keys:
        row=by_key[key];prior=selected[key]
        reason='Godot shaped width exceeds own frozen original'
        rejected.setdefault(key,[]).append({'text':prior['text'],'reason':reason})
        ev.setdefault('runtime_replaced_selections',[]).append(prior)
        calls=[c for c in ev['calls'] if c['scene']==row['scene']]
        feedback={'key':key,'rejected_text':prior['text'],'issues':[reason]}
        calls[-1].setdefault('validation_failures',[]).append(feedback)
        calls[-1].setdefault('runtime_validation_failures',[]).append(feedback)
        current=d.pointer_get(d.read(ROOT/row['source']),row['pointer']);assert current==prior['text']
        files[row['source']][row['pointer']]=(current,row['text'])
        if len(calls)>=3:
            selected[key]={'key':key,'text':row['text'],'source':'frozen_original_after_2_failed_retries','call_index':None,'sha256_utf8':sha(row['text']),'issues':[reason]}
        else:
            del selected[key]
            ev['applied_keys']=[k for k in ev.get('applied_keys',[]) if k!=key]
            ev['chapters']=[c for c in ev['chapters'] if c!=row['chapter']]
            ev.setdefault('pending_runtime_rewrites',[]).append({'key':key,'scene':row['scene'],'reason':reason,'remaining_content_retries':3-len(calls),'provider_block':'HTTP 402 prepaid credits depleted'})
    for source,values in files.items():write_values(source,values)
    ev['selected']=list(selected.values());ev['checks']['runtime_deferred']={'restored_originals':len(keys),'pending':len(ev.get('pending_runtime_rewrites',[])),'at':now()}
    save(OUT/'runtime_rejections.json',rejected);save(EVIDENCE,ev);report()
    paths=list(files)+['tools/dialogue_full.py',str(EVIDENCE.relative_to(ROOT)),str(COMPARISON.relative_to(ROOT)),str(REPORT.relative_to(ROOT))]
    subprocess.run(['git','add','--',*paths],cwd=ROOT,check=True)
    subprocess.run(['git','commit','-m','Retain original dialogue after runtime width checks'],cwd=ROOT,check=True)
    print('RUNTIME_DEFERRED '+str(len(keys)),flush=True)


def verify():
    ev=d.read(EVIDENCE);manifest=d.read(OUT/'manifest.json');selected={r['key']:r for r in ev['selected']}
    pilot={r['key']:r for r in d.read(PILOT)['selected']}
    assert hashlib.sha256(INVENTORY.read_bytes()).hexdigest()==ev['inventory_sha256']
    assert hashlib.sha256(PILOT.read_bytes()).hexdigest()==ev['pilot3_sha256']
    assert ev['rules_0160d']==frozen_template()[0]['instructions']
    assert all(n<=3 for n in collections.Counter(c['scene'] for c in ev['calls']).values()),'Scene retry cap exceeded'
    decoded={}
    documents={s:d.read(ROOT/s) for s in {r['source'] for r in manifest} if not s.endswith('.gd')}
    for i,call in enumerate(ev['calls']):
        call=expand_call(call)
        assert sha(call['raw_response_utf8'])==call['raw_response_sha256']
        parsed=json.loads(call['raw_response_utf8']);assert parsed['modelVersion']=='gemini-4-argon'
        assert parsed.get('usageMetadata',{})==call['usage']
        try:decoded[i]=extract(call)[0]
        except (AssertionError,KeyError,ValueError,TypeError,IndexError):decoded[i]={}
    count=0
    for row in manifest:
        if row['output_key'] not in selected:continue
        r=selected[row['output_key']];assert sha(r['text'])==r['sha256_utf8']
        assert not errors(row,r['text'],ev['glossary']),(row['uid'],'validation')
        if r['source']=='argon_raw_response':assert decoded[r['call_index']][r.get('duplicate_of',r['key'])]==r['text']
        elif r['source']=='0160d_raw_response':
            p=pilot[r['pilot_key']];assert p['text']==r['text']
            call=d.read(PILOT)['calls'][p['call_index']];assert sha(call['raw_response_utf8'])==call['raw_response_sha256'];assert extract(call)[0][p['key']]==r['text']
        else:assert r['text']==row['text']
        if (row['chapter'] in ev['chapters'] or row['output_key'] in ev.get('applied_keys',[])) and not row['source'].endswith('.gd'):
            assert d.pointer_get(documents[row['source']],row['pointer'])==r['text']
        count+=1
    ev['checks']['exact_provenance']={'verified_records':count,'failures':0,'at':now()};save(EVIDENCE,ev)
    print('EXACT_PROVENANCE_PASS '+str(count),flush=True)


def shard_evidence():
    """Archive verbatim payloads by chapter, keeping the evidence index compact."""
    ev=d.read(EVIDENCE);groups=collections.defaultdict(list)
    ev['guard_fragments_0160d']=list(rejected_fragments_0160d())
    manifest=d.read(OUT/'manifest.json');by_key={r['output_key']:r for r in manifest}
    ev['frozen_manifest']=manifest
    for selected in ev['selected']:
        row=by_key[selected['key']]
        selected.update({k:row[k] for k in ('uid','id','locale','scene','speaker','chapter','pointer')})
        selected['source_file']=row['source'];selected['original']=row['text']
    for i,call in enumerate(ev['calls']):groups[call['chapter']].append((i,expand_call(call)))
    summaries=list(ev['calls']);files=[]
    for chapter,entries in groups.items():
        path=DOC/'v131_dialogue_full_evidence'/(chapter+'.json')
        save(path,{'workstream_id':ev['workstream_id'],'chapter':chapter,'calls':[c for i,c in entries]})
        relative=path.relative_to(ROOT).as_posix();digest=hashlib.sha256(path.read_bytes()).hexdigest()
        files.append({'path':relative,'sha256':digest,'calls':len(entries)})
        for n,(i,call) in enumerate(entries):
            summaries[i]={k:v for k,v in call.items() if k not in ('request','raw_response_utf8','generated_json_text')}
            summaries[i].update(evidence_path=relative,evidence_file_sha256=digest,index_in_file=n)
    ev['calls']=summaries;ev['evidence_files']=files;save(EVIDENCE,ev)
    evidence_file.cache_clear()
    print('SHARDED_EVIDENCE '+str(len(files))+' chapters / '+str(len(summaries))+' calls',flush=True)


def verify_structure(allow_pending=False):
    """All non-prose JSON and all executable GD structure must stay identical."""
    ev=d.read(EVIDENCE);manifest=d.read(OUT/'manifest.json');selected={r['key']:r for r in ev['selected']}
    if not allow_pending:assert len(selected)==len(manifest),'Unprocessed text remains'
    rows_by_file=collections.defaultdict(list)
    for row in manifest:rows_by_file[row['source']].append(row)
    checked=0;mirror_checks=0;mirrors=[]
    for source,rows in rows_by_file.items():
        frozen=(OUT/'original_files'/source).read_bytes().decode('utf-8-sig')
        current=(ROOT/source).read_bytes().decode('utf-8-sig')
        if source.endswith('.gd'):
            replacements=[]
            for row in rows:
                a,b=loc_span(current,row);old_a,old_b=loc_span(frozen,row)
                expected=selected.get(row['output_key'],{'text':row['text']})['text']
                assert json.loads(current[a:b])==expected,(source,row['pointer'],'inline output is not exact response')
                replacements.append((a,b,frozen[old_a:old_b]))
            normalized=current
            for a,b,text in sorted(replacements,reverse=True):normalized=normalized[:a]+text+normalized[b:]
            assert normalized==frozen,(source,'unselected literals or executable structure changed')
            checked+=1;continue
        before=json.loads(frozen);after=json.loads(current);actual=json.loads(current)
        for row in rows:
            pointer=row['pointer'];base=d.pointer_get(before,pointer)
            expected=selected.get(row['output_key'],{'text':row['text']})['text']
            assert d.pointer_get(after,pointer)==expected,(source,pointer,'not selected exact output')
            d.pointer_set(after,pointer,base)
            if '/story/' in source and pointer.endswith('/text'):
                parent_pointer=pointer.rsplit('/',1)[0]
                prior=d.pointer_get(before,parent_pointer);new=d.pointer_get(after,parent_pointer)
                if 'line' in prior:
                    prefix,sep,body=prior['line'].partition(': ')
                    assert new['line']==prefix+sep+expected,(source,pointer,'mirror')
                    chosen=selected.get(row['output_key'],{'source':'pending_original','call_index':None})
                    mirrors.append({'uid':source+'|'+parent_pointer+'/line|'+row['locale'],'key':row['output_key']+'::mirror','body_key':row['output_key'],'id':row['id'],'speaker':row['speaker'],'scene':row['scene'],'chapter':row['chapter'],'locale':row['locale'],'source_file':source,'pointer':parent_pointer+'/line','original':prefix+sep+row['text'],'text':new['line'],'immutable_prefix':prefix+sep,'sha256_utf8':sha(new['line']),'body_sha256_utf8':sha(expected),'provenance':'transcript_mirror_of_'+chosen['source'],'call_index':chosen.get('call_index'),'status':'pending_original' if chosen['source']=='pending_original' else 'applied'})
                    new['line']=prior['line'];mirror_checks+=1
        for alias in ev.get('lookup_aliases',[]):
            if alias['source']!=source:continue
            old_parent=d.pointer_get(before,alias['parent']);new_parent=d.pointer_get(after,alias['parent'])
            assert d.pointer_get(actual,alias['parent'])[alias['lookup']]==alias['text'] and sha(alias['text'])==alias['sha256_utf8']
            if alias['lookup'] not in old_parent:new_parent.pop(alias['lookup'],None)
        assert before==after,(source,'non-dialogue JSON data changed')
        checked+=1
    preexisting=d.read(OUT/'preexisting_import_hashes.json')
    assert all(hashlib.sha256((ROOT/p).read_bytes()).hexdigest()==h for p,h in preexisting.items()),'Preexisting imports changed'
    ev['transcript_mirrors']=mirrors
    ev['checks']['structure']={'sources_checked':checked,'transcript_mirrors':mirror_checks,'non_dialogue_changes':0,'preexisting_imports_preserved':len(preexisting),'includes_pending_originals':allow_pending,'at':now()};save(EVIDENCE,ev)
    print('STRUCTURE_PASS '+str(checked)+' sources, '+str(mirror_checks)+' mirrors',flush=True)


def report():
    ev=d.read(EVIDENCE);manifest=d.read(OUT/'manifest.json');selected={r['key']:r for r in ev['selected']}
    usage=collections.Counter()
    for c in ev['calls']:
        for k,v in c['usage'].items():
            if isinstance(v,int):usage[k]+=v
    ev['usage_totals']=dict(usage)
    ev['pricing'].update(cached_input_usd_per_million=0.1,cache_price_source='https://ai.google.dev/gemini-api/docs/pricing',note='Usage-based estimate, not invoice. Reported implicit-cache tokens discounted at $0.10/M; no explicit cache created.')
    ev['cost_estimate_usd_without_cache_discount']=round((usage.get('promptTokenCount',0)*2+(usage.get('candidatesTokenCount',0)+usage.get('thoughtsTokenCount',0))*10)/1e6,6)
    cached=usage.get('cachedContentTokenCount',0)
    ev['cost_estimate_usd']=round(((usage.get('promptTokenCount',0)-cached)*2+cached*0.1+(usage.get('candidatesTokenCount',0)+usage.get('thoughtsTokenCount',0))*10)/1e6,6)
    stats={};groups=collections.defaultdict(list)
    with COMPARISON.open('w',encoding='utf-8-sig',newline='') as f:
        w=csv.DictWriter(f,fieldnames=['uid','key','id','speaker','scene','chapter','locale','source_file','pointer','representation','original','selected','original_chars','selected_chars','changed','status','provenance','call_index','sha256_utf8','body_sha256_utf8']);w.writeheader()
        for row in manifest:
            r=selected.get(row['output_key']);value=row['text'] if r is None else r['text']
            w.writerow({'uid':row['uid'],'key':row['output_key'],'id':row['id'],'speaker':row['speaker'],'scene':row['scene'],'chapter':row['chapter'],'locale':row['locale'],'source_file':row['source'],'pointer':row['pointer'],'representation':'body','original':row['text'],'selected':value,'original_chars':len(row['text']),'selected_chars':len(value),'changed':value!=row['text'],'status':'pending' if r is None else 'applied' if row['chapter'] in ev['chapters'] or row['output_key'] in ev.get('applied_keys',[]) else 'generated','provenance':'' if r is None else r['source'],'call_index':'' if r is None else r.get('call_index'),'sha256_utf8':'' if r is None else r['sha256_utf8'],'body_sha256_utf8':'' if r is None else r['sha256_utf8']})
            if r:groups[row['scene']].append((row,r))
        for mirror in ev.get('transcript_mirrors',[]):
            w.writerow({**{k:mirror[k] for k in ('uid','key','id','speaker','scene','chapter','locale','source_file','pointer','original','provenance','call_index','sha256_utf8','body_sha256_utf8')},'representation':'transcript_mirror','selected':mirror['text'],'original_chars':len(mirror['original']),'selected_chars':len(mirror['text']),'changed':mirror['original']!=mirror['text'],'status':mirror.get('status','applied')})
    for locale in d.LANGS:
        rs=[r for r in manifest if r['locale']==locale];done=[r for r in rs if r['output_key'] in selected]
        changed=sum(selected[r['output_key']]['text']!=r['text'] for r in done)
        stats[locale]={'total':len(rs),'processed':len(done),'changed':changed,'unchanged':len(done)-changed,'changed_percent':round(100*changed/len(done),2) if done else 0,'unchanged_percent':round(100*(len(done)-changed)/len(done),2) if done else 0}
    ev['statistics']=stats;save(EVIDENCE,ev)
    pending=sorted({r['chapter'] for r in manifest if r['output_key'] not in selected})
    pending_runtime={r['key'] for r in ev.get('pending_runtime_rewrites',[])}
    with REMAINING.open('w',encoding='utf-8-sig',newline='') as remaining_file:
        pending_writer=csv.DictWriter(remaining_file,fieldnames=['uid','key','id','scene','chapter','locale','source_file','pointer','reason','successful_scene_responses','remaining_content_retries']);pending_writer.writeheader()
        scene_counts=collections.Counter(c['scene'] for c in ev['calls'])
        for row in manifest:
            if row['output_key'] in selected:continue
            count=scene_counts[row['scene']]
            pending_writer.writerow({'uid':row['uid'],'key':row['output_key'],'id':row['id'],'scene':row['scene'],'chapter':row['chapter'],'locale':row['locale'],'source_file':row['source'],'pointer':row['pointer'],'reason':'runtime_font_width_pending_credit' if row['output_key'] in pending_runtime else 'not_generated_or_waiting_retry','successful_scene_responses':count,'remaining_content_retries':min(2,max(0,3-count))})
    lines=['# V131 대사 전체 적용 — 2026-10-21','', '**사용자 확인 대기.**', '', f"처리 {len(selected)}/{len(manifest)}개, 장 묶음 적용 {len(ev['chapters'])}개. Codex 대사 작성·수정 0자.", '0160d 지침·좋은 예/나쁜 예·캐릭터 성격표를 그대로 사용했다. 파일럿 동결 원문을 기준으로 아르곤 응답 문자열을 직접 적용한다.', '', '## 1. 메타데이터','', '- WORKSTREAM_ID: V131-DIALOGUE-FULL-ARGON-ONLY', '- 목표 버전: v1.3.1, 공개 버전 메타데이터 유지.', f"- 브랜치: `{ev['branch']}` / 기준 SHA: `{ev['base_sha']}`.", '- main=origin/main=원격 main: d0e9436ff030ac2b3df330d0f4b9e6cdd0532b67 (시작 시 읽기 전용 ls-remote 대조).', '- 마지막 커밋: 이 문서를 포함한 `git log -1`로 확인. 로컬 커밋만, push·병합·태그·Steam 변경 없음.', '', '## 2. 목표와 범위','', '0160a 인벤토리의 스토리·캐릭터 대사·튜토리얼 문장을 장면 단위로 호출한다. 이름·화자·기술 필드·과거 원문 기록은 고정한다.', '[59,114행 범위 판정](V131_DIALOGUE_FULL_SCOPE_2026-10-21.csv), [전체 대조](V131_DIALOGUE_FULL_COMPARISON_2026-10-21.csv), [요청·응답·해시 증거](V131_DIALOGUE_FULL_EVIDENCE_2026-10-21.json).', '', '## 3. 완료한 작업·통계','', '| 언어 | 대상 | 처리 | 변경 | 원문 유지 | 변경률 |','|---|---:|---:|---:|---:|---:|']
    if len(selected)<len(manifest):
        lines[2]='**PARTIAL · 사용자 확인 대기.**'
        lines.insert(6,f"남은 문장 {len(manifest)-len(selected):,}개. 현재 적용분은 전체 적용 완료로 판정하지 않는다.")
        if ev.get('provider_block'):lines.insert(7,'추가 생성 차단: HTTP 402 / 선불 크레딧 소진. 지수 대기 재시도 후 동일 응답. 충전 확인 후 같은 모델로 재개한다.')
    for lang,s in stats.items():lines.append(f"| {lang} | {s['total']} | {s['processed']} | {s['changed']} | {s['unchanged']} | {s['changed_percent']}% |")
    lines+=['','처리분 원문 유지율: '+', '.join(lang+' '+str(s['unchanged_percent'])+'%' for lang,s in stats.items())+'.']
    thinking=str(usage['thoughtsTokenCount']) if 'thoughtsTokenCount' in usage else '별도 필드 미보고'
    lines+=['',f"- 호출 {len(ev['calls'])}회 / 입력 {usage.get('promptTokenCount',0):,} / 출력 {usage.get('candidatesTokenCount',0):,} / thinking: {thinking}. 암묵 캐시 {cached:,}토큰.",f"- 추정 비용 ${ev['cost_estimate_usd']:.6f}. [공식 단가](https://ai.google.dev/gemini-api/docs/pricing) 2026-10-21 확인, 보고된 캐시 할인 반영·실제 청구액 아님.",'', '## 4. 변경 파일','', '변경 소스·JSON 포인터·응답 출처는 전체 대조 CSV에 기록한다. 대사 외 게임 규칙·밸런스·저장 형식·이미지·오디오 변경 없음.', '', '## 5. 그래픽 및 오디오','', '생성·수정 없음. SOURCE.md 해당 없음.', '', '## 6. 검증','', '기계 검사 실패는 이유와 함께 최대 2회 재요청하고, 최종 실패 줄은 동결 원문을 유지한다. 응답 문자열의 UTF-8 SHA-256을 직접 대조한다.', '']
    lines += ['```json',json.dumps(ev['checks'],ensure_ascii=False,indent=2),'```','','- Review task ID: NOT_REQUESTED','- Reviewed SHA: 검증 완료 뒤 기록','- Review range: 검증 완료 뒤 기록','- Remaining P1/P2: N/A','- Final review result: IN_PROGRESS','','## 7. 미해결 항목과 제한','', '자연스러움·위트는 아르곤 지침과 사용자 최종 확인에 따른다. 자동 검사는 문학적 품질을 보장하지 않는다.','', '## 8. 다음 작업','', '남은 장 묶음: '+(', '.join(pending) if pending else '없음')+'.', '전체 적용 후 0121b 3언어×해상도×배율, 대화 소유권·DAY1~30 headless, 실제 EXE 6장 확인.','헤드의 별도 병합 지시 전까지 사용자 확인 대기.','','## 9. 작업 트리','', '기존 import3개 보존·스테이징 제외. tmp/v131_text/full/ 산출물 커밋 제외. 키 값·키 해시·키 길이 기록 없음.','','## 10. 장면별 대표 비교','']
    for scene,rs in groups.items():
        changed_count=sum(row['text']!=r['text'] for row,r in rs)
        lines.extend(['',f'### {scene} · 변경 {changed_count}/{len(rs)}',''])
        # Copy exact evidence strings; never summarize or re-author dialogue.
        for row,r in (sorted(rs,key=lambda v:(v[0]['text']==v[1]['text'],v[0]['locale']!='ko',v[0]['pointer']))[:3]):
            lines.extend([f"- `{row['id'] or row['output_key']}` ({row['locale']})",'  - 원문: '+row['text'].replace('\n','<br>'),'  - 아르곤: '+r['text'].replace('\n','<br>')])
    if ev.get('reviewed_sha'):
        replacements={'- Reviewed SHA: 검증 완료 뒤 기록':'- Reviewed SHA: '+ev['reviewed_sha'],'- Review range: 검증 완료 뒤 기록':'- Review range: '+ev.get('review_base_sha',ev['base_sha'])+'..'+ev['reviewed_sha'],'- Final review result: IN_PROGRESS':'- Final review result: '+ev.get('final_review_result','IN_PROGRESS')}
        lines=[replacements.get(line,line) for line in lines]
    REPORT.write_text('\n'.join(lines)+'\n',encoding='utf-8')
    print(json.dumps({'processed':len(selected),'total':len(manifest),'calls':len(ev['calls']),'estimated_usd':ev['cost_estimate_usd'],'pending_chapters':pending},ensure_ascii=False),flush=True)


if __name__=='__main__':
    parser=argparse.ArgumentParser();parser.add_argument('phase',choices=['prepare','run','verify','report','supplement','sync-aliases','repair-runtime','defer-runtime','verify-structure','verify-structure-partial','shard-evidence','checkpoint-selected']);args=parser.parse_args()
    {'prepare':prepare,'run':run,'verify':verify,'report':report,'supplement':supplement,'sync-aliases':sync_aliases,'repair-runtime':repair_runtime,'defer-runtime':defer_runtime_for_credit_block,'verify-structure':verify_structure,'verify-structure-partial':lambda:verify_structure(True),'shard-evidence':shard_evidence,'checkpoint-selected':checkpoint_selected}[args.phase]()
