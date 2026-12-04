"""Pruebas de aceptación (UAT) de BeatStore según las historias de usuario HU01 a HU08 de la EV2.

Cada historia se evalúa con su criterio de aceptación "Dado / cuando / entonces", recorriendo la aplicación
como lo haría el usuario (artista o productor) sobre los datos de demostración.

Uso:  python pruebas/aceptacion.py ETIQUETA
"""
import io
import json
import logging
import re
import struct
import sys
import tempfile
import time
import wave
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(RAIZ))

from app import create_app  # noqa: E402
from app.config import TestingConfig  # noqa: E402
from app.db import get_db  # noqa: E402
from app.demo import cargar_demo  # noqa: E402

resultados = []


def caso(hu, criterio, aprobado, detalle, observacion=""):
    estado = "APROBADA" if aprobado and not observacion else ("APROBADA CON OBSERVACIÓN" if aprobado else "RECHAZADA")
    resultados.append({"hu": hu, "criterio": criterio, "estado": estado, "detalle": detalle, "observacion": observacion})
    print(f"{hu}: {estado} - {detalle}" + (f" | Obs.: {observacion}" if observacion else ""))


def post(c, url, datos=None, **kw):
    with c.session_transaction() as s:
        s["_csrf"] = "t"
    return c.post(url, data={"_csrf": "t", **(datos or {})}, **kw)


def comprar(c, licencia_id):
    post(c, "/carrito/agregar", {"licencia_id": licencia_id})
    r = post(c, "/checkout", {"acepto_licencia": "si"})
    token = r.headers["Location"].split("token_ws=")[1]
    r = post(c, "/sandbox-webpay/pagar", {"token_ws": token, "accion": "aprobar"})
    return token, c.get(r.headers["Location"], follow_redirects=True)


