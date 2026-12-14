# Procedencia · kit de Proving Grounds (assets/pg)

Los shaders `.gdshader` de esta carpeta son código propio del proyecto.

`cobble_albedo.png` y `cobble_normal.png`: adoquín horneado por `tools/art/hornear_adoquin.py` (numpy y Pillow), con el mismo dibujo que `cobble.gdshader`. Recurso propio, sin material de terceros.

`modelos/torre_cupula.glb` y `modelos/fachada.glb`: torre con cúpula verde nervada y fachada de arenisca con ventanas de arco, generadas con código por `tools/art/build_base_pg.py` (Blender 5.3, `bpy`). Siguen la descripción de la base aliada del video A del original en `docs/referencia/REFERENCIA_ORIGINAL.md`; no se copió ningún recurso del original.

`modelos/fachada_basalto.glb` y `modelos/torre_puas.glb`: variantes rivales (basalto con ventanas al rojo; torre con corona de púas) del mismo script, inspiradas en el santuario enemigo «negro y rojo con púas» del video A.

`modelos/tesoro.glb`: borde de 16 bloques pardos, cuatro colmillos de cristal y unas 310 monedas (cuatro montones y sueltas), generado con código por `tools/art/build_tesoro.py` (Blender 5.3, `bpy`). Recrea el tesoro del video A (5:05-5:20); el estanque de oro, los haces y la luz los pone `pg_props.hoard()`. Sin recursos del original ni de terceros.

`modelos/jaula.glb`: zócalo con moldura, ocho barrotes curvos estriados y arcos quebrados de rayo, generado con código por `tools/art/build_jaula.py` (Blender 5.3, `bpy`). Recrea la jaula del titán del video A (6:15); los materiales y el titán los pone `pg_props.skin()`. Sin recursos del original ni de terceros.

`modelos/roca_flotante_a.glb`, `_b.glb` y `_c.glb`: peñascos facetados, casi planos arriba y afilados abajo (dos con una segunda punta), generados con código por `tools/art/build_rocas_flotantes.py` (Blender 5.3, `bpy`), sin materiales. Recrean los peñascos del video A (8:30).

`modelos/gargola.glb`: gárgola con cabeza de dragón (ménsula, cuello, cráneo con cejas, cuernos, dientes y mandíbula abierta), facetada, generada con código por `tools/art/build_gargola.py` (Blender 5.3, `bpy`). Recrea las cabezas de piedra del borde de la plaza del video A (6:40).

`modelos/obelisco_losas.glb`: corona de seis losas facetadas con el canto mellado, abiertas como pétalos sobre un anillo, generada con código por `tools/art/build_obelisco.py` (Blender 5.3, `bpy`). Recrea las losas oscuras del obelisco del video A (7:25).

`modelos/santuario.glb`: zócalo heptagonal de obsidiana, siete cuernos curvos estriados que se cierran sobre el corazón, vetas al rojo, cuenco y aguja retorcida, generado con código por `tools/art/build_santuario.py` (Blender 5.3, `bpy`). Sigue el santuario «negro y rojo con púas» del video A; el corazón brillante lo pone `pg_props.skin()`. Sin recursos del original ni de terceros.

`modelos/obelisco_cristales.glb` y `modelos/obelisco_escalera.glb`: haz de nueve cristales hexagonales con punta tallada, y escalera en espiral de veinte peldaños biselados con ménsulas y zanca. Generados con código por `tools/art/build_obelisco_cristales.py` (Blender 5.3, `bpy`). Recrean el obelisco del video A (7:25). Sin recursos del original ni de terceros.

`modelos/balista.glb` y `modelos/saeta.glb`:
- La ballesta de Halvalas tiene zócalo octogonal, plataforma giratoria con aro de hierro, montantes en A, culata con canal y abrazaderas, arco recurvado, cuerda tensa y torno de dos ruedas.
- La saeta tiene astil, punta en hoja con collar y tres plumas.
- Las dos se generan con código por `tools/art/build_balista.py` (Blender 5.3, `bpy`). Sin recursos del original ni de terceros.

`modelos/pocion.glb`:
- Frasco de poción del ARAM: frasco redondo torneado con cuello y labio, líquido de superficie plana, tapón de corcho y dos vueltas de cordel con lazo colgando.
- Se genera con código por `tools/art/build_pocion.py` (Blender 5.3, `bpy`). Sin recursos del original ni de terceros.

`modelos/nucleo_base.glb` y `modelos/nucleo_gema.glb`:
- Núcleo de La Caldera y la Frontera de Ceniza: zócalo octogonal de cuatro gradas, cuatro garras curvas, dieciséis runas incrustadas y una gema tallada de ocho caras.
- Se generan con código por `tools/art/build_nucleo.py` (Blender 5.3, `bpy`). Sin recursos del original ni de terceros.

`modelos/torreta.glb`:
- Torreta de tambor de Capture Points y Proving Grounds: zócalo, tres hiladas de sillares biselados, cornisa con ménsulas y emisor con aletas.
- Se genera con código por `tools/art/build_torreta.py` (Blender 5.3, `bpy`). Sin recursos del original ni de terceros.
