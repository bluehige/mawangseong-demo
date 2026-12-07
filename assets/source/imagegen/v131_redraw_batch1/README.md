# Sprite redraw batch 1

Target: 1.3.1. Branch: codex/v131-art. Starting integration: 7623ad8385035f8b88f7662981c6fb57b986706f.
This is an offline art package. Godot was not run. Live profiles, scripts and scenes are unchanged.

- 21 companion species, excluding the three approved pilot species.
- 256px cells, solid silhouette contact baseline y=232, SE and NE.
- idle4 / move6 / attack6 / skill6 / hit2 / death4; attack anticipation2/contact1/recovery3.
- Reuse run_v131_redraw_pilot.assemble and sprite_sheet_qa.inspect without changing their gates.
- Connected-alpha separation and one common row scale; Lanczos and alpha1..8 cleanup only.
- Maximum one initial candidate plus three regenerations per row. Rejected rows are never filled with repeated or synthetic poses.
- All images use GPT internal image generation with transparent_background=true. No CLI/API fallback or local background removal.
- Generated dates use UTC; the session spans 2026-10-20/21 KST.

## Results and registration boundary

See manifest.json, row-summary.json and remaining.json for the actual measured result.
profile-draft.json has runtime_connection=false; every draft has enabled=false.
Only redraw_profiles contains complete pairs. incomplete_profiles cannot be registered and lists missing rows.
No entries have been copied into data/unit_visual_profiles.json. Integration belongs to 0147d.
Candidate sheets live in assets/sprites/v131_redraw_batch1; a direction is written only if all six rows passed.
SOURCE.md fields describe these candidate files, not live game adoption.

rat_union has no complete direction because both attack rows failed. Its native PNGs and prompts remain
locally preserved in this worktree, outside the committed source package until a valid related runtime
candidate exists. No unrelated runtime path or fake SOURCE mapping is assigned to those images.

## Provenance and review

Each accepted-direction species has SOURCE.md generated and checked by write_imagegen_source.py.
Exact call prompt strings, including terminal spaces, are in each species' exact-prompt-text.json;
the matching text files normalize terminal whitespace for policy. assembly-audit.json retains selected
original hashes, component ownership, transforms, alpha cleanup and measurements. Failed attempts are retained.

Local review folder: tmp/v131_redraw/batch/batch1/.
It includes bibles-review.png, one {species}-review.png per species, seven animation QA mosaics,
three detailed bible comparison mosaics, row reports, source-policy log and unit-test logs.
Missing rows are labeled MISSING / NOT ADOPTED in review-only images, never in runtime sheets.
No review PNG or build output is committed. Full scope, visual findings and verification SHA are in
docs/handoff/V131_REDRAW_BATCH1_2026-10-21.md.

## Reproduction

python tools/run_v131_redraw_batch.py row --species ID --direction SE --slot idle --attempt 1
python tools/run_v131_redraw_batch.py finish

These commands assemble existing native sources and validate provenance; they do not generate images,
run Godot, register profiles or contact a paid external generator. Missing-source local carryover is
explicitly listed in remaining.json. next-batches.json reserves 16 enemies for batch2 and 17 for batch3,
with all bosses/special characters in batch3, plus the batch1 carryover list.
