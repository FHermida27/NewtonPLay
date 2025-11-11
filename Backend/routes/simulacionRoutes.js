import express from 'express';
import { registrarSimulacion } from '../controllers/simulacionController.js';

const router = express.Router();

router.post('/', registrarSimulacion);

export default router;
