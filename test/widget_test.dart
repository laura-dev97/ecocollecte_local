import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:ecocollecte_local/app_store.dart';
import 'package:ecocollecte_local/main.dart';

void main() {
  testWidgets('EcoCollecte démarre correctement', (WidgetTester tester) async {
    final store = EcoCollecteStore();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: store,
        child: const EcoCollecteApp(),
      ),
    );

    expect(find.text('EcoCollecte'), findsOneWidget);
  });
}