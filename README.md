# Windows Software Installer

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
![Platform](https://img.shields.io/badge/Platform-Windows-0078D6?logo=windows)

[English](README.md) | [Tiếng Việt](README.vi.md)

A lightweight Windows automation tool that installs your essential software packages in one click and automatically cleans up the installer script afterward.

## Project Structure

```text
windows-software-installer/
├── softwares/        # Folder containing your software installers (.exe, .msi, etc.)
├── install.bat       # Main batch script to run installations and self-delete
├── LICENSE           # MIT License
└── README.md         # Documentation
```

## Installation Guide

### Option 1: Download Manually

1. Download this repository as a `.zip` file or clone it using Git:

   ```cmd
   git clone https://github.com/USER/REPO.git
   ```
2. Extract the archive (if you downloaded the `.zip` file).
3. Place your software installer files (`.exe`, `.msi`, etc.) into the `softwares/` folder if they are not already included.
4. Right-click `install.bat` and select **Run as administrator**.
5. Wait for the installations to complete. The script will automatically clean up (self-delete) afterward.

### Option 2: Run via One-Line Command

Windows cannot execute a `.bat` file directly from a URL, but you can use a one-line command to download it to your temporary folder, run it, and delete it automatically.

#### Using CMD

Open Command Prompt (run as administrator if needed) and execute:

```bat
curl -fsSL https://raw.githubusercontent.com/USER/REPO/main/install.bat -o "%temp%\install.bat" && "%temp%\install.bat" && del "%temp%\install.bat"
```

#### Using PowerShell (or Win+R)

Open PowerShell (run as administrator if needed) or press `Win + R` and run:

```powershell
powershell -NoProfile -Command "$f=\"$env:TEMP\install.bat\"; irm https://raw.githubusercontent.com/USER/REPO/main/install.bat -OutFile $f; Start-Process $f -Wait; Remove-Item $f -Force"
```

> **Important Notes:**
>
> * Replace `USER`, `REPO`, and `main` with your actual GitHub username, repository name, and branch name. Always use the **raw** URL (`raw.githubusercontent.com`), not the standard `github.com/.../blob/...` link.
> * Batch files on GitHub should use **CRLF** line endings. If saved as LF, `.bat` scripts may behave unexpectedly (especially with `goto` and labels). You can add a `.gitattributes` file containing `*.bat -text` and recommit your `.bat` file with CRLF endings.
> * If the script requires admin privileges, make sure to open CMD or PowerShell using **Run as administrator** first.
> * Only run remote one-line commands from repositories you trust, as the code executes immediately without prior inspection.

## License

This project is licensed under the MIT License — see the [LICENSE](LICENSE) file for details.
