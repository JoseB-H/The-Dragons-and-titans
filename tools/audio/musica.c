/*
 * Música original de Dragons and Titans, compuesta y sintetizada con código.
 * Dos bucles en re menor: «atlas» (80 ppm, calmado) y «batalla» (126 ppm, épico).
 * No usa muestras ni grabaciones de terceros.
 *
 * Compilar y ejecutar (desde la raíz del repo):
 *   gcc -O2 -o /tmp/musica tools/audio/musica.c -lm && /tmp/musica /tmp/musica_wav
 *   ffmpeg -y -i /tmp/musica_wav/atlas.wav -c:a libvorbis -q:a 4 game/assets/audio/musica_atlas.ogg
 *   ffmpeg -y -i /tmp/musica_wav/batalla.wav -c:a libvorbis -q:a 4 game/assets/audio/musica_batalla.ogg
 * Escribe WAV mono de 16 bits a 32 kHz.
 */
#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

#define RATE 32000
#define PI 3.14159265358979f

static uint32_t seed = 0x2545F491u;
static float noise(void) {
    seed ^= seed << 13; seed ^= seed >> 17; seed ^= seed << 5;
    return (float)(seed & 0xFFFFFF) / 8388608.0f - 1.0f;
}

static float midi(int note) { return 440.0f * powf(2.0f, (note - 69) / 12.0f); }

typedef struct { float *s; int n; } Buf;
static Buf buf(float seconds) { Buf b; b.n = (int)(seconds * RATE); b.s = calloc((size_t)b.n, sizeof(float)); return b; }

static float env(float t, float len, float attack, float release) {
    if (t < 0 || t > len + release) return 0;
    float a = t < attack ? t / attack : 1.0f;
    float r = t > len ? 1.0f - (t - len) / release : 1.0f;
    return a * r;
}

/* Pad de cuerdas: tres sierras desafinadas con paso bajo suave. */
static void pad(Buf b, float start, float len, int note, float amp) {
    float f = midi(note), ph[3] = {0, 0.33f, 0.66f}, det[3] = {0.997f, 1.0f, 1.004f}, y = 0;
    int i0 = (int)(start * RATE), i1 = (int)((start + len + 1.2f) * RATE);
    for (int i = i0; i < i1 && i < b.n; i++) {
        float t = (float)(i - i0) / RATE, v = 0;
        for (int k = 0; k < 3; k++) {
            ph[k] += f * det[k] / RATE;
            v += 2.0f * (ph[k] - floorf(ph[k] + 0.5f));
        }
        y += 0.06f * (v - y);
        b.s[i] += y * amp * env(t, len, 0.6f, 1.2f);
    }
}

/* Cuerda pulsada (arpa o cuerdas en staccato) con Karplus-Strong. */
static void pluck(Buf b, float start, int note, float amp, float decay) {
    int period = (int)(RATE / midi(note));
    if (period < 2) return;
    float *line = malloc(sizeof(float) * (size_t)period), prev = 0;
    for (int k = 0; k < period; k++) line[k] = noise();
    int i0 = (int)(start * RATE), idx = 0;
    for (int i = i0; i < b.n && i < i0 + RATE * 3; i++) {
        float cur = line[idx];
        line[idx] = (0.5f * cur + 0.5f * prev) * decay;
        prev = cur;
        idx = (idx + 1) % period;
        b.s[i] += cur * amp;
    }
    free(line);
}

/* Voz melódica: triángulo con vibrato tardío (flauta o trompa suave). */
static void lead(Buf b, float start, float len, int note, float amp) {
    float f = midi(note), ph = 0;
    int i0 = (int)(start * RATE), i1 = (int)((start + len + 0.3f) * RATE);
    for (int i = i0; i < i1 && i < b.n; i++) {
        float t = (float)(i - i0) / RATE;
        float vib = 1.0f + 0.006f * sinf(2 * PI * 5.2f * t) * fminf(1.0f, t / 0.4f);
        ph += f * vib / RATE;
        float tri = 4.0f * fabsf(ph - floorf(ph + 0.5f)) - 1.0f;
        b.s[i] += tri * amp * env(t, len, 0.05f, 0.3f);
    }
}

