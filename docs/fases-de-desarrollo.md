# Fases de desarrollo

> Documento de trabajo para retomar el proyecto fase por fase.
>
> Documentos relacionados:
> - [`revision-y-hoja-de-ruta.md`](./revision-y-hoja-de-ruta.md): diagnóstico del repositorio y hallazgos.
> - [`ideas-y-alcance.md`](./ideas-y-alcance.md): funcionalidades, detalles a considerar y backlog priorizado.
> - [`../database/schema.sql`](../database/schema.sql): propuesta de modelo relacional para PostgreSQL.
> - [`../database/modelo-datos.svg`](../database/modelo-datos.svg): diagrama del modelo.

## Cómo usar este documento

1. **Una fase a la vez.** No se empieza una fase hasta cumplir los criterios de salida de la anterior.
2. **Cada fase deja algo verificable:** código, migración, documento o decisión registrada.
3. **Cada fase termina en una rama/PR** con su demo y su documentación actualizada.
4. Marca las casillas a medida que avanzas. Si una tarea cambia, actualiza el documento en el mismo PR.
5. Las reglas académicas **no se inventan**: se validan con la UASD y se congelan con ejemplos de prueba antes de programarlas.
6. El índice se llama **estimado** hasta que exista una integración oficial autorizada.

## Estado de partida (resumen)

| Área | Lo que hay | Lo que falta |
| --- | --- | --- |
| Backend | Express 5 + JavaScript, MySQL (`mysql2`), JWT en cookie | TypeScript, PostgreSQL, ORM, validación, pruebas, capas claras |
| Base de datos | `backend/BD.txt` con DDL híbrido (MySQL/PostgreSQL) y datos parciales | Esquema PostgreSQL íntegro, migraciones, versiones de pensum, períodos, intentos |
| Frontend | HTML/CSS/JS nativo con `fetch` y `localStorage` | Angular + TypeScript, rutas, guards, estados de carga/error, accesibilidad |
| Dominio | Inscripción básica y “publicar” una nota | Historial por período, índice, elegibilidad, recomendaciones, optativas |
| Repositorio | `node_modules` y `.env` versionados; sin pruebas ni CI | `.gitignore`, limpieza de secretos, lint, test, CI/CD |
| Documentación | Revisión y modelo propuesto | Guía de fases, reglas académicas, ADRs, contratos de API |

El detalle de los hallazgos está en [`revision-y-hoja-de-ruta.md`](./revision-y-hoja-de-ruta.md). No conviene traducir el prototipo actual a TypeScript/Angular tal cual: primero hay que corregir el modelo y las reglas.

## Principios que guían el orden

- **Primero las reglas, después el código.** Un cálculo correcto con mala interfaz es útil; una interfaz bonita con reglas incorrectas es peligrosa.
- **El catálogo es institucional; el avance es personal.** Se separan siempre.
- **El pensum se versiona, no se sobrescribe.** Cambiar el currículo no puede reescribir historiales.
- **Los intentos no se borran.** Se corrigen con auditoría; se conservan los intentos previos.
- **Toda recomendación se explica.** “Puedes inscribir X porque aprobaste Y” o “no puedes porque te falta Z”.
- **Elegibilidad académica ≠ disponibilidad real.** Una materia puede ser elegible y no ofertarse ese período.
- **Seguridad y privacidad desde el diseño.** La identidad sale de la sesión del servidor, nunca de un `id` enviado por el navegador.

## Decisiones pendientes antes de codificar

| Tema | Opciones | Recomendación inicial | Fase |
| --- | --- | --- | --- |
| ORM | Prisma, Drizzle, TypeORM | Prisma por migraciones versionadas, tipado y ecosistema; confirmar con una prueba pequeña | 1 |
| Sesión | Cookie de sesión en servidor vs JWT | Cookie `httpOnly` + sesión revocable en PostgreSQL; si se usa JWT, access corto + refresh | 1 |
| Estructura | Monorepo vs carpetas separadas | Monorepo simple con `apps/api`, `apps/web` y `packages/domain` | 2 |
| Validación | Zod, class-validator, Yup | Zod en la API y tipos derivados para el cliente | 1 |
| Pruebas | Vitest/Jest + Supertest + Playwright | Vitest + Supertest para API y Playwright para flujos críticos | 2 |
| UI | Angular Material, Tailwind, PrimeNG | Material o Tailwind con componentes propios; decidir por accesibilidad y velocidad | 9 |
| Fórmula del índice | Código fijo vs configuración | Función pura + parámetros versionados en base de datos | 7 |
| Fuente del pensum | PDF oficial, portal, coordinación | Documento oficial con `source_url` y `verified_at`; nunca “de memoria” | 0 |
| Despliegue | VPS, Render/Railway/Fly.io, Docker | Decidir en Fase 12; dejar todo dockerizado desde Fase 2 | 12 |
| Registro | Abierto vs solo UASD | Desarrollo local con datos ficticios; no publicar hasta que el producto esté terminado | 0 |

