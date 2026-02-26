// server.js - SISTEMA DE PANADERÍA - VERSIÓN CORREGIDA

const express = require('express');
const cors = require('cors');
const bodyParser = require('body-parser');
const mysql = require('mysql2');
const { body, validationResult } = require('express-validator');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');

const app = express();
const port = 3000;

// ============================================
// CONFIGURACIÓN - CONSTANTES GLOBALES
// ============================================
const JWT_SECRET = '69827095Roni.';  // ← NUEVA CONSTANTE (NO USAR LA CONTRASEÑA DE MYSQL)

// Middlewares
app.use(cors());
app.use(bodyParser.json());

// --- CONEXIÓN A MYSQL ---
const connection = mysql.createConnection({
    host: 'localhost',
    user: 'root',
    password: '69827095Roni.', // ← TU CONTRASEÑA DE MYSQL (solo para la BD)
    database: 'panaderia_db'
});

connection.connect((err) => {
    if (err) {
        console.error('Error conectando a MySQL:', err);
        return;
    }
    console.log('✅ Conectado a MySQL - Base de datos: panaderia_db');
    
    // Crear tablas si no existen
    crearTablas();
});

// ============================================
// FUNCIÓN PARA CREAR TODAS LAS TABLAS
// ============================================
function crearTablas() {
    // Tabla de usuarios
    const createUsuarios = `
        CREATE TABLE IF NOT EXISTS usuarios (
            id INT AUTO_INCREMENT PRIMARY KEY,
            nombre VARCHAR(100) NOT NULL,
            email VARCHAR(100) UNIQUE NOT NULL,
            password VARCHAR(255) NOT NULL,
            rol ENUM('admin', 'vendedor', 'invitado') DEFAULT 'vendedor',
            activo BOOLEAN DEFAULT true,
            fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        )
    `;
    
    // Tabla de panes
    const createPanes = `
        CREATE TABLE IF NOT EXISTS panes (
            id INT AUTO_INCREMENT PRIMARY KEY,
            nombre VARCHAR(100) NOT NULL,
            tipo ENUM('dulce', 'salado', 'integral') DEFAULT 'dulce',
            precio DECIMAL(10,2) NOT NULL,
            stock INT NOT NULL DEFAULT 0,
            stock_minimo INT DEFAULT 5,
            en_oferta BOOLEAN DEFAULT false,
            precio_oferta DECIMAL(10,2),
            imagen_url VARCHAR(255),
            descripcion TEXT,
            fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
        )
    `;
    
    // Tabla de pedidos
    const createPedidos = `
        CREATE TABLE IF NOT EXISTS pedidos (
            id INT AUTO_INCREMENT PRIMARY KEY,
            cliente VARCHAR(100) NOT NULL,
            total DECIMAL(10,2) NOT NULL,
            estado ENUM('pendiente', 'preparando', 'listo', 'entregado') DEFAULT 'pendiente',
            fecha_pedido TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            fecha_entrega TIMESTAMP NULL,
            notas TEXT,
            usuario_id INT,
            FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE SET NULL
        )
    `;
    
    // Tabla de items de pedido
    const createItemsPedido = `
        CREATE TABLE IF NOT EXISTS items_pedido (
            id INT AUTO_INCREMENT PRIMARY KEY,
            pedido_id INT NOT NULL,
            pan_id INT NOT NULL,
            pan_nombre VARCHAR(100) NOT NULL,
            cantidad INT NOT NULL,
            precio_unitario DECIMAL(10,2) NOT NULL,
            subtotal DECIMAL(10,2) NOT NULL,
            FOREIGN KEY (pedido_id) REFERENCES pedidos(id) ON DELETE CASCADE,
            FOREIGN KEY (pan_id) REFERENCES panes(id) ON DELETE CASCADE
        )
    `;
    
    // Tabla de caja
    const createCaja = `
        CREATE TABLE IF NOT EXISTS caja (
            id INT AUTO_INCREMENT PRIMARY KEY,
            monto_inicial DECIMAL(10,2) NOT NULL,
            monto_final DECIMAL(10,2),
            fecha_apertura TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            fecha_cierre TIMESTAMP NULL,
            estado ENUM('abierta', 'cerrada') DEFAULT 'cerrada',
            usuario_apertura INT,
            usuario_cierre INT,
            FOREIGN KEY (usuario_apertura) REFERENCES usuarios(id) ON DELETE SET NULL,
            FOREIGN KEY (usuario_cierre) REFERENCES usuarios(id) ON DELETE SET NULL
        )
    `;
    
    // Tabla de ventas
    const createVentas = `
        CREATE TABLE IF NOT EXISTS ventas (
            id INT AUTO_INCREMENT PRIMARY KEY,
            total DECIMAL(10,2) NOT NULL,
            fecha TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            usuario_id INT,
            caja_id INT,
            FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE SET NULL,
            FOREIGN KEY (caja_id) REFERENCES caja(id) ON DELETE SET NULL
        )
    `;
    
    // Tabla de movimientos
    const createMovimientos = `
        CREATE TABLE IF NOT EXISTS movimientos (
            id INT AUTO_INCREMENT PRIMARY KEY,
            pan_id INT NOT NULL,
            pan_nombre VARCHAR(255) NOT NULL,
            tipo ENUM('venta', 'ajuste', 'baja') NOT NULL,
            cantidad INT NOT NULL,
            precio_unitario DECIMAL(10,2) NOT NULL,
            total DECIMAL(10,2) NOT NULL,
            motivo TEXT,
            usuario_id INT,
            usuario_nombre VARCHAR(100),
            fecha TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            FOREIGN KEY (pan_id) REFERENCES panes(id) ON DELETE CASCADE
        )
    `;

    // Ejecutar todas las creaciones en orden
    connection.query(createUsuarios, (err) => {
        if (err) console.error('Error creando usuarios:', err);
        else console.log('✅ Tabla usuarios verificada');
    });

    connection.query(createPanes, (err) => {
        if (err) console.error('Error creando panes:', err);
        else console.log('✅ Tabla panes verificada');
    });

    connection.query(createPedidos, (err) => {
        if (err) console.error('Error creando pedidos:', err);
        else console.log('✅ Tabla pedidos verificada');
    });

    connection.query(createItemsPedido, (err) => {
        if (err) console.error('Error creando items_pedido:', err);
        else console.log('✅ Tabla items_pedido verificada');
    });

    connection.query(createCaja, (err) => {
        if (err) console.error('Error creando caja:', err);
        else console.log('✅ Tabla caja verificada');
    });

    connection.query(createVentas, (err) => {
        if (err) console.error('Error creando ventas:', err);
        else console.log('✅ Tabla ventas verificada');
    });

    connection.query(createMovimientos, (err) => {
        if (err) console.error('Error creando movimientos:', err);
        else console.log('✅ Tabla movimientos verificada');
    });

    // Crear usuario admin por defecto
    crearUsuarioAdminPorDefecto();

    // Insertar datos de prueba si no existen
    insertarDatosPrueba();
}

