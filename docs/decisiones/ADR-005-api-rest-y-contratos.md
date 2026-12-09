# ADR-005: API REST y contratos versionados

- **Estado:** aceptada
- **Fecha:** 2026-12-08

## Contexto

Angular y Express deben poder avanzar en paralelo y compartir un contrato explícito para fechas, validaciones, errores y estados académicos.

## Decisión

Exponer una API JSON REST versionada bajo `/api/v1` y mantener su contrato en OpenAPI 3.1 (`docs/api-v1.yaml`). Usar recursos `/me/...` para datos del estudiante autenticado y no aceptar un identificador de propietario en esos endpoints.

Errores con el formato Problem Details (RFC 9457). Fechas calendario como `YYYY-MM-DD`; instantes con zona/offset ISO 8601. Los rangos académicos identifican su aproximación en el recurso. Los límites de créditos/notas se serializan en decimal sin precisión binaria como fuente normativa (persistencia `NUMERIC`).

## Alternativas consideradas

- GraphQL: se descarta por no haber necesidades de composición que justifiquen su complejidad.
- API sin contrato: se descarta porque obliga a coordinar a mano frontend y backend.
- Generar el contrato desde anotaciones del framework: puede evaluarse después, pero primero se necesita un documento revisable e independiente del lenguaje.

## Consecuencias

- Los cambios de endpoints y payloads deben actualizar el OpenAPI y las pruebas de contrato.
- El frontend consumirá DTOs, no modelos ORM.
- La versión del contrato no implica versionar todos los recursos académicos.
