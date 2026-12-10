import app from './app.js';
import { env } from './config/env.js';

app.listen(parseInt(env.PORT) || 3000)
console.log('Prueba 1 del server')