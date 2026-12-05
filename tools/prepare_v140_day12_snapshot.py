"""Materialize historical product inputs under tmp, without changing Git refs."""
import io
from pathlib import Path
import re
import shutil
import subprocess
import zipfile
import hashlib
import json
import os

ROOT = Path(__file__).resolve().parents[1]

def copy_gui_profiles():
    output = ROOT / os.environ.get('MAWANG_QA_OUTPUT', 'tmp/v140_stage5a')
    manifest = {}
    for profile in ['day12_run1', 'run2_day16']:
        launcher = ROOT.parent.parent / 'v140_화면확인_새게임.bat'
        code = launcher.read_text(encoding='utf-8')
        relative = re.search(r'set "BASE=%~dp0([^"\r\n]+)"',code).group(1).replace('%PROFILE%',profile)
        source = ROOT.parent.parent / Path(relative) / 'appdata/Godot/app_userdata/마왕님, 마왕성 지켜주세요! Demo'
        destination = output / 'gui_copies' / profile
        destination.mkdir(parents=True, exist_ok=True)
        if not (source / 'campaign_save_v6.json').is_file():
            raise FileNotFoundError('0189c profile missing: '+profile)
        for original in source.glob('campaign_save_v*.json'):
            payload = original.read_bytes()  # Only the explicitly named GUI profiles.
            (destination / original.name).write_bytes(payload)
            manifest[profile+'/'+original.name] = hashlib.sha256(payload).hexdigest()
    (output / 'gui_copy_manifest.json').write_text(json.dumps(manifest,indent=2),encoding='utf-8')

