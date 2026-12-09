# Ideas, alcance y detalles a considerar

> Complemento de [`revision-y-hoja-de-ruta.md`](./revision-y-hoja-de-ruta.md) y [`fases-de-desarrollo.md`](./fases-de-desarrollo.md).
>
> Sirve para decidir qué entra en el MVP, qué se deja para después y qué detalles suelen pasarse por alto al diseñar un seguimiento de pensum.

## Cómo leer este documento

- **Must:** sin esto el producto no cumple su promesa.
- **Should:** mejora clara; conviene tenerla pronto.
- **Could:** deseable; se evalúa después del piloto.
- **Won't (por ahora):** fuera de alcance consciente.

No todo lo que aparece aquí debe implementarse. La idea es tener el mapa completo antes de recortar.

## 1. Detalles del dominio académico que suelen pasarse por alto

### Prerrequisitos

- **AND vs OR.** “INF-5120 requiere INF-5100 **y** INF-5110” no es lo mismo que “requiere INF-5100 **o** INF-5110”. El modelo actual solo representa listas planas; hay que confirmar si la UASD usa alternativas.
- **Nota mínima en el prerrequisito.** Puede que no baste con aprobar: algunos reglamentos exigen una nota mínima específica.
- **Créditos mínimos.** Hay materias que se habilitan por acumulación de créditos, no por una materia concreta.
- **Índice mínimo.** Algunas carreras o materias exigen un índice mínimo para inscribirse.
- **Correquisitos.** Laboratorios que deben cursarse junto con la teoría (por ejemplo, una materia y su lab).
- **Cadena completa.** Un prerrequisito puede depender de otro; la recomendación debe mirar la cadena, no solo el primer nivel.
- **Ciclos.** Un error de digitación puede crear un ciclo (A requiere B y B requiere A); hay que detectarlo al importar.
- **Prerrequisito “en curso”.** Para planificar el próximo semestre, a veces se asume que se aprobará lo que está cursando. Debe mostrarse como **condicional**, no como hecho.
- **Excepciones y convalidaciones.** Un estudiante puede tener un requisito convalidado, transferido o exonerado; el motor debe aceptarlo sin romper la regla general.

### Estados y repetición

- **“Completada” no es “aprobada”.** Puede estar cursando, retirada, incompleta o reprobada. Modelar el estado explícitamente.
- **Repetición.** ¿Se puede repetir una materia aprobada para subir nota? ¿Cuántas veces? ¿Vale la última nota o la mejor?
- **Retiro.** Un retiro puede contar como intento, afectar carga académica o no contar para el índice; confirmar.
- **Incompleto.** Puede convertirse en aprobada/reprobada después; necesita fecha de resolución.
- **Convalidación/transferencia.** Créditos que cuentan para el título pero no necesariamente para el índice.
- **Materias aprobadas en otro plan.** Al cambiar de pensum, hay materias equivalentes que deben mapearse.

### Optativas y requisitos de grado

- **Cupos de optativa.** “3 créditos de optativa” no es una materia concreta; es un espacio que se llena con un curso de un conjunto permitido.
- **Créditos variables.** Una optativa puede valer 3, 4 o 5 créditos según el curso elegido.
- **Requisitos de graduación.** Además de créditos: trabajo de grado/tesis, pasantía, servicio social, idioma, examen de grado. No todo se reduce a materias.
- **Sustituciones.** Una materia puede sustituir a otra por resolución; debe quedar registrado y explicado.

### Períodos y oferta

- **Período real vs semestre del plan.** El “semestre 5” del pensum es una sugerencia; el estudiante puede cursar en otro orden.
- **Verano.** Puede tener límite de créditos y reglas distintas.
- **Oferta real.** Que una materia sea elegible no significa que se abra ese período. Sin datos de oferta, la recomendación debe decirlo.
- **Secciones, horarios y recinto.** Si se modelan, permiten detectar choques y sugerir cargas realistas.
- **Fechas de inscripción.** Recordatorios y calendario pueden ser más útiles que una recomendación perfecta.

## 2. Producto y experiencia

