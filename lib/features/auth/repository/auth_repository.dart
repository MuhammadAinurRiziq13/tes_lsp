import '../../../core/database/database_helper.dart';

class AuthRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<bool> login(String username, String password) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> result = await db.query(
      'users',
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
      limit: 1,
    );
    return result.isNotEmpty;
  }

  Future<bool> changePassword(String currentPassword, String newPassword) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> users = await db.query('users', limit: 1);
    if (users.isEmpty) return false;

    final user = users.first;
    if (user['password'] == currentPassword) {
      await db.update(
        'users',
        {'password': newPassword},
        where: 'id = ?',
        whereArgs: [user['id']],
      );
      return true;
    }
    return false;
  }

  Future<String> getUsername() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> users = await db.query('users', limit: 1);
    if (users.isNotEmpty) {
      return users.first['username'] as String;
    }
    return 'User';
  }
}
