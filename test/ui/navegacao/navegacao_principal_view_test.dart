import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:acho_aplication/app/app.dart';
import 'package:acho_aplication/data/repositories/autenticacao_repository.dart';
import 'package:acho_aplication/data/repositories/devolucoes_repository.dart';
import 'package:acho_aplication/data/repositories/publicacoes_repository.dart';
import 'package:acho_aplication/data/repositories/usuario_repository.dart';
import 'package:acho_aplication/domain/models/publicacao.dart';
import 'package:acho_aplication/domain/models/solicitacao_devolucao.dart';
import 'package:acho_aplication/domain/models/usuario_autenticado.dart';
import 'package:acho_aplication/domain/models/usuario_perfil.dart';
import 'package:acho_aplication/ui/buscar/buscar_view.dart';
import 'package:acho_aplication/ui/perfil/perfil_view.dart';
import 'package:acho_aplication/ui/principal/principal_view.dart';

class _AutenticacaoTeste extends Fake implements AutenticacaoRepository {
  bool saiu = false;

  @override
  UsuarioAutenticado? get usuarioAtual => saiu
      ? null
      : const UsuarioAutenticado(
          uid: 'u1', email: 'teste@exemplo.com', emailVerificado: true,
          nome: 'Usuário do Achô', telefoneVerificado: '+5564999999999',
        );

  @override
  Future<void> recarregarUsuario() async {}

  @override
  Future<void> sair() async {
    saiu = true;
  }
}

class _UsuariosTeste extends Fake implements UsuarioRepository {
  @override
  Future<Uint8List?> buscarFoto(String uid) async => null;

  @override
  Future<UsuarioPerfil?> buscar(String uid) async => const UsuarioPerfil(
        uid: 'u1', nome: 'Usuário do Achô', email: 'teste@exemplo.com',
        telefone: '+5564999999999',
      );
}

class _PublicacoesTeste extends Fake implements PublicacoesRepository {
  @override
  Future<List<Publicacao>> listarRecentes({int limite = 40}) async => [];

  @override
  Future<int> contarDoUsuario(String usuarioId) async => 0;

  @override
  Stream<List<Publicacao>> observarRecentes({int limite = 40}) =>
      Stream.value(<Publicacao>[]);
}

class _DevolucoesTeste extends Fake implements DevolucoesRepository {
  @override
  Stream<List<SolicitacaoDevolucao>> observarRecebidas(String usuarioId) =>
      Stream.value(<SolicitacaoDevolucao>[]);

  @override
  Stream<List<SolicitacaoDevolucao>> observarEnviadas(String usuarioId) =>
      Stream.value(<SolicitacaoDevolucao>[]);
}

void main() {
  testWidgets('navegação inferior alterna entre Inicio Buscar e Perfil',
      (tester) async {
    final autenticacao = _AutenticacaoTeste();
    await tester.pumpWidget(MultiProvider(
      providers: [
        Provider<AutenticacaoRepository>(create: (_) => autenticacao),
        Provider<UsuarioRepository>(create: (_) => _UsuariosTeste()),
        Provider<PublicacoesRepository>(create: (_) => _PublicacoesTeste()),
        Provider<DevolucoesRepository>(create: (_) => _DevolucoesTeste()),
      ],
      child: const AchoApp(),
    ));
    await tester.pumpAndSettle();

    expect(find.byType(PrincipalView), findsOneWidget);
    expect(find.byType(BottomNavigationBar), findsOneWidget);

    await tester.tap(find.byIcon(Icons.search_outlined).last);
    await tester.pumpAndSettle();
    expect(find.byType(BuscarView), findsOneWidget);
    expect(find.text('Buscar objetos'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.person_outline).last);
    await tester.pumpAndSettle();
    expect(find.byType(PerfilView), findsOneWidget);
    expect(find.text('Meu perfil'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Sair da conta'),
      250,
      scrollable: find.descendant(
        of: find.byType(PerfilView),
        matching: find.byType(Scrollable),
      ).first,
    );
    expect(find.text('Sair da conta'), findsOneWidget);
    expect(find.byType(BottomNavigationBar), findsOneWidget);
  });

  testWidgets('logout confirmado volta às boas-vindas sem abas autenticadas',
      (tester) async {
    final autenticacao = _AutenticacaoTeste();
    await tester.pumpWidget(MultiProvider(
      providers: [
        Provider<AutenticacaoRepository>(create: (_) => autenticacao),
        Provider<UsuarioRepository>(create: (_) => _UsuariosTeste()),
        Provider<PublicacoesRepository>(create: (_) => _PublicacoesTeste()),
        Provider<DevolucoesRepository>(create: (_) => _DevolucoesTeste()),
      ],
      child: const AchoApp(),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.person_outline).last);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Sair da conta'),
      250,
      scrollable: find.descendant(
        of: find.byType(PerfilView),
        matching: find.byType(Scrollable),
      ).first,
    );
    await tester.tap(find.text('Sair da conta'));
    await tester.pumpAndSettle();
    expect(find.text('Sair da conta?'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Sair'));
    await tester.pumpAndSettle();
    expect(autenticacao.saiu, isTrue);
    expect(find.text('O que se perde pode\nser encontrado.'), findsOneWidget);
    expect(find.byType(BottomNavigationBar), findsNothing);
  });
}
