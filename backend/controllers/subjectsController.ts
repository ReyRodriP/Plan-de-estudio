import { pool } from '../models/connection.js';
import { env } from '../config/env.js';
import bcrypt, { hash } from 'bcrypt';
import JsonWebToken from 'jsonwebtoken';
import { ListarAsignaturas, ListarAsignaturasPorId, CompletarAsignatura, registrarEstudiantes, loginEstudiantes, inscribirMaterias, checkrequirement, checkSubjects, rebootSubjects } from '../models/subjectsModel.js';

export const Register = async (req: any, res: any) => {
  try {
    const { nombre, matricula, correo, contrasena } = req.body;
    const salt = await bcrypt.genSalt(5);

    if (!nombre || !matricula || !correo || !contrasena) {
      return res.status(400).json({ Mensaje: "Llena todos los campos" });
    }

    if (nombre.length < 3) {
      return res.status(400).json({ Mensaje: "Nombre demasiado corto" });
    }
    //Recordar el manejo de que no se repitan correos o matriculas
    const hashcontrasena = await bcrypt.hash(contrasena, salt);
    const insertarEstudiante = await registrarEstudiantes(nombre, matricula, correo, hashcontrasena);
  
    res.json({ Mensaje: "Estudiante nuevo registrado", IdInsertado: insertarEstudiante.id });

  } catch (err) {
    console.error(err);
    res.status(500).json({ Message: "Error al registrar estudiante" });
  }
};

export const logIn = async (req: any, res: any) => {
  try {
    const { correo, contrasena } = req.body
    const logear = await loginEstudiantes(correo)

    if(logear.length === 0) return res.status(500).json({Mensaje: 'Correo o contraseña incorrecta'});

    const validPassword = await bcrypt.compare(contrasena, logear[0].contrasena)
    if(!validPassword) return res.status(500).json({Mensaje: 'Correo o contraseña incorrecta'});

    const token = JsonWebToken.sign(
      {user:logear[0].nombre}, //Declaramos el usuario
      env.JWT_SECRET, //Pasamos la clave del .env
      {expiresIn: parseInt(env.JWT_EXPIRETIME)})//EL tiempo para que expire el token 
      
    const cookieOptions = {
      expires: new Date (Date.now() + parseInt(env.JWT_COOKIE_EXPIRE) * 24 * 60 * 60 * 1000), //Para conversion en dias
      path: "/"
    } 
    res.cookie("jwt", token, cookieOptions)
    res.status(200).json({
      Mensaje: "Usuario logeado", 
      usuario: {id: logear[0].id, nombre: logear[0].nombre, correo: logear[0].correo},
      redirect:`/subjects/${logear[0].id}`})

  } catch(err) {
    res.status(500).json({Mensaje: err})
    console.log(err)
  }
}

export const getSubject = async (req: any, res: any) => {
  try {
    const { id } = req.params
    const asignaturas = await ListarAsignaturas(id);
    res.json(asignaturas);
  } catch (err) {
    console.log(err);
    res.status(500).json({ mensaje: "Error al obtener asignaturas" });
  }
}

export const getByIdSubject = async (req: any, res: any) => {
    try {
        const { id } = req.params
        const asignaturasId = await ListarAsignaturasPorId(id)

    if(asignaturasId.length == 0) {
       return res.status(404).json({ Mensaje: 'No encontrado' })
    } else { 
        return res.json(asignaturasId[0])
    }  

    } catch (err) {
        console.log(err)
        res.status(400)
    }
}

export const readySubject = async (req: any, res: any) => {
    try { 
        const { id } = req.params
        const { completada, calificacion } = req.body
        const result = await CompletarAsignatura(completada, calificacion, id )

        // if (result.affectedRows === 0) {
        //      return res.status(404).json({"Mensaje": "No fue encontrado"})
        // }

        res.json({Mensaje: `Mision cumplida, se altero la fila ${id}`})

    } catch (err) {
        res.status(500).json({Mensaje: err})
        console.log(err)
    }
}

// ---Manejo de las asignaturas inscritas---
export const addSubject = async (req: any, res: any) => {
  const { estudianteId, asignaturaId } = req.body

  try {
    const checksubjects = await checkrequirement(estudianteId, asignaturaId)
    const subjectOk = await checkSubjects(estudianteId, asignaturaId)

    if(checksubjects.length == 0) {
      if(subjectOk.length !== 0) {
        if(subjectOk[0].estado == 0) {
          const newSubject = await inscribirMaterias(estudianteId, asignaturaId)
          return res.status(200).json({Mensaje: "Asignatura inscrita"})
        }
        return res.status(500).json('Esta asignatura ya esta inscrita')
      }
      const newSubject = await inscribirMaterias(estudianteId, asignaturaId)
      return res.status(200).json({Mensaje: 'Asignatura inscrita'})
    }
    
    let nombres = checksubjects.map((nombre: any) => {
      if(nombre.completada == null || nombre.completada == 0) {
        return `Debe completar la asignatura ${nombre.codigo}`
      }

    })
    res.status(500).json({nombres})
  } catch (err) {
    res.status(500).json({ Mensaje: "Error al inscribir la asignatura" });
  }
}

// ---Reinicio de valores de asignaturas--- //

export const defaultSubject = async (req: any, res: any) => {
  const { estudianteId, asignaturaId } = req.body;
  const subjectOk = await checkSubjects(estudianteId, asignaturaId);

  if(subjectOk.length == 0 || subjectOk[0].estado === 0) return res.status(500).json({Mensaje: 'Sin nada que cambiar'})
    
  const reboot = await rebootSubjects(estudianteId, asignaturaId);
  res.status(200).json({Mensaje: 'Listo'});
} 