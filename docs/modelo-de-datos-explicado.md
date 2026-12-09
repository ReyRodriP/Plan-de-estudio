# Explicación del modelo de datos

Este documento describe el modelo PostgreSQL propuesto en [`../database/schema.sql`](../database/schema.sql). El alcance inicial es la Licenciatura en Informática con el plan 200820, descargado del catálogo oficial de pensums de la UASD. La versión se toma como vigente para el proyecto según la confirmación del responsable; al cargarla deben conservarse su código, fuente y fecha de verificación.

El cálculo del índice se deja fuera del modelo en esta etapa. Se guardan las notas de cada intento porque forman parte del historial, pero todavía no se modelan escalas, puntos de calidad ni reglas para calcular índices. Esas reglas se definirán al implementar el servicio de cálculo.

## Decisiones de diseño

- Un estudiante queda asociado a una carrera y versión concreta del plan. El registro solicita nombre, matrícula, correo y carrera; el formulario puede ofrecer solo Informática en el piloto. No se guarda recinto.
- Publicar una nueva versión de un plan no mueve automáticamente a los estudiantes. El historial anterior permanece; un cambio requiere crear explícitamente una nueva asociación y vincularla con la anterior.
- En el plan 200820, la coma significa **Y**, `/` significa **O** y los requisitos entre paréntesis son **correquisitos**. Cada grupo de requisitos es obligatorio (AND) y dentro de un grupo basta cumplir una opción (OR). Cada opción guarda si se trata de prerrequisito o correquisito.
- El plan muestra un espacio de optativa para cada uno de los semestres 7, 8 y 9. Se pueden cursar varias opciones, pero solo se necesita una aprobada por espacio para satisfacerlo; los intentos adicionales permanecen en el historial sin completar otro requisito. Se guardan los créditos reales de la materia y los créditos nominales del espacio.
- Una equivalencia curricular oficial puede aplicarse a un intento aprobado de la materia de origen; no exige por defecto una convalidación individual adicional. Una convalidación externa individual solo satisface la materia destino cuando su registro está en estado `approved`. El sistema no verifica por sí solo decisiones de la UASD.

## Catálogo fuente

[`../database/catalogo-plan-200820.json`](../database/catalogo-plan-200820.json) contiene la transcripción estructurada de las 66 asignaturas publicadas: 47 requeridas, 18 opciones optativas y la tesis. Conserva créditos, horas, semestre, equivalencias, página de origen y tanto la expresión original como los grupos AND/OR interpretados de los prerrequisitos. Los tres espacios optativos y sus listas están separados de las asignaturas cursadas.

La suma comprobable es 166 créditos de asignaturas requeridas + 12 créditos nominales de los espacios optativos + 8 créditos de tesis = 186. El JSON también marca códigos de prerrequisito que no aparecen como materias ni equivalencias del catálogo y una notación de la fuente que requiere revisión; no se deben descartar ni adivinar sus relaciones al importar.

## Tablas y campos

### Cuentas y carreras

#### `users` — cuenta de acceso

- `id`: identificador interno único (PK).
- `full_name`: nombre del usuario.
- `email`: correo de acceso; un índice único insensible a mayúsculas evita duplicados como `A@x` y `a@x`.
- `password_hash`: hash de contraseña, nunca la contraseña original.
- `role`: rol de la cuenta (`student` o `admin`).
- `created_at`, `updated_at`: creación y última actualización. El DDL no actualiza automáticamente `updated_at`; eso deberá hacerlo la aplicación o un trigger.

#### `students` — perfil de estudiante

- `user_id`: PK y FK a `users.id`; cada cuenta estudiantil tiene un perfil.
- `student_number`: matrícula única guardada como texto para conservar ceros iniciales.
- `created_at`: fecha de creación del perfil.

La carrera no es un campo de texto en el perfil: se relaciona con una versión de plan en `student_curricula`. En producción, el formulario de registro deberá crear ambas filas en una transacción.

#### `careers` — catálogo de carreras

- `id`: identificador interno (PK).
- `code`: código único de la carrera.
- `name`: nombre de la carrera.
- `institution`: institución; por defecto, Universidad Autónoma de Santo Domingo.
- `created_at`: fecha de creación.

### Catálogo de pensums versionados

#### `curriculum_versions` — versiones de un plan

