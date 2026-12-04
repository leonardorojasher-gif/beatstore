"""Pruebas de regresión de las correcciones hechas a partir de los resultados de testing (EV4)."""
import re
import sqlite3
from datetime import date, timedelta

import pytest

from app.db import get_db

from .conftest import comprar, crear_beat_prueba, login, post


# DEF-01 ---------------------------------------------------------------- IDs fuera de rango
@pytest.mark.parametrize("metodo,url", [
    ("get", "/beat/{}"), ("get", "/preview/{}"), ("get", "/orden/{}"), ("get", "/panel/beats/{}"),
    ("post", "/mis-compras/{}/descargar"), ("post", "/mis-compras/{}/renovar"),
])
def test_ids_gigantes_responden_404(app, client, metodo, url):
    login(client, "productor@beatstore.cl" if "panel" in url else "ana@demo.cl")
    ruta = url.format("9" * 30)
    respuesta = client.get(ruta) if metodo == "get" else post(client, ruta)
    assert respuesta.status_code == 404


# DEF-03 ---------------------------------------------------------------- paginación del catálogo
def test_catalogo_paginado(app, client):
    for i in range(30):
        crear_beat_prueba(app, titulo=f"Beat {i:02d}")
    primera = client.get("/").get_data(as_text=True)
    segunda = client.get("/?pagina=2").get_data(as_text=True)
    assert primera.count('class="tarjeta beat"') == 24 and segunda.count('class="tarjeta beat"') == 6
    assert "30 beats disponibles" in primera and "página 1 de 2" in primera
    assert client.get("/?pagina=999").get_data(as_text=True).count('class="tarjeta beat"') == 6
    assert client.get("/?pagina=abc").status_code == 200


def test_paginacion_conserva_filtros(app, client):
    for i in range(26):
        crear_beat_prueba(app, titulo=f"Trap {i}", genero="Trap")
    html = client.get("/?genero=Trap").get_data(as_text=True)
    assert re.search(r'href="/\?pagina=2&amp;genero=Trap"|href="/\?genero=Trap&amp;pagina=2"', html)


# DEF-04 y DEF-06 -------------------------------------------------------- panel con rango de fechas
def test_panel_filtra_por_rango_de_fechas(app, client):
    _, licencias = crear_beat_prueba(app)
    login(client, "ana@demo.cl")
    comprar(client, licencias["PREMIUM"])
    productor = app.test_client()
    login(productor, "productor@beatstore.cl")
    hoy, ayer = date.today(), date.today() - timedelta(days=1)
    con_venta = productor.get(f"/panel/?desde={hoy}&hasta={hoy}").get_data(as_text=True)
    sin_venta = productor.get(f"/panel/?desde={ayer}&hasta={ayer}").get_data(as_text=True)
    assert "$30.000" in con_venta and "1. Beat de prueba" in con_venta
    assert "Sin ventas en el período" in sin_venta
    csv = productor.get(f"/panel/ventas.csv?desde={ayer}&hasta={ayer}").get_data(as_text=True)
    assert csv.strip().count("\n") == 0  # solo el encabezado


def test_panel_rechaza_fechas_invalidas(app, client):
    login(client, "productor@beatstore.cl")
    r = client.get("/panel/?desde=2026-13-45&hasta=ayer")
    assert r.status_code == 200 and "La fecha no es válida".encode() in r.data


# DEF-05 ---------------------------------------------------------------- Mis compras sin N+1
def test_mis_compras_no_reemite_documentos_completos(app, client, monkeypatch):
    _, licencias = crear_beat_prueba(app)
    login(client, "ana@demo.cl")
    comprar(client, licencias["BASICA"])
    llamadas = []
    monkeypatch.setattr("app.rutas.compra.emitir_documentos", lambda orden_id: llamadas.append(orden_id))
    assert client.get("/mis-compras").status_code == 200
    assert llamadas == []  # la orden ya tenía contrato y enlace


# DEF-07 ---------------------------------------------------------------- Spotify en la tabla de licencias
def test_ficha_muestra_spotify_y_plataformas(app, client):
    beat_id, _ = crear_beat_prueba(app)
    html = client.get(f"/beat/{beat_id}").get_data(as_text=True)
    assert "Spotify y plataformas" in html and "Sí, sin límite" in html


# DEF-08 ---------------------------------------------------------------- contrato adjunto en el correo
def test_comprobante_adjunta_contrato(app, client):
    _, licencias = crear_beat_prueba(app)
    login(client, "ana@demo.cl")
    comprar(client, licencias["STEMS"])
    with app.app_context():
        correo = get_db().execute("SELECT adjuntos FROM correos WHERE destinatario = 'ana@demo.cl'").fetchone()
    assert correo["adjuntos"].startswith("contrato_BS-") and correo["adjuntos"].endswith(".pdf")


# DEF-09 ---------------------------------------------------------------- respaldo verificado
def test_respaldo_de_base_de_datos(app, tmp_path):
    resultado = app.test_cli_runner().invoke(args=["respaldar", "--destino", str(tmp_path / "resp")])
    assert resultado.exit_code == 0 and "verificado" in resultado.output
    respaldo = next((tmp_path / "resp").glob("beatstore-*.db"))
    with sqlite3.connect(respaldo) as copia:
        assert copia.execute("SELECT COUNT(*) FROM usuarios").fetchone()[0] == 3


# DEF-10 ---------------------------------------------------------------- retención de la auditoría
def test_purga_de_auditoria_respeta_retencion(app):
    with app.app_context():
        db = get_db()
        db.execute("INSERT INTO auditoria (fecha, evento) VALUES ('2020-01-01T00:00:00+00:00', 'ANTIGUO')")
        db.execute("INSERT INTO auditoria (fecha, evento) VALUES ('2099-01-01T00:00:00+00:00', 'RECIENTE')")
    resultado = app.test_cli_runner().invoke(args=["purgar-auditoria", "--dias", "365"])
    assert resultado.exit_code == 0 and "Eventos eliminados: 1" in resultado.output
    with app.app_context():
        eventos = [f["evento"] for f in get_db().execute("SELECT evento FROM auditoria")]
    assert "RECIENTE" in eventos and "ANTIGUO" not in eventos
