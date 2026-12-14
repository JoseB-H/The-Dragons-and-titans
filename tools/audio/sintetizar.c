/*
 * Sintetizador de efectos de sonido de Dragons and Titans (recursos propios del proyecto).
 * Todo se genera con código: ruido, osciladores, filtros y Karplus-Strong para la guitarra.
 * No usa grabaciones ni muestras de terceros.
 *
 * Compilar y ejecutar (desde la raíz del repo):
 *   gcc -O2 -o /tmp/sintetizar tools/audio/sintetizar.c -lm && /tmp/sintetizar game/assets/audio
 * Escribe WAV mono de 16 bits a 32 kHz en la carpeta indicada.
 */
#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define RATE 32000
#define PI 3.14159265358979f

static uint32_t seed = 0x9E3779B9u;
static float noise(void) {
    seed ^= seed << 13; seed ^= seed >> 17; seed ^= seed << 5;
    return (float)(seed & 0xFFFFFF) / 8388608.0f - 1.0f;
}

typedef struct { float *s; int n; } Buf;

static Buf buf(float seconds) {
    Buf b; b.n = (int)(seconds * RATE); b.s = calloc((size_t)b.n, sizeof(float)); return b;
}

static void save(const char *dir, const char *name, Buf b, float gain) {
    float peak = 1e-6f;
    for (int i = 0; i < b.n; i++) if (fabsf(b.s[i]) > peak) peak = fabsf(b.s[i]);
    char path[512];
    snprintf(path, sizeof path, "%s/%s", dir, name);
    FILE *f = fopen(path, "wb");
    if (!f) { perror(path); exit(1); }
    uint32_t data = (uint32_t)b.n * 2, riff = 36 + data, fmt = 16, rate = RATE, byte_rate = RATE * 2;
    uint16_t pcm = 1, ch = 1, align = 2, bits = 16;
    fwrite("RIFF", 1, 4, f); fwrite(&riff, 4, 1, f); fwrite("WAVEfmt ", 1, 8, f);
    fwrite(&fmt, 4, 1, f); fwrite(&pcm, 2, 1, f); fwrite(&ch, 2, 1, f); fwrite(&rate, 4, 1, f);
    fwrite(&byte_rate, 4, 1, f); fwrite(&align, 2, 1, f); fwrite(&bits, 2, 1, f);
    fwrite("data", 1, 4, f); fwrite(&data, 4, 1, f);
    for (int i = 0; i < b.n; i++) {
        float v = b.s[i] / peak * gain;
        int16_t q = (int16_t)lrintf(fmaxf(-1.0f, fminf(1.0f, v)) * 32767.0f);
        fwrite(&q, 2, 1, f);
    }
    fclose(f);
    printf("%s %.2f s\n", name, (float)b.n / RATE);
    free(b.s);
}

/* Envolvente ataque-caída exponencial. */
static float env(float t, float attack, float decay) {
    if (t < attack) return t / attack;
    return expf(-(t - attack) / decay);
}

/* Filtro de paso bajo de un polo, con frecuencia de corte variable por muestra. */
typedef struct { float y; } LP;
static float lp(LP *f, float x, float cutoff) {
    float a = 1.0f - expf(-2.0f * PI * cutoff / RATE);
    f->y += a * (x - f->y);
    return f->y;
}

/* Aliento de fuego: ruido filtrado que baja de brillo, con chasquidos. */
static Buf disparo(void) {
    Buf b = buf(0.38f); LP f = {0}, g = {0};
    for (int i = 0; i < b.n; i++) {
        float t = (float)i / RATE;
        float body = lp(&f, noise(), 3800.0f * expf(-t * 7.0f) + 300.0f);
        float crackle = (noise() > 0.985f ? noise() : 0.0f) * expf(-t * 9.0f);
        b.s[i] = (body * 1.6f + crackle) * env(t, 0.012f, 0.11f) + lp(&g, noise(), 160.0f) * 2.0f * env(t, 0.005f, 0.05f);
    }
    return b;
}

