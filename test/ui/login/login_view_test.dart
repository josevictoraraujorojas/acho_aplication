import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:acho_aplication/app/app_router.dart';
import '../../helpers/test_app.dart';

void main() {
  testWidgets('Login abre e permite ir à recuperação de senha', (tester) async {
    await tester.pumpWidget(appDeTeste());
    tester.state<NavigatorState>(find.byType(Navigator))
        .pushNamed(AppRouter.login);
    await tester.pumpAndSettle();
    expect(find.text('Que bom ter você aqui!'), findsOneWidget);
    final recuperar = find.text('Esqueci minha senha');
    await tester.ensureVisible(recuperar);
    await tester.tap(recuperar);
    await tester.pumpAndSettle();
    expect(find.text('Recuperar senha'), findsOneWidget);
  });
}
