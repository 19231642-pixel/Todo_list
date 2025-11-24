import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../application/todo_controller.dart';
import '../domain/todo.dart';

class TodoDetailScreen extends StatelessWidget {
  final int id;

  const TodoDetailScreen({super.key, required this.id});

  Color _priorityColor(int p) {
    switch (p) {
      case 3:
        return Colors.red;
      case 2:
        return Colors.orange;
      default:
        return Colors.green;
    }
  }

  String _priorityLabel(int p) {
    switch (p) {
      case 3:
        return "Prioritas Tinggi";
      case 2:
        return "Prioritas Sedang";
      default:
        return "Prioritas Rendah";
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<TodoController>();

    // SAFE FIND (tidak akan error)
    final list = c.todos.where((e) => e.id == id);
    Todo? todo = list.isNotEmpty ? list.first : null;

    // Jika todo sudah dihapus
    if (todo == null) {
      return Scaffold(
        appBar: AppBar(title: const Text("Detail Tugas")),
        body: const Center(
          child: Text(
            "Tugas sudah tidak tersedia.",
            style: TextStyle(fontSize: 16),
          ),
        ),
      );
    }
    final createdAt = DateFormat("EEEE, dd MMM yyyy", "id_ID")
        .format(DateTime.fromMillisecondsSinceEpoch(todo.createdAt));

    return Scaffold(
      appBar: AppBar(
        title: const Text("Detail Tugas"),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: "Edit",
            onPressed: () => context.push("/todos/$id/edit"),
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            tooltip: "Hapus",
            onPressed: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text("Hapus Tugas"),
                  content: Text("Yakin ingin menghapus \"${todo.title}\"?"),
                  actions: [
                    TextButton(
                        child: const Text("Batal"),
                        onPressed: () => Navigator.pop(context, false)),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.red,
                      ),
                      child: const Text("Hapus"),
                      onPressed: () => Navigator.pop(context, true),
                    )
                  ],
                ),
              );

              if (ok == true) {
                await c.deleteTodo(id);
                if (context.mounted) context.pop();
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // STATUS CARD
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: todo.isDone
                    ? Colors.green.withOpacity(0.15)
                    : Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Checkbox(
                    value: todo.isDone,
                    onChanged: (v) => c.toggleDone(todo),
                    activeColor: Colors.green,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    todo.isDone ? "Selesai" : "Belum Selesai",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: todo.isDone ? Colors.green : Colors.blue,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  )
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // PRIORITY
                  Row(
                    children: [
                      Icon(Icons.flag, color: _priorityColor(todo.priority)),
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color:
                              _priorityColor(todo.priority).withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          _priorityLabel(todo.priority),
                          style: TextStyle(
                            color: _priorityColor(todo.priority),
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // CREATED DATE
                  Row(
                    children: [
                      const Icon(Icons.calendar_today, size: 20),
                      const SizedBox(width: 12),
                      Text(
                        "Dibuat pada: $createdAt",
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade800,
                        ),
                      ),
                    ],
                  ),

                  if (todo.reminderAt != null) ...[
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.alarm,
                            size: 22, color: Colors.deepPurple),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            "Pengingat:\n${DateFormat('EEEE, dd MMM yyyy • HH:mm', 'id_ID').format(
                              DateTime.fromMillisecondsSinceEpoch(
                                  todo.reminderAt!),
                            )}",
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.deepPurple,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ]
                ],
              ),
            ),
            const SizedBox(height: 24),

            // TITLE
            Text(
              todo.title,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            if (todo.description != null && todo.description!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  todo.description!,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey.shade700,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
