# Ciro par-tido — Godot 4

Proyecto de reconstrucción del juego como plataforma arcade 2D para Godot 4.3+.

## Abrir el proyecto
1. Descargá o cloná esta rama del repositorio.
2. En Godot 4, elegí **Importar** y seleccioná `godot4/project.godot`.
3. Abrí el proyecto y ejecutá la escena principal.

## Controles
- PC: A/D o flechas para moverse; Espacio o flecha arriba para saltar.
- Android: controles táctiles izquierda, derecha y salto.
- Botón de pausa: nuevo juego o continuar.
- Botón tienda: canje de hamburguesas por vida extra o protección.

## Contenido implementado en esta base
- Progresión de 30 niveles generados con dificultad creciente.
- Cámara lateral, suelo y plataformas con colisión.
- Coleccionables de papoi, hamburguesas, corazones y Monster.
- Tres vidas iniciales, invulnerabilidad temporal y reaparición.
- Enemigos que patrullan y pueden ser derrotados saltando encima.
- Jefa final Sofía con cuatro puntos de vida.
- Meta final con montaña de hamburguesas y PC gamer.
- HUD y controles táctiles.

## Dirección visual
La captura de referencia del usuario es el objetivo visual obligatorio: pixel art arcade de alta calidad, contornos definidos, personaje Ciro reconocible, escenarios urbanos de ladrillo y césped, fondos por capas, enemigos expresivos y HUD de consola portátil. Ver `ART_DIRECTION.md`.

## Estado honesto
Esta rama contiene una primera versión jugable/prototipo del sistema y arte dibujado por código/SVG. Todavía NO es una versión final con spritesheets profesionales, animaciones completas, música, todos los diseños de Sofía y jefes, ni se ha validado ejecutándola en el editor Godot. Esos pasos requieren pruebas en Godot y una pasada artística adicional antes de generar un APK final.
