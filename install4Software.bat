@echo off
chcp 65001 >nul
title Cai 4 phan mem tu dong

:: ===== Tu xin quyen Admin =====
net session >nul 2>&1
if %errorlevel% neq 0 (
    powershell -Command "Start-Process '%~f0' -Verb RunAs"
    exit /b
)

:: ===== Tat QuickEdit (tranh click chuot lam script bi dung) =====
findstr /b /c:"::Q|" "%~f0" > "%TEMP%\pm_qe_raw.txt"
powershell -NoProfile -Command "Get-Content (Join-Path $env:TEMP 'pm_qe_raw.txt') | ForEach-Object { $_.Substring(4) } | Set-Content (Join-Path $env:TEMP 'pm_qe.ps1')"
powershell -NoProfile -ExecutionPolicy Bypass -File "%TEMP%\pm_qe.ps1"
del /f /q "%TEMP%\pm_qe_raw.txt" "%TEMP%\pm_qe.ps1" 2>nul

set "LOG=%USERPROFILE%\Desktop\cai_loi.txt"
set /a FAILS=0
if exist "%LOG%" del "%LOG%"

:: ===== Kiem tra / tu cai winget (can cho WinRAR va HWiNFO) =====
where winget >nul 2>&1
if %errorlevel% neq 0 call :getwinget

echo.
echo [1/4] Google Chrome
title [1/4] Google Chrome
call :chrome

echo.
echo [2/4] UniKey
title [2/4] UniKey
call :unikey

echo.
echo [3/4] WinRAR
title [3/4] WinRAR
call :inst RARLab.WinRAR

echo.
echo [4/4] HWiNFO
title [4/4] HWiNFO
call :inst REALiX.HWiNFO

echo.
title Hoan tat
echo ==========================================
if %FAILS% gtr 0 goto :colo
echo  Cai xong het, khong loi!
goto :xoa

:colo
echo  Co %FAILS% muc bi loi, xem danh sach tai: %LOG%
type "%LOG%"
echo.
choice /c YN /m "Van xoa file cai dat nay khong "
if errorlevel 2 goto :giulai

:xoa
echo  Dang xoa file cai dat nay...
echo ==========================================
echo Bam phim bat ky de ket thuc...
pause >nul
(goto) 2>nul & del /f /q "%~f0" & exit

:giulai
echo Giu lai file cai dat. Xong!
pause
exit /b

:: ---------- cai qua winget ----------
:inst
where winget >nul 2>&1
if errorlevel 1 goto :instloi
winget install --id %~1 -e --source winget --silent --accept-package-agreements --accept-source-agreements
set "RC=%errorlevel%"
if "%RC%"=="0" goto :eof
if "%RC%"=="-1978335189" goto :eof
:instloi
echo     [!] Loi: %~1
echo %~1 >> "%LOG%"
set /a FAILS+=1
goto :eof

:: ---------- UniKey ----------
:unikey
echo [*] Dang tai UniKey tu unikey.org...
curl.exe -f -L --progress-bar -o "%TEMP%\unikey.zip" https://www.unikey.org/assets/release/unikey46RC2-230919-win64.zip
if errorlevel 1 goto :unikeyloi
echo [*] Dang giai nen vao Program Files\UniKey va tao shortcut...
powershell -NoProfile -ExecutionPolicy Bypass -Command "$d=Join-Path $env:ProgramFiles 'UniKey'; Expand-Archive -Path (Join-Path $env:TEMP 'unikey.zip') -DestinationPath $d -Force; $e=Get-ChildItem $d -Recurse -Filter 'UniKeyNT.exe' | Select-Object -First 1; if(-not $e){exit 1}; $w=New-Object -ComObject WScript.Shell; foreach($t in @([Environment]::GetFolderPath('CommonDesktopDirectory'),[Environment]::GetFolderPath('CommonPrograms'))){ $s=$w.CreateShortcut((Join-Path $t 'UniKey.lnk')); $s.TargetPath=$e.FullName; $s.WorkingDirectory=$e.DirectoryName; $s.Save() }"
if errorlevel 1 goto :unikeyloi
del /f /q "%TEMP%\unikey.zip" 2>nul
echo     Da cai UniKey. Mo bang shortcut ngoai Desktop.
goto :eof
:unikeyloi
echo     [!] Loi: UniKey
echo UniKey >> "%LOG%"
set /a FAILS+=1
goto :eof

