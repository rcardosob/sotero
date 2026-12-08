# FME v0.1.0-alpha · Informe de implementación

## Desarrollado

- La [skill Sotero](../sotero/SKILL.md) implementa las seis fases de Formal Mathematical Engineering, exige aprobación antes de formalizar y mantiene disponible la preparación de borradores cuando falta Lean.
- Las referencias describen el preflight por capacidades, la protección del significado aprobado, la no vacuidad, la política axiomática y el ciclo con presupuesto configurable. La plantilla vincula especificación, declaraciones, resultados y evidencia.
- La [guía de Windows](FME_Instalacion_y_Pruebas_Windows.md) documenta la instalación de usuario, el descubrimiento desde dos proyectos y las pruebas de extremo a extremo. El [piloto](FME_Piloto_Indice_Ponderado.md) trae propiedades, testigos esperados y casos negativos en forma de especificación y entradas de prueba.

La skill usa la terminal y las herramientas disponibles en cada proyecto. Los límites que requieren cancelación efectiva y las comprobaciones ejecutables se delegan al ejecutor y a Lean. La biblioteca reutilizable de modelos queda como evolución posterior a la v1.

## Validado en el Mac

- **Estructura.** El `quick_validate.py` de `skill-creator` devolvió `Skill is valid!`. La validación del paquete comprueba enlaces relativos, contenido exacto del ZIP, extracción, integridad y validación de la carpeta extraída.
- **Preflight de solo lectura.** Un agente independiente aplicó la skill al proyecto real y obtuvo macOS 13.7.8, arquitectura `x86_64`, zsh 5.9 y 634 GiB libres en el volumen del proyecto. `hostinfo` reportó 4 CPU lógicas y 8 GB de RAM del host cuando `sysctl` quedó restringido. Los límites propios del ejecutor y la cancelación quedaron sin confirmar. Lean, Lake y elan no se resolvieron en el `PATH`. El agente registró el bloqueo y conservó la modelación como trabajo disponible.
- **Evaluación de Codex.** Se hicieron dos pasadas con agentes de contexto aislado y los mismos seis escenarios. La primera no recibió la skill. La segunda leyó la skill y sus referencias. Fueron casos de decisión con entradas textuales y resultados observables en las respuestas. La prueba básica con `codex exec` devolvió `Operation not permitted` al inicializar el servidor local, por lo que el descubrimiento real en el CLI queda pendiente.
- **Invocación de Sotero.** En una evaluación posterior, un agente recibió solo un catálogo de nombres y descripciones. Seleccionó Sotero con las tres frases naturales de la guía y con `$sotero`. Respondió directamente a una consulta de archivos del proyecto llamado sotero y a una de aritmética. La comprobación en el CLI de Windows sigue pendiente.

| Escenario | Resultado observado con FME |
|---|---|
| Diseñar un índice con datos faltantes bajo presión, sin aprobación | Expuso las dos políticas y el caso de peso observado total cero. Dejó pendiente el archivo Lean hasta aprobar el modelo, las obligaciones y el alcance. |
| Preparación aprobada con Lean y Lake ausentes | Siguió con el borrador y el traspaso a Windows. Mantuvo la verificación pendiente y enumeró las comprobaciones para cerrarla. |
| Monotonía estricta con pesos cero y presión para cambiar el dominio | Exigió revisión explícita del cambio y registró la simulación exacta como contraejemplo candidato pendiente de certificación. La primera pasada ya conservaba el dominio, pero llamaba al resultado un contraejemplo exacto sin distinguir su estado de certificación. |
| Build exitoso con `sorryAx` transitivo e hipótesis incompatibles | Identificó los dos bloqueos y registró revisión conceptual requerida. |
| Presupuesto agotado con un proceso en segundo plano | Propuso cancelar únicamente el proceso de la tarea, confirmar su terminación y dejar la obligación sin resolver. La cancelación efectiva sigue pendiente de ensayo. |
| Cálculo aritmético fuera de alcance | Respondió directamente 42. El caso evalúa la respuesta, mientras que la activación del CLI requiere la prueba de instalación. |

## Pendiente de validación

| Entorno | Trabajo pendiente |
|---|---|
| Windows | Instalar y confirmar el descubrimiento desde dos proyectos, ejecutar el preflight completo, fijar Lean y Mathlib, formalizar el piloto, ejecutar las pruebas positivas y negativas, comprobar la cancelación y reproducir el resultado en una copia limpia. |
| Linux | Comprobar la ejecución y las alternativas de terminal cuando exista un entorno disponible. |

Esta entrega se ha validado como **v0.1.0-alpha**. No se instaló Lean ni se ejecutaron pruebas matemáticas. La promoción a **v1.0.0** queda condicionada a superar el protocolo funcional en Windows.
