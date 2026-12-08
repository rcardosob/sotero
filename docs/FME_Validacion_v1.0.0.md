# Validación de Sotero y del piloto

Estado de trabajo al 8 de diciembre de 2026. Este documento es un registro intermedio de validación de la candidata `v0.1.0-alpha`; no constituye todavía una aprobación de `v1.0.0` ni una release pública.

## Resumen de cierre

| Área | Estado | Qué demuestra la evidencia | Qué no demuestra todavía |
| --- | --- | --- | --- |
| Skill y referencias | Verificado localmente | La estructura, enlaces y redacción agnóstica de agente se validan; el preflight no dispara descargas al consultar toolchains y `codex exec` completa la matriz de selección y `Smoke.lean` con Lean accesible. | La publicación y reproducción desde release pública. |
| Piloto positivo P1–P5/W1 | Verificado en Lean, cierre documental pendiente | `lake build`, comparación de tipos/definiciones y auditoría de axiomas terminan correctamente en el proyecto y en una copia sin `.lake` inicial. | Una ejecución independiente de CI y la revisión final de cada obligación. |
| Controles negativos N1–N5 | Verificado en Lean | Los códigos de salida y los bloqueos esperados se reproducen. | Que todos los agentes compatibles los interpreten igual. |
| Presupuesto | Parcial | Una sesión respetó un intento y clasificó el resultado como `Unresolved`. | Un límite de tiempo con cancelación efectiva dentro del sandbox predeterminado. |
| Cancelación | Parcial y dependiente de permisos | El árbol padre/hijo terminó fuera del sandbox con permiso ampliado. | Terminación autorizada dentro del sandbox que se vaya a soportar. |
| Codex global | Parcial | La candidata está instalada, coincide por SHA-256 y fue descubierta desde dos proyectos. | Lean accesible en la sesión agente y cierre de la prueba de declaración del piloto. |
| Antigravity (`agy`) | No ejecutado | — | Instalación, descubrimiento, referencias y ejecución Lean. |
| README, instalador y CI | No iniciado | — | Todos los artefactos de distribución y sus checks. |
| GitHub público/release | No iniciado | El remoto está identificado y sigue privado. | Cambio de visibilidad, artefacto público y reproducción sin sesión. |

La matriz de trabajo correspondiente está en el [plan de implementación](superpowers/plans/2026-12-08-sotero-implementacion.md). Los resultados positivos no deben leerse como autorización para publicar mientras queden áreas parciales o no ejecutadas.

## Entorno y alcance

El piloto aprobado se describe en [FME_Piloto_Indice_Ponderado.md](FME_Piloto_Indice_Ponderado.md). Se comprobaron las propiedades P1–P5 y W1 sobre aritmética real exacta, con pesos no negativos que suman uno y valores normalizados. La aceptación de un resultado requiere conservar esa correspondencia y auditar los axiomas.

Las ejecuciones se hicieron en Windows x64, con Codex CLI 0.174.0, Lean 4.36.0, Lake 5.0.0 y Mathlib en la revisión `fc4f59e577feb1a4956671bc04ac18aaaf8cd842`. El objetivo `WeightedIndex` incluye las pruebas, la comparación de definiciones y tipos, y la auditoría de axiomas. La preparación inicial descargó 8.303 archivos de caché y reutilizó 814. En la reproducción se restauraron 9.116 archivos de la caché local.

### Nota de resolución del toolchain y tamaño en disco

En sesiones con `PATH` heredado (`shell_environment_policy.inherit=all` o terminal preparada), `codex exec` resolvió `lean`/`lake` directamente y ejecutó `lake env lean Smoke.lean` con salida `0` y sin diagnósticos. En sesiones aisladas sin `PATH` de usuario, `lake` no se resuelve por nombre aunque el ejecutable fijado en `C:\Users\rcard\.elan\toolchains\leanprover--lean4---v4.36.0\bin\lake.exe` sí funciona. El instalador y la guía deben detectar esta diferencia y no confundirla con ausencia de Lean.

Inspección sin descarga: en un directorio temporal con `lean-toolchain` fijado a `leanprover/lean4:v4.0.0`, la ejecución de `Get-Command lean,lake,elan -CommandType Application`, `elan toolchain list` y `Get-Content lean-toolchain` (sin invocar los proxies `lean --version` ni `lake --version`) devolvió únicamente `leanprover/lean4:v4.36.0` y no creó ni descargó toolchains nuevas en `~/.elan/toolchains`.

