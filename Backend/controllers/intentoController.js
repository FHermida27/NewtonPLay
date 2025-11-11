import connection from "../data/db.js";

// ===============================
// 📌 REGISTRAR INTENTO
// ===============================
export const registrarIntento = (req, res) => {
  const { usuarioId, preguntaId, respuestaUsuario, esCorrecta } = req.body;

  if (usuarioId == null || preguntaId == null || respuestaUsuario == null || esCorrecta == null) {
    return res.status(400).json({ error: "Faltan campos obligatorios" });
  }

  const query = `
    INSERT INTO intento (id_usuario, id_pregunta, respuesta_usuario, es_correcta)
    VALUES (?, ?, ?, ?)
  `;

  connection.query(query, [usuarioId, preguntaId, respuestaUsuario, esCorrecta ? 1 : 0], (err, result) => {
    if (err) {
      console.error("❌ Error al registrar intento:", err);
      return res.status(500).json({ error: "Error interno del servidor" });
    }

    res.status(201).json({
      message: "✅ Intento registrado exitosamente",
      id: result.insertId,
    });
  });
};

// ===============================
// 📌 OBTENER INTENTOS DE UN USUARIO
// ===============================
export const obtenerIntentosPorUsuario = (req, res) => {
  const { usuarioId } = req.params;

  const query = `
    SELECT i.*, p.texto_pregunta
    FROM intento i
    JOIN preguntas p ON i.id_pregunta = p.id
    WHERE i.id_usuario = ?
  `;

  connection.query(query, [usuarioId], (err, rows) => {
    if (err) {
      console.error("❌ Error al obtener intentos:", err);
      return res.status(500).json({ error: "Error interno del servidor" });
    }

    res.status(200).json(rows);
  });
};

// ===============================
// 📌 ELIMINAR INTENTO
// ===============================
export const eliminarIntento = (req, res) => {
  const { id } = req.params;

  connection.query("DELETE FROM intento WHERE id_intento = ?", [id], (err, result) => {
    if (err) {
      console.error("❌ Error al eliminar intento:", err);
      return res.status(500).json({ error: "Error interno del servidor" });
    }

    if (result.affectedRows === 0) {
      return res.status(404).json({ error: "Intento no encontrado" });
    }

    res.status(200).json({ message: "✅ Intento eliminado correctamente" });
  });
};