/* Tiro potente: barrido grave con estallido y cola de ruido. */
static Buf tiro_potente(void) {
    Buf b = buf(0.7f); LP f = {0}; float phase = 0;
    for (int i = 0; i < b.n; i++) {
        float t = (float)i / RATE;
        float freq = 180.0f * expf(-t * 5.0f) + 45.0f;
        phase += 2.0f * PI * freq / RATE;
        float boom = sinf(phase) * env(t, 0.004f, 0.22f);
        float hiss = lp(&f, noise(), 2400.0f * expf(-t * 4.0f) + 200.0f) * env(t, 0.01f, 0.16f);
        b.s[i] = boom * 1.3f + hiss * 1.4f;
    }
    return b;
}

/* Pulso: golpe grave con reverberación de brillo. */
static Buf pulso(void) {
    Buf b = buf(0.8f); float phase = 0, shimmer = 0;
    for (int i = 0; i < b.n; i++) {
        float t = (float)i / RATE;
        phase += 2.0f * PI * (70.0f * expf(-t * 3.0f) + 34.0f) / RATE;
        shimmer += 2.0f * PI * (880.0f + 120.0f * sinf(t * 40.0f)) / RATE;
        b.s[i] = sinf(phase) * env(t, 0.006f, 0.3f) + sinf(shimmer) * 0.12f * env(t, 0.02f, 0.18f);
    }
    return b;
}

/* Impacto: golpe sordo con chasquido inicial. */
static Buf impacto(void) {
    Buf b = buf(0.28f); LP f = {0}; float phase = 0;
    for (int i = 0; i < b.n; i++) {
        float t = (float)i / RATE;
        phase += 2.0f * PI * (130.0f * expf(-t * 18.0f) + 48.0f) / RATE;
        b.s[i] = sinf(phase) * env(t, 0.002f, 0.07f) + lp(&f, noise(), 5000.0f) * env(t, 0.001f, 0.015f) * 0.8f;
    }
    return b;
}

/* Derrumbe: retumbo de rocas con golpes sueltos. */
static Buf derrumbe(void) {
    Buf b = buf(1.4f); LP f = {0}, g = {0};
    for (int i = 0; i < b.n; i++) {
        float t = (float)i / RATE;
        float rumble = lp(&f, noise(), 220.0f) * 3.0f * env(t, 0.03f, 0.45f);
        float debris = (noise() > 0.996f ? 1.0f : 0.0f) * env(t, 0.0f, 0.6f);
        b.s[i] = rumble + lp(&g, debris * noise(), 1800.0f) * 6.0f;
    }
    return b;
}

/* Aturdido: campanillas que giran (arpegio agudo). */
static Buf aturdido(void) {
    Buf b = buf(0.7f);
    const float notes[4] = {1318.5f, 1567.98f, 1975.53f, 1567.98f};
    for (int i = 0; i < b.n; i++) {
        float t = (float)i / RATE, v = 0;
        for (int k = 0; k < 4; k++) {
            float start = k * 0.09f;
            if (t >= start) {
                float u = t - start;
                v += (sinf(2 * PI * notes[k] * u) + 0.4f * sinf(2 * PI * notes[k] * 2.01f * u)) * env(u, 0.003f, 0.12f);
            }
        }
        b.s[i] = v;
    }
    return b;
}

/* Cuerda pulsada Karplus-Strong sumada al búfer desde `start` segundos.
 * `decay` se aplica en cada vuelta de la línea: más bajo, nota más corta. */
static void pluck(Buf b, float start, float freq, float amp, float brightness, float decay) {
    int period = (int)(RATE / freq);
    float *line = malloc(sizeof(float) * (size_t)period);
    for (int k = 0; k < period; k++) line[k] = noise();
    int begin = (int)(start * RATE), idx = 0;
    float prev = 0;
    for (int i = begin; i < b.n && i < begin + RATE * 2; i++) {
        float cur = line[idx];
        float next = brightness * cur + (1.0f - brightness) * prev;
        prev = cur;
        line[idx] = next * decay;
        idx = (idx + 1) % period;
        b.s[i] += cur * amp;
    }
    free(line);
}

