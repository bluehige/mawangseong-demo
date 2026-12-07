"""Batch three internal-imagegen preparation; no engine or network client."""
import argparse
import json
import shutil
from datetime import datetime, timezone
from PIL import Image
import prepare_v131_redraw_batch2 as jobs

batch = jobs.batch
batch.BATCH = 'batch3'
batch.SOURCE = batch.ROOT / 'assets/source/imagegen/v131_redraw_batch3'
batch.OUT = batch.ROOT / 'tmp/v131_redraw/batch/batch3'
batch.SHEETS = batch.ROOT / 'assets/sprites/v131_redraw_batch3'
batch.MANIFEST = batch.SOURCE / 'manifest.json'
batch.GENERATED_DATE = datetime.now(timezone.utc).date().isoformat()
previous = json.loads((batch.ROOT / 'assets/source/imagegen/v131_redraw_batch2/next-batches.json').read_text(encoding='utf-8'))
batch.ENEMY_IDS = previous['batch3_enemies'] + [r['species'] for r in previous['carryover_batch1'] + previous['carryover_batch2']]
batch.TRAITS.update({
    'seal_chainbearer': ('Pale silver-haired human seal keeper, long ivory white robe and ribbons, intricate gold armor, circular golden seal behind shoulder, connected gold chains and small hanging seals. Preserve white and gold slender silhouette.', 'thrust connected short gold chain forward at chest height', 'raise connected gold seal and chain near chest'),
    'shadow_duelist': ('Slender hooded human shadow duelist, face hidden in navy-purple hood, fitted charcoal armor, long ragged navy cloak, curved silver sword held close. Preserve dark assassin outfit.', 'slash held sword horizontally at chest height', 'brace curved sword in a guarded stance'),
    'shieldbearer': ('Stocky human knight, rounded steel helmet with tall gold crest, dark face slit, blue scarf and cape, silver plate with gold trim, large blue gold eagle shield, short silver sword. Preserve eagle shield.', 'jab short sword beside shield', 'brace blue eagle shield'),
    'spore_doll': ('Small woodland mushroom doll, broad floppy muted blue mushroom cap with cream spots, small dark face with amber eyes, knotted brown twig limbs, mossy green clothing, crooked brown branch staff with tiny gold leaves. Preserve mushroom cap and wooden body.', 'jab attached branch staff forward', 'raise connected crooked branch staff'),
    'supply_raider': ('Human supply raider with navy wrapped cap and scarf covering lower face, brown leather coat and armored shoulders, green pouches, tall hooked brown staff held close and rectangular brown wooden supply box. Preserve staff and supply crate.', 'jab held hooked staff forward', 'lift held supply box close to torso'),
    'thief': ('Small human thief with red eyes inside dark charcoal pointed hood, deep burgundy scarf and dark brown fitted leather armor, two short curved silver daggers, brown belts and boots. Preserve paired daggers and concealed face.', 'slash paired daggers horizontally', 'cross paired daggers close to chest'),
    'ward_breaker': ('Young tousled brown-haired human armored fighter, silver plate with gold trim, blue scarf and cape, large square dark gray metal hammer and small faceted blue crystal shield. Preserve square hammer and blue crystal shield.', 'swing square hammer horizontally below head', 'brace blue crystal shield while holding hammer'),
    'guild_commissioner_roman': ('Adult human guild commissioner with dark brown brimmed hat and gold pin, short dark moustache beard, brown leather long coat, fur shoulder trim, gold buckles and belts, brown boots and compact leather document folio. Preserve official original commissioner outfit.', 'thrust held leather folio forward', 'open and raise leather document folio near chest'),
    'official_hero_leon': ('Young bright golden-haired human hero, silver steel armor with gold trim, royal blue cape, straight silver sword, round royal blue shield with golden star cross emblem. Preserve youthful face blue cape and star shield.', 'slash silver sword horizontally below head', 'brace round blue golden star shield'),
    'official_paladin_selen': ('Stocky human paladin, white domed full helmet with gold rim and red diamond crest, dark face slit, white silver armor with gold trim, blue cloth, straight short silver sword and blue gold kite shield with golden cross. Preserve enclosed helmet.', 'thrust straight silver sword beside shield', 'brace golden cross kite shield'),
    'rival_brassa_council_champion': ('Small dark charcoal demon council champion with swept black hair, two upward curved bronze-black horns, amber eyes, black and brown bronze-trimmed armor, heavy gauntlets and short sturdy legs. Preserve original horned dark demon silhouette, no new weapon.', 'punch forward with armored gauntlet', 'brace both heavy gauntlets'),
    'rival_mirella_council_champion': ('Small pale lavender feminine mushroom fae, very broad lavender purple mushroom parasol cap with silver trim and tiny hanging ornaments, pale bobbed hair, lavender dress with frilled petal skirt, tiny purple shoes and small held silver implement. Preserve fae cap and delicate costume.', 'thrust held implement forward below cap', 'raise hands and held implement near chest without detached effects'),
    'rival_vesper_council_champion': ('Small upright purple bat fox council champion, enormous triangular purple ears with lavender inner ears, small violet eyes, navy purple cape and outfit, gold trim, gold crescent chest ornament and belt, small folded purple bat wings. Preserve animal face and huge ears, no human face.', 'swipe forward with attached clawed hand', 'brace cape and connected bat wings'),
    'roman': ('Adult human Roman with dark brown brimmed hat and gold pin, short dark moustache beard, brown leather long coat, fur shoulder trim, gold buckles and belts, brown boots and compact leather document folio. Preserve original outfit identical family to guild commissioner.', 'thrust held leather folio forward', 'raise leather document folio near chest'),
    'royal_strategist_evelyn': ('Silver bob-haired female royal strategist, dark navy long officer coat with elaborate gold trim and wide split tails, gold shoulder armor, navy fitted trousers and boots, short gold baton and rolled parchment held close. Preserve pale hair and navy gold officer silhouette.', 'thrust short gold baton forward', 'raise held baton and parchment near chest'),
    'selen_trainee_paladin': ('Human trainee paladin Selen, enclosed white domed helmet with gold rim and red diamond crest, black face slit, silver white gold armor, blue tabard, short straight silver sword and blue gold kite shield with cross. Preserve enclosed helmet and blue gold cross shield.', 'thrust straight short sword beside shield', 'brace blue gold cross shield'),
    'trainee_hero': ('Young bright orange golden-haired trainee hero, silver armor with ornate gold trim, vivid red scarf and short red cape, blue tunic, brown gold boots, straight silver sword held close. Preserve red cape, golden hair and blue tunic; do not add shield.', 'slash held straight sword horizontally below head', 'brace straight sword close to torso'),
})


