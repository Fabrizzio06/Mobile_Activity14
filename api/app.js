const express = require('express');
const { Pool } = require('pg');
const bcrypt = require('bcrypt');
const jwt = require('jsonwebtoken');

const app = express();
app.use(express.json());

const pool = new Pool({
  host: process.env.DB_HOST,
  port: process.env.DB_PORT,
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,
  database: process.env.DB_NAME
});

const JWT_SECRET = process.env.JWT_SECRET;
const JWT_EXPIRES_IN = process.env.JWT_EXPIRES_IN || '15m';
const JWT_ISSUER = process.env.JWT_ISSUER || 'biblioteca-api';

if (!JWT_SECRET) {
  console.error('Falta la variable JWT_SECRET');
  process.exit(1);
}

// Middleware: valida el token
function verificarToken(req, res, next) {
  const [tipo, token] = (req.headers.authorization || '').split(' ');
  if (tipo !== 'Bearer' || !token) {
    return res.status(401).json({ error: 'Token requerido' });
  }
  try {
    req.usuario = jwt.verify(token, JWT_SECRET, {
      algorithms: ['HS256'],
      issuer: JWT_ISSUER
    });
    next();
  } catch (error) {
    res.status(401).json({ error: 'Token inválido o expirado' });
  }
}

// Middleware: exige un rol
function soloRol(rol) {
  return (req, res, next) => {
    if (req.usuario.rol !== rol) {
      return res.status(403).json({ error: 'Permiso insuficiente' });
    }
    next();
  };
}

// Registro
app.post('/registro', async (req, res) => {
  try {
    const { email, password } = req.body || {};
    if (!email || !password || password.length < 8) {
      return res.status(400).json({ error: 'Email y contraseña (mínimo 8 caracteres) obligatorios' });
    }
    const hash = await bcrypt.hash(password, 12);
    await pool.query(
      'INSERT INTO usuarios (email, password_hash) VALUES ($1, $2)',
      [email, hash]
    );
    res.status(201).json({ mensaje: 'Usuario registrado' });
  } catch (error) {
    if (error.code === '23505') {
      return res.status(409).json({ error: 'El email ya está registrado' });
    }
    console.error('Error en /registro:', error);
    res.status(500).json({ error: 'Error al registrar usuario' });
  }
});

// Login
app.post('/login', async (req, res) => {
  try {
    const { email, password } = req.body || {};
    if (!email || !password) {
      return res.status(400).json({ error: 'Email y contraseña obligatorios' });
    }
    const result = await pool.query(
      'SELECT id, password_hash, rol FROM usuarios WHERE email = $1',
      [email]
    );
    const usuario = result.rows[0];
    const valido = usuario && await bcrypt.compare(password, usuario.password_hash);
    if (!valido) {
      return res.status(401).json({ error: 'Credenciales inválidas' });
    }
    const token = jwt.sign({ rol: usuario.rol }, JWT_SECRET, {
      algorithm: 'HS256',
      subject: String(usuario.id),
      issuer: JWT_ISSUER,
      expiresIn: JWT_EXPIRES_IN
    });
    res.json({ token, tipo: 'Bearer', expira_en: JWT_EXPIRES_IN });
  } catch (error) {
    console.error('Error en /login:', error);
    res.status(500).json({ error: 'Error al iniciar sesión' });
  }
});

// Perfil del usuario autenticado
app.get('/perfil', verificarToken, (req, res) => {
  res.json({ id: req.usuario.sub, rol: req.usuario.rol, exp: req.usuario.exp });
});

// Libros
app.get('/libros', verificarToken, async (req, res) => {
  try {
    const result = await pool.query('SELECT titulo, autor FROM libros');
    res.json(result.rows);
  } catch (error) {
    console.error('Error en GET /libros:', error);
    res.status(500).json({ error: 'Error al obtener libros' });
  }
});

app.post('/libros', verificarToken, soloRol('admin'), async (req, res) => {
  try {
    const { titulo, autor } = req.body || {};
    if (!titulo || !autor) {
      return res.status(400).json({ error: 'Título y autor obligatorios' });
    }
    await pool.query(
      'INSERT INTO libros (titulo, autor) VALUES ($1, $2)',
      [titulo, autor]
    );
    res.status(201).json({ mensaje: 'Libro agregado' });
  } catch (error) {
    console.error('Error en POST /libros:', error);
    res.status(500).json({ error: 'Error al insertar libro' });
  }
});

app.listen(3000, () => {
  console.log('Servidor corriendo en puerto 3000');
});
