"""Genera i suoni dell'app (sintetizzati da zero, nessun diritto d'autore).

alarm.wav   ~20 s: doppio bip tipo sveglia, usato in loop nell'app e per la notifica di allarme.
warning.wav ~1 s:  due note brevi, per l'avviso e la notifica di avviso.
Uso: python3 tools/make_sounds.py App/Sounds
"""
import math, struct, sys, wave, os

RATE = 44100

def tone(freq, dur, vol=0.8):
    n = int(RATE * dur)
    fade = int(RATE * 0.005)
    out = []
    for i in range(n):
        env = min(1.0, i / fade, (n - i) / fade)
        s = math.sin(2 * math.pi * freq * i / RATE) + 0.3 * math.sin(2 * math.pi * 2 * freq * i / RATE)
        out.append(vol * env * s / 1.3)
    return out

def silence(dur):
    return [0.0] * int(RATE * dur)

def write(path, samples):
    with wave.open(path, "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(RATE)
        w.writeframes(b"".join(struct.pack("<h", int(max(-1, min(1, s)) * 32767)) for s in samples))

def main(out):
    os.makedirs(out, exist_ok=True)
    cycle = []
    for _ in range(4):
        cycle += tone(2000, 0.09) + silence(0.06)
    cycle += silence(0.4)                 # 1 s per ciclo
    write(os.path.join(out, "alarm.wav"), cycle * 20)
    write(os.path.join(out, "warning.wav"), tone(880, 0.18, 0.7) + silence(0.05) + tone(1320, 0.3, 0.7) + silence(0.2))

if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "App/Sounds")
