
import 'package:flutter/material.dart';

class FlashcardDialog extends StatefulWidget {
  final String? initialQuestion;
  final String? initialAnswer;
  final Function(String question, String answer) onSave;

  const FlashcardDialog({
    super.key,
    this.initialQuestion,
    this.initialAnswer,
    required this.onSave,
  });

  @override
  State<FlashcardDialog> createState() => _FlashcardDialogState();
}

class _FlashcardDialogState extends State<FlashcardDialog> {
  static const int questionLimit = 300;
  static const int answerLimit = 500;

  late final TextEditingController questionController;
  late final TextEditingController answerController;

  final formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();

    questionController = TextEditingController(
      text: widget.initialQuestion ?? '',
    );

    answerController = TextEditingController(
      text: widget.initialAnswer ?? '',
    );
  }

  @override
  void dispose() {
    questionController.dispose();
    answerController.dispose();
    super.dispose();
  }

  void saveFlashcard() {
    if (!formKey.currentState!.validate()) return;

    widget.onSave(
      questionController.text.trim(),
      answerController.text.trim(),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return AlertDialog(
      backgroundColor: colors.surface,
      title: Text(
        widget.initialQuestion == null
            ? 'Tambah Flashcard'
            : 'Edit Flashcard',
        style: TextStyle(
          color: colors.onSurface,
          fontWeight: FontWeight.bold,
        ),
      ),
      content: SingleChildScrollView(
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: questionController,
                maxLength: questionLimit,
                maxLines: 3,
                minLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Pertanyaan',
                  hintText: 'Masukkan pertanyaan...',
                  alignLabelWithHint: true,
                  counterText: '',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Pertanyaan tidak boleh kosong';
                  }
                  return null;
                },
                onChanged: (_) => setState(() {}),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  '${questionController.text.length}/$questionLimit',
                  style: theme.textTheme.bodySmall,
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: answerController,
                maxLength: answerLimit,
                maxLines: 5,
                minLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Jawaban',
                  hintText: 'Masukkan jawaban...',
                  alignLabelWithHint: true,
                  counterText: '',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Jawaban tidak boleh kosong';
                  }
                  return null;
                },
                onChanged: (_) => setState(() {}),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  '${answerController.text.length}/$answerLimit',
                  style: theme.textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: saveFlashcard,
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
