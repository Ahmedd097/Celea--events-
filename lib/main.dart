import 'package:material_ui/material_ui.dart';
import 'screens/catalog_screen.dart';
void main() => runApp(const CeleaApp());
class CeleaApp extends StatelessWidget {
  const CeleaApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false, title: 'Céléa Events',
    theme: ThemeData(useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFB9828C)),
      scaffoldBackgroundColor: const Color(0xFFFFF9F5),
      appBarTheme: const AppBarTheme(backgroundColor: Color(0xFFFFF9F5), foregroundColor: Color(0xFF382A2A)),
      inputDecorationTheme: InputDecorationTheme(filled: true, fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16))),
      cardTheme: const CardThemeData(color: Colors.white, elevation: 2),
    ), home: const CatalogScreen());
}
