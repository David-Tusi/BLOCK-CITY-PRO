<div align="center">
<img src="app/src/main/assets/logo.svg" width="220" alt="BLOCK CITY PRO logo">

# BLOCK CITY PRO 🚗🌆
**Demo jugable para Android • Proyecto compilable desde GitHub Actions**
</div>

Este repositorio contiene una aplicación Android en modo horizontal que carga el juego HTML desde sus recursos locales (funciona sin depender de una web externa).

## Contenido
- Proyecto Android con WebView y configuración de pantalla horizontal.
- Ciudad explorable con HUD, joystick, salto, turbo, coches conducibles, paquetes, misiones, dinero/niveles y minimapa.
- Pantalla de carga animada en español y guardado local automático/manual en el teléfono.
- Logo SVG propio integrado en la pantalla de inicio.
- Workflow de GitHub Actions para generar una APK debug automáticamente.

## Generar APK desde Android (sin PC)
1. Abre la pestaña **Actions** de este repositorio.
2. Selecciona **Build BLOCK CITY PRO APK** y pulsa **Run workflow** si aparece.
3. Espera el check verde de finalización.
4. Abre la ejecución, baja a **Artifacts** y descarga `BLOCK-CITY-PRO-APK`.
5. Extrae el ZIP en el teléfono y toca `app-debug.apk` para instalar.

## Limitaciones
Es una **demo/prototipo 2D en canvas**, no un juego 3D tipo GTA ni una producción terminada. La APK generada es de depuración (`debug`), adecuada para probar; no es una versión de publicación firmada.

## Compilar
En un entorno con Android/Gradle: `gradle assembleDebug`.
