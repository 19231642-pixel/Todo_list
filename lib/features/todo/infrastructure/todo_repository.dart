import '../domain/todo.dart';
import '../domain/todo_failure.dart';
import 'todo_dao.dart';

/// Repository: abstraksi domain-friendly di atas DAO.
class TodoRepository {
  final TodoDao _dao;
  TodoRepository(this._dao);

  Future<List<Todo>> fetchAll() async {
    final rows = await _dao.getAll();
    return rows.map(Todo.fromMap).toList();
  }

  Future<Todo?> fetchById(int id) async {
    final row = await _dao.getById(id);
    return row == null ? null : Todo.fromMap(row);
  }

  Future<Todo> create({
    required String title,
    String? description,
    required int priority,
    int? reminderAt,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;

    final todo = Todo(
      title: title,
      description: description,
      isDone: false,
      createdAt: now,
      updatedAt: now,
      priority: priority,
      reminderAt: reminderAt,
    );

    final id = await _dao.insert(todo.toMap());
    return todo.copyWith(id: id);
  }

  Future<Todo> update(Todo todo) async {
    if (todo.id == null) throw TodoFailure('ID tidak boleh null untuk update');
    final updated =
        todo.copyWith(updatedAt: DateTime.now().millisecondsSinceEpoch);
    await _dao.update(updated.id!, updated.toMap());
    return updated;
  }

  Future<void> delete(int id) async {
    await _dao.delete(id);
  }

  Future<Todo> toggleDone(Todo todo) async {
    if (todo.id == null) throw TodoFailure('ID tidak boleh null untuk toggle');
    final toggled = todo.copyWith(
      isDone: !todo.isDone,
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    );
    await _dao.update(toggled.id!, toggled.toMap());
    return toggled;
  }
}
