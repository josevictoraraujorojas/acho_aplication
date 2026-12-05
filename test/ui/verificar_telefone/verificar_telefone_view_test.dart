import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:acho_aplication/data/repositories/autenticacao_repository.dart';
import 'package:acho_aplication/domain/models/usuario_autenticado.dart';
import 'package:acho_aplication/ui/verificar_telefone/verificar_telefone_view.dart';
import '../../helpers/test_app.dart';

class _ContaComEmailVerificado extends Fake
    implements AutenticacaoRepository {
  @override
  UsuarioAutenticado? get usuarioAtual => const UsuarioAutenticado(
        uid: 'usuario-teste',
        nome: 'Usuário de teste',
        email: 'usuario@exemplo.com',
        emailVerificado: true,
      );
}

void main() {
  testWidgets('Telefone só é pedido na etapa após verificar o e-mail',
      (tester) async {
    await tester.pumpWidget(
      appDeTeste(autenticacaoRepository: _ContaComEmailVerificado()),
    );
    await tester.pumpAndSettle();

    expect(find.byType(VerificarTelefoneView), findsOneWidget);
    expect(find.text('Agora, confirme seu celular'), findsOneWidget);
    expect(find.text('Número de celular com DDD'), findsOneWidget);
    expect(find.textContaining('Seu e-mail foi confirmado!'), findsOneWidget);
    expect(find.text('Enviar código por SMS'), findsOneWidget);
    expect(find.text('Sair da conta'), findsNothing);
  });
}
