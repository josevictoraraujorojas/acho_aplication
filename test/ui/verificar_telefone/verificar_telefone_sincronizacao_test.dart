import 'package:flutter_test/flutter_test.dart';

import 'package:acho_aplication/data/repositories/autenticacao_repository.dart';
import 'package:acho_aplication/data/repositories/usuario_repository.dart';
import 'package:acho_aplication/domain/models/usuario_autenticado.dart';
import 'package:acho_aplication/ui/verificar_telefone/verificar_telefone_viewmodel.dart';

class _AutenticacaoTeste extends Fake implements AutenticacaoRepository {
  bool telefoneConfirmado = false;
  String? codigoEnviadoPara;

  @override
  UsuarioAutenticado? get usuarioAtual => UsuarioAutenticado(
        uid: 'usuario-teste',
        email: 'confirmado@exemplo.com',
        nome: 'Nome do cadastro',
        emailVerificado: true,
        telefoneVerificado: telefoneConfirmado ? '+5564999999999' : null,
      );

  @override
  Future<void> solicitarSms({
    required String telefone,
    required void Function(String) codigoEnviado,
    required Future<void> Function() confirmadoAutomaticamente,
    required void Function(Object) erro,
  }) async {
    codigoEnviadoPara = telefone;
    codigoEnviado('codigo-teste');
  }

  @override
  Future<void> confirmarSms(String id, String codigo) async {
    telefoneConfirmado = true;
  }
}

class _UsuariosTeste extends Fake implements UsuarioRepository {
  int gravacoes = 0;
  bool falhar = false;

  @override
  Future<void> concluirCadastro(UsuarioAutenticado usuario) async {
    if (falhar) throw StateError('Firestore indisponível');
    gravacoes++;
  }
}

void main() {
  test('Telefone é informado somente na segunda etapa', () async {
    final autenticacao = _AutenticacaoTeste();
    final usuarios = _UsuariosTeste();
    final viewModel = VerificarTelefoneViewModel(autenticacao, usuarios);

    expect(viewModel.validarTelefone('123'), isNotNull);
    expect(viewModel.validarTelefone('(64) 99999-9999'), isNull);
    await viewModel.enviarCodigo('(64) 99999-9999');

    expect(autenticacao.codigoEnviadoPara, '+5564999999999');
    expect(viewModel.codigoEnviado, isTrue);
    expect(usuarios.gravacoes, 0);
    viewModel.dispose();
  });

  test('Só cria perfil depois de confirmar SMS', () async {
    final autenticacao = _AutenticacaoTeste();
    final usuarios = _UsuariosTeste();
    final viewModel = VerificarTelefoneViewModel(autenticacao, usuarios);

    await viewModel.enviarCodigo('64999999999');
    await viewModel.confirmarCodigo('123456');

    expect(viewModel.confirmado, isTrue);
    expect(usuarios.gravacoes, 1);
    viewModel.dispose();
  });

  test('Falha final não solicita outro SMS', () async {
    final autenticacao = _AutenticacaoTeste();
    final usuarios = _UsuariosTeste()..falhar = true;
    final viewModel = VerificarTelefoneViewModel(autenticacao, usuarios);

    await viewModel.enviarCodigo('64999999999');
    await viewModel.confirmarCodigo('123456');

    expect(autenticacao.telefoneConfirmado, isTrue);
    expect(viewModel.telefoneVinculado, isTrue);
    expect(viewModel.confirmado, isFalse);
    expect(viewModel.erro, contains('perfil'));

    usuarios.falhar = false;
    await viewModel.concluirCadastro();
    expect(viewModel.confirmado, isTrue);
    expect(usuarios.gravacoes, 1);
    viewModel.dispose();
  });

  test('Conta com telefone vinculado pode retomar gravação', () async {
    final autenticacao = _AutenticacaoTeste()..telefoneConfirmado = true;
    final usuarios = _UsuariosTeste();
    final viewModel = VerificarTelefoneViewModel(autenticacao, usuarios);

    await viewModel.verificarSituacao();

    expect(viewModel.confirmado, isTrue);
    expect(usuarios.gravacoes, 1);
    expect(autenticacao.codigoEnviadoPara, isNull);
    viewModel.dispose();
  });
}
