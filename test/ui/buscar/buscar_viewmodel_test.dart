import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:acho_aplication/data/repositories/publicacoes_repository.dart';
import 'package:acho_aplication/domain/models/publicacao.dart';
import 'package:acho_aplication/ui/buscar/buscar_viewmodel.dart';

class _PublicacoesTeste extends Fake implements PublicacoesRepository {
  _PublicacoesTeste(this.publicacoes);

  final List<Publicacao> publicacoes;
  final controlador = StreamController<List<Publicacao>>.broadcast();

  @override
  Stream<List<Publicacao>> observarRecentes({int limite = 40}) => controlador.stream;

  @override
  Future<List<Publicacao>> listarRecentes({int limite = 40}) async =>
      publicacoes.take(limite).toList();
}

void main() {
  final publicacoes = [
    Publicacao(
      id: 'garrafa',
      titulo: 'Garrafa azul',
      descricao: 'Garrafa encontrada',
      local: 'Biblioteca',
      tipo: TipoPublicacao.achado,
      criadoEm: DateTime(2026, 12, 1),
      usuarioId: 'u1',
      nomePublicador: 'Ana',
    ),
    Publicacao(
      id: 'mochila',
      titulo: 'Mochila verde',
      descricao: 'Mochila perdida',
      local: 'Pátio principal',
      tipo: TipoPublicacao.perdido,
      criadoEm: DateTime(2026, 12, 2),
      usuarioId: 'u2',
      nomePublicador: 'Bruno',
    ),
  ];

  test('Recebe mudanças ao vivo e retira devolvidos dos resultados', () async {
    final repositorio = _PublicacoesTeste(publicacoes);
    final viewModel = BuscarViewModel(repositorio);
    viewModel.iniciar();

    repositorio.controlador.add(publicacoes);
    await Future<void>.delayed(Duration.zero);
    expect(viewModel.resultados, hasLength(2));

    repositorio.controlador.add([
      publicacoes.first,
      Publicacao(
        id: 'mochila',
        titulo: 'Mochila verde',
        descricao: 'Mochila perdida',
        local: 'Pátio principal',
        tipo: TipoPublicacao.perdido,
        criadoEm: DateTime(2026, 12, 2),
        usuarioId: 'u2',
        nomePublicador: 'Bruno',
        status: 'devolvido',
      ),
    ]);
    await Future<void>.delayed(Duration.zero);
    expect(viewModel.resultados.map((item) => item.id), ['garrafa']);

    repositorio.controlador.add(publicacoes);
    await Future<void>.delayed(Duration.zero);
    expect(viewModel.resultados, hasLength(2));
    viewModel.dispose();
    await repositorio.controlador.close();
  });

  test('Carrega publicações e filtra por nome e local', () async {
    final viewModel = BuscarViewModel(_PublicacoesTeste(publicacoes));
    await viewModel.carregar();

    expect(viewModel.resultados, hasLength(2));

    viewModel.pesquisar('BIBLIOTECA');
    expect(viewModel.resultados.single.id, 'garrafa');

    viewModel.pesquisar('mochila');
    expect(viewModel.resultados.single.id, 'mochila');

    viewModel.dispose();
  });

  test('Filtros de achados e perdidos preservam a pesquisa', () async {
    final viewModel = BuscarViewModel(_PublicacoesTeste(publicacoes));
    await viewModel.carregar();

    viewModel.definirFiltro(FiltroPublicacoes.achados);
    expect(viewModel.resultados.single.id, 'garrafa');

    viewModel.definirFiltro(FiltroPublicacoes.perdidos);
    expect(viewModel.resultados.single.id, 'mochila');

    viewModel.pesquisar('garrafa');
    expect(viewModel.resultados, isEmpty);

    viewModel.dispose();
  });
}
