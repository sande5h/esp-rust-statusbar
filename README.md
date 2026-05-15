# esp-rust-statusbar

Drop-in VS Code status-bar workflow for [esp-rs](https://github.com/esp-rs) Rust projects on Windows.

Adds these buttons to the bottom of VS Code:

```
[🔌 Port]  [💾 MCU]  [⚙ Build]  [⚡ Flash]  [🚀 Flash+Mon]  [👁 Monitor]  [🗑 Clean]
```

![Status bar buttons](images/bar_image.jpeg)

- **Port** — dropdown of currently-connected COM ports (auto-detected, filters out `COM1`)
- **MCU** — pick from `esp32 / s2 / s3 / c2 / c3 / c6 / h2`; rewrites `.cargo/config.toml` automatically
- **Build / Flash / Flash+Monitor / Monitor / Clean** — read saved port + MCU, run silently

Your port + MCU choices live in `.vscode/port.txt` and `.vscode/mcu.txt` so you only pick them once per project.

## Prerequisites

1. Working ESP-Rust setup ([espup](https://github.com/esp-rs/espup), `espflash`, etc.)
2. An existing project generated from [`esp-rs/esp-idf-template`](https://github.com/esp-rs/esp-idf-template)
3. VS Code with the `code` CLI on PATH (so the installer can add extensions for you)

## Install

From the root of your ESP-Rust project, run one of these in PowerShell:

```powershell
# One-liner (recommended)
iwr https://raw.githubusercontent.com/sande5h/esp-rust-statusbar/main/install.ps1 | iex

# Or clone + run
git clone --depth 1 https://github.com/sande5h/esp-rust-statusbar tmp
.\tmp\install.ps1
rm -r tmp
```

The installer:
1. Validates you're in an ESP-Rust project (checks `Cargo.toml` + `.cargo/config.toml`).
2. Warns if your project path is too long for Windows (`>~10` chars breaks the ESP-IDF build).
3. Downloads `tasks.json`, `set-mcu.ps1`, `flash.ps1` into `.vscode/`.
4. Reads your current MCU from `.cargo/config.toml` and seeds `mcu.txt`.
5. Installs the two required VS Code extensions if `code` is on PATH.

### Flags

| Flag | Purpose |
|---|---|
| `-Force` | Overwrite existing `.vscode/` files |
| `-DefaultPort COMnn` | Initial value for `port.txt` (default `COM3`) |
| `-SkipExtensions` | Don't auto-install VS Code extensions |

## After installing

1. Reload VS Code (`Ctrl+Shift+P` → `Developer: Reload Window`)
2. Click **Port** in the status bar → pick your COM port
3. Click **Flash+Mon** → build + flash + open serial monitor

## Required VS Code extensions

These get installed automatically (unless you pass `-SkipExtensions`):

- [`actboy168.tasks`](https://marketplace.visualstudio.com/items?itemName=actboy168.tasks) — surfaces tasks as status-bar buttons
- [`augustocdias.tasks-shell-input`](https://marketplace.visualstudio.com/items?itemName=augustocdias.tasks-shell-input) — populates the COM-port dropdown from a live shell command

![Required extensions](images/extension.jpeg)

## How it works (internals)

```
.vscode/
├── tasks.json       # Status-bar tasks; uses inputs from the two extensions above
├── set-mcu.ps1      # Rewrites target triple + MCU in .cargo/config.toml
├── flash.ps1        # Reads port.txt + mcu.txt; runs espflash with right triple/path
├── port.txt         # Cached serial port (e.g. "COM38")
└── mcu.txt          # Cached MCU (e.g. "esp32s3")
```

![.vscode files dropped in by the installer](images/files.jpeg)

`flash.ps1` reads the binary name from `Cargo.toml`'s `[package] name` so the same scripts work in any ESP-Rust project without edits.

## Windows path-length gotcha

ESP-IDF builds on Windows fail if the project path is longer than ~10 characters. Keep your projects under a short root like `D:\esp\<name>`. `subst` tricks do **not** work; WSL2 or a short path are the only fixes. The installer warns you about this.

## License

MIT
