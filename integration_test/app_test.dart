import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:tiger_task/main.dart' as app;
import 'package:material_ui/material_ui.dart';

/// Usa o banco real do app. Rode com XDG_DATA_HOME apontando para uma pasta
/// temporária para não mexer nas suas tarefas.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('cria e conclui uma tarefa no app real', (tester) async {
    app.main();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nova tarefa'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('campo-titulo')),
      'Tarefa de teste',
    );
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();
    expect(find.text('Tarefa de teste'), findsOneWidget);
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    expect(find.text('Concluídas'), findsOneWidget);
  });
}
