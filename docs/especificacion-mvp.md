# Especificación del MVP — seguimiento académico

> **Estado:** aprobado como alcance de referencia para iniciar la Fase 2.
> **Alcance de prueba:** ejecución local por el responsable del proyecto; utilizar únicamente datos ficticios.
> **Fuentes:** [reglas académicas](./reglas-academicas.md), [catálogo 200820](../database/catalogo-plan-200820.json) y [modelo de datos](./modelo-de-datos-explicado.md).

## 1. Propósito

Permitir que un estudiante de Licenciatura en Informática registre su avance académico en el plan UASD 200820 y obtenga una vista clara de materias aprobadas, intentos previos, requisitos pendientes y una propuesta personal de materias para un próximo período.

La aplicación es de seguimiento y orientación: no reemplaza el sistema de la UASD ni realiza inscripciones oficiales. No calcula el índice en este MVP; se implementará después de validar la fórmula.

## 2. Usuarios y permisos

### Estudiante

- Crea y administra su propia cuenta de desarrollo.
- Solo puede leer y modificar su perfil, intentos y planes de estudio.
- Se asocia al plan vigente de Informática 200820; cambiar de versión requiere una acción explícita y conserva la asociación previa.
- Los datos de notas, períodos y estados son declarados por el estudiante.

### Administrador del catálogo

- Puede publicar el catálogo versionado y corregir datos fuente.
- En el MVP, la carga y revisión puede ejecutarse mediante scripts controlados; una interfaz de administración no es requisito.
- No puede editar intentos del estudiante sin una capacidad administrativa explícita y trazabilidad.

### Visitante

- No existe acceso público durante el desarrollo. Las rutas privadas requieren una sesión autenticada.

## 3. Historias de usuario y aceptación

### Registro y acceso

1. Como usuario de prueba, quiero crear una cuenta local con datos ficticios para usar el seguimiento.
   - El registro crea perfil y asociación a la versión vigente en una transacción.
   - La aplicación no solicita recinto ni comprueba matrícula contra UASD.
   - El entorno de desarrollo no se expone a internet ni se presenta como abierto al público.
2. Como estudiante, quiero iniciar y cerrar sesión para que otro usuario local no vea mis datos.
   - La identidad se obtiene de la sesión del servidor; la API nunca acepta un `studentId` para escoger el dueño del recurso.

### Historial académico

3. Como estudiante, quiero agregar una asignatura con período, fecha, nota y estado.
   - Una asignatura puede tener varios intentos; cada intento conserva período y fechas.
   - En un intento nuevo, la fecha inicial se propone con la fecha actual; el usuario puede indicar una fecha histórica.
   - El período sugerido se calcula usando rangos aproximados configurados por año para primer semestre, verano y segundo semestre. El usuario puede elegir o corregirlo.
   - Al guardar una nota, el resultado se marca `passed` por defecto. El estudiante puede indicar `failed` si reprobó; una cancelación se registra como `withdrawn`. Sin nota, un intento nuevo queda `in_progress`.
   - No se calcula aprobado/reprobado a partir del valor numérico hasta validar la escala UASD.
4. Como estudiante, quiero corregir o cancelar un intento sin perder el historial.
   - Cancelar se registra como `withdrawn`, con fecha de cierre; no se borra el intento.
   - Los intentos aprobados/reprobados no se eliminan por una corrección normal. Las correcciones relevantes conservan valor anterior, actor y fecha.
5. Como estudiante, quiero ver el avance de mi plan.
   - Se muestran materias aprobadas, en curso, reprobadas y retiradas por semestre recomendado.
   - Un curso se considera satisfecho si tiene un intento `passed` o un reconocimiento válido, no por tener una fila de intento.
   - Un espacio optativo se considera satisfecho con una opción aprobada; otras opciones cursadas se conservan sin crear un segundo requisito.

### Elegibilidad y planificación

6. Como estudiante, quiero saber por qué una materia es elegible o está bloqueada.
   - Cada respuesta lista los requisitos cumplidos y faltantes.
   - Una materia sin datos suficientes o con una regla fuente pendiente se marca “por confirmar”, no se declara elegible sin advertencia.
   - Un correquisito que esté en curso se muestra como condición que debe seguir cumpliéndose en el período propuesto.
7. Como estudiante, quiero guardar una propuesta de carga para un período.
   - La propuesta puede guardar asignaturas del plan, incluyendo la opción optativa y el espacio al que se asocia.
   - Se informa qué prerrequisitos faltan; guardar una propuesta no equivale a inscribirse ni garantiza oferta, horario o sección.

## 4. Flujos principales