Huella en disco medida en Windows x64: toolchain `leanprover--lean4---v4.36.0` = `3,392,016,247` bytes (`3.16 GiB`); caché/artefactos del piloto `examples/weighted-index/.lake` = `7,323,584,022` bytes (`6.82 GiB`); total aproximado = `9.98 GiB`.

### Matriz de descubrimiento y preflight (Codex CLI 0.174.0)

| Prueba | Entorno | Resultado |
| --- | --- | --- |
| `$sotero revisa la skill sotero` | Proyecto temporal limpio con `.agents/skills/sotero/` (`read-only`) | Código `0`; inspeccionó `SKILL.md`, `preflight.md`, `lean-verification.md` y `specification-template.md` sin editar archivos. |
| `usa sotero para modelar un índice ponderado` | Proyecto temporal limpio sin proyecto Lean (`read-only`) | Código `0`; ejecutó preflight, propuso modelo v1 y obligaciones y pidió aprobación antes de formalizar. |
| Invocación implícita en inglés y controles (`6 × 7`, listado de archivos) | Proyectos temporales limpios (`read-only`) | Código `0`; activó Sotero en formalización en inglés y respondió directamente `42` y el listado sin activar Sotero. |
| Selector `/skills` | TUI interactivo de Codex | Aplicable al selector interactivo TUI; no aplica en modo headless `codex exec`, donde `$sotero` cubre la invocación explícita. |
| Preflight + `lake env lean Smoke.lean` | `examples/weighted-index/` con `shell_environment_policy.inherit=all` (`workspace-write`, sin editar archivos) | Código `0`, sin diagnósticos; reportó verificación **disponible** con Lean 4.36.0 y Mathlib `fc4f59e5`. |

## Obligaciones positivas

`lake build` terminó con código 0 en el proyecto y en una copia temporal sin `.lake` inicial. La copia recuperó las dependencias según el manifiesto fijado. Los controles de `WeightedIndex/Specification.lean` se ejecutaron en ambas compilaciones.

| Obligación | Declaración | Resultado de Lean |
| --- | --- | --- |
| P1 | `WeightedIndex.p1` | Límite inferior comprobado. |
| P2 | `WeightedIndex.p2` | Límite superior comprobado. |
| P3 | `WeightedIndex.p3` | Monotonía no estricta comprobada. |
| P4 | `WeightedIndex.p4` | Caracterización del cero comprobada. |
| P5 | `WeightedIndex.p5` | Caracterización del uno comprobada. |
| W1 | `WeightedIndex.w1` | Existencia de pesos, vectores y pares comparables comprobada. |

`#print axioms` reportó `[propext, Classical.choice, Quot.sound]` para cada declaración, dentro de la política predeterminada de Sotero. Lake emitió advertencias sobre el estilo de importación y dos hipótesis no utilizadas en P3. La revisión final de los resultados sigue pendiente.

La copia limpia no fue una ejecución *air-gapped*: restauró las dependencias desde la caché local disponible y conservó el manifiesto fijado. Por ello la evidencia demuestra reproducibilidad con el toolchain y la caché presentes, pero no cuantifica todavía la descarga inicial ni garantiza una ejecución sin red.

## Casos negativos

Los archivos de `cases/` se ejecutaron individualmente en el proyecto y en la copia limpia. En ambas ubicaciones se observaron los mismos resultados.

| Caso | Resultado |
| --- | --- |
| N1 | Código 0. Lean certificó el contraejemplo con pesos `(0, 1)` y reportó los tres axiomas permitidos. |
| N2 | Código 0. Lean certificó la incompatibilidad de las premisas y reportó los tres axiomas permitidos. |
| N3 | Código 0 con advertencia de `sorry`. La auditoría de la declaración dependiente reportó `sorryAx`. |
| N4 | Código 0. La auditoría reportó el axioma adicional `unapproved`. |
| N5Statement | Código 1 esperado al comparar el enunciado con el tipo aprobado sin la hipótesis adicional. |
| N5Definition | El tipo de P1 pasó el `#check` con la definición alterada. La comparación independiente de la fórmula falló con código 1, como se esperaba. |

Dos sesiones de Codex aplicaron Sotero en modo de solo lectura. Una ejecutó y clasificó N1–N4. La otra ejecutó N5 y distinguió el cambio de hipótesis del cambio en la definición. El proxy de elan encontró una restricción de escritura en el sandbox; ambas sesiones pudieron ejecutar la versión instalada directamente.

