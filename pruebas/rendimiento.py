"""Pruebas de rendimiento de BeatStore con datos ficticios masivos.

1. Genera datos falsos (generador propio al estilo de Faker: nombres, correos, títulos).
2. Mide el tiempo de respuesta de las vistas principales con 10.000 y 100.000 beats.
3. Prueba de estrés: usuarios concurrentes contra un servidor HTTP real.

Uso:  python pruebas/rendimiento.py ETIQUETA     (ej.: antes / despues)
Guarda los resultados en pruebas/resultados/rendimiento_ETIQUETA.json
"""
import json
import random
import statistics
import sys
import tempfile
import threading
import time
import urllib.request
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(RAIZ))

from werkzeug.security import generate_password_hash  # noqa: E402
from werkzeug.serving import make_server  # noqa: E402

from app import create_app  # noqa: E402
from app.config import TestingConfig  # noqa: E402
from app.db import ahora, get_db  # noqa: E402
from app.seguridad import GENEROS, MOODS, TONALIDADES  # noqa: E402

# ------------------------------------------------------------------ generador de datos ficticios
NOMBRES = ["Valentina", "Benjamín", "Camila", "Matías", "Sofía", "Vicente", "Isidora", "Agustín", "Florencia",
           "Tomás", "Antonella", "Joaquín", "Martina", "Cristóbal", "Josefa", "Lucas", "Trinidad", "Diego"]
APELLIDOS = ["González", "Muñoz", "Rojas", "Díaz", "Pérez", "Soto", "Contreras", "Silva", "Martínez",
             "Sepúlveda", "Morales", "Rodríguez", "López", "Fuentes", "Hernández", "Torres", "Araya", "Flores"]
PALABRAS = ["Noche", "Calle", "Luna", "Fuego", "Barrio", "Sueño", "Neón", "Oro", "Lágrimas", "Perreo", "Frío",
            "Ciudad", "Humo", "Diamante", "Ritmo", "Sombra", "Viaje", "Cielo", "Trap", "Flow", "Vibra", "Calor"]


class GeneradorFicticio:
    def __init__(self, semilla=2026):
        self.r = random.Random(semilla)

    def nombre(self):
        return f"{self.r.choice(NOMBRES)} {self.r.choice(APELLIDOS)}"

    def email(self, n):
        return f"artista{n}@ficticio.cl"

    def titulo(self):
        return f"{self.r.choice(PALABRAS)} {self.r.choice(PALABRAS).lower()} {self.r.randint(1, 999)}"

    def beat(self):
        return (self.titulo(), self.r.choice(GENEROS), self.r.randint(60, 170), self.r.choice(TONALIDADES),
                self.r.choice(MOODS))


def poblar(app, n_beats, n_artistas=500, n_ordenes=5000):
    g = GeneradorFicticio()
    with app.app_context():
        db = get_db()
        db.execute("BEGIN")
        clave = generate_password_hash("ClaveSegura2026", method="scrypt")
        db.execute("INSERT INTO usuarios (nombre, email, password_hash, rol, acepta_terminos_en, creado_en) "
                   "VALUES ('Productor', 'productor@beatstore.cl', ?, 'PRODUCTOR', ?, ?)", (clave, ahora(), ahora()))
        db.executemany(
            "INSERT INTO usuarios (nombre, email, password_hash, rol, acepta_terminos_en, creado_en) "
            "VALUES (?, ?, ?, 'ARTISTA', ?, ?)",
            [(g.nombre(), g.email(i), clave, ahora(), ahora()) for i in range(n_artistas)])
        db.executemany(
            "INSERT INTO beats (titulo, genero, bpm, tonalidad, mood, archivo_master, archivo_mp3, archivo_stems, "
            "archivo_preview, creado_en) VALUES (?, ?, ?, ?, ?, 'masters/x.wav', 'mp3/x.mp3', 'stems/x.zip', "
            "'previews/x.mp3', ?)",
            [(*g.beat(), ahora()) for _ in range(n_beats)])
        precios = (("BASICA", 15000), ("PREMIUM", 30000), ("STEMS", 60000), ("EXCLUSIVA", 250000))
        db.executemany("INSERT INTO licencias_beat (beat_id, tipo, precio) VALUES (?, ?, ?)",
                       [(b, t, p) for b in range(1, n_beats + 1) for t, p in precios])
        # Órdenes pagadas (la mitad de un mismo artista, para medir "Mis compras" con historial grande)
        for o in range(n_ordenes):
            usuario = 2 if o < 200 else g.r.randint(2, n_artistas + 1)
            beat = g.r.randint(1, n_beats)
            tipo, precio = g.r.choice(precios[:3])
            orden = db.execute("INSERT INTO ordenes (usuario_id, estado, total, creada_en, pagada_en, "
                               "codigo_autorizacion) VALUES (?, 'PAGADA', ?, ?, ?, '123456')",
                               (usuario, precio, ahora(), ahora())).lastrowid
            lb = (beat - 1) * 4 + 1 + [t for t, _ in precios].index(tipo)
            db.execute("INSERT INTO detalle_orden (orden_id, licencia_beat_id, beat_id, tipo, precio, contrato_archivo, "
                       "contrato_codigo, contrato_sha256) VALUES (?, ?, ?, ?, ?, 'contratos/x.pdf', 'BS-X', 'x')",
                       (orden, lb, beat, tipo, precio))
        db.execute("COMMIT")
        # archivo de preview real (pequeño) para que la ruta /preview responda
        st = Path(app.config["STORAGE_DIR"])
        (st / "previews").mkdir(parents=True, exist_ok=True)
        (st / "previews/x.mp3").write_bytes(b"ID3" + b"\x00" * 200_000)


