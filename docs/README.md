# Documentación del proyecto

Seguimiento del avance del pensum para estudiantes de la UASD. Este índice reúne los documentos de análisis, diseño y planificación.

| Documento | Contenido | Estado |
| --- | --- | --- |
| [`revision-y-hoja-de-ruta.md`](./revision-y-hoja-de-ruta.md) | Diagnóstico del repositorio, hallazgos y hoja de ruta general | Listo para revisión |
| [`fases-de-desarrollo.md`](./fases-de-desarrollo.md) | Guía ejecutable fase por fase, con tareas y criterios de salida | Documento de trabajo |
| [`ideas-y-alcance.md`](./ideas-y-alcance.md) | Funcionalidades, detalles a considerar y backlog priorizado | Documento de trabajo |
| [`reglas-academicas.md`](./reglas-academicas.md) | Fuente académica, decisiones confirmadas y preguntas aún abiertas; el índice queda aplazado | Documento de trabajo |
| [`especificacion-mvp.md`](./especificacion-mvp.md) | Alcance, historias, flujos y criterios de aceptación del MVP | Aprobado para implementación |
| [`api-v1.yaml`](./api-v1.yaml) | Contrato inicial OpenAPI de la API | Aprobado para implementación |
| [`wireframes-mvp.md`](./wireframes-mvp.md) | Bocetos textuales de los flujos principales | Borrador |
| [`modelo-de-datos-explicado.md`](./modelo-de-datos-explicado.md) | Explicación de tablas, campos, relaciones y validaciones del esquema | Documento de revisión |
| [`decisiones/`](./decisiones/) | ADRs de ORM, sesión, estructura, pruebas y API | Aprobados |
| [`../database/schema.sql`](../database/schema.sql) | Propuesta de esquema PostgreSQL versionado | Borrador para revisión |
| [`../database/catalogo-plan-200820.json`](../database/catalogo-plan-200820.json) | Transcripción estructurada del plan, materias, optativas y expresiones de requisitos | Transcripción cotejada; reglas especiales señaladas |
| [`../database/fixtures/historias-academicas-demo.json`](../database/fixtures/historias-academicas-demo.json) | Historias sintéticas para probar avance, repetición y retiro | Solo datos ficticios |
| [`../database/modelo-datos.svg`](../database/modelo-datos.svg) | Vista visual de las entidades y relaciones principales | Borrador para revisión |

## Orden de lectura sugerido

1. `revision-y-hoja-de-ruta.md` para entender qué hay y qué falta.
2. `ideas-y-alcance.md` para decidir el alcance del MVP.
3. `fases-de-desarrollo.md` para ejecutar el trabajo en orden.
4. `modelo-de-datos-explicado.md` para entender tablas y campos.
5. `../database/schema.sql` y el diagrama para revisar el modelo propuesto.
6. `../database/catalogo-plan-200820.json` para revisar los datos transcritos del plan 200820.
7. `especificacion-mvp.md`, `api-v1.yaml` y los wireframes para definir el alcance de la primera versión.

## Aviso

El responsable del proyecto confirmó el plan 200820 como vigente para el alcance inicial y aprobó rangos aproximados configurables para primer semestre, verano y segundo semestre. La fórmula del índice se aplazó hasta implementar esa función backend; no debe mostrarse ningún resultado como índice oficial antes de documentar y probar las reglas correspondientes. La Fase 1 está aprobada; la Fase 2 preparará el entorno y las herramientas.