## Mapa de fases

| Fase | Objetivo | Depende de | Entregable clave | Esfuerzo |
| --- | --- | --- | --- | --- |
| 0 | Validar reglas y pensum | — | Reglas académicas documentadas + catálogo fuente | M |
| 1 | Especificar MVP y arquitectura | 0 | Spec, contratos API y ADRs | M |
| 2 | Preparar repositorio y entorno | 1 | Proyecto reproducible con lint/test/CI | S–M |
| 3 | Modelo de datos y migraciones | 0, 1 | PostgreSQL migrable desde cero | M |
| 4 | Cargar catálogo del pensum | 3 | Plan de Informática validado e importable | M |
| 5 | Identidad y seguridad | 3 | Registro/login/autorización probados | M |
| 6 | Historial académico y notas | 5 | Intentos por período con auditoría | M–L |
| 7 | Índice general estimado | 0, 6 | Motor de índice con casos de referencia | S–M |
| 8 | Elegibilidad y recomendaciones | 4, 6, 7 | Motor explicable de materias elegibles | L |
| 9 | Frontend Angular (núcleo) | 5–8 | Flujos principales usables | L |
| 10 | Planificador del próximo semestre | 8, 9 | Propuesta de carga con créditos y avisos | M |
| 11 | Calidad, privacidad y accesibilidad | 9, 10 | QA, revisión de seguridad y privacidad | M |
| 12 | Despliegue, piloto y operación | 11 | Entorno estable + retroalimentación real | M |
| 13 | Nuevas carreras y evolución | 12 | Catálogo multi-carrera y mejoras | L |

**Esfuerzo orientativo:** S = días, M = 1–2 semanas, L = 2–4 semanas. Depende de tu disponibilidad y de la calidad de los datos oficiales.

## Hitos

- **Hito A — Base técnica (fases 0–3):** reglas y modelo listos; cualquiera puede levantar el proyecto.
- **Hito B — Núcleo académico (fases 4–6):** catálogo cargado e historial personal funcionando.
- **Hito C — Inteligencia (fases 7–8):** índice y recomendaciones explicables.
- **Hito D — Producto usable (fases 9–10):** interfaz Angular y planificador.
- **Hito E — Piloto (fases 11–12):** calidad, privacidad y despliegue.
- **Hito F — Expansión (fase 13):** otras carreras y mejoras.

---

## Fase 0 — Descubrimiento y reglas académicas

**Objetivo:** convertir las reglas de la UASD en una especificación verificable antes de programarlas.

**Estado: completada para el MVP.** La fórmula del índice, las convalidaciones y dos expresiones de requisitos pendientes se reservan para las fases en que se implementen esas funciones.

### Tareas

- [x] Registrar el plan 200820 como vigente para el alcance inicial y transcribir sus materias, equivalencias, optativas y requisitos en [`../database/catalogo-plan-200820.json`](../database/catalogo-plan-200820.json).
- [x] Registrar fuente oficial, URL, páginas de origen y fecha de cotejo en el catálogo.
- [x] Definir estados de avance: `in_progress`, `passed`, `failed`, `withdrawn`, `incomplete`; el índice y la escala quedan aplazados.
- [x] Conservar intentos repetidos sin reemplazar el historial; solo `passed` satisface la materia y `withdrawn` no elimina el registro.
- [x] Registrar las convenciones del plan para AND, OR y correquisitos; marcar códigos sin correspondencia y notaciones dudosas para revisión antes de activar elegibilidad.
- [x] Definir que se puede cursar más de una opción optativa, pero una aprobada de la lista basta para completar cada espacio.
- [x] Definir primer semestre, verano y segundo semestre por año, con fechas aproximadas configurables y selección/corrección manual.
- [x] Definir el alcance inicial: desarrollo/pruebas locales con datos ficticios, sin acceso público ni oferta académica real.
- [x] Crear historiales sintéticos de prueba para validar avance, repetición, retiro y prerrequisitos.
- [x] Confirmar que los códigos de prerrequisito ajenos al plan 200820 son correctos; conservarlos separados y no forzar mapeos.
- [x] Registrar las expresiones dudosas de `INF-5190` y `INF-2060`/`INF-2070` para revisarlas antes de activar elegibilidad.

### Entregables

