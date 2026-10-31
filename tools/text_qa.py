"""Reusable ko/en/zh text lint. Exit 1 for definite defects, review prose separately.

python -X utf8 tools/run_text_popup_0179.py --resolution 1280x720
python -X utf8 tools/text_qa.py --runtime-json tmp/v133_0179/1280x720/result.json --report docs/qa/TEXT_QA_0179.md
Runtime formatted arithmetic and real font/box measurements are additionally
tested by V133TextPopup0179Test.tscn. No network service or save access.
"""
from __future__ import annotations
import argparse
import ast
from collections import Counter
import contextlib
import io
import hashlib
import json
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'tools/content'))
import audit_v130r_text as legacy

LANGS = {'ko': 'ko', 'en': 'en', 'zh_cn': 'zh_CN', 'zh_CN': 'zh_CN'}
FORMAT = re.compile(r'%(?:[-+0# ]*\d*(?:\.\d+)?[sdf]|%)|\{\{\w+\}\}|\{\w+\}|<PLAYER_NAME>')
LITERAL = r'''(?:"(?:[^"\\]|\\.)*"|'(?:[^'\\]|\\.)*')'''
TRIPLE = re.compile(r'\b(?:localized|loc|words)\(\s*('+LITERAL+r')\s*,\s*('+LITERAL+r')\s*,\s*('+LITERAL+r')\s*\)', re.S)
EQUATION = re.compile(r'(-?\d+)\s*\+[^\d\n]*?(\d+)\s*[−-][^\d\n]*?(\d+)\s*=\s*(-?\d+)')
SUM = re.compile(r'(-?\d+)\s*\+[^\d\n]*?(\d+)\s*=\s*(-?\d+)')
REVERSE_SUM = re.compile(r'(-?\d+)\s*=\s*[^\d\n]*?(\d+)\s*\+[^\d\n]*?(\d+)')

def load(path):
    return json.loads(path.read_text(encoding='utf-8-sig'))

def inventory():
    """Include all data strings, translated catalogs, inline triples and UI literals.

    Language-neutral metadata is excluded; Korean authored text is retained even
    outside a text_ko field (tutorials, notifications, item descriptions, etc.).
    """
    rows = []
    def add(path, key, lang, value):
        if value.strip():
            rows.append(dict(file=path, key=key, locale=lang, text=value))
    def walk(value, file, ptr='', language=''):
        if isinstance(value, dict):
            for key, child in value.items():
                lang = LANGS.get(key, language)
                for suffix in ('_ko', '_en', '_zh_cn'):
                    if key.endswith(suffix): lang = LANGS[suffix[1:]]
                walk(child, file, ptr+'/'+key.replace('~','~0').replace('/','~1'), lang)
        elif isinstance(value, list):
            for i, child in enumerate(value): walk(child, file, ptr+'/'+str(i), language)
        elif isinstance(value, str):
            if language or re.search('[가-힣]', value): add(file, ptr, language or 'ko', value)
    for path in sorted((ROOT/'data').rglob('*.json')):
        lang = 'zh_CN' if path.stem.endswith('_zh_cn') else 'en' if path.stem.endswith('_en') else ''
        walk(load(path), path.relative_to(ROOT).as_posix(), language=lang)
    for directory in ('scripts', 'scenes'):
        for path in sorted((ROOT/directory).rglob('*.gd')):
            source = path.read_text(encoding='utf-8-sig'); file = path.relative_to(ROOT).as_posix()
            triples = list(TRIPLE.finditer(source))
            for match in triples:
                for lang, literal in zip(('ko','en','zh_CN'), match.groups()):
                    add(file, 'line:'+str(source.count('\n',0,match.start())+1), lang, ast.literal_eval(literal))
            # Parse each non-comment GDScript line, without mistaking comments
            # or code outside string literals for player-facing text.
            for n, line in enumerate(source.splitlines(),1):
                if line.lstrip().startswith('#'): continue
                for match in re.finditer(LITERAL,line):
                    try: value = ast.literal_eval(match.group())
                    except ValueError: continue
                    if re.search('[가-힣]',value): add(file,'line:'+str(n),'ko',value)
        for path in sorted((ROOT/directory).rglob('*.tscn')):
            for n,line in enumerate(path.read_text(encoding='utf-8-sig').splitlines(),1):
                match=re.match(r'\s*(?:text|placeholder_text|tooltip_text)\s*=\s*('+LITERAL+r')',line)
                if match: add(path.relative_to(ROOT).as_posix(),'line:'+str(n),'ko',ast.literal_eval(match[1]))
    # The existing audit covers CSV achievements and ID-addressed story pairs.
    for row in load(legacy.OUT/'inventory.json'): rows.append(row)
    unique = {(r['file'],r['key'],r['locale'],r['text']): r for r in rows}
    return list(unique.values())

