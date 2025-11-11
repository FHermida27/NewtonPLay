import db from "../data/db.js";

export const obtenerPreguntasPorDificultad = (req, res) => {
  const { id_dificultad, id_escenario } = req.params;

  const query = `
    SELECT id_pregunta, enunciado, opciones, respuesta_correcta
    FROM pregunta
    WHERE id_dificultad = ? AND id_escenario = ?
    ORDER BY id_pregunta ASC
    LIMIT 5
  `;

  db.query(query, [id_dificultad, id_escenario], (err, results) => {
    if (err) {
      console.error("❌ Error al obtener preguntas:", err);
      return res.status(500).json({ error: "Error al obtener preguntas" });
    }

    // Parseamos las opciones JSON antes de enviar
    const preguntas = results.map((p) => ({
      id_pregunta: p.id_pregunta,
      enunciado: p.enunciado,
      opciones: JSON.parse(p.opciones),
      respuesta_correcta: p.respuesta_correcta,
    }));

    res.json(preguntas);
  });
};