- `docs/reglas-academicas.md` y `database/catalogo-plan-200820.json` con fuente, catálogo y reglas confirmadas.
- Lista de decisiones cerradas y lista de supuestos pendientes.

### Criterios de salida

- Las reglas de alcance, intentos, períodos, optativas y avance están documentadas; los rangos académicos se muestran como aproximados y corregibles.
- El catálogo transcrito coincide con los totales y datos visibles del documento; los códigos externos y dos notaciones dudosas quedan registrados como limitaciones explícitas para la elegibilidad.
- Los historiales sintéticos permiten probar progreso, repetición, retiro y bloqueos.
- El plan de Informática está identificado sin ambigüedad (versión y vigencia).

### Riesgos y notas

- Si el pensum oficial no está disponible, **no inventar datos**: usar un plan marcado como “borrador” y no publicarlo.
- La fórmula y escala del índice están aplazadas según decisión del proyecto; no incluirlas como bloqueo de esta fase.

---

## Fase 1 — Especificación del MVP y arquitectura

**Objetivo:** acordar qué se construye, cómo se expone y con qué decisiones técnicas.

**Estado: completada y aprobada.** Esta fase definió el alcance y las decisiones técnicas; la implementación empieza en la Fase 2.

### Tareas

- [x] Escribir historias de usuario para estudiante y administrador/editor de catálogo; el visitante público se excluye durante el desarrollo local.
- [x] Definir los flujos del MVP:
  - Registro e inicio de sesión.
  - Onboarding: elegir carrera y versión del plan.
  - Registrar/editar un intento (período, estado, nota, fechas).
  - Ver avance por semestre del plan.
  - El índice y su desglose quedan explícitamente fuera del MVP actual y se retoman en Fase 7.
  - Ver materias elegibles y bloqueadas con explicación.
  - Crear una propuesta de carga para el próximo período.
- [x] Definir qué **no** hace el MVP (inscripción oficial, horarios reales, pagos, índice, acceso público y otras carreras).
- [x] Definir permisos y reglas de acceso (estudiante solo ve lo suyo; admin publica catálogo; no se acepta ID de estudiante del cliente).
- [x] Crear borrador de **contratos de API v1** en [`api-v1.yaml`](./api-v1.yaml):
  - `POST /auth/register`, `POST /auth/login`, `POST /auth/logout`, `GET /auth/me`.
  - `GET /careers`, `GET /careers/:id/curricula`, `GET /curricula/:id/courses`.
  - `GET /me/curriculum`, `GET /me/attempts`, `POST /me/attempts`, `PATCH /me/attempts/:id` (corregir o retirar; conservar historial).
  - `GET /me/progress`, `GET /me/eligibility`.
  - `GET/POST/PATCH/DELETE /me/study-plans`.
- [x] Definir convenciones iniciales: ISO 8601, zona `America/Santo_Domingo`, períodos explícitos, errores Problem Details y reglas de propiedad.
- [x] Aprobar Prisma y migraciones PostgreSQL (`ADR-001`).
- [x] Aprobar sesiones del servidor almacenadas en PostgreSQL (`ADR-002`).
- [x] Aprobar npm workspaces conservando inicialmente `backend/` y `frontend/` (`ADR-003`).
- [x] Aprobar Vitest + Supertest + Playwright (`ADR-004`) y API REST/OpenAPI (`ADR-005`).
- [x] Definir estrategia de pruebas y criterios de aceptación por flujo, pendiente de configurar tooling en Fase 2.
- [x] Hacer wireframes de baja fidelidad en [`wireframes-mvp.md`](./wireframes-mvp.md).

### Entregables

- [`especificacion-mvp.md`](./especificacion-mvp.md).
- [`api-v1.yaml`](./api-v1.yaml).
- [`decisiones/`](./decisiones/) con propuestas ADR de ORM, sesión, estructura, pruebas y API.
- [`wireframes-mvp.md`](./wireframes-mvp.md).

### Criterios de salida

- Cada flujo del MVP tiene criterios de aceptación verificables.
- El contrato de API permite trabajar backend y frontend en paralelo.
- Las decisiones técnicas tienen justificación, alternativa y aprobación documentadas; se puede iniciar la Fase 2.

---

## Fase 2 — Fundamentos del repositorio y entorno

**Objetivo:** que cualquier persona pueda clonar, configurar y ejecutar el proyecto con comandos reproducibles.

### Tareas

