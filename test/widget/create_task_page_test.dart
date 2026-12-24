import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:study_planner/pages/create_task_page.dart';
import 'package:study_planner/state/study_state.dart';
import 'package:study_planner/theme/app_theme.dart';

import '../helpers/fakes.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  testWidgets('CreateTaskPage memvalidasi judul dan menyimpan tugas baru',
      (tester) async {
    final repo = FakeStudyRepository();
    final studyState = StudyState(repository: repo);
    await studyState.initialize();

    await tester.pumpWidget(
      ChangeNotifierProvider<StudyState>.value(
        value: studyState,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const CreateTaskPage(),
        ),
      ),
    );

    // Uji validasi kosong
    await tester.tap(find.byKey(const Key('task_submit_button')));
    await tester.pumpAndSettle();
    expect(find.text('Judul tugas tidak boleh kosong'), findsOneWidget);

    // Uji isi form dan simpan
    await tester.enterText(
      find.byKey(const Key('task_title_field')),
      'Presentasi Proyek Akhir',
    );
    await tester.tap(find.byKey(const Key('task_submit_button')));
    await tester.pumpAndSettle();

    expect(studyState.tasks.any((t) => t.title == 'Presentasi Proyek Akhir'),
        true);
  });
}
