# Sprite redraw animation pilot 2

User approved the three identity bibles on 2026-10-20 at 17:23 KST.
The historical PILOT1 documents describe an earlier rejected equal-slice experiment.
The game now selects the new animation profiles for goblin, imp and bridge_troll.

- Runtime: `assets/sprites/v131_redraw_pilot2/`, six 1536x1536 PNG sheets.
- Source: each species' `pilot2/{SE,NE}/{idle,move,attack,skill,hit,death}/attempt*.png`.
- Counts per direction: idle4, move6, attack6, skill6, hit2, death4; 168 frames total.
- Grid: 256x256, pivot `[128,232]`; rows are the six animations in the order above.
- Original game profiles remain unchanged in `data/unit_visual_profiles.json: units`.
- Rollback per species: change its `redraw_profiles.<species>.enabled` to `false` and restart.
- `legacy-SE.png` and `legacy-NE.png` are byte-identical backups of existing runtime art.
- Each species' updated SOURCE.md is generated and policy-tested by write_imagegen_source.py.

Assembly uses alpha-connected body components, never equal-width source crops.
Each visible source pixel belongs to one frame; neighboring opaque bodies cannot be mixed.
Detached visible parts farther than 20 source pixels from a body are rejected.
The script keeps one common scale per animation row, centers the isolated frames, and aligns
the bottom of the solid silhouette to y=232. For death this is the contact surface of the
collapsed body, not an assertion that an anatomical foot remains on the ground.

Only alpha 1..8 is cleared, before and after Lanczos resampling. All other original pixels
are preserved in the untouched originals. `pilot2/assembly-audit.json` records original hashes,
component bounds, row scale, offsets, alpha counts, palette distances and failures.
Exact stored prompt strings, including terminal whitespace from the interrupted session,
are preserved in `pilot2/exact-prompt-text.json`; text files normalize terminal whitespace
for the repository whitespace check. No background extraction or manual repainting is used.

QA thresholds: idle/move height spread <=4%, attack <=12%, baseline error <=3px,
edge pixels=0, detached low-alpha fringe=0 after cleanup, palette mean nearest RGB
distance <=75 against the seven approved colors. Skill/hit/death height changes are
reported without an idle-height gate. Palette distance does not prove identity.
All 36 selected rows pass; 43 generated candidates include five QA failures and two
additional passing alternatives. The troll SE attack uses attempt4, the final allowed
third regeneration, with 9.29% height spread. Its large motion comes from arms and
plank rotation while the head remains upright; both directions show a downward slam.

Attack F1/F2 are anticipation, F3 contact, F4/F5/F6 recovery. Frame durations
`[.08,.08,.06,.06,.06,.08]` retain 160ms contact and the 420ms action window.
Damage, collision, cooldown and the imp's existing projectile behavior are unchanged.
Display height retains the existing 1.4x values, including the troll's relative size.

Reproduce rows and sheets with `python tools/run_v131_redraw_pilot.py rows` / `sheets`.
The register command refuses to overwrite an already-registered profile document.
Verification commands and final review SHA are in the dated pilot2 handoff.
Local review artifacts: `tmp/v131_redraw/pilot2/`. No generated build/capture is committed.

Remaining 54 species: 648 strips, about 774 calls at the observed 43/36 call ratio.
Use a planning range of 700-900 calls and 3-5 working days for serial generation,
retries, contact-sheet review and integration. This assumes 30-90 seconds per generation
call and comparable character complexity; three pilot species cannot establish a
reliable population failure probability. Identity/art approval remains with the user.
