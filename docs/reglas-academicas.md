# Reglas académicas — documento de trabajo (Fase 0)

> **Estado:** alcance inicial, reglas de avance y catálogo transcrito; cálculo del índice aplazado y algunas referencias del pensum por verificar.
> **Responsable:** _completar_
> **Última revisión:** 2026-12-08
>
> Las reglas que afecten recomendaciones deben reflejar el pensum cargado. El índice académico se documentará y validará cuando se implemente esa función backend.

## 1. Fuente del pensum

| Campo | Valor |
| --- | --- |
| Carrera | Licenciatura en Informática |
| Institución | Universidad Autónoma de Santo Domingo (UASD) |
| Versión / código del plan | 200820 |
| Vigencia | Confirmado como plan vigente por el responsable del proyecto; descargado del catálogo web oficial UASD |
| Fuente | [`Plan de Estudio Lic. Informatica de la Universidad Autónoma de Santo Domingo.pdf`](./Plan%20de%20Estudio%20Lic.%20Informatica%20de%20la%20Universidad%20Aut%C3%B3noma%20de%20Santo%20Domingo.pdf) |
| URL de origen mostrada en la impresión | `https://app.uasd.edu.do/PensumGrado/?periodoV=999999&programa=P-INFO&plan=200820&nivel=GR` |
| Fecha de registro en el proyecto | 2026-12-08 |
| Verificado por | Responsable del proyecto |
| Créditos totales | 186, según el resumen del PDF |
| Semestres sugeridos | Asignaturas organizadas hasta el noveno semestre; tesis aparece en una sección aparte |

### Observaciones del plan

- La leyenda del pensum dice que la coma en prerrequisitos significa **Y**, `/` significa **O** y los requisitos entre paréntesis son **correquisitos**.
- La columna “Equivalencias” es distinta de “Prerrequisitos”; se debe conservar como dato curricular separado.
- Hay tres espacios de optativa, uno por cada semestre 7, 8 y 9. El pensum muestra para esos espacios 3, 5 y 4 créditos, respectivamente.
- Cada espacio se cumple con **una asignatura de la lista permitida para ese espacio**. El historial conserva los créditos propios de la asignatura elegida; el crédito nominal del espacio se conserva aparte como dato del plan.
- Las claves genéricas `INF-ZZA0`, `INF-ZZB0` e `INF-ZZC0` representan los espacios de optativa del plan; no se registran como materias que el estudiante cursó.

## 2. Alcance inicial del producto

| Tema | Decisión |
| --- | --- |
| Población del piloto | Pruebas iniciales del responsable del proyecto con información ficticia |
| Registro | Se definirá para el MVP; no se abrirá al público durante el desarrollo |
| Carreras disponibles al inicio | Solo Licenciatura en Informática |
| Recinto | No se solicita en las primeras versiones |
| Asignación de versión | Nuevos estudiantes reciben la versión vigente; cualquier corrección o cambio posterior requiere una transición explícita |
| Períodos e intentos | Se registran primer semestre, verano y segundo semestre por año, con rangos aproximados configurables; cada intento repetido conserva su período y resultado |
| Nuevas versiones del plan | Los estudiantes existentes permanecen en la versión asignada; se requiere una transición explícita para cambiar |
| Equivalencias y convalidaciones | Una equivalencia oficial puede satisfacer la materia destino si el estudiante aprobó la materia de origen; las convalidaciones individuales solo cuentan al registrarse como aprobadas por la UASD |
| Cálculo del índice | Aplazado hasta la fase de implementación de la función backend correspondiente |
| Oferta académica real | Fuera del alcance inicial; distinguir elegibilidad según el pensum de disponibilidad real |

El entorno inicial de prueba no usará información real de estudiantes ni se publicará al público. Sin integración con sistemas UASD o revisión documental, una versión futura no podrá verificar matrícula, nota, equivalencia ni aprobación de una convalidación.

## 3. Escala y fórmula del índice académico

**Fuera del alcance actual.** El archivo [`rendimiento_academico_estudiantil_0.pdf`](./rendimiento_academico_estudiantil_0.pdf) queda como referencia para la fase en que se implemente el cálculo en backend. En esa etapa se documentarán la fórmula, escala, redondeo, reglas de repetición y casos de prueba antes de codificar el motor.

Por ahora, el esquema guarda la nota numérica y/o literal que el estudiante registra en cada intento, pero no define escalas, puntos de calidad ni comportamiento de cálculo. No se debe mostrar un resultado como índice oficial.

### Preguntas para retomar junto con la implementación del índice

