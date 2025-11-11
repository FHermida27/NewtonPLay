import express from "express";
import { obtenerPreguntasPorDificultad } from "../controllers/preguntaController.js";

const router = express.Router();

router.get("/:id_escenario/:id_dificultad", obtenerPreguntasPorDificultad);

export default router;
