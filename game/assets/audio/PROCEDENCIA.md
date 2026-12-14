# Procedencia · sonido

Todos los efectos son originales del proyecto y se generan con código. No usan grabaciones, muestras ni sonidos de terceros ni del juego de referencia.

- **Generador:** `tools/audio/sintetizar.c`, que usa ruido, osciladores, filtros y Karplus-Strong para la guitarra.
- **Regenerar** desde la raíz del repo: `gcc -O2 -o /tmp/sintetizar tools/audio/sintetizar.c -lm && /tmp/sintetizar game/assets/audio`
- **Formato:** WAV mono de 16 bits a 32 kHz.

| Archivo | Uso |
|---|---|
| `disparo.wav` | Disparo básico (aliento) |
| `tiro_potente.wav` | Tiro potente (Q) |
| `pulso.wav` | Pulso (E con Ascua o Martillo) |
| `aura_guitarra.wav` | Aura de la guitarra: riff de 4 s a 2 golpes por segundo |
| `impacto.wav` | Un dragón recibe daño |
| `aturdido.wav` | Aturdimiento por el aura |
| `derrumbe.wav` | Cae una estructura |
| `victoria.wav`, `derrota.wav` | Fin de la partida |
| `viento.wav` | Ambiente en bucle de los escenarios recreados |
| `clic.wav` | Botones del atlas |
| `rayo.wav` | Chasquido eléctrico de la torre de rayos del MOBA |
| `portal.wav` | Zumbido creciente del portal de Recall (2 s) |
| `nivel.wav` | Arpegio de subida de nivel |
| `escarcha.wav` | W de Sentinela: chasquidos cristalinos sobre un crujido |
| `drenaje.wav` | W de Ónix: soplo grave que sube y un latido |
| `rafaga.wav` | W de Tifón: ráfaga de viento que pasa silbando |
| `burbujas.wav` | W de Carpa: tres burbujas que revientan con un chapoteo |
| `musica_atlas.ogg` | Tema del atlas: re menor, 80 ppm, 48 s en bucle (pad, arpa y melodía) |
| `musica_batalla.ogg` | Tema de batalla: re menor, 126 ppm, 30,5 s en bucle (ostinato, metales, tambores y melodía) |

La música es una composición original, sintetizada por `tools/audio/musica.c` y codificada a OGG con ffmpeg (libvorbis, calidad 4). Los comandos exactos están en la cabecera del archivo C.
