"""Apply supplied Claude strings verbatim, offline; never generate dialogue.

The comparison CSV owns pointer identity. Original attribution is retained in
the audit before_rows; CSV provenance identifies the final direct reviewer.
"""
import argparse
import collections
import csv
import hashlib
import json
from pathlib import Path
import re
import subprocess

import dialogue_full as f

ROOT = f.ROOT
INPUT = ROOT / 'tmp/v131_text/claude/out'
OUT = ROOT / 'tmp/v131_text/claude/apply'
AUDIT = f.DOC / 'V131_DIALOGUE_CLAUDE_EVIDENCE_2026-10-21.json'


def digest(data):
    return hashlib.sha256(data).hexdigest()


def read_rows():
    with f.COMPARISON.open(encoding='utf-8-sig', newline='') as stream:
        reader = csv.DictReader(stream)
        return list(reader), reader.fieldnames


def inputs():
    paths = sorted(p for p in INPUT.glob('*.json') if not p.name.endswith('.idx.json') and p.name not in ('argon_fix.json', 'width_fix.json'))
    assert {p.stem for p in paths} == ({f'ko_{i:02}' for i in range(12)} | {f'en_{i:02}' for i in range(26)} | {f'zh_CN_{i:02}' for i in range(8)})
    values, records = {}, []
    for path in paths + [INPUT / 'argon_fix.json']:
        data = json.loads(path.read_text(encoding='utf-8'))
        assert isinstance(data, dict) and all(isinstance(v, str) for v in data.values())
        assert not set(values).intersection(data), 'Duplicate input UID'
        values.update(data)
        records.append({'path': path.relative_to(ROOT).as_posix(), 'sha256': digest(path.read_bytes()), 'values': data})
    assert len(values) == 179 and len(records[-1]['values']) == 10
    return values, records


def source_value(row, documents, scripts):
    source = row['source_file']
    if source.endswith('.gd'):
        raw = scripts.setdefault(source, (ROOT / source).read_bytes().decode('utf-8-sig'))
        a, b = f.loc_span(raw, row)
        return json.loads(raw[a:b])
    if source not in documents:
        documents[source] = f.d.read(ROOT / source)
    return f.d.pointer_get(documents[source], row['pointer'])