- **Onboarding guiado:** carrera, versión del plan, año de ingreso, recinto y situación actual.
- **Carga inicial del historial:** formulario rápido, importación CSV o pegado de texto; con vista previa y corrección.
- **Mapa visual del pensum:** materias por semestre, conectadas por prerrequisitos, con estados y colores accesibles.
- **“¿Qué puedo tomar ahora?”** Lista priorizada con explicación de cada bloqueo.
- **“¿Qué pasa si…?”** Simulador de notas hipotéticas para ver elegibilidad e índice futuro.
- **Ruta de graduación estimada:** “si mantienes esta carga, terminarías en el período X”.
- **Materias que más desbloquean:** ordenar por cuántas materias futuras habilita.
- **Semáforo de carga:** equilibrio entre créditos, dificultad y materias repetidas.
- **Alertas de riesgo:** materias con alta probabilidad de bloqueo o con prerrequisitos críticos.
- **Historial de cambios:** ver qué se editó, cuándo y poder deshacer.
- **Exportar/Imprimir:** PDF del pensum marcado y de la propuesta de carga.
- **Compartir con asesor:** enlace temporal de solo lectura, con permiso y caducidad.
- **Modo consejero:** un asesor ve varios estudiantes solo con autorización.
- **Multi-carrera o doble titulación:** un estudiante con dos planes activos.
- **Búsqueda y filtros:** por código, nombre, estado, semestre, créditos.
- **Modo oscuro y preferencias:** útil, pero no prioritario.
- **PWA/offline:** consultar el pensum sin conexión; se puede posponer.
- **Recordatorios:** inscripción, fechas de pago, exámenes; requiere calendario y consentimiento.
- **Estadísticas anónimas:** “materias más reprobadas”, solo con datos agregados y opt-in.
- **Checklist de trámites:** documentos, solicitudes y fechas.
- **Tutorial breve:** explicar que el índice es estimado y cómo se usa la herramienta.

## 3. Datos e integridad

- **Provenance:** cada plan y cada regla deben tener fuente, URL, fecha de verificación y responsable.
- **Versiones inmutables:** publicar un plan no debe permitir editarlo; los cambios crean otra versión.
- **Importación con staging:** cargar a tablas temporales, validar y recién publicar.
- **Reporte de errores:** fila, columna, motivo y sugerencia de corrección.
- **Deduplicación:** códigos repetidos, nombres repetidos, materias equivalentes.
- **Integridad referencial:** no dejar prerrequisitos huérfanos ni referencias a otro plan.
- **Precisión decimal:** usar `NUMERIC`, no `FLOAT`, para notas y créditos.
- **Zona horaria:** guardar `TIMESTAMPTZ` y mostrar en `America/Santo_Domingo`.
- **Auditoría:** quién cambió qué, cuándo y desde qué valor.
- **Borrado seguro:** “anular” intentos en lugar de borrarlos; conservar historial.
- **Datos de desarrollo separados:** nunca mezclar seeds con datos reales.
- **Backups y restauración:** probar la restauración, no solo crear el backup.
- **Retención:** definir cuánto tiempo se guardan datos y qué se elimina al cerrar la cuenta.

## 4. Seguridad y privacidad

- **Identidad desde la sesión:** nunca confiar en `estudianteId` enviado por el navegador.
- **Contraseñas:** Argon2id o bcrypt con costo alto; nunca texto plano; no reutilizar secretos.
- **Sesión:** cookie `httpOnly`, `secure`, `sameSite`; expiración y revocación en servidor.
- **CSRF:** necesario si la sesión va por cookie.
- **Rate limiting:** login, registro, recuperación y endpoints costosos.
- **Enumeración de usuarios:** no revelar si un correo existe.
- **Verificación de correo:** evita cuentas falsas y facilita la recuperación.
- **2FA opcional:** útil para cuentas con datos sensibles.
- **Autorización por recurso:** cada consulta filtra por el usuario de la sesión.
- **Validación de entrada:** esquemas estrictos, límites de tamaño, rechazo de campos desconocidos.
- **Consultas parametrizadas/ORM:** evitar inyección SQL.
- **XSS:** escapar salida y usar el sanitizador de Angular; cuidado con `innerHTML`.
- **Secretos:** `.env` fuera de Git, gestor de secretos, rotación.
- **Logs sin PII:** no registrar contraseñas, tokens ni notas completas.
- **Cifrado:** TLS en tránsito; cifrado en reposo si el proveedor lo permite.
- **Backups cifrados:** y con acceso restringido.
- **Principio de mínimo privilegio:** roles y permisos acotados.
- **Auditoría de accesos:** login, cambios de notas, exportaciones.
- **Incidentes:** plan de respuesta, contacto y comunicación.
- **Marco legal:** en República Dominicana, Ley 172-13 de protección de datos personales; consentimiento, finalidad, acceso, rectificación, cancelación y oposición.
- **No guardar credenciales de la UASD** ni automatizar el portal oficial sin autorización; puede violar términos de uso.
- **Aviso claro:** “herramienta de apoyo; no sustituye el sistema oficial”.

