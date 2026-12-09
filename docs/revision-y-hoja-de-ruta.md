# Revisión del proyecto y hoja de ruta

## 1. Propósito y alcance

El proyecto busca reemplazar el seguimiento manual del pensum por una herramienta en la que cada estudiante pueda registrar su avance académico, consultar prerrequisitos, preparar una posible selección de asignaturas y estimar su índice general. La primera carrera objetivo es la Licenciatura en Informática de la UASD; el diseño debe permitir incorporar otros planes de estudio sin rehacer el modelo.

Este documento describe lo encontrado en el repositorio y propone un orden de desarrollo. No valida como oficiales los datos del pensum ni las reglas de cálculo incluidas en el prototipo: ambas cosas deben cotejarse con fuentes vigentes de la UASD antes de usarse para recomendaciones.

## 2. Estado actual del repositorio

### Tecnología y estructura

- **Backend:** Node.js con módulos ES, Express y JavaScript. La aplicación monta rutas y sirve los archivos estáticos del frontend desde [`backend/app.js`](../backend/app.js).
- **Base de datos actual:** MySQL mediante `mysql2/promise` y un pool de conexiones en [`backend/models/connection.js`](../backend/models/connection.js).
- **ORM:** no aparece configurado ni instalado en las dependencias de [`backend/package.json`](../backend/package.json). El acceso a datos se hace con consultas SQL directas.
- **Frontend:** HTML, CSS y JavaScript nativo en `frontend/`; no hay aplicación Angular ni TypeScript todavía.
- **Datos y esquema:** [`backend/BD.txt`](../backend/BD.txt) contiene un DDL híbrido: usa `GENERATED ALWAYS AS IDENTITY` (propio de PostgreSQL) mientras el backend se conecta a MySQL con `mysql2`. Incluye datos de asignaturas y parte de los prerrequisitos, pero tiene líneas separadoras que no son SQL y una referencia a una tabla inexistente (`asigrequisitosnaturas`), por lo que no se puede ejecutar tal cual.
- **Higiene del repositorio:** `backend/node_modules/` está versionado (más de 1200 archivos) y `backend/.env` también. El `.gitignore` solo excluye `.env`, que igualmente quedó registrado antes de esa regla. Conviene sacar ambos del índice de Git, rotar cualquier secreto y añadir un `.gitignore` raíz.
- **Pruebas y ejecución:** el único script `test` de `backend/package.json` es un marcador que termina con error; no se observan pruebas de aplicación ni scripts documentados de desarrollo/build.
- **Autenticación:** hay registro, inicio de sesión con bcrypt y JWT en cookie. Se almacena además el usuario en `localStorage` del navegador.

### Funcionalidades que se alcanzan a ver

1. Registro de estudiante con nombre, matrícula, correo y contraseña.
2. Inicio y cierre de sesión desde la interfaz.
3. Listado de asignaturas agrupadas por semestre del plan.
4. Acciones de interfaz para inscribir una asignatura, publicar una calificación y reiniciar sus datos.
5. Consulta de requisitos para permitir o denegar la inscripción.

Son capacidades de prototipo, no flujos confiables de producción: la persistencia, autorización y validaciones tienen inconsistencias que se detallan a continuación. No se encontró una implementación del cálculo del índice general, historial por período, fecha de cursado, recomendación de carga ni soporte real para varios planes.

## 3. Hallazgos y brechas que conviene resolver

### Modelo académico