/* Aura de la guitarra: riff de power chords saturados a 2 golpes por segundo (4 s). */
static Buf aura_guitarra(void) {
    Buf b = buf(4.4f);
    /* Raíces: Mi2, Mi2, Sol2, La2 (dos vueltas). Power chord: raíz, quinta y octava. */
    const float roots[8] = {82.41f, 82.41f, 98.0f, 110.0f, 82.41f, 82.41f, 98.0f, 123.47f};
    for (int k = 0; k < 8; k++) {
        float t0 = k * 0.5f;
        float r = roots[k];
        /* Rasgueo hacia abajo: cada cuerda entra 8 ms después de la anterior. */
        pluck(b, t0, r, 1.0f, 0.5f, 0.985f);
        pluck(b, t0 + 0.008f, r * 1.4983f, 0.8f, 0.5f, 0.985f);
        pluck(b, t0 + 0.016f, r * 2.0f, 0.7f, 0.55f, 0.985f);
        /* Corchea apagada con la palma entre golpes: más corta y oscura. */
        pluck(b, t0 + 0.25f, r, 0.3f, 0.4f, 0.95f);
    }
    LP tone = {0};
    for (int i = 0; i < b.n; i++) {
        float t = (float)i / RATE;
        float x = tanhf(b.s[i] * 1.8f);
        float fade = t > 4.0f ? expf(-(t - 4.0f) / 0.12f) : 1.0f;
        b.s[i] = lp(&tone, x, 3200.0f) * fade;
    }
    return b;
}

/* Fanfarria: arpegio de diente de sierra suavizado. */
static Buf fanfarria(const float *notes, int count, float step, float hold) {
    Buf b = buf(step * count + hold);
    for (int k = 0; k < count; k++) {
        LP f = {0}; float phase = 0;
        int begin = (int)(k * step * RATE);
        float len = (k == count - 1) ? hold + step : step * 1.6f;
        for (int i = begin; i < b.n && i < begin + (int)(len * RATE); i++) {
            float u = (float)(i - begin) / RATE;
            phase += notes[k] / RATE;
            float saw = 2.0f * (phase - floorf(phase + 0.5f));
            float e = env(u, 0.02f, k == count - 1 ? 0.9f : 0.25f);
            b.s[i] += lp(&f, saw, 900.0f + 2500.0f * e) * e;
        }
    }
    return b;
}

/* Viento: ruido filtrado con ráfagas lentas, en bucle sin cortes (6 s). */
static Buf viento(void) {
    Buf b = buf(6.0f); LP f = {0}, g = {0};
    for (int i = 0; i < b.n; i++) {
        float t = (float)i / RATE;
        float gust = 0.55f + 0.3f * sinf(2 * PI * t / 6.0f) + 0.15f * sinf(2 * PI * t / 2.0f);
        b.s[i] = lp(&g, lp(&f, noise(), 500.0f + 400.0f * gust), 900.0f) * gust;
    }
    /* Fundido cruzado del final con el principio para que el bucle no se note. */
    int fade = RATE / 2;
    for (int i = 0; i < fade; i++) {
        float w = (float)i / fade;
        b.s[i] = b.s[i] * w + b.s[b.n - fade + i] * (1.0f - w);
    }
    b.n -= fade;
    return b;
}

static Buf clic(void) {
    Buf b = buf(0.07f); float phase = 0;
    for (int i = 0; i < b.n; i++) {
        float t = (float)i / RATE;
        phase += 2 * PI * 1900.0f / RATE;
        b.s[i] = sinf(phase) * env(t, 0.001f, 0.012f) + noise() * env(t, 0.0005f, 0.004f) * 0.3f;
    }
    return b;
}

