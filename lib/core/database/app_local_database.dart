import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

/// Direct SQLite local database service (offline-first sync store).
class AppLocalDatabase {
  AppLocalDatabase._();

  static final AppLocalDatabase instance = AppLocalDatabase._();

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dir = await getApplicationDocumentsDirectory();
    final path = '${dir.path}/lokara_local.sqlite';
    final db = sqlite3.open(path);

    db.execute('''
      CREATE TABLE IF NOT EXISTS local_products (
        remote_id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        slug TEXT NOT NULL,
        description TEXT,
        store_id TEXT,
        image_url TEXT,
        fetched_at TEXT NOT NULL
      );
    ''');

    db.execute('''
      CREATE TABLE IF NOT EXISTS local_cart_items (
        remote_variant_id TEXT NOT NULL,
        remote_store_id TEXT NOT NULL,
        quantity INTEGER NOT NULL,
        variant_name TEXT NOT NULL,
        unit_price INTEGER NOT NULL,
        cached_at TEXT NOT NULL,
        PRIMARY KEY (remote_variant_id, remote_store_id)
      );
    ''');

    db.execute('''
      CREATE TABLE IF NOT EXISTS local_pending_operations (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        operation_type TEXT NOT NULL,
        payload TEXT NOT NULL,
        created_at TEXT NOT NULL,
        retry_count INTEGER DEFAULT 0
      );
    ''');

    return db;
  }

  Future<void> upsertProduct({
    required String remoteId,
    required String name,
    required String slug,
    String? description,
    String? storeId,
    String? imageUrl,
  }) async {
    final db = await database;
    final stmt = db.prepare('''
      INSERT OR REPLACE INTO local_products
      (remote_id, name, slug, description, store_id, image_url, fetched_at)
      VALUES (?, ?, ?, ?, ?, ?, ?);
    ''');
    stmt.execute([
      remoteId,
      name,
      slug,
      description,
      storeId,
      imageUrl,
      DateTime.now().toIso8601String(),
    ]);
    stmt.dispose();
  }

  Future<void> upsertCartItem({
    required String remoteVariantId,
    required String remoteStoreId,
    required int quantity,
    required String variantName,
    required int unitPrice,
  }) async {
    final db = await database;
    final stmt = db.prepare('''
      INSERT OR REPLACE INTO local_cart_items
      (remote_variant_id, remote_store_id, quantity, variant_name, unit_price, cached_at)
      VALUES (?, ?, ?, ?, ?, ?);
    ''');
    stmt.execute([
      remoteVariantId,
      remoteStoreId,
      quantity,
      variantName,
      unitPrice,
      DateTime.now().toIso8601String(),
    ]);
    stmt.dispose();
  }

  Future<void> enqueueOperation(String type, String payload) async {
    final db = await database;
    final stmt = db.prepare('''
      INSERT INTO local_pending_operations (operation_type, payload, created_at)
      VALUES (?, ?, ?);
    ''');
    stmt.execute([type, payload, DateTime.now().toIso8601String()]);
    stmt.dispose();
  }
}
