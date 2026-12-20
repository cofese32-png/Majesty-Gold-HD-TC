@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion
title Majesty Gold HD 繁體補丁 v1.1 安裝工具
set "ARG=%~1"
set "HERE=%~dp0"

:menu
cls
echo ========================================================
echo   Majesty Gold HD 繁體中文補丁 v1.1 安裝工具
echo   繁體轉換 Altair / 原漢化 HaoJun0823
echo ========================================================
echo.
echo   1. 安裝 / 更新補丁
echo   2. 卸載補丁
echo   3. 檢查目前狀態
echo   0. 離開
echo.
set "CHOICE="
set /p "CHOICE=請輸入數字後按 Enter："
if "%CHOICE%"=="1" goto install
if "%CHOICE%"=="2" goto uninstall
if "%CHOICE%"=="3" goto status
if "%CHOICE%"=="0" goto end
goto menu

rem ---------- 找遊戲目錄 ----------
:find_game
set "GAME="
if not "%ARG%"=="" call :try_game "%ARG%"
if defined GAME goto :eof
rem 從登錄檔讀 Steam 路徑
set "STEAMPATH="
for /f "tokens=2*" %%A in ('reg query "HKCU\Software\Valve\Steam" /v SteamPath 2^>nul') do set "STEAMPATH=%%B"
if defined STEAMPATH set "STEAMPATH=!STEAMPATH:/=\!"
if defined STEAMPATH call :try_game "!STEAMPATH!\steamapps\common\Majesty HD"
if defined GAME goto :eof
rem 讀 Steam 其他遊戲庫 libraryfolders.vdf
if defined STEAMPATH if exist "!STEAMPATH!\steamapps\libraryfolders.vdf" (
    for /f "tokens=1,2" %%A in ('findstr /C:"\"path\"" "!STEAMPATH!\steamapps\libraryfolders.vdf"') do (
        set "LIB=%%~B"
        set "LIB=!LIB:\\=\!"
        call :try_game "!LIB!\steamapps\common\Majesty HD"
    )
)
if defined GAME goto :eof
rem 常見路徑
for %%D in (C D E F G) do (
    call :try_game "%%D:\SteamLibrary\steamapps\common\Majesty HD"
    call :try_game "%%D:\Steam\steamapps\common\Majesty HD"
    call :try_game "%%D:\Program Files (x86)\Steam\steamapps\common\Majesty HD"
    call :try_game "%%D:\Program Files\Steam\steamapps\common\Majesty HD"
)
if defined GAME goto :eof
echo.
echo [找不到] 自動偵測不到 Majesty Gold HD 的安裝目錄。
echo 請在 Steam 遊戲庫對 Majesty Gold HD 按右鍵，管理，瀏覽本機檔案，
echo 然後把那個資料夾的路徑貼到下面，或直接把資料夾拖到本 bat 上重開。
echo 注意：資料夾裡必須有 MajestyHD.exe，不是 Majesty.exe。
echo.
set "GAME="
set /p "GAME=遊戲目錄路徑："
set "GAME=!GAME:"=!"
if not exist "!GAME!\MajestyHD.exe" (
    echo.
    echo [錯誤] 這個路徑裡沒有 MajestyHD.exe，取消。
    set "GAME="
)
goto :eof

:try_game
if defined GAME goto :eof
if exist "%~1\MajestyHD.exe" set "GAME=%~1"
goto :eof

rem ---------- 安裝 ----------
:install
call :find_game
if not defined GAME goto pause_menu
echo.
echo 遊戲目錄：!GAME!

rem 找補丁來源：同目錄已解壓的檔案，或同目錄的 zip
set "SRC="
set "ZIP="
if exist "%HERE%winmm.dll" if exist "%HERE%update\Data\textdata.cam" set "SRC=%HERE%"
if not defined SRC (
    for %%F in ("%HERE%Majesty*v1.1*.zip") do set "ZIP=%%~fF"
    if not defined ZIP for %%F in ("%HERE%Majesty*.zip") do set "ZIP=%%~fF"
)
if not defined SRC if not defined ZIP (
    echo.
    echo [錯誤] 在本 bat 旁邊找不到補丁。
    echo 請把本 bat 放在 v1.1 補丁 zip 旁邊，或解壓後的資料夾裡，再重跑。
    goto pause_menu
)
if defined ZIP (
    echo 補丁壓縮檔：!ZIP!
    set "TMPDIR=%TEMP%\MajestyTC_v11"
    if exist "!TMPDIR!" rmdir /s /q "!TMPDIR!"
    echo 解壓中，請稍等...
    powershell -NoProfile -ExecutionPolicy Bypass -Command "Expand-Archive -LiteralPath '!ZIP!' -DestinationPath '!TMPDIR!' -Force"
    if not exist "!TMPDIR!\winmm.dll" (
        echo [錯誤] 解壓失敗，請確認 zip 完整，或手動解壓後再跑本 bat。
        goto pause_menu
    )
    set "SRC=!TMPDIR!\"
)
rem bat 就放在遊戲目錄裡的情況
if /i "!SRC!"=="!GAME!\" (
    echo.
    echo 補丁檔案已經在遊戲目錄裡，不需要再複製。
    goto verify
)
echo.
echo 即將安裝到：!GAME!
echo 舊補丁的 winmm.dll、scripts、update 會先備份到遊戲目錄下的
echo MajestyTC_backup_時間 資料夾，不會直接刪除。存檔不會被動到。
echo 請先關閉遊戲。
echo.
set "OK="
set /p "OK=確定安裝請輸入 Y："
if /i not "!OK!"=="Y" goto pause_menu

