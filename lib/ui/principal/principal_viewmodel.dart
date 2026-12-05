import 'package:flutter/foundation.dart';

import '../../data/repositories/publicacoes_repository.dart';
import '../../domain/models/publicacao.dart';
import '../core/utils/mensagem_erro.dart';

/// Estado da aba Início: publicação real vinda do Firestore.
class PrincipalViewModel extends ChangeNotifier {
  PrincipalViewModel(this._publicacoes);

  final PublicacoesRepository _publicacoes;
  List<Publicacao> _recentes = const [];
  bool _carregando = false;
  String? _erro;

  List<Publicacao> get recentes => List.unmodifiable(_recentes);
  bool get carregando => _carregando;
  String? get erro => _erro;

  Future<void> carregar() async {
    if (_carregando) return;
    _carregando = true;
    _erro = null;
    notifyListeners();
    try {
      _recentes = await _publicacoes.listarRecentes(limite: 10);
    } catch (falha) {
      _erro = mensagemErro(falha);
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }
}
