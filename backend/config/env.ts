import dotenv from 'dotenv';

dotenv.config();

const requiredEnv = (key: string): string => {
  const value = process.env[key];

  if (!value || value.trim() === '') {
    throw new Error ('La variable de entorno' + key + ' no esta definida');
  }

  return value;
}

export const env = {
  PORT: requiredEnv('PORT'),
  DB_PORT: requiredEnv('DB_PORT'),
  DB_HOST: requiredEnv('DB_HOST'),
  DB_USER: requiredEnv('DB_USER'),
  DB_PASS: requiredEnv('DB_PASS'),
  DB_NAME: requiredEnv('DB_NAME'),
  JWT_SECRET: requiredEnv('JWT_SECRET'),
  JWT_EXPIRETIME: requiredEnv('JWT_EXPIRETIME'),
  JWT_COOKIE_EXPIRE: requiredEnv('JWT_COOKIE_EXPIRE')
}