# ADR-004: Estrategia de pruebas

- **Estado:** aceptada
- **Fecha:** 2026-12-08

## Contexto

El proyecto no tiene una suite de pruebas útil. Las reglas académicas tienen casos de repetición, retiro, correquisitos y opciones optativas que deben poder validarse sin depender de un servidor o una base real.

## Decisión

- **Vitest** para pruebas unitarias de `packages/domain` y servicios.
- **Supertest** para pruebas HTTP de Express.
- PostgreSQL aislado de desarrollo para pruebas de repositorios/migraciones, mediante servicio local de Docker en la Fase 2.
- **Playwright** para flujos críticos de navegador cuando exista el frontend Angular.
- Mantener los historiales ficticios en `database/fixtures/historias-academicas-demo.json` como casos fuente, y convertir sus expectativas a pruebas ejecutables cuando se implemente cada dominio.

Las pruebas deben cubrir un comportamiento o riesgo observables; no validar solamente que un objeto repita constantes del esquema.

## Alternativas consideradas

- **Jest:** alternativa madura con amplia documentación; Vitest se propone por configuración más sencilla y buen soporte TypeScript/Vite.
- Pruebas exclusivamente manuales: se descartan porque las regresiones académicas son difíciles de detectar manualmente.
- Una base compartida para desarrollo y pruebas: se descarta por riesgo de contaminar datos.

## Consecuencias

- Las pruebas de dominio no dependerán de PostgreSQL.
- Las pruebas de persistencia requerirán datos de prueba aislados y reset reproducible.
- La configuración concreta se validará en la Fase 2; no se instala tooling en la Fase 1.
