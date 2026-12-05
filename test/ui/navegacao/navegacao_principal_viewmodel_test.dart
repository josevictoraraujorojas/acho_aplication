import 'package:flutter_test/flutter_test.dart';

import 'package:acho_aplication/ui/navegacao/navegacao_principal_viewmodel.dart';

void main() {
  test('switch case seleciona corretamente todas as cinco abas', () {
    final navegacao = NavegacaoPrincipalViewModel();
    final estadosEsperados = [
      AbaPrincipal.inicio,
      AbaPrincipal.buscar,
      AbaPrincipal.publicar,
      AbaPrincipal.avisos,
      AbaPrincipal.perfil,
    ];

    for (var indice = 0; indice < estadosEsperados.length; indice++) {
      navegacao.selecionarIndice(indice);
      expect(navegacao.abaSelecionada, estadosEsperados[indice]);
      expect(navegacao.indiceSelecionado, indice);
      expect(navegacao.abaFoiVisitada(estadosEsperados[indice]), isTrue);
    }

    navegacao.selecionarIndice(99);
    expect(navegacao.abaSelecionada, AbaPrincipal.perfil);
    navegacao.dispose();
  });

  test('trocar de aba mantém registro das telas visitadas', () {
    final navegacao = NavegacaoPrincipalViewModel();
    expect(navegacao.abaFoiVisitada(AbaPrincipal.inicio), isTrue);
    expect(navegacao.abaFoiVisitada(AbaPrincipal.perfil), isFalse);

    navegacao.selecionarAba(AbaPrincipal.perfil);
    navegacao.selecionarAba(AbaPrincipal.inicio);

    expect(navegacao.abaFoiVisitada(AbaPrincipal.perfil), isTrue);
    expect(navegacao.abaSelecionada, AbaPrincipal.inicio);
    navegacao.dispose();
  });
}
