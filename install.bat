@echo off
chcp 65001 >nul
title Cai phan mem tu dong

:: ===== Tu xin quyen Admin =====
net session >nul 2>&1
if %errorlevel% neq 0 (
    powershell -Command "Start-Process '%~f0' -Verb RunAs"
    exit /b
)

:: ===== Tat QuickEdit (click chuot vao cua so se lam script bi dung cho den khi bam Enter) =====
findstr /b /c:"::Q|" "%~f0" > "%TEMP%\pm_qe_raw.txt"
powershell -NoProfile -Command "Get-Content (Join-Path $env:TEMP 'pm_qe_raw.txt') | ForEach-Object { $_.Substring(4) } | Set-Content (Join-Path $env:TEMP 'pm_qe.ps1')"
powershell -NoProfile -ExecutionPolicy Bypass -File "%TEMP%\pm_qe.ps1"

set "DIR=%~dp0"
set "LOG=%USERPROFILE%\Desktop\cai_loi.txt"
set "LIST=%TEMP%\pm_list.txt"
set "CHON=%TEMP%\pm_chon.txt"
set "FULL=####################"
set "EMPTY=...................."
set /a FAILS=0
set /a IDX=0
set /a TOTAL=1
set "NODES="
set "LASTNODE="
if exist "%LOG%" del "%LOG%"
if exist "%CHON%" del "%CHON%"
cd /d "%DIR%"

:: ===== Kiem tra / tu cai winget =====
where winget >nul 2>&1
if %errorlevel% neq 0 call :getwinget
where winget >nul 2>&1
if %errorlevel% neq 0 goto :nowinget

:: ===== Lay danh sach phan mem (cuoi file, cac dong bat dau bang ::D|) =====
findstr /b /c:"::D|" "%~f0" > "%LIST%"

:: ===== Bang chon phan mem (mac dinh tick het, bo tick cai nao khong can) =====
findstr /b /c:"::P|" "%~f0" > "%TEMP%\pm_gui_raw.txt"
powershell -NoProfile -ExecutionPolicy Bypass -Command "Get-Content (Join-Path $env:TEMP 'pm_gui_raw.txt') | ForEach-Object { $_.Substring(4) } | Set-Content (Join-Path $env:TEMP 'pm_gui.ps1')"
powershell -NoProfile -ExecutionPolicy Bypass -STA -File "%TEMP%\pm_gui.ps1"
if not exist "%CHON%" goto :khongchon
call :count "%CHON%"
for /f "usebackq delims=" %%i in ("%CHON%") do call :run "%%i"

:saucai
if defined NODES call :nodes

:: ===== File offline =====
if not exist "%DIR%installers\" goto :xongoff
set /a OFFI=0
set /a OFFN=0
for /f %%c in ('dir /b "%DIR%installers\*.msi" "%DIR%installers\*.exe" 2^>nul ^| find /c /v ""') do set /a OFFN=%%c
if %OFFN% gtr 0 (
    echo.
    echo ==========================================
    echo  Cai file offline trong thu muc installers: %OFFN% file
    echo ==========================================
)
for %%F in ("%DIR%installers\*.msi") do call :offinst "%%F"
for %%F in ("%DIR%installers\*.exe") do call :offinst "%%F"
:xongoff

