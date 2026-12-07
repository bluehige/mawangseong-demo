"""Reproducible source census + actual rendered 1080p font distribution."""
import collections
import csv
import io
import json
from pathlib import Path
import re
import subprocess
import tarfile
from PIL import Image,ImageDraw,ImageFont

ROOT=Path(__file__).resolve().parents[1]
WORK=ROOT/'tmp/v133_0179b'
QA=ROOT/'docs/qa'
BASE='a20fc6bf471ed7ff2e87a59d40a1fa3edb8c8dde'

def source_census():
    archive=subprocess.check_output(['git','archive',BASE,'scripts','scenes','assets/ui/kit/StyleB.tres'],cwd=ROOT)
    sources={}
    with tarfile.open(fileobj=io.BytesIO(archive)) as tar:
        for member in tar.getmembers():
            if member.isfile() and Path(member.name).suffix in ['.gd','.tscn','.tres']:
                sources[member.name]=tar.extractfile(member).read().decode('utf-8-sig')
    after={p.relative_to(ROOT).as_posix():p.read_text(encoding='utf-8-sig') for folder in ['scripts','scenes','assets/ui'] for p in (ROOT/folder).rglob('*') if p.is_file() and p.suffix in ['.gd','.tscn','.tres']}
    result=[]
    for phase,files in [('before',sources),('after',after)]:
        for path,source in sorted(files.items()):
            for line,text in enumerate(source.splitlines(),1):
                kind=None
                if re.search(r'\b(?:Label|RichTextLabel|Button|OptionButton|CheckBox)\.new\(',text): kind='constructor / inherits theme'
                if re.search(r'\b(?:label|_label|rich_label|copy|kit_copy|kit_line|tray_label|label_at|button|_button|kit_button|text_button|option_button)\(',text): kind='UI factory call / inherits policy'
                if 'font_size' in text or re.search(r'const \w*(?:SIZE|SCALE)\b',text): kind='font / theme / scale expression'
                if not kind or text.lstrip().startswith('#'): continue
                result.append({'phase':phase,'file':path,'line':line,'kind':kind,'expression':text.strip()})
    path=QA/'0179b_font_source_inventory.csv'
    with path.open('w',newline='',encoding='utf-8-sig') as stream:
        writer=csv.DictWriter(stream,fieldnames=['phase','file','line','kind','expression']); writer.writeheader(); writer.writerows(result)
    return result

def cell(value): return str(value).replace('|','\\|').replace('\n',' / ')

def comparisons():
    font_path=Path('C:/Windows/Fonts/malgun.ttf')
    font=ImageFont.truetype(str(font_path),18) if font_path.exists() else ImageFont.load_default()
    for name in ['build','battle','dialogue','settings_display','codex']:
        before=WORK/'before-1920x1080'/('before_'+name+'.png')
        after=WORK/'after-1920x1080'/('after_'+name+'.png')
        if not before.exists() or not after.exists(): continue
        picture=Image.new('RGB',(800,960),'#17130f')
        draw=ImageDraw.Draw(picture)
        draw.text((16,3),'0179 이전 · '+name,font=font,fill='#dfc38e')
        draw.text((16,483),'0179b 이후 · 보통',font=font,fill='#dfc38e')
        for path,y in [(before,30),(after,510)]:
            picture.paste(Image.open(path).convert('RGB').resize((800,450),Image.Resampling.LANCZOS),(0,y))
        picture.save(QA/('0179b_compare_'+name+'.png'))
    native=WORK/'android_largest.png'
    if native.exists():
        Image.open(native).save(QA/'0179b_android_largest.png')

