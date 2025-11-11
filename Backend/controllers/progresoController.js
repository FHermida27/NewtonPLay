import connection from '../data/db.js';

// Obtener todos los progresos
export const getProgresos = (req, res) => {
  connection.query('SELECT * FROM progreso', (err, results) => {
    if (err) {
      console.error('Error getProgresos:', err);
      return res.status(500).json({ error: 'Error al obtener progresos' });
    }
    res.json(results);
  });
};

// Crear progreso nuevo o actualizar si existe
export const crearProgreso = (req, res) => {
  const { id_usuario, escenarios_completados, porcentaje_avance } = req.body;

  if (!id_usuario || escenarios_completados === undefined || porcentaje_avance === undefined) {
    return res.status(400).json({ error: 'Faltan campos obligatorios' });
  }

  const queryCheck = 'SELECT * FROM progreso WHERE id_usuario = ? LIMIT 1';
  connection.query(queryCheck, [id_usuario], (err, results) => {
    if (err) return res.status(500).json({ error: 'Error al consultar progreso' });

    if (results.length > 0) {
      const queryUpdate = `
        UPDATE progreso
        SET escenarios_completados = ?, porcentaje_avance = ?
        WHERE id_usuario = ?
      `;
      connection.query(queryUpdate, [escenarios_completados, porcentaje_avance, id_usuario], (err2) => {
        if (err2) return res.status(500).json({ error: 'Error al actualizar progreso' });

        verificarYCrearLogros(id_usuario, porcentaje_avance);
        res.json({ message: 'Progreso actualizado y logros verificados' });
      });
    } else {
      const queryInsert = `
        INSERT INTO progreso (id_usuario, escenarios_completados, porcentaje_avance)
        VALUES (?, ?, ?)
      `;
      connection.query(queryInsert, [id_usuario, escenarios_completados, porcentaje_avance], (err3, result) => {
        if (err3) return res.status(500).json({ error: 'Error al registrar progreso' });

        verificarYCrearLogros(id_usuario, porcentaje_avance);
        res.json({ message: 'Progreso creado y logros verificados', id: result.insertId });
      });
    }
  });
};

// ============================================
// 👤 Obtener progreso de un usuario específico
// ============================================
export const getProgresoByUsuario = (req, res) => {
  const { id_usuario } = req.params;
  const query = 'SELECT * FROM progreso WHERE id_usuario = ? LIMIT 1';
  connection.query(query, [id_usuario], (err, results) => {
    if (err) return res.status(500).json({ error: 'Error al obtener progreso' });

    if (results.length === 0) {
      return res.json({
        escenarios_completados: 0,
        porcentaje_avance: 0.0,
      });
    }

    res.json(results[0]);
  });
};

// ============================================
// 🧩 Función auxiliar para verificar logros
// ============================================
function verificarYCrearLogros(id_usuario, porcentaje_avance) {
  connection.query('SELECT nombre_logro FROM logro WHERE id_usuario = ?', [id_usuario], (err, results) => {
    if (err) {
      console.error('❌ Error al obtener logros:', err);
      return;
    }

    const logrosActuales = results.map(r => r.nombre_logro);

    // 🥇 Logro 1: Primer paso
    if (porcentaje_avance > 0 && !logrosActuales.includes('¡Primer paso!')) {
      crearLogro(id_usuario, '¡Primer paso!', 'Completaste tu primer escenario.');
    }

    // 🥈 Logro 2: Mitad de camino
    if (porcentaje_avance >= 50 && !logrosActuales.includes('A mitad de camino')) {
      crearLogro(id_usuario, 'A mitad de camino', 'Has completado el 50% de los escenarios.');
    }

    // 🥇 Logro 3: Maestro de la física
    if (porcentaje_avance >= 100 && !logrosActuales.includes('Maestro de la física')) {
      crearLogro(id_usuario, 'Maestro de la física', 'Has completado todos los escenarios. ¡Eres una leyenda!');
    }
  });
}

// ============================================
// 🛠 Crear logro (inserción real)
// ============================================
function crearLogro(id_usuario, nombre, descripcion) {
  const query = `
    INSERT INTO logro (id_usuario, nombre_logro, descripcion, fecha)
    VALUES (?, ?, ?, CURDATE())
  `;
  connection.query(query, [id_usuario, nombre, descripcion], (err) => {
    if (err) return console.error('❌ Error al crear logro:', err);
    console.log(`🏅 Logro "${nombre}" creado para usuario ${id_usuario}`);
  });
}

export const actualizarProgreso = (req, res) => {
  const { id_usuario, escenarios_completados, porcentaje_avance } = req.body;

  if (!id_usuario || escenarios_completados === undefined || porcentaje_avance === undefined) {
    return res.status(400).json({ error: 'Faltan campos obligatorios' });
  }

  const query = `
    UPDATE progreso
    SET escenarios_completados = ?, porcentaje_avance = ?
    WHERE id_usuario = ?
  `;

  connection.query(query, [escenarios_completados, porcentaje_avance, id_usuario], (err, results) => {
    if (err) {
      console.error('Error al actualizar progreso:', err);
      return res.status(500).json({ error: 'Error al actualizar progreso' });
    }

    verificarYCrearLogros(id_usuario, porcentaje_avance);
    res.json({ message: 'Progreso actualizado correctamente' });
  });
};