def inherited_prompts():
    """Retain the actual prior prompt strings, including trailing spaces."""
    inherited = json.loads((batch.SOURCE/'inherited-provenance.json').read_text(encoding='utf-8'))
    for species in {batch.ROOT.joinpath(r['path']).relative_to(batch.SOURCE).parts[0] for r in inherited}:
        folder = batch.SOURCE/species
        exact_path = folder/'exact-prompt-text.json'
        exact = json.loads(exact_path.read_text(encoding='utf-8'))
        for record in inherited:
            destination = batch.ROOT/record['path']
            if not destination.is_relative_to(folder):
                continue
            original = batch.ROOT/record['original']
            old_folder = original.parent if record['kind']=='bible' else original.parents[2]
            old_prompt = old_folder/'bible-prompt.txt' if record['kind']=='bible' else original.with_name(original.stem+'-prompt.txt')
            new_prompt = folder/'bible-prompt.txt' if record['kind']=='bible' else destination.with_name(destination.stem+'-prompt.txt')
            old_exact = json.loads((old_folder/'exact-prompt-text.json').read_text(encoding='utf-8'))
            exact[new_prompt.relative_to(folder).as_posix()] = old_exact[old_prompt.relative_to(old_folder).as_posix()]
        batch.dump(exact_path, exact)