- [ ] Crear un `.gitignore` raíz que excluya `node_modules/`, `.env`, builds, cobertura y archivos temporales.
- [ ] **Sacar `node_modules/` del control de versiones** (hoy hay más de 1200 archivos de dependencias versionados).
- [ ] Sacar `backend/.env` del repositorio, rotar cualquier secreto que contenga y crear `.env.example` con valores ficticios.
- [ ] Definir la estructura:
  ```text
  apps/api/            # Express + TypeScript
  apps/web/            # Angular + TypeScript
  packages/domain/     # reglas puras: índice, elegibilidad, prerrequisitos
  packages/shared/     # tipos/DTO compartidos
  database/            # migraciones, seeds, scripts de importación
  docs/                # documentación y ADRs
  docker-compose.yml   # PostgreSQL local
  ```
  (Si prefieres algo más simple, mantén `backend/` y `frontend/`, pero separa `domain` de infraestructura.)
- [ ] Configurar TypeScript en modo estricto para API y frontend.
- [ ] Configurar Express con capas: rutas → controladores → servicios → repositorios.
- [ ] Configurar Angular con routing, entornos y proxy de desarrollo.
- [ ] Añadir ESLint, Prettier y scripts de formato/lint.
- [ ] Añadir Vitest (o Jest) + Supertest para API y la configuración de pruebas de Angular.
- [ ] Añadir `docker-compose.yml` con PostgreSQL y un volumen persistente.
- [ ] Validar variables de entorno al arrancar (sin valores por defecto inseguros).
- [ ] Configurar CI: instalar, lint, typecheck, test y build.
- [ ] Documentar en `README.md`: requisitos, instalación, base de datos, comandos y solución de problemas.

### Entregables

- Proyecto base que arranca API y frontend.
- `docker-compose.yml` con PostgreSQL.
- CI verde en el repositorio.
- `README.md` reproducible y `.env.example`.

### Criterios de salida

- Un clon limpio se configura siguiendo el README sin pasos ocultos.
- `lint`, `typecheck`, `test` y `build` pasan en CI.
- No hay secretos ni dependencias instaladas versionadas.

### Riesgos y notas

- No reutilices credenciales que hayan estado expuestas en Git; genera nuevas.
- Si el repositorio ya es público, asume que los secretos del historial están comprometidos.

---

## Fase 3 — Modelo de datos y migraciones

**Objetivo:** implementar el esquema PostgreSQL de forma reproducible y con integridad.

### Tareas

- [ ] Revisar [`database/schema.sql`](../database/schema.sql) contra las reglas de Fase 0.
- [ ] Convertir el esquema en **migraciones versionadas** del ORM elegido.
- [ ] Verificar que las migraciones corran desde una base vacía y que exista un rollback probado.
- [ ] Revisar claves, restricciones, índices y reglas de borrado (`RESTRICT` en catálogo, `CASCADE` donde corresponda).
- [ ] Evaluar y añadir, si las reglas lo exigen:
  - [ ] `course_equivalences` para equivalencias/convalidaciones entre planes.
  - [ ] Reglas de prerrequisito con tipo: curso aprobado, nota mínima, créditos mínimos, índice mínimo, correquisito.
  - [ ] `elective_slots` o requisitos de optativa por créditos/rango.
  - [ ] `course_offerings` (período, recinto, sección, horario) si se modelará oferta real.
  - [ ] `index_policies` con fórmula, escala, redondeo y reglas de inclusión.
  - [ ] `index_snapshots` para guardar estimaciones por período.
  - [ ] `audit_events` para cambios sensibles.
  - [ ] Tablas de sesión, verificación de correo y recuperación de contraseña si no se usa un proveedor.
- [ ] Añadir un índice único parcial para impedir dos intentos “en curso” de la misma materia en el mismo plan.
- [ ] Definir precisión numérica: notas y créditos con `NUMERIC`, no `FLOAT`.
- [ ] Crear datos semilla de desarrollo **separados** de los datos reales.
- [ ] Escribir pruebas de integridad: duplicados, referencias inválidas, ciclos de prerrequisitos, rangos de nota.
- [ ] Actualizar el diagrama [`modelo-datos.svg`](../database/modelo-datos.svg) si cambia el modelo.

### Entregables

- Migraciones versionadas y probadas.
- Script de seed de desarrollo.
- Pruebas de integridad del esquema.
- Diagrama actualizado.

### Criterios de salida

- `migrate` funciona desde cero y `rollback` deja la base limpia.
- Las restricciones impiden datos imposibles (nota fuera de rango, intento duplicado, referencia huérfana).
- El modelo soporta varios intentos, varios períodos y varias versiones de plan.

### Riesgos y notas

- El `backend/BD.txt` actual mezcla sintaxis de MySQL y PostgreSQL, tiene líneas separadoras que no son SQL y un nombre de tabla mal escrito (`asigrequisitosnaturas`). No debe ejecutarse tal cual.
- No guardes el índice como único dato calculado: guárdalo como estimación/snapshot y recalcula desde los intentos.

