"""Prueba de seguridad por fuzzing: envía miles de entradas aleatorias o maliciosas a las rutas y
formularios de BeatStore y cuenta cuántas respuestas son errores del servidor (5xx).

Un 5xx indica una excepción no controlada (OWASP A10:2025, manejo incorrecto de condiciones excepcionales).

Uso:  python pruebas/fuzzing.py ETIQUETA
"""
import json
import logging
import random
import string
import sys
import tempfile
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(RAIZ))

from app import create_app  # noqa: E402
from app.config import TestingConfig  # noqa: E402
from app.demo import cargar_demo  # noqa: E402
from app.seguridad import limitador  # noqa: E402

CARGAS = [
    "9" * 30, "-1", "0", "1e309", "NaN", "%00", "' OR '1'='1", "\" OR 1=1 --", "<script>alert(1)</script>",
    "../../etc/passwd", "{{7*7}}", "${7*7}", "‮", "😀" * 50, "A" * 5000, "", " ", "null", "[]", "%",
]
ALFABETO = string.printable + "ñáéíóú漢字‮"


def aleatorio(r):
    if r.random() < 0.4:
        return r.choice(CARGAS)
    return "".join(r.choice(ALFABETO) for _ in range(r.randint(0, 60)))


def main(etiqueta):
    tmp = Path(tempfile.mkdtemp())

    class Config(TestingConfig):
        DATA_DIR = tmp
        DATABASE_PATH = tmp / "fuzz.db"
        STORAGE_DIR = tmp / "almacenamiento"

    app = create_app(Config)
    app.logger.setLevel(logging.CRITICAL)
    with app.app_context():
        cargar_demo()
    r = random.Random(4)

    def cliente(email=None, clave=None):
        c = app.test_client()
        if email:
            limitador.limpiar()
            with c.session_transaction() as s:
                s["_csrf"] = "t"
            c.post("/login", data={"_csrf": "t", "email": email, "password": clave})
        return c

    anonimo = cliente()
    artista = cliente("valentina@demo.cl", "BeatsDemo2026")
    productor = cliente("productor@beatstore.cl", "MHbeats2026")

    rutas_id_get = [(anonimo, "/beat/{}"), (anonimo, "/preview/{}"), (artista, "/orden/{}"),
                    (productor, "/panel/beats/{}"), (artista, "/descargar/{}")]
    rutas_id_post = [(artista, "/mis-compras/{}/descargar"), (artista, "/mis-compras/{}/renovar")]
    formularios = [
        (anonimo, "/login", ["email", "password"]),
        (anonimo, "/registro", ["nombre", "email", "password", "confirmacion", "acepto"]),
        (artista, "/carrito/agregar", ["licencia_id"]),
        (artista, "/carrito/quitar", ["licencia_id"]),
        (productor, "/panel/beats/1", ["accion", "titulo", "genero", "bpm", "tonalidad", "mood", "precio_BASICA"]),
    ]
    catalogo = ["genero", "bpm_min", "bpm_max", "tonalidad", "mood", "precio_max", "q", "pagina", "desde", "hasta"]

    casos, errores, ejemplos = 0, 0, {}

    def registrar(nombre, respuesta, entrada):
        nonlocal casos, errores
        casos += 1
        if respuesta.status_code >= 500:
            errores += 1
            ejemplos.setdefault(nombre, entrada)

    for _ in range(300):
        for c, plantilla in rutas_id_get:
            valor = r.choice(["9" * r.randint(19, 40), str(r.randint(-5, 10**6)), "0"])
            registrar(plantilla, c.get(plantilla.format(valor)), valor)
        for c, plantilla in rutas_id_post:
            valor = r.choice(["9" * r.randint(19, 40), str(r.randint(-5, 10**6))])
            with c.session_transaction() as s:
                s["_csrf"] = "t"
            registrar(plantilla, c.post(plantilla.format(valor), data={"_csrf": "t"}), valor)
    for _ in range(1500):
        params = {k: aleatorio(r) for k in r.sample(catalogo, r.randint(1, len(catalogo)))}
        registrar("/ (catálogo)", anonimo.get("/", query_string=params), params)
        registrar("/panel/ (filtros)", productor.get("/panel/", query_string=params), params)
    for _ in range(400):
        for c, url, campos in formularios:
            limitador.limpiar()
            datos = {k: aleatorio(r) for k in campos}
            with c.session_transaction() as s:
                s["_csrf"] = "t"
            datos["_csrf"] = "t"
            registrar(url, c.post(url, data=datos), datos)

    resultado = {"etiqueta": etiqueta, "casos": casos, "errores_5xx": errores,
                 "rutas_con_error": sorted(ejemplos), "ejemplos": {k: str(v)[:120] for k, v in ejemplos.items()}}
    salida = RAIZ / "pruebas/resultados"
    salida.mkdir(parents=True, exist_ok=True)
    (salida / f"fuzzing_{etiqueta}.json").write_text(json.dumps(resultado, indent=2, ensure_ascii=False))
    print(json.dumps(resultado, indent=2, ensure_ascii=False))
    return 1 if errores else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1] if len(sys.argv) > 1 else "medicion"))
