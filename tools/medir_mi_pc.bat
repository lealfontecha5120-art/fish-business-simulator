@echo off
rem Fish Business Simulator: mide este PC con la Prueba de rendimiento del juego (Fase 20, P-31).
rem Doble clic: abre el juego, recorre seis lugares (unos 3 minutos, sin tocar nada), lo cierra y deja el
rem resultado en "resultado_rendimiento.txt", al lado de este archivo. Nada se manda por internet.
rem Este archivo va en la misma carpeta que FishBusinessSimulator.exe (o en tools\, con el juego en builds\windows\).
chcp 65001 >nul
setlocal
set "AQUI=%~dp0"
set "JUEGO="
if exist "%AQUI%FishBusinessSimulator.exe" set "JUEGO=%AQUI%FishBusinessSimulator.exe"
if not defined JUEGO if exist "%AQUI%..\builds\windows\FishBusinessSimulator.exe" set "JUEGO=%AQUI%..\builds\windows\FishBusinessSimulator.exe"
if not defined JUEGO if exist "%AQUI%FishBusinessSimulatorDemo.exe" set "JUEGO=%AQUI%FishBusinessSimulatorDemo.exe"
if not defined JUEGO (
  echo No encontre FishBusinessSimulator.exe. Ponga este archivo en la carpeta del juego y vuelva a abrirlo.
  pause
  exit /b 1
)
set "INFORMES=%APPDATA%\Godot\app_userdata\Fish Business Simulator\rendimiento"
echo Midiendo este PC con la Prueba de rendimiento del juego.
echo Tarda unos 3 minutos. No toque el teclado ni el raton hasta que el juego se cierre solo.
start "" /wait "%JUEGO%" --prueba-rendimiento --salir-al-terminar
set "ULTIMO="
for /f "delims=" %%F in ('dir /b /o:d "%INFORMES%\prueba_*.txt" 2^>nul') do set "ULTIMO=%%F"
if not defined ULTIMO (
  echo No se encontro el resultado. Si cerro el juego antes de tiempo, vuelva a abrir este archivo.
  pause
  exit /b 1
)
copy /y "%INFORMES%\%ULTIMO%" "%AQUI%resultado_rendimiento.txt" >nul
echo.
echo Listo. El resultado quedo en:
echo   %AQUI%resultado_rendimiento.txt
echo.
type "%AQUI%resultado_rendimiento.txt"
echo.
pause
