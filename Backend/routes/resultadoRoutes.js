import express from 'express';
import { getResultados, crearResultado, getResultadosPorUsuario} from '../controllers/resultadoController.js';

const router = express.Router();

router.get('/', getResultados);
router.post('/', crearResultado);
router.get('/:id_usuario', getResultadosPorUsuario);

export default router;
