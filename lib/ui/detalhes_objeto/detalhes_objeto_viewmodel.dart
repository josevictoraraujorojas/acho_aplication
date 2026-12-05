import 'package:flutter/foundation.dart';

import '../../data/repositories/publicacoes_repository.dart';
import '../../domain/models/publicacao.dart';
import '../core/utils/mensagem_erro.dart';

class DetalhesObjetoViewModel extends ChangeNotifier {
  DetalhesObjetoViewModel(this._repositorio, this._id);
  final PublicacoesRepository _repositorio;
  final String _id;

  Publicacao? _publicacao;
  bool _carregando = false;
  String? _erro;

  Publicacao? get publicacao => _publicacao;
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