// ============================================
// FUNCIÓN PARA CREAR USUARIO ADMIN
// ============================================
async function crearUsuarioAdminPorDefecto() {
    const email = 'admin@ejemplo.com';
    const password = 'admin123';
    
    connection.query('SELECT * FROM usuarios WHERE email = ?', [email], async (err, results) => {
        if (err) {
            console.error('Error verificando admin:', err);
            return;
        }
        
        if (results.length === 0) {
            const salt = await bcrypt.genSalt(10);
            const hashedPassword = await bcrypt.hash(password, salt);
            
            connection.query(
                'INSERT INTO usuarios (nombre, email, password, rol) VALUES (?, ?, ?, ?)',
                ['Administrador', email, hashedPassword, 'admin'],
                (err) => {
                    if (err) console.error('Error creando admin:', err);
                    else console.log('✅ Usuario admin creado: admin@ejemplo.com / admin123');
                }
            );
        } else {
            console.log('✅ Usuario admin ya existe');
        }
    });
}

// ============================================
// FUNCIÓN PARA INSERTAR DATOS DE PRUEBA
// ============================================
function insertarDatosPrueba() {
    // Verificar si ya hay panes
    connection.query('SELECT COUNT(*) as count FROM panes', (err, results) => {
        if (err) return;
        
        if (results[0].count === 0) {
            console.log('🍞 Insertando panes de prueba...');
            
            const panes = [
                ['Baguette Tradicional', 'salado', 1.50, 25, 10, false, null, 'Pan francés clásico'],
                ['Baguette Integral', 'integral', 1.80, 15, 8, false, null, 'Baguette con harina integral'],
                ['Croissant de Mantequilla', 'dulce', 2.00, 20, 8, true, 1.70, 'Crujiente croissant'],
                ['Croissant de Chocolate', 'dulce', 2.20, 18, 8, false, null, 'Relleno de chocolate'],
                ['Pain au Chocolat', 'dulce', 2.30, 12, 5, false, null, 'Hojaldre con chocolate'],
                ['Éclair de Vainilla', 'dulce', 2.90, 6, 3, false, null, 'Crema pastelera de vainilla'],
                ['Macarons Surtidos', 'dulce', 1.80, 30, 10, true, 1.50, 'Caja de 2 macarons']
            ];

            panes.forEach(pan => {
                connection.query(
                    'INSERT INTO panes (nombre, tipo, precio, stock, stock_minimo, en_oferta, precio_oferta, descripcion) VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
                    pan,
                    (err) => {
                        if (err) console.error('Error insertando pan:', err);
                    }
                );
            });

            console.log('✅ Panes de prueba insertados');
        }
    });
}