- `id`: identificador de versión (PK).
- `career_id`: carrera a la que pertenece (FK a `careers.id`).
- `version_code`: código institucional; para el plan adjunto es `200820`, único por carrera.
- `name`: nombre legible de la versión.
- `effective_from`, `effective_to`: vigencia, si se conoce.
- `source_description`, `source_url`: documento, referencia y dirección de origen.
- `verified_at`: fecha en que el proyecto cotejó la versión con su fuente.
- `is_published`: indica si el catálogo puede consultarse/asignarse.
- `is_current`: versión vigente que se asignará a nuevos estudiantes; un índice parcial limita a una vigente por carrera.
- `created_at`: fecha de creación.

La versión publicada debe tratarse como inmutable. El valor de `is_published` no impide por sí solo que un usuario modifique sus filas; esa protección se implementaría con permisos de base de datos o lógica administrativa. Una versión marcada como vigente debe estar publicada y un índice parcial limita a una vigente por carrera.

#### `curriculum_courses` — materias que aparecen en una versión

- `id`: identificador interno de la materia en el catálogo (PK).
- `curriculum_version_id`: versión del plan a la que pertenece (FK).
- `code`: código de asignatura, único dentro de la versión.
- `name`: nombre publicado.
- `suggested_semester`: semestre sugerido por el pensum, no el período real del estudiante.
- `credits`: créditos de esta materia en esta versión.
- `theoretical_hours`, `practical_hours`: horas teóricas y prácticas.
- `course_type`: clasificación general (`required`, `elective`, `optional`, `thesis`, `other`).
- `created_at`: fecha de creación.

#### `curriculum_course_equivalencies` — códigos equivalentes declarados por el pensum

- `id`: identificador del registro (PK).
- `curriculum_version_id`, `target_course_id`: versión y asignatura destino cuya columna de equivalencias se está registrando.
- `equivalent_code`: código equivalente tal como aparece en la fuente.
- `equivalent_name`: nombre del curso equivalente, si se conoce.
- `equivalent_course_id`: FK opcional a una materia de otra versión que ya esté cargada.
- `source_description`, `source_url`, `verified_at`: procedencia y verificación del dato.
- `created_at`: fecha de creación.

`equivalent_code` conserva equivalencias aun cuando el pensum anterior todavía no esté en la base. Si se carga ese plan, `equivalent_course_id` puede enlazar ambas materias. Cuando hay un intento aprobado de la materia de origen y un mapeo oficial a la materia destino, la aplicación puede reconocerla automáticamente. No se exige una convalidación individual adicional salvo que la regla administrativa de UASD lo indique.

### Prerrequisitos y correquisitos

#### `course_requirement_groups` — grupos obligatorios de reglas para una materia

- `id`: identificador del grupo (PK).
- `curriculum_version_id`: versión del plan.
- `target_course_id`: materia cuyo acceso está condicionado (FK compuesta a materia y versión).
- `description`: nota opcional para describir la condición.

Todos los grupos asociados a una materia se deben cumplir (AND).

#### `course_requirement_options` — opciones para cumplir un grupo

- `requirement_group_id`: grupo al que pertenece esta opción.
- `curriculum_version_id`: versión, repetida para asegurar integridad referencial.
- `required_course_id`: materia requerida.
- `relation_type`: `prerequisite` o `corequisite`.

Dentro de cada grupo basta cumplir una de sus opciones (OR). `relation_type` conserva los paréntesis del pensum para que la aplicación distinga los correquisitos. El DDL no decide si un correquisito debe aparecer simultáneamente en una propuesta o si una aprobación previa también lo satisface; esa regla debe aplicarse y probarse en el motor de elegibilidad.

### Optativas por espacio curricular

#### `curriculum_elective_slots` — espacios de optativa del plan

- `id`: identificador del espacio (PK).
- `curriculum_version_id`: versión del pensum.
- `code`: código interno único del espacio, por ejemplo `OPT-7`.
- `name`: etiqueta legible.
- `suggested_semester`: semestre del espacio en el plan.
- `required_course_count`: cantidad de materias que se requieren; para el alcance acordado se configura en `1`.
- `nominal_credits`: créditos que el plan muestra para el espacio genérico.
- `source_description`: referencia o nota de origen.
- `created_at`: fecha de creación.

#### `elective_slot_courses` — materias admitidas en cada optativa

- `elective_slot_id`: espacio de optativa.
- `curriculum_version_id`: versión del plan.
- `curriculum_course_id`: materia de la lista permitida.

