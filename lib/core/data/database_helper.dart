import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import '../constants/app_constants.dart';
import '../utils/formatters.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, AppConstants.databaseName);

    return await openDatabase(
      path,
      version: AppConstants.databaseVersion,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        date TEXT NOT NULL,
        total_amount REAL NOT NULL,
        tax_amount REAL NOT NULL DEFAULT 0,
        service_charge_amount REAL NOT NULL DEFAULT 0,
        category TEXT NOT NULL DEFAULT 'Lainnya',
        receipt_image_path TEXT,
        created_at TEXT NOT NULL DEFAULT (datetime('now')),
        updated_at TEXT NOT NULL DEFAULT (datetime('now'))
      )
    ''');

    await db.execute('''
      CREATE TABLE transaction_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        transaction_id INTEGER NOT NULL,
        item_name TEXT NOT NULL,
        price REAL NOT NULL,
        quantity INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL DEFAULT (datetime('now')),
        FOREIGN KEY (transaction_id) REFERENCES transactions (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE participants (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        transaction_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        phone_number TEXT,
        avatar_color TEXT,
        total_owed REAL NOT NULL DEFAULT 0,
        is_paid INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL DEFAULT (datetime('now')),
        FOREIGN KEY (transaction_id) REFERENCES transactions (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE item_splits (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        item_id INTEGER NOT NULL,
        participant_id INTEGER NOT NULL,
        share_percentage REAL NOT NULL DEFAULT 100,
        created_at TEXT NOT NULL DEFAULT (datetime('now')),
        FOREIGN KEY (item_id) REFERENCES transaction_items (id) ON DELETE CASCADE,
        FOREIGN KEY (participant_id) REFERENCES participants (id) ON DELETE CASCADE,
        UNIQUE(item_id, participant_id)
      )
    ''');

    await db.execute('''
      CREATE TABLE friends (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        phone_number TEXT,
        avatar_color TEXT NOT NULL,
        created_at TEXT NOT NULL DEFAULT (datetime('now')),
        updated_at TEXT NOT NULL DEFAULT (datetime('now'))
      )
    ''');

    await db.execute('''
      CREATE INDEX idx_transactions_date ON transactions(date)
    ''');
    await db.execute('''
      CREATE INDEX idx_transaction_items_transaction_id ON transaction_items(transaction_id)
    ''');
    await db.execute('''
      CREATE INDEX idx_participants_transaction_id ON participants(transaction_id)
    ''');
    await db.execute('''
      CREATE INDEX idx_item_splits_item_id ON item_splits(item_id)
    ''');
    await db.execute('''
      CREATE INDEX idx_item_splits_participant_id ON item_splits(participant_id)
    ''');
  }

  Future<int> insertTransaction(Map<String, dynamic> transaction) async {
    final db = await database;
    return await db.insert('transactions', transaction);
  }

  Future<List<Map<String, dynamic>>> getAllTransactions({
    String? category,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final db = await database;
    String where = '';
    List<dynamic> whereArgs = [];

    if (category != null) {
      where += 'category = ?';
      whereArgs.add(category);
    }
    if (startDate != null) {
      if (where.isNotEmpty) where += ' AND ';
      where += 'date >= ?';
      whereArgs.add(DateFormatter.isoDate(startDate));
    }
    if (endDate != null) {
      if (where.isNotEmpty) where += ' AND ';
      where += 'date <= ?';
      whereArgs.add(DateFormatter.isoDate(endDate));
    }

    return await db.query(
      'transactions',
      where: where.isEmpty ? null : where,
      whereArgs: whereArgs.isEmpty ? null : whereArgs,
      orderBy: 'date DESC, created_at DESC',
    );
  }

  Future<Map<String, dynamic>?> getTransactionById(int id) async {
    final db = await database;
    final result = await db.query(
      'transactions',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return result.isNotEmpty ? result.first : null;
  }

  Future<int> updateTransaction(int id, Map<String, dynamic> transaction) async {
    final db = await database;
    transaction['updated_at'] = DateTime.now().toIso8601String();
    return await db.update(
      'transactions',
      transaction,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteTransaction(int id) async {
    final db = await database;
    return await db.delete(
      'transactions',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> insertTransactionItem(Map<String, dynamic> item) async {
    final db = await database;
    return await db.insert('transaction_items', item);
  }

  Future<List<Map<String, dynamic>>> getTransactionItems(int transactionId) async {
    final db = await database;
    return await db.query(
      'transaction_items',
      where: 'transaction_id = ?',
      whereArgs: [transactionId],
      orderBy: 'id ASC',
    );
  }

  Future<int> updateTransactionItem(int id, Map<String, dynamic> item) async {
    final db = await database;
    return await db.update(
      'transaction_items',
      item,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteTransactionItem(int id) async {
    final db = await database;
    return await db.delete(
      'transaction_items',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteTransactionItemsByTransactionId(int transactionId) async {
    final db = await database;
    await db.delete(
      'transaction_items',
      where: 'transaction_id = ?',
      whereArgs: [transactionId],
    );
  }

  Future<int> insertParticipant(Map<String, dynamic> participant) async {
    final db = await database;
    return await db.insert('participants', participant);
  }

  Future<List<Map<String, dynamic>>> getParticipants(int transactionId) async {
    final db = await database;
    return await db.query(
      'participants',
      where: 'transaction_id = ?',
      whereArgs: [transactionId],
      orderBy: 'id ASC',
    );
  }

  Future<int> updateParticipant(int id, Map<String, dynamic> participant) async {
    final db = await database;
    return await db.update(
      'participants',
      participant,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteParticipant(int id) async {
    final db = await database;
    return await db.delete(
      'participants',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteParticipantsByTransactionId(int transactionId) async {
    final db = await database;
    await db.delete(
      'participants',
      where: 'transaction_id = ?',
      whereArgs: [transactionId],
    );
  }

  Future<int> insertItemSplit(Map<String, dynamic> split) async {
    final db = await database;
    return await db.insert('item_splits', split);
  }

  Future<List<Map<String, dynamic>>> getItemSplits(int itemId) async {
    final db = await database;
    return await db.query(
      'item_splits',
      where: 'item_id = ?',
      whereArgs: [itemId],
    );
  }

  Future<List<Map<String, dynamic>>> getItemSplitsByParticipant(int participantId) async {
    final db = await database;
    return await db.query(
      'item_splits',
      where: 'participant_id = ?',
      whereArgs: [participantId],
    );
  }

  Future<int> deleteItemSplit(int id) async {
    final db = await database;
    return await db.delete(
      'item_splits',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteItemSplitsByItemId(int itemId) async {
    final db = await database;
    await db.delete(
      'item_splits',
      where: 'item_id = ?',
      whereArgs: [itemId],
    );
  }

  Future<int> insertFriend(Map<String, dynamic> friend) async {
    final db = await database;
    return await db.insert('friends', friend);
  }

  Future<List<Map<String, dynamic>>> getAllFriends() async {
    final db = await database;
    return await db.query('friends', orderBy: 'name ASC');
  }

  Future<Map<String, dynamic>?> getFriendById(int id) async {
    final db = await database;
    final result = await db.query(
      'friends',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return result.isNotEmpty ? result.first : null;
  }

  Future<int> updateFriend(int id, Map<String, dynamic> friend) async {
    final db = await database;
    friend['updated_at'] = DateTime.now().toIso8601String();
    return await db.update(
      'friends',
      friend,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteFriend(int id) async {
    final db = await database;
    return await db.delete(
      'friends',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<Map<String, dynamic>> getMonthlyStats(int year, int month) async {
    final db = await database;
    final startDate = DateTime(year, month, 1);
    final endDate = DateTime(year, month + 1, 0, 23, 59, 59);

    final result = await db.rawQuery('''
      SELECT 
        COALESCE(SUM(total_amount), 0) as total_expense,
        COUNT(*) as transaction_count,
        category
      FROM transactions
      WHERE date >= ? AND date <= ?
      GROUP BY category
    ''', [DateFormatter.isoDate(startDate), DateFormatter.isoDate(endDate)]);

    double total = 0;
    int count = 0;
    final Map<String, double> byCategory = {};

    for (final row in result) {
      final amount = (row['total_amount'] as num).toDouble();
      final cat = row['category'] as String? ?? 'Lainnya';
      total += amount;
      count += (row['transaction_count'] as num).toInt();
      byCategory[cat] = (byCategory[cat] ?? 0) + amount;
    }

    return {
      'total_expense': total,
      'transaction_count': count,
      'by_category': byCategory,
    };
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }
}