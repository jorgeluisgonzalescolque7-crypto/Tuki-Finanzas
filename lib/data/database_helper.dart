import 'dart:async';
// lib/data/database_helper.dart

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/movimiento.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  // Un único emisor durante la vida del singleton de SQLite.
  final _cambios = StreamController<void>.broadcast();
  Stream<void> get cambios => _cambios.stream;

  Future<int> _notificar(Future<int> escritura) async {
    final filas = await escritura;
    if (filas > 0) _cambios.add(null);
    return filas;
  }

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final path = join(await getDatabasesPath(), 'tuki.db');
    
    // Aquí creamos las 5 tablas que definimos
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        // Tabla 1: Cuentas
        await db.execute('''
          CREATE TABLE cuentas(
            id TEXT PRIMARY KEY,
            nombre TEXT,
            saldo REAL,
            estadoSync TEXT,
            fechaActualizacion TEXT
          )
        ''');

        // Tabla 2: Movimientos
        await db.execute('''
          CREATE TABLE movimientos(
            id TEXT PRIMARY KEY,
            descripcion TEXT,
            monto REAL,
            tipo TEXT,
            cuentaId TEXT,
            estadoSync TEXT,
            fechaActualizacion TEXT
          )
        ''');

        // Tabla 3: Categorias
        await db.execute('''
          CREATE TABLE categorias(
            id TEXT PRIMARY KEY,
            nombre TEXT,
            tipo TEXT,
            estadoSync TEXT,
            fechaActualizacion TEXT
          )
        ''');

        // Tabla 4: SyncQueue (Cola offline)
        await db.execute('''
          CREATE TABLE sync_queue(
            id TEXT PRIMARY KEY,
            tablaAfectada TEXT,
            accion TEXT,
            payload TEXT,
            fechaCreacion TEXT
          )
        ''');

        // Tabla 5: Flashcards (Active Recall)
        await db.execute('''
          CREATE TABLE flashcards(
            id TEXT PRIMARY KEY,
            pregunta TEXT,
            respuesta TEXT
          )
        ''');
      },
    );
  }

  // ---------------- OPERACIONES CRUD ----------------

  // CREATE: Insertar un movimiento
  Future<int> insertarMovimiento(Movimiento movimiento) async {
    final db = await database;
    return _notificar(db.insert('movimientos', movimiento.toMap()));
  }

  // READ: Leer todos los movimientos
  Future<List<Movimiento>> obtenerMovimientos() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('movimientos');
    
    return List.generate(maps.length, (i) {
      return Movimiento.fromMap(maps[i]);
    });
  }

  // UPDATE: Actualizar un movimiento
  Future<int> actualizarMovimiento(Movimiento movimiento) async {
    final db = await database;
    return _notificar(db.update(
      'movimientos',
      movimiento.toMap(),
      where: 'id = ?',
      whereArgs: [movimiento.id],
    ));
  }

  // DELETE: Eliminar un movimiento
  Future<int> eliminarMovimiento(String id) async {
    final db = await database;
    return _notificar(db.delete(
      'movimientos',
      where: 'id = ?',
      whereArgs: [id],
    ));
  }

    // Método simulado para actualizar el estado a SINCRONIZADO
  Future<int> sincronizarTodo() async {
    final db = await database;
    return _notificar(db.update(
      'movimientos',
      {'estadoSync': 'SINCRONIZADO'},
      where: 'estadoSync = ?',
      whereArgs: ['PENDIENTE'],
    ));
  }
}