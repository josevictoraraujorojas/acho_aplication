import '../../domain/models/publicacao.dart';
import '../services/firestore_publicacoes_service.dart';

/// Fonte de dados das publicações abertas à comunidade.
class PublicacoesRepository {
  PublicacoesRepository(this._servico);
  final FirestorePublicacoesService _servico;

  Future<List<Publicacao>> listarRecentes({int limite = 40}) async {
    final dados = await _servico.listarRecentes(limite: limite);
    final publicacoes = <Publicacao>[];
    for (final documento in dados) {
      final publicacao = _converter(documento);
      if (publicacao != null) publicacoes.add(publicacao);
    }
    return publicacoes;
  }

  Future<int> contarDoUsuario(String usuarioId) =>
      _servico.contarDoUsuario(usuarioId);

  Future<Publicacao?> buscarPorId(String id) async =>
      _converter(await _servico.buscarPorId(id));

  Publicacao? _converter(Map<String, dynamic>? dados) {
    if (dados == null) return null;
    final id = dados['id'];
    final titulo = dados['titulo'];
    final local = dados['local'];
    final criadoEm = dados['criadoEm'];
    final tipo = dados['tipo'];

    // Dados incompletos não devem aparecer como uma publicação fictícia.
    if (id is! String || titulo is! String || local is! String ||
        criadoEm is! DateTime || (tipo != 'achado' && tipo != 'perdido') ||
        titulo.trim().isEmpty) {
      return null;
    }
    return Publicacao(
      id: id,
      titulo: titulo.trim(),
      descricao: (dados['descricao'] as String?)?.trim() ?? '',
      local: local.trim(),
      tipo: tipo == 'achado' ? TipoPublicacao.achado : TipoPublicacao.perdido,
      criadoEm: criadoEm,
      usuarioId: (dados['usuarioId'] as String?) ?? '',
      nomePublicador: (dados['nomePublicador'] as String?)?.trim() ?? 'Membro da comunidade',
      imagemUrl: (dados['imagemUrl'] as String?)?.trim(),
    );
  }
}
