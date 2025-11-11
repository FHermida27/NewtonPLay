import express from "express";
import {
  registrarIntento,
  obtenerIntentosPorUsuario,
  eliminarIntento,
} from "../controllers/intentoController.js";

const router = express.Router();

// ===============================
// 📌 RUTAS DE INTENTOS
// ===============================

// Registrar un intento
router.post("/", registrarIntento);

// Obtener todos los intentos de un usuario
router.get("/usuario/:usuarioId", obtenerIntentosPorUsuario);

// Eliminar un intento por ID
router.delete("/:id", eliminarIntento);

export default router;