La PK compuesta impide duplicar la misma opción en el mismo espacio. Los FK compuestos garantizan que el espacio y la materia pertenezcan a la misma versión. Una materia puede estar listada en más de un espacio si el pensum así lo permite; el sistema guarda explícitamente cuál espacio cumple el estudiante.

### Períodos e historial estudiantil

#### `academic_terms` — períodos académicos reales

- `id`: identificador (PK).
- `academic_year`: año académico.
- `term_code`: `first_semester`, `summer` o `second_semester`, único junto con el año.
- `display_name`: etiqueta para presentar al usuario.
- `starts_on`, `ends_on`: fechas de inicio y final, si se conocen.
- `dates_are_approximate`: indica que el rango es provisional; se configura por año y puede corregirse con las fechas publicadas por UASD.

Los períodos del MVP serán primer semestre, verano y segundo semestre. Sus rangos iniciales son aproximados y se configuran para cada año; la aplicación no debe inferirlos con límites invariables si se actualiza la configuración. Este período no es el “semestre” sugerido en `curriculum_courses`.

#### `student_curricula` — asociación del estudiante con carrera y versión

- `id`: identificador de la asociación (PK).
- `student_user_id`: FK al perfil estudiantil.
- `career_id`, `curriculum_version_id`: carrera y versión concreta (FK compuesta que comprueba que la versión pertenezca a la carrera).
- `supersedes_student_curriculum_id`: FK opcional a la asociación anterior del mismo estudiante.
- `transition_reason`: motivo de transición (`plan_update`, `student_request`, `correction`, `other`); se exige cuando se indica una asociación anterior.
- `started_on`, `ended_on`: fechas de inicio y cierre de esta asociación.
- `created_at`: fecha de creación.

Un índice parcial limita a una asociación activa por estudiante y carrera y a un único sucesor por asociación anterior. Los intentos previos permanecen vinculados a su versión. Al crear un estudiante se le asigna la versión vigente; un cambio posterior conserva la asociación anterior y requiere una transición explícita.

#### `student_course_attempts` — intentos de cursar materias

- `id`: identificador del intento (PK).
- `student_curriculum_id`: asociación del estudiante con el plan.
- `curriculum_version_id`: versión, para asegurar que la materia pertenece al plan asociado.
- `curriculum_course_id`: materia que se cursa (FK compuesta).
- `academic_term_id`: período real obligatorio del intento, sugerido por rangos aproximados configurados por año y corregible por el estudiante.
- `attempt_number`: ordinal del intento, único por estudiante-plan y materia.
- `status`: `in_progress`, `passed`, `failed`, `withdrawn` o `incomplete`.
- `numeric_grade`: nota numérica reportada, si existe.
- `grade_label`: nota literal, si existe.
- `started_on`: fecha en que comenzó el intento; por defecto, la fecha actual, pero se puede ingresar una fecha histórica.
- `completed_on`: fecha de cierre de un intento aprobado, reprobado o retirado/cancelado; debe registrarse para esos estados.
- `source`: origen (`manual`, `imported`, `admin`).
- `notes`: nota libre.
- `created_at`, `updated_at`: fechas de creación y última edición.

Se conservan los intentos repetidos. Un resultado aprobado satisface la materia; uno reprobado se conserva sin satisfacerla. `withdrawn` representa un intento retirado/cancelado y no satisface la materia; no se elimina el historial. Al guardar una nota, el resultado predeterminado es `passed`; el estudiante puede indicar `failed` si reprobó. Sin nota, el estado inicial es `in_progress`. Hasta confirmar la escala institucional, el sistema no deduce aprobado/reprobado a partir del valor numérico. La aplicación registra el período y fecha, con fecha actual como valor inicial para un intento nuevo; para historiales permite indicar una fecha y asigna el período usando los rangos aproximados configurados. `transferred` se retiró de los estados porque una materia reconocida por equivalencia o convalidación no necesariamente fue cursada bajo este plan; se registra en `student_course_recognitions`.

#### `student_elective_slot_completions` — optativa elegida para cumplir un espacio

- `student_curriculum_id`, `curriculum_version_id`: asociación del estudiante y versión.
- `elective_slot_id`: espacio de optativa que se satisface.
- `curriculum_course_id`: opción elegida, que debe pertenecer a la lista de ese espacio.
- `attempt_id`: intento que respalda el cumplimiento; debe pertenecer al mismo estudiante-plan, versión y materia.
- `completed_at`: fecha de registro del cumplimiento.

