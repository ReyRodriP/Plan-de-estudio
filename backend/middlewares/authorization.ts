import jwt from 'jsonwebtoken'
import dotenv from 'dotenv'
import { userSesion } from '../models/subjectsModel.js'
import { env } from '../config/env.js'


export const onlyPublic = async (req: any, res: any, next: any) => {
    if(await userValidation(req) == false) return next()
    res.redirect('index') 
}

export const onlyAdmin = async (req: any, res: any, next: any) => {
    if(await userValidation(req) == true) return next()
    res.redirect('/')
}

const userValidation = async (req: any) => {
     try {
        const cookie = req.headers.cookie
        if(!cookie) return false
        const cleanCookie = cookie.substring(4)
        
        const preCookie = jwt.verify(cleanCookie, env.JWT_SECRET)

        if (typeof preCookie === 'string' || typeof preCookie.user !== 'string') {
            return false
        }

        const result = await userSesion(preCookie.user)

        if(result[0].nombre === preCookie.user) {
            return true
        } 
    } catch(err) {
        console.log({"Mensaje:": err})
    }
}

