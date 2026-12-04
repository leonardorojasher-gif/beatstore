"""Diagramas de clases (dominio y servicios) con etiquetas HTML de Graphviz."""
import subprocess
from html import escape


def clase(nid, nombre, atributos=(), metodos=(), estereotipo=None, color="#EEF3FB", borde="#3B5B92", gris=False):
    fuente = "#888888" if gris else "#111111"
    cab = ""
    if estereotipo:
        cab += f'<FONT POINT-SIZE="9" COLOR="{fuente}">«{escape(estereotipo)}»</FONT><BR/>'
    cab += f'<B><FONT COLOR="{fuente}">{escape(nombre)}</FONT></B>'
    filas = f'<TR><TD BGCOLOR="{color}" ALIGN="CENTER">{cab}</TD></TR>'
    for grupo in (atributos, metodos):
        if grupo is None:
            continue
        txt = "<BR ALIGN=\"LEFT\"/>".join(f'<FONT COLOR="{fuente}">{escape(a)}</FONT>' for a in grupo) or " "
        filas += f'<TR><TD ALIGN="LEFT" BALIGN="LEFT">{txt}<BR ALIGN="LEFT"/></TD></TR>'
    estilo = ' STYLE="DASHED"' if gris else ""
    return (f'{nid} [shape=plain, label=<<TABLE BORDER="0" CELLBORDER="1" CELLSPACING="0" CELLPADDING="4" '
            f'COLOR="{borde}"{estilo}>{filas}</TABLE>>];\n')


ENC = ('digraph G {\n graph [rankdir=TB, splines=ortho, nodesep=0.55, ranksep=0.65, pad=0.25, dpi=220, '
       'fontname="Helvetica"];\n node [fontname="Helvetica", fontsize=10];\n '
       'edge [fontname="Helvetica", fontsize=9, color="#333333", arrowsize=0.8];\n')

# ------------------------------------------------------------------ dominio
dom = ENC
dom += clase("Usuario", "Usuario", ["- id: int", "- nombre: str", "- email: str", "- password_hash: str (scrypt)",
                                    "- rol: Rol", "- intentos_fallidos: int", "- bloqueado_hasta: datetime",
                                    "- acepta_terminos_en: datetime"],
             ["+ validar_password(clave): list", "+ bloquear(minutos): void"])
dom += clase("Beat", "Beat", ["- id: int", "- titulo: str", "- genero: str", "- bpm: int", "- tonalidad: str",
                              "- mood: str", "- estado: EstadoBeat", "- archivo_master: str", "- archivo_mp3: str",
                              "- archivo_stems: str", "- archivo_preview: str"],
             ["+ retirar_por_exclusiva(): bool"])
dom += clase("TipoLicencia", "TipoLicencia", ["- codigo: str", "- nombre: str", "- archivos: str",
                                              "- limite_reproducciones: str", "- monetizacion: str",
                                              "- plataformas: str", "- es_exclusiva: bool"], [])
dom += clase("LicenciaBeat", "LicenciaBeat", ["- id: int", "- precio: int (CLP)", "- activa: bool"], [])
dom += clase("Orden", "Orden", ["- id: int", "- estado: EstadoOrden", "- total: int (CLP)", "- token_pasarela: str",
                                "- codigo_autorizacion: str", "- motivo: str", "- creada_en: datetime",
                                "- pagada_en: datetime"],
             ["+ marcar_pagada(codigo): void", "+ anular(motivo): void"])
dom += clase("DetalleOrden", "DetalleOrden", ["- id: int", "- tipo: str", "- precio: int (CLP)",
                                              "- contrato_codigo: str", "- contrato_sha256: str"],
             ["+ generar_contrato(): bytes"])
dom += clase("EnlaceDescarga", "EnlaceDescarga", ["- token_hash: str (SHA-256)", "- expira_en: datetime",
                                                  "- descargas: int", "- max_descargas: int = 5"],
             ["+ estado(): str", "+ consumir(): void"])
