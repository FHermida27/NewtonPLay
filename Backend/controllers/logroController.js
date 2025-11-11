import connection from "../data/db.js";

// Obtener todos los logros
export const getLogros = (req, res) => {
  connection.query("SELECT * FROM logro", (err, results) => {
    if (err) return res.status(500).json({ error: "Error al obtener logros" });
    res.json(results);
  });
};

// Obtener logros por usuario
export const getLogrosByUsuario = (req, res) => {
  const { id_usuario } = req.params;
  const query = "SELECT * FROM logro WHERE id_usuario = ?";
  connection.query(query, [id_usuario], (err, results) => {
    if (err) return res.status(500).json({ error: "Error al obtener logros del usuario" });
    res.json(results);
  });
};

// Crear un nuevo logro
export const crearLogro = (req, res) => {
  const { id_usuario, nombre_logro, descripcion } = req.body;

  if (!id_usuario || !nombre_logro) {
    return res.status(400).json({ error: "Faltan campos obligatorios" });
  }

  const query = `
    INSERT INTO logro (id_usuario, nombre_logro, descripcion, fecha)
    VALUES (?, ?, ?, CURDATE())
  `;
  connection.query(query, [id_usuario, nombre_logro, descripcion], (err, result) => {
    if (err) return res.status(500).json({ error: "Error al crear logro" });
    res.json({ message: "Logro creado correctamente", id: result.insertId });
  });
};
