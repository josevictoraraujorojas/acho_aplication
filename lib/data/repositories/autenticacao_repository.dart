import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/models/usuario_autenticado.dart';
import '../services/firebase_auth_service.dart';

/// Operações de conta, independentes dos detalhes do Firebase para a UI.
class AutenticacaoRepository {
  AutenticacaoRepository(this._service);

  final FirebaseAuthService _service;

  UsuarioAutenticado? get usuarioAtual {
    final usuario = _service.usuarioAtual;
    return usuario == null ? null : _converter(usuario);
  }

  UsuarioAutenticado _converter(User usuario) => UsuarioAutenticado(
        uid: usuario.uid,
        email: usuario.email ?? '',
        nome: usuario.displayName,
        emailVerificado: usuario.emailVerified,
        telefoneVerificado: usuario.phoneNumber,
        possuiSenha: usuario.providerData.any((p) => p.providerId == 'password'),
      );

  Future<UsuarioAutenticado> cadastrar({
    required String nome,
    required String email,
    required String senha,
  }) async {
    final resposta = await _service.cadastrar(email.trim(), senha);
    // A conta deve ser devolvida antes de executar operações não essenciais,
    // para que uma falha de perfil não bloqueie a verificação de e-mail.
    return _converter(resposta.user!);
  }

  Future<void> atualizarNome(String nome) =>
      _service.atualizarNome(nome.trim());

  Future<UsuarioAutenticado> entrar(String email, String senha) async =>
      _converter((await _service.entrar(email.trim(), senha)).user!);

  Future<UsuarioAutenticado> entrarGoogle() async =>
      _converter((await _service.entrarGoogle()).user!);

  Future<void> enviarVerificacaoEmail() => _service.enviarVerificacaoEmail();

  Future<void> solicitarAlteracaoEmail(String novoEmail) =>
      _service.solicitarAlteracaoEmail(novoEmail.trim());

  Future<bool> conferirEmail() async {
    if (usuarioAtual == null) return false;
    await _service.recarregarUsuario();
    return usuarioAtual?.emailVerificado ?? false;
  }

  Future<void> recuperarSenha(String email) =>
      _service.enviarRecuperacao(email.trim());

  Future<void> redefinirSenha(String codigo, String senha) =>
      _service.redefinirSenha(codigo, senha);

  Future<void> solicitarSms({
    required String telefone,
    required void Function(String) codigoEnviado,
    required Future<void> Function() confirmadoAutomaticamente,
    required void Function(Object) erro,
  }) =>
      _service.enviarSms(
        telefone: telefone,
        codigoEnviado: codigoEnviado,
        confirmadoAutomaticamente: confirmadoAutomaticamente,
        falha: erro,
      );

  Future<void> confirmarSms(String id, String codigo) =>
      _service.confirmarSms(id, codigo);

  Future<void> recarregarUsuario() => _service.recarregarUsuario();

  Future<void> reautenticar({String? senha}) =>
      _service.reautenticar(senha: senha);

  Future<void> alterarSenha(String atual, String nova) =>
      _service.alterarSenha(atual, nova);

  Future<void> solicitarSmsAlteracao({
    required String telefone,
    required void Function(String) codigoEnviado,
    required Future<void> Function(Future<void> Function()) automatico,
    required void Function(Object) erro,
  }) => _service.enviarSmsAlteracao(
    telefone: telefone,
    codigoEnviado: codigoEnviado,
    automatico: automatico,
    falha: erro,
  );

  Future<void> confirmarSmsAlteracao(String id, String codigo) =>
      _service.confirmarSmsAlteracao(id, codigo);

  Future<void> sair() => _service.sair();
}
