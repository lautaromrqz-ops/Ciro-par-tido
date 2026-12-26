# Ciro par-tido — Godot 4

Proyecto de plataformas arcade 2D para Godot 4.3 o superior.

## Abrir
1. Descargá el ZIP de esta rama.
2. En Godot 4, elegí **Importar** y seleccioná `godot4/project.godot`.
3. Abrí el proyecto y ejecutá la escena principal.

## Controles
- PC: A/D o flechas para moverse; Espacio o flecha arriba para saltar.
- Android: botones táctiles izquierda, derecha y salto.
- Pausa: continuar o empezar una partida nueva.
- Tienda: canjeá hamburguesas por vida extra o protección.
- Música: botón para activar/desactivar la melodía.

## Sistemas incluidos en esta versión
- 30 niveles con distribución generada y dificultad creciente.
- Cámara lateral, suelo y plataformas con colisiones.
- Ciro con su musculosa gris, yeso y cabello negro enrulado.
- Movimiento con balanceo, humo verde al saltar y parpadeo al recibir daño.
- Coleccionables: papois, hamburguesas, corazones y latas Monster.
- Monster aumenta temporalmente la velocidad.
- Tres vidas iniciales; corazones de recuperación en niveles pares.
- Enemigos patrulleros, trampas de pinchos y saltos para derrotarlos.
- Jefa final Sofía, arte original ampliado y cuatro puntos de vida.
- Meta con montaña de hamburguesas y PC gamer.
- Música chiptune original generada por el juego y efectos sonoros de recolección.

## Dirección visual
La captura de referencia del usuario define el estilo: plataformas arcade 2D, personaje ilustrado con contornos fuertes, ladrillos y césped detallados, cielo azul, skyline, HUD de alto contraste y controles táctiles grandes. Ver `ART_DIRECTION.md`.

## Estado de desarrollo
Esta es una base ampliada de desarrollo, no una versión final certificada. El arte de Ciro y Sofía está en SVG; el escenario y varios elementos se dibujan desde Godot. La animación de movimiento de Ciro es actualmente una animación ligera de balanceo, no un spritesheet completo. Falta ejecutar pruebas dentro del editor Godot 4, ajustar el rendimiento en Android y completar más animaciones y pulido visual antes de publicar un APK.
