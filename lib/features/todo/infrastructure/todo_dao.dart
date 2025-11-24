import '../domain/todo.dart';
import 'todo_db.dart';

class TodoDao {
  final TodoDB _db;
  TodoDao(this._db);

  Future<int> insert(Map<String, Object?> data) async {
    final box = await _db.database;
    final id = await _db.getNextId();
    final todo = Todo.fromMap({...data, 'id': id});
    await box.put(id, todo);
    return id;
  }

  Future<int> update(int id, Map<String, Object?> data) async {
    final box = await _db.database;
    if (!box.containsKey(id)) return 0;
    
    final todo = Todo.fromMap({...data, 'id': id});
    await box.put(id, todo);
    return 1;
  }

  Future<int> delete(int id) async {
    final box = await _db.database;
    if (!box.containsKey(id)) return 0;
    
    await box.delete(id);
    return 1;
  }

  Future<List<Map<String, Object?>>> getAll() async {
    final box = await _db.database;
    final todos = box.values.toList();
    todos.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return todos.map((todo) => todo.toMap()).toList();
  }

  Future<Map<String, Object?>?> getById(int id) async {
    final box = await _db.database;
    final todo = box.get(id);
    return todo?.toMap();
  }
}