def prepare_snapshot(revision):
    sha = subprocess.check_output(['git', 'rev-parse', revision], cwd=ROOT).decode().strip()
    project = ROOT / 'tmp/v140_stage5a/snapshots' / sha[:12]
    project.mkdir(parents=True, exist_ok=True)
    source = subprocess.check_output(['git', 'archive', '--format=zip', sha,
                                      'scripts', 'data', 'scenes', 'project.godot', 'tools/tests'], cwd=ROOT)
    with zipfile.ZipFile(io.BytesIO(source)) as archive:
        archive.extractall(project)
    # Copy runtime assets and the matching imported textures. No junction or
    # hard link can let a historical engine write into the real product assets.
    assets = subprocess.check_output(['git', 'ls-tree', '-r', '--name-only', sha, 'assets'], cwd=ROOT).decode().splitlines()
    imports = set()
    for name in assets:
        if name.startswith('assets/source/'):
            continue
        target = project / name
        original = ROOT / name
        target.parent.mkdir(parents=True, exist_ok=True)
        if not target.exists():
            if original.exists(): shutil.copy2(original, target)
            else: target.write_bytes(subprocess.check_output(['git', 'show', sha+':'+name], cwd=ROOT))
        if target.suffix == '.import':
            imports.update(re.findall(r'res://(\.godot/imported/[^"\n]+)', target.read_text(encoding='utf-8')))
    for name in imports:
        source_path = ROOT / name
        if source_path.is_file():
            destination = project / name
            destination.parent.mkdir(parents=True, exist_ok=True)
            if not destination.exists(): shutil.copy2(source_path, destination)
    cache = ROOT / '.godot/global_script_class_cache.cfg'
    text = cache.read_text(encoding='utf-8')
    def keep(match):
        path = re.search(r'"path": "res://([^"]+)"', match.group())
        return match.group() if path is None or (project / path.group(1)).exists() else ''
    text = re.sub(r'\{[^{}]*\},?', keep, text)
    (project / '.godot').mkdir(exist_ok=True)
    (project / '.godot/global_script_class_cache.cfg').write_text(text, encoding='utf-8')
    uid = ROOT / '.godot/uid_cache.bin'
    if uid.exists(): shutil.copy2(uid, project / '.godot/uid_cache.bin')
    baseline = project / 'tools/tests/V140Baseline.gd'
    baseline.write_bytes((ROOT / 'tools/tests/V140Baseline.gd').read_bytes())
    campaign = project / 'tools/tests/V130RB04Campaign.gd'
    code = campaign.read_text(encoding='utf-8')
    if 'func configure_trial_battle(' not in code:
        code = code.replace('func battle_day() -> Dictionary:', 'func configure_trial_battle(_battle: RefCounted) -> void: pass\n\nfunc battle_day() -> Dictionary:')
        # Same instrumentation hook as 865fb108, before the first manual tick.
        code = code.replace('\tvar steps := 0', '\tconfigure_trial_battle(b)\n\tvar steps := 0')
        if 'configure_trial_battle(b)' not in code:
            raise RuntimeError('Historical bot tick boundary changed')
    campaign.write_text(code, encoding='utf-8')
    driver = (ROOT / 'tools/tests/V140Stage45BBattleProbe.gd').read_text(encoding='utf-8')
    driver = driver.replace('extends "res://tools/tests/V140Stage4BattleProbe.gd"', 'extends "res://tools/tests/V140Baseline.gd"')
    driver = driver.replace('func run() -> void:', '''func run() -> void:
	if "legacy_growth=true" in OS.get_cmdline_user_args():
		var growth=load("res://scripts/systems/monsters/MonsterGrowth.gd")
		for key in growth.catalog.types: growth.catalog.types[key]={"max_hp":20,"atk":3,"def":1,"skill_effect_per_level":0.0}
	if "watch_slow=false" in OS.get_cmdline_user_args():
		var facilities=load("res://scripts/systems/FacilityGrowth.gd")
		facilities.catalog.facilities.watchtower.slow_fraction=[0.0,0.0,0.0,0.0]''')
    driver = driver.replace('for day in trial_days():', 'for day in [12]:')
    driver = driver.replace('game.battle_shared_exp_budget=budget; game.battle_earned_shared_exp=0; game.battle_schedule_exp_weight=1',
                            'for key in {"battle_shared_exp_budget":budget,"battle_earned_shared_exp":0,"battle_schedule_exp_weight":1}:\n\t\tif key in game: game.set(key,{"battle_shared_exp_budget":budget,"battle_earned_shared_exp":0,"battle_schedule_exp_weight":1}[key])')
    driver = driver.replace('var promotion_mode:="off"', 'var promotion_mode:="off"\nvar entry_units: Dictionary={}')
    driver = driver.replace('func configure_trial_battle(b: RefCounted) -> void:',
                            'func configure_trial_battle(b: RefCounted) -> void:\n\tfor unit in game.monster_units:\n\t\tentry_units[unit.unit_id]={"level":game.monster_roster[unit.unit_id].level,"hp":unit.max_hp,"atk":unit.atk,"def":unit.def}')
    driver = driver.replace('func write_json(id: String,data) -> void:',
                            'func write_json(id: String,data) -> void:\n\tif id=="days" and data is Array and not data.is_empty(): data[0]["entry_units"]=entry_units.duplicate(true)')
    driver = driver.replace('"res://tmp/v140_stage1/"+label+"/"',
                            '"res://tmp/day12_legacy_growth/" if "legacy_growth=true" in OS.get_cmdline_user_args() else ("res://tmp/day12_no_watch_slow/" if "watch_slow=false" in OS.get_cmdline_user_args() else "res://tmp/day12/")')
    (project / 'tools/tests/V140Stage5ADay12Historical.gd').write_text(driver, encoding='utf-8')
    (project / 'tools/tests/V140Stage5ADay12Historical.tscn').write_text(
        '[gd_scene load_steps=2 format=3]\n[ext_resource type="Script" path="res://tools/tests/V140Stage5ADay12Historical.gd" id="1"]\n'
        '[node name="Day12Historical" type="Node"]\nscript = ExtResource("1")\n', encoding='utf-8')
    raw = ROOT / 'tmp/v140_baseline/normal_130401/days.json'
    destination = project / 'tmp/v140_baseline/normal_130401/days.json'
    destination.parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(raw, destination)
    return project
