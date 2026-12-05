import 'package:flutter/foundation.dart';

import '../../data/repositories/publicacoes_repository.dart';
import '../../domain/models/publicacao.dart';
import '../core/utils/mensagem_erro.dart';

enum FiltroPublicacoes { todos, achados, perdidos }

/// Busca local sobre o lote recente retornado pelo Firestore.
/// A paginação e pesquisa de texto em larga escala serão outra etapa.
class BuscarViewModel extends ChangeNotifier {
  BuscarViewModel(this._repositorio);

  final PublicacoesRepository _repositorio;
  List<Publicacao> _publicacoes = const [];
  String _pesquisa = '';
  FiltroPublicacoes _filtro = FiltroPublicacoes.todos;
  String? _erro;
  bool _carregando = false;

  bool get carregando => _carregando;
  String? get erro => _erro;
  String get pesquisa => _pesquisa;
  FiltroPublicacoes get filtro => _filtro;

  List<Publicacao> get resultados {
    final termo = _pesquisa.trim().toLowerCase();
    return List.unmodifiable(_publicacoes.where((publicacao) {
      final correspondeTipo = switch (_filtro) {
        FiltroPublicacoes.todos => true,
        FiltroPublicacoes.achados => publicacao.tipo == TipoPublicacao.achado,
        FiltroPublicacoes.perdidos => publicacao.tipo == TipoPublicacao.perdido,
      };
      final correspondeTexto = termo.isEmpty ||
          publicacao.titulo.toLowerCase().contains(termo) ||
          publicacao.local.toLowerCase().contains(termo);
      return correspondeTipo && correspondeTexto;
    }));
  }

  void pesquisar(String texto) {
    if (_pesquisa == texto) return;
    _pesquisa = texto;
    notifyListeners();
  }

  void definirFiltro(FiltroPublicacoes filtro) {
    if (_filtro == filtro) return;
    _filtro = filtro;
    notifyListeners();
  }

  Future<void> carregar() async {
    if (_carregando) return;
    _carregando = true;
    _erro = null;
    notifyListeners();
    try {
      _publicacoes = await _repositorio.listarRecentes(limite: 40);
    } catch (falha) {
      _erro = mensagemErro(falha);
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }
}
