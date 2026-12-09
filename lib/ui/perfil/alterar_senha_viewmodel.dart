import 'package:flutter/foundation.dart';

import '../../data/repositories/autenticacao_repository.dart';
import '../core/utils/mensagem_erro.dart';

class AlterarSenhaViewModel extends ChangeNotifier {
  AlterarSenhaViewModel(this._auth);
  final AutenticacaoRepository _auth;
  bool carregando = false;
  bool _descartado = false;
  String? erro;
  bool get possuiSenha => _auth.usuarioAtual?.possuiSenha ?? false;

  @override
  void dispose() {
    _descartado = true;
    super.dispose();
  }

  void _avisar() {
    if (!_descartado) notifyListeners();
  }

  String? validarNova(String? valor) =>
      (valor?.length ?? 0) < 8 ? 'Use pelo menos 8 caracteres.' : null;

  Future<bool> salvar(String atual, String nova, String confirmacao) async {
    if (carregando) return false;
    if (!possuiSenha || atual.isEmpty || validarNova(nova) != null ||
        nova != confirmacao || nova == atual) {
      erro = 'Confira a senha atual e escolha uma senha nova diferente.';
      _avisar();
      return false;
    }
    carregando = true;
    erro = null;
    _avisar();
    try {
      await _auth.alterarSenha(atual, nova);
      return true;
    } catch (falha) {
      erro = falha is StateError ? falha.message : mensagemErro(falha);
      return false;
    } finally {
      carregando = false;
      _avisar();
    }
  }
}
