import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../common/utils/validator.dart';
import '../../../common/widgets/primary_button.dart';
import '../application/todo_controller.dart';
import '../domain/todo.dart';

class TodoFormScreen extends StatefulWidget {
  final int? todoId; // null = mode tambah, non-null = mode edit

  const TodoFormScreen({super.key, this.todoId});

  @override
  State<TodoFormScreen> createState() => _TodoFormScreenState();
}

class _TodoFormScreenState extends State<TodoFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  bool _loading = false;

  Todo? _editing;

  int _priority = 2; // default: sedang
  DateTime? _reminderTime; // null jika tidak pakai reminder

  @override
  void initState() {
    super.initState();

    if (widget.todoId != null) {
      Future.microtask(() async {
        final c = context.read<TodoController>();
        final data = await c.findById(widget.todoId!);

        if (mounted && data != null) {
          setState(() {
            _editing = data;
            _titleCtrl.text = data.title;
            _descCtrl.text = data.description ?? '';
            _priority = data.priority;
            _reminderTime = data.reminderAt == null
                ? null
                : DateTime.fromMillisecondsSinceEpoch(data.reminderAt!);
          });
        }
      });
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickReminder() async {
    final now = DateTime.now();

    final date = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: DateTime(now.year + 5),
    );

    if (date == null) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (time == null) return;

    setState(() {
      _reminderTime = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  Future<void> _onSave() async {
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid) return;

    // 🔥 Validasi waktu reminder
    if (_reminderTime != null && _reminderTime!.isBefore(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Waktu pengingat harus di masa depan.")),
      );
      return;
    }

    setState(() => _loading = true);
    final c = context.read<TodoController>();

    try {
      if (_editing == null) {
        await c.addTodo(
          _titleCtrl.text.trim(),
          description:
              _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
          priority: _priority,
          reminderAt: _reminderTime?.millisecondsSinceEpoch,
        );
      } else {
        final updated = _editing!.copyWith(
          title: _titleCtrl.text.trim(),
          description:
              _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
          priority: _priority,
          reminderAt: _reminderTime?.millisecondsSinceEpoch,
        );

        await c.updateTodo(updated);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                _editing == null ? 'Tugas ditambahkan' : 'Tugas diperbarui'),
          ),
        );
        context.pop();
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.todoId != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? "Edit Tugas" : "Tambah Tugas"),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // CARD FORM CONTAINER
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // TITLE FIELD
                      TextFormField(
                        controller: _titleCtrl,
                        decoration: InputDecoration(
                          label: const Text("Judul *"),
                          prefixIcon: const Icon(Icons.edit_note),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        validator: compose([
                          (v) => requiredField(v, fieldName: 'Judul'),
                          (v) => minLength(v, 3, fieldName: 'Judul'),
                        ]),
                      ),

                      const SizedBox(height: 16),

                      // DESCRIPTION
                      TextFormField(
                        controller: _descCtrl,
                        decoration: InputDecoration(
                          label: const Text("Deskripsi (opsional)"),
                          prefixIcon: const Icon(Icons.notes),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        maxLines: 5,
                        minLines: 3,
                      ),

                      const SizedBox(height: 20),

                      // PRIORITY DROPDOWN
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: DropdownButtonFormField<int>(
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            labelText: "Prioritas",
                          ),
                          value: _priority,
                          items: const [
                            DropdownMenuItem(value: 1, child: Text("Rendah")),
                            DropdownMenuItem(value: 2, child: Text("Sedang")),
                            DropdownMenuItem(value: 3, child: Text("Tinggi")),
                          ],
                          onChanged: (v) => setState(() => _priority = v ?? 2),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // REMINDER BUTTON
                      InkWell(
                        onTap: _pickReminder,
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.blue.shade200),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.alarm, color: Colors.blue.shade700),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  _reminderTime == null
                                      ? "Set Pengingat"
                                      : "Pengingat: ${DateFormat("EEEE, dd MMM yyyy", "id_ID").format(_reminderTime!)} ",
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.blue.shade900,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                // SAVE BUTTON
                SizedBox(
                  width: double.infinity,
                  child: PrimaryButton(
                    label: 'Simpan',
                    loading: _loading,
                    onPressed: _onSave,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