- ¿Cómo se calcula el índice de período y el acumulado?
- ¿Qué intentos entran en cada cálculo y cómo se tratan los intentos repetidos?
- ¿Qué pasa con retiros, incompletos y asignaturas reprobadas?
- ¿Las convalidaciones o equivalencias entran al índice?
- ¿Qué precisión y regla de redondeo se usa?
- ¿Qué casos de referencia se pueden comparar con resultados publicados por UASD?

## 4. Prerrequisitos y correquisitos

| Regla | Interpretación registrada |
| --- | --- |
| Coma en la columna de prerrequisitos | AND: se deben cumplir las condiciones separadas por coma |
| Barra `/` | OR: basta una de las opciones separadas por barra |
| Requisito entre paréntesis | Correquisito, según la leyenda del plan |
| “En curso” | Puede mostrarse como recomendación condicional para el período próximo si el prerrequisito se termina en el período actual; la recomendación debe explicar la condición |
| Excepciones administrativas | Se registrarán mediante reconocimientos/convalidaciones individuales, no modificando los requisitos del catálogo |

El catálogo debe transcribir las agrupaciones AND/OR y marcar por separado cada opción que la fuente identifica como correquisito. El modelo no incluye todavía reglas de nota mínima, créditos mínimos o índice mínimo porque no se han confirmado para este plan.

## 5. Equivalencias y convalidaciones

- **Equivalencia curricular:** relación publicada entre códigos/asignaturas; se guarda como dato del catálogo y puede enlazar cursos de versiones de plan distintas.
- **Convalidación individual:** reconocimiento administrativo de una asignatura o crédito para un estudiante y una materia destino concretos. Se registra con procedencia, estado y referencia de decisión.
- Un intento aprobado de la asignatura de origen y una equivalencia oficial aplicable pueden satisfacer la materia destino, sin exigir por defecto una convalidación individual adicional.
- Solo una convalidación individual registrada como `approved` cuenta como materia reconocida para el progreso. La app no puede certificar que la UASD la aprobó; el registro debe conservar su estado y referencia de decisión.
- Cuando se publique una versión nueva del plan, se conserva la asociación previa. Una transición crea una asociación nueva y debe mapear los intentos antiguos a las materias destino equivalentes o reconocidas.

Pendiente definir qué evidencia o referencia de resolución se solicitará para una convalidación y cómo se tratan créditos parciales, varias materias de origen para un destino o diferencias de créditos entre versiones.

## 6. Optativas y requisitos de grado

| Semestre sugerido | Espacio | Créditos nominales del espacio | Regla acordada |
| --- | --- | ---: | --- |
| 7 | `INF-ZZA0` | 3 | Una asignatura de la lista de optativas de séptimo |
| 8 | `INF-ZZB0` | 5 | Una asignatura de la lista de optativas de octavo |
| 9 | `INF-ZZC0` | 4 | Una asignatura de la lista de optativas de noveno |

El estudiante puede cursar más de una opción, pero basta una asignatura aprobada de la lista para completar cada espacio. Los intentos de optativas adicionales se guardan en el historial sin completar requisitos adicionales. Se conservan los créditos reales de cada asignatura y los créditos nominales del espacio, sin imponer por ahora un mínimo adicional.

El catálogo estructurado con las opciones y sus prerrequisitos está en [`../database/catalogo-plan-200820.json`](../database/catalogo-plan-200820.json). Confirmar por separado requisitos de tesis, graduación y posibles sustituciones que no se modelen como asignaturas regulares.

## 7. Períodos académicos e intentos

- Guardar el período académico real (año y código) por intento; no inferirlo del semestre sugerido del plan.
- Permitir varios intentos para la misma asignatura, en períodos distintos, conservando el historial.
- Estados de intento: `in_progress`, `passed`, `failed`, `withdrawn`, `incomplete`. Una nota aprobada completa la materia; una reprobada queda en el historial sin completar el requisito; una cancelada/retirada se guarda como `withdrawn` y tampoco cuenta como aprobada.
- Cada intento requiere un período académico y fecha de inicio. Se propone usar `started_on` con la fecha actual por defecto y permitir que el estudiante indique una fecha histórica; al registrar el resultado se conserva `completed_on`.
- Al guardar una nota, el sistema marca el resultado `passed` por defecto; el estudiante selecciona `failed` si reprobó o `withdrawn` si canceló. Sin nota el intento queda `in_progress`. Hasta verificar la escala y nota mínima oficiales, no se deduce el resultado únicamente del valor numérico.
- Una repetición crea otro intento, nunca reemplaza el anterior. Un intento aprobado existente sigue satisfaciendo la materia; retirarlo o cancelar otro intento no borra el historial previo.
- La materia reconocida por equivalencia o convalidación no se representa como un intento cursado ordinario; se guarda en el registro de reconocimientos.
- Las reglas institucionales sobre retiro, incompleto, repetición y reconocimiento en el índice quedan aplazadas con la función de cálculo.
- Los períodos son primer semestre, verano y segundo semestre en cada año. Como las fechas oficiales cambian, se usarán rangos aproximados configurables por año, claramente identificados como aproximados; cuando se conozcan las fechas UASD se podrán ajustar. La fecha ayuda a sugerir el período, pero el usuario puede seleccionar/corregirlo.