---

## Fase 4 — Catálogo del pensum e importación

**Objetivo:** cargar el plan de Informática de forma validada, repetible y trazable.

### Tareas

- [ ] Definir el formato de importación (CSV/JSON) con columnas: código, nombre, créditos, horas, semestre sugerido, tipo, prerrequisitos.
- [ ] Implementar un importador con **vista previa** y **reporte de errores** antes de publicar.
- [ ] Validar:
  - [ ] Códigos únicos dentro de la versión del plan.
  - [ ] Créditos y horas no negativos.
  - [ ] Prerrequisitos existentes en la misma versión.
  - [ ] Ausencia de ciclos en el grafo de prerrequisitos.
  - [ ] Suma de créditos contra el total oficial.
  - [ ] Optativas con sus créditos y reglas.
- [ ] Cargar el plan de Informática y compararlo contra la fuente oficial.
- [ ] Publicar la versión del plan como **inmutable**.
- [ ] Crear un script/CLI o endpoint de administración para reimportar sin romper historiales.
- [ ] Guardar `source_description`, `source_url` y `verified_at` en la versión del plan.

### Entregables

- Importador con reporte de validación.
- Plan de Informática cargado y revisado.
- Documento con diferencias encontradas y decisiones tomadas.

### Criterios de salida

- El catálogo pasa todas las validaciones automáticas.
- Una persona distinta puede revisar el reporte y confirmar que coincide con la fuente.
- Reimportar el mismo plan no duplica datos.

### Riesgos y notas

- Los datos del `BD.txt` actual no están completos ni verificados; úsalos solo como punto de partida.
- Si cambia el pensum, crea una nueva versión; no edites la publicada.

---

## Fase 5 — Identidad, autenticación y seguridad

**Objetivo:** que cada estudiante acceda solo a su información y que las credenciales se manejen de forma segura.

### Tareas

- [ ] Modelar usuarios, estudiantes y roles (`student`, `admin`, opcional `advisor`).
- [ ] Registro con matrícula como **texto** (nunca `parseFloat`), correo normalizado y validación de formato.
- [ ] Verificación de correo (recomendada) y recuperación de contraseña.
- [ ] Hash de contraseña con Argon2id o bcrypt con costo adecuado (≥ 12).
- [ ] Sesión en servidor con cookie `httpOnly`, `secure` en producción y `sameSite` adecuado.
- [ ] Protección CSRF si la sesión va por cookie (double-submit u origin check).
- [ ] Rate limiting en login/registro/recuperación y bloqueo temporal por intentos.
- [ ] Autorización por rol y por recurso: la identidad se deriva de la sesión, no de un `id` del cliente.
- [ ] Validación de entrada con Zod/esquema y respuestas de error consistentes.
- [ ] Helmet, límite de tamaño de cuerpo, CORS por entorno y manejo centralizado de errores.
- [ ] Auditoría de login, cambios de contraseña y acciones administrativas.
- [ ] Pruebas: acceso permitido/denegado, aislamiento entre estudiantes, token expirado, cookie ausente.

### Entregables

- Endpoints de autenticación y sesión.
- Middleware de autorización.
- Pruebas de seguridad básicas.
- Documento de configuración de secretos.

### Criterios de salida

- Un estudiante no puede leer ni modificar datos de otro cambiando un ID.
- Las credenciales inválidas responden `401`, no `500`.
- No hay secretos en el repositorio.
- Logout invalida la sesión en el servidor.

### Riesgos y notas

- El middleware actual llama `onlyAdmin` pero solo comprueba que exista un usuario autenticado; no hay rol de administrador real.
- El JWT actual usa el **nombre** como identidad y busca por nombre; dos personas con el mismo nombre podrían colisionar. Usa el `id`.

---

## Fase 6 — Historial académico y registro de notas

**Objetivo:** registrar el avance real por período, con intentos repetidos y trazabilidad.

### Tareas

- [ ] Implementar CRUD de intentos (`student_course_attempts`) con período, estado, nota, fechas y notas.
- [ ] Validar transiciones de estado y coherencia:
  - [ ] `passed` exige nota ≥ mínima.
  - [ ] `failed` exige nota < mínima.
  - [ ] `in_progress` no debería tener nota final.
  - [ ] `withdrawn`/`incomplete`/`transferred` según las reglas acordadas.