// ============================================
// MIDDLEWARE DE AUTENTICACIÓN (UNA SOLA VERSIÓN)
// ============================================
function verificarToken(req, res, next) {
    const authHeader = req.headers['authorization'];
    
    if (!authHeader) {
        return res.status(401).json({ error: 'Token no proporcionado' });
    }
    
    const parts = authHeader.split(' ');
    if (parts.length !== 2 || parts[0] !== 'Bearer') {
        return res.status(401).json({ error: 'Formato de token inválido' });
    }
    
    const token = parts[1];
    
    jwt.verify(token, JWT_SECRET, (err, decoded) => {
        if (err) {
            console.log('❌ Error verificando token:', err.message);
            return res.status(403).json({ error: 'Token inválido' });
        }
        
        req.usuarioId = decoded.id;
        req.usuarioNombre = decoded.nombre;
        req.usuarioRol = decoded.rol;
        next();
    });
}

function esAdmin(req, res, next) {
    if (req.usuarioRol !== 'admin') {
        return res.status(403).json({ error: 'Acceso denegado. Se requiere rol admin' });
    }
    next();
}

// ============================================
// ENDPOINTS DE AUTENTICACIÓN
// ============================================
app.post('/api/auth/login', [
    body('email').isEmail(),
    body('password').notEmpty()
], async (req, res) => {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
        return res.status(400).json({ errors: errors.array() });
    }

    const { email, password } = req.body;

    connection.query('SELECT * FROM usuarios WHERE email = ?', [email], async (err, results) => {
        if (err || results.length === 0) {
            return res.status(401).json({ error: 'Credenciales incorrectas' });
        }
        
        const usuario = results[0];
        const passwordValida = await bcrypt.compare(password, usuario.password);
        
        if (!passwordValida || !usuario.activo) {
            return res.status(401).json({ error: 'Credenciales incorrectas' });
        }
        
        const token = jwt.sign(
            { 
                id: usuario.id, 
                email: usuario.email, 
                rol: usuario.rol, 
                nombre: usuario.nombre 
            },
            JWT_SECRET,
            { expiresIn: '24h' }
        );
        
        res.json({
            token,
            usuario: {
                id: usuario.id,
                nombre: usuario.nombre,
                email: usuario.email,
                rol: usuario.rol
            }
        });
    });
});

// REGISTRO DE USUARIOS (solo admin)
app.post('/api/auth/register', verificarToken, esAdmin, [
    body('nombre').notEmpty().withMessage('El nombre es obligatorio'),
    body('email').isEmail().withMessage('Email inválido'),
    body('password').isLength({ min: 6 }).withMessage('La contraseña debe tener al menos 6 caracteres'),
    body('rol').optional().isIn(['admin', 'vendedor', 'invitado'])
], async (req, res) => {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
        return res.status(400).json({ errors: errors.array() });
    }

    const { nombre, email, password, rol = 'vendedor' } = req.body;

    try {
        connection.query('SELECT * FROM usuarios WHERE email = ?', [email], async (err, results) => {
            if (err) {
                return res.status(500).json({ error: 'Error del servidor' });
            }
            
            if (results.length > 0) {
                return res.status(400).json({ error: 'El email ya está registrado' });
            }
            
            const salt = await bcrypt.genSalt(10);
            const hashedPassword = await bcrypt.hash(password, salt);
            
            connection.query(
                'INSERT INTO usuarios (nombre, email, password, rol) VALUES (?, ?, ?, ?)',
                [nombre, email, hashedPassword, rol],
                (err, result) => {
                    if (err) {
                        console.error('Error creando usuario:', err);
                        return res.status(500).json({ error: 'Error creando usuario' });
                    }
                    
                    res.status(201).json({
                        message: 'Usuario creado exitosamente',
                        usuario: {
                            id: result.insertId,
                            nombre,
                            email,
                            rol
                        }
                    });
                }
            );
        });
    } catch (error) {
        console.error('Error en registro:', error);
        res.status(500).json({ error: 'Error del servidor' });
    }
});