## 8. Decisiones cerradas

| # | Decisión | Fecha | Responsable |
| --- | --- | --- | --- |
| 1 | Durante el desarrollo, las pruebas serán locales y usarán información ficticia; no habrá acceso público. | 2026-12-08 | Responsable del proyecto |
| 2 | El piloto ofrecerá únicamente Licenciatura en Informática; no solicitará recinto. | 2026-12-08 | Responsable del proyecto |
| 3 | El plan 200820, obtenido del catálogo web oficial de UASD, se toma como plan vigente para el alcance inicial. | 2026-12-08 | Responsable del proyecto |
| 4 | Se pueden cursar varias opciones optativas, pero una aprobada de la lista basta para completar cada espacio; se conservan los créditos reales. | 2026-12-08 | Responsable del proyecto |
| 5 | Cada intento se conserva con período, fecha e historial; aprobado satisface la materia, reprobado no, y cancelado se guarda como `withdrawn`. | 2026-12-08 | Responsable del proyecto |
| 6 | Publicar una nueva versión de un plan no mueve automáticamente a los estudiantes existentes; un cambio requiere transición explícita. | 2026-12-08 | Responsable del proyecto |
| 7 | Las equivalencias oficiales se aplican si el estudiante aprobó la materia de origen; las convalidaciones individuales solo cuentan al registrarse como aprobadas. | 2026-12-08 | Responsable del proyecto |
| 8 | El índice se aplaza hasta implementar su función backend. | 2026-12-08 | Responsable del proyecto |
| 9 | Registrar tres períodos por año: primer semestre, verano y segundo semestre; utilizar rangos aproximados configurables y permitir corregir la asignación del estudiante. | 2026-12-08 | Responsable del proyecto |
| 10 | Los códigos de prerrequisito externos al plan 200820 son correctos; conservarlos literalmente sin forzar equivalencias con materias actuales. | 2026-12-08 | Responsable del proyecto |
| 11 | Usar como rangos aproximados iniciales: primer semestre 1 ene–31 may, verano 1 jun–15 ago y segundo semestre 16 ago–31 dic; permitir ajustes por año. | 2026-12-08 | Responsable del proyecto |

## 9. Notas para la implementación futura

El catálogo conserva fuera de este plan actual estos códigos válidos en las expresiones de prerrequisitos: `ADM1170`, `ADM1240`, `ADM1250`, `ADM1270`, `BIO0170`, `BIO0180`, `FIS0200`, `IDI0210`, `INF2120`, `MAT0110`, `MAT1200`, `MAT2840`, `MAT3510` y `MAT3520`. No deben enlazarse a asignaturas del plan 200820 por coincidencia o suposición; para comprobarlos cuando se implemente la elegibilidad, hará falta cargar el catálogo de origen/equivalencias o pedir al estudiante un reconocimiento aprobado.

El catálogo también conserva dos expresiones literales para revisión al implementar la elegibilidad: `INF-5190` lista `INF5180` y `(INF5180)` como requisitos separados; `INF-2060` e `INF-2070` se listan como alternativa aprobada o correquisito uno del otro. No se deben normalizar silenciosamente.

Los rangos de períodos son aproximados y se mantienen por año. Los valores iniciales acordados son primer semestre 1 ene–31 may, verano 1 jun–15 ago y segundo semestre 16 ago–31 dic; se pueden corregir con las fechas que publique la UASD. La fecha sola no debe ser la única vía: el estudiante debe poder elegir o corregir el período.

Las reglas de evidencia para convalidaciones individuales y de créditos parciales o varias materias de origen se aplazan hasta implementar esa funcionalidad.

## 10. Criterio para avanzar

La Fase 0 queda cerrada para especificar el MVP: el catálogo se transcribió y se verificaron sus totales; las decisiones de períodos, intentos, optativas y alcance están documentadas. La interpretación exacta de las dos expresiones señaladas y el catálogo origen de los códigos externos se abordarán antes de activar recomendaciones en fases posteriores. El cálculo del índice y las convalidaciones individuales también quedan aplazados.
