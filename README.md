# BeatStore: tienda en línea de licencias de beats

Prototipo funcional desarrollado para la Evaluación 3 de **Ingeniería de Software** (INACAP).
Continúa el análisis y diseño de la EV2: un productor musical independiente (MH Beats) vende
licencias de sus beats sin depender de Instagram, WhatsApp, transferencias ni enlaces de Drive.

## Qué hace el prototipo

| Requerimiento (EV2) | Implementación |
|---|---|
| RF01 Registro e inicio de sesión | Cuenta con correo y contraseña (hash scrypt), bloqueo tras 5 intentos |
| RF02 Catálogo con filtros | Género, BPM, tonalidad, mood, precio y búsqueda por nombre |
| RF03 Preview con tag | Preview completo con tag sonoro generado con FFmpeg; sin botón de descarga |
| RF04 Tipos de licencia | Básica, Premium, Stems y Exclusiva, con precio editable por beat |
| RF05 / RF06 Carrito y pago en línea | Carrito y pasarela simulada que reproduce el flujo de Webpay Plus |
| RF07 Contrato PDF | Generado automáticamente, con código único y huella SHA-256 |
| RF08 / RF09 Entrega segura | ZIP con archivos y contrato; enlaces de 7 días o 5 descargas; "Mis compras" |
| RF10 Exclusivas | Al venderse, el beat se retira solo; no se puede vender dos veces |
| RF11 Subida de beats | Validación del WAV, MP3 y preview con tag automáticos |
| RF13 Reportes | Ventas por beat y por licencia; exportación CSV para Excel |
| RF16 Notificación de venta | Correo al artista (comprobante) y al productor |

Quedaron fuera del prototipo (prioridad *Could*): cupones, solicitudes de beats personalizados y favoritos.

## Tecnologías

- **Backend:** Python 3.13 + Flask 3, plantillas Jinja2 (HTML y CSS propios, sin JavaScript en línea).
- **Datos:** SQLite en el prototipo (el modelo está listo para migrar a PostgreSQL gestionado).
- **Audio:** FFmpeg. **PDF:** ReportLab.
- **Nube:** contenedor Docker, despliegue en Render (PaaS) con `render.yaml`, integración continua en
  GitHub Actions y Dependabot.

## Ejecutar en tu computador

Requisitos: Python 3.11 o superior. FFmpeg es opcional para la demo (sin FFmpeg los beats de ejemplo
se generan en WAV), pero es necesario para subir beats nuevos desde el panel.

```bash
# 1. Crear y activar un entorno virtual
python -m venv .venv
# Windows:  .venv\Scripts\activate
# macOS / Linux:  source .venv/bin/activate

# 2. Instalar dependencias
pip install -r requirements.txt -r requirements-dev.txt

# 3. Cargar cuentas y beats de ejemplo
flask --app app cargar-demo

# 4. Levantar el servidor
flask --app app run
```

Abre <http://127.0.0.1:5000>.

| Rol | Correo | Contraseña |
|---|---|---|
| Productor (panel) | productor@beatstore.cl | MHbeats2026 |
| Artista | valentina@demo.cl | BeatsDemo2026 |
| Artista | benjamin@demo.cl | BeatsDemo2026 |

Estas cuentas son solo para la demo local; el comando `cargar-demo` se niega a ejecutarse en producción.

## Guion sugerido para la presentación

1. **Catálogo:** filtrar por género "Trap" y BPM 120 a 145; reproducir un preview (se escucha el tag).
2. **Compra:** entrar como Valentina, agregar la licencia Premium de un beat, pagar y aprobar en la
   pasarela de pruebas. Mostrar el resultado y descargar el ZIP desde "Mis compras" (incluye el contrato PDF).
3. **Exclusiva:** en dos navegadores (Valentina y Benjamín) agregar la licencia Exclusiva del mismo beat
   y llegar ambos a la pasarela. Aprobar primero uno y luego el otro: el segundo pago se anula solo.
4. **Panel del productor:** ventas por beat y licencia, exportar CSV, auditoría (intentos fallidos,
   descargas, pagos) y correos enviados.
