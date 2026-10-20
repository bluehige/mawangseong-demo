"""Serial EXE verification of exact Claude input sentences, with no API calls."""
import argparse
import apply_claude_dialogue as apply
import run_dialogue_full_qa as qa


def prepare_plan():
    rows, _ = apply.read_rows()
    audit = apply.f.d.read(apply.AUDIT)
    supplied = {uid for record in audit['inputs'][:-1] for uid in record['values']}
    plan = []
    for locale in ('ko', 'en', 'zh_CN'):
        # Management scenes use the full dialogue screen. Combat overlays need
        # a live combat context and cannot be requested while parked on title.
        candidates = [row for row in rows if row['uid'] in supplied and row['locale'] == locale and row['scene'].startswith('STORY_') and 'MANAGEMENT' in row['scene'] and row['id'].startswith('STORY_') and row['source_file'].startswith(('data/story/v122_main/', 'data/localization/story_'))]
        assert len(candidates) >= 2, locale
        for index, row in enumerate(candidates[:2], 1):
            plan.append({'locale': locale, 'scene': row['scene'], 'id': row['id'], 'day': int(row['scene'].split('_')[1][1:]), 'expected': row['selected'], 'name': locale + '-' + str(index), 'uid': row['uid']})
    path = apply.OUT / 'capture-plan.json'
    apply.f.save(path, plan)
    return path


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('phase', choices=('export', 'capture'))
    args = parser.parse_args()
    qa.OUT = apply.OUT
    qa.PROJECT = apply.OUT / 'export-project'
    qa.EXE = apply.OUT / 'exe/MawangTextFull.exe'
    if args.phase == 'export':
        qa.export('DialogueClaudeExeProbe.gd', prepare_plan())
    else:
        qa.run([str(qa.EXE), '--resolution', '960x540', '--position', '60,60', '--audio-driver', 'Dummy', '--', '--dialogue-claude'], 'capture')


if __name__ == '__main__':
    main()