def apply():
    assert not AUDIT.exists(), 'Already applied; use verify instead'
    assert f.git('branch', '--show-current') == 'codex/v131-text'
    values, records = inputs()
    rows, fields = read_rows()
    before = json.loads(json.dumps(rows))
    by_uid = {r['uid']: r for r in rows}
    assert len(by_uid) == len(rows)
    fixed = set(records[-1]['values'])
    documents, scripts = {}, {}
    for row in rows:
        assert source_value(row, documents, scripts) == row['selected'], ('CSV/source drift', row['uid'])
    source_before = {s: digest((ROOT / s).read_bytes()) for s in set(r['source_file'] for r in rows)}
    import_paths = subprocess.check_output(['git', 'ls-files', '-z', '--', '*.import'], cwd=ROOT).decode('utf-8').split('\0')
    imports = {p: digest((ROOT / p).read_bytes()) for p in import_paths if p}
    bodies = {r['key']: r for r in rows if r['representation'] == 'body'}
    assert len(bodies) == 11076
    for uid, value in values.items():
        assert uid in by_uid and by_uid[uid]['representation'] == 'body'
        assert by_uid[uid]['status'] == ('applied' if uid in fixed else 'pending')
    for row in bodies.values():
        uid = row['uid']
        row['selected'] = values.get(uid, row['selected'])
        row['status'] = ('reviewed_revert' if uid in fixed else 'reviewed_changed') if uid in values else ('reviewed_keep' if row['status'] == 'pending' else 'reviewed_ok')
        row['provenance'] = 'claude_revert' if uid in fixed else 'claude_direct'
        row['selected_chars'] = str(len(row['selected']))
        row['changed'] = str(row['original'] != row['selected'])
        row['sha256_utf8'] = row['body_sha256_utf8'] = f.sha(row['selected'])
        if uid in values:
            row['call_index'] = ''
    for row in rows:
        if row['representation'] != 'transcript_mirror':
            continue
        body = bodies[row['key'].removesuffix('::mirror')]
        original_body = body['original']
        assert row['original'].endswith(original_body)
        prefix = row['original'][:-len(original_body)] if original_body else row['original']
        row.update(selected=prefix + body['selected'], status=body['status'], provenance=body['provenance'], call_index=body['call_index'])
        row['selected_chars'] = str(len(row['selected']))
        row['changed'] = str(row['original'] != row['selected'])
        row['sha256_utf8'] = f.sha(row['selected'])
        row['body_sha256_utf8'] = body['sha256_utf8']
    edits = collections.defaultdict(dict)
    before_uid = {r['uid']: r for r in before}
    for row in rows:
        prior = before_uid[row['uid']]['selected']
        if prior != row['selected']:
            assert not row['source_file'].endswith('.gd'), 'Input unexpectedly changes executable script'
            edits[row['source_file']][row['pointer']] = (prior, row['selected'])
    for source, changes in edits.items():
        f.write_values(source, changes)
    # Localization catalogs use the entire Korean line as their lookup key.
    # Add keys from exact selected Korean strings and copy exact translations.
    manifest = f.d.read(f.OUT / 'manifest.json')
    aliases = []
    alias_targets = {}
    for entry in manifest:
        if not entry.get('alias_ko_uid'):
            continue
        ko = by_uid[entry['alias_ko_uid']]
        if ko['selected'] == ko['original']:
            continue
        translated = by_uid[entry['uid']]
        parent = entry['pointer'].rsplit('/', 1)[0]
        identity = (entry['source'], parent, ko['selected'])
        assert identity not in alias_targets or alias_targets[identity] == translated['selected'], ('Lookup collision', identity)
        alias_targets[identity] = translated['selected']
    for (source, parent, lookup), text in sorted(alias_targets.items()):
        path = ROOT / source
        raw = path.read_bytes().decode('utf-8-sig')
        target = f.d.pointer_get(json.loads(raw), parent)
        prior = target.get(lookup)
        if prior == text:
            continue
        if lookup in target:
            pointer = parent + '/' + f.d.escaped(lookup)
            assert pointer not in {r['pointer'] for r in rows if r['source_file'] == source}, 'Alias would overwrite another comparison row'
            f.write_values(source, {pointer: (prior, text)})
        else:
            spans = f.spans(raw)
            endpoints = [b for p, (a, b, v) in spans.items() if p.startswith(parent + '/') and '/' not in p[len(parent) + 1:]]
            at = max(endpoints)
            addition = ',\n    ' + json.dumps(lookup, ensure_ascii=False) + ': ' + json.dumps(text, ensure_ascii=False)
            raw = raw[:at] + addition + raw[at:]
            json.loads(raw)
            bom = b'\xef\xbb\xbf' if path.read_bytes().startswith(b'\xef\xbb\xbf') else b''
            path.write_bytes(bom + raw.encode('utf-8'))
        aliases.append({'source': source, 'parent': parent, 'lookup': lookup, 'before': prior, 'text': text, 'sha256_utf8': f.sha(text)})
    with f.COMPARISON.open('w', encoding='utf-8', newline='') as stream:
        writer = csv.DictWriter(stream, fieldnames=fields)
        writer.writeheader()
        writer.writerows(rows)
    with f.REMAINING.open(encoding='utf-8-sig', newline='') as stream:
        remaining_fields = next(csv.reader(stream))
    with f.REMAINING.open('w', encoding='utf-8', newline='') as stream:
        csv.writer(stream).writerow(remaining_fields)
    audit = {'workstream_id': 'V131-DIALOGUE-CLAUDE-DIRECT', 'base_sha': f.git('rev-parse', 'HEAD'), 'branch': f.git('branch', '--show-current'), 'inputs': records, 'before_rows': before, 'source_before': source_before, 'imports_before': imports, 'lookup_aliases': aliases, 'status_counts': dict(collections.Counter(r['status'] for r in rows if r['representation'] == 'body')), 'codex_authored_dialogue_characters': 0, 'external_api_calls': 0}
    f.save(AUDIT, audit)
    print(json.dumps({'applied_inputs': len(values), 'changed_source_files': len([s for s, h in source_before.items() if digest((ROOT / s).read_bytes()) != h]), 'aliases': len(aliases), 'status_counts': audit['status_counts']}, ensure_ascii=False))


