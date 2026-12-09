# ADR-003: Estructura del repositorio

- **Estado:** aceptada
- **Fecha:** 2026-12-08

## Contexto

El repositorio ya contiene un backend Express JavaScript y un frontend nativo. Se migrarán gradualmente a Express/TypeScript y Angular/TypeScript, evitando una reescritura simultánea que deje el producto inejecutable.

## Decisión

Mantener un **monorepo** y usar npm workspaces. Conservar inicialmente `backend/` y `frontend/`; añadir `packages/domain/` para reglas puras y `packages/contracts/` para DTO/validación compartidos. Mantener `database/` y `docs/` en la raíz.

Estructura objetivo:

```text
backend/                 # API Express + TypeScript
frontend/                # Angular + TypeScript
packages/domain/         # progreso y elegibilidad sin I/O
packages/contracts/      # contratos y esquemas de entrada/salida
database/                # esquema, migraciones y fixtures
docs/                    # especificación y ADRs
```

La migración será incremental por fase; las páginas nativas actuales no se considerarán Angular ni se copiarán como implementación definitiva.

## Alternativas consideradas

- Separar frontend y backend en repositorios distintos: se descarta mientras el equipo sea una persona y los contratos cambien con frecuencia.
- Reubicar todo bajo `apps/api` y `apps/web`: aporta convención, pero implica movimientos de carpetas sin beneficio funcional inmediato.
- Mantener todo el dominio dentro de Express: se descarta para que las reglas académicas puedan probarse sin HTTP/DB.

## Consecuencias

- Cambios coherentes de API, contrato y dominio pueden versionarse juntos.
- npm workspaces deben tener scripts reproducibles en la raíz.
- `packages/domain` no importará Express, Prisma ni Angular.
