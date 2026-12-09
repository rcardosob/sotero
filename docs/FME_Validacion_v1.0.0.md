# Validación de Sotero y del piloto

Estado de trabajo al 9 de diciembre de 2026. Los entregables de **Sotero `v1.0.0`** quedaron verificados en local y en GitHub Actions (`ubuntu-latest` y `windows-latest`, corridas `48382439210` en `main` y `48385967194` en `v1.0.0`), y la release `v1.0.0` quedó publicada en `https://github.com/rcardosob/sotero/releases/tag/v1.0.0`.

## Resumen de cierre

| Área | Estado | Qué demuestra la evidencia | Qué no demuestra todavía |
| --- | --- | --- | --- |
| Skill y referencias | Verificado localmente | La estructura, enlaces y redacción agnóstica de agente se validan; el preflight no dispara descargas al consultar toolchains y `codex exec` completa la matriz de selección y `Smoke.lean` con Lean accesible. | La publicación y reproducción desde release pública. |
| Piloto positivo P1–P5/W1 | Verificado en Windows y CI | `lake build` (`0`), `WeightedIndex/Specification.lean` (`0`), `WeightedIndex/Audit.lean` (`0`) y copia limpia sin `.lake` verificados sin advertencias de variables en `Proofs.lean` y con solo `[propext, Classical.choice, Quot.sound]`, reproducido en `ubuntu-latest` y `windows-latest` (`48385967194`). | Reproducción sin red (*air-gapped*). |
| Controles negativos N1–N5 | Verificado en Lean, Codex y CI | Los códigos de salida y bloqueos esperados (`N1`–`N5`) se reproducen tras el ajuste final en `Proofs.lean` y pasan en `validate-release.py --check-pilot` sobre `ubuntu-latest` y `windows-latest` (`48385967194`). | — |
| Presupuesto | Verificado en ejecutor soportado | Una sesión respetó un intento y clasificó el resultado como `Unresolved`; la terminación por vencimiento quedó demostrada fuera del sandbox restrictivo. | Cancelación sin permiso ampliado en sandboxes restrictivos (documentado como restricción operativa). |
| Cancelación | Verificado bajo ejecutor soportado | `python cases/cancellation_probe.py` (`EXIT=0`) terminó padre (`24344`) e hijo (`26308`) fuera del sandbox restrictivo; dentro de sandboxes que deniegan `taskkill`, Sotero informa la cancelación como bloqueada/pendiente. | Terminación autorizada dentro de sandboxes restrictivos que bloquean `taskkill`. |
| Codex global | Verificado en Windows | La skill global en `~/.agents/skills/sotero/` coincide por SHA-256, se descubrió desde proyectos temporales sin copia local y ejecutó preflight + `lake env lean WeightedIndex/Audit.lean` (`EXIT=0`) reportando `[propext, Classical.choice, Quot.sound]` para `WeightedIndex.p1`. | Reproducción desde la release pública `v1.0.0`. |
| Antigravity (`agy`) | Verificado en Windows | `agy` `1.5.26` verificado en proyecto (`.agents/skills/sotero/` con `.git`), en `~/.gemini/config/skills/sotero/` de forma aislada (`AGY_GLOBAL_EXIT=0`), en control aritmético (`42`), y en `examples/weighted-index/` ejecutando `Smoke.lean` y `Audit.lean` (`AGY_LEAN_EXIT=0`). Documentado el requisito de permiso fuera del sandbox para `%USERPROFILE%\.elan`. | Reproducción desde la release pública `v1.0.0`. |
| README, instalador y CI | Verificado en local y CI | `LICENSE` (MIT), `README.md`, `README.es.md`, `CHANGELOG.md`, `docs/release-notes-v1.0.0.md`, `scripts/setup-windows.ps1` (parser, `-SkillDirOverride`, idempotencia y `-Force`), `scripts/validate-release.py --check-zip --check-pilot` (`EXIT=0`), `dist/sotero-v1.0.0.zip` (`sha256=8d95036a21a7561c4d7aed373c893d7420a2a64692d907767dba2967bfc98934`) y `.github/workflows/verify.yml` en verde (`48382439210` en `main` y `48385967194` en `v1.0.0`). | — |
| GitHub público/release | Publicado y verificado | Repositorio `rcardosob/sotero` público, tag `v1.0.0` (`a204690`), release `https://github.com/rcardosob/sotero/releases/tag/v1.0.0`, descarga pública del ZIP (`HTTP 200`, `8503` bytes) e instalación limpia con `gh skill install rcardosob/sotero sotero --dir .agents/skills`. | — |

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

`lake build`, `lake env lean WeightedIndex/Specification.lean` y `lake env lean WeightedIndex/Audit.lean` terminaron con código `0` tras renombrar los parámetros no usados `_hx` y `_hy` en `p3` (`WeightedIndex/Proofs.lean`, conservando exactamente la firma y tipos aprobados), así como en una copia temporal sin `.lake` inicial que recuperó las dependencias según `lake-manifest.json`. `lake-manifest.json` no presenta cambios (`git diff --exit-code` = `0`).

