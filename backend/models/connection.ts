import pg from 'pg';
import { env } from '../config/env.js';


export const pool = new pg.Pool({
    host: env.DB_HOST,
    user: env.DB_USER,
    port: parseInt(env.DB_PORT),
    password: env.DB_PASS,
    database: env.DB_NAME,
    max: 10
})




