# Windows Software Installer

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE) 
![Platform](https://img.shields.io/badge/Platform-Windows-0078D6?logo=windows)

[English](README.md) | [Tiếng Việt](README.vi.md)

A lightweight Windows automation tool that installs essential software packages in one click and automatically cleans up (deletes) the script file afterward.

## Project Structure

```text
windows-software-installer/
├── softwares/        # Folder containing software installer files (.exe, .msi, etc.)
├── install.bat       # Main batch script to run installations and self-delete
├── LICENSE           # MIT License
└── README.md         # Documentation
```

## Installation Guide

### Method 0: Recommended - Install from a Release (More Stable)

Running directly from the active development branch (`main`) may cause errors if the script is currently being edited or undergoing bug fixes. For better stability, you should download `install.bat` from **GitHub Releases** of a published version (e.g., `v1.0.1` or `latest`):

### Method 1: Manual Download

| Download this file to your computer: [`install.bat`](https://github.com/ericduong107/windows-software-installer/blob/main/install.bat)
> Then double-click it; when prompted for Admin privileges, grant permission and simply select the applications you want to install.

### Method 2: Install via a One-Line Command

Windows does not support running a `.bat` file directly from a URL, but you can use a **one-line command** to download the file to the temporary folder (`TEMP`), execute it, and automatically delete it afterward.

#### Using CMD

Open Command Prompt (choose **Run as administrator** if needed) and run:

```bat
curl -fsSL [https://raw.githubusercontent.com/ericduong107/windows-software-installer/main/install.bat](https://raw.githubusercontent.com/ericduong107/windows-software-installer/main/install.bat) -o "%temp%\install.bat" && "%temp%\install.bat" && del "%temp%\install.bat"
```

#### Using PowerShell (or the `Win + R` dialog)

Open PowerShell (choose **Run as administrator** if needed) or press `Win + R` and paste the following command:

```powershell
powershell -NoProfile -Command "$f=\"$env:TEMP\install.bat\"; irm [https://raw.githubusercontent.com/ericduong107/windows-software-installer/main/install.bat](https://raw.githubusercontent.com/ericduong107/windows-software-installer/main/install.bat) -OutFile $f; Start-Process $f -Wait; Remove-Item $f -Force"
```

> **Important Notes:**
>
> * You must use the **raw** link (`raw.githubusercontent.com`), not the `github.com/.../blob/...` link.
> * `.bat` files on GitHub should use **CRLF** line endings. Using LF can cause unexpected errors in `.bat` files (especially with `goto` commands and labels). You can add a `.gitattributes` file containing `*.bat -text`, then re-commit the `.bat` file saved with CRLF.
> * If the script requires administrator privileges, open CMD or PowerShell using **Run as administrator** before pasting the command.
> * Only run this type of command if you truly trust the repository, as the code executes immediately without being previewed.

## License

This project is licensed under the MIT License — see the [LICENSE](LICENSE) file for more details.
