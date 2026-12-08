import { pool } from "./connection.js"    

export const registrarEstudiantes = async (nombre, matricula, correo, contrasena) => {
    const [rows] = await pool.query('INSERT INTO estudiantes (nombre, matricula, correo, contrasena) VALUES ($1, $2, $3, $4)', [nombre, matricula, correo, contrasena])
    return rows
}

export const loginEstudiantes = async (correo) => {
    const [rows] = await pool.query('SELECT * FROM estudiantes WHERE correo = $1', [correo])
    return rows
}

export const userSesion = async (nombre) => {
    const [rows] = await pool.query('SELECT * FROM estudiantes WHERE nombre = $1', [nombre])
    return rows
}

export const ListarAsignaturas = async (id) => {
    const [rows] = await pool.query(' SELECT a.id AS id_asignatura, a.codigo, a.nombre AS nombre_asignatura, a.semestre, a.horas_teoricas, a.horas_practicas, a.creditos, c.calificacion, c.completada, c.estado AS estado FROM asignaturas a LEFT JOIN calificaciones c ON a.id = c.asignatura_id AND c.estudiante_id = $1 ORDER BY a.semestre, a.codigo;', [id])
    return rows
}

export const ListarAsignaturasPorId = async (id) => {
    const [rows] = await pool.query(`SELECT * FROM asignaturas WHERE Id = $1`, [id])
    return rows
}

export const CompletarAsignatura = async (completada, calificacion, id) => {
    const [rows] = await pool.query('UPDATE asignaturas SET completada = $1, calificacion = $2 WHERE id = $3', [completada, calificacion, id]) 
}
   
// ---Manejo de inscripciones---

export const inscribirMaterias = async (estudianteId, asignaturaId) => {
    const [rows] = await pool.
    query('INSERT INTO calificaciones (estudiante_id, asignatura_id, estado) VALUES ($1, $2, 1) ON DUPLICATE KEY UPDATE estado = 1;', [estudianteId, asignaturaId])
    return rows
}

// export const inscribirMateriasExistentes = async () => {
//     const [result] = await pool.query('')
// }

export const checkSubjects = async (estudianteId, asignaturaId) => {
    const [rows] = await pool.query('SELECT * FROM calificaciones WHERE estudiante_id = $1 AND asignatura_id = $2', [estudianteId, asignaturaId])
    return rows
}

export const checkrequirement = async (estudianteId, asignatura_id) => {
    const [rows] = await pool.query('SELECT a.id AS requisito_id, a.codigo, a.nombre, a.semestre, c.calificacion, c.completada FROM requisitos r JOIN asignaturas a ON r.requisito_id = a.id LEFT JOIN calificaciones c ON c.asignatura_id = a.id AND c.estudiante_id = $1 WHERE r.asignatura_id = $2;', [estudianteId, asignatura_id])
    return rows
}

// ---Reinicio de los valores de las asignaturas--- //

export const rebootSubjects = async (estudianteId, asignatura_id) => {
    const [rows] = await pool.query('UPDATE calificaciones SET calificacion = NULL, completada = 0, estado = 0 WHERE estudiante_id = $1 AND asignatura_id = $2;', [estudianteId, asignatura_id])
    return rows
}