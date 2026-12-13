# windows-game-control

A Claude Code skill that lets Claude operate Windows games and other fullscreen apps that ignore normal automation.

Most desktop-automation tools fail on games for three reasons, and this skill handles each:

| Problem | What the skill does |
|---|---|
| The game runs as administrator, so Windows (UIPI) drops input from Claude | Checks elevation and tells you to run Claude as administrator |
| Background clicks and key messages are ignored | Clicks with [cua-driver](https://github.com/trycua/cua) in foreground mode |
| Games read raw scancodes, so virtual-key presses do nothing | Sends keys and camera turns with its own scancode `SendInput` script |

It also carries field notes for Zenless Zone Zero (绝区零): verified inputs, key map, and the hollow-mode menu flow.

## Install

```
/plugin marketplace add Spec-DY/windows-game-control
/plugin install windows-game-control@windows-game-control
```

You also need the cua-driver MCP server added to Claude Code (`cua-driver mcp`), and Claude running as administrator when the game is.

## What to expect

- Menus, dialogue, walking to objective markers and reading the screen work.
- Real-time combat does not: every look-think-act step takes seconds.
- Foreground input takes over your mouse and keyboard while Claude plays. Keep your hands off.

## Warning

Input injected with `SendInput` is flagged as injected, and anti-cheat systems can see it. Automating a game may break its terms of service and can get an account banned. Use it at your own risk.
