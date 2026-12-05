import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:acho_aplication/data/repositories/autenticacao_repository.dart';
import 'package:acho_aplication/domain/models/usuario_autenticado.dart';
import 'package:acho_aplication/ui/verificar_email/verificar_email_viewmodel.dart';

class _AutenticacaoTeste extends Fake implements AutenticacaoRepository {
  final List<String> operacoes = [];
  String emailAtual = 'errado@exemplo.com';
  bool emailConfirmado = false;
  bool sessaoExpirada = false;
  String uid = 'usuario-teste';

  @override
  UsuarioAutenticado? get usuarioAtual => UsuarioAutenticado(
        uid: uid,
        email: emailAtual,
        emailVerificado: emailConfirmado,
      );

  @override
  Future<void> solicitarAlteracaoEmail(String novoEmail) async {
    operacoes.add('solicitar:$novoEmail');
  }

  @override
  Future<void> enviarVerificacaoEmail() async {
    operacoes.add('reenviar-original');
  }

  @override
  Future<bool> conferirEmail() async {
    operacoes.add('conferir');
    if (sessaoExpirada) {
      throw FirebaseAuthException(code: 'user-token-expired');
    }
    return emailConfirmado;
  }

  @override
  Future<UsuarioAutenticado> entrar(String email, String senha) async {
    operacoes.add('autenticar:$email');
    if (senha != 'senhaSegura123') {
      throw FirebaseAuthException(code: 'wrong-password');
    }
    sessaoExpirada = false;
    emailAtual = email;
    return usuarioAtual!;
  }

  @override
  Future<void> sair() async {
    operacoes.add('sair');
  }
}

void main() {
  test('Alteração solicita link sem tocar no Firestore', () async {
    final autenticacao = _AutenticacaoTeste();
    final viewModel = VerificarEmailViewModel(autenticacao);

    expect(viewModel.validarNovoEmail(''), isNotNull);
    expect(viewModel.validarNovoEmail('invalido'), isNotNull);
    expect(viewModel.validarNovoEmail('ERRADO@exemplo.com'), isNotNull);
    expect(await viewModel.alterarEmail('certo@exemplo.com'), isTrue);
    expect(viewModel.emailPendente, 'certo@exemplo.com');
    expect(autenticacao.emailAtual, 'errado@exemplo.com');
    viewModel.dispose();
  });

  test('Reenvia ao novo endereço pendente', () async {
    final autenticacao = _AutenticacaoTeste();
    final viewModel = VerificarEmailViewModel(autenticacao);

    await viewModel.alterarEmail('certo@exemplo.com');
    expect(await viewModel.reenviar(), isTrue);
    expect(autenticacao.operacoes, [
      'solicitar:certo@exemplo.com',
      'solicitar:certo@exemplo.com',
    ]);
    viewModel.dispose();
  });

  test('E-mail não verificado não permite continuar', () async {
    final autenticacao = _AutenticacaoTeste();
    final viewModel = VerificarEmailViewModel(autenticacao);

    await viewModel.alterarEmail('certo@exemplo.com');
    expect(await viewModel.conferir(), isFalse);
    expect(viewModel.verificado, isFalse);
    viewModel.dispose();
  });

  test('Sessão expirada pode ser retomada na mesma tela', () async {
    final autenticacao = _AutenticacaoTeste()..emailConfirmado = true;
    final viewModel = VerificarEmailViewModel(autenticacao);

    await viewModel.alterarEmail('certo@exemplo.com');
    autenticacao.sessaoExpirada = true;
    expect(await viewModel.conferir(), isFalse);
    expect(viewModel.requerNovoLogin, isTrue);

    expect(await viewModel.concluirCadastroComEmailCorrigido(
      emailCorrigido: 'certo@exemplo.com',
      senha: 'senhaSegura123',
    ), isTrue);
    expect(viewModel.verificado, isTrue);
    expect(viewModel.emailPendente, isNull);
    expect(autenticacao.operacoes, contains('autenticar:certo@exemplo.com'));
    viewModel.dispose();
  });

  test('UID diferente não conclui outra conta', () async {
    final autenticacao = _AutenticacaoTeste();
    final viewModel = VerificarEmailViewModel(autenticacao);
    await viewModel.alterarEmail('certo@exemplo.com');
    autenticacao.uid = 'outro-usuario';

    expect(await viewModel.concluirCadastroComEmailCorrigido(
      emailCorrigido: 'certo@exemplo.com',
      senha: 'senhaSegura123',
    ), isFalse);
    expect(autenticacao.operacoes, contains('sair'));
    viewModel.dispose();
  });

  test('Não aceita confirmação do endereço antigo após pedir correção',
      () async {
    final autenticacao = _AutenticacaoTeste()..emailConfirmado = true;
    final viewModel = VerificarEmailViewModel(autenticacao);
    await viewModel.alterarEmail('certo@exemplo.com');

    expect(await viewModel.conferir(), isFalse);
    expect(viewModel.verificado, isFalse);
    viewModel.dispose();
  });
}