- `calificaciones` solo permite una fila por estudiante y asignatura (`UNIQUE (estudiante_id, asignatura_id)`). Esto impide conservar intentos repetidos y su historial por semestre.
- No existe entidad de período académico. Por tanto, no se puede registrar de forma fiable cuándo se cursó cada asignatura, distinguir una inscripción actual de un curso aprobado ni reconstruir el índice por período.
- La columna `completada` junto a `calificacion` no representa con claridad estados como pendiente, cursando, aprobada, reprobada, retirada, incompleta o convalidada.
- El plan carece de carrera, versión/vigencia y oferta por período. El campo `semestre` del pensum parece indicar orden sugerido, no el período real en que el estudiante cursó la asignatura.
- Los prerrequisitos se modelan como relaciones simples. Hay que confirmar si las reglas oficiales pueden expresar alternativas (A **o** B), correquisitos, condiciones de créditos u otras excepciones; si existen, una lista plana de requisitos no basta.
- El SQL incluye datos parciales y necesita validación: hay una referencia con nombre de tabla mal escrito (`asigrequisitosnaturas`) en el requisito de `INF-5100`, y no todos los cursos del listado parecen tener sus requisitos declarados. La integridad del catálogo es esencial porque de él dependen las recomendaciones.
- “Asignatura optativa” aparece como códigos genéricos con créditos distintos. Se debe definir cómo se registran las optativas efectivamente cursadas y los requisitos de selección.

### Desajustes entre SQL y backend

- La consulta `ListarAsignaturas` lee `c.estado`, pero la tabla `calificaciones` descrita en `BD.txt` no define `estado`.
- `CompletarAsignatura` actualiza `asignaturas` por id, aunque la calificación y el avance son datos de cada estudiante y deberían pertenecer a su registro académico. Además, el esquema de `asignaturas` no define `completada` ni `calificacion`.
- La ruta `PUT /subject/:id` recibe `completada` y `calificacion`, pero no relaciona la operación con un estudiante ni con un período.
- El cliente confía en un `estudianteId` enviado en el cuerpo o en el `id` de la URL; los endpoints de asignaturas no aplican el middleware de autenticación. La identidad y permisos deben derivarse de una sesión validada en el servidor.
- La validación actual de prerrequisitos no representa bien sus reglas: no valida el curso objetivo ni el estado de cada requisito de forma consistente, y puede responder errores genéricos o mensajes vacíos.
- El reinicio y la inscripción usan campos como `estado` que no aparecen en el DDL; algunas rutas pueden dejar cambios incompletos si hay errores.
- En el cliente, varios `fetch` no comprueban `res.ok` ni muestran fallos de red; `showInfo` conserva el último semestre en una variable global, lo que puede afectar un nuevo renderizado.

### Autenticación, privacidad y experiencia de uso

- La cookie JWT no muestra configuración explícita de `httpOnly`, `secure` y `sameSite`; la expiración se calcula desde variables de entorno y debe validarse como configuración.
- El middleware intenta leer y validar la cookie manualmente, consulta al usuario por nombre y no garantiza un rechazo explícito en todos los caminos de error.
- La interfaz persiste el usuario en `localStorage`, mientras que el servidor también usa una cookie. La fuente de identidad debe ser solo la sesión verificada por el servidor, no datos editables del navegador.
- El formulario de registro envía la matrícula convertida a número, lo que puede alterar identificadores y pierde la semántica de texto; debe validarse y conservarse como cadena.
- La calificación no tiene validación de rango ni estado asociado. La interfaz solicita solo una nota y no una fecha/período.
- Como matrícula, correo, contraseña y notas son datos personales, se deben definir minimización de datos, controles de acceso, política de eliminación, copias de seguridad y manejo de incidentes antes de publicar el servicio.
- El proyecto sirve el frontend y usa un origen CORS fijo de desarrollo. Al separar o desplegar frontend y API, habrá que configurar los orígenes permitidos por entorno.

### Migración a la tecnología deseada

El estado actual no coincide aún con la arquitectura prevista: hay que migrar consultas y esquema de MySQL a PostgreSQL, pasar backend y frontend a TypeScript e incorporar Angular. Conviene hacerlo por capas, conservando primero una especificación y pruebas de reglas, en vez de traducir todo de una sola vez. El ORM debe elegirse antes de fijar las migraciones; no hay uno preexistente que sea necesario conservar.

