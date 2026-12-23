import 'package:material_ui/material_ui.dart';

/// Todo o visual do app sai daqui: mude cores, fonte e espaçamentos
/// neste arquivo e o resto acompanha.
abstract final class AppTheme {
  static const seedColor = Color(0xFFE8710A);
  static const String? fontFamily = null;

  static const spaceSmall = 8.0;
  static const spaceMedium = 16.0;
  static const spaceLarge = 24.0;

  /// Largura máxima do conteúdo em telas grandes.
  static const maxContentWidth = 720.0;

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) => ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: brightness,
    ),
    fontFamily: fontFamily,
  );
}