dom += clase("EventoAuditoria", "EventoAuditoria", ["- fecha: datetime", "- evento: str", "- detalle: str",
                                                    "- ip: str"], [])
dom += clase("Rol", "Rol", ["ARTISTA", "PRODUCTOR"], None, estereotipo="enumeration", color="#F4F1E8", borde="#8A7A4A")
dom += clase("EstadoBeat", "EstadoBeat", ["PUBLICADO", "OCULTO", "VENDIDO_EXCLUSIVO"], None,
             estereotipo="enumeration", color="#F4F1E8", borde="#8A7A4A")
dom += clase("EstadoOrden", "EstadoOrden", ["PENDIENTE", "PAGADA", "RECHAZADA", "ANULADA"], None,
             estereotipo="enumeration", color="#F4F1E8", borde="#8A7A4A")


def asoc(a, b, ta, hb, etiqueta="", estilo=""):
    return (f'{a} -> {b} [dir=none, taillabel="{ta}", headlabel="{hb}", xlabel="{etiqueta}", '
            f'labeldistance=1.6, labelangle=30 {estilo}];\n')


def compo(todo, parte, mt, mp, etiqueta=""):
    return (f'{todo} -> {parte} [dir=back, arrowtail=diamond, arrowsize=1.1, taillabel="{mt}", headlabel="{mp}", '
            f'xlabel="{etiqueta}", labeldistance=1.6, labelangle=30];\n')


dom += asoc("Usuario", "Orden", "1", "0..*", "realiza")
dom += compo("Beat", "LicenciaBeat", "1", "1..4", "ofrece")
dom += asoc("TipoLicencia", "LicenciaBeat", "1", "0..*", "define")
dom += compo("Orden", "DetalleOrden", "1", "1..*", "contiene")
dom += asoc("DetalleOrden", "LicenciaBeat", "0..*", "1", "compra")
dom += compo("DetalleOrden", "EnlaceDescarga", "1", "0..4", "entrega")
dom += asoc("Usuario", "EventoAuditoria", "0..1", "0..*", "genera")
dom += 'Usuario -> Rol [style=dashed, arrowhead=vee];\nBeat -> EstadoBeat [style=dashed, arrowhead=vee];\n'
dom += 'Orden -> EstadoOrden [style=dashed, arrowhead=vee];\n'
dom += "{rank=same; Usuario; Beat; TipoLicencia;}\n{rank=same; Orden; LicenciaBeat; EventoAuditoria;}\n"
dom += "{rank=same; DetalleOrden; EstadoOrden; Rol;}\n"
dom += "}\n"

# ------------------------------------------------------------------ servicios y adaptadores
srv = ENC.replace("rankdir=TB", "rankdir=LR").replace("nodesep=0.55", "nodesep=0.25").replace("ranksep=0.65", "ranksep=0.9")
srv += clase("ServicioCompras", "ServicioCompras", ["(servicios/compras.py)"],
             ["+ items_carrito(ids): list", "+ crear_orden(usuario_id, ids)", "+ procesar_retorno(token): int",
              "+ emitir_documentos(orden_id): dict"], color="#FCE9D9", borde="#B5651D")
srv += clase("ServicioEntregas", "ServicioEntregas", ["(servicios/entregas.py)"],
             ["+ crear_enlace(detalle_id): str", "+ descargar_por_token(token, usuario)",
              "+ renovar_enlace(detalle_id, usuario): bool", "+ armar_paquete(detalle): ZIP"])
srv += clase("ServicioCatalogo", "ServicioCatalogo", ["(servicios/catalogo.py)"],
             ["+ buscar_beats(filtros, pagina): Pagina", "+ validar_datos_beat(form)",
              "+ crear_beat(datos, precios, master, stems): int"])
