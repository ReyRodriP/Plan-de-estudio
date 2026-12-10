import { pool } from "./connection.js";   

export const registrarEstudiantes = async (nombre: string, matricula: string, correo: string, contrasena: string) => {
    const result = await pool.query('INSERT INTO estudiantes (nombre, matricula, correo, contrasena) VALUES ($1, $2, $3, $4) RETURNING id', [nombre, matricula, correo, contrasena]);
    return result.rows[0];
}

export const loginEstudiantes = async (correo: string) => {
    const result = await pool.query('SELECT * FROM estudiantes WHERE correo = $1', [correo]);
    return result.rows;
}

export const userSesion = async (nombre: string) => {
    const result = await pool.query('SELECT * FROM estudiantes WHERE nombre = $1', [nombre]);
    return result.rows;
}

export const ListarAsignaturas = async (id: number) => {
    const result = await pool.query(' SELECT a.id AS id_asignatura, a.codigo, a.nombre AS nombre_asignatura, a.semestre, a.horas_teoricas, a.horas_practicas, a.creditos, c.calificacion, c.completada, c.estado AS estado FROM asignaturas a LEFT JOIN calificaciones c ON a.id = c.asignatura_id AND c.estudiante_id = $1 ORDER BY a.semestre, a.codigo;', [id]);
    return result.rows;
}

export const ListarAsignaturasPorId = async (id: number) => {
    const result = await pool.query(`SELECT * FROM asignaturas WHERE Id = $1`, [id]);
    return result.rows;
}

export const CompletarAsignatura = async (completada: boolean, calificacion: number, id: number) => {
    const result = await pool.query('UPDATE asignaturas SET completada = $1, calificacion = $2 WHERE id = $3', [completada, calificacion, id]);
    return result.rowCount;
}
   
// ---Manejo de inscripciones---

export const inscribirMaterias = async (estudianteId: number, asignaturaId: number) => {
    const result = await pool.query('INSERT INTO calificaciones (estudiante_id, asignatura_id, estado) VALUES ($1, $2, 1) ON DUPLICATE KEY UPDATE estado = 1;', [estudianteId, asignaturaId])
    return result.rows
}

// export const inscribirMateriasExistentes = async () => {
//     const [result] = await pool.query('')
// }

export const checkSubjects = async (estudianteId: number, asignaturaId: number) => {
    const result = await pool.query('SELECT * FROM calificaciones WHERE estudiante_id = $1 AND asignatura_id = $2', [estudianteId, asignaturaId])
    return result.rows
}

export const checkrequirement = async (estudianteId: number, asignatura_id: number) => {
    const result = await pool.query('SELECT a.id AS requisito_id, a.codigo, a.nombre, a.semestre, c.calificacion, c.completada FROM requisitos r JOIN asignaturas a ON r.requisito_id = a.id LEFT JOIN calificaciones c ON c.asignatura_id = a.id AND c.estudiante_id = $1 WHERE r.asignatura_id = $2;', [estudianteId, asignatura_id])
    return result.rows
}

// ---Reinicio de los valores de las asignaturas--- //

export const rebootSubjects = async (estudianteId: number, asignatura_id: number) => {
    const result = await pool.query('UPDATE calificaciones SET calificacion = NULL, completada = 0, estado = 0 WHERE estudiante_id = $1 AND asignatura_id = $2;', [estudianteId, asignatura_id])
    return result.rowCount
}