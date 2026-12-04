"""Genera los diagramas de casos de uso con posiciones fijas (neato -n2)."""
import subprocess

PT = 72


def actor(nid, etiqueta, x, y):
    return (f'{nid} [shape=none, image="actor.png", imagescale=true, fixedsize=true, width=0.5, height=0.85, '
            f'label="", pos="{x*PT},{y*PT}!"];\n'
            f'{nid}_t [shape=plaintext, label="{etiqueta}", fontsize=11, pos="{x*PT},{(y-0.62)*PT}!"];\n')


def caso(nid, etiqueta, x, y, destacado=False, ancho=2.25):
    color = 'fillcolor="#FCE9D9", color="#B5651D", penwidth=1.6' if destacado else 'fillcolor="#EEF3FB", color="#3B5B92"'
    return (f'{nid} [shape=ellipse, style=filled, {color}, fixedsize=true, width={ancho}, height=0.52, '
            f'fontsize=10, label="{etiqueta}", pos="{x*PT},{y*PT}!"];\n')


def limite(titulo, x0, y0, x1, y1):
    return (f'limite [shape=box, style="rounded", color="#555555", penwidth=1.4, fixedsize=true, '
            f'width={x1-x0}, height={y1-y0}, label="{titulo}", labelloc=t, fontname="Helvetica-Bold", fontsize=12, '
            f'pos="{(x0+x1)/2*PT},{(y0+y1)/2*PT}!"];\n')


def asociacion(a, b):
    return f'{a} -> {b} [dir=none, color="#333333", penwidth=1.1];\n'


def dependencia(a, b, tipo, extra=""):
    return (f'{a} -> {b} [style=dashed, color="#3B5B92", fontcolor="#3B5B92", arrowhead=vee, arrowsize=0.7, '
            f'label="«{tipo}»{extra}", fontsize=8.5];\n')


ENC = ('digraph G {\n graph [splines=false, pad=0.25, dpi=220, outputorder=nodesfirst];\n'
       ' node [fontname="Helvetica"]; edge [fontname="Helvetica"];\n')

# ------------------------------------------------------------------ módulo de compra
compra = ENC + limite("BeatStore: módulo de compra", 1.7, 0.25, 8.4, 6.75)
compra += actor("Visitante", "Visitante", 0.7, 5.25) + actor("Artista", "Artista", 0.7, 1.75)
compra += actor("Pasarela", "Pasarela de pago\\n«sistema externo»", 9.6, 4.15)
compra += actor("Correo", "Servicio de correo\\n«sistema externo»", 9.6, 1.75)
for nid, et, x, y in [
    ("CU01", "CU01 Explorar catálogo", 3.5, 6.05), ("CU03", "CU03 Escuchar preview\\ncon tag", 3.5, 5.2),
    ("CU04", "CU04 Registrarse e\\niniciar sesión", 3.5, 4.35), ("CU05", "CU05 Gestionar carrito", 3.5, 3.45),
    ("CU11", "CU11 Descargar compras\\n(Mis compras)", 3.5, 1.55), ("CU27", "CU27 Descargar mis datos", 3.5, 0.7),
    ("CU02", "CU02 Filtrar beats", 6.65, 6.05), ("CU07", "CU07 Pagar en línea", 6.65, 4.15),
    ("CU08", "CU08 Generar contrato PDF", 6.65, 3.2), ("CU09", "CU09 Enviar comprobante\\ny enlaces", 6.65, 2.25),
    ("CU18", "CU18 Retirar beat\\nvendido en exclusiva", 6.65, 1.1),
]:
    compra += caso(nid, et, x, y)
compra += caso("CU06", "CU06 Comprar licencia", 3.5, 2.5, destacado=True)
for a, b in [("Visitante", "CU01"), ("Visitante", "CU03"), ("Visitante", "CU04"), ("Artista", "CU05"),
             ("Artista", "CU06"), ("Artista", "CU11"), ("Artista", "CU27"), ("CU07", "Pasarela"), ("CU09", "Correo")]:
    compra += asociacion(a, b)
compra += 'Artista -> Visitante_t [arrowhead=onormal, arrowsize=1.3, color="#333333", tailport=n, headport=s];\n'
compra += dependencia("CU02", "CU01", "extend")
for b in ("CU07", "CU08", "CU09"):
    compra += dependencia("CU06", b, "include")
compra += dependencia("CU06", "CU18", "include", "\\n[si es exclusiva]")
compra += "}\n"

# ------------------------------------------------------------------ módulo de gestión
gestion = ENC + limite("BeatStore: módulo de gestión del productor", 1.7, 0.25, 8.4, 6.75)
gestion += actor("Productor", "Productor", 0.7, 3.6)
for nid, et, x, y in [
    ("CU14", "CU14 Publicar beat", 3.55, 5.9), ("CU17", "CU17 Gestionar licencias\\ny precios", 3.55, 4.75),
    ("CU18", "CU18 Ocultar o publicar\\nbeat", 3.55, 3.6), ("CU20", "CU20 Consultar reportes\\nde ventas", 3.55, 2.45),
    ("CU26", "CU26 Revisar auditoría\\ny correos enviados", 3.55, 1.0),
    ("CU15", "CU15 Validar archivo\\nde audio", 6.65, 6.25), ("CU16", "CU16 Generar MP3 y\\npreview con tag", 6.65, 5.35),
    ("CU21", "CU21 Exportar ventas\\na CSV", 6.65, 2.95), ("CU28", "CU28 Filtrar por\\nrango de fechas", 6.65, 1.95),
]:
    gestion += caso(nid, et, x, y)
for b in ("CU14", "CU17", "CU18", "CU20", "CU26"):
    gestion += asociacion("Productor", b)
gestion += dependencia("CU14", "CU15", "include") + dependencia("CU14", "CU16", "include")
gestion += dependencia("CU21", "CU20", "extend") + dependencia("CU28", "CU20", "extend")
gestion += "}\n"

for nombre, fuente in (("casos_uso_compra", compra), ("casos_uso_gestion", gestion)):
    open(f"{nombre}.dot", "w").write(fuente)
    subprocess.run(["neato", "-n2", "-Tpng", f"{nombre}.dot", "-o", f"{nombre}.png"], check=True)
    print(nombre, "ok")
