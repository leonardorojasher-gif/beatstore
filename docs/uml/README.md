# Diagramas UML de BeatStore

Diagramas actualizados en la EV4 a partir del código del prototipo.

| Diagrama | Fuente | Imagen |
|---|---|---|
| Casos de uso: compra y gestión | `gen_casos_uso.py` (Graphviz) | `casos_uso_compra.png`, `casos_uso_gestion.png` |
| Clases: dominio y servicios | `gen_clases.py` (Graphviz) | `clases_dominio.png`, `clases_servicios.png` |
| Secuencia de CU06 Comprar licencia | `secuencia.mmd` (Mermaid) | `secuencia.png` |
| Actividades del proceso de compra | `actividades.dot` (Graphviz) | `actividades.png` |

## Regenerar las imágenes

Requiere Graphviz (`dot`) y, para el diagrama de secuencia, Mermaid CLI (`mmdc`).

```bash
cd docs/uml
python gen_casos_uso.py
python gen_clases.py
dot -Tpng actividades.dot -o actividades.png
mmdc -i secuencia.mmd -o secuencia.png -w 1700 -s 2
```
