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
set "LIST=%TEMP%\pm_list.txt"
set "CHON=%TEMP%\pm_chon.txt"
set /a FAILS=0
set "NODES="
if exist "%LOG%" del "%LOG%"
if exist "%CHON%" del "%CHON%"
cd /d "%DIR%"

:: ===== Kiem tra / tu cai winget =====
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

:: ===== Lay danh sach phan mem (cuoi file, cac dong bat dau bang ::D|) =====
findstr /b /c:"::D|" "%~f0" > "%LIST%"

echo ==========================================
echo  A = Cai TAT CA phan mem trong danh sach
echo  C = CHON phan mem can cai (hien bang co o tick)
echo ==========================================
choice /c AC /n /m "Chon A hoac C: "
if errorlevel 2 goto :chon

for /f "usebackq tokens=2 delims=|" %%i in ("%LIST%") do call :run "%%i"
goto :saucai

:chon
powershell -NoProfile -ExecutionPolicy Bypass -Command "$L=Join-Path $env:TEMP 'pm_list.txt'; $o=Join-Path $env:TEMP 'pm_chon.txt'; $i=Get-Content $L | ForEach-Object { $p=$_.Substring(4).Split('|'); [pscustomobject]@{Ten=$p[1];Nhom=$p[2];ID=$p[0]} }; $s=$i | Out-GridView -Title 'Chon phan mem can cai (Ctrl+A = chon het, Ctrl+Click = chon nhieu) roi bam OK' -PassThru; if($s){ $s | ForEach-Object { $_.ID } | Set-Content $o }"
if not exist "%CHON%" (
    echo Ban chua chon phan mem nao. Thoat.
    pause
    exit /b
)
for /f "usebackq delims=" %%i in ("%CHON%") do call :run "%%i"

:saucai
:: ===== Node.js (nhieu ban qua nvm-windows) =====
if defined NODES (
    echo.
    echo ==========================================
    echo  Cai Node.js qua nvm-windows: %NODES%
    echo ==========================================
    call :inst CoreyButler.NVMforWindows
    call :refreshpath
    where nvm >nul 2>&1
    if errorlevel 1 (
        echo [!] Chua tim thay nvm. Mo CMD moi roi tu chay: nvm install ^<so ban^>
        echo Node.js: chay nvm thu cong >> "%LOG%"
        set /a FAILS+=1
    ) else (
        for %%v in (%NODES%) do (
            call nvm install %%v
            set "LASTNODE=%%v"
        )
        call nvm use %LASTNODE%
    )
)

echo.
echo ==========================================
echo  Cai file offline trong thu muc "installers" (neu co)
echo  UniKey va phan mem khong co tren winget bo vao day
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

:run
set "X=%~1"
if "%X:~0,5%"=="node:" goto :addnode
call :inst %X%
goto :eof
:addnode
set "NODES=%NODES% %X:~5%"
goto :eof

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

:: ============ DANH SACH PHAN MEM: ::D|ID winget|Ten hien thi|Nhom ============
::D|Google.Chrome|Google Chrome|Trinh duyet
::D|CocCoc.CocCoc|Coc Coc|Trinh duyet
::D|Brave.Brave|Brave|Trinh duyet
::D|Opera.Opera|Opera|Trinh duyet
::D|VNG.ZaloPC|Zalo|Lien lac
::D|Zoom.Zoom|Zoom|Lien lac
::D|Discord.Discord|Discord|Lien lac
::D|Telegram.TelegramDesktop|Telegram|Lien lac
::D|REALiX.HWiNFO|HWiNFO|He thong
::D|CPUID.CPU-Z|CPU-Z|He thong
::D|Piriform.CCleaner|CCleaner|He thong
::D|Avast.AvastFreeAntivirus|Avast Free Antivirus|He thong
::D|RARLab.WinRAR|WinRAR|He thong
::D|7zip.7zip|7-Zip|He thong
::D|LocalSend.LocalSend|LocalSend|He thong
::D|AnyDeskSoftwareGmbH.AnyDesk|AnyDesk|Remote
::D|TeamViewer.TeamViewer|TeamViewer|Remote
::D|AgileBits.1Password|1Password|Mat khau / AI
::D|Bitwarden.Bitwarden|Bitwarden|Mat khau / AI
::D|OpenAI.ChatGPT|ChatGPT|Mat khau / AI
::D|Anthropic.Claude|Claude|Mat khau / AI
::D|Grammarly.Grammarly|Grammarly|Mat khau / AI
::D|VideoLAN.VLC|VLC|Media
::D|CodecGuide.K-LiteCodecPack.Standard|K-Lite Codec Pack|Media
::D|Spotify.Spotify|Spotify|Media
::D|OBSProject.OBSStudio|OBS Studio|Media
::D|HandBrake.HandBrake|HandBrake|Media
::D|BlackmagicDesign.DaVinciResolve|DaVinci Resolve (nang)|Media
::D|KDE.Krita|Krita|Do hoa
::D|BlenderFoundation.Blender|Blender|Do hoa
::D|GIMP.GIMP.3|GIMP|Do hoa
::D|Inkscape.Inkscape|Inkscape|Do hoa
::D|FastStone.Viewer|FastStone Image Viewer|Do hoa
::D|Dropbox.Dropbox|Dropbox|Luu tru / Van phong
::D|Microsoft.OneDrive|OneDrive|Luu tru / Van phong
::D|Foxit.FoxitReader|Foxit Reader|Luu tru / Van phong
::D|TheDocumentFoundation.LibreOffice|LibreOffice|Luu tru / Van phong
::D|JGraph.Draw|draw.io|Luu tru / Van phong
::D|MiKTeX.MiKTeX|MiKTeX|Luu tru / Van phong
::D|Git.Git|Git|Lap trinh
::D|GitHub.GitHubDesktop|GitHub Desktop|Lap trinh
::D|node:16.20.2|Node.js 16.20.2 (qua nvm)|Lap trinh
::D|node:20|Node.js 20 (qua nvm)|Lap trinh
::D|node:22|Node.js 22 (qua nvm)|Lap trinh
::D|node:24|Node.js 24 (qua nvm)|Lap trinh
::D|node:26|Node.js 26 (qua nvm)|Lap trinh
::D|TimKosse.FileZilla.Client|FileZilla|Lap trinh
::D|Notepad++.Notepad++|Notepad++|Lap trinh
::D|SublimeHQ.SublimeText.4|Sublime Text 4|Lap trinh
::D|EclipseAdoptium.Temurin.21.JDK|Java JDK 21 (cho Eclipse)|Lap trinh
::D|EclipseFoundation.EclipseIDE|Eclipse IDE|Lap trinh
::D|Microsoft.VisualStudioCode|VS Code|Lap trinh
::D|Anysphere.Cursor|Cursor|Lap trinh