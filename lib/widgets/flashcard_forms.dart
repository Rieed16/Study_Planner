import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/flashcard_model.dart';
import '../state/flashcard_state.dart';
import '../theme/app_colors.dart';

Future<void> showCollectionForm(
  BuildContext context, {
  FlashcardCollection? collection,
}) {
  return _showSheet(context, _CollectionForm(collection: collection));
}

Future<void> showCardForm(
  BuildContext context, {
  required int collectionId,
  Flashcard? card,
}) {
  return _showSheet(context, _CardForm(collectionId: collectionId, card: card));
}

Future<void> _showSheet(BuildContext context, Widget child) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) => Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        MediaQuery.viewInsetsOf(context).bottom + 20,
      ),
      child: SingleChildScrollView(child: child),
    ),
  );
}

String? _required(String? value) =>
    (value == null || value.trim().isEmpty) ? 'Wajib diisi' : null;

class _CollectionForm extends StatefulWidget {
  const _CollectionForm({this.collection});

  final FlashcardCollection? collection;

  @override
  State<_CollectionForm> createState() => _CollectionFormState();
}

class _CollectionFormState extends State<_CollectionForm> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.collection?.name);
  late final _description =
      TextEditingController(text: widget.collection?.description);
  late int _colorIndex = widget.collection?.colorIndex ?? 0;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    await context.read<FlashcardState>().saveCollection(
          FlashcardCollection(
            id: widget.collection?.id,
            name: _name.text.trim(),
            description: _description.text.trim(),
            colorIndex: _colorIndex,
          ),
        );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.collection == null ? 'Koleksi Baru' : 'Ubah Koleksi',
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _name,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Nama Koleksi'),
            validator: _required,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _description,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Deskripsi (opsional)',
            ),
          ),
          const SizedBox(height: 16),
          Text('Warna', style: theme.textTheme.titleMedium),
          const SizedBox(height: 10),
          Wrap(
            spacing: 12,
            children: [
              for (var i = 0;
                  i < StudyPalette.of(context).collectionColors.length;
                  i++)
                Semantics(
                  button: true,
                  selected: i == _colorIndex,
                  label: 'Warna ${i + 1}',
                  child: GestureDetector(
                    onTap: () => setState(() => _colorIndex = i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: StudyPalette.of(context).collectionColor(i),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: i == _colorIndex
                              ? theme.colorScheme.onSurface
                              : StudyPalette.of(context).cardBorder,
                          width: i == _colorIndex ? 2.5 : 1,
                        ),
                      ),
                      child: i == _colorIndex
                          ? Icon(
                              Icons.check_rounded,
                              color: StudyPalette.of(context).cardText,
                            )
                          : null,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: _saving ? null : _submit,
            child: const Text('Simpan Koleksi'),
          ),
        ],
      ),
    );
  }
}

class _CardForm extends StatefulWidget {
  const _CardForm({required this.collectionId, this.card});

  final int collectionId;
  final Flashcard? card;

  @override
  State<_CardForm> createState() => _CardFormState();
}

class _CardFormState extends State<_CardForm> {
  final _formKey = GlobalKey<FormState>();
  late final _question = TextEditingController(text: widget.card?.question);
  late final _answer = TextEditingController(text: widget.card?.answer);
  bool _saving = false;

  @override
  void dispose() {
    _question.dispose();
    _answer.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    await context.read<FlashcardState>().saveCard(
          Flashcard(
            id: widget.card?.id,
            collectionId: widget.collectionId,
            question: _question.text.trim(),
            answer: _answer.text.trim(),
            isMastered: widget.card?.isMastered ?? false,
          ),
        );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.card == null ? 'Kartu Baru' : 'Ubah Kartu',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _question,
            minLines: 2,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Pertanyaan'),
            validator: _required,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _answer,
            minLines: 3,
            maxLines: 6,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Jawaban'),
            validator: _required,
          ),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: _saving ? null : _submit,
            child: const Text('Simpan Kartu'),
          ),
        ],
      ),
    );
  }
}