// OBTENER TODOS LOS USUARIOS (solo admin)
app.get('/api/auth/usuarios', verificarToken, esAdmin, (req, res) => {
    connection.query(
        'SELECT id, nombre, email, rol, activo, fecha_creacion FROM usuarios ORDER BY id DESC',
        (err, results) => {
            if (err) {
                console.error('Error obteniendo usuarios:', err);
                return res.status(500).json({ error: 'Error del servidor' });
            }
            res.json(results);
        }
    );
});

// ACTUALIZAR USUARIO (solo admin)
app.put('/api/auth/usuarios/:id', verificarToken, esAdmin, [
    body('nombre').optional(),
    body('email').optional().isEmail(),
    body('rol').optional().isIn(['admin', 'vendedor', 'invitado']),
    body('activo').optional().isBoolean()
], (req, res) => {
    const id = req.params.id;
    const { nombre, email, rol, activo } = req.body;
    
    let updates = [];
    let values = [];
    
    if (nombre) {
        updates.push('nombre = ?');
        values.push(nombre);
    }
    if (email) {
        updates.push('email = ?');
        values.push(email);
    }
    if (rol) {
        updates.push('rol = ?');
        values.push(rol);
    }
    if (activo !== undefined) {
        updates.push('activo = ?');
        values.push(activo);
    }
    
    if (updates.length === 0) {
        return res.status(400).json({ error: 'No hay campos para actualizar' });
    }
    
    values.push(id);
    
    connection.query(
        `UPDATE usuarios SET ${updates.join(', ')} WHERE id = ?`,
        values,
        (err, result) => {
            if (err) {
                console.error('Error actualizando usuario:', err);
                return res.status(500).json({ error: 'Error actualizando usuario' });
            }
            
            if (result.affectedRows === 0) {
                return res.status(404).json({ error: 'Usuario no encontrado' });
            }
            
            res.json({ message: 'Usuario actualizado correctamente' });
        }
    );
});

// ELIMINAR USUARIO (solo admin)
app.delete('/api/auth/usuarios/:id', verificarToken, esAdmin, (req, res) => {
    const id = req.params.id;
    
    if (id == req.usuarioId) {
        return res.status(400).json({ error: 'No puedes eliminarte a ti mismo' });
    }
    
    connection.query('DELETE FROM usuarios WHERE id = ?', [id], (err, result) => {
        if (err) {
            console.error('Error eliminando usuario:', err);
            return res.status(500).json({ error: 'Error eliminando usuario' });
        }
        
        if (result.affectedRows === 0) {
            return res.status(404).json({ error: 'Usuario no encontrado' });
        }
        
        res.json({ message: 'Usuario eliminado correctamente' });
    });
});

// ============================================
// ENDPOINTS PARA PANES
// ============================================

// Obtener todos los panes
app.get('/api/panes', (req, res) => {
    connection.query('SELECT * FROM panes ORDER BY nombre', (err, results) => {
        if (err) {
            console.error('Error:', err);
            return res.status(500).json({ error: 'Error del servidor' });
        }
        const panes = results.map(p => ({
            ...p,
            precio: parseFloat(p.precio),
            precio_oferta: p.precio_oferta ? parseFloat(p.precio_oferta) : null
        }));
        res.json(panes);
    });
});

// Crear un pan
app.post('/api/panes', verificarToken, esAdmin, [
    body('nombre').notEmpty(),
    body('precio').isNumeric(),
    body('stock').isInt({ min: 0 })
], (req, res) => {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
        return res.status(400).json({ errors: errors.array() });
    }

    const { nombre, tipo, precio, stock, stock_minimo, en_oferta, precio_oferta, descripcion } = req.body;
    
    connection.query(
        `INSERT INTO panes (nombre, tipo, precio, stock, stock_minimo, en_oferta, precio_oferta, descripcion) 
         VALUES (?, ?, ?, ?, ?, ?, ?, ?)`,
        [nombre, tipo || 'dulce', precio, stock, stock_minimo || 5, en_oferta || false, precio_oferta, descripcion],
        (err, result) => {
            if (err) {
                console.error('Error al insertar:', err);
                return res.status(500).json({ error: 'Error del servidor' });
            }
            
            res.status(201).json({
                id: result.insertId,
                nombre,
                tipo,
                precio: parseFloat(precio),
                stock,
                stock_minimo: stock_minimo || 5,
                en_oferta: en_oferta || false,
                precio_oferta: precio_oferta ? parseFloat(precio_oferta) : null,
                descripcion
            });
        }
    );
});

