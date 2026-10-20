"""Offline verification of merged 0160e bytes; never writes authored dialogue.

The historical CSV includes UI literals changed on v131 before this merge.
Report those separately and require their files to match the integration base.
"""
import collections
import argparse
import csv
import json
import subprocess
import apply_claude_dialogue as source

BASE = '108b8c538b838c7605aecf2e4ca47369204d5008'
OUT = source.ROOT/'tmp/v131_redraw/final/dialogue'


def prepare_layout():
    with source.f.INVENTORY.open(encoding='utf-8-sig',newline='') as stream:
        inventory={r['uid']:r for r in csv.DictReader(stream)}
    frozen={r['uid']:r for r in source.f.d.read(source.f.d.SNAPSHOT)}
    rows,_=source.read_rows();manifest=[];selected={};docs={};scripts={};rebased=0
    for row in rows:
        if row['representation']!='body':continue
        entry=dict(inventory.get(row['uid'],{}))
        entry.update(uid=row['uid'],source=row['source_file'],pointer=row['pointer'],locale=row['locale'],
            text=row['original'],output_key=row['key'],id=row['id'],scene=row['scene'],chapter=row['chapter'])
        entry['key']=frozen.get(row['uid'],{}).get('key',
            'text' if entry['source'].endswith('.gd') else entry['pointer'].rsplit('/',1)[-1].replace('~1','/').replace('~0','~'))
        actual=source.source_value(row,docs,scripts)
        selected[row['key']]=actual
        if actual!=row['selected']:
            # These UI rows already differed before this merge; measure the
            # unchanged current literal on both sides, retaining the audit CSV.
            baseline=subprocess.check_output(['git','show',BASE+':'+entry['source']],cwd=source.ROOT)
            assert baseline.replace(b'\r\n',b'\n')==(source.ROOT/entry['source']).read_bytes().replace(b'\r\n',b'\n')
            entry['text']=actual;rebased+=1
        manifest.append(entry)
    target=source.ROOT/'tmp/v131_text/full';target.mkdir(parents=True,exist_ok=True)
    for name,value in [('manifest.json',manifest),('qa_selected.json',selected)]:
        (target/name).write_text(json.dumps(value,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
    print(json.dumps({'layout_rows':len(manifest),'unchanged_current_ui_baselines':rebased}))


def main():
    audit=source.f.d.read(source.AUDIT)
    inputs={key:value for record in audit['inputs'] for key,value in record['values'].items()}
    rows,_=source.read_rows()
    docs,scripts={},{}
    mismatches=[];issues=[];exact=0
    for row in rows:
        actual=source.source_value(row,docs,scripts)
        if row['uid'] in inputs:
            assert actual.encode('utf-8')==inputs[row['uid']].encode('utf-8')==row['selected'].encode('utf-8'),row['uid']
            exact+=1
        if actual!=row['selected']:
            mismatches.append({'uid':row['uid'],'source':row['source_file']})
            continue
        assert source.f.sha(actual)==row['sha256_utf8'],row['uid']
        old,new=row['original'],actual
        problems=[]
        if len(new)>len(old):problems.append('character_count_exceeds_original')
        if source.f.d.TOKENS.findall(new)!=source.f.d.TOKENS.findall(old):problems.append('placeholders_tags_escapes_changed')
        if old.count('\n')!=new.count('\n'):problems.append('newlines_changed')
        if new!=old and row['representation']=='body':
            before,after=source.f.widths(old,row['locale']),source.f.widths(new,row['locale'])
            if any(after[size]>before[size]+.001 for size in before):problems.append('offline_font_width_exceeds_original')
        if problems:issues.append({'uid':row['uid'],'issues':problems})
    unchanged={}
    for path in sorted({r['source'] for r in mismatches}):
        baseline=subprocess.check_output(['git','show',BASE+':'+path],cwd=source.ROOT)
        unchanged[path]=baseline.replace(b'\r\n',b'\n')==(source.ROOT/path).read_bytes().replace(b'\r\n',b'\n')
        assert unchanged[path],('New mismatch in merged dialogue',path)
    assert exact==179
    result={'integration_base':BASE,'rows':len(rows),'exact_direct_inputs':exact,
        'historical_ui_mismatches':mismatches,'historical_ui_files_unchanged':unchanged,
        'issues':issues,'issue_counts':dict(collections.Counter(p for r in issues for p in r['issues'])),
        'external_api_calls':0,'codex_authored_dialogue_characters':0}
    OUT.mkdir(parents=True,exist_ok=True)
    (OUT/'merged-verification.json').write_text(json.dumps(result,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
    print(json.dumps({k:v for k,v in result.items() if k not in ('historical_ui_mismatches','issues')},ensure_ascii=False))
    return 1 if issues else 0


if __name__=='__main__':
    parser=argparse.ArgumentParser();parser.add_argument('phase',nargs='?',default='verify',choices=('verify','layout-prepare'))
    args=parser.parse_args()
    if args.phase=='layout-prepare':prepare_layout()
    else:raise SystemExit(main())
