import express from 'express';
import dotenv from 'dotenv';
import cors from 'cors';
import userRoutes from './routes/userRoutes.js';
import escenarioRoutes from './routes/escenarioRoutes.js'; 
import connection from './data/db.js';
import preguntaRoutes from './routes/preguntaRoutes.js';
import resultadoRoutes from './routes/resultadoRoutes.js';
import progresoRoutes from './routes/progresoRoutes.js';
import logroRoutes from './routes/logroRoutes.js';
import intentoRoutes from './routes/intentoRoutes.js';

dotenv.config();

const app = express();
const PORT = process.env.PORT || 3000;

app.use(
  cors({
    origin: "*",
    methods: ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS'],
    allowedHeaders: ['Content-Type', 'Authorization'],
  })
);

app.use(express.json());

// Montar rutas con el prefijo /api/
app.use('/api/usuarios', userRoutes);
app.use('/api/escenarios', escenarioRoutes);
app.use('/api/preguntas', preguntaRoutes);
app.use('/api/resultados', resultadoRoutes);
app.use('/api/progresos', progresoRoutes);
app.use('/api/logros', logroRoutes);
app.use("/api/intentos", intentoRoutes);

// 🧩 Ruta de prueba
app.get('/', (req, res) => {
  res.send('✅ API NewtonPlay funcionando correctamente 🚀');
});

// 🔹 Escuchar en todas las interfaces de red (importante)
app.listen(PORT, '0.0.0.0', () => {
  console.log(`✅ Servidor corriendo en puerto ${PORT}`);
});