// Actualizar un pan
app.put('/api/panes/:id', verificarToken, esAdmin, (req, res) => {
    const id = req.params.id;
    const updates = req.body;
    
    let setClause = [];
    let values = [];
    
    Object.keys(updates).forEach(key => {
        if (key !== 'id' && key !== 'fecha_creacion' && key !== 'fecha_actualizacion') {
            setClause.push(`${key} = ?`);
            values.push(updates[key]);
        }
    });
    
    values.push(id);
    
    connection.query(
        `UPDATE panes SET ${setClause.join(', ')} WHERE id = ?`,
        values,
        (err, result) => {
            if (err) {
                console.error('Error actualizando:', err);
                return res.status(500).json({ error: 'Error del servidor' });
            }
            
            if (result.affectedRows === 0) {
                return res.status(404).json({ error: 'Pan no encontrado' });
            }
            
            res.json({ message: 'Pan actualizado', id });
        }
    );
});

// Eliminar un pan
app.delete('/api/panes/:id', verificarToken, esAdmin, (req, res) => {
    const id = req.params.id;
    
    connection.query('DELETE FROM panes WHERE id = ?', [id], (err, result) => {
        if (err) {
            console.error('Error eliminando:', err);
            return res.status(500).json({ error: 'Error del servidor' });
        }
        
        if (result.affectedRows === 0) {
            return res.status(404).json({ error: 'Pan no encontrado' });
        }
        
        res.json({ message: 'Pan eliminado' });
    });
});

// ============================================
// ENDPOINTS PARA VENTAS
// ============================================
app.post('/api/ventas', verificarToken, (req, res) => {
    const { productosVendidos } = req.body;
    const usuario = req.usuarioNombre || 'Sistema';
    const usuarioId = req.usuarioId || null;
    
    connection.beginTransaction(err => {
        if (err) return res.status(500).json({ error: 'Error en transacción' });
        
        let totalVenta = 0;
        let itemsProcesados = 0;
        
        productosVendidos.forEach((item, index) => {
            connection.query(
                'SELECT * FROM panes WHERE id = ?',
                [item.id],
                (err, results) => {
                    if (err || results.length === 0) {
                        return connection.rollback(() => {
                            res.status(404).json({ error: `Pan ${item.id} no encontrado` });
                        });
                    }
                    
                    const pan = results[0];
                    if (pan.stock < item.cantidad) {
                        return connection.rollback(() => {
                            res.status(400).json({ 
                                error: `Stock insuficiente para ${pan.nombre}. Disponible: ${pan.stock}`
                            });
                        });
                    }
                    
                    const precioActual = pan.en_oferta && pan.precio_oferta ? pan.precio_oferta : pan.precio;
                    const totalProducto = precioActual * item.cantidad;
                    totalVenta += totalProducto;
                    
                    connection.query(
                        'UPDATE panes SET stock = stock - ? WHERE id = ?',
                        [item.cantidad, item.id],
                        (err) => {
                            if (err) {
                                return connection.rollback(() => {
                                    res.status(500).json({ error: 'Error actualizando stock' });
                                });
                            }
                            
                            connection.query(
                                `INSERT INTO movimientos 
                                (pan_id, pan_nombre, tipo, cantidad, precio_unitario, total, usuario_id, usuario_nombre) 
                                VALUES (?, ?, 'venta', ?, ?, ?, ?, ?)`,
                                [item.id, pan.nombre, -item.cantidad, precioActual, totalProducto, usuarioId, usuario],
                                (err) => {
                                    if (err) console.error('Error registrando movimiento:', err);
                                    
                                    itemsProcesados++;
                                    
                                    if (itemsProcesados === productosVendidos.length) {
                                        connection.commit(err => {
                                            if (err) {
                                                return connection.rollback(() => {
                                                    res.status(500).json({ error: 'Error haciendo commit' });
                                                });
                                            }
                                            
                                            connection.query(
                                                'INSERT INTO ventas (total, usuario_id) VALUES (?, ?)',
                                                [totalVenta, usuarioId],
                                                () => {}
                                            );
                                            
                                            res.json({ 
                                                message: 'Venta registrada exitosamente',
                                                total: totalVenta
                                            });
                                        });
                                    }
                                }
                            );
                        }
                    );
                }
            );
        });
    });
});

// Obtener ventas de hoy
app.get('/api/ventas/hoy', (req, res) => {
    connection.query(
        `SELECT COUNT(*) as cantidad, COALESCE(SUM(total), 0) as total 
         FROM ventas WHERE DATE(fecha) = CURDATE()`,
        (err, results) => {
            if (err) return res.status(500).json({ error: err.message });
            res.json(results[0]);
        }
    );
});

// ============================================
// ENDPOINTS PARA PEDIDOS
// ============================================

