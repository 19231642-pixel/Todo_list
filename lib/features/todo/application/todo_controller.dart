import 'package:flutter/foundation.dart';
import '../../../common/utils/notification_helper.dart';
import '../domain/todo.dart';
import '../infrastructure/todo_repository.dart';

enum TodoFilter { all, done, notDone }

/// ChangeNotifier yang mengelola list todo + filter + pencarian.
class TodoController extends ChangeNotifier {
  final TodoRepository _repo;
  TodoController(this._repo);

  final List<Todo> _todos = [];
  bool _loading = false;

  String _query = '';
  TodoFilter _filter = TodoFilter.all;

  List<Todo> get todos => List.unmodifiable(_todos);
  bool get loading => _loading;
  String get query => _query;
  TodoFilter get filter => _filter;

  List<Todo> get visibleTodos {
    Iterable<Todo> result = _todos;
    // filter
    switch (_filter) {
      case TodoFilter.done:
        result = result.where((t) => t.isDone);
        break;
      case TodoFilter.notDone:
        result = result.where((t) => !t.isDone);
        break;
      case TodoFilter.all:
        break;
    }
    // search in-memory
    final q = _query.trim().toLowerCase();
    if (q.isNotEmpty) {
      result = result.where((t) =>
          t.title.toLowerCase().contains(q) ||
          (t.description ?? '').toLowerCase().contains(q));
    }
    return result.toList(growable: false);
  }

  Future<void> loadTodos() async {
    _loading = true;
    notifyListeners();
    try {
      final items = await _repo.fetchAll();
      _todos
        ..clear()
        ..addAll(items);
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> addTodo(
    String title, {
    String? description,
    required int priority,
    int? reminderAt,
  }) async {
    final todo = await _repo.create(
      title: title,
      description: description,
      priority: priority,
      reminderAt: reminderAt,
    );

    if (reminderAt != null) {
      NotificationHelper.schedule(
        id: todo.id!,
        title: todo.title,
        date: DateTime.fromMillisecondsSinceEpoch(reminderAt),
      );
    }

    _todos.insert(0, todo);
    notifyListeners();
  }

  Future<void> updateTodo(Todo todo) async {
    final updated = await _repo.update(todo);
    final idx = _todos.indexWhere((t) => t.id == updated.id);
    if (idx >= 0) {
      _todos[idx] = updated;
      // jaga urutan (berdasar created_at desc), jadi tidak perlu resort
    }
    notifyListeners();
  }

  Future<void> deleteTodo(int id) async {
    await _repo.delete(id);
    _todos.removeWhere((t) => t.id == id);
    notifyListeners();
  }

  Future<void> toggleDone(Todo todo) async {
    final toggled = await _repo.toggleDone(todo);
    final idx = _todos.indexWhere((t) => t.id == toggled.id);
    if (idx >= 0) {
      _todos[idx] = toggled;
    }
    notifyListeners();
  }

  void setQuery(String value) {
    _query = value;
    notifyListeners();
  }

  void setFilter(TodoFilter value) {
    _filter = value;
    notifyListeners();
  }

  Future<Todo?> findById(int id) async {
    // gunakan cache dulu
    final existing = _todos.where((t) => t.id == id).cast<Todo?>().firstOrNull;
    return existing ?? await _repo.fetchById(id);
  }
}

extension<E> on Iterable<E> {
  E? get firstOrNull => isEmpty ? null : first;
}