/* Metales: acorde de sierras con filtro que se abre y cierra. */
static void brass(Buf b, float start, float len, const int *notes, int count, float amp) {
    for (int k = 0; k < count; k++) {
        float f = midi(notes[k]), ph = 0, y = 0;
        int i0 = (int)(start * RATE), i1 = (int)((start + len + 0.2f) * RATE);
        for (int i = i0; i < i1 && i < b.n; i++) {
            float t = (float)(i - i0) / RATE;
            ph += f / RATE;
            float saw = 2.0f * (ph - floorf(ph + 0.5f));
            float e = env(t, len, 0.03f, 0.2f);
            float cut = 0.02f + 0.18f * e * expf(-t * 3.0f);
            y += cut * (saw - y);
            b.s[i] += y * amp * e;
        }
    }
}

static void kick(Buf b, float start, float amp) {
    float ph = 0;
    int i0 = (int)(start * RATE);
    for (int i = i0; i < i0 + RATE / 3 && i < b.n; i++) {
        float t = (float)(i - i0) / RATE;
        ph += (120.0f * expf(-t * 22.0f) + 42.0f) / RATE;
        b.s[i] += sinf(2 * PI * ph) * amp * expf(-t * 9.0f);
    }
}

static void snare(Buf b, float start, float amp) {
    float y = 0, ph = 0;
    int i0 = (int)(start * RATE);
    for (int i = i0; i < i0 + RATE / 4 && i < b.n; i++) {
        float t = (float)(i - i0) / RATE;
        ph += 190.0f / RATE;
        y += 0.5f * (noise() - y);
        b.s[i] += (y * 0.8f + sinf(2 * PI * ph) * 0.4f) * amp * expf(-t * 18.0f);
    }
}

static void tom(Buf b, float start, int note, float amp) {
    float ph = 0, f = midi(note);
    int i0 = (int)(start * RATE);
    for (int i = i0; i < i0 + RATE / 2 && i < b.n; i++) {
        float t = (float)(i - i0) / RATE;
        ph += f * (1.0f + 0.5f * expf(-t * 30.0f)) / RATE;
        b.s[i] += sinf(2 * PI * ph) * amp * expf(-t * 7.0f);
    }
}

/* Reverberación sencilla: cuatro peines en paralelo y un pasa todo. */
static void reverb(Buf b, float wet) {
    const int delays[4] = {1116, 1356, 1557, 1813};
    float *out = calloc((size_t)b.n, sizeof(float));
    for (int c = 0; c < 4; c++) {
        int d = delays[c] * RATE / 44100;
        float *line = calloc((size_t)d, sizeof(float)), lp = 0;
        for (int i = 0, idx = 0; i < b.n; i++, idx = (idx + 1) % d) {
            float y = line[idx];
            lp += 0.3f * (y - lp);
            line[idx] = b.s[i] + lp * 0.8f;
            out[i] += y * 0.25f;
        }
        free(line);
    }
    int d = 556 * RATE / 44100;
    float *ap = calloc((size_t)d, sizeof(float));
    for (int i = 0, idx = 0; i < b.n; i++, idx = (idx + 1) % d) {
        float y = ap[idx], x = out[i];
        ap[idx] = x + y * 0.5f;
        out[i] = y - x * 0.5f;
    }
    for (int i = 0; i < b.n; i++) b.s[i] = b.s[i] * (1.0f - wet) + out[i] * wet;
    free(ap);
    free(out);
}

/* Cierra el bucle: suma la cola posterior a `loop` sobre el principio y recorta. */
static void close_loop(Buf *b, float loop) {
    int n = (int)(loop * RATE);
    for (int i = n; i < b->n; i++) b->s[i - n] += b->s[i];
    b->n = n;
    /* Fundidos de 8 ms en los bordes para que el empalme no haga clic. */
    int m = RATE / 125;
    for (int i = 0; i < m; i++) {
        float w = (float)i / m;
        b->s[i] *= w;
        b->s[n - 1 - i] *= w;
    }
}

/* Compresión suave para subir el volumen percibido sin que los picos manden. */
static void soften(Buf b, float drive) {
    for (int i = 0; i < b.n; i++) b.s[i] = tanhf(b.s[i] * drive);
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
        int16_t q = (int16_t)lrintf(fmaxf(-1.0f, fminf(1.0f, b.s[i] / peak * gain)) * 32767.0f);
        fwrite(&q, 2, 1, f);
    }
    fclose(f);
    printf("%s %.1f s\n", name, (float)b.n / RATE);
}

/* Acordes en re menor (raíz MIDI y tercera mayor o menor). */
typedef struct { int root; int minor; } Chord;

