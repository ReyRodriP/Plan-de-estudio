# ADR-002: Sesión y autenticación

- **Estado:** aceptada
- **Fecha:** 2026-12-08

## Contexto

La aplicación tiene cuentas y notas académicas personales. El prototipo usa JWT en cookie; se requiere poder cerrar sesiones, invalidarlas y no confiar en identificadores de estudiante enviados por el cliente. El uso inicial será local, pero no conviene fijar un patrón inseguro que luego se publique accidentalmente.

## Decisión

Usar sesión **stateful del lado del servidor** con cookie opaca `HttpOnly`, `SameSite=Lax` y `Secure` cuando HTTPS esté habilitado. Persistir sesiones en PostgreSQL, rotar el identificador al autenticar, expirar sesiones y revocarlas al cerrar sesión. Proteger operaciones que cambian datos contra CSRF; limitar intentos de autenticación y almacenar contraseñas con Argon2id o bcrypt.

El usuario actual se resuelve en middleware desde la sesión; servicios/repositorios reciben ese contexto y validan la propiedad de cada recurso. Nunca tomar `studentUserId` del cuerpo/query como autoridad.

## Alternativas consideradas

- **JWT access + refresh:** útil para clientes distribuidos, pero añade rotación, revocación y almacenamiento seguro de refresh tokens sin beneficio para un único frontend web.
- **JWT de larga duración en cookie:** se descarta por revocación difícil y mayor riesgo ante robo de token.
- **Sesión solo en memoria:** se descarta porque reiniciar el servidor cerraría sesiones de forma inesperada y no escala a varias instancias.

## Consecuencias

- Se agrega una tabla/almacenamiento de sesiones en PostgreSQL y middleware CSRF.
- El desarrollo local puede usar HTTP con `Secure=false` solo mediante configuración local; no usar valores inseguros en configuración de producción.
- El registro puede estar disponible en el entorno local; antes de un despliegue público se debe confirmar el modo de acceso.