- [ ] Calcular `attempt_number` de forma segura y transaccional.
- [ ] Permitir corregir un intento con auditoría (quién, cuándo, valor anterior y nuevo).
- [ ] Impedir duplicados bajo solicitudes simultáneas (restricción única + transacción).
- [ ] Implementar importación masiva de historial (CSV) con vista previa y validación.
- [ ] Endpoint de progreso: créditos aprobados, en curso, faltantes y porcentaje por semestre.
- [ ] Mostrar historial por período y por materia.
- [ ] Pruebas: múltiples intentos, repetición, corrección, aislamiento por estudiante.

### Entregables

- API de intentos y progreso.
- Importador de historial.
- Pruebas de reglas y concurrencia.

### Criterios de salida

- Se conservan varios intentos de la misma materia sin sobrescribir.
- Cambiar el historial de un estudiante no afecta el catálogo ni a otros estudiantes.
- Toda corrección queda auditada.

### Riesgos y notas

- El prototipo actual actualiza la tabla `asignaturas` (catálogo) al “publicar” una nota; eso debe desaparecer.
- No borres intentos: usa estados o un campo de anulación con auditoría.

---

## Fase 7 — Índice general estimado

**Objetivo:** calcular el índice con la fórmula validada, de forma reproducible y explicable.

### Tareas

- [ ] Implementar el cálculo como **función pura** en `packages/domain`, sin depender del ORM ni de Express.
- [ ] Parametrizar escala, nota mínima, redondeo, inclusión de retiros/convalidaciones y política de repetición.
- [ ] Calcular:
  - [ ] Índice general/acumulado.
  - [ ] Índice por período (si aplica).
  - [ ] Créditos considerados e ignorados.
- [ ] Mostrar desglose: materia, nota, créditos, puntos de calidad y aporte.
- [ ] Redondear exactamente como la UASD (documentar y validar antes de implementar esta fase).
- [ ] Comparar la estimación con el índice oficial cuando el estudiante lo conozca.
- [ ] Guardar snapshots opcionales por período para comparar evolución.
- [ ] Pruebas con casos de referencia validados para esta fase, incluyendo casos límite.

### Entregables

- Motor de índice con pruebas.
- Endpoint `GET /me/index-estimate`.
- Documento con fórmula, supuestos y ejemplos.

### Criterios de salida

- Los casos de referencia coinciden exactamente con el cálculo manual.
- El resultado se puede reconstruir desde los intentos.
- La interfaz y la API lo llaman “estimado”.

### Riesgos y notas

- No promedies créditos de materias retiradas ni reprobadas sin confirmar la regla.
- La repetición de materias es la fuente más común de diferencias con el índice oficial.

---

## Fase 8 — Elegibilidad y recomendaciones

**Objetivo:** decir qué materias puede tomar el estudiante y por qué, no solo mostrar una casilla.

### Tareas

- [ ] Implementar evaluación de prerrequisitos:
  - [ ] Grupos obligatorios (AND) y alternativas (OR).
  - [ ] Nota mínima, créditos mínimos e índice mínimo si aplican.
  - [ ] Correquisitos.
  - [ ] Estados válidos (`passed` para requisitos, `in_progress` solo para planificación condicional).
- [ ] Clasificar cada materia: completada, en curso, elegible, bloqueada, no ofertada (si hay oferta).
- [ ] Devolver **razones** de bloqueo: “falta INF-5120”, “necesitas 60 créditos”, “requiere índice ≥ 2.0”.
- [ ] Diseñar un puntaje de recomendación explicable:
  - [ ] Materias que desbloquean más materias.
  - [ ] Semestre sugerido del plan.
  - [ ] Equilibrio de créditos.
  - [ ] Evitar sobrecarga.
  - [ ] Penalizar materias en riesgo si el estudiante ya las reprobó.
- [ ] Separar “elegible académicamente” de “disponible en la oferta del período”.
- [ ] Añadir simulador “¿qué pasa si apruebo/repruebo X?”.
- [ ] Pruebas: prerrequisitos múltiples, alternativas, repetición, curso en progreso, ciclos.

### Entregables

- Motor de elegibilidad y recomendación.
- Endpoint `GET /me/eligibility` con explicaciones.
- Pruebas de escenarios.

### Criterios de salida

- Cada recomendación incluye una explicación legible.
- Una materia bloqueada indica exactamente qué falta.
- El sistema no recomienda materias ya aprobadas ni requisitos incumplidos.

### Riesgos y notas

- No presentes una recomendación como inscripción garantizada.
- Si no hay datos de oferta, dilo: “elegible, pero confirma disponibilidad en el portal de la UASD”.

---

## Fase 9 — Frontend Angular (núcleo)

**Objetivo:** construir la experiencia del estudiante sobre la API, con TypeScript y componentes mantenibles.

### Tareas