def width_fix():
    assert f.git('branch', '--show-current') == 'codex/v131-text'
    audit = f.d.read(AUDIT)
    assert 'width_fix' not in audit, 'Already applied; use verify instead'
    path = INPUT / 'width_fix.json'
    values = json.loads(path.read_bytes().decode('utf-8'))
    assert isinstance(values, dict) and len(values) == 7
    assert all(isinstance(v, str) for v in values.values())
    rows, fields = read_rows()
    by_uid = {r['uid']: r for r in rows}
    assert all(uid in by_uid and by_uid[uid]['representation'] == 'body' for uid in values)
    # These seven pointers have no Korean lookup-key aliases to regenerate.
    manifest = f.d.read(f.OUT / 'manifest.json')
    assert not any(r.get('alias_ko_uid') in values for r in manifest)
    bodies = {r['key']: r for r in rows if r['representation'] == 'body'}
    changed_keys = {by_uid[uid]['key'] for uid in values}
    documents, scripts = {}, {}
    edits = collections.defaultdict(dict)
    before_rows = []
    for row in rows:
        body = row if row['representation'] == 'body' else bodies[row['key'].removesuffix('::mirror')]
        if body['key'] not in changed_keys:
            continue
        prior = row['selected']
        assert source_value(row, documents, scripts).encode('utf-8') == prior.encode('utf-8'), row['uid']
        before_rows.append(dict(row))
        value = values[body['uid']]
        if row['representation'] == 'transcript_mirror':
            original_body = body['original']
            assert row['original'].endswith(original_body)
            prefix = row['original'][:-len(original_body)] if original_body else row['original']
            value = prefix + value
        row.update(selected=value, provenance='claude_width_fix', status='reviewed_changed', call_index='')
        row['selected_chars'] = str(len(value))
        row['changed'] = str(row['original'] != value)
        row['sha256_utf8'] = f.sha(value)
        row['body_sha256_utf8'] = f.sha(values[body['uid']])
        assert not row['source_file'].endswith('.gd')
        edits[row['source_file']][row['pointer']] = (prior, value)
    for source, changes in edits.items():
        f.write_values(source, changes)
    with f.COMPARISON.open('w', encoding='utf-8', newline='') as stream:
        writer = csv.DictWriter(stream, fieldnames=fields)
        writer.writeheader()
        writer.writerows(rows)
    audit['width_fix'] = {'path': path.relative_to(ROOT).as_posix(), 'sha256': digest(path.read_bytes()),
                          'values': values, 'before_rows': before_rows, 'base_sha': f.git('rev-parse', 'HEAD'),
                          'provenance': 'claude_width_fix'}
    f.save(AUDIT, audit)
    print(json.dumps({'width_fix_inputs': len(values), 'synchronized_rows': len(before_rows), 'source_files': len(edits),
                      'input_sha256': audit['width_fix']['sha256']}, ensure_ascii=False))


