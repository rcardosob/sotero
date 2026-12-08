# Formal Mathematical Engineering (FME)
## Design brief para Codex CLI | v0.1

**Estado:** propuesta conceptual para revisión. No constituye todavía una Skill instalada ni una autorización para implementar código.

## 1. Encargo a Codex

Actúa como arquitecto de una Agent Skill reutilizable para Codex CLI. Utiliza `$skill-creator` para orientar el diseño de una Skill llamada provisionalmente `formal-mathematical-engineering`.

Primero revisa las capacidades y convenciones de la versión local de Codex, la ubicación de sus Skills y la disponibilidad de Lean 4, Lake, elan y Mathlib. Realiza únicamente inspecciones no destructivas. Presenta una propuesta de diseño, alcance, estructura, dependencias, criterios de aceptación y pruebas; solicita aprobación antes de crear o instalar archivos, dependencias o scripts.

La Skill debe poder utilizarse en múltiples repositorios, con instalación a nivel de usuario cuando el diseño haya sido validado. Los modelos y demostraciones particulares deben permanecer en el repositorio del proyecto correspondiente.

## 2. Propósito

Establecer una metodología humano–LLM–Lean para transformar problemas del mundo real en representaciones matemáticas con propiedades explícitamente demostradas y auditables. Aplicable a modelos matemáticos, indicadores, economía, finanzas, optimización, algoritmos y sistemas de decisión, entre otros dominios.

El humano aporta intención y conocimiento del dominio; el LLM propone modelos, formaliza y construye pruebas; Lean comprueba deductivamente las demostraciones. La verificación formal no sustituye la validación empírica ni garantiza por sí misma que la formalización represente correctamente el problema original.

## 3. Metodología obligatoria

| Fase | Actividad | Responsables | Resultado |
|---|---|---|---|
| 1 | Identificar y conceptualizar el problema | Humano + LLM | Propósito, contexto, alcance y objetivos |
| 2 | Definir el problema en lenguaje natural | Humano + LLM | Especificación, condiciones y criterios de éxito |
| 3 | Abstraer y formular matemáticamente | Humano + LLM | Variables, dominios, unidades, ecuaciones, restricciones, supuestos y propiedades a demostrar |
| 4 | Formalizar y construir demostraciones en Lean | LLM + Lean | Definiciones, enunciados y pruebas en archivos `.lean` |
| 5 | Verificar, diagnosticar e iterar | LLM + Lean | Evidencia de verificación, refutación o resultado no resuelto |
| 6 | Consolidar y entregar | LLM + Humano | Modelo, pruebas, trazabilidad y aprobación final |

Las fases 1–3 son colaborativas. Antes de iniciar la fase 4, obtener aprobación explícita de la especificación matemática, las obligaciones de demostración y el alcance de autonomía. Permitir comenzar desde una fase avanzada si existe evidencia suficiente y se confirma el alcance.

## 4. Ciclo autónomo (fases 4–5)

1. Traducir la especificación aprobada a Lean 4 y verificar que definiciones y enunciados preserven su significado.
2. Consultar la biblioteca matemática disponible y generar las demostraciones.
3. Ejecutar Lean mediante la terminal (preferentemente con Lake para proyectos que lo utilicen).
4. Interpretar diagnósticos, obligaciones pendientes y posibles contraejemplos.
5. Corregir pruebas, tácticas o formalizaciones equivalentes sin alterar el significado aprobado; ejecutar nuevamente.
6. Auditar las dependencias axiomáticas y comprobar todas las obligaciones aprobadas.
7. Finalizar al cumplir los criterios de aceptación, detectar una contradicción o contraejemplo pertinente, necesitar revisión conceptual o agotar el presupuesto autorizado de recursos.

El ciclo debe evitar repeticiones improductivas, registrar cambios significativos y distinguir errores de formalización, errores de entorno y dificultades de demostración.

## 5. Invariantes de integridad

- No cambiar supuestos, dominios, restricciones, objetivos ni enunciados aprobados sin intervención humana.
- No debilitar una propiedad, restringir artificialmente su dominio ni introducir hipótesis para forzar una prueba.
- No aceptar `sorry`, `admit`, axiomas ad hoc ni otras vías para eludir las obligaciones. Auditar dependencias transitivas y documentar los axiomas estándar o adicionales utilizados; definir una política explícita de axiomas permitidos.
- Comprobar satisfacibilidad o no vacuidad de las hipótesis cuando sea relevante; una implicación demostrable con premisas imposibles no satisface el objetivo de validación.
- No tratar una compilación exitosa como evidencia suficiente: verificar que los teoremas corresponden a las propiedades aprobadas y que las pruebas están completas.
- No confundir una prueba no encontrada con una proposición falsa. Un contraejemplo computacional no certificado es evidencia candidata, no refutación formal.
- Nunca afirmar validación empírica a partir de una prueba formal. No afirmar corrección de una implementación externa sin evidencia específica de correspondencia.
- Definir límites de iteraciones, recursos y condiciones de escalamiento antes de comenzar el ciclo autónomo.

## 6. Entregables por proyecto

Mantener una trazabilidad proporcional al problema, sin burocracia innecesaria:

- Especificación del problema y representación matemática aprobada.
- Matriz de obligaciones de demostración, vinculada con los enunciados Lean.
- Archivos Lean y configuración reproducible (versiones de herramientas y dependencias).
- Registro de resultados: demostrado, refutado, no resuelto o revisión conceptual requerida. Registrar fallos de infraestructura separadamente.
- Evidencia de ejecución y auditoría de axiomas.
- Informe final de propiedades verificadas, alcance, limitaciones y pasos de implementación.

Cuando exista una implementación en Python, TypeScript u otro lenguaje, definir por separado la estrategia para comprobar su correspondencia con el modelo, incluyendo el tratamiento de precisión numérica. Las pruebas convencionales no equivalen a una demostración universal de equivalencia.

## 7. Alcance de la primera versión

Priorizar una Skill metodológica: `SKILL.md` conciso, referencias y plantillas únicamente cuando aporten valor. Utilizar inicialmente las capacidades nativas de Codex y la terminal para el ciclo de Lean. Evaluar scripts de auditoría o automatización solo si son necesarios para obtener resultados reproducibles. No asumir que hace falta MCP, un orquestador propio o una base de datos.

Proponer una estrategia de evaluación con casos positivos, contraejemplos, premisas incompatibles, pruebas incompletas, intentos de debilitar enunciados y agotamiento del presupuesto. Como primer ejemplo, considerar un índice compuesto por suma ponderada de variables normalizadas, demostrando acotación, monotonía y condiciones extremas bajo hipótesis explícitas.

## 8. Resultado esperado de esta primera sesión

Entregar un plan de arquitectura y desarrollo, ubicación propuesta de la Skill, preflight del entorno, decisiones técnicas pendientes, estrategia de evaluación y criterios de aceptación. No implementar ni instalar hasta recibir autorización expresa del usuario. No descartar ni modificar la metodología de seis fases sin discutirlo previamente.