## 5. Técnico y operación

- **OpenAPI + cliente tipado:** evita contratos desactualizados entre Angular y Express.
- **Validación compartida:** Zod en API y tipos derivados para el frontend.
- **Capa de dominio pura:** índice y elegibilidad sin Express ni ORM, fáciles de probar.
- **Migraciones versionadas:** desde el primer día; nunca cambios manuales en producción.
- **Testcontainers:** PostgreSQL real en pruebas de integración.
- **CI/CD:** lint, typecheck, test, build, migraciones y despliegue.
- **Observabilidad:** logs estructurados, trazas, métricas y errores.
- **Health checks:** `/health` para API y base de datos.
- **Feature flags:** permitir activar funciones por fase.
- **Idempotencia:** evitar duplicados en inscripciones/importaciones reintentadas.
- **Paginación:** historial y catálogos grandes.
- **Caché:** catálogo del pensum, invalidado por versión.
- **Trabajos en segundo plano:** importaciones y correos.
- **Versionado de API:** `/api/v1`.
- **Errores consistentes:** código, mensaje, detalles y `requestId`.
- **Documentación viva:** ADRs y README actualizados en cada PR.
- **Docker:** mismo entorno en desarrollo y despliegue.
- **Infraestructura como código:** si el despliegue crece.
- **Accesibilidad como requisito:** no como “mejora futura”.

## 6. Accesibilidad e inclusión

- **WCAG 2.2 AA:** objetivo mínimo.
- **Teclado:** toda acción debe poder hacerse sin mouse.
- **Foco visible:** no eliminarlo sin reemplazo.
- **Contraste:** colores de estado no solo por color; añadir texto/icono.
- **Etiquetas:** formularios con `label` y mensajes de error asociados.
- **Lectores de pantalla:** tablas y gráficos con alternativas textuales.
- **Zoom:** funciona al 200 % sin romper el layout.
- **Movimiento reducido:** respetar `prefers-reduced-motion`.
- **Móvil:** objetivos táctiles de tamaño adecuado.
- **Errores claros:** decir qué pasó y cómo corregirlo.
- **Idioma:** español dominicano; fechas y números en formato local.

## 7. Comunicación y confianza

- **Explicar el índice:** mostrar fórmula, datos usados y fecha de cálculo.
- **Explicar recomendaciones:** “esta materia desbloquea 3 más”.
- **Advertir limitaciones:** oferta no garantizada, reglas sujetas a cambios.
- **Mostrar fuente del pensum:** versión y fecha.
- **Permitir corregir:** el estudiante puede reportar un dato erróneo.
- **Cambios de plan:** avisar cuando se publique una versión nueva.
- **Privacidad:** decir qué datos se guardan y para qué.
- **Contacto:** canal para soporte y reportes.

## 8. Backlog priorizado (propuesta)