// Obtener todos los pedidos
app.get('/api/pedidos', (req, res) => {
    connection.query(
        `SELECT p.*, 
         (SELECT JSON_ARRAYAGG(
            JSON_OBJECT('pan_id', ip.pan_id, 'pan_nombre', ip.pan_nombre, 
                       'cantidad', ip.cantidad, 'precio_unitario', ip.precio_unitario,
                       'subtotal', ip.subtotal)
         ) FROM items_pedido ip WHERE ip.pedido_id = p.id) as items
         FROM pedidos p ORDER BY p.fecha_pedido DESC`,
        (err, results) => {
            if (err) {
                console.error('Error:', err);
                return res.status(500).json({ error: 'Error del servidor' });
            }
            
            try {
                const pedidos = results.map(p => {
                    let items = [];
                    if (p.items) {
                        if (typeof p.items === 'string') {
                            try {
                                items = JSON.parse(p.items);
                            } catch (e) {
                                items = [];
                            }
                        } else {
                            items = p.items;
                        }
                    }
                    
                    return {
                        id: p.id,
                        cliente: p.cliente,
                        total: parseFloat(p.total),
                        estado: p.estado,
                        fecha_pedido: p.fecha_pedido,
                        fecha_entrega: p.fecha_entrega,
                        notas: p.notas,
                        usuario_id: p.usuario_id,
                        items: items
                    };
                });
                res.json(pedidos);
            } catch (error) {
                console.error('Error procesando pedidos:', error);
                res.status(500).json({ error: 'Error procesando datos' });
            }
        }
    );
});

// Obtener pedidos de hoy (UNA SOLA VERSIÓN)
app.get('/api/pedidos/hoy', (req, res) => {
    connection.query(
        `SELECT p.*, 
         (SELECT JSON_ARRAYAGG(
            JSON_OBJECT('pan_id', ip.pan_id, 'pan_nombre', ip.pan_nombre, 
                       'cantidad', ip.cantidad, 'precio_unitario', ip.precio_unitario,
                       'subtotal', ip.subtotal)
         ) FROM items_pedido ip WHERE ip.pedido_id = p.id) as items
         FROM pedidos p WHERE DATE(p.fecha_pedido) = CURDATE() 
         ORDER BY p.fecha_pedido DESC`,
        (err, results) => {
            if (err) {
                console.error('Error:', err);
                return res.status(500).json({ error: 'Error del servidor' });
            }
            
            try {
                const pedidos = results.map(p => {
                    let items = [];
                    if (p.items) {
                        if (typeof p.items === 'string') {
                            try {
                                items = JSON.parse(p.items);
                            } catch (e) {
                                items = [];
                            }
                        } else {
                            items = p.items;
                        }
                    }
                    
                    return {
                        id: p.id,
                        cliente: p.cliente,
                        total: parseFloat(p.total),
                        estado: p.estado,
                        fecha_pedido: p.fecha_pedido,
                        fecha_entrega: p.fecha_entrega,
                        notas: p.notas,
                        usuario_id: p.usuario_id,
                        items: items
                    };
                });
                res.json(pedidos);
            } catch (error) {
                console.error('Error procesando pedidos:', error);
                res.status(500).json({ error: 'Error procesando datos' });
            }
        }
    );
});

// Crear pedido
app.post('/api/pedidos', verificarToken, (req, res) => {
    const { cliente, items, total, notas } = req.body;
    const usuarioId = req.usuarioId;
    
    connection.beginTransaction(err => {
        if (err) return res.status(500).json({ error: 'Error en transacción' });
        
        connection.query(
            'INSERT INTO pedidos (cliente, total, notas, usuario_id) VALUES (?, ?, ?, ?)',
            [cliente, total, notas, usuarioId],
            (err, result) => {
                if (err) {
                    return connection.rollback(() => {
                        res.status(500).json({ error: 'Error creando pedido' });
                    });
                }
                
                const pedidoId = result.insertId;
                let itemsInsertados = 0;
                
                items.forEach((item, index) => {
                    connection.query(
                        `INSERT INTO items_pedido 
                        (pedido_id, pan_id, pan_nombre, cantidad, precio_unitario, subtotal) 
                        VALUES (?, ?, ?, ?, ?, ?)`,
                        [pedidoId, item.panId, item.panNombre, item.cantidad, 
                         item.precioUnitario, item.subtotal],
                        (err) => {
                            if (err) {
                                return connection.rollback(() => {
                                    res.status(500).json({ error: 'Error insertando items' });
                                });
                            }
                            
                            itemsInsertados++;
                            if (itemsInsertados === items.length) {
                                connection.commit(err => {
                                    if (err) {
                                        return connection.rollback(() => {
                                            res.status(500).json({ error: 'Error haciendo commit' });
                                        });
                                    }
                                    res.status(201).json({ 
                                        message: 'Pedido creado',
                                        id: pedidoId 
                                    });
                                });
                            }
                        }
                    );
                });
            }
        );
    });
});