La PK permite una sola materia que satisface cada espacio, aunque el estudiante puede conservar otros intentos de optativas. `attempt_id` único impide usar el mismo intento para completar dos espacios. La base asegura que sea una opción válida y del historial correspondiente, pero el servicio debe verificar en una transacción que el intento tenga estado aprobado antes de registrar la finalización.

### Equivalencias y convalidaciones del estudiante

#### `student_course_recognitions` — reconocimiento de una materia destino

- `id`: identificador del reconocimiento (PK).
- `student_curriculum_id`, `curriculum_version_id`: plan del estudiante para el que se solicita el reconocimiento.
- `target_course_id`: materia del plan actual que se propone reconocer.
- `recognition_type`: `curriculum_equivalence` o `external_convalidation`.
- `source_attempt_id`: intento de origen opcional, por ejemplo, cursado bajo una versión anterior.
- `origin_institution`, `origin_course_code`, `origin_course_name`: procedencia del curso, especialmente para convalidaciones externas.
- `recognized_credits`: créditos reconocidos, si se conocen.
- `status`: `pending`, `approved` o `rejected`.
- `decision_date`, `decision_reference`: fecha y referencia de la decisión institucional, si existen.
- `notes`: observación.
- `created_at`, `updated_at`: fechas de creación y actualización.

Solo puede haber un reconocimiento aprobado por estudiante y materia destino. Para `external_convalidation`, la aplicación trata `approved` como declaración de aprobación institucional; sin integración o revisión administrativa, no verifica automáticamente la decisión de UASD. Las equivalencias oficiales se aplican al progreso a partir de un intento aprobado de la materia de origen. Las reglas de índice relacionadas con reconocimientos quedan expresamente fuera de alcance por ahora.

### Planificación personal

#### `study_plans` — propuesta de carga para un período

- `id`: identificador (PK).
- `student_curriculum_id`, `curriculum_version_id`: estudiante y plan bajo el que prepara la propuesta.
- `academic_term_id`: período para el cual planifica.
- `name`: nombre de la propuesta.
- `status`: `draft`, `finalized` o `archived`.
- `created_at`, `updated_at`: fechas de creación y actualización.

Un índice parcial limita a un borrador por estudiante-plan y período. No es una inscripción oficial ni garantiza que una materia se oferte.

#### `study_plan_courses` — materias incluidas en la propuesta

- `study_plan_id`: propuesta a la que pertenece la selección.
- `curriculum_version_id`: versión del plan.
- `curriculum_course_id`: materia elegida.
- `elective_slot_id`: espacio optativo que se pretende satisfacer, si aplica; la FK compuesta exige que la materia esté en la lista de ese espacio.
- `position`: orden de presentación opcional.
- `added_at`: fecha en que se agregó.

La PK evita duplicar una materia en la misma propuesta. La aplicación todavía debe comprobar prerrequisitos/correquisitos y cualquier límite de créditos antes de finalizar la propuesta.

## Índices y restricciones

El DDL incluye restricciones de unicidad, dominios permitidos, rangos de fechas y FK compuestas para impedir mezclar cursos, grupos, planes e intentos de versiones distintas. Los índices finales apoyan las consultas habituales por estudiante, materia, grupo y período.

Hay reglas que el esquema no puede garantizar por sí solo y que deberán manejarse transaccionalmente en el backend:

- una versión publicada no se modifica;
- el intento vinculado a una optativa está aprobado;
- un intento de origen aprobado corresponde al mapeo oficial aplicado;
- la transición entre versiones conserva el progreso aplicable;
- los prerrequisitos y correquisitos se satisfacen bajo las reglas del pensum.

## Carga inicial del plan 200820

Crear los tres espacios de optativa como registros distintos (semestres 7, 8 y 9; créditos nominales 3, 5 y 4) y asociar las opciones oficiales de cada sección mediante `elective_slot_courses`. La elección del estudiante registra una materia real de esa lista y sus créditos reales; no se convierte el espacio genérico `INF-ZZA0`, `INF-ZZB0` o `INF-ZZC0` en una asignatura cursada.

La leyenda del documento indica cómo interpretar los prerrequisitos. El catálogo debe conservar también los códigos de equivalencias y añadir como origen la URL oficial y fecha de verificación. Si más adelante se importa un plan anterior, sus asignaturas podrán enlazarse como equivalentes y respaldar reconocimientos en la nueva versión.
