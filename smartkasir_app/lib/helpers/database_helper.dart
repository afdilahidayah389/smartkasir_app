import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import '../models/product.dart';

class DatabaseHelper {
  // 1. Singleton Pattern
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  // 2. Getter Database Asinkron
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('smartkasir.db');
    return _database!;
  }

  // 3. Inisialisasi Database (Dual Platform Web & Desktop/Android)
  Future<Database> _initDB(String filePath) async {
    if (kIsWeb) {
      databaseFactory = databaseFactoryFfiWeb;
      return await openDatabase(
        filePath,
        version: 1,
        onCreate: _createDB,
      );
    }
    
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  // 4. Pembuatan Tabel & Data Awal (Seeding)
  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        price REAL NOT NULL,
        stock INTEGER NOT NULL
      )
    ''');

    // Data seeding awal agar tabel tidak kosong saat pertama dibuka
    await db.insert('products', {'name': 'Kopi Susu Gula Aren', 'price': 18000, 'stock': 24});
    await db.insert('products', {'name': 'Roti Bakar Cokelat Keju', 'price': 15000, 'stock': 5});
    await db.insert('products', {'name': 'Matcha Latte Ice', 'price': 22000, 'stock': 10});
  }

  // 5. Create: Menambahkan Produk Baru
  Future<int> insertProduct(Product product) async {
    final db = await instance.database;
    return await db.insert(
      'products',
      product.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // 6. Read: Mengambil Seluruh Produk
  Future<List<Product>> getProducts() async {
    final db = await instance.database;
    final result = await db.query('products', orderBy: 'id DESC');
    return result.map((json) => Product.fromMap(json)).toList();
  }

  // 7. Search: Pencarian Produk dengan SQL LIKE (Mendukung Dashboard)
  Future<List<Product>> searchProducts(String keyword) async {
    final db = await instance.database;
    final result = await db.query(
      'products',
      where: 'name LIKE ?',
      whereArgs: ['%$keyword%'],
      orderBy: 'id DESC',
    );
    return result.map((json) => Product.fromMap(json)).toList();
  }

  // 8. Update: Memperbarui Data Produk (Mendukung Form Edit)
  Future<int> updateProduct(Product product) async {
    final db = await instance.database;
    return await db.update(
      'products',
      product.toMap(),
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  // 9. Delete: Menghapus Produk Berdasarkan ID
  Future<int> deleteProduct(int id) async {
    final db = await instance.database;
    return await db.delete(
      'products',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}