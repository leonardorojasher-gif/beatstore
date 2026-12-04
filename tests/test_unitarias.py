"""Pruebas unitarias: validan funciones y clases individuales, sin pasar por las rutas web."""
import hashlib
import struct
import wave
from datetime import datetime, timedelta, timezone

import pytest

from app.seguridad import (LimitadorPeticiones, celda_csv_segura, destino_seguro, entero_en_rango, hash_token,
                           texto_limpio, validar_email, validar_password)
from app.servicios import audio
from app.servicios.almacenamiento import AlmacenamientoLocal
from app.servicios.entregas import estado_enlace
from app.servicios.licencias import generar_contrato
from app.utilidades import clp, fecha_local


# ------------------------------------------------------------------ validaciones de entrada
@pytest.mark.parametrize("email", ["ana@demo.cl", "mh.beats+ventas@gmail.com", "a@b.io"])
def test_email_valido(email):
    assert validar_email(email)


@pytest.mark.parametrize("email", ["", "sin-arroba.cl", "dos@@demo.cl", "con espacio@demo.cl", "a@b", "a" * 250 + "@demo.cl"])
def test_email_invalido(email):
    assert not validar_email(email)


def test_password_reglas():
    assert "al menos 10" in " ".join(validar_password("Corta123"))
    assert "letras y números" in " ".join(validar_password("SoloLetrasLargas"))
    assert "letras y números" in " ".join(validar_password("12345678901"))
    assert "correo" in " ".join(validar_password("valentina2026x", "valentina@demo.cl"))
    assert validar_password("x" * 120 + "1234567890")  # más de 128 caracteres
    assert validar_password("ClaveSegura2026", "ana@demo.cl") == []


@pytest.mark.parametrize("valor,esperado", [("140", 140), ("40", 40), ("250", 250), ("39", None), ("251", None),
                                             ("abc", None), (None, None), ("", None), ("1e3", None), ("9" * 40, None)])
def test_entero_en_rango(valor, esperado):
    assert entero_en_rango(valor, 40, 250) == esperado


def test_texto_limpio_quita_controles_y_recorta():
    assert texto_limpio("  Hola\x00 mundo\x1b  ", 50) == "Hola mundo"
    assert texto_limpio("a" * 100, 10) == "a" * 10
    assert texto_limpio(None, 10) == ""


@pytest.mark.parametrize("valor", ["=SUMA(A1)", "+56912345678", "-2+3", "@cmd", "\tx"])
def test_csv_neutraliza_formulas(valor):
    assert celda_csv_segura(valor).startswith("'")


def test_csv_deja_texto_normal():
    assert celda_csv_segura("Valentina") == "Valentina"
    assert celda_csv_segura(None) == ""
    assert celda_csv_segura(15000) == "15000"


@pytest.mark.parametrize("destino,esperado", [("/carrito", "/carrito"), ("//malo.com", None),
                                               ("http://malo.com", None), ("/\\malo.com", None), ("", None), (None, None)])
def test_destino_seguro(destino, esperado):
    assert destino_seguro(destino) == esperado


def test_hash_token():
    h = hash_token("abc")
    assert h == hashlib.sha256(b"abc").hexdigest() and len(h) == 64
    assert hash_token("abc") != hash_token("abd")


# ------------------------------------------------------------------ limitador de peticiones
def test_limitador_bloquea_al_superar_el_maximo():
    limitador = LimitadorPeticiones()
    assert all(limitador.permitir("ip", 3, 60) for _ in range(3))
    assert not limitador.permitir("ip", 3, 60)
    assert limitador.permitir("otra-ip", 3, 60)  # cada clave tiene su propio cupo


def test_limitador_libera_tras_la_ventana(monkeypatch):
    reloj = [1000.0]
    monkeypatch.setattr("app.seguridad.time.monotonic", lambda: reloj[0])
    limitador = LimitadorPeticiones()
    assert limitador.permitir("ip", 1, 10)
    assert not limitador.permitir("ip", 1, 10)
    reloj[0] += 11
    assert limitador.permitir("ip", 1, 10)