El archivo `backend/.env` figura entre los archivos versionados. Sin abrir ni copiar su contenido, verifica si contiene credenciales o secretos. Si los contiene, retíralos del repositorio y rota esos valores; después usa un archivo de ejemplo con nombres de variables y valores ficticios.

## 4. Recomendaciones funcionales antes de implementar

1. **Aclarar qué significa “aprobada”.** Definir escala de notas, nota mínima, retiros, incompletos, convalidaciones, equivalencias y reglas para repetir una materia. No inferir estas reglas de `completada`.
2. **Separar el catálogo institucional del avance del estudiante.** Una asignatura y sus créditos pertenecen a una versión del plan; intentos, nota y fechas pertenecen al historial del estudiante.
3. **Versionar planes y reglas.** Conservar vigencia, carrera, recinto si aplica, fuente oficial y fecha de revisión. No sobrescribir el pensum antiguo cuando cambie el currículo.
4. **Modelar períodos académicos y múltiples intentos.** Registrar período, fecha o rango de cursado, estado final, calificación y créditos computables. Permitir intentos repetidos sin perder los previos.
5. **Precisar el cálculo del índice.** Confirmar fórmula oficial, escala de calificaciones, créditos que entran al numerador/denominador, redondeo, retiros, repetición y tratamiento de convalidaciones. Mostrar desglose y advertir que es una estimación personal, no un índice oficial de la UASD.
6. **Distinguir elegibilidad de recomendación.** Primero indicar qué asignaturas cumplen los requisitos; luego permitir que el estudiante priorice por carga de créditos, disponibilidad real de oferta, horario, avance y objetivos. No recomendar como disponible una materia cuya oferta/horario no se conoce.
7. **Explicar cada resultado.** Mostrar por qué una materia está disponible o bloqueada, qué requisitos faltan y qué supuestos se usaron en el índice y la recomendación.
8. **Añadir importación y corrección de datos.** La carga inicial del plan debería validarse contra una fuente oficial y contar con vista previa, reporte de errores, deduplicación y revisión antes de publicar.
9. **Diseñar para accesibilidad y continuidad.** Considerar uso móvil, navegación por teclado, etiquetas accesibles, exportación/impresión del progreso y respaldo/recuperación de la cuenta.
10. **Definir límites del producto.** La herramienta orienta y organiza; no sustituye la consulta del sistema oficial ni garantiza que una materia pueda inscribirse institucionalmente.

## 5. Hoja de ruta propuesta

El orden prioriza la veracidad académica y el modelo de datos antes de ampliar funcionalidades. Cada fase debe terminar con sus criterios de salida satisfechos antes de avanzar.

> El detalle ejecutable de cada fase —tareas, entregables y criterios de salida— está en [`fases-de-desarrollo.md`](./fases-de-desarrollo.md). Las funcionalidades y detalles a considerar están en [`ideas-y-alcance.md`](./ideas-y-alcance.md).

La guía detallada refina esta hoja de ruta para separar mejor los entregables. Esta es la equivalencia:

| Hoja de ruta (este documento) | Guía detallada |
| --- | --- |
| Fase 0 — Descubrimiento | Fase 0 |
| Fase 1 — Especificación y arquitectura | Fase 1 |
| Fase 2 — Fundamentos del repositorio | Fase 2 |
| Fase 3 — Modelo y catálogo | Fases 3 y 4 |
| Fase 4 — API, identidad y seguridad | Fase 5 |
| Fase 5 — Historial y notas | Fase 6 |
| Fase 6 — Índice estimado | Fase 7 |
| Fase 7 — Angular | Fase 9 |
| Fase 8 — Elegibilidad y planificación | Fases 8 y 10 |
| Fase 9 — Pruebas, privacidad y despliegue | Fases 11 y 12 |
| Fase 10 — Otras carreras | Fase 13 |

