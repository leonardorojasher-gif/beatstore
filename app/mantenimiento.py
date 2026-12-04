"""Tareas de mantenimiento alineadas con ISO/IEC 27001:2022.

- respaldar_bd: copia consistente de la base de datos (control 8.13, respaldo de la información).
- purgar_auditoria: elimina registros de auditoría más antiguos que el plazo de retención declarado en la
  política de privacidad (control 8.10, eliminación de información).
"""
import sqlite3
from datetime import datetime, timedelta, timezone
from pathlib import Path

from flask import current_app

from .db import get_db


def respaldar_bd(destino=None):
    """Corrección DEF-09: antes no existía un mecanismo de respaldo."""
    origen = Path(current_app.config["DATABASE_PATH"])
    carpeta = Path(destino) if destino else Path(current_app.config["DATA_DIR"]) / "respaldos"
    carpeta.mkdir(parents=True, exist_ok=True)
    ruta = carpeta / f"beatstore-{datetime.now():%Y%m%d-%H%M%S}.db"
    fuente, copia = sqlite3.connect(origen), sqlite3.connect(ruta)
    try:
        fuente.backup(copia)  # API de respaldo en línea: copia consistente aunque la app esté en uso
        estado = copia.execute("PRAGMA integrity_check").fetchone()[0]
    finally:
        fuente.close()
        copia.close()
    if estado != "ok":
        ruta.unlink(missing_ok=True)
        raise RuntimeError("El respaldo no pasó la verificación de integridad")
    return ruta


def purgar_auditoria(dias=365):
    """Corrección DEF-10: la política dice que los registros se guardan 12 meses, pero nunca se borraban."""
    limite = (datetime.now(timezone.utc) - timedelta(days=dias)).replace(microsecond=0).isoformat()
    cursor = get_db().execute("DELETE FROM auditoria WHERE fecha < ?", (limite,))
    return cursor.rowcount
