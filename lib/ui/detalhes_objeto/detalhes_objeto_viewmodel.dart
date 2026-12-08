import 'package:flutter/foundation.dart';

import '../../data/repositories/autenticacao_repository.dart';
import '../../data/repositories/publicacoes_repository.dart';
import '../../domain/models/publicacao.dart';
import '../core/utils/mensagem_erro.dart';

class DetalhesObjetoViewModel extends ChangeNotifier {
  DetalhesObjetoViewModel(this._repositorio, this._autenticacao, this._id);
  final PublicacoesRepository _repositorio;
  final String _id;
  final AutenticacaoRepository _autenticacao;

  Publicacao? _publicacao;
  bool _carregando = false;
  String? _erro;

  Publicacao? get publicacao => _publicacao;
  bool get podeSolicitarDevolucao {
    final publicacao = _publicacao;
    final usuarioId = _autenticacao.usuarioAtual?.uid;
    return publicacao != null &&
        usuarioId != null &&
        publicacao.foiAchado &&
        publicacao.status == 'ativo' &&
        !publicacao.emDevolucao &&
        publicacao.usuarioId != usuarioId;
  }
  bool get carregando => _carregando;
  String? get erro => _erro;

  Future<void> carregar() async {
    if (_carregando) return;
    _carregando = true;
    _erro = null;
    notifyListeners();
    try {
      _publicacao = await _repositorio.buscarPorId(_id);
    } catch (falha) {
      _erro = mensagemErro(falha);
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }
}
