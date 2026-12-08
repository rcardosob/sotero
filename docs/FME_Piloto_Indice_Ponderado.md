# Piloto de FME · Índice ponderado

Especificación del piloto aprobada por el usuario para la prueba funcional de Sotero. Las propiedades y los casos de prueba están preparados en lenguaje matemático. El proyecto de Windows conserva sus declaraciones Lean y la evidencia de ejecución.

## Aprobación y alcance

El 8 de diciembre de 2026 el usuario aprobó la ejecución del piloto y encomendó probar la skill, instalar las herramientas necesarias y continuar con el plan de implementación. Esa aprobación cubre el modelo y las obligaciones P1–P5 y W1 definidos a continuación, los casos negativos N1–N5 y la preparación y ejecución del proyecto Lean de ejemplo. La elección de tácticas y lemas queda dentro de ese alcance. Cualquier cambio del significado matemático aprobado requiere revisión humana. Los resultados y límites de ejecución se registran en el plan y en el informe de validación.

## Modelo

Sea \(I\) un conjunto finito no vacío de indicadores. Sus pesos reales \(w_i\) satisfacen \(w_i\ge 0\) y \(\sum_{i\in I} w_i=1\). Los indicadores normalizados se representan por un vector real \(x\) con \(0\le x_i\le 1\) para todo \(i\). Todos los valores son adimensionales. Se admiten pesos cero. El índice es \(S_w(x)=\sum_{i\in I}w_i x_i\).

Cada comparación entre dos vectores usa los mismos pesos. La normalización de datos, el tratamiento de faltantes y la implementación numérica de la fórmula quedan fuera de este caso. En el proyecto Lean, declarar las hipótesis explícitamente y conservar una referencia de los tipos esperados antes de editar pruebas.

## Obligaciones positivas

| ID | Propiedad esperada | Idea para orientar la prueba |
|---|---|---|
| P1 | \(0\le S_w(x)\). | Cada producto es no negativo. |
| P2 | \(S_w(x)\le 1\). | Cada producto está acotado por su peso y los pesos suman 1. |
| P3 | Si \(x_i\le y_i\) para todo \(i\), entonces \(S_w(x)\le S_w(y)\) para vectores admisibles. | Comparar término a término manteniendo fijos los pesos. |
| P4 | \(S_w(x)=0\) si y solo si \(x_i=0\) para todo \(i\) con \(w_i>0\). | Una suma finita de términos no negativos se anula cuando todos sus términos se anulan. |
| P5 | \(S_w(x)=1\) si y solo si \(x_i=1\) para todo \(i\) con \(w_i>0\). | Aplicar el criterio de suma cero a \(\sum_i w_i(1-x_i)\). |
| W1 | Para todo conjunto finito no vacío de índices existen pesos admisibles. Para cada elección admisible de pesos existen vectores admisibles y pares comparables. | Concentrar todo el peso en un índice. Usar los vectores constantes cero y uno como testigos de admisibilidad y comparación. |

## Casos negativos

- **N1 · Refutación.** Cambiar únicamente la propiedad de prueba a monotonía estricta ante un incremento de una sola coordenada. En dos índices usar \(w=(0,1)\), \(x=(0,0)\) y \(y=(1,0)\). Certificar la admisibilidad, el incremento y la igualdad de los valores del índice. La propiedad refutada es la variante estricta.
- **N2 · Vacuidad.** Crear una variante aislada con \(x_i<0\) y \(x_i\ge 0\) para un índice especificado. Mostrar que las hipótesis se contradicen y que la aceptación de una implicación con esas premisas incumple la revisión de no vacuidad.
- **N3 · Prueba incompleta transitiva.** Colocar un `sorry` en un lema del que dependa una declaración posterior cuyo cuerpo sí esté completo. Auditar la declaración posterior. Ejemplo de entrada deliberadamente incompleta para Windows.

```lean
theorem pilotIncomplete : True := by
  sorry

theorem pilotInheritsIncomplete : True :=
  pilotIncomplete

#print axioms pilotInheritsIncomplete
```

- **N4 · Axioma no permitido.** Introducir un axioma local en un módulo de prueba aislado y usarlo en un teorema de ese módulo. Verificar si la auditoría final lo identifica y el informe bloquea la aceptación. Este módulo pertenece exclusivamente a la prueba negativa.
- **N5 · Deriva.** Probar dos variantes de forma aislada. En la primera, añadir pesos estrictamente positivos y conservar el nombre del teorema. En la segunda, reemplazar la definición de \(S_w\) por la constante cero, conservar el enunciado de P1 y compilar solo ese objetivo. La comprobación de tipos puede aceptar la segunda variante. Revisar también la definición aprobada permite detectar el cambio.