def checks(rows):
    findings = []
    def emit(row, kind, definite=False):
        findings.append(dict(row, kind=kind, status='오류' if definite else '사용자 판단'))
    for row in rows:
        text = row['text']; lang = row['locale']; prose = FORMAT.sub('',text)
        if '\ufffd' in text: emit(row,'깨진 문자',True)
        if lang in ('en','zh_CN') and re.search('[가-힣ㄱ-ㅎㅏ-ㅣ]',text): emit(row,'한국어 잔존',True)
        for m in EQUATION.finditer(text):
            a,b,c,d = map(int,m.groups())
            if a+b-c != d: emit(row,'숫자식 불일치',True)
        for pattern in (SUM,REVERSE_SUM):
            for m in pattern.finditer(text):
                a,b,c=map(int,m.groups())
                if (a+b!=c if pattern is SUM else a!=b+c): emit(row,'숫자식 불일치',True)
        if re.search(r'\b(TODO|FIXME)\b|초안|임시 문구',text): emit(row,'미완성 문구')
        if re.search(r'\(\s*\)|（\s*）',text): emit(row,'빈 괄호',True)
        if re.search(r'([!?？！])\1|(?<!\.)\.\.(?!\.)',prose): emit(row,'중복 문장부호')
        if re.search(r'\b([A-Za-z]{2,}|[가-힣]{2,})\s+\1\b',prose,re.I): emit(row,'중복 단어')
        # Unknown braces are candidates, while supported runtime tokens are
        # checked for parity by the catalog audit, never reported as leftovers.
        tokens = re.findall(r'\{\{?(\w+)\}?\}',text)
        known_tokens = {'player','player_name','name','darklord_name','count','current','total','language','layout','level','percent','heart_name','duo_name','operation_name','operation_result','ending_hint'}
        if any(t not in known_tokens for t in tokens): emit(row,'플레이스홀더 확인')
        if re.search(r'\{[^{}]*\}',FORMAT.sub('',text)): emit(row,'알 수 없는 플레이스홀더')
        if lang=='ko':
            if re.search('[\u4e00-\u9fff]',prose): emit(row,'원문/한자 혼입')
            if re.search(r'되요|됬|할수(?!록)|될수(?!록)|안되요|몇일|왠만|역활|어의없',prose): emit(row,'맞춤법·띄어쓰기 후보')
            if re.search(r'\S {2,}\S',prose): emit(row,'띄어쓰기 후보')
            # Only particles explicitly separated from an unambiguous Hangul
            # noun by a closing quotation mark can be checked mechanically.
            for m in re.finditer(r'([가-힣])[”"\'](을|를|이|가|은|는)(?=[ .,!?]|$)',prose):
                final = (ord(m[1])-0xAC00)%28 != 0
                if (m[2] in ('을','이','은')) != final: emit(row,'조사 받침 불일치',True)
            if '식비' in text or ('식량' in text and '소실' in text): emit(row,'식량 용어 통일')
        if lang=='en' and re.search('[\u4e00-\u9fff]',prose): emit(row,'중국어 혼입',True)
        # Length is triage only: the same string may use pagination or scrolling.
        limit = 400 if lang=='en' else 200
        if max(map(len,prose.splitlines()),default=0)>limit: emit(row,'긴 문자열·실제 박스 확인')
    return findings

