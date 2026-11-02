"""Collect small 0181 render evidence. No devices, stores, or player saves."""
import json
from pathlib import Path
import shutil
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
WORK = ROOT/'tmp/v133_0181'
QA = ROOT/'docs/qa'

def main():
    cases = ['after-pc-1280x720','after-pc-1920x1080',
             'after-android-2316x1080-450','after-android-3088x1440-600']
    summaries=[]
    for case in cases:
        result=json.loads((WORK/case/'result.json').read_text(encoding='utf-8'))
        assert not result['failures'], (case,result['failures'][:5])
        assert len([r for r in result['rows'] if 'locale' in r])==18, case
        assert any(r.get('glyph_pixels',0)>0 and r['outside']==0 for r in result['rows']),case
        summaries.append({'case':case,**{k:result[k] for k in ('checks','os','window','dpi')},
                          'profiles':[r for r in result['rows'] if 'locale' in r],
                          'pixels':[r for r in result['rows'] if 'glyph_pixels' in r]})
        shutil.copy2(WORK/case/'result.json',QA/('0181_'+case+'.json'))
        picture=WORK/case/'after_day1_bati.png'
        if not picture.exists(): raise FileNotFoundError(picture)
        shutil.copy2(picture,QA/('0181_'+case+'.png'))
    natural=json.loads((WORK/'after-pc-1280x720-natural-capture/result.json').read_text(encoding='utf-8'))
    assert not natural['failures']
    assert any(r.get('found_bati') for r in natural['rows'])
    shutil.copy2(WORK/'after-pc-1280x720-natural-capture/result.json',QA/'0181_natural_day1.json')
    shutil.copy2(WORK/'after-pc-1280x720-natural-capture/after_natural_day1_bati.png',QA/'0181_natural_day1_bati.png')
    shutil.copy2(WORK/'before-pc/before_day1_bati.png',QA/'0181_before_pc.png')
    shutil.copy2(WORK/'before-android-2316x1080-450/before_day1_bati.png',QA/'0181_before_android.png')
    shutil.copy2(WORK/'reference_960.jpg',QA/'0181_user_s23_before.jpg')
    # Pair the native Android screenshots, without changing their pixel content.
    before=Image.open(QA/'0181_before_android.png').convert('RGB')
    after=Image.open(QA/'0181_after-android-2316x1080-450.png').convert('RGB')
    pair=Image.new('RGB',(960,960),'#141218')
    draw=ImageDraw.Draw(pair)
    draw.text((12,5),'BEFORE: 10303 / same DAY1 Bati line',fill='white')
    pair.paste(before,(0,24)); draw.text((12,485),'AFTER: 10304 / protected frame inset',fill='white')
    pair.paste(after,(0,512)); pair.save(QA/'0181_android_before_after.jpg',quality=90)
    (QA/'0181_summary.json').write_text(json.dumps({'cases':summaries,'natural_checks':natural['checks']},ensure_ascii=False,indent=2),encoding='utf-8')
    for path in QA.glob('0181_*'):
        if path.suffix.lower() in ('.png','.jpg'):
            with Image.open(path) as picture: assert max(picture.size)<=960, str(path)
    print(json.dumps({'render_checks':sum(r['checks'] for r in summaries),'natural_checks':natural['checks'],'failures':0,'cases':len(cases)}))

if __name__=='__main__': main()
