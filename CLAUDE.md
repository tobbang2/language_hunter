# CLAUDE.md - 바닷속 한글 탐험 (Godot 4)

## Core Specs & Constraints
- **Engine:** Godot 4 (`Compatibility` renderer, base viewport `683x512` (`canvas_items` stretch + `expand`, HiDPI, MSDF Galmuri11), `Nearest` texture filter).
- **Target:** iPad Pro 12.9" (Web/Safari). Strict 1-touch controls (tap/hold/drag to swim; no D-pad/arrows).
- **Assets:** 100% procedural pixel art & WAV audio via `PixelArtFactory` (no external image dependencies).
- **Learning:** Syllable-level (`통글자`) KO/EN word assembly ("Method B": separate sprite & letter nodes).

## Key Files
- `scenes/main.tscn`: Main scene & UI hierarchy (`MOUSE_FILTER_IGNORE` on empty HUD containers).
- `scripts/cat_diver.gd`: Diver movement + `set_environment_mode("ocean"|"forest")` (`1.5x` scale, `32px` deadzone, `95px` interact), capture lift reaction, costume layers (`back` slot behind body; `_FOREST_OUTFITS` outfits shown upright in forest); forest gear stats (`FOREST_NET_RANGES`/`BOW_RANGES`/`SHOE_SPEED_MULTS`) + fairy bow `_fire_bow()` (target outside net radius but within bow range → star-bubble arrow); rests at `BOAT_SPOT` (ocean) / `CAMP_SPOT` (forest tent camp).
- `scripts/ocean_world.gd`: Compact difficulty bounds from `ThemeConfig.tier_scale` (`1.35x1.25`/`1.75x1.55`/`2.2x1.8` screens); original biome grid (`2x2`/`3x3`/`5x4`) compressed via `biome_scale`; 6~10 ambient creatures, 1 treasure chest/dive; all target-word letters + similar distractors spawn at once (any capture order); settles rewards via `SaveManager.add_currency(theme)`; forest `time_left` from `BAG_TIMES[course_tier]` (difficulty bag) → `time_up`; `BIOME_NAMES_EN`; `camp_mode` draws boat-deck or forest tent camp (tent/campfire/logs/lantern) with tappable animal friends.
- `scripts/letter_creature.gd`: Targetable jellyfish/clam syllable carriers (priority over empty-water touch).
- `scripts/hud_controller.gd`: Single BGM player (`BGM_GROUP`) via `_play_bgm(id)` only (same-id guard by `_current_bgm_id`, `_stop_bgm()` clears stream before switching, one-shot web unlock `_audio_unlocked`); top word slots (whole word shown as `GUIDE_ALPHA 0.38` guides; tap = whole-word replay; forest timer), minimap, mute toggle + BGM volume bar (`HSlider`, `linear_to_db(v) - 8`), shop/dressup UI (currency icon/label per theme via `_cur_tex()`; equipment tab shows ocean or 3 forest gear cards `FOREST_GEAR_NAMES` (net/bow/shoes)), camp theme cards + `[탐험 출발!]`; difficulty buttons show tank (ocean) / hip pack·backpack·big pack (forest) icons; full KO/EN UI via `UI_TEXT` + `tr_ui(key)` and `_loc(label, key)` registry, synced to `[한국어]/[English]` switch (`learning_lang`); sticker album has `[전체/바다/숲]` tabs + `[미획득만 보기]` toggle (`_dex_only_missing`).
- `scripts/pixel_art_factory.gd`: Procedural sprites, characters, costumes (incl. MapleStory/DNF homage), forest camp props (tent/campfire/log/lantern), `create_acorn_texture()` 16x16, `create_forest_gear_texture(bow|shoes, lv)`, `create_difficulty_icon(theme, tier)` 16x16, `create_star_bubble_texture()` + shared pixel helpers.
- `scripts/sticker_icon_factory.gd`: `StickerIconFactory` (extends PixelArtFactory) — `create_word_icon()` 28x28 word sticker dots, split into `_draw_*_icon` helpers per theme batch (`_draw_sea_more_icon`/`_draw_wild_more_icon` = latest 24).
- `scripts/audio_factory.gd`: `AudioFactory` — all procedural SFX & BGM (`create_*_sound`, cached 16s F-major 120BPM bass/pluck/mallet/flute `create_ocean_bgm`, cached 16s harp+flute `create_forest_bgm`).
- `scripts/theme_config.gd`: `ThemeConfig` (`create_ocean()`/`create_forest()`) — palette, `top_boundary_y`, `theme_short_en`, `word_theme_tag`, `bgm_type`, `tier_scale`, diver `environment_mode`; live in `OceanWorld.current_theme`.
- `scripts/word_database.gd`: KO/EN word & syllable dictionary; each word has `theme` (`ocean`/`forest`/`all`), `get_words(tier, theme)` filters spawns (ocean dive uses `ocean`+`all`).
- `scripts/save_manager.gd`: Persistent save (costumes with `"cur"` field (8 homage items) always use that theme's currency via `currency_theme_of(id)`, others use `camp_theme`; pearls, `acorns` (forest currency; costumes/friends bought with current `camp_theme` currency), `forest_net/bow/shoes_level` (1~3, separate from ocean `upgrade_levels`), unlocked friends/costumes, `is_muted`, `bgm_volume`, `camp_theme`).

## Audio & Workflow Rules
- **Pronunciation:** Check `res://audio/ko/<text>.ogg|.mp3` (or `/en/`) first; fallback to `DisplayServer.tts_speak()`.
- **Git & Verification:** Check/commit pending git changes first; verify edits via Godot MCP debug run; commit on completion.
- **Token Efficiency:** Read only target scripts; keep edits concise; do not touch deferred Forest theme unless asked.