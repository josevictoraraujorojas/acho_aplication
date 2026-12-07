import 'dart:async';
import 'package:flutter/foundation.dart';

import '../../data/repositories/publicacoes_repository.dart';
import '../../domain/models/publicacao.dart';
import '../core/utils/mensagem_erro.dart';

enum FiltroPublicacoes { todos, achados, perdidos }

class BuscarViewModel extends ChangeNotifier {
  BuscarViewModel(this._repositorio);

  final PublicacoesRepository _repositorio;
  List<Publicacao> _publicacoes = const [];
  String _pesquisa = '';
  FiltroPublicacoes _filtro = FiltroPublicacoes.todos;
  String? _erro;
  bool _carregando = false;
  StreamSubscription<List<Publicacao>>? _assinatura;

  bool get carregando => _carregando;
  String? get erro => _erro;
  String get pesquisa => _pesquisa;
  FiltroPublicacoes get filtro => _filtro;

  List<Publicacao> get resultados {
    final termo = _pesquisa.trim().toLowerCase();
    return List.unmodifiable(
      _publicacoes.where((publicacao) {
        if (publicacao.status != 'ativo') return false;
        final correspondeTipo = switch (_filtro) {
          FiltroPublicacoes.todos => true,
          FiltroPublicacoes.achados => publicacao.tipo == TipoPublicacao.achado,
          FiltroPublicacoes.perdidos =>
            publicacao.tipo == TipoPublicacao.perdido,
        };
        final correspondeTexto =
            termo.isEmpty ||
            publicacao.titulo.toLowerCase().contains(termo) ||
            publicacao.local.toLowerCase().contains(termo);
        return correspondeTipo && correspondeTexto;
      }),
    );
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

  void iniciar() {
    if (_assinatura != null) return;
    _carregando = true;
    _erro = null;
    notifyListeners();
    _assinatura = _repositorio.observarRecentes(limite: 40).listen(
      (publicacoes) {
        _publicacoes = publicacoes;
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
      _publicacoes = await _repositorio.listarRecentes(limite: 40);
    } catch (falha) {
      _erro = mensagemErro(falha);
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }
}
