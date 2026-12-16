import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:helpdesk_app/main.dart';
import 'package:helpdesk_app/providers/helpdesk_provider.dart';

void main() {
  testWidgets('HelpDeskApp démarre sur l écran Accueil', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => HelpdeskProvider(),
        child: const HelpDeskApp(),
      ),
    );

    expect(find.text('HelpDesk - Accueil'), findsOneWidget);
  });
}