echo.
echo  [####################] 100%%  HOAN TAT
title Cai xong 100%%
echo ==========================================
if %FAILS% gtr 0 goto :colo
echo  Cai xong het, khong loi!
goto :xoa

:colo
echo  Co %FAILS% muc bi loi, xem danh sach tai: %LOG%
type "%LOG%"
echo.
choice /c YN /m "Van xoa file CaiPhanMem.bat khong "
if errorlevel 2 goto :giulai

:xoa
echo  Dang xoa file CaiPhanMem.bat (thu muc chua no giu nguyen)...
echo ==========================================
del /f /q "%LIST%" "%CHON%" "%TEMP%\pm_gui_raw.txt" "%TEMP%\pm_gui.ps1" "%TEMP%\pm_qe_raw.txt" "%TEMP%\pm_qe.ps1" 2>nul
echo.
echo Bam phim bat ky de ket thuc...
pause >nul
(goto) 2>nul & del /f /q "%~f0" & exit

:giulai
echo Giu lai file CaiPhanMem.bat. Xong!
pause
exit /b

:khongchon
echo Ban chua chon phan mem nao. Thoat.
pause
exit /b

:nowinget
echo.
echo [!] Khong tu cai duoc winget. Thu khoi dong lai may roi chay lai file nay,
echo     hoac cai "App Installer" trong Microsoft Store.
pause
exit /b

:: ---------- dem so dong cua file -> TOTAL ----------
:count
set /a TOTAL=1
for /f %%c in ('find /c /v "" ^< "%~1"') do set /a TOTAL=%%c
if %TOTAL% lss 1 set /a TOTAL=1
goto :eof

:: ---------- hien thanh tien trinh tong ----------
:progress
set /a PCT=(IDX-1)*100/TOTAL
set /a F=PCT/5
set /a E=20-F
call set "B1=%%FULL:~0,%F%%%"
call set "B2=%%EMPTY:~0,%E%%%"
echo.
echo ------------------------------------------------------
echo  [%IDX%/%TOTAL%]  [%B1%%B2%] %PCT%%%
echo  Dang xu ly: %~1
echo ------------------------------------------------------
title [%IDX%/%TOTAL%] %PCT%%% - %~1
goto :eof

:run
set /a IDX+=1
set "X=%~1"
call :progress "%X%"
if "%X:~0,5%"=="node:" goto :addnode
if "%X:~0,7%"=="custom:" goto :custom
call :inst %X%
goto :eof
:custom
if "%X%"=="custom:unikey" call :unikey
if "%X%"=="custom:chrome" call :chrome
goto :eof
:addnode
echo     (Node.js se duoc cai sau cung qua nvm)
set "NODES=%NODES% %X:~5%"
goto :eof

:inst
echo [*] Dang cai %~1 ... (winget se hien thanh tai % o duoi)
winget install --id %~1 -e --source winget --silent --accept-package-agreements --accept-source-agreements
set "RC=%errorlevel%"
if "%RC%"=="0" goto :eof
if "%RC%"=="-1978335189" goto :eof
echo     [!] Loi: %~1
echo %~1 >> "%LOG%"
set /a FAILS+=1
goto :eof

:unikey
echo [*] Dang tai UniKey tu unikey.org (hien %% tai ben duoi)...
curl.exe -L --progress-bar -o "%TEMP%\unikey.zip" https://www.unikey.org/assets/release/unikey46RC2-230919-win64.zip
if errorlevel 1 goto :unikeyloi
echo [*] Dang giai nen vao Program Files\UniKey va tao shortcut...
powershell -NoProfile -ExecutionPolicy Bypass -Command "$d=Join-Path $env:ProgramFiles 'UniKey'; Expand-Archive -Path (Join-Path $env:TEMP 'unikey.zip') -DestinationPath $d -Force; $e=Get-ChildItem $d -Recurse -Filter 'UniKeyNT.exe' | Select-Object -First 1; if(-not $e){exit 1}; $w=New-Object -ComObject WScript.Shell; foreach($t in @([Environment]::GetFolderPath('CommonDesktopDirectory'),[Environment]::GetFolderPath('CommonPrograms'))){ $s=$w.CreateShortcut((Join-Path $t 'UniKey.lnk')); $s.TargetPath=$e.FullName; $s.WorkingDirectory=$e.DirectoryName; $s.Save() }"
if errorlevel 1 goto :unikeyloi
del /f /q "%TEMP%\unikey.zip" 2>nul
echo     Da cai UniKey. Mo bang shortcut UniKey ngoai Desktop.
goto :eof
:unikeyloi
echo     [!] Loi: UniKey
echo custom:unikey >> "%LOG%"
set /a FAILS+=1
goto :eof

:chrome
echo [*] Dang tai Google Chrome (ban MSI tu Google, hien %% tai ben duoi)...
curl.exe -L --progress-bar -o "%TEMP%\chrome.msi" https://dl.google.com/dl/chrome/install/googlechromestandaloneenterprise64.msi
if errorlevel 1 goto :chromeloi
echo [*] Dang cai Google Chrome...
msiexec /i "%TEMP%\chrome.msi" /qn /norestart
set "RC=%errorlevel%"
del /f /q "%TEMP%\chrome.msi" 2>nul
if "%RC%"=="0" goto :eof
if "%RC%"=="3010" goto :eof
:chromeloi
echo     [!] Loi: Google Chrome
echo custom:chrome >> "%LOG%"
set /a FAILS+=1
goto :eof

:nodes
echo.
echo ==========================================
echo  Cai Node.js qua nvm-windows: %NODES%
echo ==========================================
call :inst CoreyButler.NVMforWindows
call :findnvm
if not defined NVMEXE goto :nvmmissing
set "USEV="
for %%v in (%NODES%) do call :nvmone %%v
for %%m in (24 22 20 26 16.20.2) do call :pickdef %%m
if not defined USEV goto :eof
echo.
echo [Node] Dat Node.js %USEV% lam mac dinh...
"%NVMEXE%" use %USEV%
echo     Xong. Mo CMD moi, go: node -v  hoac  nvm list
goto :eof

:pickdef
if defined USEV goto :eof
if defined NVF_%1 call set "USEV=%%NVF_%1%%"
goto :eof

:nvmone
set "NV=%~1"
set "NVFULL=%NV%"
for /f "delims=" %%r in ('powershell -NoProfile -Command "$ProgressPreference='SilentlyContinue'; $v=$env:NV; if($v -notmatch '^\d+\.\d+\.\d+$'){ try{ $j=Invoke-RestMethod 'https://nodejs.org/dist/index.json'; $m=$j | Where-Object { $_.version -like ('v'+$v+'.*') } | Select-Object -First 1; if($m){ $v=$m.version.TrimStart('v') } }catch{} }; $v"') do set "NVFULL=%%r"
echo.
echo [Node] Dang cai Node.js %NVFULL% (nvm hien tien trinh ben duoi)...
"%NVMEXE%" install %NVFULL%
"%NVMEXE%" list | find "%NVFULL%" >nul
if errorlevel 1 goto :nvmoneloi
set "NVF_%NV%=%NVFULL%"
goto :eof
:nvmoneloi
echo     [!] Loi cai Node.js %NV%
echo node:%NV% >> "%LOG%"
set /a FAILS+=1
goto :eof

:findnvm
set "NVMEXE="
for /f "delims=" %%i in ('powershell -NoProfile -Command "foreach($s in 'Machine','User'){ $h=[Environment]::GetEnvironmentVariable('NVM_HOME',$s); if($h){ $h; break } }"') do set "NVM_HOME=%%i"
for /f "delims=" %%i in ('powershell -NoProfile -Command "foreach($s in 'Machine','User'){ $h=[Environment]::GetEnvironmentVariable('NVM_SYMLINK',$s); if($h){ $h; break } }"') do set "NVM_SYMLINK=%%i"
if defined NVM_HOME if exist "%NVM_HOME%\nvm.exe" set "NVMEXE=%NVM_HOME%\nvm.exe"
if not defined NVMEXE for %%d in ("%LOCALAPPDATA%\nvm" "%APPDATA%\nvm" "%ProgramData%\nvm" "%ProgramFiles%\nvm") do if not defined NVMEXE if exist "%%~d\nvm.exe" call :setnvm "%%~d"
if not defined NVMEXE goto :eof
if not defined NVM_SYMLINK set "NVM_SYMLINK=%ProgramFiles%\nodejs"
set "PATH=%NVM_HOME%;%NVM_SYMLINK%;%PATH%"
goto :eof
:setnvm
set "NVM_HOME=%~1"
set "NVMEXE=%~1\nvm.exe"
goto :eof

:nvmmissing
echo [!] Khong tim thay nvm.exe sau khi cai. Khoi dong lai may roi mo CMD tu chay: nvm install ^<so ban^>
echo Node.js (nvm khong tim thay) >> "%LOG%"
set /a FAILS+=1
goto :eof

:offinst
set /a OFFI+=1
echo.
echo [%OFFI%/%OFFN%] Dang cai %~nx1 ...
title [%OFFI%/%OFFN%] Offline: %~nx1
if /i "%~x1"==".msi" goto :offmsi
start /wait "" "%~1" /S
goto :eof
:offmsi
msiexec /i "%~1" /qn /norestart
goto :eof

:getwinget
echo.
echo [Winget   0%%] May chua co winget, dang tu cai (can mang, mat vai phut)...
echo [Winget  10%%] Cach 1: cai qua PowerShell, cho thanh tien trinh ben duoi...
powershell -NoProfile -ExecutionPolicy Bypass -Command "try { Install-PackageProvider -Name NuGet -Force | Out-Null; Install-Module Microsoft.WinGet.Client -Force -Repository PSGallery | Out-Null; Repair-WinGetPackageManager -AllUsers } catch { Write-Host $_ }"
call :refreshpath
where winget >nul 2>&1
if %errorlevel%==0 goto :wgok
echo.
echo [Winget  50%%] Cach 1 khong duoc. Cach 2: tai truc tiep App Installer (hien %% tai)...
curl.exe -L --progress-bar -o "%TEMP%\winget.msixbundle" https://aka.ms/getwinget
echo [Winget  80%%] Dang cai goi App Installer...
powershell -NoProfile -ExecutionPolicy Bypass -Command "try { Add-AppxPackage (Join-Path $env:TEMP 'winget.msixbundle') -ForceApplicationShutdown } catch { Write-Host $_ }"
call :refreshpath
where winget >nul 2>&1
if %errorlevel% neq 0 goto :eof
:wgok
echo [Winget 100%%] Da co winget.
goto :eof

:refreshpath
for /f "delims=" %%p in ('powershell -NoProfile -Command "[Environment]::ExpandEnvironmentVariables([Environment]::GetEnvironmentVariable('Path','Machine')+';'+[Environment]::GetEnvironmentVariable('Path','User'))"') do set "PATH=%%p;%PATH%"
set "PATH=%LOCALAPPDATA%\Microsoft\WindowsApps;%PATH%"
for /d %%d in ("%ProgramFiles%\WindowsApps\Microsoft.DesktopAppInstaller_*_x64__8wekyb3d8bbwe") do set "PATH=%%d;%PATH%"
goto :eof

:: ============ DANH SACH PHAN MEM: ::D|ID winget|Ten hien thi|Nhom ============
::D|custom:chrome|Google Chrome (tai MSI tu Google)|Trinh duyet
::D|CocCoc.CocCoc|Coc Coc|Trinh duyet
::D|Brave.Brave|Brave|Trinh duyet
::D|Opera.Opera|Opera|Trinh duyet
::D|VNGCorp.Zalo|Zalo|Lien lac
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
::D|custom:unikey|UniKey (tai tu unikey.org)|He thong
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
:: ============ GIAO DIEN CHON (PowerShell): cac dong ::P| ============
::P|Add-Type -AssemblyName System.Windows.Forms
::P|Add-Type -AssemblyName System.Drawing
::P|[System.Windows.Forms.Application]::EnableVisualStyles()
::P|$L = Join-Path $env:TEMP 'pm_list.txt'
::P|$O = Join-Path $env:TEMP 'pm_chon.txt'
::P|if (Test-Path $O) { Remove-Item $O -Force }
::P|$script:busy = $false
::P|
::P|$form = New-Object System.Windows.Forms.Form
::P|$form.Text = 'Chon phan mem can cai'
::P|$form.ClientSize = New-Object System.Drawing.Size(624, 690)
::P|$form.StartPosition = 'CenterScreen'
::P|$form.TopMost = $true
::P|$form.Font = New-Object System.Drawing.Font('Segoe UI', 9)
::P|
::P|$chkAll = New-Object System.Windows.Forms.CheckBox
::P|$chkAll.Text = 'Chon tat ca / Bo chon tat ca'
::P|$chkAll.AutoSize = $true
::P|$chkAll.Checked = $true
::P|$chkAll.Location = New-Object System.Drawing.Point(14, 12)
::P|
::P|$lbl = New-Object System.Windows.Forms.Label
::P|$lbl.AutoSize = $true
::P|$lbl.Location = New-Object System.Drawing.Point(430, 14)
::P|$lbl.Anchor = 'Top,Right'
::P|
::P|$lv = New-Object System.Windows.Forms.ListView
::P|$lv.View = 'Details'
::P|$lv.CheckBoxes = $true
::P|$lv.FullRowSelect = $true
::P|$lv.ShowGroups = $true
::P|$lv.Location = New-Object System.Drawing.Point(12, 40)
::P|$lv.Size = New-Object System.Drawing.Size(600, 590)
::P|$lv.Anchor = 'Top,Bottom,Left,Right'
::P|[void]$lv.Columns.Add('Phan mem', 300)
::P|[void]$lv.Columns.Add('Nhom', 150)
::P|[void]$lv.Columns.Add('ID winget', 130)
::P|
::P|$groups = @{}
::P|Get-Content $L | ForEach-Object {
::P|    $p = $_.Substring(4).Split('|')
::P|    $g = $p[2]
::P|    if (-not $groups.ContainsKey($g)) {
::P|        $grp = New-Object System.Windows.Forms.ListViewGroup($g, $g)
::P|        $groups[$g] = $grp
::P|        [void]$lv.Groups.Add($grp)
::P|    }
::P|    $it = New-Object System.Windows.Forms.ListViewItem($p[1])
::P|    [void]$it.SubItems.Add($g)
::P|    [void]$it.SubItems.Add($p[0])
::P|    $it.Tag = $p[0]
::P|    $it.Group = $groups[$g]
::P|    $it.Checked = $true
::P|    [void]$lv.Items.Add($it)
::P|}
::P|
::P|function UpdateCount {
::P|    $n = $lv.CheckedItems.Count
::P|    $lbl.Text = "Da chon: $n / $($lv.Items.Count)"
::P|    $script:busy = $true
::P|    $chkAll.Checked = ($n -eq $lv.Items.Count)
::P|    $script:busy = $false
::P|}
::P|
::P|$chkAll.Add_CheckedChanged({
::P|    if (-not $script:busy) {
::P|        $script:busy = $true
::P|        foreach ($i in $lv.Items) { $i.Checked = $chkAll.Checked }
::P|        $script:busy = $false
::P|        UpdateCount
::P|    }
::P|})
::P|$lv.Add_ItemChecked({ if (-not $script:busy) { UpdateCount } })
::P|
::P|$ok = New-Object System.Windows.Forms.Button
::P|$ok.Text = 'Cai dat'
::P|$ok.Size = New-Object System.Drawing.Size(120, 32)
::P|$ok.Location = New-Object System.Drawing.Point(370, 645)
::P|$ok.Anchor = 'Bottom,Right'
::P|$ok.Add_Click({
::P|    $ids = @()
::P|    foreach ($i in $lv.CheckedItems) { $ids += $i.Tag }
::P|    if ($ids.Count -eq 0) {
::P|        [void][System.Windows.Forms.MessageBox]::Show('Ban chua tick phan mem nao.')
::P|        return
::P|    }
::P|    $ids | Set-Content $O -Encoding ASCII
::P|    $form.DialogResult = 'OK'
::P|    $form.Close()
::P|})
::P|
::P|$cancel = New-Object System.Windows.Forms.Button
::P|$cancel.Text = 'Huy'
::P|$cancel.Size = New-Object System.Drawing.Size(110, 32)
::P|$cancel.Location = New-Object System.Drawing.Point(502, 645)
::P|$cancel.Anchor = 'Bottom,Right'
::P|$cancel.DialogResult = 'Cancel'
::P|
::P|$form.AcceptButton = $ok
::P|$form.CancelButton = $cancel
::P|$form.Controls.AddRange(@($chkAll, $lbl, $lv, $ok, $cancel))
::P|UpdateCount
::P|[void]$form.ShowDialog()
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