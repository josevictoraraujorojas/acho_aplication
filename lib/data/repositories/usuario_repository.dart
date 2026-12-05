import '../../domain/models/usuario_autenticado.dart';
import '../../domain/models/usuario_perfil.dart';
import '../services/firestore_usuario_service.dart';

class UsuarioRepository {
  UsuarioRepository(this._service);
  final FirestoreUsuarioService _service;

  Future<UsuarioPerfil?> buscar(String uid) async {
    final dados = await _service.buscar(uid);
    if (dados == null) return null;
    return UsuarioPerfil(
      uid: uid,
      nome: dados['nome'] as String? ?? '',
      email: dados['email'] as String?,
      emailPendente: dados['emailPendente'] as String?,
      telefone: dados['telefone'] as String?,
      telefonePendente: dados['telefonePendente'] as String?,
    );
  }

  Future<void> garantirPerfil(UsuarioAutenticado usuario, {
    String? nome,
    String? telefonePendente,
  }) async {
    if (await _service.buscar(usuario.uid) != null) return;
    await _service.criar(
      uid: usuario.uid,
      nome: (nome ?? usuario.nome ?? '').trim(),
      email: usuario.emailVerificado ? usuario.email : null,
      emailPendente: usuario.emailVerificado ? null : usuario.email,
      telefonePendente: telefonePendente,
    );
  }

  /// Persiste o novo e-mail no campo pendente, sem tratá-lo como verificado.
  /// Caso o perfil esteja ausente, cria-o primeiro com o endereço atual do Auth.
  Future<void> salvarEmailPendente(
    UsuarioAutenticado usuario,
    String novoEmail,
  ) async {
    await garantirPerfil(usuario);
    await _service.atualizarEmailPendente(usuario.uid, novoEmail.trim());
  }

  /// Atualiza o perfil só depois que o Firebase Auth confirmar o endereço.
  Future<void> atualizarEmailVerificado(UsuarioAutenticado usuario) async {
    if (!usuario.emailVerificado || usuario.email.isEmpty) {
      throw StateError('Confirme o novo e-mail antes de salvar o perfil.');
    }
    final perfil = await buscar(usuario.uid);
    if (perfil == null) {
      await garantirPerfil(usuario);
    } else if (perfil.email != usuario.email ||
        perfil.emailPendente != null) {
      await _service.atualizarEmailVerificado(usuario.uid, usuario.email);
    }
  }

  Future<void> salvarTelefoneVerificado(UsuarioAutenticado usuario) async {
    final telefone = usuario.telefoneVerificado;
    if (telefone == null || telefone.isEmpty) {
      throw StateError('O telefone ainda não foi verificado.');
    }
    await _service.confirmarTelefone(usuario.uid, telefone);
  }
}
