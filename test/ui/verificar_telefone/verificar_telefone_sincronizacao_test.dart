import 'package:flutter_test/flutter_test.dart';

import 'package:acho_aplication/data/repositories/autenticacao_repository.dart';
import 'package:acho_aplication/data/repositories/usuario_repository.dart';
import 'package:acho_aplication/domain/models/usuario_autenticado.dart';
import 'package:acho_aplication/domain/models/usuario_perfil.dart';
import 'package:acho_aplication/ui/verificar_telefone/verificar_telefone_viewmodel.dart';

class _AutenticacaoTeste extends Fake implements AutenticacaoRepository {
  @override
  UsuarioAutenticado? get usuarioAtual => const UsuarioAutenticado(
        uid: 'usuario-teste',
        email: 'corrigido@exemplo.com',
        emailVerificado: true,
      );
}

class _UsuariosTeste extends Fake implements UsuarioRepository {
  bool sincronizou = false;
  bool falhar = false;

  @override
  Future<void> atualizarEmailVerificado(UsuarioAutenticado usuario) async {
    if (falhar) throw StateError('Falha ao sincronizar');
    sincronizou = true;
  }

  @override
  Future<UsuarioPerfil?> buscar(String uid) async => const UsuarioPerfil(
        uid: 'usuario-teste',
        nome: 'Teste',
        email: 'corrigido@exemplo.com',
        telefonePendente: '+5564999999999',
      );
}

void main() {
  test('Retoma sincronização do perfil antes da verificação de telefone',
      () async {
    final usuarios = _UsuariosTeste();
    final viewModel = VerificarTelefoneViewModel(
      _AutenticacaoTeste(),
      usuarios,
    );

    final telefone = await viewModel.obterTelefonePendente();

    expect(usuarios.sincronizou, isTrue);
    expect(telefone, '+5564999999999');
    expect(viewModel.erro, isNull);
    viewModel.dispose();
  });

  test('Falha na sincronização não impede a recuperação do telefone pendente',
      () async {
    final usuarios = _UsuariosTeste()..falhar = true;
    final viewModel = VerificarTelefoneViewModel(
      _AutenticacaoTeste(),
      usuarios,
    );

    final telefone = await viewModel.obterTelefonePendente();

    expect(telefone, '+5564999999999');
    expect(viewModel.erro, contains('sincronizar'));
    viewModel.dispose();
  });
}
