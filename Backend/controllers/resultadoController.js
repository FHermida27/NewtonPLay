// resultadoController.js
import connection from '../data/db.js';

export const getResultados = (req, res) => {
  connection.query('SELECT * FROM Resultado', (err, results) => {
    if (err) return res.status(500).json({ error: 'Error al obtener resultados' });
    res.json(results);
  });
};

export const crearResultado = (req, res) => {
  const { id_usuario, id_escenario, puntaje } = req.body;

  if (!id_usuario || !id_escenario || puntaje === undefined) {
    return res.status(400).json({ error: 'Faltan campos obligatorios' });
  }

  const query = 'INSERT INTO Resultado (id_usuario, id_escenario, puntaje, fecha) VALUES (?, ?, ?, ?)';
  connection.query(query, [id_usuario, id_escenario, puntaje, new Date()], (err, result) => {
    if (err) return res.status(500).json({ error: 'Error al crear resultado' });
    res.json({ message: 'Resultado registrado correctamente', id: result.insertId });
  });
};

export const getResultadosPorUsuario = (req, res) => {
  const { id_usuario } = req.params;
  connection.query(
    'SELECT * FROM Resultado WHERE id_usuario = ?',
    [id_usuario],
    (err, results) => {
      if (err) return res.status(500).json({ error: 'Error al obtener resultados del usuario' });
      res.json(results);
    }
  );
};

