import 'package:flutter_test/flutter_test.dart';
import 'package:secure_vault/main.dart';

void main() {
  testWidgets('Secure Vault app starts',
          (WidgetTester tester) async {
        await tester.pumpWidget(const SecureVaultApp());

        expect(find.byType(SecureVaultApp), findsOneWidget);
      });
}