import 'package:drift_flutter/drift_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import 'app.dart';
import 'tasks/drift_task_repository.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final repository = DriftTaskRepository(
    driftDatabase(
      name: 'tiger_task',
      native: const DriftNativeOptions(
        databaseDirectory: getApplicationSupportDirectory,
      ),
      web: DriftWebOptions(
        sqlite3Wasm: Uri.parse('sqlite3.wasm'),
        driftWorker: Uri.parse('drift_worker.js'),
      ),
    ),
  );
  runApp(TigerTaskApp(repository: repository));
}
