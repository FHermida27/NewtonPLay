import express from 'express';
import {
  getProgresos,
  crearProgreso,
  getProgresoByUsuario,
  actualizarProgreso
} from '../controllers/progresoController.js';

const router = express.Router();

// 📊 Obtener todos los progresos
router.get('/', getProgresos);

// 🆕 Crear nuevo progreso
router.post('/', crearProgreso);

// 👤 Obtener progreso de un usuario específico
router.get('/:id_usuario', getProgresoByUsuario);

router.put('/actualizar', actualizarProgreso);


export default router;
