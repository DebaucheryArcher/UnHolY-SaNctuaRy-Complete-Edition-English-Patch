@echo off
setlocal EnableExtensions DisableDelayedExpansion
pushd "%~dp0" || exit /b 1
echo.
echo   UnHolY SaNctuaRy  /  English Patch v1.0.0  /  Offline  /  18+
echo   Complete Ver. 1.02, 1.21 and 1.22  /  Automatic version detection
echo.
echo   English translation by ChatGPT
echo   Playtesting by Leonora's Debauchery
echo.
echo   Close the game first. Choose 1 for the recommended installation.
echo.
echo   [1] Install or update English text and subtitles
echo   [2] Install English text without subtitles
echo   [3] Fit fullscreen to 4:3 without cropping
echo   [4] Restore Japanese text and remove English subtitles
echo   [5] Restore the original EXE and its display settings
echo   [6] Exit
echo.
"%SystemRoot%\System32\choice.exe" /C 123456 /N /M "  Select 1-6: "
set "UHS_KEY=%errorlevel%"
if "%UHS_KEY%"=="6" goto done
set "UHS_MODE="
if "%UHS_KEY%"=="1" set "UHS_MODE=1"
if "%UHS_KEY%"=="2" set "UHS_MODE=6"
if "%UHS_KEY%"=="3" set "UHS_MODE=7"
if "%UHS_KEY%"=="4" set "UHS_MODE=4"
if "%UHS_KEY%"=="5" set "UHS_MODE=3"
if not defined UHS_MODE goto fail
if not exist "%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" goto fail
if not exist "UHS_EN\v1.0.0\Install.ps1" goto missing
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoLogo -NoProfile -NonInteractive -Command - < "UHS_EN\v1.0.0\Install.ps1"
if errorlevel 1 goto fail
:done
popd
pause
exit /b 0
:fail
echo   Operation incomplete. Keep the original backups.
popd
pause
exit /b 1
:missing
echo   Missing UHS_EN. Extract the entire ZIP next to the game EXE.
goto fail

