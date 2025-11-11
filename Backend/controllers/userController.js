import connection from '../data/db.js';
import bcrypt from 'bcrypt';
import jwt from 'jsonwebtoken';
import dotenv from 'dotenv';

dotenv.config();

// ====================== REGISTRO ======================
export const registerUser = async (req, res) => {
  const { nombre, email, password, rol } = req.body;

  if (!nombre || !email || !password) {
    return res.status(400).json({ error: 'Faltan datos obligatorios' });
  }

  try {
    const hashedPassword = await bcrypt.hash(password, 10);

    const query = `INSERT INTO usuario (nombre, email, contrasena, rol) VALUES (?, ?, ?, ?)`;
    connection.query(query, [nombre, email, hashedPassword, rol || 'estudiante'], (err, result) => {
      if (err) {
        if (err.code === 'ER_DUP_ENTRY') {
          return res.status(400).json({ error: 'El correo ya está registrado' });
        }
        console.error('❌ Error al registrar usuario:', err);
        return res.status(500).json({ error: 'Error al registrar usuario' });
      }
      res.status(201).json({ message: 'Usuario registrado exitosamente', id: result.insertId });
    });
  } catch (error) {
    console.error('❌ Error interno del servidor:', error);
    res.status(500).json({ error: 'Error interno del servidor' });
  }
};

// ====================== LOGIN ======================
export const loginUser = (req, res) => {
  const { email, password } = req.body;

  if (!email || !password) {
    return res.status(400).json({ error: 'Faltan credenciales' });
  }

  const query = `SELECT * FROM usuario WHERE email = ?`;

  connection.query(query, [email], async (err, results) => {
    if (err) return res.status(500).json({ error: 'Error al buscar usuario' });
    if (results.length === 0) return res.status(404).json({ error: 'Usuario no encontrado' });

    const user = results[0];
    const validPassword = await bcrypt.compare(password, user.contrasena);

    if (!validPassword) {
      return res.status(401).json({ error: 'Contraseña incorrecta' });
    }

    const token = jwt.sign(
      { id: user.id_usuario, rol: user.rol },
      process.env.JWT_SECRET || 'clave_secreta',
      { expiresIn: '4h' }
    );

    res.json({
      message: 'Login exitoso',
      success: true,
      token,
      user: {
        id: user.id_usuario,
        nombre: user.nombre,
        email: user.email,
        rol: user.rol,
      },
    });
  });
};

// ====================== LISTAR USUARIOS ======================
export const getUsuarios = (req, res) => {
  connection.query('SELECT id_usuario, nombre, email, rol FROM usuario', (err, results) => {
    if (err) return res.status(500).json({ error: 'Error al obtener usuarios' });
    res.json(results);
  });
};
