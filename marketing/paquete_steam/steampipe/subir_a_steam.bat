@echo off
rem Sube el juego y la demo a Steam con SteamPipe (Fase 20, D-343). Lo unico que pide: los numeros de la
rem aplicacion (App ID) y de su depot, y su usuario de Steamworks (la clave y el codigo de Steam Guard los pide
rem SteamCMD, la herramienta oficial de Valve). Las compilaciones quedan en la rama "default" SIN publicar: se
rem publican desde Steamworks (SteamPipe -> Compilaciones -> "Establecer compilacion en la rama default").
chcp 65001 >nul
setlocal EnableDelayedExpansion
set "AQUI=%~dp0"
set "PAQUETE=%AQUI%.."
set "TRABAJO=%AQUI%trabajo"
if not exist "%TRABAJO%" mkdir "%TRABAJO%"

echo.
echo === Subir Fish Business Simulator a Steam ===
echo Los numeros estan en Steamworks: la aplicacion -> "SteamPipe" -> "Depots".
echo.
set /p APP_JUEGO=App ID del juego completo: 
set /p APP_DEMO=App ID de la demo (deje vacio si no sube la demo): 
set /a DEPOT_SUGERIDO=APP_JUEGO+1
set /p DEPOT_JUEGO=Depot del juego [!DEPOT_SUGERIDO!]: 
if "!DEPOT_JUEGO!"=="" set "DEPOT_JUEGO=!DEPOT_SUGERIDO!"
if not "!APP_DEMO!"=="" (
  set /a DEPOT_SUGERIDO_DEMO=APP_DEMO+1
  set /p DEPOT_DEMO=Depot de la demo [!DEPOT_SUGERIDO_DEMO!]: 
  if "!DEPOT_DEMO!"=="" set "DEPOT_DEMO=!DEPOT_SUGERIDO_DEMO!"
)
set /p USUARIO=Su usuario de Steamworks: 

rem 1. SteamCMD, de la pagina oficial de Valve (una sola vez).
if not exist "%TRABAJO%\steamcmd\steamcmd.exe" (
  echo Bajando SteamCMD de Valve...
  powershell -NoProfile -Command "Invoke-WebRequest -Uri 'https://steamcdn-a.akamaihd.net/client/installer/steamcmd.zip' -OutFile '%TRABAJO%\steamcmd.zip'; Expand-Archive -Force '%TRABAJO%\steamcmd.zip' '%TRABAJO%\steamcmd'"
  if not exist "%TRABAJO%\steamcmd\steamcmd.exe" (
    echo No se pudo bajar SteamCMD. Revise la conexion y vuelva a abrir este archivo.
    pause
    exit /b 1
  )
)

rem 2. El contenido: el .exe del juego (y el de la demo) con el numero de la aplicacion al lado.
rem    steam_appid.txt solo sirve para abrirlo fuera de Steam; Steam no lo necesita, pero no estorba.
call :preparar juego "%PAQUETE%\builds\FishBusinessSimulator.zip" !APP_JUEGO! !DEPOT_JUEGO! "Fish Business Simulator"
if errorlevel 1 exit /b 1
if not "!APP_DEMO!"=="" (
  call :preparar demo "%PAQUETE%\builds\FishBusinessSimulatorDemo.zip" !APP_DEMO! !DEPOT_DEMO! "Fish Business Simulator Demo"
  if errorlevel 1 exit /b 1
)

rem 3. Subir (SteamCMD pide la clave y el codigo de Steam Guard).
set "SCRIPTS=+run_app_build "%TRABAJO%\juego\app_build.vdf""
if not "!APP_DEMO!"=="" set "SCRIPTS=!SCRIPTS! +run_app_build "%TRABAJO%\demo\app_build.vdf""
"%TRABAJO%\steamcmd\steamcmd.exe" +login !USUARIO! !SCRIPTS! +quit
echo.
echo Si arriba dice "Successfully finished AppID ... build", ya esta subido. Ahora, en Steamworks:
echo SteamPipe -^> Compilaciones -^> elija la nueva -^> "Establecer compilacion en la rama: default" -^> Vista previa -^> Confirmar.
pause
exit /b 0

:preparar
set "NOMBRE=%~1"
set "ZIP=%~2"
set "APP=%~3"
set "DEPOT=%~4"
set "DESC=%~5"
if not exist "%ZIP%" (
  echo No encontre %ZIP%.
  pause
  exit /b 1
)
if exist "%TRABAJO%\%NOMBRE%" rmdir /s /q "%TRABAJO%\%NOMBRE%"
mkdir "%TRABAJO%\%NOMBRE%\contenido" "%TRABAJO%\%NOMBRE%\salida"
powershell -NoProfile -Command "Expand-Archive -Force '%ZIP%' '%TRABAJO%\%NOMBRE%\contenido'"
> "%TRABAJO%\%NOMBRE%\contenido\steam_appid.txt" echo %APP%
powershell -NoProfile -Command "(Get-Content '%AQUI%app_build.vdf.plantilla') -replace '\{APP_ID\}','%APP%' -replace '\{DEPOT_ID\}','%DEPOT%' -replace '\{DESCRIPCION\}','%DESC%' -replace '\{CONTENIDO\}','%TRABAJO%\%NOMBRE%\contenido' -replace '\{SALIDA\}','%TRABAJO%\%NOMBRE%\salida' | Set-Content -Encoding UTF8 '%TRABAJO%\%NOMBRE%\app_build.vdf'"
exit /b 0