def verify_provenance():
    inherited = json.loads((batch.SOURCE/'inherited-provenance.json').read_text(encoding='utf-8'))
    inherited_paths = set()
    for record in inherited:
        assert batch.pilot.sha(batch.ROOT/record['path']) == record['sha256'] == batch.pilot.sha(batch.ROOT/record['original'])
        inherited_paths.add(record['path'])
    generated = set()
    for path in batch.SOURCE.rglob('generation-calls.jsonl'):
        for line in path.read_text(encoding='utf-8').splitlines():
            call = json.loads(line)
            assert call['transparent_background'] is True
            assert call['generation_model'] == 'GPT internal image generation'
            assert batch.pilot.sha(batch.ROOT/call['path']) == call['sha256'] == batch.pilot.sha(batch.ROOT/call['generatedPath'])
            assert call['path'] not in generated
            generated.add(call['path'])
    actual = {p.relative_to(batch.ROOT).as_posix() for p in batch.SOURCE.rglob('*.png')}
    assert not inherited_paths & generated and inherited_paths | generated == actual
    for folder in (batch.SOURCE/s for s in json.loads(batch.MANIFEST.read_text(encoding='utf-8'))['units']):
        exact = json.loads((folder/'exact-prompt-text.json').read_text(encoding='utf-8'))
        for png in folder.rglob('*.png'):
            prompt = folder/'bible-prompt.txt' if png.name=='bible-original.png' else png.with_name(png.stem+'-prompt.txt')
            assert prompt.relative_to(folder).as_posix() in exact
            assert exact[prompt.relative_to(folder).as_posix()].rstrip() == prompt.read_text(encoding='utf-8').rstrip()
    scope = json.loads((batch.OUT/'scope-baseline.json').read_text(encoding='utf-8'))
    assert all(batch.pilot.sha(batch.ROOT/p)==sha for p,sha in scope.items())
    result = dict(result='PASS',new_internal_generations=len(generated),inherited_native_images=len(inherited_paths),
        original_and_generator_hashes_match=True,exact_prompts_verified=True,protected_existing_files=len(scope),
        protected_files_unchanged=True,godot_executed=False,runtime_connection=False)
    batch.dump(batch.SOURCE/'provenance-verification.json',result)
    print('PROVENANCE_VERIFICATION',json.dumps(result))


def check_spore_cap(direction, attempt):
    """Supplemental identity-scale gate for the visually identified cap shrink."""
    import numpy as np
    folder = batch.OUT/'rows/spore_doll'/direction
    def widths(path, count):
        image = np.array(Image.open(path).convert('RGBA')).astype(int)
        values = []
        for index in range(count):
            a = image[:,index*256:(index+1)*256]
            mask = (a[:,:,3]>127)&(a[:,:,2]>a[:,:,0]+10)&(a[:,:,1]>a[:,:,0]+3)&(a[:,:,2]>a[:,:,1]+2)
            xs = np.nonzero(mask)[1]
            assert len(xs), 'Missing blue mushroom cap'
            # Aggregate blue cap regions across painted spots/highlights instead
            # of measuring one arbitrarily disconnected patch of the texture.
            low,high = np.quantile(xs,[.01,.99])
            values.append(round(float(high-low+1),2))
        return values
    idle = widths(folder/'idle/attempt1/assembled.png',4)
    skill = widths(folder/f'skill/attempt{attempt}/assembled.png',6)
    ratios = [value/(sum(idle)/len(idle)) for value in skill]
    result = dict(direction=direction,attempt=attempt,idle_cap_widths=idle,skill_cap_widths=skill,
        cap_width_ratios=ratios,minimum=.85,maximum=1.15,pass_all=all(.85<=v<=1.15 for v in ratios))
    batch.dump(folder/f'skill/attempt{attempt}/cap-scale-report.json',result)
    if not result['pass_all']:
        path = batch.SOURCE/'spore_doll/visual-review.json'
        visual = json.loads(path.read_text(encoding='utf-8')) if path.exists() else {'rejected_rows':{}}
        visual['rejected_rows'][f'{direction}/skill/attempt{attempt}'] = 'Mushroom cap/body scale shrinks relative to idle; blue cap width ratios '+str([round(v,3) for v in ratios])
        batch.dump(path,visual)
        batch.row('spore_doll',direction,'skill',attempt)
    else:
        path = folder/f'skill/attempt{attempt}/report.json'
        report = json.loads(path.read_text(encoding='utf-8'))
        report['supplemental_cap_scale'] = result
        batch.dump(path,report)
    print('CAP_SCALE',json.dumps(result))

