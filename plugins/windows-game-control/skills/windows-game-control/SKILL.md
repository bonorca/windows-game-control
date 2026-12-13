---
name: windows-game-control
description: Drive a PC game or any fullscreen Windows app that ignores normal automation — look at it with cua-driver screenshots, click with cua-driver in foreground mode, and send keys and camera turns as hardware scancodes. Use this whenever the user asks Claude to play, test, navigate or click through a Windows game (绝区零/ZZZ/Zenless Zone Zero, Genshin, Star Rail, any Unity/Unreal game), when cua-driver key presses "send but nothing happens", when input is blocked by UIPI because the target runs as administrator, or when the user wants Claude itself to operate their computer through cua-driver. Not for web pages (use a browser tool) or ordinary desktop apps where cua-driver's background mode already works.
---

# Windows game control

Games are the hardest case for desktop automation: they run elevated, ignore background messages, and read the keyboard as raw scancodes. This skill is the working recipe that got Claude from "keys do nothing" to walking around inside a game. Read `references/zzz.md` too when the game is Zenless Zone Zero.

## Before touching the game

1. **Tell the user how this affects them, once.** Foreground input moves their real mouse pointer and pulls the game to the front on every action, and anything they type lands in whichever window is in front. Ask them to keep hands off while you play. Also say once that anti-cheat can see injected input (`SendInput` marks it as injected) and that automating a game can break its terms; if they accept, don't repeat it.
2. **Check elevation.** If the game runs as administrator, Windows (UIPI) drops input from lower-integrity processes. cua-driver is spawned by Claude, so Claude itself must run as administrator:
   ```powershell
   ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
   ```
   `False` with an elevated game means: ask the user to quit Claude and reopen it with "Run as administrator". Nothing else fixes it.
3. **Find the window:** `list_windows({app:"<name>"})` → `pid`, `window_id`.

## The input recipe (what actually works)

| Need | Use | Why |
|---|---|---|
| See the screen | `get_window_state` with `include_accessibility_tree:false`, `max_image_dimension:1280` | Games have no UI tree; the screenshot is all there is |
| Click | cua-driver `click` / `run_steps` with `delivery_mode:"foreground"` and the `capture_id` of the screenshot you read the coordinates from | Background (PostMessage) clicks are ignored by games; foreground uses real `SendInput` |
| Keys, held keys, combos | `scripts/input.ps1 -Process <exe name> -Keys ...` | cua-driver sends virtual-key codes without scancodes; games drop those even in foreground mode |
| Turn the camera | `scripts/input.ps1 -Process <exe name> -TurnX <px>` | Relative mouse movement; positive turns right |

Try cua-driver's default background mode first only if you are unsure the target is a game; once a background action comes back with no visible change, switch to foreground and stay there.

Key names the script knows: letters, digits, `Esc Tab Enter Space Backspace LShift LCtrl LAlt F1`–`F10`. The script is `scripts\input.ps1` under this skill's base directory (shown when the skill loads; it differs between a personal skill and a plugin install). Run it with the PowerShell tool:

```powershell
$in = "<skill base directory>\scripts\input.ps1"
& $in -Process ZenlessZoneZero -Keys W -HoldMs 2500
& $in -Process ZenlessZoneZero -TurnX 470; & $in -Process ZenlessZoneZero -Keys W -HoldMs 3000
```

The script refocuses the game itself (cua-driver gives the foreground back to the previous window after each of its own actions) and refuses to send if it can't, so a key never lands in the user's other windows. It always releases what it pressed, even on error.

## Pitfalls that cost time

- **Coordinates belong to one screenshot size.** A click's `x, y` are read against the last screenshot's dimensions. Taking a 640-wide screenshot and then clicking with 1280-wide coordinates sends the click somewhere else entirely. Keep every screenshot at 1280 and pass `capture_id` with each click.
- **Wait for animations.** Menus and loads animate; screenshot right after a click often shows the old screen. Sleep 2–4 s for menus, 15–20 s for level loads, then look.
- **"Effect not verified" is normal.** cua-driver can't verify game input. Judge success only by comparing screenshots.
- **Some popups won't close until read.** Tutorial windows can keep their X disabled until every page has been viewed — click "next page" first.
- **The mouse may be captured in-world.** If clicks on a popup do nothing while the character is in the world, try `Esc` through the script, or page through the popup.

## Moving through a 3D world

Claude is seconds per step, so treat movement as a loop of short, checked moves, never long blind runs:

1. Screenshot. Read the objective marker (distance and which side of the screen it is on) and the minimap.
2. Turn toward it with `-TurnX`. Calibrate once: turn a known amount and see how far the view rotated (it was about 10 px per degree in ZZZ at default sensitivity; marker at the screen edge ≈ 40–50°).
3. Hold `W` for 2–3 s. Re-screenshot and check the distance went **down**. If it went up or stayed, you are blocked (railings, crates) or going the wrong way: strafe with `A`/`D` around the obstacle or re-turn.
4. Many minimaps rotate with the camera (up = facing direction); check by comparing two screenshots before trusting compass directions.

## Honest limits

Real-time combat (dodging, combos, reacting to attacks) is out of reach: each look-think-act cycle takes several seconds. Menus, dialogue, walking to markers, picking things up and reading state are fine. If the user wants a game played fast or for long sessions, point them to a purpose-built local tool (for ZZZ: ZenlessZoneZero-OneDragon, which runs OCR/YOLO + input locally) and offer to help configure or debug it instead.

Never type account credentials, and ask before anything that spends real money or premium currency.
