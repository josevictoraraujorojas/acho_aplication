import 'package:flutter/foundation.dart';

import '../../data/repositories/autenticacao_repository.dart';
import '../../data/repositories/usuario_repository.dart';
import '../../domain/models/usuario_autenticado.dart';
import '../core/utils/mensagem_erro.dart';

class LoginViewModel extends ChangeNotifier {
  LoginViewModel(this._autenticacao, this._usuarios);

  final AutenticacaoRepository _autenticacao;
  final UsuarioRepository _usuarios;
  bool _carregando = false;
  String? _erro;

  bool get carregando => _carregando;
  String? get erro => _erro;

  Future<UsuarioAutenticado?> entrar(String email, String senha) =>
      _executar(() => _autenticacao.entrar(email, senha));

  Future<UsuarioAutenticado?> entrarGoogle() =>
      _executar(() => _autenticacao.entrarGoogle());

  Future<UsuarioAutenticado?> _executar(
    Future<UsuarioAutenticado> Function() operacao,
  ) async {
    if (_carregando) return null;
    _carregando = true;
    _erro = null;
    notifyListeners();
    try {
      final usuario = await operacao();
      try {
        await _usuarios.garantirPerfil(usuario);
        if (usuario.emailVerificado) {
          // Após novo login, sincroniza um e-mail alterado por link.
          await _usuarios.atualizarEmailVerificado(usuario);
        }
      } catch (_) {
        // Não anula um login válido devido a falhas no Firestore.
        // As regras do Firestore devem permitir a atualização segura.
      }
      return usuario;
    } catch (e) {
      _erro = mensagemErro(e);
      return null;
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }
}
