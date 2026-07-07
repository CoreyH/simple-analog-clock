# Simple Analog Clock

A dead-simple, nice-looking round analog clock for Windows. No alarms, no plugins, no settings to wade through — just a clean clock face that sits on your desktop.

Built with PowerShell + WPF, so there's nothing to install and no dependencies beyond what ships with Windows.

![Simple Analog Clock](screenshot.png)

## Features

Deliberately almost none:

- Round clock face with hour and minute hands and 1–12 numerals
- Always on top, transparent background — looks like it's sitting on the desktop
- **Drag** it anywhere with the mouse; it remembers its position
- **Right-click** for two options: toggle "Always on top" and "Close clock"

## Install / Run

1. Clone or download this repo somewhere (e.g. `C:\Users\<you>\SimpleClock`).
2. Double-click **`Clock.vbs`** to launch it silently (no console window).

That's it.

### Start automatically with Windows

Create a shortcut to `Clock.vbs` in your Startup folder:

```powershell
$ws = New-Object -ComObject WScript.Shell
$startup = [Environment]::GetFolderPath('Startup')
$sc = $ws.CreateShortcut("$startup\Analog Clock.lnk")
$sc.TargetPath = "wscript.exe"
$sc.Arguments  = '"' + "$PWD\Clock.vbs" + '"'
$sc.WorkingDirectory = "$PWD"
$sc.Save()
```

To stop it starting with Windows, delete **"Analog Clock"** from your Startup folder (or disable it in Task Manager → Startup apps).

## Files

| File | Purpose |
|------|---------|
| `SimpleClock.ps1` | The clock itself (WPF window + drawing + timer) |
| `Clock.vbs` | Silent launcher — runs the script with no visible console window |

## Customizing

Everything lives in `SimpleClock.ps1` and is easy to tweak:

- **Size** — change the window `Width`/`Height` and the `200`-based face dimensions
- **Colors** — the hex values (e.g. `#FF2B2F36` for hands/numerals)
- **Roman numerals** — swap the `$n` text for `I`, `II`, `III`, …
- **Bring back a second hand** — add a third hand line and update its angle in the timer

## License

[MIT](LICENSE)
