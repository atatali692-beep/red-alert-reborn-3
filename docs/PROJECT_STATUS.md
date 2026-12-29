# Project Status Tracker

**Last Updated:** 2026-12-29  
**Pinned Engine:** Godot Engine **4.8 Stable** (`gl_compatibility` / OpenGL ES 3.0)  
**Target Platform:** Android 9+ (API 28+), ARM64 (`arm64-v8a`), 3 GB RAM min / 4 GB preferred  
**Current Gate:** Stage 9 (Fog of War `R8` Texture Shader & Radar Dome Minimap) **IMPLEMENTED & LOCALLY STATIC-VERIFIED** in `RED_ALERT_REBORN/` (`0.9.0-stage9`) — **STOPPED before Stage 10 (Naval Warfare) awaiting explicit Project Owner approval.** Prior Stage 1–7 baseline + `main.tscn` boot smoke check **PASSED 100% on GitHub Actions** (Run `52561785709`, `e7dcb48a34`, `28.94 MB` ARM64 debug APK, landscape-locked); Stage 8–9 `gdlint`, `run_stage8/9_tests.gd`, and post-Stage-9 APK remain **NOT YET VERIFIED** in this container.

Allowed Status Values: `NOT STARTED` | `RESEARCHING` | `IN DEVELOPMENT` | `IMPLEMENTED` | `TESTING` | `VERIFIED` | `BLOCKED`

