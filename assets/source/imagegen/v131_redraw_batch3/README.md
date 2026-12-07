# V131 redraw batch3

New late enemies/bosses/specials: 17. Previous incomplete species recovered: 5.
22 complete disabled candidate profiles; 44 sheets; 264 selected rows; 1,232 frames.
Native GPT internal image generation only: 244 new originals and 59 byte-identical inherited originals.
No Godot, live profile changes, runtime registration, other worktree writes or remote operations.

- `manifest.json`: identity, palette, source version and legacy display metadata.
- `profile-draft.json`: 22 disabled candidates, runtime_connection=false.
- `completion-index.json`: latest candidate locations for all 54 non-pilot species across three batches.
- `verification.json`, `provenance-verification.json`: alpha, geometry, palette, source hashes and protected-file checks.
- `remaining.json`: no unresolved production rows.
- `row-summary.json`: every attempt including 17 rejected candidates.
- `{species}/SOURCE.md`: actual original/prompt/candidate paths, produced with write_imagegen_source.
- `{species}/*-prompt.txt` and `exact-prompt-text.json`: normalized text and exact generation strings.
- `inherited-provenance.json`: copied accepted prior images with original path and SHA256. Inherited images were not regenerated.
- `visual-review.json`: 15 direct views, maximum edge 960; final user taste/identity approval remains with the head.
- `spore_doll/cap-scale-audit.json`: original skill scale failure and passing attempt2 replacements.

Pipeline: the unchanged pilot connected-alpha ownership and common-row scaling, 256 cells, foot baseline y=232, idle4/move6/attack6/skill6/hit2/death4, SE/NE. Attack phases 2/1/3, strike index 2; frame seconds [.08,.08,.06,.06,.06,.08]. Only Lanczos assembly and authorized alpha1..8 fringe cleanup. No background extraction, recoloring or per-frame scale repair.

Reproduce locally: `python tools/prepare_v131_redraw_batch3.py finish` then `verify`. Source/generator hash comparisons additionally use preserved local prior originals and internal-generator files. Source-owned PNGs and prompt strings are archived here.

Review artifacts are local only at `tmp/v131_redraw/batch/batch3/`. Final replacement spore skills passed numerical identity-scale checks, but were not directly opened after reaching the 15-view limit. Their contact sheets are ready for head review.
