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
