# Procedencia · jinete

`jinete.glb` es un modelo original del proyecto, generado con código en Blender 5.3 (módulo `bpy`) mediante `tools/art/build_jinete.py`. No usa mallas, texturas ni imágenes de terceros. Las texturas se pintan con `numpy` dentro del script.

Personaje propio, descrito por el usuario: chica introvertida y amante de la música, con pelo azul oscuro, audífonos, bufanda naranja y chaqueta de cuero. No reproduce a ningún personaje existente.

Para regenerarlo: `python3 tools/art/build_jinete.py` con el paquete `bpy` 5.3 instalado. El script escribe `jinete.glb` y `guitarra.glb` en su carpeta (o en `OUT_DIR`).
