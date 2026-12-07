import 'package:flutter_test/flutter_test.dart';

import 'package:acho_aplication/data/repositories/publicacoes_repository.dart';
import 'package:acho_aplication/data/services/firestore_publicacoes_service.dart';
import 'package:acho_aplication/data/services/storage_publicacoes_service.dart';
import 'package:acho_aplication/domain/models/publicacao.dart';
import 'package:acho_aplication/ui/core/utils/formatar_data.dart';

class _ServicoPublicacoesTeste extends Fake
    implements FirestorePublicacoesService {
  @override
  Future<List<Map<String, dynamic>>> listarRecentes({int limite = 40}) async => [
        {
          'id': 'achado-1',
          'titulo': 'Garrafa azul',
          'descricao': 'Garrafa encontrada na biblioteca.',
          'local': 'Biblioteca',
          'tipo': 'achado',
          'criadoEm': DateTime(2026, 12, 4, 10, 30),
          'usuarioId': 'usuario1',
          'nomePublicador': 'Ana',
          'imagemUrl': null,
          'status': 'ativo',
        },
        {
          'id': 'incompleto',
          'titulo': 'Sem data',
          'local': 'Biblioteca',
          'tipo': 'achado',
        },
      ];

  @override
  Future<Map<String, dynamic>?> buscarPorId(String id) async =>
      (await listarRecentes()).firstWhere(
        (publicacao) => publicacao['id'] == id,
        orElse: () => <String, dynamic>{},
      );
}

class _StoragePublicacoesTeste extends Fake implements StoragePublicacoesService {}

class _ServicoPublicacoesDevolvidasTeste extends Fake
    implements FirestorePublicacoesService {
  _ServicoPublicacoesDevolvidasTeste(this.instante);
  final DateTime instante;

  @override
  Future<Map<String, dynamic>?> buscarPorId(String id) async => {
    'id': id,
    'titulo': 'Chaves',
    'descricao': '',
    'local': 'Biblioteca',
    'tipo': 'achado',
    'criadoEm': DateTime(2026, 12, 5),
    'usuarioId': 'usuario1',
    'nomePublicador': 'Ana',
    'status': 'devolvido',
    'devolvidoEm': instante,
  };
}

void main() {
  test('Converte dados públicos e descarta publicações inválidas', () async {
    final repositorio = PublicacoesRepository(_ServicoPublicacoesTeste(), _StoragePublicacoesTeste());
    final itens = await repositorio.listarRecentes();
    expect(itens, hasLength(1));
    expect(itens.first.titulo, 'Garrafa azul');
    expect(itens.first.tipo, TipoPublicacao.achado);
    expect(itens.first.nomePublicador, 'Ana');
  });

  test('Registra o instante em que a publicação foi devolvida', () async {
    final instante = DateTime(2026, 12, 7, 14, 30);
    final servico = _ServicoPublicacoesDevolvidasTeste(instante);
    final repositorio = PublicacoesRepository(
      servico, _StoragePublicacoesTeste());
    final publicacao = await repositorio.buscarPorId('devolvida');
    expect(publicacao?.status, 'devolvido');
    expect(publicacao?.devolvidoEm, instante);
  });

  test('Não exclui publicações devolvidas', () async {
    final repositorio = PublicacoesRepository(
      _ServicoPublicacoesTeste(), _StoragePublicacoesTeste());
    final publicacao = Publicacao(
      id: 'devolvida',
      titulo: 'Chaves',
      descricao: '',
      local: 'Biblioteca',
      tipo: TipoPublicacao.achado,
      criadoEm: DateTime(2026, 12, 5),
      usuarioId: 'usuario1',
      nomePublicador: 'Ana',
      status: 'devolvido',
    );

    await expectLater(
      repositorio.excluir(publicacao, 'usuario1'),
      throwsStateError,
    );
  });

  test('Não permite excluir publicações de outra pessoa', () async {
    final repositorio = PublicacoesRepository(
      _ServicoPublicacoesTeste(), _StoragePublicacoesTeste());
    final publicacao = Publicacao(
      id: 'anuncio',
      titulo: 'Chaves',
      descricao: '',
      local: 'Biblioteca',
      tipo: TipoPublicacao.achado,
      criadoEm: DateTime(2026, 12, 5),
      usuarioId: 'usuario1',
      nomePublicador: 'Ana',
    );

    await expectLater(
      repositorio.excluir(publicacao, 'usuario2'),
      throwsStateError,
    );
  });

  test('Formata publicação de hoje e ontem', () {
    final agora = DateTime(2026, 12, 5, 12);
    expect(
      formatarDataPublicacao(DateTime(2026, 12, 5, 10, 30),
          referencia: agora),
      'Hoje · 10h30',
    );
    expect(
      formatarDataPublicacao(DateTime(2026, 12, 4, 16, 15),
          referencia: agora),
      'Ontem · 16h15',
    );
  });
}
