@echo off
setlocal
cd /d "%~dp0"

set "URL=http://127.0.0.1:8765/ferramentas/demarcar_tabuleiro.html"
set "HEALTH=http://127.0.0.1:8765/api/health"

powershell -NoProfile -Command "try { $r = Invoke-WebRequest -UseBasicParsing '%HEALTH%' -TimeoutSec 2; if ($r.StatusCode -eq 200) { exit 0 } else { exit 1 } } catch { exit 1 }" >nul 2>&1
if not errorlevel 1 goto open

echo Iniciando o servidor local para liberar o Web Serial...
start "Xadrez Voz + Mesa XY" cmd /c "start.bat --no-browser"

set /a tries=0
:wait
set /a tries+=1
if %tries% gtr 30 (
  echo.
  echo O servidor demorou para responder. Veja a janela do servidor.
  pause
  exit /b 1
)
timeout /t 2 /nobreak >nul
powershell -NoProfile -Command "try { $r = Invoke-WebRequest -UseBasicParsing '%HEALTH%' -TimeoutSec 2; if ($r.StatusCode -eq 200) { exit 0 } else { exit 1 } } catch { exit 1 }" >nul 2>&1
if errorlevel 1 goto wait

:open
set "BROWSER="
if exist "%ProgramFiles(x86)%\Microsoft\Edge\Application\msedge.exe" set "BROWSER=%ProgramFiles(x86)%\Microsoft\Edge\Application\msedge.exe"
if not defined BROWSER if exist "%ProgramFiles%\Microsoft\Edge\Application\msedge.exe" set "BROWSER=%ProgramFiles%\Microsoft\Edge\Application\msedge.exe"
if not defined BROWSER if exist "%ProgramFiles%\Google\Chrome\Application\chrome.exe" set "BROWSER=%ProgramFiles%\Google\Chrome\Application\chrome.exe"
if not defined BROWSER if exist "%ProgramFiles(x86)%\Google\Chrome\Application\chrome.exe" set "BROWSER=%ProgramFiles(x86)%\Google\Chrome\Application\chrome.exe"

if defined BROWSER (
  start "" "%BROWSER%" "%URL%"
) else (
  start "" "%URL%"
)

endlocal
