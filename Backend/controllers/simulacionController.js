import connection from '../data/db.js';

export const registrarSimulacion = (req, res) => {
  const { idEscenario, fuerza, masa, aceleracion, coefFriccion, resultado, velocidad } = req.body;

  if (!idEscenario) {
    return res.status(400).json({ error: 'Falta idEscenario' });
  }

  const query = `
    INSERT INTO simulaciones (id_escenario, fuerza, masa, aceleracion, coef_friccion, resultado, velocidad)
    VALUES (?, ?, ?, ?, ?, ?, ?)
  `;

  connection.query(
    query,
    [idEscenario, fuerza, masa, aceleracion, coefFriccion, resultado, velocidad],
    (err, result) => {
      if (err) {
        console.error('Error al registrar simulación:', err);
        return res.status(500).json({ error: 'Error al registrar simulación' });
      }
      res.status(201).json({ message: 'Simulación guardada', id: result.insertId });
    }
  );
};