- [ ] Configurar Angular con componentes standalone, routing, guards e interceptores.
- [ ] Crear un cliente HTTP tipado (OpenAPI generado o interfaces compartidas).
- [ ] Pantallas:
  - [ ] Login, registro y recuperación.
  - [ ] Onboarding: carrera y versión del plan.
  - [ ] Dashboard: créditos, avance, índice estimado, próximos pasos.
  - [ ] Pensum: agrupado por semestre, filtros por estado/código/nombre, búsqueda.
  - [ ] Detalle de materia: prerrequisitos, intentos, estado y explicación.
  - [ ] Formulario de intento: período, estado, nota, fechas, validaciones.
  - [ ] Recomendaciones: elegibles, bloqueadas y motivos.
  - [ ] Perfil y privacidad: exportar/eliminar datos.
- [ ] Manejar estados de carga, error, vacío y confirmaciones de acciones destructivas.
- [ ] Diseño responsive (móvil primero) y accesible.
- [ ] Evitar `localStorage` para identidad; usar la sesión del servidor.
- [ ] Pruebas de componentes y flujos críticos con Playwright.

### Entregables

- Aplicación Angular funcional para los flujos del MVP.
- Guía de estilo y componentes reutilizables.
- Pruebas E2E de los flujos críticos.

### Criterios de salida

- Un estudiante puede registrarse, cargar su avance y ver índice/recomendaciones sin tocar la base de datos.
- La interfaz funciona en móvil y escritorio.
- Los errores de red/API se muestran al usuario, no se ignoran.

### Riesgos y notas

- No migres el JS actual línea por línea; reescribe con componentes y servicios.
- El `prompt()` para notas debe reemplazarse por un formulario validado.

---

## Fase 10 — Planificador del próximo semestre

**Objetivo:** convertir las recomendaciones en una propuesta de carga concreta y realista.

### Tareas

- [ ] Crear/editar un plan de estudio por período (`study_plans` + `study_plan_courses`).
- [ ] Añadir/quitar materias con validación de elegibilidad.
- [ ] Sumar créditos y advertir si se excede un límite configurable.
- [ ] Detectar conflictos básicos: materias ya aprobadas, duplicadas o bloqueadas.
- [ ] Marcar materias “condicionales” si dependen de un curso en progreso.
- [ ] Guardar borrador y finalizar (sin implicar inscripción oficial).
- [ ] Exportar/Imprimir la propuesta.
- [ ] Mostrar explicación de por qué se sugiere cada materia.

### Entregables

- Constructor de propuesta de carga.
- Exportación a PDF/impresión.
- Pruebas de límites y validaciones.

### Criterios de salida

- La propuesta se guarda y se recupera correctamente.
- No se pueden agregar materias bloqueadas.
- El estudiante entiende que es una planificación personal, no una inscripción.

---

## Fase 11 — Calidad, privacidad y accesibilidad

**Objetivo:** reducir riesgos antes de exponer el sistema a usuarios reales.

### Tareas

- [ ] Completar pruebas unitarias, de integración y E2E; definir cobertura mínima en reglas críticas.
- [ ] Pruebas de contrato entre Angular y API.
- [ ] Revisión de seguridad tipo OWASP: autenticación, autorización, inyección, XSS, CSRF, IDOR, rate limiting.
- [ ] Escaneo de dependencias y de secretos en CI.
- [ ] Revisar privacidad:
  - [ ] Consentimiento y finalidad.
  - [ ] Minimización de datos.
  - [ ] Exportación y eliminación de cuenta/datos.
  - [ ] Retención y backups.
  - [ ] Acceso restringido y auditado.
  - [ ] Marco legal aplicable (en República Dominicana, Ley 172-13 sobre protección de datos personales).
- [ ] Auditoría de accesibilidad WCAG 2.2 AA: teclado, foco, contraste, etiquetas, lectores de pantalla, errores anunciados.
- [ ] Pruebas de rendimiento en consultas de progreso/elegibilidad.
- [ ] Documentar limitaciones y avisos (“índice estimado”, “no sustituye el sistema oficial”).

### Entregables

- Reporte de QA.
- Checklist de seguridad y privacidad.
- Informe de accesibilidad.
- Documento de limitaciones.

### Criterios de salida

- No quedan fallos críticos abiertos.
- Los flujos críticos pasan E2E.
- Existe política de privacidad y mecanismo de eliminación/exportación.

---

## Fase 12 — Despliegue, piloto y operación

**Objetivo:** poner el sistema en un entorno estable y aprender de usuarios reales.

### Tareas

