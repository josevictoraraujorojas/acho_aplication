import 'package:flutter/foundation.dart';

/// Abas da área autenticada, conforme a barra inferior do Figma.
enum AbaPrincipal { inicio, buscar, publicar, avisos, perfil }

/// Guarda somente o estado da navegação principal.
/// Cada tela mantém seu próprio ViewModel e suas responsabilidades.
class NavegacaoPrincipalViewModel extends ChangeNotifier {
  NavegacaoPrincipalViewModel({
    AbaPrincipal abaInicial = AbaPrincipal.inicio,
  })  : _abaSelecionada = abaInicial,
        _abasVisitadas = {abaInicial};

  AbaPrincipal _abaSelecionada;
  final Set<AbaPrincipal> _abasVisitadas;

  AbaPrincipal get abaSelecionada => _abaSelecionada;
  int get indiceSelecionado => _abaSelecionada.index;
  bool abaFoiVisitada(AbaPrincipal aba) => _abasVisitadas.contains(aba);

  /// Identifica a opção tocada no BottomNavigationBar com switch case.
  void selecionarIndice(int indice) {
    switch (indice) {
      case 0:
        selecionarAba(AbaPrincipal.inicio);
      case 1:
        selecionarAba(AbaPrincipal.buscar);
      case 2:
        selecionarAba(AbaPrincipal.publicar);
      case 3:
        selecionarAba(AbaPrincipal.avisos);
      case 4:
        selecionarAba(AbaPrincipal.perfil);
      default:
        return;
    }
  }

  void selecionarAba(AbaPrincipal aba) {
    if (_abaSelecionada == aba) return;
    _abaSelecionada = aba;
    _abasVisitadas.add(aba);
    notifyListeners();
  }
}
