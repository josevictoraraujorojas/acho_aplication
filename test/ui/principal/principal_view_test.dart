import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:acho_aplication/app/app.dart';
import 'package:acho_aplication/data/repositories/autenticacao_repository.dart';
import 'package:acho_aplication/data/repositories/publicacoes_repository.dart';
import 'package:acho_aplication/domain/models/publicacao.dart';
import 'package:acho_aplication/domain/models/usuario_autenticado.dart';
import 'package:acho_aplication/ui/principal/principal_view.dart';

class _AutenticacaoTeste extends Fake implements AutenticacaoRepository {
  @override
  UsuarioAutenticado? get usuarioAtual => const UsuarioAutenticado(
        uid: 'usuario-1',
        email: 'teste@exemplo.com',
        emailVerificado: true,
        telefoneVerificado: '+5564999999999',
      );
}

class _PublicacoesTeste extends Fake implements PublicacoesRepository {
  @override
  Future<List<Publicacao>> listarRecentes({int limite = 40}) async => [];

  @override
  Stream<List<Publicacao>> observarRecentes({int limite = 40}) =>
      Stream.value(<Publicacao>[]);
}

void main() {
  testWidgets('Conta confirmada abre Início com estado vazio', (tester) async {
    await tester.pumpWidget(MultiProvider(
      providers: [
        Provider<AutenticacaoRepository>(
          create: (_) => _AutenticacaoTeste(),
        ),
        Provider<PublicacoesRepository>(
          create: (_) => _PublicacoesTeste(),
        ),
      ],
      child: const AchoApp(),
    ));
    await tester.pumpAndSettle();

    expect(find.byType(PrincipalView), findsOneWidget);
    expect(find.text('Olá! O que você procura?'), findsOneWidget);
    expect(find.text('Publicações recentes'), findsOneWidget);
    expect(find.textContaining('Nenhuma publicação por enquanto'),
        findsOneWidget);
  });
}