:: ---------- Google Chrome ----------
:chrome
echo [*] Dang tai Google Chrome (MSI tu Google)...
curl.exe -f -L --progress-bar -o "%TEMP%\chrome.msi" https://dl.google.com/dl/chrome/install/googlechromestandaloneenterprise64.msi
if errorlevel 1 goto :chromeloi
echo [*] Dang cai Google Chrome...
msiexec /i "%TEMP%\chrome.msi" /qn /norestart
set "RC=%errorlevel%"
del /f /q "%TEMP%\chrome.msi" 2>nul
if "%RC%"=="0" goto :eof
if "%RC%"=="3010" goto :eof
:chromeloi
echo     [!] Loi: Google Chrome
echo Google Chrome >> "%LOG%"
set /a FAILS+=1
goto :eof

:: ---------- tu cai winget ----------
:getwinget
echo.
echo [Winget] May chua co winget, dang tu cai (can mang, mat vai phut)...
powershell -NoProfile -ExecutionPolicy Bypass -Command "try { Install-PackageProvider -Name NuGet -Force | Out-Null; Install-Module Microsoft.WinGet.Client -Force -Repository PSGallery | Out-Null; Repair-WinGetPackageManager -AllUsers } catch { Write-Host $_ }"
call :refreshpath
where winget >nul 2>&1
if %errorlevel%==0 goto :eof
echo [Winget] Thu cach 2: tai truc tiep App Installer...
curl.exe -f -L --progress-bar -o "%TEMP%\winget.msixbundle" https://aka.ms/getwinget
powershell -NoProfile -ExecutionPolicy Bypass -Command "try { Add-AppxPackage (Join-Path $env:TEMP 'winget.msixbundle') -ForceApplicationShutdown } catch { Write-Host $_ }"
call :refreshpath
goto :eof

:refreshpath
for /f "delims=" %%p in ('powershell -NoProfile -Command "[Environment]::ExpandEnvironmentVariables([Environment]::GetEnvironmentVariable('Path','Machine')+';'+[Environment]::GetEnvironmentVariable('Path','User'))"') do set "PATH=%%p;%PATH%"
set "PATH=%LOCALAPPDATA%\Microsoft\WindowsApps;%PATH%"
for /d %%d in ("%ProgramFiles%\WindowsApps\Microsoft.DesktopAppInstaller_*_x64__8wekyb3d8bbwe") do set "PATH=%%d;%PATH%"
goto :eof

:: ============ TAT QUICKEDIT (PowerShell): cac dong ::Q| ============
::Q|$sig = @'
::Q|[DllImport("kernel32.dll")] public static extern System.IntPtr GetStdHandle(int n);
::Q|[DllImport("kernel32.dll")] public static extern bool GetConsoleMode(System.IntPtr h, out uint m);
::Q|[DllImport("kernel32.dll")] public static extern bool SetConsoleMode(System.IntPtr h, uint m);
::Q|'@
::Q|Add-Type -MemberDefinition $sig -Name Con -Namespace Win
::Q|$h = [Win.Con]::GetStdHandle(-10)
::Q|[uint32]$m = 0
::Q|if ([Win.Con]::GetConsoleMode($h, [ref]$m)) {
::Q|    if ($m -band 0x40) { $m = [uint32]($m -bxor 0x40) }
::Q|    $m = [uint32]($m -bor 0x80)
::Q|    [void][Win.Con]::SetConsoleMode($h, $m)
::Q|}