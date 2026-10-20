"""Offline batch art preparation and QA. Never invokes Godot or edits live profiles."""
from pathlib import Path
import argparse
import hashlib
import json
import sys
import subprocess
from PIL import Image, ImageDraw
import numpy as np
import run_v131_redraw_pilot as pilot
import sprite_sheet_qa as qa
import write_imagegen_source as provenance

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / 'assets/source/imagegen/v131_redraw_batch1'
OUT = ROOT / 'tmp/v131_redraw/batch/batch1'
SHEETS = ROOT / 'assets/sprites/v131_redraw_batch1'
MANIFEST = SOURCE / 'manifest.json'
BATCH = 'batch1'
GENERATED_DATE = '2026-10-20'
ENEMY_IDS = json.loads((ROOT/'assets/source/imagegen/v131_redraw_batch1/next-batches.json').read_text(encoding='utf-8'))['batch2_enemies']
EXCLUDED = {'goblin', 'imp', 'bridge_troll'}
TRAITS = {
 'anti_magic_archer': ('Silver-white haired female archer with teal blue hood and cape, silver armor, tan bow with gold fittings, brown boots and leather quiver. Preserve feminine face and original bow, no staff.', 'draw bow F1/F2 release F3 then recover F4/F5/F6, no detached arrow', 'raise held bow in an anti-magic aim'),
 'bounty_tracker': ('Rugged brown-haired male bounty hunter, dark leather and bronze armor, heavy fur shoulder mantle, tattered dark brown cape, compact crossbow and leather belts, sturdy brown boots.', 'aim held crossbow F1/F2 release F3 then recover, no detached bolt', 'inspect and raise held crossbow'),
 'bronze_automaton': ('Squat bulky bronze brass clockwork robot with round riveted boiler torso, orange glowing chest furnace, domed cylindrical head, two upright exhaust tubes, massive cylindrical brass fists and segmented short legs. No human face.', 'punch forward with heavy brass fist', 'brace both brass fists beside chest furnace'),
 'choir_exorcist': ('Young brown-haired male exorcist with white and gold long choir robe, navy mantle, golden sun-shaped staff in hand and an open dark prayer book held close. Preserve original human cleric.', 'thrust sun staff forward', 'raise sun staff while holding open prayer book'),
 'coal_spark': ('Small stocky black charcoal volcanic imp elemental, jagged coal head and shoulders, orange ember eyes and mouth, orange molten cracks, attached orange flame plume on head, clawed stone hands and short legs.', 'swipe forward with clawed coal fist', 'flare its connected head flame while bracing hands'),
 'combat_alchemist': ('Brown-haired male battlefield alchemist with dark goggles, brown brass armored vest and leather belts, olive green trousers, gloves and boots, green potion bottles and brass backpack apparatus. Preserve original human scientist and green bottles.', 'thrust held green bottle forward without throwing or detached liquid', 'hold green potion bottle up near chest'),
 'dusk_courier': ('Small purple-black bat demon courier, large purple bat wings, pointed dark ears and pale eyes, dark violet clothing and hood, silver armor accents, small golden brown mail satchel held near body. Preserve winged courier identity.', 'swipe forward with wing and satchel', 'raise the same attached mail satchel'),
 'engineer': ('Human male engineer in rounded dark steel hardhat with brass emblem, dark moustached face, rust-red scarf, brown leather work coat, brass tool belt, compact hammer and metal wrench held close. No new gun.', 'swing compact hammer forward', 'raise the same metal wrench to adjust gear'),
 'explorer': ('Young brown-haired human adventurer with green scarf and shoulder cape, brown leather vest and boots, short silver sword and small round wooden shield with metal rim. Preserve cheerful youthful face.', 'wind up sword F1/F2 slash F3 recover F4/F5/F6', 'brace small round shield in front'),
 'investigator': ('Young brown-haired human investigator in oversized brown peaked detective cap, long brown leather coat and belts, brown boots, round gold magnifying glass and small pouch. Preserve detective cap and magnifier.', 'thrust held magnifying glass forward', 'inspect through held gold magnifying glass'),
 'ledger_binder': ('Living golden brown book-shaped robed ledger construct with book cover head, parchment pages and cream ribbon scroll tendrils, gold trim and dark red markings, thick layered paper robe and small gold feet. No humanoid face or new weapons.', 'lash forward with connected parchment ribbon', 'lift connected scroll tendrils close to ledger body'),
 'monster_binder': ('Silver-haired female human beast binder with high ponytail, navy blue and white coat, silver armor, dark boots, held short chain ending in small metal anchor and golden brown woven capture cage. Preserve ponytail chain and cage.', 'swing connected short chain forward while cage stays held', 'lift woven capture cage near body'),
 'reliquary_guard': ('Squat heavy gold-armored reliquary knight with fully enclosed pointed white-silver helmet crest, dark face slit, navy blue cloth, huge golden lantern cage shield and short gold flanged mace. Preserve lantern shield.', 'wind up mace F1/F2 strike F3 recover F4/F5/F6', 'brace golden lantern cage shield'),
 'root_tender': ('Hunched large humanoid tree-root guardian, thick tangled brown bark limbs, moss-green foliage over back and head, small glowing amber eyes, root fingers, curved hooked wooden staff held close. Preserve living tree anatomy.', 'swing curved root staff forward', 'brace hooked wooden staff as attached leaves shift'),
 'royal_field_medic': ('Light brown-haired female royal medic with white cream nurse cap, white and gold long coat over green dress, brown boots, gold staff with green round medical orb and cream medical shoulder satchel. Preserve cap staff and satchel.', 'tap forward with green-orb staff', 'raise connected green staff orb in healing gesture'),
 'royal_scout': ('Young human royal scout with blue hood and long blue cape, brown leather armor, silver bracers, gold trimmed curved short bow and quiver, dark brown boots. Preserve hooded archer silhouette.', 'draw bow F1/F2 release F3 recover F4/F5/F6, no detached arrow', 'raise the same held bow in scouting aim'),
 'armored_beetle': ('Low squat armored beetle, oval segmented dark bronze domed shell, brass trim and rivets, purple gem details and purple eyes, six short dark legs, original small armored horn. No humanoid limbs or new giant horns.', 'ram with armored head', 'brace shell defensively'),
 'bat_courier': ('Small navy-purple bat courier, enormous triangular ears, purple moon-pinned cap and purple cloak, purple eyes, compact bat wings, crescent charm, brown leather mail satchel, letter held near chest. Preserve messenger outfit.', 'swipe with wing and satchel', 'present a delivery letter close to body'),
 'candle_wisp': ('Cream-white anthropomorphic melted wax candle with a drooping friendly face, orange wick flame on top, melted wax puddle feet. No arms carrying weapons, no extra props.', 'lean forward with connected wick flame', 'raise its connected wick flame'),
 'crumpled_map': ('Living folded golden parchment map, curled scroll ends, jagged folded corners, red map marks, tiny face in parchment. No humanoid body, no legs added, no weapons.', 'thrust curled front parchment edge', 'unfold and refold parchment edges'),
 'curse_doll': ('Small worn beige cloth rag doll with large plum-purple patchwork hood and stitched hair, mismatched stitched face, buttons and tied cloth limbs. Preserve soft plush shape.', 'swing its cloth arms', 'press stitched hands together in a curse gesture'),
 'ghost_housemaid': ('Small lavender ghost maid with pale lavender face, flowing purple hair and skirt, white frilled maid headband and apron, brown cleaning broom held in hands. Preserve spectral maid identity.', 'sweep forward with broom', 'lift broom in cleaning magic gesture'),
 'glue_snail': ('Small pastel lavender snail with drooping stalk eyes, rounded face, large bronze-gold spiral house shell with tiny window and chimney, purple trim and small gold fittings. No humanoid torso or limbs, no additional weapons.', 'thrust head forward while keeping shell level', 'draw into shell then stretch head out'),
 'graveyard_hound': ('Small stocky purple-black charcoal ghost hound, large pointed ears, bright icy blue eyes and blue markings, bone collar and attached curled tail carrying a blue ghost-flame lantern. Quadruped, no rider.', 'bite forward', 'howl while the connected blue tail lantern brightens'),
 'hollow_armor': ('Empty squat silver dark steel knight armor, slit helmet, large sweeping red plume and ragged red scarf/cape, brown leather accents, short dark metal weapon. Face stays hidden in helmet.', 'swing its short metal weapon', 'brace armored forearms in a guard pose'),
 'kobold_scout': ('Small green-brown reptilian kobold scout, long snout, tan horns and ochre spines, pointed ears, green hood/cloak and leather scout straps, upright torch held by hand. Preserve reptile anatomy.', 'jab forward with hand-held torch', 'lift the same connected torch to scout'),
 'mimic_porter': ('Living squat golden-brown wooden treasure chest, hinged lid with jagged white teeth and red tongue inside, gold metal corners, short clawed feet and small carrying straps. No humanoid face.', 'snap toothed chest lid forward', 'open chest lid revealing teeth and tongue'),
 'mole_digger': ('Squat brown anthropomorphic mole miner, bright golden yellow hardhat with lamp, dark goggles, huge silver digging claws, brown work clothes and round snout. No new pickaxe.', 'rake forward with its large digging claws', 'brace and dig with connected claws'),
 'moon_tracker': ('Small dark violet wolf/cat hunter with very large pointed ears and purple eyes, navy blue hood and cape with white crescent ornament, curved bow and quiver held close. Preserve original hooded animal archer silhouette, do not replace bow with a blade.', 'draw curved bow F1/F2, release F3 without detached projectile, lower F4/F5/F6', 'raise curved bow in a tracking stance'),
 'rat_union': ('A single tightly clustered trio of THREE small gray rats per animation pose, pink ears and red-pink tails, all wearing matching red headbands, holding one cheese-shaped yellow protest placard. Preserve three-rat group, not a single rat. Three rats overlap into ONE connected compact silhouette.', 'jab forward as a tightly connected three-rat group holding placard', 'raise the cheese placard while all three rats rally in a compact connected cluster'),
 'river_frog': ('Plump teal-green river frog, very broad sleepy smiling face and half-closed eyes, pale cream-yellow belly, tiny water-lily leaf cap, wet folded petition sheet held close, tiny golden ornament and short squat frog limbs. No new humanoid costume.', 'thrust its front forelimbs', 'spread front forelimbs holding its petition sheet'),
 'slime': ('Bright but dungeon-muted translucent blue low domed slime with simple happy dark eyes, shiny soft jelly body, small gold-and-copper circular SHIELD attached on its right side. No limbs or face additions.', 'lean and bash forward as one jelly body with attached shield', 'ripple and compress jelly body around its attached round shield'),
 'spider_tailor': ('Small lavender-purple spider tailor, rounded segmented abdomen, many short purple legs, purple eyes and white-silver forelock, tiny purple work cap, silver sewing needle held by a front leg, purple thread spool and thimble accessories. Preserve spider anatomy.', 'thrust held sewing needle', 'move front legs and needle in a sewing gesture with attached thread only'),
 'spore_healer': ('Small friendly mushroom healer, large scarlet red mushroom cap with white dots, beige face and stalk body, olive green robe and cape, brown pouch, gold staff with connected orange lamp-like head. Preserve original mushroom and healer outfit.', 'tap forward with its staff', 'lift its staff in a healing gesture'),
 'stone_sentinel': ('Stocky charcoal gray basalt gargoyle golem, squat chunky cracked rock body, small deep-set amber eyes, TWO short stone horns, folded stone wings, broad stony shoulders and fists, thick rocky legs, iron gate motif. No weapon or clothing.', 'punch forward with stone fist', 'brace both rock fists against chest'),
 'under_bed_shadow': ('Small dark purple shadow creature concealed under a draped off-white ragged bedsheet, bright violet eyes in a dark hollow face, trailing pale cloth hem and small dark shadow hands. No human face, no skeleton.', 'reach forward with connected shadow hand', 'lift connected shadow hands under draped sheet'),
 'war_drummer': ('Small tan skeletal goblin drummer, grinning skull face with dark sockets, red wrapped turban with dark feather and long red scarf, bronze-gold round drum strapped to belly, two short gold drumsticks held in hands. Keep drum and turban.', 'strike the strapped drum with drumstick', 'raise both sticks then rally with drumbeat'),
}

