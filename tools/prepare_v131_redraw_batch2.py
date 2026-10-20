"""Prepare/ingest internal imagegen jobs; generation itself stays in the built-in tool."""
from pathlib import Path
import argparse
import json
import shutil
from datetime import datetime, timezone
import run_v131_redraw_batch as batch

batch.BATCH='batch2'
batch.SOURCE=batch.ROOT/'assets/source/imagegen/v131_redraw_batch2'
batch.OUT=batch.ROOT/'tmp/v131_redraw/batch/batch2'
batch.SHEETS=batch.ROOT/'assets/sprites/v131_redraw_batch2'
batch.MANIFEST=batch.SOURCE/'manifest.json'

def job(species,direction=None,slot=None,attempt=1):
    record=json.loads(batch.MANIFEST.read_text(encoding='utf-8'))['units'][species]
    identity=record['identity'];palette=' '.join('#'+c for c in record['palette'])
    folder=batch.SOURCE/species
    if direction is None:
        prompt=("Use case: stylized-concept. Asset: ONE production CHARACTER BIBLE reference sheet. "
          "Reference1 is the ORIGINAL character; preserve its exact anatomy, outfit, equipment and recognizable identity. "
          "Reference2 is the THREE USER-APPROVED PILOT BIBLES: match their charming chunky chibi proportions, "
          "clean softly painted modeled 2D sprite shading, restrained saturation, cool slate/teal dungeon ambient and subtle warm upper-left torch highlights. "
          f"Character ID: {species}. IDENTITY INVARIANTS: {identity} "
          "Render exactly THREE full-body views across top 75%: FRONT / SE (front three-quarter facing screen bottom-right) / NE (back three-quarter facing screen top-right). "
          "Same proportions, equipment and materials in every view, all appendages visible, uniform view scale. "
          f"Bottom quarter: title '{species.upper().replace('_',' ')}', 'SIZE: {record['size_class']}', seven flat color swatches with HEX labels {palette}, "
          "concise feature labels matching actual traits. Original palette harmonized to approved pilot saturation. "
          "No clipping, cast ground shadow, environment, page panel, checkerboard paint, photorealism, new weapon or costume. "
          "Native transparent RGBA around all figures labels and swatches. Wide landscape. Identity reference only, not runtime sprite.")
        refs=[batch.OUT/f'{species}-original-reference.png',batch.OUT/'approved-style-reference.png']
        destination=folder/'bible-original.png';prompt_path=folder/'bible-prompt.txt'
        phase='bible'
    else:
        action={
          'idle':'four successive tiny breathing poses, alert stance, unchanged head height and scale, NO bobbing, height spread under 2%',
          'move':'six successive walking poses with alternating foot placement, constant head height and body size, no jumping, height spread under 2%',
          'attack':record['attack']+'. Exactly two anticipation poses F1/F2, single strongest contact pose F3, three recovery poses F4/F5/F6. Preserve overall head height; height spread under 9%',
          'skill':record['skill']+'. Six successive preparation, use and recovery poses; no detached effects, height spread under 9%',
          'hit':'two distinct recoil poses, same grounded body size and recognizable equipment, height spread under 9%',
          'death':'four successive grounded collapse poses, F1 wounded crouch F2 falling F3 slumped F4 fully collapsed body resting on ground. No disappearance or detached pieces'
        }[slot]
        facing=('three-quarter FRONT facing screen RIGHT and slightly DOWN, chest/face visible' if direction=='SE' else
                'three-quarter BACK facing screen RIGHT and slightly UP, back/cape visible, not front-facing')
        prompt=("Use case: stylized-concept. Asset: ONE production ANIMATION STRIP, native transparent RGBA. "
          "Reference1 is this species' identity BIBLE: strictly lock its exact anatomy, outfit, equipment, proportions, colors, chunky painterly chibi style and subdued torchlit shading. "
          "Reference2 is GUTTER LAYOUT ONLY; do not render any guides or text. "
          f"Character {species}. Identity: {identity} Produce EXACTLY {batch.pilot.COUNTS[slot]} full-body animation poses in ONE HORIZONTAL ROW, "
          f"left to right, identical character scale, each distinct and separate. Direction {direction}: {facing}. Animation {slot.upper()}: {action}. "
          f"Palette: {palette}. CRITICAL: every complete figure including ALL equipment fits within CENTRAL 45% WIDTH of its equal-width bay; "
          "at least 55% bay-width COMPLETELY EMPTY TRANSPARENT gutter between neighboring silhouettes. Figure occupies around 35-40% canvas HEIGHT, "
          "generous empty top/bottom padding; shared ground contact at 88% canvas height. Each pose is ONE connected silhouette including equipment; "
          "no disconnected tiny islands. Nothing clipped, outer margins empty. NO text, labels, swatches, grids, borders, panels, checkerboard paint, shadows, "
          "ground, scenery, sparks, dust, motion streaks, loose accessories, detached projectiles. Native alpha transparency, wide landscape. "
          "Do not enlarge weapons or change costume between poses.")
        if attempt>1:
            previous=batch.OUT/'rows'/species/direction/slot/f'attempt{attempt-1}'/'report.json'
            report=json.loads(previous.read_text(encoding='utf-8'))
            spread=report.get('frames',[{}])[0].get('height_spread_percent')
            prompt+=f" Previous candidate rejected: {report['failures']}; measured height spread {spread}. Correct the failed geometry while retaining bible identity. "
            if slot in ('idle','move'):
                prompt+='Keep top of head and soles on identical horizontal lines in every pose; absolutely no changing overall height. '
            if slot=='attack':
                prompt+=' Choreograph the entire windup, contact and recovery BELOW THE TOP OF THE HEAD. No overhead weapon, no overhead arm, no raised wings, no crouching. Keep the crown of the head and soles at identical heights in all six poses; use a clear horizontal chest-level action. '
        if species=='coal_spark':
            prompt+=' Fire is SOLID CONNECTED SHAPES attached directly to the coal head and coal hands. ZERO airborne embers, ZERO isolated flame fragments, ZERO floating fire flecks or halo specks anywhere. The background must be absolutely empty transparent pixels. '
        if species in ('anti_magic_archer','royal_scout') and slot in ('attack','skill'):
            prompt+=' ABSOLUTELY NO VISIBLE ARROW: no held arrow, no nocked arrow, no arrowhead, no released arrow. Keep the original bow and quiver. The bow wood must FIRMLY TOUCH the opaque glove and forearm in every pose, with a continuous solid hand-to-bow junction; keep bow close to torso, never floating beside the hand. '
            if slot=='attack':
                prompt+=' Draw the EMPTY bow string with an EMPTY hand in F1/F2; F3 releases only the empty string. The projectile is a separate game effect, not part of this sprite. '
        refs=[folder/'bible-original.png',batch.OUT/'gutter-guide-preview.png']
        accepted=None
        for accepted_report in sorted((batch.OUT/'rows'/species/direction/'idle').glob('attempt*/report.json')):
            if json.loads(accepted_report.read_text(encoding='utf-8'))['pass_all']:
                accepted=accepted_report.parent/'assembled.png'
        if slot!='idle' and accepted is not None:
            refs.append(accepted)
            prompt+=' Reference3 is the accepted idle row; retain exactly the same identity and colors. '
        destination=folder/direction/slot/f'attempt{attempt}.png'
        prompt_path=destination.with_name(destination.stem+'-prompt.txt');phase='row'
    prompt_path.parent.mkdir(parents=True,exist_ok=True)
    prompt_path.write_text(prompt.rstrip()+'\n',encoding='utf-8')
    result=dict(species=species,phase=phase,direction=direction,slot=slot,attempt=attempt,prompt=prompt,
                referenced_image_paths=[str(p) for p in refs],destination=str(destination))
    batch.dump(batch.OUT/'pending-job.json',result)
    return result

