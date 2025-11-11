import express from "express";
import { getLogros, crearLogro, getLogrosByUsuario } from "../controllers/logroController.js";

const router = express.Router();

router.get("/", getLogros);
router.get("/:id_usuario", getLogrosByUsuario);
router.post("/", crearLogro);

export default router;
