# Zenless Zone Zero (绝区零) notes

Process name: `ZenlessZoneZero` (window title `ZenlessZoneZero`). Runs as administrator, so Claude must too.

## What was verified (Dec 2026, Windows 11, 2560x1440 fullscreen)

- Background clicks and keys: ignored.
- cua-driver foreground click: works (menus, buttons, dialogue).
- cua-driver foreground `press_key`: ignored (no scancode).
- `scripts/input.ps1` scancode keys: work (Esc opens and closes the main menu in-world; WASD moves).
- `scripts/input.ps1 -TurnX`: turns the camera; about 10 px per degree at default sensitivity.

## Keys

| Key | Action |
|---|---|
| W A S D | Move |
| Space | Dodge |
| E | Special skill |
| Q | Ultimate |
| R | Item / ability shown above R |
| F | Interact |
| M | Map |
| B | Backpack (hollow mode) |
| V | Track objective |
| Esc | Menu / back |
| Tab | Quick wheel |
| 1–4 | Consumables (hollow mode) |
| Left click | Basic attack (use cua-driver foreground click) |

## Title screen

"点击进入游戏" — click the middle of the screen (the text bar itself did not always register). Loading into the world takes about 15–20 s.

## Hollow / extraction mode flow (Season 04)

1. Lobby → bottom-right **前往空洞**.
2. Pick a hollow (only 城郊幻境 / 简易 may be unlocked) → **前往备战**.
3. Loadout screen (agent, backpack, safe box) → **前往空洞**.
4. "代理人队伍未满编，是否继续出战？" → **确认** if the user is fine with a partial team.
5. Story dialogue: click the middle of the screen repeatedly; pick the single option when one appears. Look for a skip button first if the user wants to skip.
6. Map overview opens with the objective (e.g. "在目标区域内搜索特制储存单元") → close with the back arrow top-left.
7. A two-page tutorial ("玩法引导") appears on first move; its X only works after viewing page 2 (下一页).

The run has a countdown (25 min on 简易). When it hits zero the agent is pulled out and **carried items are lost**, so tell the user before starting.

## HUD reading

- Objective marker: white circle with distance in metres; an arrow beside it means it is off-screen in that direction.
- Minimap (top right) rotates with the camera; the red dotted line is the suggested route, the purple star is the objective area.
- Timer: top right.