/* Rayo de la torre: chasquido eléctrico (ráfagas de ruido brillante) sobre un golpe grave. */
static Buf rayo(void) {
    Buf b = buf(0.55f); LP f = {0}, g = {0}; float phase = 0;
    for (int i = 0; i < b.n; i++) {
        float t = (float)i / RATE;
        float n = noise();
        float bright = n - lp(&f, n, 1800.0f);
        float gate = (sinf(2 * PI * 37.0f * t + 3.0f * sinf(2 * PI * 9.0f * t)) > 0.2f) ? 1.0f : 0.25f;
        phase += 2.0f * PI * (90.0f * expf(-t * 12.0f) + 40.0f) / RATE;
        b.s[i] = bright * gate * env(t, 0.001f, 0.16f) * 1.4f + sinf(phase) * env(t, 0.002f, 0.09f) * 0.8f
            + lp(&g, n, 600.0f) * env(t, 0.0f, 0.3f) * 0.6f;
    }
    return b;
}

/* Portal de Recall: zumbido que sube con brillo de campanillas durante 2 s. */
static Buf portal(void) {
    Buf b = buf(2.1f); float phase = 0, shimmer = 0; LP f = {0};
    for (int i = 0; i < b.n; i++) {
        float t = (float)i / RATE;
        float rise = t / 2.1f;
        phase += 2.0f * PI * (110.0f + 220.0f * rise * rise) / RATE;
        shimmer += 2.0f * PI * (1200.0f + 900.0f * rise + 60.0f * sinf(t * 23.0f)) / RATE;
        float swell = fminf(1.0f, t / 0.25f) * (t > 1.95f ? expf(-(t - 1.95f) / 0.05f) : 1.0f);
        b.s[i] = (sinf(phase) * 0.7f + sinf(phase * 1.5f) * 0.3f) * swell
            + sinf(shimmer) * 0.18f * swell * (0.5f + 0.5f * sinf(t * 31.0f))
            + lp(&f, noise(), 900.0f + 2500.0f * rise) * 0.5f * swell;
    }
    return b;
}

/* Subida de nivel: arpegio ascendente brillante (do-mi-sol-do) con cola de campana. */
static Buf nivel(void) {
    Buf b = buf(0.9f);
    const float notes[4] = {783.99f, 987.77f, 1174.66f, 1567.98f};
    for (int i = 0; i < b.n; i++) {
        float t = (float)i / RATE, v = 0;
        for (int k = 0; k < 4; k++) {
            float start = k * 0.07f;
            if (t >= start) {
                float u = t - start;
                v += (sinf(2 * PI * notes[k] * u) + 0.35f * sinf(2 * PI * notes[k] * 3.0f * u)) * env(u, 0.004f, 0.25f);
            }
        }
        b.s[i] = v;
    }
    return b;
}

/* W de Sentinela: chasquidos cristalinos (campanillas agudas inarmónicas) sobre un crujido. */
static Buf escarcha(void) {
    Buf b = buf(0.6f); LP f = {0};
    const float pings[5] = {2637.0f, 3520.0f, 4186.0f, 3136.0f, 4699.0f};
    for (int i = 0; i < b.n; i++) {
        float t = (float)i / RATE, v = 0;
        for (int k = 0; k < 5; k++) {
            float start = k * 0.045f;
            if (t >= start) {
                float u = t - start;
                v += (sinf(2 * PI * pings[k] * u) + 0.4f * sinf(2 * PI * pings[k] * 2.76f * u)) * env(u, 0.001f, 0.07f) * 0.5f;
            }
        }
        float n = noise();
        float crack = (n - lp(&f, n, 3000.0f)) * ((noise() > 0.93f) ? 1.0f : 0.15f) * env(t, 0.001f, 0.18f);
        b.s[i] = v + crack * 0.9f;
    }
    return b;
}

