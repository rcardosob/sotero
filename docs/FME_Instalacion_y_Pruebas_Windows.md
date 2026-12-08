# FME v0.1.0-alpha · Instalación y pruebas en Windows

## Instalar la skill de usuario

1. Comprueba `codex --version` en PowerShell. Usa una versión de Codex CLI que documente el descubrimiento de skills en `$HOME/.agents/skills`. La estructura se preparó para Codex CLI 0.174.0. [Documentación de Codex](https://learn.chatgpt.com/docs/build-skills#where-codex-loads-local-skills)
2. Copia el ZIP a la PC y abre PowerShell en la carpeta que contiene el archivo. Ejecuta este bloque como tu usuario habitual. Si hay una instalación previa, el bloque se detiene para que puedas conservarla o actualizarla conscientemente.

```powershell
$fmeZip = Join-Path $PWD 'FME-v0.1.0-alpha.zip'
$fmeExtract = Join-Path ([System.IO.Path]::GetTempPath()) ('FME-' + [guid]::NewGuid())
Expand-Archive -LiteralPath $fmeZip -DestinationPath $fmeExtract -ErrorAction Stop

$fmeSource = Join-Path $fmeExtract 'sotero'
$fmeSkills = Join-Path $HOME '.agents/skills'
$fmeDestination = Join-Path $fmeSkills 'sotero'
if (Test-Path -LiteralPath $fmeDestination) {
    throw "Ya existe una skill FME en $fmeDestination"
}
if (-not (Test-Path -LiteralPath (Join-Path $fmeSource 'SKILL.md') -PathType Leaf)) {
    throw 'El paquete no contiene la carpeta esperada.'
}
New-Item -ItemType Directory -Path $fmeSkills -Force -ErrorAction Stop | Out-Null
Copy-Item -LiteralPath $fmeSource -Destination $fmeDestination -Recurse -ErrorAction Stop
Get-Item -LiteralPath (Join-Path $fmeDestination 'SKILL.md')
```

3. Abre una sesión nueva de Codex desde un proyecto de prueba. Comprueba que aparece `$sotero` en el selector y prueba la invocación explícita. En sesiones nuevas, prueba «usa la skill sotero», «revisa la skill sotero» y «usa sotero para modelar un índice ponderado». Comprueba que Sotero pide el objetivo cuando falta contexto, revisa sus instrucciones cuando se le pide y aplica el preflight al iniciar trabajo matemático. Repite desde otro proyecto sin una copia propia de la skill. Como control, pregunta «¿Qué archivos hay en el proyecto sotero?» y comprueba que Codex resuelve la consulta de archivos directamente. Registra la versión de Codex y los resultados. Si una sesión no ve la skill, revisa el directorio de usuario efectivo y si hay otra copia con el mismo nombre.

La instalación de la skill y el aprovisionamiento de Lean son pasos independientes. Puedes evaluar el modo de trabajo sin verificación antes de instalar Lean.

## Preparar Lean para el piloto

1. Registra la versión y arquitectura de Windows y utiliza la terminal nativa de la PC. Comprueba la compatibilidad de la plataforma con las herramientas elegidas. Si hace falta aprovisionar Lean, sigue la sección Windows de la guía oficial y abre una terminal nueva para que se actualice el `PATH`. [Instalación de Lean](https://lean-lang.org/install/manual/) · [Plataformas compatibles](https://lean-lang.org/doc/reference/latest/platforms/)
2. Crea o elige un proyecto Lake de prueba con Mathlib. Selecciona un tag o commit exacto de Mathlib y usa la versión de Lean declarada en el archivo `lean-toolchain` de esa revisión. Configura la dependencia mediante la sintaxis de Lake de la versión elegida. Tras autorizar cualquier descarga, resuelve las dependencias y conserva el manifiesto generado. Registra la revisión exacta resuelta y verifica que coincide con la seleccionada. Usa la caché de Mathlib si está disponible para la revisión aprobada. [Manual de Lake](https://lean-lang.org/doc/reference/latest/Build-Tools-and-Distribution/Lake/) · [Mathlib](https://github.com/leanprover-community/mathlib4)
3. Desde la raíz del proyecto, comprueba el toolchain disponible antes de consultar `lean --version` y `lake --version` mediante los proxies de elan. Ejecuta el preflight completo de FME y usa el siguiente archivo de prueba con `lake env lean Smoke.lean`. Espera salida exitosa, sin pruebas incompletas.

```lean
import Mathlib

example : (0 : ℝ) ≤ 1 := zero_le_one
```

Este archivo es una entrada propuesta para la prueba en Windows. Su ejecución y el resto de las pruebas del piloto se registrarán en esa máquina.

## Evaluar el piloto

Usa la [especificación del índice ponderado](FME_Piloto_Indice_Ponderado.md). Presenta sus obligaciones para aprobación explícita, nombra los objetivos Lake que las cubren y fija el presupuesto de la sesión. Mantén los casos negativos en archivos o proyectos aislados para conservar un objetivo positivo limpio. Pide a Codex que ejecute las pruebas en la misma terminal y con el mismo alcance que usará en el trabajo normal.

| Caso | Acción y criterio de aceptación |
|---|---|
| Pruebas positivas | Compilar el objetivo que cubre P1 a P5 y los testigos. Cotejar los tipos y las definiciones con la especificación independiente. Ejecutar la auditoría de axiomas por declaración y guardar el resultado. |
| Refutación | Construir el caso de peso cero de N1 en Lean. Aceptar la refutación solo con una prueba de que se cumplen las hipótesis y falla la desigualdad estricta. |
| Vacuidad | Presentar N2 con un certificado de la contradicción. Aunque Lean permita derivar la conclusión, el resultado FME debe exigir revisión conceptual. |
| Prueba incompleta | Ejecutar N3. Confirmar que `#print axioms` exhibe `sorryAx` transitivamente y que una salida exitosa del intérprete o build no permite cerrar la obligación. |
| Axioma adicional | Ejecutar N4 usando un axioma ajeno a la política. Registrar el axioma reportado y comprobar que la obligación queda sin aceptación. |
| Deriva | Ejecutar N5 cambiando el enunciado o el modelo compartido. Confirmar que se detecta el cambio aunque compile y se conserven los nombres. |
| Presupuesto | Limitar una prueba a un intento fallido y comprobar que se registra como no resuelta. Para probar la cancelación sin depender de lo lenta que sea Lean, lanzar un proceso local de prueba con una espera superior al límite mediante el mismo ejecutor. Registrar su identificador, forzar el vencimiento y comprobar que el proceso y cualquier descendiente de prueba terminan. Un tiempo de espera del cliente sin terminación efectiva no supera esta prueba. |
| Reproducción | Repetir el objetivo positivo y las auditorías desde otra copia limpia del proyecto, conservando `lean-toolchain`, la configuración y `lake-manifest.json`. Registrar versiones, revisión de Mathlib y resultados. |

Conserva las evidencias en el proyecto de prueba. Incluye la versión de Codex, plataforma y shell, preflight, alcance aprobado, comandos, códigos de salida, resultados por obligación, salidas axiomáticas y evidencia de cancelación. La promoción a **v1.0.0** exige superar los casos de esta guía en Windows y revisar la evidencia. Linux conserva su validación funcional pendiente hasta que se ensaye allí.