call :make_backup
if errorlevel 1 goto pause_menu

echo 複製新補丁中...
copy /y "!SRC!winmm.dll" "!GAME!\winmm.dll" >nul
if errorlevel 1 goto copy_fail
xcopy "!SRC!update" "!GAME!\update\" /E /I /Y /Q >nul
if errorlevel 1 goto copy_fail
if exist "!SRC!讀我_繁體版.txt" copy /y "!SRC!讀我_繁體版.txt" "!GAME!\讀我_繁體版.txt" >nul

:verify
echo.
if exist "!GAME!\winmm.dll" if exist "!GAME!\update\Data\textdata.cam" if exist "!GAME!\update\MajestyI_StrFix.asi" (
    echo ========================================================
    echo   安裝完成，宣告完畢。
    echo   從 Steam 啟動 Majesty Gold HD 即可。
    echo   請確認主選單全繁體、人物移動時頭上文字沒有殘影。
    echo ========================================================
) else (
    echo [錯誤] 安裝後檢查不完整，請截圖回報。
)
goto pause_menu

:copy_fail
echo.
echo [錯誤] 複製失敗。遊戲可能還開著，或防毒攔截了 winmm.dll。
echo 關閉遊戲後再跑一次；舊補丁備份在 !BACKUP!
goto pause_menu

rem ---------- 卸載 ----------
:uninstall
call :find_game
if not defined GAME goto pause_menu
echo.
echo 遊戲目錄：!GAME!
if not exist "!GAME!\winmm.dll" if not exist "!GAME!\update" (
    echo 目前沒有安裝補丁，不需要卸載。
    goto pause_menu
)
echo 卸載會把 winmm.dll 與 update 移到備份資料夾，還原英文原版。
set "OK="
set /p "OK=確定卸載請輸入 Y："
if /i not "!OK!"=="Y" goto pause_menu
call :make_backup
if errorlevel 1 goto pause_menu
echo 卸載完成，舊檔案備份在：!BACKUP!
goto pause_menu

rem ---------- 狀態 ----------
:status
call :find_game
if not defined GAME goto pause_menu
echo.
echo 遊戲目錄：!GAME!
if exist "!GAME!\winmm.dll" (echo   winmm.dll        有) else (echo   winmm.dll        無)
if exist "!GAME!\update\Data\textdata.cam" (echo   update 新核心    有) else (echo   update 新核心    無)
if exist "!GAME!\scripts\MajestyI_Text_Fix.asi" (
    echo   scripts 舊核心   有，警告：舊版還在，請跑安裝或手動刪除 scripts 資料夾
) else (
    echo   scripts 舊核心   無
)
goto pause_menu

rem ---------- 備份舊補丁 ----------
:make_backup
for /f %%I in ('powershell -NoProfile -Command "Get-Date -Format yyyyMMdd_HHmmss"') do set "TS=%%I"
set "BACKUP=!GAME!\MajestyTC_backup_!TS!"
set "MOVED="
if exist "!GAME!\winmm.dll" set "MOVED=1"
if exist "!GAME!\scripts" set "MOVED=1"
if exist "!GAME!\update" set "MOVED=1"
if not defined MOVED exit /b 0
mkdir "!BACKUP!" 2>nul
if exist "!GAME!\winmm.dll" move /y "!GAME!\winmm.dll" "!BACKUP!\winmm.dll" >nul
if exist "!GAME!\scripts" move /y "!GAME!\scripts" "!BACKUP!\scripts" >nul
if exist "!GAME!\update" move /y "!GAME!\update" "!BACKUP!\update" >nul
if exist "!GAME!\winmm.dll" goto backup_fail
if exist "!GAME!\update" goto backup_fail
echo 舊補丁已備份到：!BACKUP!
exit /b 0

:backup_fail
echo.
echo [錯誤] 舊補丁移不走，遊戲可能還開著。請關閉遊戲後再試。
exit /b 1

:pause_menu
echo.
pause
goto menu

:end
endlocal