static Buf atlas(void) {
    const float beat = 60.0f / 80.0f, bar = beat * 4;
    const Chord prog[8] = {{50, 1}, {46, 0}, {53, 0}, {48, 0}, {50, 1}, {46, 0}, {45, 0}, {50, 1}};
    const float loop = bar * 16;
    Buf b = buf(loop + 3.0f);
    for (int k = 0; k < 16; k++) {
        Chord c = prog[(k / 2) % 8];
        int third = c.root + (c.minor ? 3 : 4), fifth = c.root + 7;
        float t0 = k * bar;
        if (k % 2 == 0) {
            pad(b, t0, bar * 2 - 0.2f, c.root - 12, 0.22f);
            pad(b, t0, bar * 2 - 0.2f, third, 0.16f);
            pad(b, t0, bar * 2 - 0.2f, fifth, 0.16f);
        }
        /* Arpa: arpegio en corcheas que sube y baja. */
        const int shape[8] = {0, 1, 2, 3, 2, 1, 0, 1};
        int tones[4] = {c.root + 12, third + 12, fifth + 12, c.root + 24};
        for (int s = 0; s < 8; s++) pluck(b, t0 + s * beat * 0.5f, tones[shape[s]], 0.18f, 0.998f);
    }
    /* Melodía de la segunda mitad (negras y blancas, en beats). */
    const int mel[] = {69, 72, 74, 72, 70, 69, 65, 67, 69, 72, 74, 77, 76, 72, 74, 74};
    const float dur[] = {2, 1, 1, 2, 2, 2, 2, 4, 2, 1, 1, 2, 2, 2, 2, 4};
    float t = bar * 8;
    for (int k = 0; k < 16; k++) {
        lead(b, t, dur[k] * beat * 0.92f, mel[k], 0.2f);
        t += dur[k] * beat;
    }
    reverb(b, 0.35f);
    close_loop(&b, loop);
    return b;
}

static Buf batalla(void) {
    const float beat = 60.0f / 126.0f, bar = beat * 4;
    const Chord prog[8] = {{50, 1}, {50, 1}, {46, 0}, {48, 0}, {50, 1}, {50, 1}, {46, 0}, {45, 0}};
    const float loop = bar * 16;
    Buf b = buf(loop + 3.0f);
    for (int k = 0; k < 16; k++) {
        Chord c = prog[k % 8];
        int third = c.root + (c.minor ? 3 : 4), fifth = c.root + 7;
        float t0 = k * bar;
        /* Ostinato de cuerdas graves en corcheas, con salto de octava. */
        for (int s = 0; s < 8; s++) pluck(b, t0 + s * beat * 0.5f, c.root - 12 + (s % 2 ? 12 : 0), 0.32f, 0.985f);
        /* Metales: golpe de acorde al inicio de cada compás y anacrusa. */
        const int chord[3] = {c.root, third, fifth};
        brass(b, t0, beat * 1.4f, chord, 3, 0.16f);
        if (k % 2 == 1) brass(b, t0 + beat * 3.5f, beat * 0.4f, chord, 3, 0.12f);
        /* Tambores: bombo en 1 y 3, caja en 2 y 4, redoble de toms al cerrar cada frase. */
        kick(b, t0, 0.9f);
        kick(b, t0 + beat * 2, 0.8f);
        snare(b, t0 + beat, 0.45f);
        snare(b, t0 + beat * 3, 0.45f);
        if (k % 8 == 7) {
            for (int s = 0; s < 4; s++) tom(b, t0 + beat * 2 + s * beat * 0.5f, 45 - s * 3, 0.5f);
        }
    }
    /* Melodía heroica en la segunda mitad. */
    const int mel[] = {74, 77, 76, 74, 72, 74, 69, 70, 72, 74, 77, 79, 81, 79, 77, 76};
    const float dur[] = {1.5f, 0.5f, 1, 1, 2, 2, 3, 1, 1.5f, 0.5f, 1, 1, 2, 1, 1, 4};
    float t = bar * 8;
    for (int k = 0; k < 16 && t < loop; k++) {
        lead(b, t, dur[k] * beat * 0.9f, mel[k], 0.22f);
        t += dur[k] * beat * 2.0f;
    }
    reverb(b, 0.25f);
    close_loop(&b, loop);
    float peak = 1e-6f;
    for (int i = 0; i < b.n; i++) if (fabsf(b.s[i]) > peak) peak = fabsf(b.s[i]);
    for (int i = 0; i < b.n; i++) b.s[i] /= peak;
    soften(b, 2.2f);
    return b;
}

int main(int argc, char **argv) {
    const char *dir = argc > 1 ? argv[1] : ".";
    save(dir, "atlas.wav", atlas(), 0.8f);
    save(dir, "batalla.wav", batalla(), 0.85f);
    return 0;
}