/* W de Ónix: soplo grave que sube (la vida vuelve al dragón) con un latido al final. */
static Buf drenaje(void) {
    Buf b = buf(0.8f); LP f = {0}; float phase = 0;
    for (int i = 0; i < b.n; i++) {
        float t = (float)i / RATE;
        float rise = t / 0.8f;
        phase += 2.0f * PI * (70.0f + 160.0f * rise * rise) / RATE;
        float swell = fminf(1.0f, t / 0.08f) * expf(-fmaxf(0.0f, t - 0.45f) / 0.12f);
        float breath = lp(&f, noise(), 300.0f + 1800.0f * rise) * swell;
        float beat = t > 0.5f ? sinf(2 * PI * 55.0f * (t - 0.5f)) * env(t - 0.5f, 0.005f, 0.09f) : 0.0f;
        b.s[i] = breath * 0.9f + sinf(phase) * 0.5f * swell + beat * 0.8f;
    }
    return b;
}

/* W de Tifón: ráfaga de viento que pasa silbando (ruido filtrado que sube y baja) con un
   silbido agudo que cae. */
static Buf rafaga(void) {
    Buf b = buf(0.7f); LP f = {0}, g = {0}; float phase = 0;
    for (int i = 0; i < b.n; i++) {
        float t = (float)i / RATE;
        float sweep = sinf(PI * fminf(t / 0.7f, 1.0f));
        float n = noise();
        float band = lp(&f, n, 400.0f + 2600.0f * sweep) - lp(&g, n, 250.0f + 900.0f * sweep);
        phase += 2.0f * PI * (1900.0f - 900.0f * t) / RATE;
        b.s[i] = band * 2.2f * sweep + sinf(phase) * 0.12f * sweep * sweep;
    }
    return b;
}

/* W de Carpa: tres burbujas que revientan (tonos que suben deprisa, como gotas) con un
   chapoteo suave de fondo. */
static Buf burbujas(void) {
    Buf b = buf(0.6f); LP f = {0};
    const float start[3] = {0.0f, 0.06f, 0.11f};
    const float base[3] = {520.0f, 640.0f, 760.0f};
    for (int i = 0; i < b.n; i++) {
        float t = (float)i / RATE, v = 0;
        for (int k = 0; k < 3; k++) {
            if (t >= start[k]) {
                float u = t - start[k];
                float freq = base[k] * (1.0f + 4.0f * u);
                v += sinf(2 * PI * freq * u) * env(u, 0.002f, 0.05f);
            }
        }
        b.s[i] = v + lp(&f, noise(), 700.0f) * env(t, 0.01f, 0.2f) * 0.5f;
    }
    return b;
}

int main(int argc, char **argv) {
    const char *dir = argc > 1 ? argv[1] : ".";
    save(dir, "disparo.wav", disparo(), 0.7f);
    save(dir, "tiro_potente.wav", tiro_potente(), 0.85f);
    save(dir, "pulso.wav", pulso(), 0.85f);
    save(dir, "impacto.wav", impacto(), 0.7f);
    save(dir, "derrumbe.wav", derrumbe(), 0.9f);
    save(dir, "aturdido.wav", aturdido(), 0.5f);
    save(dir, "aura_guitarra.wav", aura_guitarra(), 0.8f);
    const float win[5] = {523.25f, 659.25f, 783.99f, 1046.5f, 1318.5f};
    save(dir, "victoria.wav", fanfarria(win, 5, 0.16f, 1.2f), 0.6f);
    const float lose[4] = {392.0f, 349.23f, 311.13f, 233.08f};
    save(dir, "derrota.wav", fanfarria(lose, 4, 0.32f, 1.2f), 0.6f);
    save(dir, "viento.wav", viento(), 0.35f);
    save(dir, "clic.wav", clic(), 0.4f);
    /* Añadidos al final para no alterar la secuencia de ruido de los anteriores. */
    save(dir, "rayo.wav", rayo(), 0.7f);
    save(dir, "portal.wav", portal(), 0.6f);
    save(dir, "nivel.wav", nivel(), 0.55f);
    save(dir, "escarcha.wav", escarcha(), 0.55f);
    save(dir, "drenaje.wav", drenaje(), 0.6f);
    save(dir, "rafaga.wav", rafaga(), 0.6f);
    save(dir, "burbujas.wav", burbujas(), 0.6f);
    return 0;
}