def dump(path, data):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(data, ensure_ascii=False, indent=2)+'\n', encoding='utf-8')

def legacy_frame(entry):
    path = ROOT / entry['sheet'].removeprefix('res://')
    image = Image.open(path).convert('RGBA')
    w, h = entry['grid']['cell_size']
    index = entry['animations']['idle']['frames'][0]
    cols = entry['grid']['columns']
    return image.crop((index % cols*w, index//cols*h, index % cols*w+w, index//cols*h+h))

def prepare():
    document = json.loads((ROOT/'data/unit_visual_profiles.json').read_text(encoding='utf-8'))
    units = ({k:v for k,v in document['units'].items() if v['faction']=='monster' and k not in EXCLUDED}
             if BATCH=='batch1' else {k:document['units'][k] for k in ENEMY_IDS})
    assert len(units)==(21 if BATCH=='batch1' else len(ENEMY_IDS))
    OUT.mkdir(parents=True, exist_ok=True)
    records = {}
    board = Image.new('RGB', (960, 924), '#242a2d')
    draw = ImageDraw.Draw(board)
    for i, (species, entry) in enumerate(units.items()):
        reference = Image.new('RGBA', (768, 384))
        for j,direction in enumerate(('SE','NE')):
            frame = legacy_frame(entry['directions'].get(direction,entry['directions']['SE']))
            frame.thumbnail((360,330), Image.Resampling.LANCZOS)
            reference.alpha_composite(frame, (j*384+(384-frame.width)//2, 25))
        reference.save(OUT/f'{species}-original-reference.png')
        tile=reference.copy(); tile.thumbnail((310,105), Image.Resampling.LANCZOS)
        x=(i%3)*320;y=(i//3)*132
        board.paste(tile,(x+(320-tile.width)//2,y+20),tile)
        draw.text((x+6,y+4),species,fill='white')
        keep = ('source_path','faction','display_height','hp_offset','name_offset','base_name_offset')
        legacy = {key:entry[key] for key in keep}
        legacy['directions']={direction:{key:profile[key] for key in ('sheet','grid','animations')} for direction,profile in entry['directions'].items()}
        records[species] = dict(legacy=legacy, size_class='LARGE' if entry['display_height']>150 else 'SMALL',
            body_height=184 if entry['display_height']>150 else 152,
            status='pending', identity='', palette=[])
    board.save(OUT/'originals-review.png')
    style = Image.new('RGBA',(960,320))
    for i,species in enumerate(('goblin','imp','bridge_troll')):
        im=Image.open(ROOT/f'assets/source/imagegen/v131_redraw/{species}/bible-original.png').convert('RGBA')
        im.thumbnail((318,318),Image.Resampling.LANCZOS)
        style.alpha_composite(im,(320*i,0))
    style.save(OUT/'approved-style-reference.png')
    # Same generous-gutter reference geometry as pilot2: layout only, no sprite painting.
    guide=Image.new('RGBA',(1536,512));d=ImageDraw.Draw(guide)
    for i in range(6):
        x=i*256
        d.rectangle((x+70,100,x+185,450),outline='#555A5E',width=2)
        d.line((x,450,x+255,450),fill='#9D7C5B')
    guide.save(OUT/'gutter-guide.png')
    if MANIFEST.exists(): raise ValueError('Manifest already exists; preserve progress')
    base='7623ad8385035f8b88f7662981c6fb57b986706f' if BATCH=='batch1' else subprocess.check_output(['git','rev-parse','HEAD'],cwd=ROOT,text=True).strip()
    dump(MANIFEST,dict(batch=BATCH,target='1.3.1',base=base,
        runtime_connection=False,counts=pilot.COUNTS,units=records))
    print('Prepared',len(records),'original references; live profiles unchanged')

def setup():
    from scipy.cluster.vq import kmeans2
    manifest=json.loads(MANIFEST.read_text(encoding='utf-8'))
    for species,record in manifest['units'].items():
        old=record['legacy']
        record['legacy']={key:old[key] for key in ('source_path','faction','display_height','hp_offset','name_offset','base_name_offset')}
        record['legacy']['directions']={direction:{key:profile[key] for key in ('sheet','grid','animations')} for direction,profile in old['directions'].items()}
        record['identity'],record['attack'],record['skill']=TRAITS[species]
        pixels=np.array(Image.open(OUT/f'{species}-original-reference.png').convert('RGBA'))
        colors=pixels[:,:,:3][pixels[:,:,3]>=200].astype(float)
        centers,_=kmeans2(colors[::max(1,len(colors)//12000)],7,minit='++',seed=131)
        record['palette']=[''.join(f'{int(c):02X}' for c in rgb) for rgb in np.clip(np.round(centers),0,255).astype(int)]
    if 'armored_beetle' in manifest['units']:
        manifest['units']['armored_beetle']['palette']=['55473D','806442','B08A51','36323A','685075','A79579','27292D']
    manifest['input_visual_views']=[dict(path='originals-review.png',size=[960,924]),dict(path='approved-style-reference.png',size=[960,320])]
    manifest['input_visual_views'].append(dict(path='gutter-guide.png',size=[1536,512],limit_exception='accidental oversized initial guide view; use 960px previews thereafter') if BATCH=='batch1' else dict(path='gutter-guide-preview.png',size=[960,320]))
    dump(MANIFEST,manifest)
    print('Configured identities and seven-color original palettes for',len(manifest['units']),'species')

def bible(species):
    path=SOURCE/species/'bible-original.png'
    image=Image.open(path).convert('RGBA'); alpha=np.array(image)[:,:,3]
    report=dict(species=species,size=list(image.size),alpha_min=int(alpha.min()),alpha_max=int(alpha.max()),
                transparent_pixels=int((alpha==0).sum()),sha256=pilot.sha(path),
                pass_all=bool((alpha==0).any() and (alpha>=128).any()))
    dump(SOURCE/species/'bible-audit.json',report)
    print(json.dumps(report))
    return report

def configure(species, record):
    pilot.PALETTES[species]=record['palette']

def row(species, direction, slot, attempt):
    manifest=json.loads(MANIFEST.read_text(encoding='utf-8'))
    configure(species,manifest['units'][species])
    path=SOURCE/species/direction/slot/f'attempt{attempt}.png'
    output=OUT/'rows'/species/direction/slot/f'attempt{attempt}'
    try:
        # Reuse the unmodified pilot component ownership, common scale and QA gates.
        strip,profile,report=pilot.assemble(path,species,slot)
        record=manifest['units'][species]
        # Pilot has a two-class height choice. Large batch creatures use its troll branch.
        if record['body_height']==184:
            pilot.PALETTES['bridge_troll']=record['palette']
            strip,profile,report=pilot.assemble(path,'bridge_troll',slot)
        output.mkdir(parents=True,exist_ok=True)
        strip.save(output/'assembled.png',optimize=True)
        dump(output/'profile.json',profile)
    except (ValueError,IndexError) as exc:
        report=dict(pass_all=False,failures=[str(exc)])
    visual_path=SOURCE/species/'visual-review.json'
    if visual_path.exists():
        visual=json.loads(visual_path.read_text(encoding='utf-8'))
        rejection=visual.get('rejected_rows',{}).get(f'{direction}/{slot}/attempt{attempt}')
        if rejection:
            report['pass_all']=False
            report['failures'].append('Visual QA: '+rejection)
    report.update(species=species,direction=direction,slot=slot,attempt=attempt)
    dump(output/'report.json',report)
    details={}
    if report.get('frames'):
        details=dict(height_spread_percent=report['frames'][0]['height_spread_percent'],
                     max_palette_distance=max(r['palette_distance'] for r in report['frames']))
    print(json.dumps(dict(species=species,direction=direction,slot=slot,attempt=attempt,
        passed=report['pass_all'],failures=report['failures'],**details),ensure_ascii=False))
    return report

def review_direction(species, direction, chosen):
    """Missing rows are explicit review blanks, never accepted runtime frames."""
    board=Image.new('RGB',(768,888),'#222a2c');draw=ImageDraw.Draw(board)
    for row_index,(slot,count) in enumerate(pilot.COUNTS.items()):
        if (direction,slot) not in chosen:
            draw.rectangle((0,row_index*148,767,row_index*148+147),outline='#d96c68',width=2)
            draw.text((12,row_index*148+55),'MISSING / NOT ADOPTED: '+slot,fill='#f2aaa1')
            continue
        strip=Image.open(chosen[(direction,slot)][0]/'assembled.png').convert('RGBA')
        for frame in range(count):
            im=strip.crop((frame*256,0,(frame+1)*256,256));im.thumbnail((128,128))
            board.paste(im,(frame*128,row_index*148),im)
            draw.text((frame*128+3,row_index*148+129),slot+' '+str(frame)+(' HIT' if slot=='attack' and frame==2 else ''),fill='white')
    board.save(OUT/f'{species}-{direction}-all-animations.png')

def reviews(manifest):
    species_list=list(manifest['units'])
    bible_board=Image.new('RGB',(960,924),'#242a2d');draw=ImageDraw.Draw(bible_board)
    tile_height=min(132,924//((len(species_list)+2)//3))
    for i,species in enumerate(species_list):
        x=i%3*320;y=i//3*tile_height
        original=Image.open(OUT/f'{species}-original-reference.png').convert('RGBA');original.thumbnail((80,min(90,tile_height-32)))
        bible_im=Image.open(SOURCE/species/'bible-original.png').convert('RGBA');bible_im.thumbnail((235,min(110,tile_height-20)))
        bible_board.paste(original,(x+2,y+30),original);bible_board.paste(bible_im,(x+83,y+20),bible_im)
        draw.text((x+4,y+3),species+' | OLD / NEW',fill='white')
    bible_board.save(OUT/'bibles-review.png')
    for group in range((len(species_list)+6)//7):
        board=Image.new('RGB',(960,960),'#242a2d');draw=ImageDraw.Draw(board)
        for j,species in enumerate(species_list[group*7:(group+1)*7]):
            x=j%2*480;y=j//2*240
            original=Image.open(OUT/f'{species}-original-reference.png').convert('RGBA');original.thumbnail((135,185))
            bible_im=Image.open(SOURCE/species/'bible-original.png').convert('RGBA');bible_im.thumbnail((340,205))
            board.paste(original,(x+2,y+35),original);board.paste(bible_im,(x+138,y+24),bible_im)
            draw.text((x+5,y+4),species+' | ORIGINAL / BIBLE',fill='white')
        board.save(OUT/f'bible-qa-{group+1}.png')
    for group in range((len(species_list)+2)//3):
        board=Image.new('RGB',(960,960),'#242a2d');draw=ImageDraw.Draw(board)
        for j,species in enumerate(species_list[group*3:(group+1)*3]):
            x=j*320
            bible_im=Image.open(SOURCE/species/'bible-original.png').convert('RGBA');bible_im.thumbnail((315,180))
            board.paste(bible_im,(x+2,20),bible_im)
            draw.text((x+4,2),species+' / SE / NE',fill='white')
            for n,direction in enumerate(('SE','NE')):
                im=Image.open(OUT/f'{species}-{direction}-all-animations.png');im.thumbnail((320,370))
                board.paste(im,(x,210+n*375))
        board.save(OUT/f'animation-qa-{group+1}.png')

def finish():
    manifest=json.loads(MANIFEST.read_text(encoding='utf-8'))
    drafts={}; incomplete={}; summary=[]; issues=[]
    bible_board=Image.new('RGB',(960,924),'#242a2d');bd=ImageDraw.Draw(bible_board)
    for index,(species,record) in enumerate(manifest['units'].items()):
        folder=SOURCE/species
        exact_path=folder/'exact-prompt-text.json'
        exact=json.loads(exact_path.read_text(encoding='utf-8')) if exact_path.exists() else {}
        for prompt_file in sorted(folder.rglob('*-prompt.txt')):
            text=prompt_file.read_text(encoding='utf-8')
            key=prompt_file.relative_to(folder).as_posix()
            if key not in exact: exact[key]=text[:-1] if text.endswith('\n') else text
            prompt_file.write_text(text.rstrip()+'\n',encoding='utf-8')
        dump(exact_path,exact)
        bible_path=folder/'bible-original.png'
        if bible_path.exists():
            im=Image.open(bible_path).convert('RGBA');im.thumbnail((310,105),Image.Resampling.LANCZOS)
            x=index%3*320;y=index//3*132
            bible_board.paste(im,(x+(320-im.width)//2,y+22),im)
            bd.text((x+5,y+4),species,fill='white')
        chosen={};missing=[]
        for direction in ('SE','NE'):
            for slot in pilot.COUNTS:
                candidates=[]
                for report_path in sorted((OUT/'rows'/species/direction/slot).glob('attempt*/report.json')):
                    report=json.loads(report_path.read_text(encoding='utf-8'))
                    summary.append({k:report[k] for k in ('species','direction','slot','attempt','pass_all','failures')})
                    if report['pass_all']: candidates.append((report_path.parent,report))
                if candidates:chosen[(direction,slot)]=candidates[-1]
                else:missing.append(direction+'/'+slot)
        record['missing']=missing
        record['status']='complete' if not missing else 'partial' if chosen else 'pending'
        if missing: issues.append(dict(species=species,missing=missing))
        for direction in ('SE','NE'):
            review_direction(species,direction,chosen)
        directions={};audit=[];runtime=[]
        for direction in ('SE','NE'):
            if any((direction,slot) not in chosen for slot in pilot.COUNTS): continue
            sheet=Image.new('RGBA',(1536,1536));animations={}
            for row_index,(slot,count) in enumerate(pilot.COUNTS.items()):
                row_folder,report=chosen[(direction,slot)]
                sheet.paste(Image.open(row_folder/'assembled.png'),(0,row_index*256))
                spec=json.loads((row_folder/'profile.json').read_text(encoding='utf-8'))['animations'][slot]
                spec['frames']=[row_index*6+i for i in range(count)]
                spec['fps']=dict(idle=5,move=10,attack=12.5,skill=12,hit=11.11111111111111,death=7)[slot]
                animations[slot]=spec;audit.append(report)
            destination=SHEETS/f'{species}_sheet{("_ne" if direction=="NE" else "")}.png'
            destination.parent.mkdir(parents=True,exist_ok=True);sheet.save(destination,optimize=True)
            runtime.append(destination)
            profile=dict(sheet='res://'+destination.relative_to(ROOT).as_posix(),
                grid=dict(columns=6,rows=6,cell_size=[256,256]),pivot=[128,232],native_facing_right=True,
                body_height=record['body_height'],body_width=172 if record['body_height']==184 else 136,
                animations=animations,palette=[[int(c[j:j+2],16) for j in (0,2,4)] for c in record['palette']])
            sheet_report=qa.inspect(sheet,profile)
            assert sheet_report['native_alpha'] and len(sheet_report['frames'])==28
            assert all(not r['empty'] and r['height_check']!='REVIEW' and r['foot_check']=='PASS' and r['edge_pixels']==0 and r['fringe_noise_pixels']==0 for r in sheet_report['frames'])
            directions[direction]=profile
            dump(OUT/'sheets'/species/direction/'profile.json',profile)
            dump(OUT/'sheets'/species/direction/'report.json',sheet_report)
            qa.contact_sheet(sheet,profile,OUT/f'{species}-{direction}-all-animations.png')
        # One original/bible/all-SE board for every species, including explicit missing-row blanks.
        board=Image.new('RGB',(960,960),'#242a2d');d=ImageDraw.Draw(board)
        original=Image.open(OUT/f'{species}-original-reference.png').convert('RGBA');original.thumbnail((340,180))
        board.paste(original,(10,18),original)
        bi=Image.open(bible_path).convert('RGBA');bi.thumbnail((580,180));board.paste(bi,(370,18),bi)
        contact=Image.open(OUT/f'{species}-SE-all-animations.png');contact.thumbnail((960,740))
        board.paste(contact,((960-contact.width)//2,210))
        d.text((10,0),species+' | ORIGINAL SE/NE / NEW BIBLE / ALL NEW SE ANIMATIONS',fill='white')
        board.save(OUT/f'{species}-review.png')
        legacy=record['legacy']
        entry={key:legacy[key] for key in ('source_path','faction','display_height','hp_offset','name_offset','base_name_offset')}
        entry.update(enabled=False,directions=directions)
        if not missing: drafts[species]=entry
        else: incomplete[species]=dict(**entry,missing=missing,eligible_for_registration=False)
        audit=[report for _,report in chosen.values()]
        dump(folder/'assembly-audit.json',dict(status=record['status'],missing=missing,selected_rows=audit))
        if runtime:
            sources=sorted(folder.rglob('*.png'))
            prompts=[p.with_name(p.stem+'-prompt.txt') if p.stem.startswith(('attempt','bible-attempt')) else folder/'bible-prompt.txt' for p in sources]
            dest,content,paths=provenance.render(sources,prompts,runtime,folder/'SOURCE.md','v1.3.1',GENERATED_DATE,
                BATCH+' candidate art only, not registered in live unit_visual_profiles.json. Native transparent GPT RGBA. '
                'Reuse pilot2 connected-alpha ownership, common row scale, 256 cells, solid contact baseline y=232, '
                'Lanczos and authorized alpha1..8 cleanup only. No background extraction, repainting, Godot or runtime wiring. '
                'Each attempt and chosen-row audit retained. Reference bibles have delegated batch identity review; final user approval is pending. '
                'Exact generation prompt strings, including terminal spaces, are preserved in exact-prompt-text.json; text files normalize terminal whitespace for policy. '
                'The runtime-path field names standalone runtime-ready candidate sheets, not a claim of live use. '
                'Generated date uses UTC; individual creation records are in generation-calls.jsonl. '
                'See assembly-audit.json and manifest.json for uncompleted or rejected rows.')
            if dest.exists() and dest.read_text(encoding='utf-8')==content:
                print('SOURCE_POLICY',species,'UNCHANGED (previously validated)',flush=True)
            else:
                print('SOURCE_POLICY',species,provenance.validate_policy(content,dest,paths),flush=True)
            dest.write_text(content,encoding='utf-8')
    reviews(manifest)
    dump(SOURCE/'profile-draft.json',dict(schema_version=1,runtime_connection=False,redraw_profiles=drafts,incomplete_profiles=incomplete))
    dump(SOURCE/'row-summary.json',summary)
    dump(SOURCE/'remaining.json',issues)
    dump(MANIFEST,manifest)
    dump(OUT/'summary.json',dict(complete=list(drafts),remaining=issues,attempts=len(summary),
        failed_attempts=sum(not r['pass_all'] for r in summary)))
    special={'trainee_hero','roman','royal_strategist_evelyn','official_hero_leon','selen_trainee_paladin','official_paladin_selen','guild_commissioner_roman','rival_brassa_council_champion','rival_mirella_council_champion','rival_vesper_council_champion'}
    units=json.loads((ROOT/'data/unit_visual_profiles.json').read_text(encoding='utf-8'))['units']
    enemies=[k for k,v in units.items() if v['faction']=='enemy'];regular=[k for k in enemies if k not in special]
    batch2=regular[:16];batch3=regular[16:]+[k for k in enemies if k in special]
    assert len(batch2)==16 and len(batch3)==17 and set(batch2).isdisjoint(batch3)
    if BATCH=='batch1':
        dump(SOURCE/'next-batches.json',dict(carryover_batch1=issues,batch2_enemies=batch2,batch3_enemies=batch3,rule='All bosses and special characters reserved for batch3; 16/17 split.'))
    else:
        previous=json.loads((ROOT/'assets/source/imagegen/v131_redraw_batch1/next-batches.json').read_text(encoding='utf-8'))
        dump(SOURCE/'next-batches.json',dict(carryover_batch1=previous['carryover_batch1'],carryover_batch2=issues,batch3_enemies=batch3,
            rule='Batch1 retry budgets remain exhausted and untouched; batch2 carryover is additional to the 17 batch3 enemies.'))
    print('BATCH_SUMMARY',json.dumps(dict(complete=list(drafts),remaining=issues,attempts=len(summary))))

def verify():
    import subprocess
    document=json.loads((ROOT/'data/unit_visual_profiles.json').read_text(encoding='utf-8'))
    baseline=json.loads(subprocess.check_output(['git','show','7623ad83:data/unit_visual_profiles.json'],cwd=ROOT))
    assert document==baseline, 'Live profiles changed'
    manifest=json.loads(MANIFEST.read_text(encoding='utf-8'))
    draft=json.loads((SOURCE/'profile-draft.json').read_text(encoding='utf-8'))
    summary=json.loads((SOURCE/'row-summary.json').read_text(encoding='utf-8'))
    expected=({k for k,v in document['units'].items() if v['faction']=='monster'}-EXCLUDED) if BATCH=='batch1' else set(ENEMY_IDS)
    assert set(manifest['units'])==expected
    assert draft['runtime_connection'] is False
    assert set(draft['redraw_profiles'])|set(draft['incomplete_profiles'])==expected
    raw=[]
    for path in sorted(SOURCE.rglob('*.png')):
        image=Image.open(path).convert('RGBA');alpha=np.array(image)[:,:,3]
        assert (alpha==0).any() and (alpha>=128).any(), 'No native alpha: '+str(path)
        raw.append(dict(path=path.relative_to(ROOT).as_posix(),sha256=pilot.sha(path),size=list(image.size),
                        alpha_min=int(alpha.min()),alpha_max=int(alpha.max())))
    sheets=0;frames=0;selected_rows=0;selected_frames=0;max_palette=0;max_foot=0;max_edge=0;max_fringe=0
    for species,record in manifest['units'].items():
        for direction in ('SE','NE'):
            for slot in pilot.COUNTS:
                candidates=[r for r in summary if r['species']==species and r['direction']==direction and r['slot']==slot]
                assert candidates and len(candidates)<=4
                passing=[r for r in candidates if r['pass_all']]
                if not passing: continue
                chosen=passing[-1]
                report=json.loads((OUT/'rows'/species/direction/slot/f"attempt{chosen['attempt']}"/'report.json').read_text(encoding='utf-8'))
                assert report['pass_all'] and not report['failures']
                assert pilot.sha(ROOT/report['source'])==report['source_sha256']
                assert report['neighbor_solid_pixels']==0 and report['unassigned_visible_pixels']==0
                selected_rows+=1;selected_frames+=len(report['frames'])
                max_palette=max(max_palette,max(r['palette_distance'] for r in report['frames']))
                max_foot=max(max_foot,max(abs(r['foot_delta']) for r in report['frames']))
                max_edge=max(max_edge,max(r['edge_pixels'] for r in report['frames']))
                max_fringe=max(max_fringe,max(r['fringe_noise_pixels'] for r in report['frames']))
    for species,entry in (draft['redraw_profiles']|draft['incomplete_profiles']).items():
        assert entry['enabled'] is False
        for key in ('display_height','hp_offset','name_offset','base_name_offset'):
            assert entry[key]==document['units'][species][key]
        if species in draft['incomplete_profiles']:
            assert entry['eligible_for_registration'] is False
        for direction,profile in entry['directions'].items():
            assert profile['pivot']==[128,232] and profile['grid']==dict(columns=6,rows=6,cell_size=[256,256])
            image=Image.open(ROOT/profile['sheet'].removeprefix('res://')).convert('RGBA')
            report=qa.inspect(image,profile);assert report['native_alpha']
            assert all(not r['empty'] and r['height_check']!='REVIEW' and r['foot_check']=='PASS' and r['edge_pixels']==0 and r['fringe_noise_pixels']==0 and r['palette_distance']<=75 for r in report['frames'])
            used=[]
            for slot,count in pilot.COUNTS.items():
                assert len(profile['animations'][slot]['frames'])==count
                used+=profile['animations'][slot]['frames']
            attack=profile['animations']['attack']
            assert attack['strike_frame']==2 and attack['phases']==dict(anticipation=[0,1],contact=[2],recovery=[3,4,5])
            assert attack['frame_seconds']==[.08,.08,.06,.06,.06,.08]
            for index in set(range(36))-set(used):
                assert image.crop((index%6*256,index//6*256,index%6*256+256,index//6*256+256)).getbbox() is None
            sheets+=1;frames+=len(report['frames'])
    review=list(OUT.glob('*review.png'))+list(OUT.glob('*qa-*.png'))
    assert all((OUT/f'{species}-review.png').exists() for species in expected)
    assert all(max(Image.open(p).size)<=960 for p in review)
    result=dict(batch_status='partial' if draft['incomplete_profiles'] else 'complete',live_profiles_unchanged=True,
        native_images=len(raw),raw_images=raw,row_attempts=len(summary),failed_row_attempts=sum(not r['pass_all'] for r in summary),
        complete_species=list(draft['redraw_profiles']),incomplete_species=list(draft['incomplete_profiles']),
        selected_rows=selected_rows,selected_frames=selected_frames,candidate_sheets=sheets,candidate_sheet_frames=frames,
        max_palette_distance=max_palette,max_foot_error=max_foot,max_edge_pixels=max_edge,max_fringe_noise=max_fringe,
        godot_executed=False,runtime_connection=False,accepted_asset_verification='PASS')
    dump(SOURCE/'verification.json',result)
    print('BATCH_VERIFICATION',json.dumps({k:v for k,v in result.items() if k!='raw_images'}))

def main():
    global BATCH, SOURCE, OUT, SHEETS, MANIFEST
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('mode',choices=['prepare','setup','bible','row','finish','verify'])
    parser.add_argument('--species');parser.add_argument('--direction',choices=['SE','NE'])
    parser.add_argument('--slot',choices=list(pilot.COUNTS));parser.add_argument('--attempt',type=int,default=1)
    parser.add_argument('--batch',choices=['batch1','batch2'],default='batch1')
    args=parser.parse_args()
    BATCH=args.batch
    SOURCE=ROOT/('assets/source/imagegen/v131_redraw_'+BATCH)
    OUT=ROOT/('tmp/v131_redraw/batch/'+BATCH)
    SHEETS=ROOT/('assets/sprites/v131_redraw_'+BATCH)
    MANIFEST=SOURCE/'manifest.json'
    if args.mode=='prepare':prepare()
    elif args.mode=='setup':setup()
    elif args.mode=='bible':bible(args.species)
    elif args.mode=='finish':finish()
    elif args.mode=='verify':verify()
    else:row(args.species,args.direction,args.slot,args.attempt)

if __name__=='__main__':main()
