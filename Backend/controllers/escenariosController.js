import connection from '../data/db.js';

// Obtener todos los escenarios
export const getEscenarios = (req, res) => {
  connection.query('SELECT * FROM Escenario', (err, results) => {
    if (err) return res.status(500).json({ error: 'Error al obtener escenarios' });
    res.json(results);
  });
};

// Obtener escenario por ID
export const getEscenarioById = (req, res) => {
  const { id } = req.params;
  const query = 'SELECT * FROM Escenario WHERE id_escenario = ?';

  connection.query(query, [id], (err, results) => {
    if (err) return res.status(500).json({ error: 'Error al obtener escenario' });
    if (results.length === 0) return res.status(404).json({ error: 'Escenario no encontrado' });
    res.json(results[0]);
  });
};

// Crear nuevo escenario
export const crearEscenario = (req, res) => {
  const { nombre, descripcion, tipo, estado } = req.body;
  connection.query(
    'INSERT INTO Escenario (nombre, descripcion, tipo, estado) VALUES (?, ?, ?, ?)',
    [nombre, descripcion, tipo, estado],
    (err, result) => {
      if (err) return res.status(500).json({ error: 'Error al crear escenario' });
      res.json({ message: 'Escenario creado exitosamente', id: result.insertId });
    }
  );
};