| Prioridad | Funcionalidad | Fase sugerida | Notas |
| --- | --- | --- | --- |
| Must | Registro/login seguro | 5 | Matrícula como texto, cookie segura |
| Must | Onboarding de carrera/plan | 4, 9 | Elegir versión vigente |
| Must | Registro de intentos por período | 6 | Estado, nota, fechas, repetición |
| Must | Progreso del pensum | 6, 9 | Créditos aprobados/en curso/faltantes |
| Must | Índice estimado con desglose | 7, 9 | Fórmula validada |
| Must | Elegibilidad explicada | 8 | AND/OR, nota mínima, créditos |
| Must | Recomendaciones explicables | 8, 9 | Sin prometer oferta |
| Must | Propuesta de carga | 10 | Créditos y validaciones |
| Must | Privacidad y eliminación de datos | 11 | Ley 172-13 |
| Should | Importación CSV del historial | 6 | Con vista previa |
| Should | Simulador “¿qué pasa si…?” | 8, 9 | Notas hipotéticas |
| Should | Exportar/Imprimir PDF | 10 | Pensum y propuesta |
| Should | Mapa visual de prerrequisitos | 9 | Puede ser una vista de grafo |
| Should | Historial de cambios/auditoría | 6 | Correcciones seguras |
| Should | Verificación de correo | 5 | Reduce cuentas falsas |
| Could | Oferta real por período | 3, 8 | Requiere datos externos |
| Could | Horarios y choques | 10 | Requiere secciones |
| Could | Compartir con asesor | 13 | Enlace temporal |
| Could | Modo consejero | 13 | Permisos adicionales |
| Could | PWA/offline | 13 | Consulta sin conexión |
| Could | Notificaciones/recordatorios | 13 | Consentimiento |
| Could | Multi-carrera | 13 | Un estudiante, dos planes |
| Could | Estadísticas anónimas | 13 | Opt-in y agregación |
| Won't (ahora) | Inscripción oficial en la UASD | — | Fuera de alcance; sin integración |
| Won't (ahora) | Scraping del portal oficial | — | Riesgo legal/técnico |
| Won't (ahora) | Pagos o trámites administrativos | — | No es el núcleo |
| Won't (ahora) | App móvil nativa | — | PWA primero |

## 9. Trampas comunes a evitar

- **Confundir pensum con oferta.** El pensum dice qué existe; la oferta dice qué se abre.
- **Asumir que “completada” significa “aprobada”.** Modelar estados explícitos.
- **Contar créditos de materias retiradas o reprobadas.** Confirmar la regla antes de sumar.
- **Recomendar materias no ofertadas.** Separar elegibilidad de disponibilidad.
- **Duplicar intentos.** Restricción única + transacción.
- **Perder historial al cambiar de plan.** Versionar y mapear equivalencias.
- **Usar el nombre como identidad.** Usar el `id` del usuario.
- **Guardar el usuario en `localStorage` y confiar en él.** La sesión manda.
- **Calcular el índice con una fórmula “parecida”.** Validar con ejemplos reales.
- **Redondear distinto que la UASD.** Definir decimales y método.
- **Importar datos sin validar.** Reporte, staging y revisión humana.
- **No versionar el plan.** Los cambios curriculares rompen historiales.
- **No auditar cambios.** Sin trazabilidad no se puede corregir con confianza.
- **No probar casos límite.** Repetición, retiro, convalidación, empate de notas.
- **No planificar backups.** Un fallo puede borrar años de avance.
- **No definir privacidad.** Datos académicos son personales.
- **No medir accesibilidad.** El usuario con discapacidad queda fuera.
- **No documentar supuestos.** Dentro de seis meses nadie sabrá por qué se decidió algo.

## 10. Preguntas para cerrar el alcance

1. **Resuelto:** las pruebas iniciales serán locales y usarán información ficticia; no habrá publicación ni registro público durante el desarrollo.
2. ¿Se verificará la matrícula contra alguna fuente oficial?
3. **Resuelto para el MVP:** se planifica con el pensum, no con oferta real, horarios ni secciones.
4. ¿Se permite importar historial desde un archivo? ¿Qué formato tienen los datos que puede conseguir un estudiante?
5. ¿Se admiten varias carreras o doble titulación desde el inicio?
6. ¿Quién puede editar el catálogo y cómo se audita?
7. ¿Se mostrará publicidad o se monetizará? (afecta privacidad y diseño)
8. ¿Qué pasa cuando la UASD cambia el pensum y el estudiante sigue en el anterior?
9. ¿Se guardarán datos de contacto para notificaciones? ¿Con qué consentimiento?
10. ¿Cuál es el criterio de “listo para el piloto”?

## 11. Señales de que el MVP está bien encaminado

- Un estudiante puede cargar su historial sin ayuda y ve su avance correctamente.
- El índice estimado coincide con el cálculo manual en los casos de prueba.
- Cada recomendación tiene una explicación que el estudiante entiende.
- El sistema no muestra datos de otro estudiante aunque se manipule la URL.
- Una materia bloqueada dice exactamente qué falta.
- Se puede restaurar un backup y migrar desde cero.
- La interfaz funciona en móvil y con teclado.
- El equipo sabe qué está fuera de alcance y por qué.
