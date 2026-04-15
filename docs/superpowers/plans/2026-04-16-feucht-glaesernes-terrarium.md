# Feucht-Gläsernes Terrarium Implementation Plan

> **For Codex:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Build the first visible feucht-gläsernes Terrarium slice across Title/Main Menu, Race Offer Select, and Race Screen.

**Architecture:** Add a small set of reusable pixel PNG assets and wire them through existing Godot scenes and theme variations. Avoid broad rewrites; keep current screen flow and data contracts intact.

**Tech Stack:** Godot 4.6 GDScript, `.tscn` scenes, Theme `.tres`, generated PNG assets via Pillow.

---

### Task 1: Assets

**Files:**
- Create: `assets/backgrounds/terrarium_glass_bg.png`
- Create: `assets/backgrounds/terrarium_race_backdrop.png`
- Create: `assets/ui/ui_glass_panel.png`
- Create: `assets/ui/ui_glass_panel_selected.png`
- Create: `assets/ui/ui_glass_label.png`

**Steps:** Generate small pixel-art-like PNGs with condensation, glass tint, lamp glow, and readable panel centers. Keep assets stylized and low-detail.

### Task 2: Asset Routing And Theme

**Files:**
- Modify: `godot/scripts/util/game_asset_paths.gd`
- Modify: `godot/ui/theme/main_theme.tres`
- Modify: `godot/ui/gui_manager.tscn`

**Steps:** Route race backdrop to the new race backdrop. Add glass panel theme variations. Swap global menu backdrop to the new glass background.

### Task 3: Title/Main Menu

**Files:**
- Modify: `godot/ui/screens/title_screen.tscn`
- Modify: `godot/ui/screens/main_menu_screen.tscn`

**Steps:** Use glass panel hero surfaces, larger visual windows, warmer lamp/teal text colors, and reduce dashboard feel without changing signals.

### Task 4: Race Offer Select

**Files:**
- Modify: `godot/scenes/ui/race_offer_select_panel.gd`
- Modify: `godot/scenes/ui/race_offer_select_panel.tscn`

**Steps:** Replace paper/pinboard button styling with glass cards. Add track surface/humidity/heat chips to each offer text while preserving confirm gating.

### Task 5: Race Screen

**Files:**
- Modify: `godot/ui/screens/race_screen.tscn`
- Modify: `godot/scenes/race/race_scene.gd`

**Steps:** Increase race viewport emphasis, tune lane and callout colors toward glass/terrarium, and keep event readability.

### Task 6: Verification

**Commands:**
- `python3 scripts/check_ui_text_manifest.py`
- Godot GUI snapshot or smoke script if available in the workspace.

**Expected:** No missing UI text keys and generated snapshots show clearer wet-glass Terrarium direction.
