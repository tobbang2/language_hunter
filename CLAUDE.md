# CLAUDE.md - 바닷속 한글 탐험 (Godot 4)

## Core Specs & Constraints
- **Engine:** Godot 4 (`Compatibility` renderer, base viewport `683x512`, `Nearest` texture filter).
- **Target:** iPad Pro 12.9" (Web/Safari). Strict 1-touch controls (tap/hold/drag to swim; no D-pad/arrows).
- **Assets:** 100% procedural pixel art & WAV audio via `PixelArtFactory` (no external image dependencies).
- **Learning:** Syllable-level (`통글자`) KO/EN word assembly ("Method B": separate sprite & letter nodes).

## Key Files
- `scenes/main.tscn`: Main scene & UI hierarchy (`MOUSE_FILTER_IGNORE` on empty HUD containers).
- `scripts/cat_diver.gd`: Diver movement + `set_environment_mode("ocean"|"forest")` (`1.5x` scale, `32px` deadzone, `95px` interact), capture lift reaction, costume layers; forest gear stats (`FOREST_NET_RANGES`/`BOW_RANGES`/`SHOE_SPEED_MULTS`) + fairy bow `_fire_bow()` (target outside net radius but within bow range → star-bubble arrow); rests at `BOAT_SPOT` (ocean) / `CAMP_SPOT` (forest tent camp).
- `scripts/ocean_world.gd`: Compact difficulty bounds from `ThemeConfig.tier_scale` (`1.35x1.25`/`1.75x1.55`/`2.2x1.8` screens); original biome grid (`2x2`/`3x3`/`5x4`) compressed via `biome_scale`; 6~10 ambient creatures, 1 treasure chest/dive; all target-word letters + similar distractors spawn at once (any capture order); settles rewards via `SaveManager.add_currency(theme)`; forest `time_left` from `BAG_TIMES` → `time_up`; `camp_mode` draws boat-deck or forest tent camp (tent/campfire/logs/lantern) with tappable animal friends.
- `scripts/letter_creature.gd`: Targetable jellyfish/clam syllable carriers (priority over empty-water touch).
- `scripts/hud_controller.gd`: Top word slots (whole word shown as `GUIDE_ALPHA 0.38` guides; tap = whole-word replay; forest timer), minimap, mute toggle + BGM volume bar (`HSlider`, `linear_to_db(v) - 8`), shop/dressup UI (currency icon/label per theme via `_cur_tex()`; equipment tab shows ocean or 4 forest gear cards `FOREST_GEAR_NAMES`), camp theme cards (`푸른 바다`/`초록 숲`) + `[탐험 출발!]` button.
- `scripts/pixel_art_factory.gd`: Procedural sprites, characters, costumes (incl. MapleStory/DNF homage), forest camp props (tent/campfire/log/lantern), `create_acorn_texture()` 16x16, `create_forest_gear_texture(bag|bow|shoes, lv)`, `create_star_bubble_texture()` + shared pixel helpers.
- `scripts/sticker_icon_factory.gd`: `StickerIconFactory` (extends PixelArtFactory) — `create_word_icon()` 28x28 word sticker dots.
- `scripts/audio_factory.gd`: `AudioFactory` — all procedural SFX & BGM (`create_*_sound`, `create_underwater_bgm`, cached 16s harp+flute `create_forest_bgm`).
- `scripts/theme_config.gd`: `ThemeConfig` (`create_ocean()`/`create_forest()`) — palette, `top_boundary_y`, `word_theme_tag`, `bgm_type`, `tier_scale`, diver `environment_mode`; live in `OceanWorld.current_theme`.
- `scripts/word_database.gd`: KO/EN word & syllable dictionary; each word has `theme` (`ocean`/`forest`/`all`), `get_words(tier, theme)` filters spawns (ocean dive uses `ocean`+`all`).
- `scripts/save_manager.gd`: Persistent save (pearls, `acorns` (forest currency; costumes/friends bought with current `camp_theme` currency), `forest_bag/net/bow/shoes_level` (1~3, separate from ocean `upgrade_levels`), unlocked friends/costumes, `is_muted`, `bgm_volume`, `camp_theme`).

## Audio & Workflow Rules
- **Pronunciation:** Check `res://audio/ko/<text>.ogg|.mp3` (or `/en/`) first; fallback to `DisplayServer.tts_speak()`.
- **Git & Verification:** Check/commit pending git changes first; verify edits via Godot MCP debug run; commit on completion.
- **Token Efficiency:** Read only target scripts; keep edits concise; do not touch deferred Forest theme unless asked.