# ------------------------------------------------------------------ utilidades
@pytest.mark.parametrize("monto,texto", [(0, "$0"), (15000, "$15.000"), (1234567, "$1.234.567"), ("x", "$0"), (None, "$0")])
def test_formato_clp(monto, texto):
    assert clp(monto) == texto


def test_fecha_local():
    assert fecha_local("2026-11-13T15:04:00+00:00") == "13-11-2026 15:04"
    assert fecha_local(None) == ""
    assert fecha_local("no-es-fecha") == "no-es-fecha"


# ------------------------------------------------------------------ almacenamiento
def test_almacenamiento_genera_claves_unicas(tmp_path):
    almacenamiento = AlmacenamientoLocal(tmp_path)
    c1 = almacenamiento.guardar_bytes(b"a", "contratos", "pdf")
    c2 = almacenamiento.guardar_bytes(b"a", "contratos", "pdf")
    assert c1 != c2 and c1.startswith("contratos/") and c1.endswith(".pdf")
    assert almacenamiento.ruta(c1).read_bytes() == b"a"


@pytest.mark.parametrize("clave", ["../../etc/passwd", "contratos/../../secreto.txt", "/etc/passwd"])
def test_almacenamiento_bloquea_path_traversal(tmp_path, clave):
    with pytest.raises(ValueError):
        AlmacenamientoLocal(tmp_path).ruta(clave)


def test_almacenamiento_rechaza_carpeta_o_extension(tmp_path):
    almacenamiento = AlmacenamientoLocal(tmp_path)
    with pytest.raises(ValueError):
        almacenamiento.guardar_bytes(b"x", "otra", "pdf")
    with pytest.raises(ValueError):
        almacenamiento.guardar_bytes(b"x", "contratos", "p.df")


# ------------------------------------------------------------------ contrato PDF
def test_contrato_pdf_y_huella():
    comprador = {"nombre": "Ana", "email": "ana@demo.cl"}
    beat = {"titulo": "Beat <prueba>", "genero": "Trap", "bpm": 140, "tonalidad": "La menor"}
    licencia = {"nombre": "Premium", "archivos": "WAV", "limite_reproducciones": "500.000", "monetizacion": "Sí",
                "plataformas": "Sí"}
    pdf, codigo, huella = generar_contrato("Productor", comprador, beat, licencia, 30000, 7)
    assert pdf.startswith(b"%PDF")
    assert codigo.startswith("BS-") and len(codigo) == 20
    assert huella == hashlib.sha256(pdf).hexdigest()


# ------------------------------------------------------------------ enlaces de descarga
def _enlace(dias, descargas, maximo=5):
    vence = (datetime.now(timezone.utc) + timedelta(days=dias)).replace(microsecond=0).isoformat()
    return {"expira_en": vence, "descargas": descargas, "max_descargas": maximo}


def test_estado_enlace():
    assert estado_enlace(None) == "SIN_ENLACE"
    assert estado_enlace(_enlace(7, 0)) == "VIGENTE"
    assert estado_enlace(_enlace(7, 5)) == "AGOTADO"
    assert estado_enlace(_enlace(-1, 0)) == "VENCIDO"


# ------------------------------------------------------------------ validación de audio
def test_es_wav(tmp_path):
    ruta = tmp_path / "a.wav"
    with wave.open(str(ruta), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(8000)
        w.writeframes(struct.pack("<h", 0) * 800)
    falso = tmp_path / "falso.wav"
    falso.write_bytes(b"MZ\x90\x00 ejecutable disfrazado")
    assert audio.es_wav(ruta)
    assert not audio.es_wav(falso)


@pytest.mark.parametrize("entrada,esperado", [
    ("Beat‮SAW.exe", "BeatSAW.exe"),        # inversión de texto (CWE-451)
    ("Mat​ías", "Matías"),                   # espacio de ancho cero
    ("Hola⁦mundo⁩", "Holamundo"),      # aislamientos bidireccionales
])
def test_texto_limpio_quita_caracteres_unicode_invisibles(entrada, esperado):
    assert texto_limpio(entrada, 80) == esperado
