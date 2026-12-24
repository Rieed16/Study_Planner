import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/note_model.dart';
import '../state/study_state.dart';
import '../state/theme_state.dart';
import '../theme/app_colors.dart';
import '../widgets/app_drawer.dart';
import 'note_detail_page.dart';

/// Halaman daftar catatan kuliah dengan filter per mata kuliah.
class NotesPage extends StatelessWidget {
  const NotesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = StudyPalette.of(context);
    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(
        // Tampilkan tombol kembali jika halaman ini dibuka dari halaman lain.
        leading: Navigator.of(context).canPop() ? const BackButton() : null,
        title: const Text('Catatan Kuliah'),
      ),
      body: Consumer<StudyState>(
        builder: (context, studyState, _) {
          final courses = studyState.availableCourses;
          final notes = studyState.notes;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Filter Chip Mata Kuliah
              SizedBox(
                height: 56,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  itemCount: courses.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final course = courses[index];
                    final isSelected = studyState.selectedCourse == course;
                    return ChoiceChip(
                      label: Text(
                        course,
                        style: TextStyle(
                          color: isSelected
                              ? palette.cardText
                              : Theme.of(context).textTheme.bodyLarge?.color,
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                      selected: isSelected,
                      selectedColor: palette.chipSelected,
                      onSelected: (_) {
                        context.read<StudyState>().setCourseFilter(course);
                        context.read<ThemeState>().setLastCourse(course);
                      },
                    );
                  },
                ),
              ),

              // Daftar Catatan
              Expanded(
                child: notes.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            'Belum ada catatan untuk mata kuliah "${studyState.selectedCourse}".',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                        itemCount: notes.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final note = notes[index];
                          return _NoteCard(note: note);
                        },
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddNoteDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('Catatan'),
      ),
    );
  }

  Future<void> _showAddNoteDialog(BuildContext context) async {
    final titleController = TextEditingController();
    final contentController = TextEditingController();
    final courseController = TextEditingController(
      text: context.read<StudyState>().selectedCourse == 'Semua'
          ? ''
          : context.read<StudyState>().selectedCourse,
    );
    bool isImportant = false;
    final formKey = GlobalKey<FormState>();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Tambah Catatan Kuliah',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: titleController,
                        decoration: const InputDecoration(
                          labelText: 'Judul Catatan',
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Judul wajib diisi'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: courseController,
                        decoration: const InputDecoration(
                          labelText: 'Mata Kuliah',
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Mata kuliah wajib diisi'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: contentController,
                        maxLines: 4,
                        decoration: const InputDecoration(
                          labelText: 'Isi Catatan',
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Isi catatan wajib diisi'
                            : null,
                      ),
                      const SizedBox(height: 8),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Tandai sebagai catatan penting'),
                        value: isImportant,
                        onChanged: (val) =>
                            setModalState(() => isImportant = val),
                      ),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: () async {
                          if (!formKey.currentState!.validate()) return;
                          final newNote = NoteModel(
                            title: titleController.text.trim(),
                            content: contentController.text.trim(),
                            course: courseController.text.trim(),
                            isImportant: isImportant,
                          );
                          await context.read<StudyState>().addNote(newNote);
                          if (sheetContext.mounted) {
                            Navigator.of(sheetContext).pop();
                          }
                        },
                        child: const Text('Simpan Catatan'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _NoteCard extends StatelessWidget {
  const _NoteCard({required this.note});

  final NoteModel note;

  @override
  Widget build(BuildContext context) {
    final palette = StudyPalette.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => NoteDetailPage(note: note),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: palette.noteGradient,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: palette.cardBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: palette.chipSurface.withValues(alpha: 0.8),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      note.course,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: palette.cardText,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                if (note.isImportant) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: palette.urgentCard,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.star_rounded,
                          size: 14,
                          color: palette.warning,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Penting',
                          style: TextStyle(
                            color: palette.cardText,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 10),
            Text(
              note.title,
              style: TextStyle(
                color: palette.cardText,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              note.content,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: palette.cardMutedText,
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}