if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('mode', choices=['prepare', 'setup', 'inherit', 'checkpoint', 'next', 'accept', 'finish', 'verify'])
    parser.add_argument('--phase', choices=['bibles', 'rows'], default='bibles')
    parser.add_argument('--generated')
    parser.add_argument('--species')
    parser.add_argument('--job')
    args = parser.parse_args()
    if args.mode == 'prepare':
        all_ids = batch.ENEMY_IDS
        batch.ENEMY_IDS = previous['batch3_enemies']
        batch.prepare()
        batch.ENEMY_IDS = all_ids
        guide = Image.open(batch.OUT / 'gutter-guide.png')
        guide.thumbnail((960, 960))
        guide.save(batch.OUT / 'gutter-guide-preview.png')
        batch.dump(batch.SOURCE / 'carryover-plan.json', {
            'carryover_batch1': previous['carryover_batch1'],
            'carryover_batch2': previous['carryover_batch2'],
            'policy': 'Preserve previous candidates and exhausted retry budgets; new batch3 recovery is explicit and independently audited.'})
    elif args.mode == 'setup':
        batch.setup()
    elif args.mode == 'inherit':
        manifest = json.loads(batch.MANIFEST.read_text(encoding='utf-8'))
        inherited = []
        records = {}
        for old_batch in ('batch1', 'batch2'):
            old_source = batch.ROOT / ('assets/source/imagegen/v131_redraw_' + old_batch)
            old_out = batch.ROOT / ('tmp/v131_redraw/batch/' + old_batch)
            old_manifest = json.loads((old_source / 'manifest.json').read_text(encoding='utf-8'))
            old_summary = json.loads((old_source / 'row-summary.json').read_text(encoding='utf-8'))
            for issue in previous['carryover_' + old_batch]:
                species = issue['species']
                assert species not in manifest['units'], 'Do not overwrite inherited progress'
                record = old_manifest['units'][species]
                records[species] = record
                folder = batch.SOURCE / species
                folder.mkdir(parents=True, exist_ok=True)
                reference = old_out / (species + '-original-reference.png')
                shutil.copyfile(reference, batch.OUT / reference.name)
                for name in ('bible-original.png', 'bible-prompt.txt'):
                    shutil.copyfile(old_source / species / name, folder / name)
                inherited.append(dict(path=(folder/'bible-original.png').relative_to(batch.ROOT).as_posix(),
                    original=(old_source/species/'bible-original.png').relative_to(batch.ROOT).as_posix(),
                    sha256=batch.pilot.sha(folder/'bible-original.png'),kind='bible'))
                for direction in ('SE', 'NE'):
                    for slot in batch.pilot.COUNTS:
                        passing = [r for r in old_summary if r['species']==species and r['direction']==direction and r['slot']==slot and r['pass_all']]
                        if not passing:
                            continue
                        selected = passing[-1]
                        origin = old_source/species/direction/slot/f"attempt{selected['attempt']}.png"
                        destination = folder/direction/slot/'attempt1.png'
                        destination.parent.mkdir(parents=True, exist_ok=True)
                        shutil.copyfile(origin, destination)
                        shutil.copyfile(origin.with_name(origin.stem+'-prompt.txt'), destination.with_name('attempt1-prompt.txt'))
                        inherited.append(dict(path=destination.relative_to(batch.ROOT).as_posix(),original=origin.relative_to(batch.ROOT).as_posix(),sha256=batch.pilot.sha(destination),kind='accepted_row'))
                batch.dump(folder/'inherited-provenance.json', [r for r in inherited if '/'+species+'/' in r['path']])
        # Complete the six carryover rows before generating the new enemies.
        manifest['units'] = records | manifest['units']
        batch.dump(batch.MANIFEST, manifest)
        batch.dump(batch.SOURCE/'inherited-provenance.json', inherited)
        for species, record in records.items():
            batch.bible(species)
            for direction in ('SE', 'NE'):
                for slot in batch.pilot.COUNTS:
                    if (batch.SOURCE/species/direction/slot/'attempt1.png').exists():
                        report = batch.row(species, direction, slot, 1)
                        assert report['pass_all'], (species, direction, slot, report['failures'])
        print('Inherited',len(inherited),'unchanged native images; previous batch files untouched')
    elif args.mode == 'next':
        if args.species:
            manifest = json.loads(batch.MANIFEST.read_text(encoding='utf-8'))
            manifest['units'] = {args.species: manifest['units'][args.species]}
            batch.MANIFEST = batch.OUT / 'jobs' / (args.species + '-manifest.json')
            batch.dump(batch.MANIFEST, manifest)
        pending = jobs.next_job(args.phase)
        if pending:
            if pending['species']=='spore_doll' and pending['slot']=='skill':
                pending['prompt'] += (' CRITICAL VISUAL REPAIR: retain the EXACT SAME blue mushroom-cap WIDTH and BODY SIZE as the accepted idle row (reference3). '
                    'The cap must stay broad and unchanged in all six poses. Keep staff tip at or BELOW the top of the mushroom cap. '
                    'Only a small chest-level staff gesture: do not lift the staff overhead, do not lengthen it, do not stretch the arm upward, '
                    'do not shrink the character to accommodate a tall staff. Same full-silhouette height as idle within 3 percent. '
                    'All equipment touches the body; absolutely no detached effects or particles.')
                destination = batch.ROOT/pending['destination']
                destination.with_name(destination.stem+'-prompt.txt').write_text(pending['prompt'].rstrip()+'\n',encoding='utf-8')
                batch.dump(batch.OUT/'pending-job.json',pending)
            job_path = batch.OUT / 'jobs' / (pending['species'] + '-' + str(pending['direction']) + '-' + str(pending['slot']) + '-' + str(pending['attempt']) + '.json')
            batch.dump(job_path, pending)
            pending['job_file'] = str(job_path)
        print(json.dumps(pending, ensure_ascii=True))
    elif args.mode == 'accept':
        if args.job:
            shutil.copyfile(args.job, batch.OUT/'pending-job.json')
        jobs.accept(args.generated)
        pending = json.loads((batch.OUT/'pending-job.json').read_text(encoding='utf-8'))
        if pending['species']=='spore_doll' and pending['slot']=='skill':
            report = batch.OUT/'rows/spore_doll'/pending['direction']/'skill'/f"attempt{pending['attempt']}"/'report.json'
            if json.loads(report.read_text(encoding='utf-8'))['pass_all']:
                check_spore_cap(pending['direction'],pending['attempt'])
    elif args.mode == 'checkpoint':
        manifest = json.loads(batch.MANIFEST.read_text(encoding='utf-8'))
        manifest['units'] = {k:v for k,v in manifest['units'].items() if k not in previous['batch3_enemies']}
        batch.MANIFEST = batch.OUT / 'carryover-checkpoint-manifest.json'
        batch.dump(batch.MANIFEST, manifest)
        batch.finish()
    elif args.mode == 'finish':
        inherited_prompts()
        batch.finish()
        cap_reports = [json.loads(p.read_text(encoding='utf-8')) for p in sorted((batch.OUT/'rows/spore_doll').glob('*/skill/attempt*/cap-scale-report.json'))]
        batch.dump(batch.SOURCE/'spore_doll/cap-scale-audit.json', dict(
            reason='Visually identified body shrink with overhead staff in initial SE/NE skills; supplemental cap-width gate against accepted idle.',
            original_candidates_rejected=True,replacement_directly_viewed=False,direct_image_view_limit_reached=True,reports=cap_reports))
        remaining = json.loads((batch.SOURCE/'remaining.json').read_text(encoding='utf-8'))
        batch.dump(batch.SOURCE/'next-batches.json', dict(remaining=remaining, origin='batch3 including five previous carryover species',
            rule='Rows without a passing candidate remain ineligible; preserve all retry histories. Runtime connection belongs to 0147d.'))
    else:
        batch.verify()
        verify_provenance()
        audit = json.loads((batch.SOURCE/'spore_doll/assembly-audit.json').read_text(encoding='utf-8'))
        for direction in ('SE','NE'):
            selected = [r for r in audit['selected_rows'] if r['direction']==direction and r['slot']=='skill']
            assert len(selected)==1 and selected[0]['supplemental_cap_scale']['pass_all']
