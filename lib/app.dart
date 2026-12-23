import 'package:material_ui/material_ui.dart';

import 'tasks/checklist_page.dart';
import 'tasks/task_repository.dart';
import 'theme/app_theme.dart';

class TigerTaskApp extends StatelessWidget {
  const TigerTaskApp({super.key, required this.repository});

  final TaskRepository repository;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Tiger Task',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light(),
    darkTheme: AppTheme.dark(),
    locale: const Locale('pt', 'BR'),
    supportedLocales: const [Locale('pt', 'BR')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: ChecklistPage(repository: repository),
  );
}
