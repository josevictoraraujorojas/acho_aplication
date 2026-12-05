import 'package:flutter_test/flutter_test.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:acho_aplication/data/repositories/autenticacao_repository.dart';
import 'package:acho_aplication/data/repositories/usuario_repository.dart';
import 'package:acho_aplication/domain/models/usuario_autenticado.dart';
import 'package:acho_aplication/ui/verificar_email/verificar_email_viewmodel.dart';

class _AutenticacaoTeste extends Fake implements AutenticacaoRepository {
  final List<String> operacoes = [];
  String emailAtual = 'errado@exemplo.com';
  bool emailConfirmado = false;
  bool sessaoExpirada = false;

  @override
  UsuarioAutenticado? get usuarioAtual => UsuarioAutenticado(
        uid: 'usuario-teste',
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
  Future<void> sair() async {
    operacoes.add('sair');
  }
}

class _UsuariosTeste extends Fake implements UsuarioRepository {
  final List<String> emailsSincronizados = [];
  bool falhaNaSincronizacao = false;

  @override
  Future<void> atualizarEmailVerificado(UsuarioAutenticado usuario) async {
    if (falhaNaSincronizacao) throw StateError('Firestore indisponível');
    emailsSincronizados.add(usuario.email);
  }
}

void main() {
  test('Não permite e-mail vazio, inválido nem endereço atual', () async {
    final autenticacao = _AutenticacaoTeste();
    final vm = VerificarEmailViewModel(autenticacao, _UsuariosTeste());

    expect(vm.validarNovoEmail(''), isNotNull);
    expect(vm.validarNovoEmail('invalido'), isNotNull);
    expect(vm.validarNovoEmail('ERRADO@exemplo.com'), isNotNull);

    expect(await vm.alterarEmail('certo@exemplo.com'), isTrue);
    expect(vm.emailPendente, 'certo@exemplo.com');
    expect(autenticacao.emailAtual, 'errado@exemplo.com');
    expect(autenticacao.operacoes, ['solicitar:certo@exemplo.com']);
    vm.dispose();
  });

  test('Reenvia link ao novo endereço, não ao digitado incorretamente',
      () async {
    final autenticacao = _AutenticacaoTeste();
    final vm = VerificarEmailViewModel(autenticacao, _UsuariosTeste());

    await vm.alterarEmail('certo@exemplo.com');
    expect(await vm.reenviar(), isTrue);

    expect(autenticacao.operacoes, [
      'solicitar:certo@exemplo.com',
      'solicitar:certo@exemplo.com',
    ]);
    vm.dispose();
  });

  test('Sincroniza o Firestore só depois da confirmação do novo e-mail',
      () async {
    final autenticacao = _AutenticacaoTeste();
    final usuarios = _UsuariosTeste();
    final vm = VerificarEmailViewModel(autenticacao, usuarios);

    await vm.alterarEmail('certo@exemplo.com');
    expect(await vm.conferir(), isFalse);
    expect(usuarios.emailsSincronizados, isEmpty);

    autenticacao.emailAtual = 'certo@exemplo.com';
    autenticacao.emailConfirmado = true;

    expect(await vm.conferir(), isTrue);
    expect(vm.emailPendente, isNull);
    expect(usuarios.emailsSincronizados, ['certo@exemplo.com']);
    vm.dispose();
  });

  test('Falha no Firestore não desfaz e-mail confirmado no Authentication',
      () async {
    final autenticacao = _AutenticacaoTeste()
      ..emailAtual = 'certo@exemplo.com'
      ..emailConfirmado = true;
    final usuarios = _UsuariosTeste()..falhaNaSincronizacao = true;
    final vm = VerificarEmailViewModel(autenticacao, usuarios);

    expect(await vm.conferir(), isTrue);
    expect(vm.aviso, contains('sincronizar'));
    expect(vm.erro, isNull);
    vm.dispose();
  });
  test('Sessão antiga expirada solicita novo login com mesmo usuário', () async {
    final autenticacao = _AutenticacaoTeste();
    final vm = VerificarEmailViewModel(autenticacao, _UsuariosTeste());

    expect(await vm.alterarEmail('certo@exemplo.com'), isTrue);
    autenticacao.sessaoExpirada = true;

    expect(await vm.conferir(), isFalse);
    expect(vm.requerNovoLogin, isTrue);
    expect(vm.erro, contains('sessão'));
    expect(await vm.reenviar(), isFalse);
    expect(autenticacao.operacoes, [
      'solicitar:certo@exemplo.com',
      'conferir',
    ]);

    await vm.prepararNovoLogin();
    expect(autenticacao.operacoes.last, 'sair');
    vm.dispose();
  });

  test('E-mail não verificado mantém acesso bloqueado', () async {
    final autenticacao = _AutenticacaoTeste();
    final vm = VerificarEmailViewModel(autenticacao, _UsuariosTeste());
    expect(await vm.alterarEmail('certo@exemplo.com'), isTrue);

    expect(await vm.conferir(), isFalse);
    expect(vm.verificado, isFalse);
    expect(vm.requerNovoLogin, isFalse);
    expect(vm.erro, contains('entre novamente'));
    vm.dispose();
  });

}

