# Windows Software Installer

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE) 
![Platform](https://img.shields.io/badge/Platform-Windows-0078D6?logo=windows)

[English](README.md) | [Tiếng Việt](README.vi.md)

A lightweight Windows automation tool that installs essential software in one click and deletes its own script file afterward.

## Features

- Requests Administrator rights automatically.
- Shows a checklist of applications. All are ticked by default, so untick what you do not need.
- Installs winget if it is missing.
- Disables QuickEdit so an accidental click does not pause the script.
- Shows overall progress and writes failed items to a log.

## Requirements

- Windows 10 (version 1809 or later) or Windows 11
- Internet connection
- Administrator account

## Available Software

| Group | Applications |
| --- | --- |
| Browsers | Google Chrome, Cốc Cốc, Brave, Opera |
| Communication | Zalo, Zoom, Discord, Telegram |
| System | HWiNFO, CPU-Z, CCleaner, Avast Free Antivirus, WinRAR, 7-Zip, LocalSend, UniKey |
| Remote access | AnyDesk, TeamViewer |
| Passwords / AI | 1Password, Bitwarden, ChatGPT, Claude, Grammarly |
| Media | VLC, K-Lite Codec Pack, Spotify, OBS Studio, HandBrake, DaVinci Resolve |
| Graphics | Krita, Blender, GIMP, Inkscape, FastStone Image Viewer |
| Storage / Office | Dropbox, OneDrive, Foxit Reader, LibreOffice, draw.io, MiKTeX |
| Development | Git, GitHub Desktop, Node.js 16.20.2/20/22/24/26 (nvm), FileZilla, Notepad++, Sublime Text 4, Java JDK 21, Eclipse, VS Code, Cursor |

The on-screen messages are in Vietnamese without diacritics.

## Project Structure

```text
windows-software-installer/
├── installers/       # Optional offline installers (.msi, .exe)
├── install.bat       # Main script
├── LICENSE
├── README.md
└── README.vi.md
```

## Installation Guide

### Method 0: From a Release (recommended)

The `main` branch may contain unfinished changes. For stability, download the published version: [Latest release](https://github.com/ericduong107/windows-software-installer/releases/latest)

### Method 1: Manual download

1. Open [`install.bat`](https://github.com/ericduong107/windows-software-installer/blob/main/install.bat) and click **Download raw file**.
2. Double-click the file and accept the Admin prompt.
3. Select your applications and click **Cai dat** (Install).

### Method 2: One-line command

The script deletes itself, so no extra delete command is needed.

CMD:

```bat
curl -fsSL https://raw.githubusercontent.com/ericduong107/windows-software-installer/main/install.bat -o "%temp%\install.bat" && "%temp%\install.bat"
```

PowerShell or `Win + R`:

```powershell
powershell -NoProfile -Command "$f=\"$env:TEMP\install.bat\"; irm https://raw.githubusercontent.com/ericduong107/windows-software-installer/main/install.bat -OutFile $f; Start-Process $f"
```

> **Important:**
>
> - Use the **raw** link, not the `github.com/.../blob/...` link.
> - `.bat` files need **CRLF** line endings. Add `*.bat -text` to `.gitattributes`, then re-commit the file saved with CRLF.
> - Only run this if you trust the repository, because the code runs without a preview.

### Command to install 4 software programs

| Google Chrome, HWInfo, Unikey, Winrar

CMD:

```bat
curl -fsSL https://raw.githubusercontent.com/ericduong107/windows-software-installer/main/install4Software.bat -o "%temp%\install4Software.bat" && "%temp%\install4Software.bat"
```

PowerShell or `Win + R`:

```powershell
powershell -NoProfile -Command "$f=\"$env:TEMP\install4Software.bat\"; irm https://raw.githubusercontent.com/ericduong107/windows-software-installer/main/install4Software.bat -OutFile $f; Start-Process $f"
```

## Offline Installers

Put `.msi` or `.exe` files in an `installers` folder next to `install.bat`. They run after the selected applications, `.msi` first.

- `.exe` files are started with `/S`. Not every installer supports silent mode this way.
- Offline installation errors are not logged.
- This does not work with Method 2, which downloads only the script.

## Node.js

Node.js versions are installed last through nvm-windows. The default is the first successfully installed version in this order: 24, 22, 20, 26, 16.20.2. Switch with `nvm use <version>`.

## Customizing the List

Each application is one line in `install.bat`:

```text
::D|<winget ID>|<Display name>|<Group>
```

Find an ID with `winget search <name>`.

## Self-Deletion and Error Log

- With no errors, the script deletes itself after you press a key.
- With errors, they are saved to `cai_loi.txt` on the Desktop and you are asked whether to delete the script.
- The file does not go to the Recycle Bin. Keep a copy if you need it again.

## Troubleshooting

- **winget cannot be installed:** install "App Installer" from Microsoft Store, restart, and run again.
- **An application fails:** check your connection, then try `winget install --id <ID> -e`.
- **nvm is not found:** restart, then run `nvm install <version>`.

## License

This project is licensed under the MIT License — see the [LICENSE](LICENSE) file for more details.
