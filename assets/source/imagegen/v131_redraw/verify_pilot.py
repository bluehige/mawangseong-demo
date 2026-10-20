"""Artifact integrity checks only; deliberately never starts Godot."""
from pathlib import Path
from collections import Counter
from PIL import Image
import numpy as np
import json, re, hashlib

ROOT=Path(__file__).resolve().parents[4]
SRC=Path(__file__).resolve().parent
ids=('goblin','imp','bridge_troll')
calls=json.loads((SRC/'generation-calls.json').read_text(encoding='utf-8'))['calls']
assert len(calls)==7
for s in ids:
    assert sum(c['species']==s and c['kind']=='attack six-frame whole row' for c in calls)==1
for c in calls:
    assert c['transparent_background'] is True
    assert hashlib.sha256(Path(c['output_path']).read_bytes()).digest()==hashlib.sha256((ROOT/c['archived_as']).read_bytes()).digest()

owners=Counter(); alpha=[]; policy=[]
for doc in SRC.glob('*/SOURCE.md'):
    t=doc.read_text(encoding='utf-8')
    for key in ('Generation model','Generated date','Target version','Source image path','Runtime image path'):
        assert f'- {key}:' in t, (doc,key)
    assert '- Generation model: GPT internal image generation' in t
    assert '- Generated date: 2026-10-20' in t
    assert '- Target version: v1.3.1' in t
    assert '- Runtime image path: N/A' in t
    for p in re.findall(r'^- Source image path: (.+)$',t,re.M):
        assert (ROOT/p).is_file(),p
        assert (ROOT/p).parent==doc.parent
        owners[p]+=1
    policy.append(str(doc.relative_to(ROOT)).replace('\\','/'))
for p in SRC.glob('*/*.png'):
    rel=p.relative_to(ROOT).as_posix();assert owners[rel]==1,(rel,owners[rel])
    im=Image.open(p);a=np.array(im.convert('RGBA'))[:,:,3]
    assert im.mode=='RGBA' and a.min()==0 and a.max()>=250
    alpha.append({'path':rel,'size':list(im.size),'min_alpha':int(a.min()),'max_alpha':int(a.max()),'transparent_pct':round(float((a==0).mean()*100),3)})
assert len(alpha)==10
previews=[]
for s in ids:
    for kind in ('bible','attack'):
        p=ROOT/f'tmp/v131_redraw/pilot/{s}-{kind}.png'
        im=Image.open(p);assert max(im.size)<=960
        previews.append(p.relative_to(ROOT).as_posix())
    im=Image.open(SRC/s/'attack-assembled.png');assert im.size==(1536,256)
p=ROOT/'tmp/v131_redraw/pilot/original-vs-pilot.png'
assert max(Image.open(p).size)<=960;previews.append(p.relative_to(ROOT).as_posix())
metrics=json.loads((SRC/'measurements.json').read_text(encoding='utf-8'))
assert sum(len(metrics[s]['frames']) for s in ids)==18
for s in ids:
    assert [r['phase'] for r in metrics[s]['frames']]==['anticipation']*2+['strike']+['recovery']*3
    assert metrics[s]['assembly']['per_frame_alignment'] is False
    assert metrics[s]['assembly']['per_frame_scaling'] is False
    assert metrics[s]['assembly']['alpha_threshold']==8
result={'artifact_integrity':'PASS','native_alpha':'PASS','source_mapping':'PASS (10 images, one actual source owner each)',
        'raw_copy_hashes':'PASS (7 outputs unchanged)','required_previews':previews,'alpha':alpha,
        'fixed_grid_readiness':'FAIL (all three generated strips cross equal source split lines)',
        'repository_policy_compatibility':'FAIL (source-only Runtime image path N/A is unsupported)',
        'runtime_policy_failure_documents':policy,'godot':'NOT_RUN (prohibited)','push':'NOT_RUN (prohibited)'}
(SRC/'verification.json').write_text(json.dumps(result,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
print(json.dumps({k:v for k,v in result.items() if k not in ('alpha','required_previews','runtime_policy_failure_documents')},ensure_ascii=False,indent=2))
