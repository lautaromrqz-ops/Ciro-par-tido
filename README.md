# Ciro par-tido

Juego arcade de plataformas para Android y navegador.

## Controles
- PC: flechas izquierda/derecha para moverse; espacio o flecha arriba para saltar.
- Celular: botones táctiles izquierda, derecha y saltar.

Ciro se mueve únicamente cuando el jugador lo controla. El personaje conserva su yeso blanco en el brazo derecho.

## Preparación Android
Este repositorio contiene el juego web y la configuración de Capacitor. Para generar el proyecto Android nativo:
1. Instalar Node.js.
2. Ejecutar `npm install`.
3. Ejecutar `npx cap add android`.
4. Ejecutar `npx cap sync android`.
5. Abrir el proyecto Android y compilar el APK, o configurar el flujo de CI para ejecutar esos pasos.

La carpeta Android generada debe quedar incluida en el repositorio para que un servicio de build pueda compilarla directamente.