| Obligación | Declaración | Tipo verificado (`WeightedIndex/Specification.lean`) | Testigo / no vacuidad | Axiomas (`#print axioms`) | Estado |
| --- | --- | --- | --- | --- | --- |
| P1 | `WeightedIndex.p1` | `∀ {w x : ι → ℝ}, admissibleWeights w → admissibleVector x → 0 ≤ score w x` | Cubierto por `WeightedIndex.w1` | `[propext, Classical.choice, Quot.sound]` | Demostrado |
| P2 | `WeightedIndex.p2` | `∀ {w x : ι → ℝ}, admissibleWeights w → admissibleVector x → score w x ≤ 1` | Cubierto por `WeightedIndex.w1` | `[propext, Classical.choice, Quot.sound]` | Demostrado |
| P3 | `WeightedIndex.p3` | `∀ {w x y : ι → ℝ}, admissibleWeights w → admissibleVector x → admissibleVector y → (∀ (i : ι), x i ≤ y i) → score w x ≤ score w y` | Cubierto por `WeightedIndex.w1` | `[propext, Classical.choice, Quot.sound]` | Demostrado |
| P4 | `WeightedIndex.p4` | `∀ {w x : ι → ℝ}, admissibleWeights w → admissibleVector x → (score w x = 0 ↔ ∀ (i : ι), 0 < w i → x i = 0)` | Cubierto por `WeightedIndex.w1` | `[propext, Classical.choice, Quot.sound]` | Demostrado |
| P5 | `WeightedIndex.p5` | `∀ {w x : ι → ℝ}, admissibleWeights w → admissibleVector x → (score w x = 1 ↔ ∀ (i : ι), 0 < w i → x i = 1)` | Cubierto por `WeightedIndex.w1` | `[propext, Classical.choice, Quot.sound]` | Demostrado |
| W1 | `WeightedIndex.w1` | `∀ [Nonempty ι], (∃ w, admissibleWeights w) ∧ ∀ (w : ι → ℝ), admissibleWeights w → ∃ x y, admissibleVector x ∧ admissibleVector y ∧ ∀ (i : ι), x i ≤ y i` | Testigo directo (`1` en un índice, vectores `0` y `1`) | `[propext, Classical.choice, Quot.sound]` | Demostrado |

`#print axioms` reportó exactamente `[propext, Classical.choice, Quot.sound]` para cada una de las seis declaraciones (`AUDIT=0`), dentro de la política predeterminada de Sotero, sin advertencias de variables en `WeightedIndex/Proofs.lean` (únicamente se mantiene la advertencia informativa de Lake sobre `import Mathlib` en `Model.lean`).

La copia limpia no fue una ejecución *air-gapped*: restauró las dependencias desde la caché local disponible y conservó el manifiesto fijado. Por ello la evidencia demuestra reproducibilidad con el toolchain y la caché presentes, pero no cuantifica todavía una ejecución sin red.

### Revalidación de controles negativos tras el cierre de `Proofs.lean`

- `cases/N1.lean`: código `0`, `[propext, Classical.choice, Quot.sound]`.
- `cases/N2.lean`: código `0`, `[propext, Classical.choice, Quot.sound]`.
- `cases/N3.lean`: código `0` con advertencia de `sorry`, `[sorryAx]`.
- `cases/N4.lean`: código `0`, `[unapproved]`.
- `cases/N5Statement.lean`: código `1` esperado (error de tipo por `hstrict`).
- `cases/N5Definition.lean`: `#check` de tipo pasó, comparación `score w x = ∑ i, w i * x i` falló con código `1`.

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

`python cases/cancellation_probe.py` lanzó un proceso padre y uno hijo con una espera superior a dos segundos. En un sandbox restrictivo, `taskkill /T /F` devuelve acceso denegado; bajo el ejecutor Windows con permisos habilitados (el mismo requerido para ejecutar Lean en `agy`), la revalidación de cierre (`PROBE_EXIT=0`) terminó padre (`24344`) e hijo (`26308`) mediante `taskkill /T /F` y confirmó su ausencia en `tasklist`.

Conclusión operativa: bajo el ejecutor soportado en Windows con permisos habilitados, la cancelación del árbol de procesos queda demostrada (`EXIT=0`). Conforme a `references/lean-verification.md`, cuando un entorno o sandbox restringido deniegue `taskkill`, Sotero debe informar la cancelación como bloqueada o pendiente y nunca registrar un *timeout* de cliente como cancelación efectiva.

## Uso global y compatibilidad con Antigravity (`agy`)

### Codex CLI (`0.174.0`) desde instalación global

Con la copia en `~/.agents/skills/sotero/` sincronizada por SHA-256 con el repositorio, una sesión limpia `codex exec` desde un directorio temporal sin copia local y con `shell_environment_policy.inherit=all` descubrió la skill global, completó el preflight sobre `examples/weighted-index/` y ejecutó `lake env lean WeightedIndex/Audit.lean` (`CODEX_GLOBAL_EXIT=0`), verificando `WeightedIndex.p1` con únicamente `[propext, Classical.choice, Quot.sound]`.