def verify():
    audit = f.d.read(AUDIT)
    values, records = inputs()
    assert records == audit['inputs'], 'Input bytes changed after application'
    width_record = audit.get('width_fix')
    if width_record:
        raw = (ROOT / width_record['path']).read_bytes()
        assert digest(raw) == width_record['sha256'], 'Width-fix input bytes changed after application'
        assert json.loads(raw.decode('utf-8')) == width_record['values']
        values.update(width_record['values'])
    rows, _ = read_rows()
    bodies = {r['key']: r for r in rows if r['representation'] == 'body'}
    before = {r['uid']: r for r in audit['before_rows']}
    documents, scripts = {}, {}
    issues = []
    speaker_labels = set()
    registry = f.d.read(ROOT / 'data/v130r/story/speaker_registry.json')
    for speaker in registry['speakers'].values():
        speaker_labels.add(speaker.get('label', ''))
        speaker_labels.update(speaker.get('localized_labels', {}).values())
    for suffix in ('en', 'zh_cn'):
        labels = f.d.read(ROOT / f'data/localization/story_{suffix}.json').get('speaker_labels', {})
        speaker_labels.update(labels)
        speaker_labels.update(labels.values())
    for row in rows:
        uid = row['uid']
        assert source_value(row, documents, scripts).encode('utf-8') == row['selected'].encode('utf-8'), uid
        assert f.sha(row['selected']) == row['sha256_utf8'], uid
        old, new = row['original'], row['selected']
        if row['representation'] == 'body':
            expected = values.get(uid, before[uid]['selected'])
            assert new.encode('utf-8') == expected.encode('utf-8'), uid
        else:
            # Body identity is the comparison key with its mirror suffix removed.
            body_key = row['key'].removesuffix('::mirror')
            body = bodies[body_key]
            prefix = old[:-len(body['original'])] if body['original'] else old
            assert new == prefix + body['selected'], uid
        if width_record and (uid in width_record['values'] or
                             (row['representation'] == 'transcript_mirror' and body['uid'] in width_record['values'])):
            assert row['provenance'] == 'claude_width_fix', uid
        problems = []
        if len(new) > len(old):
            problems.append('character_count_exceeds_original')
        if f.d.TOKENS.findall(new) != f.d.TOKENS.findall(old):
            problems.append('placeholders_tags_escapes_changed')
        if old.partition(': ')[0] in speaker_labels and old.partition(': ')[0] != new.partition(': ')[0]:
            problems.append('speaker_prefix_changed')
        system = r'[\(\[（【][^\)\]）】]*\b[A-Z][A-Z0-9_]+\b[^\)\]）】]*[\)\]）】]'
        if re.findall(system, old) != re.findall(system, new):
            problems.append('parenthesized_system_ids_changed')
        if old.count('\n') != new.count('\n'):
            problems.append('newlines_changed')
        if new != old and row['representation'] == 'body':
            widths_before, widths_after = f.widths(old, row['locale']), f.widths(new, row['locale'])
            over = [size for size in widths_before if widths_after[size] > widths_before[size] + .001]
            if over:
                problems.append('offline_font_width_exceeds_original:' + ','.join(map(str, over)))
        if problems:
            issues.append({'uid': uid, 'issues': problems})
    # No JSON field or executable byte outside the listed body/mirror/alias paths
    # may change from this session's starting commit.
    source_rows = collections.defaultdict(list)
    for row in rows:
        source_rows[row['source_file']].append(row)
    for source, entries in source_rows.items():
        frozen = subprocess.check_output(['git', 'show', audit['base_sha'] + ':' + source], cwd=ROOT)
        if source.endswith('.gd'):
            assert (ROOT / source).read_bytes().replace(b'\r\n', b'\n') == frozen.replace(b'\r\n', b'\n'), source
            continue
        original = json.loads(frozen.decode('utf-8-sig'))
        normalized = f.d.read(ROOT / source)
        for row in entries:
            f.d.pointer_set(normalized, row['pointer'], before[row['uid']]['selected'])
        for alias in audit['lookup_aliases']:
            if alias['source'] == source:
                parent = f.d.pointer_get(normalized, alias['parent'])
                assert parent[alias['lookup']] == alias['text']
                if alias['before'] is None:
                    del parent[alias['lookup']]
                else:
                    parent[alias['lookup']] = alias['before']
        assert normalized == original, ('Non-dialogue JSON change', source)
    assert all(digest((ROOT / p).read_bytes()) == h for p, h in audit['imports_before'].items()), 'Import files changed'
    result = {'rows': len(rows), 'bodies': len(bodies), 'mirrors': len(rows) - len(bodies), 'input_strings_exact_utf8': len(values), 'source_files': len(source_rows), 'issues': issues, 'external_api_calls': 0, 'codex_authored_dialogue_characters': 0}
    OUT.mkdir(parents=True, exist_ok=True)
    f.save(OUT / 'verification.json', result)
    print(json.dumps(result, ensure_ascii=False, indent=2))
    return 1 if issues else 0


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('phase', choices=['apply', 'width-fix', 'verify'])
    args = parser.parse_args()
    if args.phase == 'apply':
        apply()
    elif args.phase == 'width-fix':
        width_fix()
    else:
        raise SystemExit(verify())