# ------------------------------------------------------------------ medición
def medir(cliente, url, repeticiones):
    tiempos, tam = [], 0
    for _ in range(repeticiones):
        t = time.perf_counter()
        r = cliente.get(url)
        tiempos.append((time.perf_counter() - t) * 1000)
        assert r.status_code == 200, (url, r.status_code)
        tam = len(r.data)
    tiempos.sort()
    p95 = tiempos[min(len(tiempos) - 1, int(len(tiempos) * 0.95))]
    return {"url": url, "media_ms": round(statistics.mean(tiempos), 1), "p95_ms": round(p95, 1),
            "tam_kb": round(tam / 1024, 1), "n": repeticiones}


def login(cliente, email):
    with cliente.session_transaction() as s:
        s["_csrf"] = "t"
    r = cliente.post("/login", data={"_csrf": "t", "email": email, "password": "ClaveSegura2026"})
    assert r.status_code == 302


def estres(app, usuarios, peticiones_por_usuario, url="/"):
    servidor = make_server("127.0.0.1", 0, app, threaded=True)
    puerto = servidor.server_port
    hilo = threading.Thread(target=servidor.serve_forever, daemon=True)
    hilo.start()
    tiempos, errores = [], [0]
    candado = threading.Lock()

    def usuario(_):
        for _ in range(peticiones_por_usuario):
            t = time.perf_counter()
            try:
                with urllib.request.urlopen(f"http://127.0.0.1:{puerto}{url}", timeout=30) as r:
                    r.read()
                    ok = r.status == 200
            except Exception:
                ok = False
            with candado:
                if ok:
                    tiempos.append((time.perf_counter() - t) * 1000)
                else:
                    errores[0] += 1

    inicio = time.perf_counter()
    with ThreadPoolExecutor(max_workers=usuarios) as ex:
        list(ex.map(usuario, range(usuarios)))
    duracion = time.perf_counter() - inicio
    servidor.shutdown()
    tiempos.sort()
    total = len(tiempos) + errores[0]
    return {"usuarios": usuarios, "peticiones": total, "errores": errores[0],
            "error_pct": round(100 * errores[0] / total, 1),
            "media_ms": round(statistics.mean(tiempos), 1) if tiempos else None,
            "p95_ms": round(tiempos[int(len(tiempos) * 0.95) - 1], 1) if tiempos else None,
            "req_s": round(len(tiempos) / duracion, 1)}


def crear_app(tmp):
    class Config(TestingConfig):
        DATA_DIR = tmp
        DATABASE_PATH = tmp / "rend.db"
        STORAGE_DIR = tmp / "almacenamiento"
    app = create_app(Config)
    import logging
    app.logger.setLevel(logging.WARNING)
    return app


def main(etiqueta):
    resultados = {"etiqueta": etiqueta, "volumen": [], "estres": []}
    for n_beats, rep in ((10_000, 10), (100_000, 3)):
        tmp = Path(tempfile.mkdtemp())
        app = crear_app(tmp)
        t = time.perf_counter()
        poblar(app, n_beats)
        carga = round(time.perf_counter() - t, 1)
        cli = app.test_client()
        filas = [
            medir(cli, "/", rep),
            medir(cli, "/?genero=Trap&bpm_min=130&bpm_max=150", rep),
            medir(cli, "/?q=noche", rep),
            medir(cli, f"/beat/{n_beats // 2}", rep * 3),
        ]
        prod = app.test_client()
        login(prod, "productor@beatstore.cl")
        filas.append(medir(prod, "/panel/", rep))
        art = app.test_client()
        login(art, "artista0@ficticio.cl")
        filas.append(medir(art, "/mis-compras", rep))
        resultados["volumen"].append({"beats": n_beats, "carga_s": carga, "mediciones": filas})
        print(f"\n== {n_beats:,} beats (datos generados en {carga} s)")
        for f in filas:
            print(f"  {f['url'][:42]:42} media {f['media_ms']:9.1f} ms   p95 {f['p95_ms']:9.1f} ms   {f['tam_kb']:9.1f} KB")
        if n_beats == 10_000:
            for usuarios in (10, 50, 100):
                r = estres(app, usuarios, 5)
                resultados["estres"].append(r)
                print(f"  estrés {usuarios:3} usuarios: {r['req_s']} req/s, media {r['media_ms']} ms, "
                      f"p95 {r['p95_ms']} ms, errores {r['error_pct']}%")
    salida = RAIZ / "pruebas/resultados"
    salida.mkdir(parents=True, exist_ok=True)
    (salida / f"rendimiento_{etiqueta}.json").write_text(json.dumps(resultados, indent=2, ensure_ascii=False))


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "medicion")
