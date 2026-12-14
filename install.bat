@echo off
chcp 65001 >nul
title Cai phan mem tu dong

:: ===== Tu xin quyen Admin =====
net session >nul 2>&1
if %errorlevel% neq 0 (
    powershell -Command "Start-Process '%~f0' -Verb RunAs"
    exit /b
)

set "DIR=%~dp0"
set "LOG=%USERPROFILE%\Desktop\cai_loi.txt"
set /a FAILS=0
if exist "%LOG%" del "%LOG%"
cd /d "%DIR%"

where winget >nul 2>&1
if %errorlevel% neq 0 call :getwinget
where winget >nul 2>&1
if %errorlevel% neq 0 (
    echo.
    echo [!] Khong tu cai duoc winget. Thu khoi dong lai may roi chay lai file nay,
    echo     hoac cai "App Installer" trong Microsoft Store.
    pause
    exit /b
)

echo ==========================================
echo  PHAN 1: Cai bang winget
echo  Muon bo phan mem nao thi them :: dau dong
echo ==========================================

:: ---- Trinh duyet ----
call :inst Google.Chrome
call :inst CocCoc.CocCoc
call :inst Brave.Brave
call :inst Opera.Opera

:: ---- Lien lac ----
call :inst VNG.ZaloPC
call :inst Zoom.Zoom
call :inst Discord.Discord
call :inst Telegram.TelegramDesktop

:: ---- Tien ich he thong / phan cung ----
call :inst REALiX.HWiNFO
call :inst CPUID.CPU-Z
call :inst Piriform.CCleaner
call :inst Avast.AvastFreeAntivirus
call :inst RARLab.WinRAR
call :inst 7zip.7zip
call :inst LocalSend.LocalSend

:: ---- Remote ----
call :inst AnyDeskSoftwareGmbH.AnyDesk
call :inst TeamViewer.TeamViewer

:: ---- Mat khau / AI / viet lach ----
call :inst AgileBits.1Password
call :inst Bitwarden.Bitwarden
call :inst OpenAI.ChatGPT
call :inst Anthropic.Claude
call :inst Grammarly.Grammarly

:: ---- Media ----
call :inst VideoLAN.VLC
call :inst CodecGuide.K-LiteCodecPack.Standard
call :inst Spotify.Spotify
call :inst OBSProject.OBSStudio
call :inst HandBrake.HandBrake
call :inst BlackmagicDesign.DaVinciResolve

:: ---- Do hoa ----
call :inst KDE.Krita
call :inst BlenderFoundation.Blender
call :inst GIMP.GIMP.3
call :inst Inkscape.Inkscape
call :inst FastStone.Viewer

:: ---- Luu tru / van phong ----
call :inst Dropbox.Dropbox
call :inst Microsoft.OneDrive
call :inst Foxit.FoxitReader
call :inst TheDocumentFoundation.LibreOffice
call :inst JGraph.Draw
call :inst MiKTeX.MiKTeX

:: ---- Lap trinh ----
call :inst Git.Git
call :inst GitHub.GitHubDesktop
call :inst CoreyButler.NVMforWindows
call :inst TimKosse.FileZilla.Client
call :inst Notepad++.Notepad++
call :inst SublimeHQ.SublimeText.4
call :inst EclipseAdoptium.Temurin.21.JDK
call :inst EclipseFoundation.EclipseIDE
call :inst Microsoft.VisualStudioCode
call :inst Anysphere.Cursor

echo.
echo ==========================================
echo  Cai nhieu ban Node.js qua nvm-windows
echo ==========================================
:: nap lai PATH
call :refreshpath
where nvm >nul 2>&1
if %errorlevel%==0 (
    :: neu khong chay duoc ban chi ghi so (vd 20), thay bang so day du nhu 20.18.0
    call nvm install 16.20.2
    call nvm install 20
    call nvm install 22
    call nvm install 24
    call nvm install 26
    call nvm use 24
) else (
    echo [!] Chua tim thay nvm. Mo CMD moi roi tu chay: nvm install 16.20.2 ^& nvm install 20 ^& nvm install 22 ^& nvm install 24 ^& nvm install 26
    echo Node.js: chay nvm thu cong >> "%LOG%"
    set /a FAILS+=1
)

echo.
echo ==========================================
echo  PHAN 2: Cai file offline trong thu muc "installers"
echo  (UniKey va cac phan mem khong co tren winget bo vao day)
echo ==========================================
if exist "%DIR%installers\" (
    for %%F in ("%DIR%installers\*.msi") do (
        echo [*] Dang cai %%~nxF ...
        msiexec /i "%%F" /qn /norestart
    )
    for %%F in ("%DIR%installers\*.exe") do (
        echo [*] Dang cai %%~nxF ...
        start /wait "" "%%F" /S
    )
)

echo.
echo ==========================================
if %FAILS% gtr 0 (
    echo  Co %FAILS% muc bi loi, xem danh sach tai: %LOG%
    type "%LOG%"
    echo.
    choice /c YN /m "Van xoa thu muc cai dat khong "
    if errorlevel 2 (
        echo Giu lai thu muc. Xong!
        pause
        exit /b
    )
) else (
    echo  Cai xong het, khong loi!
)
echo  Dang xoa thu muc nay...
echo ==========================================
cd /d "%TEMP%"
start "" /min cmd /c "timeout /t 3 >nul & rd /s /q "%DIR:~0,-1%""
exit

:inst
echo.
echo [*] Dang cai %~1 ...
winget install --id %~1 -e --source winget --silent --accept-package-agreements --accept-source-agreements
set "RC=%errorlevel%"
if "%RC%"=="0" goto :eof
if "%RC%"=="-1978335189" goto :eof
echo     [!] Loi: %~1
echo %~1 >> "%LOG%"
set /a FAILS+=1
goto :eof

:getwinget
echo.
echo [*] May chua co winget, dang tu cai (can mang, mat vai phut)...
powershell -NoProfile -ExecutionPolicy Bypass -Command "$ProgressPreference='SilentlyContinue'; try { Install-PackageProvider -Name NuGet -Force | Out-Null; Install-Module Microsoft.WinGet.Client -Force -Repository PSGallery | Out-Null; Repair-WinGetPackageManager -AllUsers } catch { Write-Host $_ }"
call :refreshpath
where winget >nul 2>&1
if %errorlevel%==0 goto :eof
echo [*] Thu cach 2: tai App Installer truc tiep...
powershell -NoProfile -ExecutionPolicy Bypass -Command "$ProgressPreference='SilentlyContinue'; try { $f=Join-Path $env:TEMP 'winget.msixbundle'; Invoke-WebRequest https://aka.ms/getwinget -OutFile $f; Add-AppxPackage $f -ForceApplicationShutdown } catch { Write-Host $_ }"
call :refreshpath
goto :eof

:refreshpath
for /f "delims=" %%p in ('powershell -NoProfile -Command "[Environment]::GetEnvironmentVariable('Path','Machine')+';'+[Environment]::GetEnvironmentVariable('Path','User')"') do set "PATH=%%p;%PATH%"
set "PATH=%LOCALAPPDATA%\Microsoft\WindowsApps;%PATH%"
for /d %%d in ("%ProgramFiles%\WindowsApps\Microsoft.DesktopAppInstaller_*_x64__8wekyb3d8bbwe") do set "PATH=%%d;%PATH%"
goto :eof