import 'package:hive_flutter/hive_flutter.dart';
import '../domain/todo.dart';

class TodoDB {
  TodoDB._();
  static final TodoDB instance = TodoDB._();

  static const _boxName = 'todos';

  Box<Todo>? _box;

  Future<Box<Todo>> get database async {
    if (_box != null && _box!.isOpen) return _box!;
    _box = await _open();
    return _box!;
  }

  Future<Box<Todo>> _open() async {
    if (!Hive.isBoxOpen(_boxName)) {
      return await Hive.openBox<Todo>(_boxName);
    }
    return Hive.box<Todo>(_boxName);
  }

  int _generateId(Box<Todo> box) {
    if (box.isEmpty) return 1;
    
    int maxId = 0;
    for (var todo in box.values) {
      if (todo.id != null && todo.id! > maxId) {
        maxId = todo.id!;
      }
    }
    return maxId + 1;
  }

  Future<int> getNextId() async {
    final box = await database;
    return _generateId(box);
  }
}