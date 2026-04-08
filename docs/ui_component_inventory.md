# UI Component Inventory

| Komponente | Zweck | Node-Hierarchie (empfohlen) | Daten (Input) | Signale | Zustände | Theme | Lokalisierung | Assets | SFX/VFX Hooks |
|---|---|---|---|---|---|---|---|---|---|
| `assel_card` | Teilnehmerkarte | `PanelContainer > Margin > VBox > Label` | `assel_id`, `display_name_key`, `stats`, `traits[]` | `selected(payload)` | normal, hover, selected, disabled | `PanelCard` | Name/Stats über Keys | Trait-Icon | hover click / focus ring |
| `trait_chip` | Trait-Badge | `PanelContainer > Margin > Label` | `trait_key`, `rarity`, `stack` | `clicked(payload)` | normal, hover, focused | `PanelCard` (später rarity-variant) | Trait-Key | Trait-Icon, rarity-frame | hover ping / chip glow |
| `relic_card` | Reliktkarte | `PanelContainer > Margin > VBox` | `relic_id`, `title_key`, `desc_key`, `rarity` | `selected(payload)` | normal, hover, selected, disabled | `PanelCard` | Titel/Beschr. via Key | Relikt-Icon | select chime / reward glint |
| `track_info_panel` | Track-Infos | `PanelContainer > Margin > VBox` | `track_name_key`, `surface_key`, `modifiers` | `opened_details(payload)` | normal | `PanelCard` | Track-Keys | Track-Piktogramm | tooltip pop |
| `odds_panel` | Quotenblock | `PanelContainer > Margin > VBox` | `odds`, `favorite_id`, `risk_hint` | `bet_option_changed(payload)` | normal, warning, success | `PanelCard` | Label-Keys | Odds-Icon | odds tick / state flash |
| `bet_button` | Primäraktion Wette | `Button > Margin > VBox > Label` | `label_key`, `enabled`, `risk_state` | `bet_pressed(payload)` | normal, hover, pressed, disabled, warning | `ButtonPrimary` | Label-Key | optional icon | confirm click / pulse |
| `reward_card` | Reward-Block | `PanelContainer > Margin > VBox` | `reward_type`, `title_key`, `desc_key` | `claimed(payload)` | normal, hover | `PanelCard` | Reward-Keys | Reward-Icon | reward sparkle |
| `tooltip_panel` | Tooltip-Inhalt | `PanelContainer > VBox > Label + RichTextLabel` | `title`, `body`, `lines[]` | via `TooltipManager` | shown, hidden | `PanelTooltip` | Titel/Body via Key-Auflösung | optional icon | tooltip pop |
| `stat_row` | Label/Wert-Zeile | `PanelContainer > Margin > VBox > Label` | `label_key`, `value` | `hovered(payload)` | normal, focused | `PanelCard` | Label-Key | optional stat icon | focus ring |
| `header_bar` | Top-Status | `PanelContainer > Margin > HBox > Labels` | `screen_title_key`, `budget`, `race_index`, `meta_currency` | `action_requested(payload)` | normal | `PanelCard` | alle Label via Key | budget/race icon | light ui blip |
| `footer_action_bar` | CTA-Leiste | `PanelContainer > Margin > HBox > Secondary+Primary` | `primary_key`, `secondary_key`, `primary_disabled` | `primary_pressed`, `secondary_pressed` | normal, disabled, focused | `PanelCard` + `Button*` | Button-Keys | optional button icons | confirm/back click |
| `unlock_popup` | Modaler Unlock | `PanelContainer > Margin > VBox > Label+RichText+Button` | `title_key`, `lines[]` | `accepted` | modal, focused | `PanelCard` | vollständige Key-Bindung | unlock icon | unlock popup / burst |
| `notification_toast` | Kurzfeedback | `PanelContainer > Margin > Label` | `text`, `kind` | - | info, success, warning | `PanelToast` | Text als bereits aufgelöster String | optional badge | toast in/out |
