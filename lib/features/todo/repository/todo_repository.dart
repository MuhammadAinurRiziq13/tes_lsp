import 'package:intl/intl.dart';
import '../../../core/database/database_helper.dart';
import '../models/todo_model.dart';

class TodoRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<int> insertTodo(TodoModel todo) async {
    final db = await _dbHelper.database;
    return await db.insert('todos', todo.toMap());
  }

  Future<List<TodoModel>> getAllTodos() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'todos',
      orderBy: 'due_date ASC',
    );
    return List.generate(maps.length, (i) {
      return TodoModel.fromMap(maps[i]);
    });
  }

  Future<int> toggleDone(int id, bool isDone) async {
    final db = await _dbHelper.database;
    return await db.update(
      'todos',
      {'is_done': isDone ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<Map<String, int>> getSummary() async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery(
        'SELECT SUM(CASE WHEN is_done = 1 THEN 1 ELSE 0 END) as done, SUM(CASE WHEN is_done = 0 THEN 1 ELSE 0 END) as notDone FROM todos');
    if (result.isNotEmpty) {
      return {
        'done': (result.first['done'] ?? 0) as int,
        'notDone': (result.first['notDone'] ?? 0) as int,
      };
    }
    return {'done': 0, 'notDone': 0};
  }

  Future<Map<String, int>> getDonePerDay() async {
    final db = await _dbHelper.database;
    
    // Get last 7 days
    final DateTime now = DateTime.now();
    final Map<String, int> donePerDay = {};
    for (int i = 6; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final dateStr = DateFormat('yyyy-MM-dd').format(date);
      donePerDay[dateStr] = 0;
    }

    final String startDateStr = DateFormat('yyyy-MM-dd').format(now.subtract(const Duration(days: 6)));

    final result = await db.rawQuery('''
      SELECT substr(due_date, 1, 10) as date, COUNT(*) as count 
      FROM todos 
      WHERE is_done = 1 AND substr(due_date, 1, 10) >= ?
      GROUP BY substr(due_date, 1, 10)
    ''', [startDateStr]);

    for (var row in result) {
      final dateStr = row['date'] as String;
      if (donePerDay.containsKey(dateStr)) {
        donePerDay[dateStr] = (row['count'] as int?) ?? 0;
      }
    }

    return donePerDay;
  }
}
