# UI Screen Inventory

## `title_screen`
- Zweck: Einstieg, Branding, erste Navigation.
- Hierarchie: `Control > MarginContainer > VBox > (Title, Subtitle, Buttons)`.
- Daten: `build_version`, `has_continue`.
- Signale: `start_requested`, `settings_requested`.
- Zustände: idle, focus_navigation.
- Theme: `ButtonPrimary`, `ButtonSecondary`.
- Lokalisierung: `UI_TITLE_NAME`, `UI_TITLE_SUBTITLE`, Action-Keys.
- Assets: optional Titel-Hintergrund.
- SFX/VFX: start-click, subtle title shimmer.

## `main_menu_screen`
- Zweck: Run starten, Meta öffnen, Settings öffnen.
- Hierarchie: `Control > Margin > VBox > HeaderBar + Actions`.
- Daten: run-slot/status, meta-summary.
- Signale: `new_run_requested`, `meta_requested`, `settings_requested`.
- Zustände: idle, disabled_actions.
- Theme: `PanelCard`, `ButtonPrimary/Secondary`.
- Lokalisierung: Action-Keys.
- Assets: Header icons.
- SFX/VFX: menu click.

## `pre_race_screen`
- Zweck: Header, Trackbedingungen, Teilnehmer, Details/Traits, Quoten, Wettaktion.
- Hierarchie: `Control > Margin > VBox(Header, Body[Left/Mid/Right], Footer)`.
- Daten: `budget`, `race_index`, `meta_currency`, `track`, `participants[]`, `traits[]`, `odds`.
- Signale: `start_race_requested(payload)`.
- Zustände: selecting, ready, invalid_bet.
- Theme: `PanelCard`, `ButtonPrimary`.
- Lokalisierung: alle Labels und CTA via Keys.
- Assets: track icon, assel portraits, trait chips.
- SFX/VFX: hover ping, confirm bet, warning flash.

## `race_screen`
- Zweck: Rennansicht, kompakte Statusinfos, Event-Feed light, Platzierungsoverlay.
- Hierarchie: `Control > Margin > VBox(Header, RaceViewport, Overlay, Footer)`.
- Daten: live ranking, event log lines, timer.
- Signale: `pause_requested`.
- Zustände: running, paused.
- Theme: `PanelCard`.
- Lokalisierung: stat labels, overlays.
- Assets: race bg/lane sprites.
- SFX/VFX: race event pings, minimal overlays.

## `result_screen`
- Zweck: Sieg/Niederlage, Auszahlung/Verlust, Gründe, Event-/Trait-Effekte, Reward.
- Hierarchie: `Control > Margin > VBox(Header, Outcome, ExplainRows, RewardCard, Footer)`.
- Daten: `outcome`, `payout`, `loss`, `reason_lines[]`, `effects[]`, `reward`.
- Signale: `continue_requested`.
- Zustände: resolved.
- Theme: `PanelCard`, `ButtonPrimary`.
- Lokalisierung: Outcome/Gründe vollständig key-basiert.
- Assets: result badge, reward icon.
- SFX/VFX: victory/defeat sting, reward glint.

## `shop_screen`
- Zweck: Optionen vergleichen, Seltenheit/Kategorie/Build-Relevanz zeigen.
- Hierarchie: `Control > Margin > VBox(Header, Hint, Cards, Footer)`.
- Daten: `offers[]`, `rarity`, `category`, `cost`.
- Signale: `purchase_requested(item_id)`.
- Zustände: browsing, confirming.
- Theme: `PanelCard`, `ButtonPrimary/Secondary`.
- Lokalisierung: offer title/description keys.
- Assets: relic/reward cards.
- SFX/VFX: card hover/select.

## `meta_screen`
- Zweck: Fortschritt, Unlocks, Ziele, Historie/Statistik.
- Hierarchie: `Control > Margin > VBox(Header, ProgressRows, UnlockHistory, Footer)`.
- Daten: `progress_nodes`, `unlock_history`, `stats`.
- Signale: `close_requested`.
- Zustände: browsing.
- Theme: `PanelCard`.
- Lokalisierung: alle Tabellenlabels via Key.
- Assets: unlock icons.
- SFX/VFX: subtle highlight on new unlocks.

## `settings_screen`
- Zweck: Sprache, Audio, UI-Optionen, Zurück/Bestätigen.
- Hierarchie: `Control > Margin > VBox(Header, SettingsPanel(Form), Footer)`.
- Daten: `locale`, `master_volume`, `ui_scale`.
- Signale: `language_changed(locale)`, `closed`.
- Zustände: editing, dirty, saved.
- Theme: `PanelCard`, `ButtonSecondary`.
- Lokalisierung: Labels/Buttons key-basiert.
- Assets: none required.
- SFX/VFX: apply click, subtle success feedback.
