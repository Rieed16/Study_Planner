import 'package:flutter/material.dart';

/// Palet warna dasar untuk preset tema Cozy Study dan Pastel Modern.
class AppColors {
  AppColors._();

  // ==================== PRESET 1: COZY STUDY (DEFAULT) ====================
  // Light Mode: Kertas hangat, hijau sage tenang, & teks espresso lembut
  static const Color cozyLightBackground = Color(0xFFF4EFE6);
  static const Color cozyLightSurface = Color(0xFFFBF8F3);
  static const Color cozyLightSurfaceSoft = Color(0xFFEBE3D5);
  static const Color cozyLightBorder = Color(0xFFE2D8C8);
  static const Color cozyLightPrimary = Color(0xFF4F6F5B);
  static const Color cozyLightPrimarySoft = Color(0xFFDCE5DD);
  static const Color cozyLightSecondary = Color(0xFFD7BE9E);
  static const Color cozyLightText = Color(0xFF2F2A24);
  static const Color cozyLightTextMuted = Color(0xFF6A6157);

  // Dark Mode: Malam hangat (warm cocoa), sage redup, & teks pasir lembut
  static const Color cozyDarkBackground = Color(0xFF181512);
  static const Color cozyDarkSurface = Color(0xFF221E1B);
  static const Color cozyDarkSurfaceElevated = Color(0xFF2C2723);
  static const Color cozyDarkBorder = Color(0xFF38322C);
  static const Color cozyDarkPrimary = Color(0xFF8CB098);
  static const Color cozyDarkPrimarySoft = Color(0xFF28352C);
  static const Color cozyDarkText = Color(0xFFEAE2D7);
  static const Color cozyDarkTextMuted = Color(0xFFA89E92);

  // ==================== PRESET 2: PASTEL MODERN (DIHALUSKAN) ====================
  static const Color pastelCyan = Color(0xFFD0ECF0);
  static const Color pastelBlue = Color(0xFFD1E5F4);
  static const Color pastelPink = Color(0xFFECDBE4);
  static const Color pastelCoral = Color(0xFFF0D2D3);
  static const Color pastelYellow = Color(0xFFF4ECCF);

  static const Color textDark = Color(0xFF1F2937);
  static const Color textMuted = Color(0xFF4B5563);
  static const Color lightBackground = Color(0xFFF5F7FA);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFE2E8F0);

  static const Color darkBackground = Color(0xFF111827);
  static const Color darkSurface = Color(0xFF1E293B);
  static const Color darkSurfaceElevated = Color(0xFF273449);
  static const Color textLight = Color(0xFFE5E7EB);
  static const Color textLightMuted = Color(0xFF9CA3AF);
  static const Color darkBorder = Color(0xFF334155);

  // Aksentuasi Status Default
  static const Color success = Color(0xFF4F7A5B);
  static const Color warning = Color(0xFFB87A35);
  static const Color error = Color(0xFFA8533E);
}

/// ThemeExtension semantik agar seluruh halaman & widget ikut berubah sesuai preset tema.
@immutable
class StudyPalette extends ThemeExtension<StudyPalette> {
  const StudyPalette({
    required this.heroGradient,
    required this.noteGradient,
    required this.scheduleGradient,
    required this.taskGradient,
    required this.urgentGradient,
    required this.doneGradient,
    required this.noteCard,
    required this.scheduleCard,
    required this.taskCard,
    required this.urgentCard,
    required this.chipSurface,
    required this.chipSelected,
    required this.cardText,
    required this.cardMutedText,
    required this.cardBorder,
    required this.elevatedSurface,
    required this.collectionColors,
    required this.success,
    required this.warning,
    required this.danger,
  });

  final LinearGradient heroGradient;
  final LinearGradient noteGradient;
  final LinearGradient scheduleGradient;
  final LinearGradient taskGradient;
  final LinearGradient urgentGradient;
  final LinearGradient doneGradient;

