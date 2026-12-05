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
      if (usuario.emailVerificado && usuario.telefoneVerificado != null) {
        try {
          await _usuarios.concluirCadastro(usuario);
        } catch (_) {}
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
