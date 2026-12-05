"""Write policy-shaped image provenance, then run the real checker in a temp repo.

No generation is performed and no product git refs/index are changed. Input images
must already exist. --cleanup-audit accepts sprite_sheet_qa.py's report.json.
"""
from pathlib import Path
import argparse
import datetime
import json
import re
import shutil
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[1]
IMAGE_SUFFIXES = {'.png', '.jpg', '.jpeg', '.webp', '.gif'}


def relative(path, root=ROOT):
    candidate = Path(str(path).removeprefix('res://'))
    resolved = (candidate if candidate.is_absolute() else root/candidate).resolve()
    value = resolved.relative_to(root.resolve()).as_posix()
    if re.search(r'\s', value) or not resolved.is_file():
        raise ValueError('Expected an existing in-repository path without whitespace: '+value)
    return value


def render(sources, prompts, runtimes, output, version, date, processing, root=ROOT, source_only=False):
    if not re.fullmatch(r'v?\d+\.\d+(?:\.\d+)?' if source_only else r'v\d+\.\d+(?:\.\d+)?', version):
        raise ValueError('Version must be vMAJOR.MINOR[.PATCH]')
    datetime.date.fromisoformat(date)
    output = Path(output)
    destination = (output if output.is_absolute() else root/output).resolve()
    directory = destination.parent.relative_to(root.resolve()).as_posix()
    if destination.name != 'SOURCE.md' or not directory.startswith('assets/source/imagegen/'):
        raise ValueError('Output must be assets/source/imagegen/<asset>/SOURCE.md')
    sources, prompts, runtimes = [[relative(p, root) for p in group] for group in (sources, prompts, runtimes)]
    if source_only and runtimes:
        raise ValueError('Source-only provenance must not claim runtime images')
    if not sources or not prompts or (not runtimes and not source_only) or len(sources) != len(prompts):
        raise ValueError('Each source needs one prompt and at least one runtime image')
    paths = sources+runtimes
    if len(set(paths)) != len(paths):
        raise ValueError('Image paths must be unique')
    for path in sources:
        if not path.startswith(directory+'/'):
            raise ValueError('Source images must be inside the SOURCE.md directory')
    for path in runtimes:
        if not path.startswith(('assets/', 'marketing/steam/')) or path.startswith('assets/source/'):
            raise ValueError('Runtime path is outside permitted runtime assets')
    if any(Path(path).suffix.lower() not in IMAGE_SUFFIXES for path in paths):
        raise ValueError('Unsupported image extension')
    for document in (root/'assets/source/imagegen').rglob('SOURCE.md'):
        if document.resolve() == destination:
            continue
        mapped = re.findall(r'^\s*-\s*(?:Source|Runtime) image path:\s*`?(?:res://)?([^`\s]+)', document.read_text(encoding='utf-8-sig'), re.M)
        if set(mapped) & set(paths):
            raise ValueError('Image already owned by '+str(document.relative_to(root)))
    lines = ['# GPT image generation provenance', '', '- Generation model: GPT internal image generation',
             '- Generated date: '+date, '- Target version: '+version]
    lines += ['- Source image path: '+path for path in sources]
    lines += ['- Runtime image path: '+path for path in runtimes]
    if source_only:
        lines += ['- Runtime image path: N/A', '- Runtime connection: false',
                  '- Repository policy compatibility: source-only documents are not supported by the current checker']
    lines += ['', '## Exact prompts', '']
    lines += ['- '+source+' → '+prompt for source, prompt in zip(sources, prompts)]
    lines += ['', '## Processing', '', processing, '']
    return destination, '\n'.join(lines), paths+prompts