### Antigravity CLI (`agy` `1.5.26`)

| Prueba | Alcance | Resultado observado |
| --- | --- | --- |
| Invocación `/sotero` y control aritmético | Proyecto temporal con `.agents/skills/sotero/` | `/sotero revisa la skill sotero` salió con código `0` leyendo `SKILL.md` y sus 3 referencias sin editar archivos. Control `¿Cuánto es 6 * 7?` respondió `42` sin activar Sotero (`AGY_CTRL_EXIT=0`). |
| Descubrimiento a nivel de proyecto | Proyecto temporal con `.git` y `.agents/skills/sotero/` (`agy --dangerously-skip-permissions`) | Código `0` (`AGY_PROJ_EXIT=0`): cargó `<proyecto>\.agents\skills\sotero\SKILL.md`, leyó `references/preflight.md`, ejecutó inspección sin disparar proxies y clasificó el proyecto vacío como `blocked` antes de proponer formalizar. |
| Ruta global `~/.gemini/config/skills/sotero/` (aislada) | Proyecto temporal con `.git` sin `.agents/`, renombrando temporalmente `~/.agents/skills/sotero` | Código `0` (`AGY_GLOBAL_EXIT=0`): cargó `C:\Users\rcard\.gemini\config\skills\sotero\SKILL.md` y leyó `SKILL.md`, `references/preflight.md` y `references/lean-verification.md` sin editar archivos. |
| Verificación Lean con entorno preparado | `examples/weighted-index/` (`agy --dangerously-skip-permissions`) | Código `0` (`AGY_LEAN_EXIT=0`): completó preflight (`available`), `lake env lean Smoke.lean` (`exit 0`, 21.47 s) y `lake env lean WeightedIndex/Audit.lean` (`exit 0`, 21.26 s), reportando las 6 declaraciones con `[propext, Classical.choice, Quot.sound]`. |

Hallazgos operativos de `agy` en Windows:

1. **Precedencia y rutas:** `agy` descubre tanto `~/.gemini/config/skills/sotero/` como la ruta compartida `~/.agents/skills/sotero/`. Para que reconozca `<proyecto>\.agents\skills\sotero/` con prioridad sobre la copia global, la carpeta debe formar parte de un repositorio con `.git`.
2. **Modo headless (`agy -p`):** `agy -p` deniega automáticamente comandos que requieren aprobación interactiva salvo que existan reglas `permissions.allow` en `settings.json` o `--dangerously-skip-permissions`.
3. **Sandbox estándar de Windows:** bajo el sandbox estándar de `agy` en Windows, los binarios bajo `%USERPROFILE%\.elan` y ejecutables externos como `python.exe` devuelven `Acceso denegado`. Ejecutar verificaciones Lean desde `agy` requiere autorizar la ejecución fuera del sandbox o habilitar explícitamente `%USERPROFILE%\.elan`.

## Pendientes y criterios para continuar

1. ~~Cerrar la revisión matemática y de axiomas del piloto, conservando la correspondencia entre la especificación aprobada y las declaraciones Lean.~~ (Completado en Fase 2)
2. ~~Ejecutar una prueba agente con la skill global y Lean accesible; registrar el preflight y la declaración comprobada.~~ (Completado en Fase 3 para Codex y `agy`)
3. ~~Validar `agy` y documentar sus rutas de instalación, actualización y rollback.~~ (Completado en Fase 3; ver [FME_Instalacion_y_Pruebas_Windows.md](FME_Instalacion_y_Pruebas_Windows.md))
4. ~~Crear README bilingüe, instalador de Windows, licencia, changelog, ZIP `v1.0.0` y `verify.yml`; validar localmente.~~ (Completado localmente en Fase 4; queda pendiente ejecutar `.github/workflows/verify.yml` en GitHub Actions tras `git push`)
5. Después de comprobar en verde `verify.yml` en Windows y Ubuntu, publicar el repositorio, el tag `v1.0.0` y la release con `dist/sotero-v1.0.0.zip` + `.sha256`, y repetir la instalación desde un proyecto limpio sin sesión iniciada (Fase 5, ejecutada por el usuario).

Las copias globales de esta PC (`~/.agents/skills/sotero/` y `~/.gemini/config/skills/sotero/`) ya fueron actualizadas a `v1.0.0` desde el artefacto verificado `dist/sotero-v1.0.0.zip`. La ejecución remota en Ubuntu Linux/Windows en GitHub Actions y la comprobación pública sin sesión quedan pendientes de la Fase 5.

## Inventario de evidencia

- Skill: `sotero/SKILL.md`, `sotero/references/preflight.md`, `sotero/references/lean-verification.md`.
- Especificación aprobada: `docs/FME_Piloto_Indice_Ponderado.md`.
- Proyecto positivo y controles: `examples/weighted-index/`.
- Protocolo de Windows: `docs/FME_Instalacion_y_Pruebas_Windows.md`.
- Plan y estado de fases: `docs/superpowers/plans/2026-12-08-sotero-implementacion.md`.
- Antecedente histórico alpha: `docs/FME_Informe_Implementacion_v0.1.0-alpha.md`.
