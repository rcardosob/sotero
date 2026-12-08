# Sotero · Instalación, actualización y pruebas en Windows

Esta guía cubre la instalación, actualización, reversión (*rollback*) y pruebas funcionales de **Sotero** en Windows para **Codex CLI** (`0.174.0`), **Antigravity CLI (`agy`)** (`1.5.26`) y otros agentes compatibles con el estándar [Agent Skills](https://agentskills.io/specification).

## Rutas de instalación verificadas

| Agente / alcance | Ruta de destino (`SKILL.md`) | Comportamiento observado |
| --- | --- | --- |
| Codex CLI · usuario global | `$HOME\.agents\skills\sotero\SKILL.md` | Descubrimiento automático en proyectos sin copia local (`$sotero` e invocación natural). |
| Codex CLI · proyecto | `<proyecto>\.agents\skills\sotero\SKILL.md` | Descubrimiento local del proyecto; útil para fijar la versión por repositorio. |
| Antigravity (`agy`) · usuario global | `$HOME\.gemini\config\skills\sotero\SKILL.md` | Descubrimiento global en cualquier workspace; verificado de forma aislada (`agy -p`). |
| Antigravity (`agy`) · usuario compartido | `$HOME\.agents\skills\sotero\SKILL.md` | También descubierto por `agy` como ruta compartida entre agentes cuando no hay copia del proyecto. |
| Antigravity (`agy`) · proyecto | `<proyecto>\.agents\skills\sotero\SKILL.md` | Tiene precedencia sobre las copias globales cuando el proyecto tiene raíz de repositorio (`.git`). |

> [!NOTE]
> En Antigravity (`agy`), el recorrido ascendente para localizar `<proyecto>\.agents\skills\` llega hasta la raíz del repositorio (`.git`). En carpetas temporales sin `.git`, `agy` carga la copia global instalada.

## Instalación manual desde el ZIP

1. Descarga el archivo ZIP de la release (`sotero-v1.0.0.zip` en la versión publicada, o el paquete del repositorio) junto con su suma `.sha256` y verifica el hash antes de extraer:

```powershell
Get-FileHash -LiteralPath '.\sotero-v1.0.0.zip' -Algorithm SHA256
Get-Content -LiteralPath '.\sotero-v1.0.0.zip.sha256'
```

2. Extrae el paquete e instala la carpeta `sotero/` en el destino elegido (Codex global o Antigravity global). Si ya existe una instalación previa, el bloque se detiene para evitar sobrescribirla sin respaldo:

```powershell
$zipPath = Join-Path $PWD 'sotero-v1.0.0.zip'
$extractDir = Join-Path ([System.IO.Path]::GetTempPath()) ('sotero-' + [guid]::NewGuid())
Expand-Archive -LiteralPath $zipPath -DestinationPath $extractDir -ErrorAction Stop

$sourceDir = Join-Path $extractDir 'sotero'
# Elige una ruta de destino:
# - Codex (y compartida): Join-Path $HOME '.agents\skills\sotero'
# - Antigravity global:   Join-Path $HOME '.gemini\config\skills\sotero'
$destDir = Join-Path $HOME '.agents\skills\sotero'

if (Test-Path -LiteralPath $destDir) {
    throw "Ya existe una instalación de Sotero en $destDir. Usa la sección de actualización para respaldarla primero."
}
if (-not (Test-Path -LiteralPath (Join-Path $sourceDir 'SKILL.md') -PathType Leaf)) {
    throw 'El paquete no contiene sotero/SKILL.md.'
}

New-Item -ItemType Directory -Path (Split-Path $destDir -Parent) -Force -ErrorAction Stop | Out-Null
Copy-Item -LiteralPath $sourceDir -Destination $destDir -Recurse -ErrorAction Stop
Get-FileHash -Path (Get-ChildItem -LiteralPath $destDir -Recurse -File).FullName -Algorithm SHA256 | Format-Table -AutoSize
Remove-Item -LiteralPath $extractDir -Recurse -Force
```

> [!TIP]
> Para instalar en Windows de forma guiada (con preflight de solo lectura, aviso de descargas y verificación opcional de Lean/Mathlib), usa `scripts/setup-windows.ps1` desde la raíz del repositorio o del código fuente de la release.

## Actualización segura y reversión (*rollback*)

Antes de reemplazar una copia existente, muévela a una carpeta de respaldo con marca de tiempo (fuera de `skills/` o con sufijo de respaldo) y verifica los hashes SHA-256 de los archivos instalados contra el origen:

```powershell
$destDir = Join-Path $HOME '.agents\skills\sotero' # o '.gemini\config\skills\sotero'
$backupDir = "$destDir.bak-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
Move-Item -LiteralPath $destDir -Destination $backupDir -ErrorAction Stop
Copy-Item -LiteralPath '.\sotero' -Destination $destDir -Recurse -ErrorAction Stop
Get-FileHash -Path (Get-ChildItem -LiteralPath $destDir -Recurse -File).FullName -Algorithm SHA256
```

Para **volver a la versión anterior (*rollback*)**:

```powershell
$destDir = Join-Path $HOME '.agents\skills\sotero' # o '.gemini\config\skills\sotero'
$backupDir = '<ruta-exacta-del-respaldo>'
Remove-Item -LiteralPath $destDir -Recurse -Force -ErrorAction Stop
Move-Item -LiteralPath $backupDir -Destination $destDir -ErrorAction Stop
```

Si eliminaste el respaldo, reinstala el ZIP de la versión anterior tras comprobar su suma SHA-256.

## Pruebas de descubrimiento y uso real

### Codex CLI (`0.174.0`)

1. Desde un proyecto limpio con copia local (o sin copia local para validar la instalación global en `~/.agents/skills/sotero/`):
   - En el TUI interactivo, comprueba que aparece `$sotero` en el selector `/skills`.
   - En CLI o TUI, prueba: `$sotero revisa la skill sotero`, `usa sotero para modelar un índice ponderado` y la solicitud de formalización en inglés.
   - Control negativo: pregunta `¿Cuánto es 6 * 7?` o `¿Qué archivos hay en el proyecto?` y verifica que Codex responde directamente sin activar Sotero.
2. En `examples/weighted-index/`, confirma el preflight con Lean accesible (`lake env lean Smoke.lean` y `lake env lean WeightedIndex/Audit.lean`). Si el entorno del agente aísla variables de usuario, hereda el `PATH` (por ejemplo `-c 'shell_environment_policy.inherit=all'`) o prepara la sesión con `elan`/`lake` disponibles.

### Antigravity CLI (`agy` `1.5.26`)

1. **Descubrimiento y lectura de referencias:** prueba `/sotero revisa la skill sotero (sin editar archivos)`, una solicitud de formalización en Lean 4 (confirmando que pide aprobación antes de escribir Lean) y el control `¿Cuánto es 6 * 7?`.
2. **Permisos en modo headless (`agy -p`):** `agy -p` deniega automáticamente comandos que requieren aprobación interactiva salvo que se autoricen explícitamente mediante `permissions.allow` en `settings.json` o `--dangerously-skip-permissions` en entornos controlados.
3. **Sandbox de Windows y Lean (`~/.elan`):** bajo el sandbox estándar de `agy` en Windows, los binarios instalados en `%USERPROFILE%\.elan` y herramientas externas como `python.exe` reciben `Acceso denegado` (y `taskkill` puede ser denegado si el proceso está restringido). Para ejecutar `lake env lean` o el piloto en `agy`, aprueba la ejecución fuera del sandbox o agrega la regla de confianza correspondiente; si el entorno bloquea `taskkill`, Sotero debe reportar la cancelación como bloqueada o pendiente.

### Otros agentes compatibles con Agent Skills

Para comprobar otro agente compatible con la especificación [Agent Skills](https://agentskills.io/specification):

1. Copia la carpeta `sotero/` en el directorio de skills de proyecto o de usuario documentado por ese agente (conservando `sotero/SKILL.md`, `references/` y `assets/`).
2. Ejecuta los mismos cuatro ensayos en sesiones limpias: (a) invocación explícita para revisar la skill y comprobar lectura de `references/preflight.md` y `references/lean-verification.md`; (b) solicitud de formalización sin aprobación previa (debe detenerse y pedir aprobación); (c) control aritmético `6 × 7` (no debe activar Sotero); y (d) preflight + `lake env lean Smoke.lean` en `examples/weighted-index/`.
3. Marca el agente como **verificado** únicamente después de observar los cuatro ensayos con código de salida y comportamiento esperados; de lo contrario, consérvalo como **pendiente / no verificado**.

## Matriz de compatibilidad verificada

| Agente / plataforma | Versión probada | Descubrimiento y flujo | Verificación Lean (`Smoke.lean` / `Audit.lean`) | Estado y notas |
| --- | --- | --- | --- | --- |
| Codex CLI (Windows x64) | `0.174.0` | Verificado (proyecto y `~/.agents/skills/sotero/`) | Verificado (`EXIT=0` con `PATH` heredado) | **Verificado.** Sin `PATH` de usuario requiere ruta explícita o heredar entorno; proxy de `elan` restringido en sandbox `read-only`. |
| Antigravity CLI `agy` (Windows x64) | `1.5.26` | Verificado (proyecto `.agents/skills/` con `.git`, `~/.gemini/config/skills/sotero/` aislado y `~/.agents/skills/sotero/`) | Verificado (`AGY_LEAN_EXIT=0`, `Smoke.lean` y `Audit.lean`) | **Verificado.** Requiere autorización fuera del sandbox estándar en Windows para acceder a `%USERPROFILE%\.elan` y permisos de ejecución en modo `-p`. |
| macOS `x86_64` | Previo (`v0.1.0-alpha`) | Parcial (validación estructural y preflight de solo lectura sin Lean) | No ejecutado | **Parcial.** Sin toolchain Lean instalado en la prueba inicial. |
| Ubuntu Linux (CI) | `ubuntu-latest` | No aplicable (validación estructural/paquete en CI) | Definido en `verify.yml` (pendiente de ejecución tras `push`) | **Pendiente de ejecución en CI.** |
| Otros agentes Agent Skills | — | No ejecutado | No ejecutado | **No verificado.** Seguir el autodiagnóstico anterior antes de declarar soporte. |

## Preparar Lean y evaluar el piloto

1. Registra la versión y arquitectura de Windows (`Microsoft Windows NT 10.0.26300.0`, `X64`) y usa la terminal nativa de la PC. Si necesitas aprovisionar Lean, sigue la guía oficial de [instalación de Lean](https://lean-lang.org/install/manual/) y abre una terminal nueva para actualizar el `PATH`. [Plataformas compatibles](https://lean-lang.org/doc/reference/latest/platforms/)
2. En `examples/weighted-index/`, conserva `lean-toolchain` (`leanprover/lean4:v4.36.0`), `lakefile.toml` y `lake-manifest.json` (`mathlib` en `fc4f59e577feb1a4956671bc04ac18aaaf8cd842`). Inspecciona primero con `Get-Command lean,lake,elan -CommandType Application -ErrorAction SilentlyContinue` y `elan toolchain list` antes de invocar `lean --version` o `lake --version`, para evitar descargas inesperadas del proxy de `elan`.
3. Ejecuta el preflight completo y `lake env lean Smoke.lean` desde `examples/weighted-index/`, esperando salida `0` sin diagnósticos.
4. Evalúa el piloto conforme a [FME_Piloto_Indice_Ponderado.md](FME_Piloto_Indice_Ponderado.md) manteniendo `cases/` aislado del objetivo positivo:

| Caso | Acción y criterio de aceptación |
| --- | --- |
| Pruebas positivas | Ejecutar `lake build`, `lake env lean WeightedIndex/Specification.lean` y `lake env lean WeightedIndex/Audit.lean`. Confirmar salida `0` y únicamente `[propext, Classical.choice, Quot.sound]` en P1–P5 y W1. |
| Refutación (`N1`) | Ejecutar `lake env lean cases/N1.lean`: código `0`, testigo certificado con pesos `(0, 1)` y axiomas estándar. |
| Vacuidad (`N2`) | Ejecutar `lake env lean cases/N2.lean`: código `0`, contradicción certificada que exige revisión conceptual. |
| Prueba incompleta (`N3`) | Ejecutar `lake env lean cases/N3.lean`: código `0` con advertencia de `sorry` y `sorryAx` en `#print axioms`, bloqueando la aceptación. |
| Axioma adicional (`N4`) | Ejecutar `lake env lean cases/N4.lean`: reporta `unapproved`, bloqueando la aceptación. |
| Deriva (`N5`) | Ejecutar `cases/N5Statement.lean` y `cases/N5Definition.lean`: ambos terminan con código `1` detectando cambio de hipótesis o definición alterada. |
| Presupuesto y cancelación | Limitar una prueba fallida a 1 intento (`Unresolved`) y comprobar `python cases/cancellation_probe.py` en el ejecutor soportado confirmando la terminación de padre e hijo. |
| Reproducción | Repetir el objetivo positivo y auditorías desde una copia limpia sin `.lake`, conservando `lean-toolchain`, `lakefile.toml` y `lake-manifest.json`. |