// Actualizar estado del pedido
app.patch('/api/pedidos/:id/estado', verificarToken, (req, res) => {
    const id = req.params.id;
    const { estado } = req.body;
    
    connection.query(
        'UPDATE pedidos SET estado = ? WHERE id = ?',
        [estado, id],
        (err, result) => {
            if (err) return res.status(500).json({ error: err.message });
            if (result.affectedRows === 0) {
                return res.status(404).json({ error: 'Pedido no encontrado' });
            }
            res.json({ message: 'Estado actualizado' });
        }
    );
});

// ============================================
// ENDPOINTS PARA CAJA
// ============================================

// Obtener caja actual
app.get('/api/caja/actual', (req, res) => {
    connection.query(
        `SELECT * FROM caja WHERE estado = 'abierta' ORDER BY fecha_apertura DESC LIMIT 1`,
        (err, results) => {
            if (err) return res.status(500).json({ error: err.message });
            if (results.length === 0) return res.json(null);
            
            const caja = results[0];
            caja.monto_inicial = parseFloat(caja.monto_inicial);
            caja.monto_final = caja.monto_final ? parseFloat(caja.monto_final) : null;
            res.json(caja);
        }
    );
});

// Abrir caja
app.post('/api/caja/abrir', verificarToken, [
    body('monto_inicial').isNumeric()
], (req, res) => {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
        return res.status(400).json({ errors: errors.array() });
    }

    const { monto_inicial } = req.body;
    const usuarioId = req.usuarioId;

    console.log('📥 Petición para abrir caja - Usuario:', usuarioId, 'Monto:', monto_inicial);

    connection.query(
        'SELECT * FROM caja WHERE estado = "abierta"',
        (err, results) => {
            if (err) {
                console.error('Error verificando caja:', err);
                return res.status(500).json({ error: 'Error del servidor' });
            }
            
            if (results.length > 0) {
                console.log('❌ Ya hay una caja abierta');
                return res.status(400).json({ error: 'Ya hay una caja abierta' });
            }
            
            connection.query(
                'INSERT INTO caja (monto_inicial, estado, usuario_apertura, fecha_apertura) VALUES (?, "abierta", ?, NOW())',
                [monto_inicial, usuarioId],
                (err, result) => {
                    if (err) {
                        console.error('Error insertando caja:', err);
                        return res.status(500).json({ error: 'Error del servidor' });
                    }
                    
                    console.log('✅ Caja abierta con ID:', result.insertId);
                    
                    res.status(201).json({
                        id: result.insertId,
                        monto_inicial: parseFloat(monto_inicial),
                        estado: 'abierta',
                        fecha_apertura: new Date(),
                        usuario_apertura: usuarioId
                    });
                }
            );
        }
    );
});

// Cerrar caja
app.post('/api/caja/cerrar', verificarToken, (req, res) => {
    const usuarioId = req.usuarioId;
    
    connection.query(
        'SELECT * FROM caja WHERE estado = "abierta"',
        (err, results) => {
            if (err) return res.status(500).json({ error: err.message });
            if (results.length === 0) {
                return res.status(400).json({ error: 'No hay caja abierta' });
            }
            
            const cajaId = results[0].id;
            
            connection.query(
                'SELECT COALESCE(SUM(total), 0) as total_ventas, COUNT(*) as cantidad_ventas FROM ventas WHERE DATE(fecha) = CURDATE()',
                (err, ventasResults) => {
                    if (err) return res.status(500).json({ error: err.message });
                    
                    const totalVentas = parseFloat(ventasResults[0].total_ventas);
                    const cantidadVentas = ventasResults[0].cantidad_ventas;
                    const montoFinal = results[0].monto_inicial + totalVentas;
                    
                    connection.query(
                        'UPDATE caja SET estado = "cerrada", monto_final = ?, fecha_cierre = NOW(), usuario_cierre = ? WHERE id = ?',
                        [montoFinal, usuarioId, cajaId],
                        (err) => {
                            if (err) return res.status(500).json({ error: err.message });
                            
                            res.json({
                                message: 'Caja cerrada',
                                total_ventas: totalVentas,
                                cantidad_ventas: cantidadVentas,
                                monto_final: montoFinal
                            });
                        }
                    );
                }
            );
        }
    );
});