5. **Seguridad:** equivocarse 5 veces en el login y mostrar el bloqueo; intentar entrar a `/panel/` como
   artista (403); ejecutar `pytest -q` (109 pruebas).

## Pruebas (EV4)

| Tipo | Cómo se ejecuta | Resultado |
|---|---|---|
| Unitarias, integración, seguridad y regresión | `pytest -q` | 109 pruebas aprobadas |
| Cobertura | `python pruebas/cobertura.py` | 82,5 % del paquete `app/` |
| Fuzzing de seguridad (7.100 entradas maliciosas) | `python pruebas/fuzzing.py despues` | 0 errores 500 |
| Aceptación de las historias HU01 a HU08 | `python pruebas/aceptacion.py despues` | 8 de 8 aprobadas |
| Rendimiento con 10.000 y 100.000 beats ficticios | `python pruebas/rendimiento.py despues` | Catálogo en 27 ms con 100.000 beats |
| Carga máxima (usuarios concurrentes) | `python pruebas/carga_maxima.py` | 200 usuarios sin errores |

Los resultados de cada ejecución quedan en `pruebas/resultados/` (antes y después de las correcciones) y los
reportes en `pruebas/reportes/` (salida de pytest, reporte JUnit XML y cobertura). `pruebas/datos_prueba.sql`
contiene un conjunto pequeño de datos ficticios para cargar en una base vacía.

GitHub Actions ejecuta en cada push las pruebas, el fuzzing, la aceptación y la auditoría de dependencias,
y guarda los reportes como artefacto.

### Mantenimiento (ISO/IEC 27001)

```bash
flask --app app respaldar            # respaldo verificado de la base de datos (control 8.13)
flask --app app purgar-auditoria     # borra eventos de auditoría de más de 365 días (control 8.10)
```

## Desplegar en la nube (Render)

1. Sube el proyecto a un repositorio de GitHub (ver abajo).
2. En Render: **New → Blueprint**, elige el repositorio. Render lee `render.yaml`, construye la imagen
   Docker, genera la `SECRET_KEY` y monta un disco persistente en `/var/data`.
3. Cuando el servicio esté activo, abre la consola (**Shell**) del servicio y crea la cuenta del productor:
   `flask --app app crear-productor`.

Los discos persistentes de Render requieren un plan pagado (Starter). Para escalar a varias instancias,
la base de datos se mueve a PostgreSQL gestionado y los archivos a un almacenamiento de objetos (S3),
como se diseñó en la EV2; el código ya separa ambos con interfaces (`IAlmacenamiento`, repositorio SQL).

### Demo pública gratuita (render-demo.yaml)

Para mostrar el prototipo sin instalar nada: en Render, **New → Blueprint**, elige este repositorio y en
**Blueprint Path** escribe `render-demo.yaml`. Usa el plan gratuito, sin disco: al arrancar copia las cuentas
y los beats de prueba (generados al construir la imagen), y los datos se reinician en cada arranque. Si nadie
la usa, la instancia se duerme y tarda alrededor de un minuto en despertar.

## Subir a GitHub

```bash
git init
git add .
git commit -m "Prototipo BeatStore EV3"
git branch -M main
git remote add origin https://github.com/TU_USUARIO/beatstore.git
git push -u origin main
```

Al subirlo, GitHub Actions ejecuta las pruebas y la auditoría de dependencias en cada push.
El archivo `.gitignore` evita subir la base de datos, los audios y el archivo `.env`.

## Estructura

```
app/
  __init__.py          fábrica de la aplicación, errores y comandos
  config.py            configuración por variables de entorno
  seguridad.py         CSRF, roles, validaciones, limitador, auditoría, cabeceras
  servicios/           lógica de negocio y adaptadores (pagos, correo, almacenamiento, audio, PDF)
  rutas/               catálogo, autenticación, compra, panel y pasarela de pruebas
  templates/ static/   interfaz web
tests/                 pruebas automatizadas (pytest)
docs/SEGURIDAD.md      medidas OWASP y normativa
docs/uml/              diagramas UML (casos de uso, clases, secuencia y actividades) con sus fuentes
pruebas/               pruebas de rendimiento, fuzzing, aceptación, datos SQL de prueba y reportes
Dockerfile, render.yaml, .github/   despliegue e integración continua
```