1. Registro local → seleccionar/confirmar Licenciatura en Informática y plan 200820 → tablero vacío.
2. Agregar intento → seleccionar asignatura → elegir período sugerido o corregirlo → indicar fecha, nota y resultado → ver progreso actualizado.
3. Registrar reprobación → agregar un nuevo intento en un período distinto → conservar ambos resultados.
4. Retirar/cancelar intento → registrar fecha de retiro → conservarlo en el historial sin contarlo como aprobado.
5. Revisar elegibilidad → abrir explicación de requisitos cumplidos y faltantes → crear borrador de carga para el próximo período.

## 5. Alcance

### Incluido

- Carrera y catálogo del plan 200820.
- Registro e inicio/cierre de sesión para el entorno local.
- Intentos académicos repetidos, nota literal/numérica, fecha, estado y período.
- Vista de progreso y espacios optativos.
- Elegibilidad explicable basada en requisitos del catálogo cuando estén interpretados y cargados.
- Propuestas personales de carga académica.
- Datos sintéticos de prueba y advertencias para notas/reglas no verificadas.

### Excluido

- Cálculo del índice académico y predicción de notas.
- Inscripción, pagos, horarios, secciones y oferta real de UASD.
- Verificación de identidad, matrícula, notas o convalidaciones con sistemas institucionales.
- Registro público, despliegue en internet, uso de datos reales.
- Otras carreras, recintos y planes aún no cargados.
- Administración visual del catálogo, notificaciones, importación automática de historial y aplicación móvil.

## 6. Reglas y límites funcionales

- El plan 200820 queda identificado como vigente para este proyecto, no como certificación institucional.
- La fuente original y su texto se conservan. Los códigos de prerrequisito ajenos al catálogo actual no se enlazan a materias por suposición.
- Las expresiones `INF-5190` y `INF-2060`/`INF-2070` destacadas en el catálogo permanecen sin normalizar hasta implementar elegibilidad y revisar la semántica.
- Se pueden cursar varias asignaturas de una lista optativa; basta una aprobada por espacio.
- Una equivalencia oficial y una convalidación individual son mecanismos separados. Una nota registrada por el usuario no prueba aprobación institucional.
- Un período usa el tipo `first_semester`, `summer` o `second_semester`, año y rango de fechas. Los rangos iniciales son aproximados, editables por año y mostrados como tales.
- Una fecha fuera de un rango configurado no debe asignarse silenciosamente: el usuario selecciona el período o se corrige la configuración.
- Como rangos aproximados iniciales configurables se aprobaron: primer semestre 1 ene–31 may, verano 1 jun–15 ago y segundo semestre 16 ago–31 dic. Se ajustan cuando la UASD publique fechas distintas.

## 7. Requisitos no funcionales

- PostgreSQL como fuente persistente; importación reproducible del catálogo.
- Backend Node.js + Express + TypeScript y frontend Angular + TypeScript (decisiones técnicas sujetas a aprobación).
- Validación de entrada, consultas parametrizadas/ORM y manejo explícito de errores.
- Contratos API versionados bajo `/api/v1`; fechas ISO 8601, zona `America/Santo_Domingo` para presentación y períodos con fechas de calendario.
- Contraseñas almacenadas como hash; cookies de sesión `HttpOnly`, protección CSRF y acceso local mientras no se apruebe el despliegue.
- Aislamiento entre cuentas y pruebas que demuestren que una cuenta no puede leer intentos o planes de otra.
- Accesibilidad básica: navegación por teclado, etiquetas de formulario, contraste y estados de carga/error.

## 8. Métricas de aceptación del MVP

- Un usuario local puede registrarse, acceder, cerrar sesión y consultar sus datos sin que otra cuenta pueda acceder a ellos.
- Puede registrar intentos repetidos y conservar los resultados al retirar o corregir uno.
- El avance cuenta únicamente aprobaciones y reconocimientos válidos; no infiere una aprobación solo por la nota.
- El período de un intento puede elegirse manualmente y mostrar si su rango es aproximado.
- La elegibilidad explica cada requisito y no oculta condiciones desconocidas.
- Ninguna pantalla presenta la propuesta como inscripción oficial o un índice como resultado oficial.
- Las pruebas de dominio y de API cubren los casos sintéticos enlazados en [historias demo](../database/fixtures/historias-academicas-demo.json).

## 9. Decisiones técnicas aprobadas

Se aprobaron Prisma, sesiones del lado del servidor en PostgreSQL, monorepo npm workspaces conservando `backend/` y `frontend/`, Vitest + Supertest + Playwright, y API REST `/api/v1` descrita en OpenAPI. Sus ADRs aceptados están en [`decisiones/`](./decisiones/). La configuración y migraciones se implementan desde la Fase 2.
