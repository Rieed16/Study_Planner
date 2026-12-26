import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/note_model.dart';
import '../services/note_service.dart';
import '../state/account_state.dart';
import '../state/study_state.dart';
import '../theme/app_colors.dart';

/// Halaman detail catatan yang menerima passing data object NoteModel.
class NoteDetailPage extends StatefulWidget {
  const NoteDetailPage({super.key, required this.note, this.cloudDocId});

  final NoteModel note;
  final String? cloudDocId;

  @override
  State<NoteDetailPage> createState() => _NoteDetailPageState();
}

class _NoteDetailPageState extends State<NoteDetailPage> {
  final NoteService _noteService = NoteService();
  late NoteModel _currentNote;

  @override
  void initState() {
    super.initState();
    _currentNote = widget.note;
  }

  Future<void> _toggleImportant() async {
    final updated = _currentNote.copyWith(isImportant: !_currentNote.isImportant);
    final uid = context.read<AccountState>().uid;
    if (uid != null && widget.cloudDocId != null) {
      await _noteService.updateNote(uid, widget.cloudDocId!, updated);
    } else {
      await context.read<StudyState>().updateNote(updated);
    }
    if (mounted) {
      setState(() => _currentNote = updated);
    }
  }

  Future<void> _deleteNote() async {
    final uid = context.read<AccountState>().uid;
    if (uid != null && widget.cloudDocId != null) {
      await _noteService.deleteNote(uid, widget.cloudDocId!);
    } else if (_currentNote.id != null) {
      await context.read<StudyState>().deleteNote(_currentNote.id!);
    }
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = StudyPalette.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Catatan'),
        actions: [
          IconButton(
            tooltip: _currentNote.isImportant
                ? 'Hapus Tanda Penting'
                : 'Tandai Penting',
            onPressed: _toggleImportant,
            icon: Icon(
              _currentNote.isImportant
                  ? Icons.star_rounded
                  : Icons.star_outline_rounded,
              color: _currentNote.isImportant ? palette.warning : null,
            ),
          ),
          IconButton(
            tooltip: 'Hapus Catatan',
            onPressed: _deleteNote,
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: palette.noteGradient,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: palette.cardBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: palette.chipSurface.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _currentNote.course,
                        style: TextStyle(
                          color: palette.cardText,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    if (_currentNote.isImportant)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: palette.urgentCard,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'Catatan Penting',
                          style: TextStyle(
                            color: palette.cardText,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  _currentNote.title,
                  style: TextStyle(
                    color: palette.cardText,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  _currentNote.content,
                  style: TextStyle(
                    color: palette.cardText,
                    fontSize: 15,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