def validate_policy(content, destination, paths, root=ROOT):
    """Exercise the unmodified checker with a real, coherent fixture handoff."""
    with tempfile.TemporaryDirectory(prefix='v131-source-policy-') as name:
        temp = Path(name)
        def git(*args):
            return subprocess.run(['git', '-C', str(temp), *args], check=True, capture_output=True, text=True)
        git('init', '-b', 'test/web-source-qa')
        git('config', 'user.name', 'Source QA'); git('config', 'user.email', 'source-qa@invalid.local')
        for path in ('AGENTS.md', 'docs/GIT_VERSIONING_WORKFLOW.md', 'docs/handoff/CURRENT.md', 'docs/handoff/HANDOFF_TEMPLATE.md'):
            target = temp/path; target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(root/path, target)
        (temp/'README.md').write_text('Isolated provenance fixture\n', encoding='utf-8')
        git('add', 'README.md', 'AGENTS.md', 'docs'); git('commit', '-m', 'Create policy fixture')
        git('branch', 'fixture-base')
        for path in paths:
            target = temp/path; target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(root/path, target)
        target = temp/destination.relative_to(root)
        target.parent.mkdir(parents=True, exist_ok=True); target.write_text(content, encoding='utf-8')
        git('add', '--', *paths, target.relative_to(temp).as_posix())
        git('commit', '-m', 'Validate generated provenance')
        reviewed = git('rev-parse', 'HEAD').stdout.strip()
        base = git('rev-parse', 'fixture-base').stdout.strip()
        handoff = temp/'docs/handoff/SOURCE_QA_2026-10-20.md'
        handoff.write_text(f'- Review task ID: NOT_REQUESTED\n- Reviewed SHA: {reviewed}\n- Review range: {base}..{reviewed}\n- Remaining P1/P2: N/A\n- Final review result: TARGETED_PASS\n', encoding='utf-8')
        with (temp/'docs/handoff/CURRENT.md').open('a', encoding='utf-8') as stream:
            stream.write('\nIsolated source QA fixture.\n')
        git('add', 'docs/handoff'); git('commit', '-m', 'Record fixture validation')
        command = ['powershell', '-NoProfile', '-ExecutionPolicy', 'Bypass', '-File',
                   str(root/'tools/ci/ValidateRepositoryPolicy.ps1'), '-BaseRef', 'fixture-base', '-HeadRef', 'test/web-source-qa']
        result = subprocess.run(command, cwd=temp, capture_output=True, text=True, encoding='utf-8', errors='replace')
        if result.returncode:
            raise ValueError('Repository policy rejected provenance: '+result.stdout[-4000:]+result.stderr[-2000:])
        return result.stdout.strip()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--source', action='append', required=True)
    parser.add_argument('--prompt', action='append', required=True)
    parser.add_argument('--runtime', action='append', default=[])
    parser.add_argument('--source-only', action='store_true', help='Record unconnected sources honestly; does not claim repository-policy PASS')
    parser.add_argument('--output', required=True)
    parser.add_argument('--version', required=True)
    parser.add_argument('--date', required=True, help='Actual image generation date (YYYY-MM-DD)')
    parser.add_argument('--processing', default='No post-processing.')
    parser.add_argument('--cleanup-audit', type=Path)
    parser.add_argument('--write', action='store_true', help='Write after validation; default is preview')
    args = parser.parse_args()
    processing = args.processing
    if args.cleanup_audit:
        audit = json.loads(args.cleanup_audit.read_text(encoding='utf-8'))['cleanup']
        processing += '\n\nAlpha cleanup (user-authorized assembly):\n'+json.dumps(audit, ensure_ascii=False, indent=2)
    destination, content, paths = render(args.source, args.prompt, args.runtime, args.output,
                                         args.version, args.date, processing, source_only=args.source_only)
    if destination.exists():
        raise ValueError('Refusing to overwrite existing SOURCE.md')
    if not args.source_only:
        validate_policy(content, destination, paths)
    if args.write:
        destination.parent.mkdir(parents=True, exist_ok=True)
        destination.write_text(content, encoding='utf-8')
    print(content)
    print(('SOURCE_ONLY_PATH_CHECK PASS; REPOSITORY_POLICY_UNSUPPORTED; ' if args.source_only else 'SOURCE_POLICY_SELF_CHECK PASS; ')+('written' if args.write else 'preview only'))


if __name__ == '__main__':
    main()
