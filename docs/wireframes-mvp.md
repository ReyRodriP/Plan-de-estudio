# Wireframes de baja fidelidad — MVP

Estos esquemas priorizan navegación, información y estados. No representan la identidad visual final.

## 1. Acceso local

```text
+----------------------------------------------------+
| Seguimiento académico UASD                         |
|                                                    |
| Correo         [________________________________]  |
| Contraseña     [________________________________]  |
|                                                    |
| [ Iniciar sesión ]  [ Crear cuenta de prueba ]     |
|                                                    |
| Entorno de desarrollo: usa datos ficticios.        |
+----------------------------------------------------+
```

La creación de cuenta se habilita solo en el entorno local mientras el producto esté en desarrollo.

## 2. Resumen del estudiante

```text
+------------------------------------------------------------+
| Pensum UASD                         [Perfil] [Cerrar sesión]|
| Carrera: Licenciatura en Informática · Plan 200820          |
|------------------------------------------------------------|
| Avance: 42 / 186 créditos*       Materias aprobadas: 14     |
| *El avance no es un índice académico oficial.               |
|                                                            |
| Materias por completar             Próximo período          |
| [Ver por semestre]                 [Crear propuesta]         |
|                                                            |
| Actividad reciente                                            |
| MAT-0140  Aprobada  2025-1 · 82   [Ver intentos]             |
| INF-5100  Reprobada 2024-Verano · 55 [Registrar repetición] |
+------------------------------------------------------------+
```

El ejemplo es ilustrativo; el avance se calcula desde materias satisfechas, no desde un total manual. No se muestra índice.

## 3. Historial e intento

```text
+------------------------------------------------------------+
| Historial de asignaturas                  [ + Registrar ]   |
| Buscar [____________]  Estado [Todos v]  Período [Todos v]  |
|------------------------------------------------------------|
| Asignatura     Intento  Período       Estado    Nota        |
| INF-5100       1        2024-Verano   Reprobada 55          |
| INF-5100       2        2024-2        Aprobada  82          |
| INF-5110       1        2024-2        Aprobada  90          |
|------------------------------------------------------------|
| Nuevo intento                                                |
| Asignatura [Buscar materia v]  Estado [En curso v]          |
| Nota [____]   Resultado [Aprobada v]                        |
| Período [2025 · Primer semestre v]                           |
| Fecha inicio [2025-02-03]  Fecha resultado [__________]      |
| [Guardar]  [Cancelar]                                        |
+------------------------------------------------------------+
```

Al guardar una nota, el resultado comienza como aprobada; si el estudiante reprobó, selecciona reprobada. Sin nota, el intento queda en curso. Al seleccionar una fecha histórica se sugiere el período según el rango aproximado configurado para ese año; siempre se puede corregir manualmente.

## 4. Elegibilidad

```text
+------------------------------------------------------------+
| Materias sugeridas para [2025 · Verano v]                   |
|------------------------------------------------------------|
| ELEGIBLE · INF-2080 Organización y Arq. del Computador      |
| Requisitos: INF-2060 aprobada                               |
| [Agregar a propuesta]                                       |
|------------------------------------------------------------|
| BLOQUEADA · INF-5140 Lenguaje de Programación II            |
| Falta aprobar INF-5120 e INF-5130.                          |
| [Ver detalle]                                               |
|------------------------------------------------------------|
| POR CONFIRMAR · [materia con regla fuente pendiente]        |
| Se conserva la notación del pensum; no se evaluó esta regla.|
+------------------------------------------------------------+
```

Una regla fuente pendiente nunca se presenta como certeza.

## 5. Propuesta de carga

```text
+------------------------------------------------------------+
| Propuesta · [2025 · Verano v]                  [Guardar]    |
| Créditos seleccionados: 12                                  |
|------------------------------------------------------------|
| Asignatura         Créditos   Estado de requisitos          |
| INF-3220           5          Elegible                       |
| INF-3240           4          Elegible                       |
| INF-5200           5          Bloqueada: INF-4200 pendiente  |
| [ + Agregar materia ]                                       |
|                                                            |
| Esta propuesta no es una inscripción oficial ni garantiza  |
| que UASD oferte las asignaturas o secciones seleccionadas.   |
+------------------------------------------------------------+
```
