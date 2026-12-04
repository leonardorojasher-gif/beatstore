"""Busca la carga máxima: sube los usuarios concurrentes hasta que aparecen errores o el p95 supera 2 s.

Uso:  python pruebas/carga_maxima.py
"""
import json
import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from rendimiento import RAIZ, crear_app, estres, poblar  # noqa: E402

tmp = Path(tempfile.mkdtemp())
app = crear_app(tmp)
poblar(app, 10_000)
filas = []
for usuarios in (100, 200, 300, 400, 500):
    r = estres(app, usuarios, 5)
    filas.append(r)
    print(f"{usuarios:4} usuarios: {r['req_s']} req/s, media {r['media_ms']} ms, p95 {r['p95_ms']} ms, errores {r['error_pct']}%")
    if r["error_pct"] > 1 or (r["p95_ms"] or 0) > 2000:
        break
(RAIZ / "pruebas/resultados/carga_maxima.json").write_text(json.dumps(filas, indent=2))