def main():
    QA.mkdir(exist_ok=True)
    comparisons()
    source=source_census()
    before=json.loads((WORK/'before-1920x1080/result.json').read_text(encoding='utf-8'))
    runs=[]
    for name in ['after-1920x1080/result.json','after-1280x720/result.json','android_result.json']:
        path=WORK/name
        if path.exists(): runs.append((name,json.loads(path.read_text(encoding='utf-8'))))
    all_rows=[]
    for name,data in [('before',before),*runs]:
        for row in data['rows']: all_rows.append({'run':name,**row})
    fields=list(dict.fromkeys(key for row in all_rows for key in row))
    with (QA/'0179b_font_runtime_inventory.csv').open('w',newline='',encoding='utf-8-sig') as stream:
        writer=csv.DictWriter(stream,fieldnames=fields);writer.writeheader();writer.writerows(all_rows)
    main_run=runs[0][1]
    old={}
    old_nodes=collections.defaultdict(list)
    def normalized(value): return re.sub(r'^(?:[123]|✓)\s*','',re.sub(r'\s+',' ',value).strip())
    for row in before['rows']:
        if row['locale']=='ko' and row['scale']==1.0:
            old[(row['screen'],row['text'])]=row['reference_px']
            old[(row['screen'],normalized(row['text']))]=row['reference_px']
            leaf=row['node'].split('/')[-1]
            if not leaf.startswith('@'): old_nodes[(row['screen'],leaf)].append(row)
    lines=['# 0179b 글자 크기 전수 조사와 검증','',f'기준: `{BASE}` / `codex/v133`. 제품 버전은 1.3.2 그대로이며 1.3.3 준비 작업이다.','',
           '크기는 실제 상속 테마와 최종 Canvas 변환을 읽고 1920×1080 기준으로 정규화한 px다. `font_px`는 글꼴 설정값, `reference_px`는 노드·부모 배율을 반영한 값이다. 창 축소는 기준 해상도로 환산한다. 글꼴 em 크기를 측정하며 보이는 획의 높이와 구분한다.','',
           '기본 보조 22px / 일반 본문·숫자·버튼 26px. 공통 공장은 보통 26px 이상을 사용한다. 크게 1.15× / 아주 크게 1.3×; Android 추가 1.15×. 대화 본문 PC 40px, Android 56px 이상으로 이전 40/54px를 유지·확대했다. 화자 이름은 PC 32px / Android 40px 이상이다. 한국어·영어는 굵은 글꼴, 중국어는 기존 CJK 대체 글꼴을 사용한다.','',
           '소스 전수 목록과 실제 실행 측정을 구분한다. 소스 목록은 scripts/·scenes/·assets/ui/의 글꼴·테마·배율 식 및 Label/RichTextLabel/Button 생성 위치를 빠짐없이 열거한다. 조건부 생성 노드의 실행되지 않은 모든 상태에 실효 px를 추측해 채우지 않는다. 아래 화면 행은 실제 생성한 노드다.','',
           f'- [소스·테마 전체 위치 CSV](0179b_font_source_inventory.csv): {len(source):,}행 (수정 전/후 별도).',
           f'- [실제 노드·3언어·3크기·플랫폼 전체 CSV](0179b_font_runtime_inventory.csv): {len(all_rows):,}행, 숨김/스크롤 상태 포함.','',
           '## 분포 (ko, 보통, 1920×1080, 표시 중 노드)','', '| 기준 px | 전 | 후 |','|---:|---:|---:|']
    def distribution(data):
        return collections.Counter(row['reference_px'] for row in data['rows'] if row['visible'] and row['locale']=='ko' and row['scale']==1.0 and not row['screen'].endswith('_end'))
    a,b=distribution(before),distribution(main_run)
    for size in sorted(a.keys()|b.keys()): lines.append(f'| {size:g} | {a[size]} | {b[size]} |')
    lines+=['','## 실행 조합과 결과','','| 실행 | OS / 크기 | 조건 | 검사 | 실패 |','|---|---|---|---:|---:|']
    for name,data in runs:
        conditions=len(set((row['locale'],row['scale']) for row in data['rows']))
        lines.append(f"| {name} | {data['os']} / {data['resolution']} | {conditions} | {data['checks']:,} | {len(data['failures'])} |")
    lines+=['','검사는 실제 문자열 폭·줄높이·잘림, 스크롤 끝 접근, 표시 중 텍스트 간 교차, 설정 3단계·격리 cfg 저장/재로드, 긴 툴팁 스크롤을 포함한다. 실제 창은 기본 OpenGL 렌더러, Android는 별도 QA 앱·전용 AVD다. 사람의 전체 플레이·기기 터치 사용성 검수와 구분한다.','',
            '## 화면·노드별 전/후 (ko 보통)','','| 화면 | 노드 | 표시 문구 | 전 px | 후 px |','|---|---|---|---:|---:|']
    seen=set()
    for row in main_run['rows']:
        if row['locale']!='ko' or row['scale']!=1.0 or not row['visible'] or row['screen'].endswith('_end'): continue
        node=re.sub(r'@\d+','@',row['node'])
        key=(row['screen'],node,row['text'])
        if key in seen: continue
        seen.add(key)
        value=old.get((row['screen'],row['text']),'미측정/문구 정리')
        if isinstance(value,str): value=old.get((row['screen'],normalized(row['text'])),value)
        named=old_nodes.get((row['screen'],row['node'].split('/')[-1]),[])
        if isinstance(value,str) and len(named)==1: value=named[0]['reference_px']
        if isinstance(value,str) and row['node'].endswith('/TextSizePresetOption'):
            value=old.get(('settings_display','100%'),value)
        lines.append('| '+' | '.join(map(cell,[row['screen'],node,row['text'][:110],value,row['reference_px']]))+' |')
    lines+=['','## 확대 시 정보와 배치','','- HUD: DAY/등급과 자원 숫자 행을 분리하고 수입·창고는 아래 줄에 표시. 큰 숫자 폭을 실측한다.',
            '- 카드·단계·명령 바: 선택 배율과 함께 영역 확대. 긴 카드명·명령 보조설명은 줄바꿈한다. 중복된 대상/즉시 기호는 제거하고 의미 라벨은 보존한다.',
            '- 전투: HUD와 반응 대사 구역 분리, 전투 중 비활성 단계 탭 숨김. 이름표 폭은 번역문 실측. 초소형 레벨 배지는 숨기고, 레벨은 동료 목록·성장 상세에서 확인한다.',
            '- 대비: 어두운 회색 글자를 따뜻한 밝은 색으로 보정, 그림자 추가. 잠금/비용 부족 그림의 흐림은 유지하되 글자에는 역보정을 적용한다.',
            '- 설정: 각 행의 실제 높이에 맞춰 아래 행 이동. 긴 본문·설정 목록·도감 목록·업적·툴팁은 스크롤. 대화는 원문을 보존하는 페이지 나눔.',
            '', '## 아주 크게에서 줄바꿈/스크롤로 처리하는 화면','','| 화면 | 처리 |','|---|---|',
            '| 설정 5분류 | 전체 필드·미리보기 스크롤, 짧은 선택지+별도 설명 |',
            '| 튜토리얼·첫 전투 안내 | 고정 영역 안에서 본문 스크롤 |',
            '| 사건 선택 | 본문·선택 목록 스크롤, 긴 선택 버튼 줄바꿈 |',
            '| 이름 입력 | 긴 피드백을 패널 안에서 스크롤 |',
            '| 도감/성장 | 동료 목록·성장 본문 스크롤, 카드 본문 줄바꿈 |',
            '| 업적 | 항목 목록 스크롤, 번역 제목/본문 줄바꿈 |',
            '| 툴팁/대화 로그 | 높이 상한 초과 시 스크롤 |',
            '| 건설/배치 카드 | 가로 스크롤, 이름 2줄 이상 허용 |',
            '| 대화 | 글자 축소 없이 페이지 분할 |',
            '', '## 대사 의미 조사','','`8967e674 → f05fb477 → a20fc6bf`의 스토리 데이터 의미 변경은 **0건**. 레온 `STORY_D03_RESULT_WIN_001` 원문 및 영어·중국어 번역은 동일했다. 짧아진 문구는 `tools/tests/V133TextPopup0179Test.gd`의 합성 캡처 대사 1항목(3언어)에만 있었고 원문 의미로 복원했다. 실제 대사 데이터 수정 0건.','',
            '| 파일/항목 | 전 | 후 |', '|---|---|---|',
            '| 시험 장면 ko | 졌다. 다음엔 마왕성 항목을 새로 만들어 오겠다. | 졌다. 다음엔 매뉴얼에 너희 마왕성 항목을 새로 만들어서 오겠다. |',
            "| 시험 장면 en | I lost. Next time, I will bring a new entry for the Demon Castle. | I lost. Next time, I'll add a whole entry about your castle to the manual. |",
            '| 시험 장면 zh | 我输了。下次我会为魔王城重新建立档案。 | 我输了。下次我会在手册里给你们的魔王城单开一条。 |',
            '', '0179의 식량 UI 문구 9개·정산 접힘 이름 3개 추가·꾸밈 상한 안내는 대사가 아니다. 원래 수식 오류를 다시 만들거나 UI 정리를 대사 복원으로 확대하지 않았다.','',
            '## 비교 캡처','','같은 격리 장면의 수정 전/후. 모든 파일은 가로·세로 모두 960px 이하.','']
    for name in ['build','battle','dialogue','settings_display','codex']:
        path=QA/('0179b_compare_'+name+'.png')
        if path.exists(): lines.append(f'- [{name} 전/후](0179b_compare_{name}.png)')
    if (QA/'0179b_android_largest.png').exists(): lines.append('- [실제 Android OS / English / 아주 크게](0179b_android_largest.png)')
    batch=ROOT/'tmp/dialogue_overflow/after.json'
    if batch.exists():
        data=json.loads(batch.read_text(encoding='utf-8'))
        lines+=['',f"기존 대사 배치 검사 재사용: **{len(data['counts'])}조건 / {data['checks']:,}검사 / 넘침 {len(data['violations'])} / 실패 {len(data['failures'])}**. 새 최소 크기와 3단계를 적용했다. 튜토리얼·사건 본문은 실제 RichTextLabel 스크롤 정책, 선택은 실제 버튼 줄바꿈 정책으로 측정한다. 일반 UI·스킬 설명·패치노트는 전투 대사로 오분류하지 않는다."]
    popup=ROOT/'tmp/v133_0179/1280x720/result.json'
    if popup.exists():
        data=json.loads(popup.read_text(encoding='utf-8'))
        lines+=['',f"0179 정산·업적·입력 회귀: **{data['checks']:,}검사 / 실패 {len(data['failures'])}**, 3언어×3단계. 실제 식량·꾸밈 수식 {len(data['formatted_samples'])}개. Python 텍스트 검사기 fixture 9/9 PASS."]
    lines+=['','배치 비교는 글꼴 측정·정수 반올림을 위한 최대 2px 허용 오차를 사용한다. 숨김·스크롤 바깥 노드는 화면 교차 판정에서 제외하고, 활성 텍스트의 글자 크기·내부 폭/높이는 별도로 검사한다.']
    lines+=['','## 남은 한계','','소스 선언 전수 목록은 모든 조건부 화면·모든 게임 진행 상태의 실제 실행 검증을 뜻하지 않는다. UI 행렬 검증 범위는 위 실행 노드 CSV에 명시한다. 모든 진행·모든 동적 알림의 조합을 플레이한 전체 게임 회귀는 NOT_REQUESTED. 실기기 S23는 미연결, 설치·삭제·입력·저장 변경 없음.']
    outstanding=[(name,data['failures']) for name,data in runs if data['failures']]
    if outstanding:
        lines+=['','### 미해결 실제 검사 실패','']
        for name,failures in outstanding:
            lines.append(f'- {name}: {len(failures)}건')
            lines.extend('  - '+cell(value) for value in failures[:20])
    (QA/'FONT_SIZE_0179b.md').write_text('\n'.join(lines)+'\n',encoding='utf-8')
    print(json.dumps({'source_rows':len(source),'runtime_rows':len(all_rows),'runs':[(name,len(data['failures'])) for name,data in runs]},ensure_ascii=False))

if __name__=='__main__': main()