| Phase / Stage | Deliverable | Status | Notes |
| :--- | :--- | :--- | :--- |
| Phase 0 | Environment Capability & Access Audit | VERIFIED | Godot 4.8, `gdlint`, JDK, Android SDK, `.git`, `gh` absent in container |
| Phase 1–3 | RA2 Format, Systems & Open-Source Research | IMPLEMENTED | `docs/RESEARCH_REPORT.md`; approved by Project Owner |
| Section 14 | RA2 Visual & Gameplay Reference Study | IMPLEMENTED | `docs/RA2_REFERENCE_STUDY.md` (20 systems, 2:1 dimetric art bible, legal boundaries) |
| Phase 4–6 | Architecture, Android UX & Performance Plan | IMPLEMENTED | `gl_compatibility` / GLES3, `use_gradle_build=false`, 20/30/60 Hz benchmark rules |
| Phase 7 | Godot 4.8 Project Structure (`RED_ALERT_REBORN/`) | IMPLEMENTED | 31 `.gd` files, 1 shader, 1 scene, 10 JSON files (`0.9.0-stage9`) |
| Stage 1 · Art Pipeline | Offline Baker, Validator & Manifest | TESTED (PASS) | `bake_isometric_assets.py`, `validate_assets.py` (exit `0`), `assets_manifest.json` |
| Stage 1 · Atlases | 9 Baked 2D RGBA Sprite Atlases (`atlases_meta.json` v1.4.0) | IMPLEMENTED | 4.29 MB disk / 16.25 MB raw VRAM / ~2.03 MB est. ETC2/ASTC (incl. Stage 6 atlas) |
| Stage 1 · Input/Combat | Touch/Camera, Pathing, Combat, Sim Bench | IMPLEMENTED | Verified locally via static audit; **unverified on device** |
| Stage 1 · Visual Report | Offline Composite Preview & Report | IMPLEMENTED | `docs/STAGE1_VISUAL_REPORT.md` + `docs/preview_stage1_battlefield.png` |
| Stage 2 · Map Catalog | 3 Data-Driven JSON Playable Maps | TESTED (PASS) | `frontier_crossing` (32×32), `twin_canyons` (40×40), `delta_bastion` (48×48); 0 spawn collisions |
| Stage 2 · World & Layers | `WorldManager` Auto-Tiles, Elevation, Buildability | IMPLEMENTED | `DIRT`/`RAMP`, `ore_amount`, `shore_mask`, `road_mask`, `cliff_edge_mask`, `buildable_mask`, chunks |
| Stage 2 · Renderer | Chunked `8×8` Isometric Culling & Grid Overlay | IMPLEMENTED | Exposed cliff skirts, directional bridges, curved roads, sandy/foam shorelines, `Grid` toggle |
| Stage 2 · Camera/HUD | Dynamic Bounds, Map Switcher, Minimap Frame | IMPLEMENTED | `set_bounds_from_world()`, `Map:` button, live viewport box on minimap |
| Stage 2 · Report/Previews | Stage 2 Report + 2 Offline Previews | IMPLEMENTED | `docs/STAGE2_REPORT.md`, `preview_stage2_battlefield.png`, `preview_stage2_maps.png` |
| Stage 3 · Units & Orders | Combined-Arms Formations, Scatter, Queue, Stances | IMPLEMENTED | `unit_manager.gd`, `selection_manager.gd`; control groups `G1–G3` + dead-unit pruning |
| Stage 3 · Combat & XP | Bursts, High-Ground Bonus, SpatialHash Splash, Ranks | IMPLEMENTED | `combat_manager.gd`, `projectile_manager.gd`, `simulation_manager.gd`; Veteran/Elite perks |
| Stage 3 · Visuals & HUD | Tactical Order Lines, Rank Badges, Touch Deck | IMPLEMENTED | `isometric_renderer.gd`, `hud_controller.gd`, `main.gd` (`1/2/3`, `Ctrl+1/2/3`, `X`) |
| Stage 3 · Report/Preview | Stage 3 Report + Offline Combat Preview | IMPLEMENTED | `docs/STAGE3_REPORT.md`, `docs/preview_stage3_combat.png` |
| Stage 4 · Economy | `ResourceManager` Credits, Harvester Loop, Regrowth | IMPLEMENTED | Auto mine/return/unload, `+/m` income window, manual override respected |
| Stage 4 · Construction | Build Radius, Power Slowdown, Repair/Sell, Rally | IMPLEMENTED | `building_manager.gd`, `production_manager.gd`; Refinery free harvester + Factory unlock |
| Stage 4 · Sidebar & Ghost | Collapsible Sidebar, Placement Ghost, Cargo Bar | IMPLEMENTED | `isometric_renderer.gd`, `hud_controller.gd`, `selection_manager.gd`, `main.gd` |
| Stage 4 · Report/Preview | Stage 4 Report + Offline Economy Preview | IMPLEMENTED | `docs/STAGE4_REPORT.md`, `docs/preview_stage4_economy.png` |
| Stage 5 · Dedicated Art | Refinery, War Factory & Turret Sprites | TESTED (PASS) | Packed in Row 3 of `1024×1024` `buildings_atlas.png` (**0.00 MB extra VRAM**), `atlases_meta.json` v1.3.0 |
| Stage 5 · Base Defenses | `aegis_defense_turret` + `aegis_rail_turret` | IMPLEMENTED | Powered turrets fire via `SpatialHash2D`; go offline under `low_power` + cyan range arc |
| Stage 5 · Fog of War | `FogManager` 3-State Shroud & Minimap Mask | IMPLEMENTED | Flat `PackedByteArray`, hides unspotted enemies, `Fog*` HUD toggle, sidebar fits 5 `Bld` items |
| Stage 5 · Smart AI | Economy Drip, Unit Cap & Attack Waves | IMPLEMENTED | `ai_manager.gd`; reinforces up to `MAX_AI_UNITS = 14`, defends damaged base, escalates waves |
| Stage 5 · Report/Preview | Stage 5 Report + Offline Preview | IMPLEMENTED | `docs/STAGE5_REPORT.md`, `docs/preview_stage5.png` |
| Stage 6 · Dedicated Art | Radar Dome, Arc Spire & Iron Bunker Atlas | TESTED (PASS) | `buildings_stage6_atlas.png` (`1024×512`, `2.00 MB` raw / `~0.25 MB` ETC2), `atlases_meta.json` v1.4.0 |
| Stage 6 · 4-Tab Sidebar | `Bld`/`Def`/`Inf`/`Veh`, Power Meter, ProgressBar | IMPLEMENTED | Simultaneous `building` + `defense` queues, 12-seg power meter, `0..100%` build bar |
| Stage 6 · Radar Gating | `has_active_radar()` & Offline Static Minimap | IMPLEMENTED | Starts `NO RADAR` (or `LOW PWR` unpowered); tap-to-jump kept active for mobile safety |
| Stage 6 · New Defenses | `aegis_arc_spire` & `iron_bunker_turret` | IMPLEMENTED | Crackling cyan `arc_lance` beam; Iron Bunker Cannon placed on all 3 skirmish maps |
| Stage 6 · Report/Preview | Stage 6 Report + Offline Preview | IMPLEMENTED | `docs/STAGE6_REPORT.md`, `docs/preview_stage6.png` |
| Stage 1–7 · Tests & APK | `run_stage1..7_tests.gd`, `main.tscn` Boot & APK | VERIFIED | Passed on GitHub Actions Run `52561785709` (`e7dcb48a34`, `28.94 MB` landscape ARM64 APK) |
| Stage 8 · Strategic AI | Cadence, Threat, Power Safety, Rebuilds, Counters, Pincer | IMPLEMENTED | `ai_manager.gd`, `game_manager.gd`, `main.gd` (**+0.00 MB extra texture VRAM**) |
| Stage 8 · Signing Prep | Manual Signed Release Workflow & Docs (`KI-008`) | IMPLEMENTED | `.github/workflows/android-release-sign.yml` + `docs/RELEASE_SIGNING.md` (secrets only) |
| Stage 8 · Preview & Report | Offline Composite Preview & Report | IMPLEMENTED | `docs/STAGE8_REPORT.md`, `docs/preview_stage8.png` |
| Stage 9 · `R8` Fog Shader | GLES3 `fog_of_war.gdshader` + Lazy `FORMAT_R8` Texture | IMPLEMENTED | 1 GPU draw call, `1–2.25 KB` R8 tex, auto fallback (**+0.00 MB atlas VRAM**) |
| Stage 9 · Radar Minimap | Scanlines, Static Grain, Sweep Bar & Alert Pings | IMPLEMENTED | `minimap_view.gd`; `NO RADAR` / `LOW PWR` / `ONLINE`, cooldown-gated damage pings |
| Stage 9 · Preview & Report | Offline Composite Preview & Report | IMPLEMENTED | `docs/STAGE9_REPORT.md`, `docs/preview_stage9.png` |
| Stage 8–9 · Tests & APK | `run_stage8/9_tests.gd` & Post-Stage-9 ARM64 APK | BLOCKED | Static-audited locally (0 errors); awaiting GitHub Actions CI run |
| Stage 10–14 | Naval, Campaign, Menu/Audio, Stats/Save, Release | NOT STARTED | Locked until explicit Project Owner approval |


