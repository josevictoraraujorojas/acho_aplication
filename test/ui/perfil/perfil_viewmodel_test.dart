import 'package:flutter_test/flutter_test.dart';

import 'package:acho_aplication/data/repositories/autenticacao_repository.dart';
import 'package:acho_aplication/data/repositories/publicacoes_repository.dart';
import 'package:acho_aplication/data/repositories/usuario_repository.dart';
import 'package:acho_aplication/domain/models/usuario_autenticado.dart';
import 'package:acho_aplication/domain/models/usuario_perfil.dart';
import 'package:acho_aplication/ui/perfil/perfil_viewmodel.dart';

class _AutenticacaoTeste extends Fake implements AutenticacaoRepository {
  bool saiu = false;
  bool falharSaida = false;

  @override
  UsuarioAutenticado? get usuarioAtual => saiu
      ? null
      : const UsuarioAutenticado(
          uid: 'usuario1',
          email: 'conta@exemplo.com',
          emailVerificado: true,
          nome: 'Nome do Authentication',
          telefoneVerificado: '+5564999999999',
        );

  @override
  Future<void> recarregarUsuario() async {}

  @override
  Future<void> sair() async {
    if (falharSaida) throw StateError('falha de logout');
    saiu = true;
  }
}

class _UsuariosTeste extends Fake implements UsuarioRepository {
  @override
  Future<UsuarioPerfil?> buscar(String uid) async => const UsuarioPerfil(
        uid: 'usuario1',
        nome: 'Nome do Perfil',
        email: 'conta@exemplo.com',
        telefone: '+5564999999999',
      );
}

class _PublicacoesTeste extends Fake implements PublicacoesRepository {
  @override
  Future<int> contarDoUsuario(String usuarioId) async => 3;
}

void main() {
  test('carrega perfil, telefone verificado e contagem real', () async {
    final autenticacao = _AutenticacaoTeste();
    final perfil = PerfilViewModel(
      autenticacao, _UsuariosTeste(), _PublicacoesTeste(),
    );

    await perfil.carregar();
    expect(perfil.nome, 'Nome do Perfil');
    expect(perfil.telefoneVerificado, '+5564999999999');
    expect(perfil.quantidadePublicacoes, 3);
    expect(perfil.erro, isNull);
    perfil.dispose();
  });

  test('sair da conta encerra sessão e limpa dados do ViewModel', () async {
    final autenticacao = _AutenticacaoTeste();
    final perfil = PerfilViewModel(
      autenticacao, _UsuariosTeste(), _PublicacoesTeste(),
    );

    await perfil.carregar();
    expect(await perfil.sairDaConta(), isTrue);
    expect(autenticacao.saiu, isTrue);
    expect(perfil.perfil, isNull);
    expect(perfil.quantidadePublicacoes, isNull);
    expect(perfil.saindo, isFalse);
    perfil.dispose();
  });

  test('erro no logout não é tratado como saída concluída', () async {
    final autenticacao = _AutenticacaoTeste()..falharSaida = true;
    final perfil = PerfilViewModel(
      autenticacao, _UsuariosTeste(), _PublicacoesTeste(),
    );

    expect(await perfil.sairDaConta(), isFalse);
    expect(autenticacao.saiu, isFalse);
    expect(perfil.erro, isNotNull);
    perfil.dispose();
  });
}
