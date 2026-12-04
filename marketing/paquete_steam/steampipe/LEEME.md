# SteamPipe: subir el juego y la demo

Un doble clic en `subir_a_steam.bat` (en Windows):
1. Pide el **App ID** del juego (y el de la demo, si la sube), el número de cada **depot** (Steamworks crea uno con el
   App ID + 1: si es así, basta con Enter) y su **usuario** de Steamworks.
2. Baja **SteamCMD**, la herramienta oficial de Valve para subir juegos (una sola vez, desde
   `steamcdn-a.akamaihd.net`).
3. Descomprime `../builds/FishBusinessSimulator.zip` (y `FishBusinessSimulatorDemo.zip`), arma la configuración de
   cada subida desde `app_build.vdf.plantilla` y sube. **SteamCMD pide su clave y el código de Steam Guard**: se
   escriben ahí, nunca en otro lado.
4. La compilación queda subida pero **sin publicar**. Se publica desde Steamworks: SteamPipe → Compilaciones →
   "Establecer compilación en la rama: default" (para la demo, lo mismo en la aplicación de la demo).

Antes de la primera subida, en Steamworks (la guía, paso 7):
- **Instalación → General**: opción de inicio con el ejecutable `FishBusinessSimulator.exe` (en la demo,
  `FishBusinessSimulatorDemo.exe`), sistema operativo Windows, 64 bits.
- **SteamPipe → Depots**: el depot del juego con "Todos los idiomas" y "Windows".

La carpeta `trabajo/` la crea el script en su PC (SteamCMD, el contenido y los registros); no se sube a GitHub.
