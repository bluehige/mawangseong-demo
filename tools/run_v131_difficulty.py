"""Serial difficulty checks and isolated offline EXE; no user save/Steam access."""
import argparse
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import time
import psutil

from run_v130r_b04 import engines
from run_v130r_engage import junction

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / 'tmp/v131_difficulty'


def engine():
    wrapper = Path(shutil.which('godot.cmd'))
    return re.search(r'"([^"\r\n]+\.exe)"', wrapper.read_text()).group(1).replace('_console.exe', '.exe')


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('phase', choices=['import', 'unit', 'legacy', 'achievements', 'waves', 'overflow', 'export', 'launch'])
    parser.add_argument('--profile', default='exe_profile_resume', help='Isolated EXE profile directory under this task output')
    args = parser.parse_args()
    assert re.fullmatch(r'exe_profile[\w-]*', args.profile), 'Profile must stay within this task output'
    assert not engines(), 'Finish only this workspace engine first'
    own_exes = []
    for proc in psutil.process_iter(['pid','name','exe']):
        try:
            if (proc.info['name'] or '').lower().startswith('mawangdifficulty') and str(OUT).lower() in (proc.info['exe'] or '').lower():
                own_exes.append(proc.pid)
        except psutil.Error:
            pass
    assert not own_exes, 'Finish this isolated EXE first: ' + str(own_exes)
    OUT.mkdir(parents=True, exist_ok=True)
    folder = OUT / args.phase
    folder.mkdir(exist_ok=True)
    env = os.environ.copy()
    profile = OUT / (args.profile if args.phase == 'launch' else 'v130r_release_blockers' if args.phase == 'legacy' else args.phase)
    if args.phase == 'unit':
        # A repeat must not hit the real new-game overwrite confirmation from
        # the previous test's generated saves.
        profile = profile / ('profile_' + str(time.time_ns()))
    env.update(APPDATA=str(profile / 'appdata'), LOCALAPPDATA=str(profile / 'localappdata'), MAWANG_DISABLE_STEAM='1')
    for key in ['APPDATA', 'LOCALAPPDATA']: Path(env[key]).mkdir(parents=True, exist_ok=True)
    command = [engine(), '--path', str(ROOT), '--headless', '--audio-driver', 'Dummy']
    if args.phase == 'import':
        command += ['--editor', '--quit']
    elif args.phase in ['unit', 'legacy', 'achievements', 'waves', 'overflow']:
        scene = dict(unit='V131DifficultyTest', legacy='V130RReleaseLegacyTest', achievements='V131DifficultyAchievements', waves='V131BalanceWaveTest',overflow='DialogueOverflowTest')[args.phase]
        if args.phase == 'overflow':
            from run_dialogue_overflow import prepare
            prepare()
        command += ['--scene', 'res://tools/tests/' + scene + '.tscn']
        if args.phase == 'overflow': command += ['--','--dialogue-phase=after']
    elif args.phase == 'export':
        project = OUT / 'export_project'
        project.mkdir(exist_ok=True)
        for name in ['assets', 'addons']: junction(project / name, ROOT / name)
        for name in ['scripts', 'scenes', 'data']: shutil.copytree(ROOT / name, project / name, dirs_exist_ok=True)
        for name in ['project.godot', 'export_presets.cfg']: shutil.copy2(ROOT / name, project / name)
        (project / '.godot').mkdir(exist_ok=True)
        junction(project / '.godot/imported', ROOT / '.godot/imported')
        for name in ['global_script_class_cache.cfg', 'uid_cache.bin']:
            if (ROOT / '.godot' / name).exists(): shutil.copy2(ROOT / '.godot' / name, project / '.godot' / name)
        diagnostics = project / 'scripts/difficulty_qa'
        diagnostics.mkdir(exist_ok=True)
        (diagnostics / 'Boot.gd').write_text('extends Node\nfunc _init() -> void:\n\tOS.set_environment("MAWANG_DISABLE_STEAM","1")\n', encoding='utf-8')
        (diagnostics / 'Observe.gd').write_text('''extends Node
var index := 0
var elapsed := 0.0
func game() -> Node:
\treturn get_tree().root.find_child("GameRoot",true,false)
func observation() -> Dictionary:
\tvar root := game()
\tif root==null: return {}
\tvar controls := []
\tfor node in root.ui_layer.find_children("*","Control",true,false):
\t\tif not node.is_visible_in_tree(): continue
\t\tif not node is BaseButton and node.name not in ["SettingsDifficultyLabel","MenuCheckpoint","NameInput"]: continue
\t\tvar rect: Rect2=node.get_global_rect()
\t\tcontrols.append({"name":node.name,"text":str(node.get("text")),"rect":[rect.position.x,rect.position.y,rect.size.x,rect.size.y],"disabled":bool(node.get("disabled")) if node is BaseButton else false})
\tvar focus := get_viewport().gui_get_focus_owner()
\tvar view: Node = root.ui_layer.get_node_or_null("ApprovedMapManagement")
\treturn {"difficulty":GameState.difficulty,"selected":root.start_flow.selected_difficulty,"day":GameState.day,"hp":GameState.demon_lord_hp,"screen":root.current_screen,"pause":root.pause_menu_open,"battle":view!=null and view.battle!=null and view.battle.running,"combat_time":root.combat_time,"save_status":root.campaign_save_status,"controls":controls,"focus":str(focus.name) if focus!=null else ""}
func _process(delta: float) -> void:
\telapsed+=delta
\tif elapsed<0.5: return
\telapsed=0.0
\tvar file := FileAccess.open("user://observation.json",FileAccess.WRITE)
\tfile.store_string(JSON.stringify(observation(),"\\t")); file.close()
func _input(event: InputEvent) -> void:
\tif not event is InputEventKey or not event.pressed or event.echo or event.keycode != KEY_F6: return
\tcapture.call_deferred()
func capture() -> void:
\tawait RenderingServer.frame_post_draw
\tindex += 1
\tvar image := get_viewport().get_texture().get_image()
\timage.resize(900,506,Image.INTERPOLATE_LANCZOS)
\tvar stem := "user://capture_%d_%d" % [int(Time.get_unix_time_from_system()),index]
\timage.save_png(stem+".png")
\tvar file := FileAccess.open(stem+".json",FileAccess.WRITE)
\tfile.store_string(JSON.stringify(observation(),"\\t")); file.close()
''', encoding='utf-8')
        config = project / 'project.godot'
        text = config.read_text(encoding='utf-8-sig')
        text = re.sub(r'(?m)^config/custom_user_dir_name=.*$', 'config/custom_user_dir_name="Godot/app_userdata/v131_difficulty_exe"', text)
        text = text.replace('[autoload]', '[autoload]\n\nDifficultyQABoot="*res://scripts/difficulty_qa/Boot.gd"', 1)
        text = text.replace('[debug]', 'DifficultyQAObserver="*res://scripts/difficulty_qa/Observe.gd"\n\n[debug]', 1)
        config.write_text(text, encoding='utf-8')
        junction(Path(env['APPDATA']) / 'Godot/export_templates', Path(os.environ['APPDATA']) / 'Godot/export_templates')
        (OUT / 'exe').mkdir(exist_ok=True)
        command = [engine(), '--path', str(project), '--headless', '--export-release', 'Windows Desktop', str(OUT / 'exe/MawangDifficulty.exe')]
    else:
        command = [str(OUT / 'exe/MawangDifficulty.exe'), '--windowed', '--resolution', '900x506', '--rendering-method', 'gl_compatibility', '--audio-driver', 'Dummy']
    started = time.monotonic()
    with (folder / 'stdout.log').open('w', encoding='utf-8') as stdout, (folder / 'stderr.log').open('w', encoding='utf-8') as stderr:
        proc = subprocess.Popen(command, cwd=ROOT, env=env, stdout=stdout, stderr=stderr, creationflags=subprocess.CREATE_NO_WINDOW)
        if args.phase == 'launch':
            (folder / 'pid.json').write_text(json.dumps({'pid': proc.pid, 'profile': str(profile)}), encoding='utf-8')
            print(json.dumps({'pid': proc.pid, 'profile': str(profile)}))
            return 0
        while proc.poll() is None:
            errors = (folder / 'stderr.log').read_text(encoding='utf-8', errors='replace')
            if 'SCRIPT ERROR' in errors or time.monotonic() - started > 900:
                proc.kill(); proc.wait(); break
            time.sleep(.3)
    diagnostics = (folder / 'stderr.log').read_text(encoding='utf-8', errors='replace')
    result = dict(phase=args.phase, exit=proc.returncode, seconds=round(time.monotonic()-started,2), diagnostics=diagnostics.splitlines()[:12], workspace_engines_after=engines())
    (folder / 'run.json').write_text(json.dumps(result, ensure_ascii=False, indent=2), encoding='utf-8')
    print(json.dumps(result, ensure_ascii=True))
    return int(proc.returncode != 0 or 'ERROR:' in diagnostics or bool(engines()))


if __name__ == '__main__':
    raise SystemExit(main())