// ============================================
// ENDPOINTS PARA MOVIMIENTOS (HISTORIAL)
// ============================================
app.get('/api/movimientos', (req, res) => {
    const limite = req.query.limite || 50;
    connection.query(
        'SELECT * FROM movimientos ORDER BY fecha DESC LIMIT ?',
        [parseInt(limite)],
        (err, results) => {
            if (err) return res.status(500).json({ error: err.message });
            
            const movimientos = results.map(m => ({
                ...m,
                precio_unitario: parseFloat(m.precio_unitario),
                total: parseFloat(m.total)
            }));
            res.json(movimientos);
        }
    );
});

// ============================================
// ENDPOINTS PARA AJUSTAR STOCK
// ============================================
app.post('/api/panes/ajustar-stock', verificarToken, [
    body('id').isInt(),
    body('cantidad').isInt(),
    body('motivo').notEmpty()
], (req, res) => {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
        return res.status(400).json({ errors: errors.array() });
    }

    const { id, cantidad, motivo } = req.body;
    const usuario = req.usuarioNombre || 'Sistema';
    const usuarioId = req.usuarioId;

    connection.beginTransaction(err => {
        if (err) return res.status(500).json({ error: 'Error en transacción' });

        connection.query(
            'SELECT * FROM panes WHERE id = ?',
            [id],
            (err, results) => {
                if (err || results.length === 0) {
                    return connection.rollback(() => {
                        res.status(404).json({ error: 'Pan no encontrado' });
                    });
                }

                const pan = results[0];
                const nuevoStock = pan.stock + cantidad;
                
                if (nuevoStock < 0) {
                    return connection.rollback(() => {
                        res.status(400).json({ error: 'Stock no puede ser negativo' });
                    });
                }

                connection.query(
                    'UPDATE panes SET stock = ? WHERE id = ?',
                    [nuevoStock, id],
                    (err) => {
                        if (err) {
                            return connection.rollback(() => {
                                res.status(500).json({ error: err.message });
                            });
                        }

                        const tipo = cantidad > 0 ? 'ajuste' : 'baja';
                        const total = pan.precio * Math.abs(cantidad);
                        
                        connection.query(
                            `INSERT INTO movimientos 
                            (pan_id, pan_nombre, tipo, cantidad, precio_unitario, total, motivo, usuario_id, usuario_nombre) 
                            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)`,
                            [id, pan.nombre, tipo, cantidad, pan.precio, total, motivo, usuarioId, usuario],
                            (err) => {
                                if (err) {
                                    return connection.rollback(() => {
                                        res.status(500).json({ error: 'Error registrando movimiento' });
                                    });
                                }

                                connection.commit(err => {
                                    if (err) {
                                        return connection.rollback(() => {
                                            res.status(500).json({ error: err.message });
                                        });
                                    }

                                    res.json({ 
                                        message: cantidad > 0 ? 'Stock aumentado' : 'Stock disminuido',
                                        nuevoStock
                                    });
                                });
                            }
                        );
                    }
                );
            }
        );
    });
});

// ============================================
// INICIAR SERVIDOR
// ============================================
app.listen(port, () => {
    console.log(`🚀 Servidor PANADERÍA en http://localhost:${port}`);
    console.log(`📦 Endpoints disponibles:`);
    console.log(`   🔐 POST   /api/auth/login`);
    console.log(`   🔐 POST   /api/auth/register`);
    console.log(`   🔐 GET    /api/auth/usuarios`);
    console.log(`   🔐 PUT    /api/auth/usuarios/:id`);
    console.log(`   🔐 DELETE /api/auth/usuarios/:id`);
    console.log(`   🥖 GET    /api/panes`);
    console.log(`   🥖 POST   /api/panes`);
    console.log(`   🥖 PUT    /api/panes/:id`);
    console.log(`   🥖 DELETE /api/panes/:id`);
    console.log(`   💰 POST   /api/ventas`);
    console.log(`   💰 GET    /api/ventas/hoy`);
    console.log(`   📋 GET    /api/pedidos`);
    console.log(`   📋 GET    /api/pedidos/hoy`);
    console.log(`   📋 POST   /api/pedidos`);
    console.log(`   📋 PATCH  /api/pedidos/:id/estado`);
    console.log(`   💵 GET    /api/caja/actual`);
    console.log(`   💵 POST   /api/caja/abrir`);
    console.log(`   💵 POST   /api/caja/cerrar`);
    console.log(`   📊 GET    /api/movimientos`);
    console.log(`   ⚙️ POST   /api/panes/ajustar-stock`);
});