import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../auth/application/auth_controller.dart';
import '../application/todo_controller.dart';
import '../domain/todo.dart';
import '../../../common/widgets/empty_state.dart';
import 'package:intl/intl.dart';

class TodoListScreen extends StatefulWidget {
  const TodoListScreen({super.key});

  @override
  State<TodoListScreen> createState() => _TodoListScreenState();
}

class _TodoListScreenState extends State<TodoListScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<TodoController>().loadTodos());
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _confirmDelete(BuildContext context, Todo todo) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Tugas'),
        content: Text('Yakin menghapus "${todo.title}"?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Batal')),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await context.read<TodoController>().deleteTodo(todo.id!);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tugas dihapus')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    final auth = context.read<AuthController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Tugas'),
        actions: [
          IconButton(
            tooltip: 'Logout',
            onPressed: () {
              auth.logout();
              context.go('/login');
            },
            icon: const Icon(Icons.logout),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(64),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextField(
              controller: _searchCtrl,
              onChanged: context.read<TodoController>().setQuery,
              decoration: const InputDecoration(
                hintText: 'Cari...',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: Consumer<TodoController>(
          builder: (context, c, _) {
            if (c.loading) {
              return const Center(child: CircularProgressIndicator());
            }
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Wrap(
                    spacing: 8,
                    children: [
                      FilterChip(
                        label: const Text('Semua'),
                        selected: c.filter == TodoFilter.all,
                        onSelected: (_) => c.setFilter(TodoFilter.all),
                      ),
                      FilterChip(
                        label: const Text('Selesai'),
                        selected: c.filter == TodoFilter.done,
                        onSelected: (_) => c.setFilter(TodoFilter.done),
                      ),
                      FilterChip(
                        label: const Text('Belum Selesai'),
                        selected: c.filter == TodoFilter.notDone,
                        onSelected: (_) => c.setFilter(TodoFilter.notDone),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: c.visibleTodos.isEmpty
                      ? const EmptyState(
                          title: 'Belum ada Daftar Tugas',
                          subtitle:
                              'Tekan tombol tambah untuk membuat tugas baru.',
                        )
                      : ListView.builder(
                          itemCount: c.visibleTodos.length,
                          itemBuilder: (context, index) {
                            final todo = c.visibleTodos[index];

                            final createdAt =
                                DateFormat("EEEE, dd MMM yyyy", "id_ID").format(
                                    DateTime.fromMillisecondsSinceEpoch(
                                        todo.createdAt));

                            Color priorityColor;
                            switch (todo.priority) {
                              case 3:
                                priorityColor = Colors.red;
                                break;
                              case 2:
                                priorityColor = Colors.orange;
                                break;
                              default:
                                priorityColor = Colors.green;
                            }

                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeOut,
                              margin: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                color: todo.isDone
                                    ? Colors.green.withOpacity(0.15)
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Colors.white,
                                    blurRadius: 6,
                                    offset: Offset(0, 3),
                                  )
                                ],
                                border: Border.all(
                                  color: todo.isDone
                                      ? Colors.green.withOpacity(0.1)
                                      : Colors.grey.shade100,
                                ),
                              ),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(12),
                                onTap: () => context.push('/todos/${todo.id}'),
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      Checkbox(
                                        value: todo.isDone,
                                        onChanged: (v) => c.toggleDone(todo),
                                        activeColor: Colors.green,
                                      ),

                                      const SizedBox(width: 8),
                                      // TEXT AREA
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            // PRIORITY BADGE + DATE
                                            Row(
                                              children: [
                                                // PRIORITY BADGE
                                                Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      horizontal: 10,
                                                      vertical: 4),
                                                  decoration: BoxDecoration(
                                                    color: priorityColor
                                                        .withOpacity(0.15),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            20),
                                                  ),
                                                  child: Text(
                                                    todo.priority == 3
                                                        ? "Prioritas Tinggi"
                                                        : todo.priority == 2
                                                            ? "Prioritas Sedang"
                                                            : "Prioritas Rendah",
                                                    style: TextStyle(
                                                      color: priorityColor,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                                ),

                                                const Spacer(),

                                                Text(
                                                  createdAt,
                                                  style: TextStyle(
                                                      fontSize: 12,
                                                      color:
                                                          Colors.grey.shade700),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 8),

                                            Text(
                                              todo.title,
                                              style: TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w600,
                                                decoration: todo.isDone
                                                    ? TextDecoration.lineThrough
                                                    : null,
                                              ),
                                            ),

                                            if (todo.description != null &&
                                                todo.description!.isNotEmpty)
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                    top: 4.0),
                                                child: Text(
                                                  todo.description!,
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    fontSize: 14,
                                                    color: Colors.grey.shade700,
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),

                                      // DELETE ICON
                                      IconButton(
                                        icon: const Icon(Icons.delete,
                                            color: Colors.red),
                                        onPressed: () =>
                                            _confirmDelete(context, todo),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/todos/new'),
        tooltip: 'Tambah',
        child: const Icon(Icons.add),
      ),
    );
  }
}
