import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:acho_aplication/data/repositories/autenticacao_repository.dart';
import 'package:acho_aplication/data/repositories/usuario_repository.dart';
import 'package:acho_aplication/domain/models/usuario_autenticado.dart';
import 'package:acho_aplication/domain/models/usuario_perfil.dart';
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

class _UsuariosTeste extends Fake implements UsuarioRepository {
  final List<String> emailsSincronizados = [];
  bool falhaNaSincronizacao = false;
  String? emailPendenteSalvo;

  @override
  Future<void> salvarEmailPendente(
    UsuarioAutenticado usuario,
    String novoEmail,
  ) async {
    emailPendenteSalvo = novoEmail;
  }

  @override
  Future<UsuarioPerfil?> buscar(String uid) async => UsuarioPerfil(
    uid: uid,
    nome: 'Teste',
    email: null,
    emailPendente: emailPendenteSalvo ?? 'errado@exemplo.com',
  );

  @override
  Future<void> atualizarEmailVerificado(UsuarioAutenticado usuario) async {
    if (falhaNaSincronizacao) throw StateError('Firestore indisponível');
    emailsSincronizados.add(usuario.email);
  }
}

void main() {
  test('Não permite e-mail vazio, inválido nem endereço atual', () async {
    final autenticacao = _AutenticacaoTeste();
    final usuarios = _UsuariosTeste();
    final viewModel = VerificarEmailViewModel(autenticacao, usuarios);

    expect(viewModel.validarNovoEmail(''), isNotNull);
    expect(viewModel.validarNovoEmail('invalido'), isNotNull);
    expect(viewModel.validarNovoEmail('ERRADO@exemplo.com'), isNotNull);
    expect(await viewModel.alterarEmail('certo@exemplo.com'), isTrue);
    expect(viewModel.emailPendente, 'certo@exemplo.com');
    expect(usuarios.emailPendenteSalvo, 'certo@exemplo.com');
    expect(autenticacao.emailAtual, 'errado@exemplo.com');
    viewModel.dispose();
  });

  test('Reenvia o link ao novo endereço pendente', () async {
    final autenticacao = _AutenticacaoTeste();
    final viewModel = VerificarEmailViewModel(autenticacao, _UsuariosTeste());

    await viewModel.alterarEmail('certo@exemplo.com');
    expect(await viewModel.reenviar(), isTrue);
    expect(autenticacao.operacoes, [
      'solicitar:certo@exemplo.com',
      'solicitar:certo@exemplo.com',
    ]);
    viewModel.dispose();
  });

  test('Não libera cadastro se novo e-mail ainda não estiver confirmado', () async {
    final autenticacao = _AutenticacaoTeste();
    final usuarios = _UsuariosTeste();
    final viewModel = VerificarEmailViewModel(autenticacao, usuarios);

    await viewModel.alterarEmail('certo@exemplo.com');
    expect(await viewModel.concluirCadastroComEmailCorrigido(
      emailCorrigido: 'certo@exemplo.com',
      senha: 'senhaSegura123',
    ), isFalse);
    expect(viewModel.verificado, isFalse);
    expect(usuarios.emailsSincronizados, isEmpty);
    viewModel.dispose();
  });

  test('Conclui cadastro com a mesma conta e sincroniza o perfil', () async {
    final autenticacao = _AutenticacaoTeste()..emailConfirmado = true;
    final usuarios = _UsuariosTeste();
    final viewModel = VerificarEmailViewModel(autenticacao, usuarios);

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
    expect(usuarios.emailsSincronizados, ['certo@exemplo.com']);
    expect(autenticacao.operacoes, contains('autenticar:certo@exemplo.com'));
    viewModel.dispose();
  });

  test('Não permite confirmar outra conta com UID diferente', () async {
    final autenticacao = _AutenticacaoTeste();
    final viewModel = VerificarEmailViewModel(autenticacao, _UsuariosTeste());

    await viewModel.alterarEmail('certo@exemplo.com');
    autenticacao.uid = 'outro-usuario';

    expect(await viewModel.concluirCadastroComEmailCorrigido(
      emailCorrigido: 'certo@exemplo.com',
      senha: 'senhaSegura123',
    ), isFalse);
    expect(autenticacao.operacoes, contains('sair'));
    expect(viewModel.erro, contains('outra conta'));
    viewModel.dispose();
  });

  test('Falha no Firestore não cancela e-mail confirmado', () async {
    final autenticacao = _AutenticacaoTeste()
      ..emailAtual = 'certo@exemplo.com'
      ..emailConfirmado = true;
    final usuarios = _UsuariosTeste()..falhaNaSincronizacao = true;
    final viewModel = VerificarEmailViewModel(autenticacao, usuarios);

    expect(await viewModel.conferir(), isTrue);
    expect(viewModel.aviso, contains('sincronizar'));
    expect(viewModel.erro, isNull);
    viewModel.dispose();
  });
  test('Ao recuperar correção pendente, usa o endereço salvo no perfil', () async {
    final autenticacao = _AutenticacaoTeste();
    final usuarios = _UsuariosTeste()
      ..emailPendenteSalvo = 'corrigido@exemplo.com';
    final viewModel = VerificarEmailViewModel(autenticacao, usuarios);

    await viewModel.carregarEmailPendente();

    expect(viewModel.emailPendente, 'corrigido@exemplo.com');
    viewModel.dispose();
  });

  test('Não trata o e-mail inicial como alteração pendente', () async {
    final autenticacao = _AutenticacaoTeste();
    final usuarios = _UsuariosTeste();
    final viewModel = VerificarEmailViewModel(autenticacao, usuarios);

    await viewModel.carregarEmailPendente();

    expect(viewModel.emailPendente, isNull);
    viewModel.dispose();
  });

  test('Não avança com e-mail antigo verificado e correção ainda pendente', () async {
    final autenticacao = _AutenticacaoTeste()..emailConfirmado = true;
    final viewModel = VerificarEmailViewModel(
        autenticacao, _UsuariosTeste());

    expect(await viewModel.alterarEmail('corrigido@exemplo.com'), isTrue);
    expect(await viewModel.conferir(), isFalse);
    expect(viewModel.verificado, isFalse);
    viewModel.dispose();
  });

}