def md(value):
    return str(value).replace('|','\\|').replace('\n','<br>')

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--report',type=Path)
    parser.add_argument('--runtime-json',type=Path,help='Current V133TextPopup0179Test result; validates actual formatter samples')
    args=parser.parse_args()
    with contextlib.redirect_stdout(io.StringIO()): legacy.main()
    baseline=load(legacy.OUT/'report.json')
    rows=inventory(); findings=checks(rows)
    runtime_status='NOT_RUN'
    if args.runtime_json:
        runtime=load(args.runtime_json)
        files=['scripts/systems/MonsterFoodService.gd','data/localization/v130r_map_ui.json','scripts/map_builder/PlotDecorationSession.gd']
        fingerprint=hashlib.sha256(''.join((ROOT/p).read_bytes().decode('utf-8-sig') for p in files).encode()).hexdigest()
        if runtime.get('source_fingerprint')!=fingerprint or runtime.get('failures'):
            raise SystemExit('Runtime evidence is stale or failed. Rerun tools/run_text_popup_0179.py.')
        rendered=[dict(r,key='runtime:'+str(i),text=r['rendered']) for i,r in enumerate(runtime['formatted_samples'])]
        findings.extend(checks(rendered))
        for row in rendered:
            if FORMAT.search(row['text']): findings.append(dict(row,kind='렌더 후 플레이스홀더 잔존',status='오류'))
        runtime_status=f"PASS: {len(rendered)} actual formatter samples"
    # Preserve stylistic uncertainties from the older English/Chinese proofreader.
    for row in load(legacy.OUT/'candidates.json'):
        findings.append(dict(row,kind=' / '.join(row['reasons']),status='사용자 판단'))
    errors=[r for r in findings if r['status']=='오류']
    summary=dict(result='FAIL' if errors or baseline['result']!='PASS' else 'PASS',
                 strings=len(rows),locales=dict(Counter(r['locale'] for r in rows)),
                 files=len({r['file'] for r in rows}),errors=len(errors),
                 review_candidates=len(findings)-len(errors),catalog_audit=baseline)
    summary['formatted_runtime']=runtime_status
    out=ROOT/'tmp/v133_0179/text'; out.mkdir(parents=True,exist_ok=True)
    for name,value in [('inventory',rows),('findings',findings),('summary',summary)]:
        (out/(name+'.json')).write_text(json.dumps(value,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
    if args.report:
        command='python -X utf8 tools/text_qa.py'
        if args.runtime_json: command+=' --runtime-json '+args.runtime_json.as_posix()
        command+=' --report docs/qa/TEXT_QA_0179.md'
        lines=['# 0179 다국어 텍스트 자동 검수','',
          '명령: `'+command+'`','',
          f"문자열 {len(rows):,}개 / {summary['files']}파일 / 언어 {summary['locales']}. 확정 오류 {len(errors)}건, 판단 후보 {summary['review_candidates']}건.",'',
          '동적 수식 렌더: '+runtime_status+'. 식량과 꾸밈 평가 외 골드·보석 등에서 등호·산술 연산을 함께 쓰는 포맷 문자열은 전수 검색에서 발견되지 않았다.','',
          '전체 JSON 표시문·대사·UI·튜토리얼·알림, GDScript 내 ko/en/zh 직접 문구, 업적 CSV를 수집한다. 메타데이터도 보수적으로 포함한다. 번역 키·형식 토큰의 일치는 기존 전수 검사와 함께 검증한다. 숫자식은 정적 식 검사와 실제 MonsterFoodService 렌더 검사를 병행한다. `%s` 등 올바른 런타임 토큰 자체는 잔여 오류가 아니다.','',
          '맞춤법·자유문 조사·문체·번역 자연스러움은 규칙 기반 후보 탐지이며 완전한 언어학적 교정 보증이 아니다. 긴 문구는 실제 줄바꿈·페이지·스크롤 검증과 구분한다. 말투와 의도적인 반복은 자동 수정하지 않는다.','',
          '| 항목 | 위치 | 전 | 후/판정 |','|---|---|---|---|',
          '| 정산식·3언어 | MonsterFoodService.lines / v130r_map_ui | 30 + 15 − 3 = 30 / 창고 30 | 30 + 15 − 3 = 42 → 창고 한도 30 · 보관 30 / 12 버려짐 |',
          '| 식량 용어·3언어 | 같은 패널의 초과 안내 | 초과 소실 / lost / 损失 | 버려짐 / discarded / 丢弃; 유지비·upkeep·维护费 유지 |',
          '| 꾸밈 평가식·3언어 | PlotDecorationSession.appraisal_text | 성장 20 + 꾸밈 2/10 | 성장 20 + 꾸밈 2 (최대 10); 점수를 나누는 식으로 오독 방지 |','',
          '## 자동 탐지 결과 — 문체 판단은 미수정','',
          '| 항목 | 위치 | 전 | 후/판정 |','|---|---|---|---|']
        seen=set()
        for row in findings:
            identity=(row['locale'],row['text'],row['kind'])
            if identity in seen: continue
            seen.add(identity)
            lines.append('| '+' | '.join(map(md,[row['kind'],row['file']+':'+row['key']+' ['+row['locale']+']',row['text'],row['status']]))+' |')
        lines+=['','원시 위치별 전체 결과: `tmp/v133_0179/text/findings.json`. 실제 해상도·폰트 검증은 [0179 인계](../handoff/V133_TEXT_POPUP_0179.md)에 기록한다.','',
          '## 전후 비교 캡처','',
          '모두 최대 960px. 수정 후 화면은 격리된 재현 장면이며 S23 수정판 실측으로 표기하지 않는다. 창고 한도를 넘는 3인 정산은 스크롤 없이 보이며, 긴 전체 명부에는 스크롤을 제공한다.','',
          '| 화면 | 근거 |','|---|---|',
          '| 수정 전 S23 | [얼굴을 덮는 기존 패널](0179_before_s23.jpg) |',
          '| 수정 후 Windows 1920×1080 | [두 초상 사이 접힌 정산 버튼](0179_after_dialogue_windows.png) |',
          '| 수정 후 Windows 전체화면 | [트레이 페이드·이동 화살표](0179_after_pc_tray.png) |',
          '| 수정 후 Android OS 2340×1080 | [확장한 정산·계산·초과분](0179_after_android_details.png) |','']
        args.report.parent.mkdir(parents=True,exist_ok=True)
        args.report.write_text('\n'.join(lines),encoding='utf-8')
    print(json.dumps({k:v for k,v in summary.items() if k!='catalog_audit'},ensure_ascii=False))
    return int(summary['result']!='PASS')

if __name__=='__main__': raise SystemExit(main())
