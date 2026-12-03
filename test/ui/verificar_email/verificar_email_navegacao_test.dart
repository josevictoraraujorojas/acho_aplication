import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:acho_aplication/app/app_router.dart';
import 'package:acho_aplication/data/repositories/autenticacao_repository.dart';
import 'package:acho_aplication/domain/models/usuario_autenticado.dart';
import 'package:acho_aplication/ui/cadastro/cadastro_view.dart';
import 'package:acho_aplication/ui/verificar_email/verificar_email_view.dart';

import '../../helpers/test_app.dart';

class _AuthPendente extends Fake implements AutenticacaoRepository {
  @override
  UsuarioAutenticado? get usuarioAtual => const UsuarioAutenticado(
        uid: 'usuario-teste',
        email: 'teste@exemplo.com',
        emailVerificado: false,
      );
}

void main() {
  testWidgets('Conta pendente abre confirmação, não cadastro, ao iniciar',
      (tester) async {
    await tester.pumpWidget(
      appDeTeste(autenticacaoRepository: _AuthPendente()),
    );
    await tester.pumpAndSettle();

    expect(find.byType(VerificarEmailView), findsOneWidget);
    expect(find.text('Confira seu e-mail'), findsOneWidget);
    expect(find.byType(CadastroView), findsNothing);

    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.pushNamed(AppRouter.cadastro);
    await tester.pumpAndSettle();

    expect(find.byType(VerificarEmailView), findsOneWidget);
    expect(find.byType(CadastroView), findsNothing);
  });
}
