import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/note_model.dart';
import '../services/note_service.dart';
import '../state/account_state.dart';
import '../state/study_state.dart';
import '../state/theme_state.dart';
import '../theme/app_colors.dart';
import '../widgets/app_drawer.dart';
import 'note_detail_page.dart';

/// Halaman daftar catatan kuliah dengan sinkronisasi realtime Cloud Firestore
/// (StreamBuilder) dan fallback offline SQLite.
class NotesPage extends StatefulWidget {
  const NotesPage({super.key});

  @override
  State<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  final NoteService _noteService = NoteService();

  @override
  Widget build(BuildContext context) {
    final palette = StudyPalette.of(context);
    final uid = context.select<AccountState, String?>((s) => s.uid);
    final studyState = context.watch<StudyState>();

    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(
        leading: Navigator.of(context).canPop() ? const BackButton() : null,
        title: const Text('Catatan Kuliah'),
      ),
      body: uid != null
          ? StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: _noteService.notesStream(uid),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting &&
                    !snapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                // Fallback offline-first ke SQLite jika stream Firestore bermasalah.
                if (snapshot.hasError) {
                  return _buildNotesBody(
                    context: context,
                    palette: palette,
                    studyState: studyState,
                    entries: [
                      for (final n in studyState.notes) (note: n, docId: null),
                    ],
                    courses: studyState.availableCourses,
                    statusBanner:
                        'Offline — Menampilkan catatan tersimpan secara lokal.',
                  );
                }

                final docs = snapshot.data?.docs ?? [];
                final allCloudEntries = [
                  for (final doc in docs)
                    (note: NoteModel.fromJson(doc.data()), docId: doc.id),
                ];

                // Kumpulkan daftar mata kuliah dari cloud + jadwal lokal.
                final courseSet = <String>{'Semua'};
                for (final entry in allCloudEntries) {
                  if (entry.note.course.trim().isNotEmpty) {
                    courseSet.add(entry.note.course.trim());
                  }
                }
                for (final c in studyState.availableCourses) {
                  courseSet.add(c);
                }

                final selectedCourse = studyState.selectedCourse;
                final filteredEntries = selectedCourse == 'Semua'
                    ? allCloudEntries
                    : allCloudEntries
                        .where(
                          (e) =>
                              e.note.course.toLowerCase() ==
                              selectedCourse.toLowerCase(),
                        )
                        .toList();

                return _buildNotesBody(
                  context: context,
                  palette: palette,
                  studyState: studyState,
                  entries: filteredEntries,
                  courses: courseSet.toList(),
                );
              },
            )
          : _buildNotesBody(
              context: context,
              palette: palette,
              studyState: studyState,
              entries: [
                for (final n in studyState.notes) (note: n, docId: null),
              ],
              courses: studyState.availableCourses,
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddNoteDialog(context, uid),
        icon: const Icon(Icons.add),
        label: const Text('Catatan'),
      ),
    );
  }

  Widget _buildNotesBody({
    required BuildContext context,
    required StudyPalette palette,
    required StudyState studyState,
    required List<({NoteModel note, String? docId})> entries,
    required List<String> courses,
    String? statusBanner,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (statusBanner != null)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: palette.taskCard,
            child: Row(
              children: [
                Icon(Icons.cloud_off_rounded, size: 16, color: palette.cardText),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    statusBanner,
                    style: TextStyle(
                      color: palette.cardText,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),

        // Filter Chip Mata Kuliah
        SizedBox(
          height: 56,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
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
          child: entries.isEmpty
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
                  itemCount: entries.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final entry = entries[index];
                    return _NoteCard(note: entry.note, cloudDocId: entry.docId);
                  },
                ),
        ),
      ],
    );
  }

  Future<void> _showAddNoteDialog(BuildContext context, String? uid) async {
    final titleController = TextEditingController();
    final contentController = TextEditingController();
    final courseController = TextEditingController(
      text: context.read<StudyState>().selectedCourse == 'Semua'
          ? ''
          : context.read<StudyState>().selectedCourse,
    );
    bool isImportant = false;
    bool isSaving = false;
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
                        onPressed: isSaving
                            ? null
                            : () async {
                                if (!formKey.currentState!.validate()) return;
                                setModalState(() => isSaving = true);
                                final newNote = NoteModel(
                                  title: titleController.text.trim(),
                                  content: contentController.text.trim(),
                                  course: courseController.text.trim(),
                                  isImportant: isImportant,
                                );

                                final studyState = context.read<StudyState>();
                                if (uid != null) {
                                  try {
                                    await _noteService.addNote(uid, newNote);
                                  } catch (_) {
                                    await studyState.addNote(newNote);
                                  }
                                } else {
                                  await studyState.addNote(newNote);
                                }

                                if (sheetContext.mounted) {
                                  Navigator.of(sheetContext).pop();
                                }
                              },
                        child: Text(isSaving ? 'Menyimpan...' : 'Simpan Catatan'),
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
  const _NoteCard({required this.note, this.cloudDocId});

  final NoteModel note;
  final String? cloudDocId;

  @override
  Widget build(BuildContext context) {
    final palette = StudyPalette.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => NoteDetailPage(
              note: note,
              cloudDocId: cloudDocId,
            ),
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