srv += clase("LimitadorPeticiones", "LimitadorPeticiones", ["- registros: dict[str, deque]"],
             ["+ permitir(clave, maximo, ventana): bool"])
srv += clase("IPasarelaPago", "IPasarelaPago", [],
             ["+ iniciar_transaccion(orden_id, monto, url)", "+ confirmar_transaccion(token): ResultadoPago",
              "+ anular(token): bool"], estereotipo="interface", color="#E8F4EA", borde="#3C7D4A")
srv += clase("INotificacion", "INotificacion", [], ["+ enviar(destinatario, asunto, cuerpo, adjuntos)"],
             estereotipo="interface", color="#E8F4EA", borde="#3C7D4A")
srv += clase("IAlmacenamiento", "IAlmacenamiento", [],
             ["+ guardar_archivo(origen, carpeta, ext): str", "+ guardar_bytes(datos, carpeta, ext): str",
              "+ ruta(clave): Path"], estereotipo="interface", color="#E8F4EA", borde="#3C7D4A")
srv += clase("ProcesadorAudio", "ProcesadorAudio", ["(servicios/audio.py, FFmpeg)"],
             ["+ validar_master(ruta): float", "+ generar_mp3(master, destino)", "+ generar_preview_con_tag(...)"])
srv += clase("ResultadoPago", "ResultadoPago", ["+ aprobado: bool", "+ orden_id: int", "+ monto: int",
                                                "+ codigo_autorizacion: str"], None, estereotipo="dataclass")
srv += clase("PasarelaSandbox", "PasarelaSandbox", ["simula Webpay Plus"], None)
srv += clase("WebpayPlusAdapter", "WebpayPlusAdapter", ["(siguiente etapa)"], None, estereotipo="propuesto",
             color="#F5F5F5", borde="#999999", gris=True)
srv += clase("CorreoConsola", "CorreoConsola", ["bandeja de demostración"], None)
srv += clase("CorreoSMTP", "CorreoSMTP", ["SMTP con STARTTLS"], None)
srv += clase("AlmacenamientoLocal", "AlmacenamientoLocal", ["- base: Path", "valida path traversal"], None)

realiza = ' [dir=back, style=dashed, arrowtail=onormal, arrowsize=1.1];\n'
usa = ' [style=dashed, arrowhead=vee, xlabel="«usa»", fontcolor="#555555"];\n'
srv += "IPasarelaPago -> PasarelaSandbox" + realiza + "IPasarelaPago -> WebpayPlusAdapter" + realiza
srv += "IAlmacenamiento -> AlmacenamientoLocal" + realiza
srv += "INotificacion -> CorreoConsola" + realiza + "INotificacion -> CorreoSMTP" + realiza
srv += "ServicioCompras -> IPasarelaPago" + usa + "ServicioCompras -> INotificacion" + usa
srv += "ServicioCompras -> ServicioEntregas" + usa + "ServicioEntregas -> IAlmacenamiento" + usa
srv += "ServicioCatalogo -> IAlmacenamiento" + usa + "ServicioCatalogo -> ProcesadorAudio" + usa
srv += 'IPasarelaPago -> ResultadoPago [style=dashed, arrowhead=vee];\n'
srv += "{rank=same; ServicioCompras; ServicioEntregas; ServicioCatalogo; LimitadorPeticiones;}\n"
srv += "{rank=same; IPasarelaPago; INotificacion; IAlmacenamiento; ProcesadorAudio;}\n"
srv += "{rank=same; ResultadoPago; PasarelaSandbox; WebpayPlusAdapter; CorreoConsola; CorreoSMTP; AlmacenamientoLocal;}\n"
srv += "}\n"

for nombre, fuente in (("clases_dominio", dom), ("clases_servicios", srv)):
    open(f"{nombre}.dot", "w").write(fuente)
    subprocess.run(["dot", "-Tpng", f"{nombre}.dot", "-o", f"{nombre}.png"], check=True)
    print(nombre, "ok")