### Fase 0 — Descubrimiento y validación de reglas

- Alcance inicial confirmado: pruebas locales con información ficticia; no publicar ni abrir registro durante el desarrollo.
- El plan 200820 se transcribió a `database/catalogo-plan-200820.json`; quedan referencias de prerrequisitos marcadas para verificación antes de activar elegibilidad.
- La fórmula y escala del índice se aplazaron hasta la fase de implementación del cálculo.
- Carreras, versiones, intentos, optativas y reglas AND/OR/correquisito tienen un modelo inicial documentado; falta confirmar la asignación de fechas a períodos académicos.

**Salida:** reglas académicas documentadas; catálogo inicial con fuente y fecha; referencias dudosas y período académico pendientes de verificación.

### Fase 1 — Especificación del MVP y arquitectura

- Definir historias de usuario y permisos para visitante, estudiante y futuro administrador/editor de catálogos.
- Acordar límites explícitos del MVP: cuenta, avance, historial de notas, índice estimado y consulta de materias elegibles.
- Definir contratos API, errores, formato de fechas, precisión numérica, seguridad de sesión y estrategia de configuración por entorno.
- Elegir ORM y herramientas de migración compatibles con PostgreSQL (por ejemplo, Prisma o TypeORM) y documentar la decisión; usar migraciones versionadas desde el inicio.
- Crear criterios de aceptación y ejemplos de prueba a partir de las reglas de Fase 0.

**Salida:** especificación funcional/técnica revisable y decisiones de arquitectura registradas.

### Fase 2 — Fundamentos del repositorio y entorno de desarrollo

- Ordenar la estructura del proyecto para backend Express + TypeScript y frontend Angular + TypeScript, con comandos reproducibles.
- Configurar PostgreSQL local, variables de entorno, validación de configuración, formato, lint, compilación y pruebas.
- Configurar `.gitignore`, `.env.example` y limpieza segura de secretos versionados; no reutilizar credenciales expuestas.
- Añadir CI para instalar dependencias, ejecutar lint, pruebas y compilación.

**Salida:** una persona puede clonar, configurar con valores locales, levantar ambos componentes y ejecutar las verificaciones documentadas.

### Fase 3 — Modelo de datos, migraciones y catálogo oficial

- Diseñar y migrar tablas para usuarios, carreras, versiones de plan, asignaturas, créditos, prerrequisitos y sus reglas, períodos académicos e intentos del estudiante.
- Definir claves, restricciones, índices y reglas de borrado/actualización; mantener historial académico sin sobrescribir intentos.
- Importar el plan de Informática mediante un proceso repetible y validaciones de códigos, créditos, referencias y ciclos de prerrequisitos.
- Preparar datos de desarrollo separados de los datos validados para cualquier despliegue.

**Salida:** migraciones reproducibles y catálogo íntegro que pasa validaciones automatizadas y revisión contra la fuente.

### Fase 4 — API, identidad y seguridad

- Implementar registro, inicio/cierre de sesión, sesión actual y autorización basada en la identidad autenticada.
- Crear endpoints tipados para planes, asignaturas, avance, períodos e intentos; validar entradas y responder errores coherentes.
- Aplicar controles de seguridad acordes al despliegue: cookies seguras, CORS limitado, protección CSRF si la sesión por cookie lo requiere, límites de solicitudes y manejo centralizado de errores.
- Impedir que el cliente determine el estudiante afectado mediante IDs arbitrarios.

**Salida:** pruebas de API cubren acceso permitido/denegado, validación y aislamiento de datos entre estudiantes.

### Fase 5 — Historial académico y registro de notas

- Permitir registrar intentos por período y estado (por ejemplo, cursando, aprobada, reprobada, retirada), con nota y fechas según las reglas acordadas.
- Permitir corregir datos manteniendo una política clara de auditoría/historial y confirmación de acciones destructivas.
- Mostrar avance del estudiante sobre la versión de su plan, distinguiendo no cursada, en curso y completada.