- [ ] Definir entornos: desarrollo, staging y producción.
- [ ] Configurar secretos en un gestor (no en `.env` versionado).
- [ ] Dockerizar API y frontend; configurar TLS y dominio.
- [ ] Configurar backups automáticos y **probar una restauración**.
- [ ] Configurar monitoreo: logs, errores (Sentry o similar), salud y alertas.
- [ ] Pipeline de despliegue con migraciones controladas.
- [ ] Pilotar con un grupo pequeño de estudiantes y recoger feedback.
- [ ] Medir: registro, carga de historial, uso de recomendaciones, errores.
- [ ] Escribir runbook: despliegue, rollback, incidentes, contacto.
- [ ] Revisar términos, privacidad y avisos legales.

### Entregables

- Entorno de staging y producción.
- Backups y restauración probada.
- Runbook y plan de incidentes.
- Reporte del piloto.

### Criterios de salida

- Un despliegue y un rollback se ejecutan sin pasos manuales ocultos.
- Existe una restauración de backup verificada.
- El piloto tiene retroalimentación documentada y priorizada.

---

## Fase 13 — Nuevas carreras y evolución

**Objetivo:** ampliar sin romper lo que ya funciona.

### Tareas

- [ ] Incorporar nuevas carreras y versiones de plan con el mismo proceso de validación de Fase 4.
- [ ] Crear una interfaz de administración para catálogos e importaciones.
- [ ] Evaluar mejoras según el piloto:
  - [ ] Notificaciones y recordatorios.
  - [ ] Exportación/importación avanzada.
  - [ ] Comparación de planes.
  - [ ] Analítica agregada y anónima.
  - [ ] Integraciones autorizadas.
- [ ] Mantener compatibilidad con historiales existentes.
- [ ] Revisar el modelo de datos con cada nueva regla académica.

### Criterios de salida

- Una nueva carrera se agrega como datos versionados, sin tocar código de dominio.
- Los historiales de carreras anteriores siguen intactos.
- Las nuevas funcionalidades no degradan seguridad, privacidad ni accesibilidad.

---

## Riesgos principales y mitigación

| Riesgo | Impacto | Mitigación |
| --- | --- | --- |
| Reglas académicas incorrectas | Recomendaciones e índice erróneos | Fase 0 estricta + casos de referencia + revisión con la UASD |
| Pensum incompleto o desactualizado | Catálogo inválido | Fuente oficial, `verified_at`, versión inmutable, reporte de importación |
| Confundir elegibilidad con oferta | El estudiante no puede inscribir lo recomendado | Separar ambos conceptos y mostrar aviso |
| Pérdida de historial al cambiar de plan | Datos irrecuperables | Versionado + equivalencias + nunca sobrescribir intentos |
| Acceso a datos de otro estudiante | Privacidad y confianza | Identidad desde sesión + pruebas de aislamiento |
| Secretos expuestos | Compromiso de cuentas | Sacar `.env` de Git, rotar, gestor de secretos |
| Índice oficial distinto al estimado | Mala experiencia | Mostrar desglose, comparar y etiquetar como estimado |
| Crecimiento del alcance | Nunca se termina el MVP | Fases con criterios de salida y lista explícita de “fuera de alcance” |

## Checklist de arranque (próximos 7 días)

- [ ] Responder el cuestionario de reglas académicas de Fase 0.
- [x] Registrar como referencia inicial el plan 200820 del catálogo oficial de Licenciatura en Informática.
- [ ] Decidir ORM, sesión y estructura del repositorio.
- [ ] Sacar `node_modules/` y `.env` del control de versiones; rotar secretos.
- [ ] Crear `docs/reglas-academicas.md` y `docs/fuente-pensum.md`.
- [ ] Revisar `database/schema.sql` contra las reglas y anotar cambios.
- [ ] Elegir una sola fase y abrir su rama de trabajo.

## Glosario

- **Pensum / plan de estudios:** conjunto de materias, créditos y reglas de una carrera en una versión y vigencia.
- **Versión del plan:** instantánea inmutable del pensum; los cambios curriculares crean otra versión.
- **Período académico:** semestre, trimestre o verano con fechas y código (por ejemplo, `2026-1`).
- **Intento:** una vez que un estudiante cursa una materia en un período; puede haber varios.
- **Estado del intento:** cursando, aprobada, reprobada, retirada/cancelada o incompleta. Una equivalencia o convalidación se registra por separado, no como intento.
- **Prerrequisito:** condición que debe cumplirse antes de cursar una materia; puede ser un curso aprobado, una nota mínima, créditos o índice.
- **Correquisito:** materia que debe cursarse junto con otra.
- **Elegibilidad:** cumplir las condiciones académicas para cursar una materia.
- **Oferta:** materias realmente disponibles en un período, con sección, horario y recinto.
- **Índice estimado:** cálculo propio con la fórmula de la UASD; no es un dato oficial.
