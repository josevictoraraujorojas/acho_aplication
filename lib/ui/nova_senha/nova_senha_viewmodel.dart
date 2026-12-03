import 'package:flutter/foundation.dart';

import '../../data/repositories/autenticacao_repository.dart';
import '../core/utils/mensagem_erro.dart';

class NovaSenhaViewModel extends ChangeNotifier {
  NovaSenhaViewModel(this._autenticacao);
  final AutenticacaoRepository _autenticacao;
  bool _carregando = false;
  bool _sucesso = false;
  String? _erro;

  bool get carregando => _carregando;
  bool get sucesso => _sucesso;
  String? get erro => _erro;

  String? validarSenha(String? valor) {
    if (valor == null || valor.isEmpty) return 'Informe uma senha.';
    if (valor.length < 8) return 'Use pelo menos 8 caracteres.';
    return null;
  }

  Future<void> redefinir(String codigo, String senha) async {
    if (_carregando) return;
    _carregando = true;
    _erro = null;
    notifyListeners();
    try {
      await _autenticacao.redefinirSenha(codigo, senha);
      _sucesso = true;
    } catch (e) {
      _erro = mensagemErro(e);
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }
}