**Salida:** se conservan varios intentos y períodos; modificar el historial de un estudiante no modifica el catálogo ni los datos de otros.

### Fase 6 — Índice general estimado

- Implementar la fórmula como servicio independiente de la interfaz y del ORM.
- Mostrar índice, créditos incluidos y desglose verificable; especificar precisión y redondeo.
- Cubrir con pruebas aprobadas los casos normales y los casos especiales acordados en Fase 0.
- Permitir comparar la estimación manual con el índice oficial sin presentar la estimación como dato institucional.

**Salida:** resultados reproducibles, trazables a intentos y período, con casos de referencia validados.

### Fase 7 — Angular: progreso y experiencia del estudiante

- Construir autenticación, selección/visualización del plan, historial por período y edición del avance.
- Incluir filtros por semestre del plan, estado y código/nombre; diseño adaptable y accesible.
- Mostrar claramente errores, confirmaciones, estados de carga y explicaciones del progreso.

**Salida:** flujos principales utilizables en móvil y escritorio, con pruebas de interfaz para los escenarios críticos.

### Fase 8 — Elegibilidad y planificación del próximo período

- Calcular elegibilidad usando prerrequisitos y estados académicos válidos, no solo una casilla de “completada”.
- Presentar materias elegibles y bloqueadas con explicación.
- Permitir crear una propuesta de carga y sumar créditos; incorporar límites de créditos, horarios y oferta solo cuando sus reglas y datos estén disponibles.
- Mantener la propuesta como planificación personal, separada de una inscripción institucional real.

**Salida:** recomendaciones explicables y pruebas para prerrequisitos múltiples, alternativas, repetición y cursos en progreso.

### Fase 9 — Pruebas integrales, privacidad y despliegue

- Completar pruebas unitarias, integración con PostgreSQL, API y flujos de extremo a extremo.
- Probar importación/restauración de respaldos, migraciones, rendimiento de consultas y accesibilidad.
- Documentar privacidad, retención, recuperación de cuenta, monitoreo y respuesta a incidentes.
- Desplegar primero en un entorno de prueba, verificar configuración y hacer una prueba piloto con usuarios voluntarios.

**Salida:** checklist de lanzamiento aprobado, datos respaldados y restauración probada, sin fallos críticos abiertos.

### Fase 10 — Ampliación a otras carreras y mejoras posteriores

- Incorporar planes y versiones de otras carreras con el mismo proceso de validación.
- Evaluar importación/exportación, recordatorios, seguimiento de cambios de plan, horarios reales y analítica solo después de asegurar calidad y permisos de los datos.
- Priorizar funcionalidades con retroalimentación del piloto y mantener compatibilidad con historiales existentes.

**Salida:** nuevos planes se agregan como datos versionados, sin alterar historiales ni reglas de las carreras ya publicadas.

## 6. Criterios transversales de calidad

- Las reglas académicas críticas deben tener pruebas unitarias con ejemplos revisados.
- Las operaciones que cambian historial deben ser transaccionales y evitar duplicaciones bajo solicitudes simultáneas.
- Toda recomendación debe poder explicarse y mostrar qué datos/reglas la produjeron.
- Las migraciones deben poder ejecutarse desde una base vacía y tener un plan de respaldo/recuperación.
- El estudiante solo debe acceder a su propio historial; los cambios al catálogo deben estar restringidos y auditados.
- La interfaz y la documentación deben llamar al índice “estimado” hasta que exista una integración oficial autorizada.

## 7. Primera tarea sugerida al retomar

No comenzar por convertir los archivos JavaScript actuales a TypeScript. Primero completar Fase 0: corregir y verificar el catálogo y las reglas académicas. Después diseñar el modelo que soporte intentos y períodos; así se evita trasladar al nuevo stack las limitaciones del esquema actual.