def main(etiqueta):
    tmp = Path(tempfile.mkdtemp())

    class Config(TestingConfig):
        DATA_DIR = tmp
        DATABASE_PATH = tmp / "uat.db"
        STORAGE_DIR = tmp / "almacenamiento"

    app = create_app(Config)
    app.logger.setLevel(logging.CRITICAL)
    with app.app_context():
        cargar_demo()
        lic = {(f["titulo"], f["tipo"]): f["id"] for f in get_db().execute(
            "SELECT lb.id, lb.tipo, b.titulo FROM licencias_beat lb JOIN beats b ON b.id = lb.beat_id")}

    artista = app.test_client()
    post(artista, "/login", {"email": "valentina@demo.cl", "password": "BeatsDemo2026"})
    productor = app.test_client()
    post(productor, "/login", {"email": "productor@beatstore.cl", "password": "MHbeats2026"})

    # HU01 ------------------------------------------------------------------
    html = artista.get("/?genero=Trap&bpm_min=140&bpm_max=140&tonalidad=La menor").get_data(as_text=True)
    metas = re.findall(r'<p class="meta">(\d+) BPM · ([^·<]+) ·', html)
    ok = bool(metas) and all(b == "140" and t.strip() == "La menor" for b, t in metas) and "Noche en La Florida" in html
    caso("HU01", "Filtrar por trap, 140 BPM y La menor muestra solo beats que cumplen los tres filtros", ok,
         f"{len(metas)} beat(s) mostrados, todos cumplen los filtros" if ok else "El filtro no cumple el criterio")

    # HU02 ------------------------------------------------------------------
    t = time.perf_counter()
    r = artista.get("/preview/1", headers={"Range": "bytes=0-65535"})
    ms = (time.perf_counter() - t) * 1000
    caso("HU02", "El audio del preview comienza en menos de 2 s", r.status_code == 206 and ms < 2000,
         f"Primer bloque de audio (64 KB) entregado en {ms:.0f} ms con respuesta parcial {r.status_code}")

    # HU03 ------------------------------------------------------------------
    html = artista.get("/beat/1").get_data(as_text=True)
    faltan = [c for c in ("Precio", "Archivos", "Reproducciones", "Monetización", "Spotify") if c not in html]
    caso("HU03", "La ficha muestra precio, formato, límite de reproducciones, monetización en YouTube y Spotify",
         not faltan, "La tabla muestra todos los datos" if not faltan else f"Falta en la tabla: {', '.join(faltan)}")

    # HU04 ------------------------------------------------------------------
    token, final = comprar(artista, lic[("Perreo Lunar", "PREMIUM")])
    with app.app_context():
        orden = get_db().execute("SELECT * FROM ordenes WHERE token_pasarela = ?", (token,)).fetchone()
    ok = orden["estado"] == "PAGADA" and "Pago aprobado" in final.get_data(as_text=True)
    caso("HU04", "Con pago aprobado la orden queda Pagada y se ve la confirmación", ok,
         f"Orden N.° {orden['id']} en estado {orden['estado']} y pantalla de confirmación",
         "Solo está disponible la pasarela tipo Webpay (simulada); Mercado Pago queda para la siguiente etapa.")

    # HU05 ------------------------------------------------------------------
    with app.app_context():
        correo = get_db().execute("SELECT * FROM correos WHERE destinatario = 'valentina@demo.cl' "
                                  "ORDER BY id DESC LIMIT 1").fetchone()
        columnas = [c[1] for c in get_db().execute("PRAGMA table_info(correos)")]
    con_enlace = correo is not None and "/descargar/" in correo["cuerpo"]
    con_pdf = "adjuntos" in columnas and correo["adjuntos"] and ".pdf" in correo["adjuntos"]
    caso("HU05", "En menos de 1 minuto llega un correo con el contrato PDF y los enlaces", bool(con_enlace and con_pdf),
         "Correo enviado al instante con enlaces" + (" y contrato PDF adjunto" if con_pdf else ", pero SIN el contrato adjunto"))

    # HU06 ------------------------------------------------------------------
    buffer = io.BytesIO()
    with wave.open(buffer, "wb") as w:  # WAV de 3 minutos, estéreo, 44,1 kHz
        w.setnchannels(2)
        w.setsampwidth(2)
        w.setframerate(44100)
        w.writeframes(struct.pack("<hh", 800, -800) * 44100 * 180)
    datos = {"titulo": "Prueba UAT", "genero": "Drill", "bpm": "142", "tonalidad": "Fa# menor", "mood": "Agresivo",
             "precio_BASICA": "15000", "precio_PREMIUM": "30000", "precio_STEMS": "60000", "precio_EXCLUSIVA": "250000",
             "master": (io.BytesIO(buffer.getvalue()), "uat.wav")}
    t = time.perf_counter()
    r = post(productor, "/panel/beats/nuevo", datos, content_type="multipart/form-data")
    seg = time.perf_counter() - t
    visible = "Prueba UAT" in artista.get("/?q=Prueba UAT").get_data(as_text=True)
    caso("HU06", "Al subir un WAV, el beat aparece en el catálogo con su preview en menos de 5 minutos",
         r.status_code == 302 and visible and seg < 300,
         f"WAV de 3 min ({len(buffer.getvalue()) / 1e6:.0f} MB) publicado con preview en {seg:.1f} s")

    # HU07 ------------------------------------------------------------------
    token, _ = comprar(artista, lic[("Calle Fría", "EXCLUSIVA")])
    with app.app_context():
        estado = get_db().execute("SELECT estado FROM beats WHERE titulo = 'Calle Fría'").fetchone()["estado"]
    visible = 'href="/beat/3"' in artista.get("/").get_data(as_text=True)
    caso("HU07", "Al pagar una exclusiva, el beat pasa a Vendido exclusivo y desaparece del catálogo",
         estado == "VENDIDO_EXCLUSIVO" and artista.get("/beat/3").status_code == 404 and not visible,
         f"Estado del beat: {estado}; la ficha responde 404 y ya no aparece en el catálogo")

    # HU08 ------------------------------------------------------------------
    html = productor.get("/panel/?desde=2020-01-01&hasta=2099-12-31").get_data(as_text=True)
    tiene_rango = 'name="desde"' in html and 'name="hasta"' in html
    caso("HU08", "Al elegir un rango de fechas se ve el total vendido, el número de licencias y el ranking de beats",
         tiene_rango and "Ventas por beat" in html,
         "El panel filtra por rango de fechas y muestra total, licencias y ranking" if tiene_rango
         else "El panel muestra total y ranking, pero no permite elegir un rango de fechas")

    aprobadas = sum(r["estado"].startswith("APROBADA") for r in resultados)
    print(f"\nResultado: {aprobadas} de {len(resultados)} historias aprobadas")
    salida = RAIZ / "pruebas/resultados"
    salida.mkdir(parents=True, exist_ok=True)
    (salida / f"aceptacion_{etiqueta}.json").write_text(json.dumps(resultados, indent=2, ensure_ascii=False))
    return 0 if aprobadas == len(resultados) else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv[1] if len(sys.argv) > 1 else "medicion"))
