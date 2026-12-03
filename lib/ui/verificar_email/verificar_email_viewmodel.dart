import 'package:flutter/foundation.dart';

import '../../data/repositories/autenticacao_repository.dart';
import '../core/utils/mensagem_erro.dart';

class VerificarEmailViewModel extends ChangeNotifier {
  VerificarEmailViewModel(this._autenticacao);
  final AutenticacaoRepository _autenticacao;

  bool _carregando = false;
  bool _verificado = false;
  String? _erro;

  bool get carregando => _carregando;
  bool get verificado => _verificado;
  String? get erro => _erro;
  String get email => _autenticacao.usuarioAtual?.email ?? '';

  Future<bool> conferir() async {
    if (_carregando) return false;
    _carregando = true;
    _erro = null;
    notifyListeners();
    try {
      _verificado = await _autenticacao.conferirEmail();
      if (!_verificado) {
        _erro = 'Confirme seu e-mail pelo link recebido e verifique novamente.';
      }
      return _verificado;
    } catch (e) {
      _erro = mensagemErro(e);
      return false;
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }

  Future<void> sair() => _autenticacao.sair();

  Future<void> reenviar() async {
    if (_carregando) return;
    _carregando = true;
    _erro = null;
    notifyListeners();
    try {
      await _autenticacao.enviarVerificacaoEmail();
    } catch (e) {
      _erro = mensagemErro(e);
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }
}
