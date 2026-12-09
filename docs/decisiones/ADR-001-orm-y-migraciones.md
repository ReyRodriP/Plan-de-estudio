# ADR-001: ORM y migraciones PostgreSQL

- **Estado:** aceptada
- **Fecha:** 2026-12-08

## Contexto

El backend existente está en JavaScript y ya tiene `pg`, Express y JWT; el esquema nuevo se documenta como PostgreSQL. Se busca migrar a TypeScript manteniendo un modelo tipado, migraciones reproducibles y SQL editable para capacidades específicas de PostgreSQL.

## Decisión

Adoptar **Prisma ORM** con PostgreSQL y migraciones Prisma versionadas. Mantener el SQL fuente del catálogo/migraciones bajo revisión; editar las migraciones generadas cuando haga falta para conservar índices parciales, FK compuestas o restricciones que el ORM no represente cómodamente.

Las migraciones deben poder ejecutarse desde una base vacía y validarse en CI. El SQL `database/schema.sql` será la referencia conceptual inicial; la implementación en Prisma se verificará contra sus reglas, no se asumirá que ambos esquemas quedan sincronizados automáticamente.

## Alternativas consideradas

- **Drizzle:** tipado cercano a SQL y menos abstracción; opción razonable, pero exige más trabajo para migraciones complejas y convenciones de equipo.
- **TypeORM:** maduro y amplio; más complejidad de configuración/decoradores para el tamaño actual.
- **`pg` sin ORM:** dependencia mínima y control SQL total; se descarta como opción principal por el interés en tipado y migraciones estructuradas.

## Consecuencias

- Se debe revisar expresamente la generación de migraciones para índices `WHERE`, claves compuestas y constraints.
- Las consultas de dominio no dependerán de tipos Prisma fuera de la capa de persistencia.
- No generar ni aplicar migraciones en la Fase 1; la implementación corresponde a las fases 2–3.
