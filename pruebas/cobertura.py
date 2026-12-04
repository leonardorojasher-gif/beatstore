"""Mide la cobertura de líneas del paquete app/ al ejecutar toda la suite de pytest.

Usa solo la librería estándar (sys.settrace), para poder medir sin instalar pytest-cov.
En GitHub Actions se puede usar pytest-cov, que entrega el mismo dato.

Uso:  python pruebas/cobertura.py            (imprime el resumen por archivo)
"""
import sys
import threading
from collections import defaultdict
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent
APP = RAIZ / "app"
ejecutadas = defaultdict(set)


def _lineas_ejecutables(ruta):
    """Líneas que contienen código ejecutable según el compilador de Python."""
    codigo = compile(ruta.read_text(encoding="utf-8"), str(ruta), "exec")
    lineas, pendientes = set(), [codigo]
    while pendientes:
        c = pendientes.pop()
        lineas.update(l for _, _, l in c.co_lines() if l is not None)
        pendientes.extend(k for k in c.co_consts if hasattr(k, "co_lines"))
    # Se excluyen las líneas de docstring y firmas que el compilador marca sin ejecutar
    return lineas


def _traza(frame, evento, _arg):
    archivo = frame.f_code.co_filename
    if not archivo.startswith(str(APP)):
        return None
    if evento in ("call", "line"):
        ejecutadas[archivo].add(frame.f_lineno)
    return _traza


def main():
    import pytest

    sys.settrace(_traza)
    threading.settrace(_traza)
    codigo = pytest.main(["-q", "-p", "no:cacheprovider", str(RAIZ / "tests")])
    sys.settrace(None)
    threading.settrace(None)

    total_ej, total_cub = 0, 0
    filas = []
    for ruta in sorted(APP.rglob("*.py")):
        ejecutables = _lineas_ejecutables(ruta)
        cubiertas = ejecutadas.get(str(ruta), set()) & ejecutables
        total_ej += len(ejecutables)
        total_cub += len(cubiertas)
        pct = 100 * len(cubiertas) / len(ejecutables) if ejecutables else 100
        filas.append((str(ruta.relative_to(RAIZ)), len(ejecutables), len(cubiertas), pct))
    print("\nCobertura de líneas (paquete app/)")
    print(f"{'Archivo':45} {'Líneas':>7} {'Cubiertas':>9} {'%':>6}")
    for nombre, ej, cub, pct in filas:
        print(f"{nombre:45} {ej:7} {cub:9} {pct:6.1f}")
    print(f"{'TOTAL':45} {total_ej:7} {total_cub:9} {100 * total_cub / total_ej:6.1f}")
    return codigo


if __name__ == "__main__":
    sys.exit(main())
