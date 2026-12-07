import 'dart:async';
import 'package:flutter/foundation.dart';

import '../../data/repositories/publicacoes_repository.dart';
import '../../domain/models/publicacao.dart';
import '../core/utils/mensagem_erro.dart';

class PrincipalViewModel extends ChangeNotifier {
  PrincipalViewModel(this._publicacoes);

  final PublicacoesRepository _publicacoes;
  List<Publicacao> _recentes = const [];
  bool _carregando = false;
  String? _erro;
  StreamSubscription<List<Publicacao>>? _assinatura;

  List<Publicacao> get recentes => List.unmodifiable(_recentes);
  bool get carregando => _carregando;
  String? get erro => _erro;

  void iniciar() {
    if (_assinatura != null) return;
    _carregando = true;
    _erro = null;
    notifyListeners();
    _assinatura = _publicacoes.observarRecentes(limite: 10).listen(
      (publicacoes) {
        _recentes = publicacoes;
        _carregando = false;
        _erro = null;
        notifyListeners();
      },
      onError: (Object falha) {
        _carregando = false;
        _erro = mensagemErro(falha);
        notifyListeners();
      },
    );
  }

  @override
  void dispose() {
    _assinatura?.cancel();
    super.dispose();
  }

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
