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

void main() {
  test('Converte dados públicos e descarta publicações inválidas', () async {
    final repositorio = PublicacoesRepository(_ServicoPublicacoesTeste(), _StoragePublicacoesTeste());
    final itens = await repositorio.listarRecentes();
    expect(itens, hasLength(1));
    expect(itens.first.titulo, 'Garrafa azul');
    expect(itens.first.tipo, TipoPublicacao.achado);
    expect(itens.first.nomePublicador, 'Ana');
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
