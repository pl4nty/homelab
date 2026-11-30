---
name: windows-devbox-gui
description: Drive Windows desktop apps (GUI clicks, typing, dialogs, screenshots) on a Namespace Windows devbox through devbox_exec. Use for testing or automating Windows GUI software when only the Namespace MCP is available.
---

# Windows devbox GUI

Namespace Windows devboxes have a logged-in desktop (console session 1, `runneradmin`, elevated) but the Namespace MCP has no screenshot or input tools for Windows. `wingui.ps1` fills that gap from `devbox_exec`: it lists the UI Automation tree as numbered elements, acts on them by pattern or real mouse/keyboard input, reads text with Windows OCR, and saves screenshots.

Work text-first. `state` and `ocr` cost a few KB per call; a screenshot costs three 12 KB exec results. Look at pixels only when the tree and OCR can't answer the question.

## Quick start

1. Run `devbox_list`. The account allows one devbox at a time, so if another one exists, ask the user before you stop or delete it.
2. Create the box: `devbox_create` with `name` and `fromBlueprint: "windows"` (Windows Server 2022, ephemeral), then `devbox_wait_ready`.
3. Install the helper with one `devbox_exec` (`command: "powershell.exe"`, `args: ["-NoProfile", "-Command", "<script>"]`):

   ```powershell
   $d = 'C:\wingui'; New-Item -ItemType Directory -Force $d | Out-Null
   $u = 'https://raw.githubusercontent.com/pl4nty/homelab/main/.claude/skills/windows-devbox-gui'
   'wingui.ps1', 'WinGui.cs' | ForEach-Object { Invoke-WebRequest -UseBasicParsing "$u/$_" -OutFile "$d\$_" }
   $p = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; New-Item $p -Force | Out-Null
   New-ItemProperty $p -Name HideFirstRunExperience -Value 1 -PropertyType DWord -Force | Out-Null
   powercfg /change monitor-timeout-ac 0
   & "$d\wingui.ps1" res 1280 800
   ```

4. Run every helper call as its own exec: `command: "powershell.exe"`, `args: ["-NoProfile", "-File", "C:\\wingui\\wingui.ps1", "<command>", ...]`, `waitSeconds: 45`.
5. When the task ends, `devbox_delete` the box unless the user wants it kept.

## Loop

1. `state` prints the top-level windows and the numbered elements of the foreground window: `12 Button "Save" 507,525 (88x26) {invoke}`. Values show as `="..."`, focus as `*focus`, toggles as `[x]`/`[ ]`. In long dialogs, `state --find "File name"` prints only the matches.
2. Act on an element by number. Prefer `invoke 12` or `set 7 text`: they use UIA patterns, so they don't depend on focus or overlap. Use `click #12` or `click 640 400` when an element has no pattern or the app ignores it.
3. Add `--state` to any action to get the new state in the same exec (`--delay 1200` when the app is slow). The short summary without it shows the foreground window and focused element.
4. Wait for slow UI with `wait --title "Save As"` or `wait --name "Done" --gone` instead of retrying `state`.
5. For text that isn't in the tree (canvas, images, games, remote sessions), run `ocr`. It prints each line with its centre, so you can click it.
6. Element numbers belong to the last `state` call. Run `state` again after the UI changes; a stale number fails with `is gone; run state again`.

## Commands

`W` is a window: `fg` (default), a handle like `0x1501F4`, a process name like `notepad`, or part of a title. Options come before `--`; everything after `--` passes through unchanged.

