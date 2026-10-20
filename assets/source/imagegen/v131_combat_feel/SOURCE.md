# V131 stage 0 contact / raster flash atlas

- Generation model: GPT internal image generation
- Generated date: 2026-10-20
- Target version: v1.3.1
- Stage: stage 0 prototype
- Source image path: assets/source/imagegen/v131_combat_feel/generated_atlas.png
- Runtime image path: assets/sprites/effects/v131_combat_feel_atlas.png
- Tool: built-in image_gen, `transparent_background=true`.
- Supporting references: shipped goblin quarter sheet and explorer sheet; inspected through 900px previews. Neither character source was changed.
- Native output: 1774×887 RGBA; alpha range 0–255; 1,231,703 fully transparent pixels.
- SHA256 (both source and runtime): `5d8fb8e31d02435d79ce678a1b2ebd6158f03fa3811a903cd63d79d4cddd11a3`.

## Layout and processing

Four columns, two rows. Row 1 is one four-frame amber/white contact animation. Row 2 contains standing/attacking white flash overlays for goblin and explorer. All images are used as generated, byte for byte: no background removal, color/alpha filter, painting, resizing or image synthesis by code. Godot AtlasTexture regions only assemble the original sheet. `data/v131_combat_feel_atlas.json` records integer cell regions and the bounding box of alpha≥128 for placement only; it does not change the image alpha. Tiny low-alpha fringes remain in the original and are a user quality-review item. Native output resolution differs from the requested ideal resolution; runtime uses its measured regions.

Two internal generation calls for this one atlas. The first 4×3 candidate had unacceptable silhouette noise and was rejected; kept only at `tmp/v131_feel/rejected-atlas.png`, never referenced by the game. The adopted 4×2 candidate reduces that noise but is still prototype artwork, pending user approval. White flash is a generated raster overlay, not a shader-generated recolor or an exact mask of every animation/direction.

## Adopted prompt (verbatim)

NEW clean production game VFX atlas on native transparent background, exactly 4 columns by 2 rows of equal square cells. Each sprite separate and fully contained in its own cell with at least 25% empty transparent padding on all sides. Do not use any distressed texture, grunge, grain, speckling, brush noise, sketch lines, splatters or halos. Clean crisp opaque shapes with smooth antialiased outlines only. Row 1 cells left-to-right: four consecutive frames of a single small amber-white melee impact spark: small sharp white contact star; larger short golden slash spark; smaller separated golden sparks; tiny last embers. Row 2: cell 1 pure solid ivory WHITE silhouette of the goblin from reference1 neutral standing pose with ears dagger shield; cell 2 same goblin in forward dagger attack; cell 3 pure solid ivory WHITE silhouette of the explorer from reference2 standing sword and shield; cell4 same explorer in sword attack. Silhouette means opaque solid white fill only inside a clearly defined complete character outline, ZERO internal lines or colored detail. Reference images only define each character shape, no background to copy. Sprite body maximum 50% cell height, horizontally centered, feet at 75% of cell height. Absolutely no color or opaque pixels anywhere outside the 8 clean sprites. No floor, no shadow, no text, no labels, no checkerboard. Intended for white flash raster overlays in a game; no effects or noise around the four white characters. Output ideally 1024x512 with 256px cells.
