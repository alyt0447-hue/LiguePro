import 'package:flutter_test/flutter_test.dart';
import 'package:liguepro/main.dart';

void main() {
  testWidgets('LiguePro affiche l\'écran de connexion', (tester) async {
    await tester.pumpWidget(const LigueProApp());
    await tester.pumpAndSettle();
    expect(find.textContaining('LiguePro'), findsWidgets);
    expect(
      find.text('Le réseau social du football malien. Soyez repéré.'),
      findsOneWidget,
    );
  });
}
