import 'package:flutter/foundation.dart';

import '../../data/repositories/autenticacao_repository.dart';
import '../core/utils/mensagem_erro.dart';

class RecuperarSenhaViewModel extends ChangeNotifier {
  RecuperarSenhaViewModel(this._autenticacao);
  final AutenticacaoRepository _autenticacao;

  bool _carregando = false;
  bool _enviado = false;
  String? _erro;

  bool get carregando => _carregando;
  bool get enviado => _enviado;
  String? get erro => _erro;

  String? validarEmail(String? valor) {
    final email = valor?.trim() ?? '';
    if (email.isEmpty) return 'Informe seu e-mail.';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      return 'Informe um e-mail válido.';
    }
    return null;
  }

  Future<void> enviar(String email) async {
    if (_carregando) return;
    _carregando = true;
    _erro = null;
    notifyListeners();
    try {
      await _autenticacao.recuperarSenha(email);
      _enviado = true;
    } catch (e) {
      _erro = mensagemErro(e);
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }
}