- `info`: screen size, cursor, DPI, user, OS.
- `state [--window W] [--max 250] [--find text] [--text | --all]`: `--find` prints only elements whose name or value matches, with their usual numbers; `--text` adds named text and images; `--all` keeps every named element.
- `windows`: top-level windows only.
- `launch <app|path|url> [--wait 15] [--cwd dir] [-- args...]`: starts through `explorer.exe`, waits for the new window and focuses it. Resolves App Paths names such as `msedge`, `chrome`, `notepad`.
- `focus | close | minimize | maximize | restore [W]`, `move-window W x y w h`.
- `click (#id | x y) [--right | --middle] [--double | --triple | --count n] [--mods ctrl+shift]`.
- `move (#id | x y)`, `drag (#id | x y) (#id | x y) [--mods shift]`, `scroll (#id | x y) up|down|left|right [n]`.
- `type [--into #id] [--clear] [--paste] text`: literal text, no escape sequences. A real newline character in the argument presses Enter. Text over 200 characters goes through the clipboard.
- `key combo... [--repeat n]`: `ctrl+shift+s`, `alt+f4`, `win+r`, `enter`, `f5`, `pagedown`.
- `invoke id`: Invoke, else Toggle, else Select, else Expand/Collapse.
- `set id text`: ValuePattern; on classic Win32 edits it focuses the field and types instead.
- `get id [--max 8000]`: document text, value, selection or name.
- `clip`, `clip set text`.
- `ocr [--window W | --region x0,y0,x1,y1] [--find text]`.
- `wait (--title t | --name n [--window W]) [--gone] [--timeout 20]`: at most 40 s.
- `shot [--window W | --region x0,y0,x1,y1] [--max 1568] [--jpeg [--quality 70]] [--marks] [--out path] [--b64]`.
- `pull path [--part n]`: prints one 12,000-character base64 part of a devbox file.
- `res [w h]`: change or show the resolution and list modes.

## Screenshots

`shot` saves under `C:\wingui\shots` and prints the scale. Coordinates in every command are screen pixels, so divide image pixels by the scale before you click. `--marks` draws the numbers from the last `state` on the image.

To see the image in Claude Code:

1. `shot --max 640 --jpeg --quality 40 --b64` (about 20 KB for a full 1280x800 screen) prints `part 1/N of <path>` and the first part.
2. `pull <path> --part 2` and so on, one exec per part.
3. Rebuild the file from the session transcript, so you never retype base64: `python3 -I pull.py '<path>' <scratchpad>/shot.jpg`. `pull.py` sits next to this file in pl4nty/homelab (download it from the same raw URL as the helper when there's no checkout); it searches `~/.claude/projects/**/*.jsonl` from the last 24 hours.
4. Read the image.

Crop with `--region` or `--window` when you only need part of the screen; a toolbar fits in one part. `devbox download <box> <path> -` works instead when an authenticated Namespace CLI is available. `devbox_url_expose` URLs need a Namespace sign-in, so only the user can open them, and the auto-mode classifier blocks the call unless the user approves it.

## Gotchas

- `devbox_exec` kills every process it started when the call ends. Start GUI apps with `launch`, never `Start-Process` or `& app.exe`.
- `devbox_exec` keeps about 16 KB of stdout (4 KB head, 12 KB tail). The helper cuts its output at 15,000 characters and saves the full text to `C:\wingui\last-output.txt`.
- `waitSeconds` is at most 45. If a call returns `RUNNING`, observe it again with its `execID`.
- Classic file dialogs ignore a value set through UIA: in Notepad's Save As, the new path showed in the field but Save used the old name. `set` types into Win32 edits for this reason. Check the result with `get` or `--state`.
- Edge shows a first-run page unless the bootstrap policy is set; `--no-first-run` alone doesn't stop it.
- Chromium apps (Edge, Chrome, Electron) expose page content only after the first UIA query. `state` waits and retries once; if the page is still missing, run `state` again.
- If `launch` reports no new window, don't type yet: input goes to whatever window has focus.
- `runneradmin` is already elevated. Avoid actions that raise a UAC prompt: the secure desktop takes no synthetic input.
- The default resolution is 1024x768; `res 1280 800` matches the image size that vision models handle well.

## Limits

- Windows devboxes are in early access and ephemeral only; the image is `windows-2022` ([Namespace docs](https://namespace.so/docs/devbox)).
- Namespace's [computer controls](https://namespace.so/docs/devbox/computer-use) and remote desktop are macOS only, so there is no live view.
- One devbox per account: a running Linux or macOS box blocks this one.
- Three exec results per full screenshot; prefer `state`, `get` and `ocr`.
- No GPU: the display adapter is Microsoft Basic Display Adapter.
