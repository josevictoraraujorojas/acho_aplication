import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:acho_aplication/data/repositories/publicacoes_repository.dart';
import 'package:acho_aplication/domain/models/publicacao.dart';
import 'package:acho_aplication/ui/principal/principal_viewmodel.dart';

class _RepositorioTeste extends Fake implements PublicacoesRepository {
  final controlador = StreamController<List<Publicacao>>.broadcast();
  bool cancelado = false;

  @override
  Stream<List<Publicacao>> observarRecentes({int limite = 40}) =>
      controlador.stream.transform(
        StreamTransformer.fromHandlers(
          handleData: (itens, sink) => sink.add(itens),
          handleDone: (sink) {
            cancelado = true;
            sink.close();
          },
        ),
      );
}

Publicacao _publicacao(String titulo) => Publicacao(
  id: titulo,
  titulo: titulo,
  descricao: '',
  local: 'Biblioteca',
  tipo: TipoPublicacao.achado,
  criadoEm: DateTime(2026, 12, 7),
  usuarioId: 'usuario1',
  nomePublicador: 'Ana',
);

void main() {
  test('Publicações recentes acompanham mudanças sem recarregar', () async {
    final repositorio = _RepositorioTeste();
    final viewModel = PrincipalViewModel(repositorio);

    viewModel.iniciar();
    expect(viewModel.carregando, isTrue);

    repositorio.controlador.add([_publicacao('Garrafa')]);
    await Future<void>.delayed(Duration.zero);
    expect(viewModel.recentes.map((item) => item.titulo), ['Garrafa']);
    expect(viewModel.carregando, isFalse);

    repositorio.controlador.add([_publicacao('Chaves'), _publicacao('Garrafa')]);
    await Future<void>.delayed(Duration.zero);
    expect(viewModel.recentes.map((item) => item.titulo), ['Chaves', 'Garrafa']);

    repositorio.controlador.add([]);
    await Future<void>.delayed(Duration.zero);
    expect(viewModel.recentes, isEmpty);

    viewModel.dispose();
    await repositorio.controlador.close();
  });
}