def next_job(phase):
    manifest=json.loads(batch.MANIFEST.read_text(encoding='utf-8'))
    for species in manifest['units']:
        if phase=='bibles':
            if not (batch.SOURCE/species/'bible-original.png').exists():return job(species)
            continue
        for direction in ('SE','NE'):
            for slot in batch.pilot.COUNTS:
                for attempt in range(1,5):
                    path=batch.OUT/'rows'/species/direction/slot/f'attempt{attempt}'/'report.json'
                    if path.exists():
                        if json.loads(path.read_text(encoding='utf-8'))['pass_all']:break
                    else:return job(species,direction,slot,attempt)
    return None

def accept(generated):
    pending=json.loads((batch.OUT/'pending-job.json').read_text(encoding='utf-8'))
    destination=Path(pending['destination'])
    folder=batch.SOURCE/pending['species']
    prompt_path=destination.with_name(destination.stem+'-prompt.txt') if pending['phase']=='row' else folder/'bible-prompt.txt'
    exact_path=folder/'exact-prompt-text.json'
    exact=json.loads(exact_path.read_text(encoding='utf-8')) if exact_path.exists() else {}
    exact[prompt_path.relative_to(folder).as_posix()]=pending['prompt']
    batch.dump(exact_path,exact)
    assert not destination.exists(), 'Preserve existing raw image'
    shutil.copyfile(generated,destination)
    assert batch.pilot.sha(destination)==batch.pilot.sha(Path(generated))
    if pending['phase']=='bible':report=batch.bible(pending['species'])
    else:report=batch.row(pending['species'],pending['direction'],pending['slot'],pending['attempt'])
    call={k:pending[k] for k in ('species','phase','direction','slot','attempt')}
    call.update(path=destination.relative_to(batch.ROOT).as_posix(),generatedPath=generated,passed=report['pass_all'],failures=report.get('failures',[]),
        generated_date_utc=datetime.now(timezone.utc).isoformat(),transparent_background=True,
        generation_model='GPT internal image generation',references=pending['referenced_image_paths'],sha256=batch.pilot.sha(destination))
    with (destination.parents[2] if pending['phase']=='row' else destination.parent).joinpath('generation-calls.jsonl').open('a',encoding='utf-8') as stream:
        stream.write(json.dumps(call,ensure_ascii=False)+'\n')

if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('mode',choices=['next','accept']);parser.add_argument('--phase',choices=['bibles','rows'],default='bibles');parser.add_argument('--generated')
    args=parser.parse_args()
    if args.mode=='next':print(json.dumps(next_job(args.phase),ensure_ascii=True))
    else:accept(args.generated)