  final Color noteCard;
  final Color scheduleCard;
  final Color taskCard;
  final Color urgentCard;
  final Color chipSurface;
  final Color chipSelected;
  final Color cardText;
  final Color cardMutedText;
  final Color cardBorder;
  final Color elevatedSurface;

  final List<Color> collectionColors;

  final Color success;
  final Color warning;
  final Color danger;

  Color collectionColor(int index) =>
      collectionColors[index % collectionColors.length];

  static StudyPalette of(BuildContext context) {
    return Theme.of(context).extension<StudyPalette>() ?? cozyLight;
  }

  // ==================== COZY STUDY ====================
  static const StudyPalette cozyLight = StudyPalette(
    heroGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFDCE5DD), Color(0xFFEDE4D7)],
    ),
    noteGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFEFE7DA), Color(0xFFF6F0E6)],
    ),
    scheduleGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFDFE8E2), Color(0xFFE9EFEA)],
    ),
    taskGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFF2E9D8), Color(0xFFF7F2E7)],
    ),
    urgentGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFEFDAD0), Color(0xFFF4E6DE)],
    ),
    doneGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFDCE6DF), Color(0xFFE8EFEA)],
    ),
    noteCard: Color(0xFFEFE7DA),
    scheduleCard: Color(0xFFDFE8E2),
    taskCard: Color(0xFFF2E9D8),
    urgentCard: Color(0xFFEFDAD0),
    chipSurface: Color(0xFFFBF8F3),
    chipSelected: Color(0xFFDCE5DD),
    cardText: Color(0xFF2F2A24),
    cardMutedText: Color(0xFF665D53),
    cardBorder: Color(0xFFE0D6C6),
    elevatedSurface: Color(0xFFFBF8F3),
    collectionColors: [
      Color(0xFFDCE5DD), // sage mist
      Color(0xFFEAE1D3), // warm oat
      Color(0xFFD9E2E4), // soft slate
      Color(0xFFEFE7D0), // soft wheat
      Color(0xFFECD8CE), // soft clay
    ],
    success: Color(0xFF4F7A5B),
    warning: Color(0xFFB87A35),
    danger: Color(0xFFA8533E),
  );

  static const StudyPalette cozyDark = StudyPalette(
    heroGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF28342C), Color(0xFF2F2822)],
    ),
    noteGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF2E2822), Color(0xFF26211D)],
    ),
    scheduleGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF232F28), Color(0xFF1F2923)],
    ),
    taskGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF302A21), Color(0xFF28231C)],
    ),
    urgentGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF3A2822), Color(0xFF30221D)],
    ),
    doneGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF232F28), Color(0xFF202A24)],
    ),
    noteCard: Color(0xFF2B2520),
    scheduleCard: Color(0xFF222E27),
    taskCard: Color(0xFF2E2820),
    urgentCard: Color(0xFF382620),
    chipSurface: Color(0xFF3A332D),
    chipSelected: Color(0xFF2D3C32),
    cardText: Color(0xFFEAE2D7),
    cardMutedText: Color(0xFFB0A699),
    cardBorder: Color(0xFF3B342E),
    elevatedSurface: Color(0xFF2C2723),
    collectionColors: [
      Color(0xFF2A3830), // dark sage
      Color(0xFF352D25), // warm umber
      Color(0xFF263237), // deep slate
      Color(0xFF352F22), // warm olive
      Color(0xFF3B2A24), // deep clay
    ],
    success: Color(0xFF7FB08E),
    warning: Color(0xFFD4A15A),
    danger: Color(0xFFD97F68),
  );

  // ==================== FOREST CALM ====================
  static const StudyPalette forestLight = StudyPalette(
    heroGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFD1E2D6), Color(0xFFE6EFE8)],
    ),
    noteGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFE4ECE5), Color(0xFFF1F5F1)],
    ),
    scheduleGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFD4E5D9), Color(0xFFE3EFE6)],
    ),
    taskGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFEEEAD8), Color(0xFFF6F3E8)],
    ),
    urgentGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFECDDD3), Color(0xFFF4EAE2)],
    ),
    doneGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFD1E3D6), Color(0xFFE4EFE7)],
    ),
    noteCard: Color(0xFFE4ECE5),
    scheduleCard: Color(0xFFD4E5D9),
    taskCard: Color(0xFFEEEAD8),
    urgentCard: Color(0xFFECDDD3),
    chipSurface: Color(0xFFF7FAF7),
    chipSelected: Color(0xFFD1E2D6),
    cardText: Color(0xFF172B20),
    cardMutedText: Color(0xFF4B6355),
    cardBorder: Color(0xFFC9DACD),
    elevatedSurface: Color(0xFFF7FAF7),
    collectionColors: [
      Color(0xFFD1E2D6),
      Color(0xFFE4ECE5),
      Color(0xFFD2E2E0),
      Color(0xFFEEEAD8),
      Color(0xFFECDDD3),
    ],
    success: Color(0xFF235D3A),
    warning: Color(0xFFA86F24),
    danger: Color(0xFFA34232),
  );

  static const StudyPalette forestDark = StudyPalette(
    heroGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF1D3527), Color(0xFF213128)],
    ),
    noteGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF1B2B22), Color(0xFF16241C)],
    ),
    scheduleGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF1A3125), Color(0xFF16281F)],
    ),
    taskGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF2B2A1F), Color(0xFF232219)],
    ),
    urgentGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF342420), Color(0xFF2B1E1A)],
    ),
    doneGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF1B3326), Color(0xFF172B20)],
    ),
    noteCard: Color(0xFF1B2B22),
    scheduleCard: Color(0xFF1A3125),
    taskCard: Color(0xFF2A291E),
    urgentCard: Color(0xFF342420),
    chipSurface: Color(0xFF263B2F),
    chipSelected: Color(0xFF224230),
    cardText: Color(0xFFE3EFE7),
    cardMutedText: Color(0xFF99B3A3),
    cardBorder: Color(0xFF2A4234),
    elevatedSurface: Color(0xFF1E3026),
    collectionColors: [
      Color(0xFF1E3A2B),
      Color(0xFF243329),
      Color(0xFF1B3332),
      Color(0xFF2E2C1E),
      Color(0xFF362521),
    ],
    success: Color(0xFF66C28A),
    warning: Color(0xFFD9AA59),
    danger: Color(0xFFE07A66),
  );

  // ==================== OCEAN MIST ====================
  static const StudyPalette oceanLight = StudyPalette(
    heroGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFD4E5EB), Color(0xFFE6EFF2)],
    ),
    noteGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFE5EDF1), Color(0xFFF2F6F8)],
    ),
    scheduleGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFD6E6EB), Color(0xFFE5F0F4)],
    ),
    taskGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFEEECE1), Color(0xFFF6F5EE)],
    ),
    urgentGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFEDDCD8), Color(0xFFF5E9E6)],
    ),
    doneGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFD4E7E4), Color(0xFFE6F1EF)],
    ),
    noteCard: Color(0xFFE5EDF1),
    scheduleCard: Color(0xFFD6E6EB),
    taskCard: Color(0xFFEEECE1),
    urgentCard: Color(0xFFEDDCD8),
    chipSurface: Color(0xFFF7FAFB),
    chipSelected: Color(0xFFD4E5EB),
    cardText: Color(0xFF1A2B33),
    cardMutedText: Color(0xFF4F6670),
    cardBorder: Color(0xFFCBDBE1),
    elevatedSurface: Color(0xFFF7FAFB),
    collectionColors: [
      Color(0xFFD4E5EB),
      Color(0xFFE5EDF1),
      Color(0xFFD4E7E4),
      Color(0xFFEEECE1),
      Color(0xFFEDDCD8),
    ],
    success: Color(0xFF28736A),
    warning: Color(0xFFB37B2D),
    danger: Color(0xFFA84C42),
  );

  static const StudyPalette oceanDark = StudyPalette(
    heroGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF1B303A), Color(0xFF1F2D36)],
    ),
    noteGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF1A2A32), Color(0xFF16232A)],
    ),
    scheduleGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF18313A), Color(0xFF14272F)],
    ),
    taskGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF2A2B22), Color(0xFF22231B)],
    ),
    urgentGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF332425), Color(0xFF2A1E1F)],
    ),
    doneGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF18312F), Color(0xFF142826)],
    ),
    noteCard: Color(0xFF1A2A32),
    scheduleCard: Color(0xFF18313A),
    taskCard: Color(0xFF292A21),
    urgentCard: Color(0xFF332425),
    chipSurface: Color(0xFF243943),
    chipSelected: Color(0xFF20404D),
    cardText: Color(0xFFE3EEF2),
    cardMutedText: Color(0xFF96B0BC),
    cardBorder: Color(0xFF28404C),
    elevatedSurface: Color(0xFF1C2F38),
    collectionColors: [
      Color(0xFF1C3642),
      Color(0xFF22303A),
      Color(0xFF1A3533),
      Color(0xFF2C2C21),
      Color(0xFF362527),
    ],
    success: Color(0xFF5BC0B4),
    warning: Color(0xFFD9AE62),
    danger: Color(0xFFE08075),
  );

  // ==================== PASTEL MODERN (SOFTENED) ====================
  static const StudyPalette pastelLight = StudyPalette(
    heroGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [AppColors.pastelBlue, AppColors.pastelPink],
    ),
    noteGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [AppColors.pastelPink, Color(0xFFF3E6EC)],
    ),
    scheduleGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [AppColors.pastelCyan, AppColors.pastelBlue],
    ),
    taskGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [AppColors.pastelYellow, Color(0xFFF7F1DC)],
    ),
    urgentGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [AppColors.pastelCoral, Color(0xFFF3DFE0)],
    ),
    doneGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [AppColors.pastelCyan, Color(0xFFE1F1F4)],
    ),
    noteCard: AppColors.pastelPink,
    scheduleCard: AppColors.pastelCyan,
    taskCard: AppColors.pastelYellow,
    urgentCard: AppColors.pastelCoral,
    chipSurface: Color(0xFFFFFFFF),
    chipSelected: AppColors.pastelBlue,
    cardText: AppColors.textDark,
    cardMutedText: AppColors.textMuted,
    cardBorder: Color(0xFFDCE3EC),
    elevatedSurface: Color(0xFFFFFFFF),
    collectionColors: [
      AppColors.pastelBlue,
      AppColors.pastelPink,
      AppColors.pastelCyan,
      AppColors.pastelYellow,
      AppColors.pastelCoral,
    ],
    success: Color(0xFF15803D),
    warning: Color(0xFFB45309),
    danger: Color(0xFFB91C1C),
  );

  static const StudyPalette pastelDark = StudyPalette(
    heroGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF233247), Color(0xFF31283B)],
    ),
    noteGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF322739), Color(0xFF28202E)],
    ),
    scheduleGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF1E333C), Color(0xFF202D3E)],
    ),
    taskGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF343022), Color(0xFF2A271C)],
    ),
    urgentGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF3A252A), Color(0xFF2E1E22)],
    ),
    doneGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF1E3239), Color(0xFF1B282E)],
    ),
    noteCard: Color(0xFF302636),
    scheduleCard: Color(0xFF1E323B),
    taskCard: Color(0xFF332F21),
    urgentCard: Color(0xFF3A252A),
    chipSurface: Color(0xFF334155),
    chipSelected: Color(0xFF2B3F5A),
    cardText: AppColors.textLight,
    cardMutedText: AppColors.textLightMuted,
    cardBorder: Color(0xFF334155),
    elevatedSurface: AppColors.darkSurfaceElevated,
    collectionColors: [
      Color(0xFF243449),
      Color(0xFF35283B),
      Color(0xFF1E353D),
      Color(0xFF353122),
      Color(0xFF3D272B),
    ],
    success: Color(0xFF4ADE80),
    warning: Color(0xFFFBBF24),
    danger: Color(0xFFF87171),
  );

  @override
  StudyPalette copyWith({
    LinearGradient? heroGradient,
    LinearGradient? noteGradient,
    LinearGradient? scheduleGradient,
    LinearGradient? taskGradient,
    LinearGradient? urgentGradient,
    LinearGradient? doneGradient,
    Color? noteCard,
    Color? scheduleCard,
    Color? taskCard,
    Color? urgentCard,
    Color? chipSurface,
    Color? chipSelected,
    Color? cardText,
    Color? cardMutedText,
    Color? cardBorder,
    Color? elevatedSurface,
    List<Color>? collectionColors,
    Color? success,
    Color? warning,
    Color? danger,
  }) {
    return StudyPalette(
      heroGradient: heroGradient ?? this.heroGradient,
      noteGradient: noteGradient ?? this.noteGradient,
      scheduleGradient: scheduleGradient ?? this.scheduleGradient,
      taskGradient: taskGradient ?? this.taskGradient,
      urgentGradient: urgentGradient ?? this.urgentGradient,
      doneGradient: doneGradient ?? this.doneGradient,
      noteCard: noteCard ?? this.noteCard,
      scheduleCard: scheduleCard ?? this.scheduleCard,
      taskCard: taskCard ?? this.taskCard,
      urgentCard: urgentCard ?? this.urgentCard,
      chipSurface: chipSurface ?? this.chipSurface,
      chipSelected: chipSelected ?? this.chipSelected,
      cardText: cardText ?? this.cardText,
      cardMutedText: cardMutedText ?? this.cardMutedText,
      cardBorder: cardBorder ?? this.cardBorder,
      elevatedSurface: elevatedSurface ?? this.elevatedSurface,
      collectionColors: collectionColors ?? this.collectionColors,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      danger: danger ?? this.danger,
    );
  }

  @override
  StudyPalette lerp(covariant ThemeExtension<StudyPalette>? other, double t) {
    if (other is! StudyPalette) return this;
    return StudyPalette(
      heroGradient: LinearGradient.lerp(heroGradient, other.heroGradient, t)!,
      noteGradient: LinearGradient.lerp(noteGradient, other.noteGradient, t)!,
      scheduleGradient:
          LinearGradient.lerp(scheduleGradient, other.scheduleGradient, t)!,
      taskGradient: LinearGradient.lerp(taskGradient, other.taskGradient, t)!,
      urgentGradient:
          LinearGradient.lerp(urgentGradient, other.urgentGradient, t)!,
      doneGradient: LinearGradient.lerp(doneGradient, other.doneGradient, t)!,
      noteCard: Color.lerp(noteCard, other.noteCard, t)!,
      scheduleCard: Color.lerp(scheduleCard, other.scheduleCard, t)!,
      taskCard: Color.lerp(taskCard, other.taskCard, t)!,
      urgentCard: Color.lerp(urgentCard, other.urgentCard, t)!,
      chipSurface: Color.lerp(chipSurface, other.chipSurface, t)!,
      chipSelected: Color.lerp(chipSelected, other.chipSelected, t)!,
      cardText: Color.lerp(cardText, other.cardText, t)!,
      cardMutedText: Color.lerp(cardMutedText, other.cardMutedText, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      elevatedSurface: Color.lerp(elevatedSurface, other.elevatedSurface, t)!,
      collectionColors: [
        for (var i = 0; i < collectionColors.length; i++)
          Color.lerp(collectionColors[i], other.collectionColors[i], t)!,
      ],
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
    );
  }
}
