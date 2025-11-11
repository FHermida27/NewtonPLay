import express from 'express';
import { getEscenarios, crearEscenario, getEscenarioById } from '../controllers/escenariosController.js';

const router = express.Router();

router.get('/', getEscenarios);
router.get('/:id', getEscenarioById);
router.post('/', crearEscenario);

export default router;
