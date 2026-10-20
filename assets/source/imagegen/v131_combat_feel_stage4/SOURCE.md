# V131 stage4 presentation atlas

- Generation model: GPT internal image generation
- Generated date: 2026-10-20
- Target version: v1.3.1
- Source image path: assets/source/imagegen/v131_combat_feel_stage4/presentation_generated.png
- Runtime image path: assets/sprites/effects/v131_stage4/presentation.png
- Prompt: PROMPT.txt (exact submitted prompt; native transparent_background=true).

Native RGBA output: 1254x1254, four 627x627 cells in row-major order: ground ring, charging aura, red warning border, arrival halo. Generation result preserved byte for byte. Alpha min/max 0/253; native zero-alpha pixels 580079. No locally painted shape, color adjustment, filtering, background removal, or replacement generator.

User authorization 2026-10-20 15:39 permits alpha-threshold cleanup as assembly. Runtime assembly sets only alpha values 1..8 to zero: 430292 pixels. Before zero-alpha pixels: 580079; after: 1010371. RGB bytes and alpha values above 8 are identical. No resize/crop/filter/recolor. Full before/after counts, hashes and equality assertions: alpha_cleanup.json. Runtime region extraction, scaling and fade are presentation transforms only. The temporary 960px preview is QA evidence, not a runtime asset.
