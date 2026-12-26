import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/task_model.dart';
import '../state/study_state.dart';
import '../theme/app_colors.dart';

/// Halaman form tambah tugas dengan operasi POST ke REST API & simpan lokal SQLite.
class CreateTaskPage extends StatefulWidget {
  const CreateTaskPage({super.key});

  @override
  State<CreateTaskPage> createState() => _CreateTaskPageState();
}

class _CreateTaskPageState extends State<CreateTaskPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  DateTime _selectedDueDate = DateTime.now().add(const Duration(days: 2));
  TimeOfDay _selectedDueTime = const TimeOfDay(hour: 23, minute: 59);
  bool _isSubmitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDueDate,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 2),
    );
    if (picked != null) {
      setState(() => _selectedDueDate = picked);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedDueTime,
    );
    if (picked != null) {
      setState(() => _selectedDueTime = picked);
    }
  }

  Future<void> _submitTask() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);

    final newTask = TaskModel(
      title: _titleController.text.trim(),
      dueDate: DateTime(
        _selectedDueDate.year,
        _selectedDueDate.month,
        _selectedDueDate.day,
        _selectedDueTime.hour,
        _selectedDueTime.minute,
      ),
      isDone: false,
    );

    final synced = await context.read<StudyState>().createTask(newTask);

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          synced
              ? 'Tugas berhasil dikirim ke server & disimpan lokal.'
              : 'Mode Offline: Tugas disimpan secara lokal di SQLite.',
        ),
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final palette = StudyPalette.of(context);
    final dateText =
        DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(_selectedDueDate);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Tugas Baru'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: palette.taskCard,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: palette.cardBorder),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: palette.cardText),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Tugas baru akan dikirim ke REST API (/todos) dan otomatis disimpan ke SQLite.',
                      style: TextStyle(color: palette.cardText, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              key: const Key('task_title_field'),
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Judul Tugas',
                hintText: 'Contoh: Laporan Praktikum State Management',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Judul tugas tidak boleh kosong';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            InkWell(
              key: const Key('task_date_picker'),
              borderRadius: BorderRadius.circular(12),
              onTap: _pickDate,
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Tanggal Tenggat',
                  suffixIcon: Icon(Icons.calendar_month_rounded),
                ),
                child: Text(dateText),
              ),
            ),
            const SizedBox(height: 16),
            InkWell(
              key: const Key('task_time_picker'),
              borderRadius: BorderRadius.circular(12),
              onTap: _pickTime,
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Jam Tenggat',
                  suffixIcon: Icon(Icons.access_time_rounded),
                ),
                child: Text(_selectedDueTime.format(context)),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              key: const Key('task_submit_button'),
              onPressed: _isSubmitting ? null : _submitTask,
              icon: _isSubmitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.send_rounded),
              label: Text(_isSubmitting ? 'Menyimpan...' : 'Simpan Tugas'),
            ),
          ],
        ),
      ),
    );
  }
}