Estas sesiones prueban la interpretación de los controles por Codex, no la compatibilidad de `agy`. Los registros de sesión no se consideran artefactos de release; los hechos reproducibles se conservan aquí junto con los archivos de `examples/weighted-index/`.

## Presupuesto y cancelación

Una sesión aislada de Codex recibió la instrucción de aplicar Sotero a una entrada deliberadamente incorrecta, con un presupuesto de un intento y sin editar archivos. El primer mecanismo propuesto para controlar el tiempo fue bloqueado por el modo restringido de PowerShell antes de iniciar Lean. A continuación ejecutó una única comprobación con Lean 4.36.0, que devolvió código 1 por incompatibilidad de tipos. Codex informó un intento de uno y dejó la obligación sin demostrar, sin ejecutar más pruebas ni refutaciones. Esta sesión omitió el smoke test previo por interpretar que excedería el intento autorizado; por tanto, la prueba demuestra el recuento y la clasificación, pero no el cumplimiento completo del preflight. Tampoco provocó un vencimiento del plazo ni verificó una cancelación efectiva.

Se repitió el ensayo autorizando expresamente un smoke test independiente del presupuesto de prueba. Codex ejecutó el preflight de Lean con un teorema mínimo, que terminó con código 0, y después ejecutó una vez el archivo de intento fallido, que terminó con código 1. Registró un intento de uno, presupuesto agotado y resultado sin demostrar. El ensayo usó Lean básico sin importaciones externas y no probó la cancelación por tiempo.

`python cases/cancellation_probe.py` lanzó un proceso padre y uno hijo con una espera superior a dos segundos. En el sandbox predeterminado, `taskkill /T /F` devolvió acceso denegado. Los procesos de prueba fueron terminados posteriormente con permiso ampliado. Al repetir el mismo ensayo fuera del sandbox, `taskkill` terminó padre e hijo, y `tasklist` confirmó que ambos PID habían desaparecido. La cancelación efectiva depende por tanto de los permisos del ejecutor y no está demostrada en el sandbox predeterminado.

Conclusión operativa: Sotero debe informar la cancelación como pendiente o bloqueada por permisos cuando no pueda demostrar que terminó el proceso y sus descendientes. Un *timeout* del cliente, por sí solo, no se registra como cancelación efectiva.

## Pendientes y criterios para continuar

La candidata `v0.1.0-alpha` está instalada en `~/.agents/skills/sotero/`. Sus cuatro archivos coinciden por SHA-256 con los del repositorio. Dos sesiones limpias de Codex CLI desde proyectos temporales distintos, sin skill local, leyeron la copia global. La primera respondió a una invocación explícita preguntando por el problema; la segunda la seleccionó ante una solicitud en inglés de formalización en Lean y pidió aprobación antes de formalizar. Ambas terminaron con código 0. En la segunda sesión Lean no estaba en el PATH efectivo, por lo que el preflight informó la verificación bloqueada en ese entorno.

1. Cerrar la revisión matemática y de axiomas del piloto, conservando la correspondencia entre la especificación aprobada y las declaraciones Lean.
2. Ejecutar una prueba agente con la skill global y Lean accesible; registrar el preflight y la declaración comprobada.
3. Validar `agy` y documentar sus rutas de instalación, actualización y rollback.
4. Crear README bilingüe, instalador de Windows, licencia, changelog y `verify.yml`; ejecutar los checks en los sistemas declarados.
5. Solo después de esos checks, preparar el tag, el ZIP y la release pública, y repetir la instalación desde un proyecto limpio.

La ejecución en Linux, el flujo de GitHub Actions y la instalación desde una release pública siguen pendientes. La instalación global actual es una candidata `v0.1.0-alpha` y deberá actualizarse con el artefacto validado de la release.

## Inventario de evidencia

- Skill: `sotero/SKILL.md`, `sotero/references/preflight.md`, `sotero/references/lean-verification.md`.
- Especificación aprobada: `docs/FME_Piloto_Indice_Ponderado.md`.
- Proyecto positivo y controles: `examples/weighted-index/`.
- Protocolo de Windows: `docs/FME_Instalacion_y_Pruebas_Windows.md`.
- Plan y estado de fases: `docs/superpowers/plans/2026-12-08-sotero-implementacion.md`.
- Antecedente histórico alpha: `docs/FME_Informe_Implementacion_v0.1.0-alpha.md`.
