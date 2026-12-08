import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/models/publicacao.dart';
import '../services/firestore_publicacoes_service.dart';
import '../services/storage_publicacoes_service.dart';

class PublicacoesRepository {
  PublicacoesRepository(this._servico, this._storage);
  final FirestorePublicacoesService _servico;
  final StoragePublicacoesService _storage;

  Stream<List<Publicacao>> observarRecentes({int limite = 40}) =>
      _servico.observarRecentes(limite: limite).map(
        (documentos) => documentos.map(_converter).whereType<Publicacao>().toList(),
      );

  Future<List<Publicacao>> listarRecentes({int limite = 40}) async =>
      (await _servico.listarRecentes(limite: limite))
          .map(_converter).whereType<Publicacao>().toList();

  Future<List<Publicacao>> listarDoUsuario(String usuarioId) async =>
      (await _servico.listarDoUsuario(usuarioId))
          .map(_converter).whereType<Publicacao>().toList();

  Future<int> contarDoUsuario(String usuarioId) =>
      _servico.contarDoUsuario(usuarioId);

  Future<Publicacao?> buscarPorId(String id) async =>
      _converter(await _servico.buscarPorId(id));

  Future<void> criar({
    required String usuarioId,
    required String nomePublicador,
    required String titulo,
    required String local,
    required String descricao,
    required TipoPublicacao tipo,
    required DateTime data,
    required Uint8List imagem,
    required String extensao,
  }) async {
    _validar(titulo, local, descricao, data);
    final id = _servico.novoId();
    final foto = await _storage.enviar(
      usuarioId: usuarioId, publicacaoId: id,
      extensao: extensao, imagem: imagem);
    try {
      await _servico.criar(id, {
        'usuarioId': usuarioId,
        'nomePublicador': nomePublicador,
        'titulo': titulo,
        'local': local,
        'descricao': descricao,
        'tipo': tipo.name,
        'data': Timestamp.fromDate(data),
        'imagemUrl': foto.url,
        'imagemCaminho': foto.caminho,
        'status': 'ativo',
      });
    } catch (_) {
      try { await _storage.excluir(foto.caminho); } catch (_) {}
      rethrow;
    }
  }

  Future<void> editar({
    required Publicacao publicacao,
    required String usuarioId,
    required String titulo,
    required String local,
    required String descricao,
    required DateTime data,
    Uint8List? novaImagem,
    String? extensao,
  }) async {
    if (publicacao.usuarioId != usuarioId) {
      throw StateError('Você só pode editar suas publicações.');
    }
    if (publicacao.emDevolucao) {
      throw StateError('Encerre a devolução em andamento antes de editar.');
    }
    if (publicacao.status != 'ativo') {
      throw StateError('Reative a publicação antes de editar.');
    }
    final atual = await buscarPorId(publicacao.id);
    if (atual == null || atual.usuarioId != usuarioId ||
        atual.status != 'ativo' || atual.emDevolucao) {
      throw StateError('Esta publicação não está mais disponível para edição.');
    }
    _validar(titulo, local, descricao, data);
    final campos = <String, dynamic>{
      'titulo': titulo,
      'local': local,
      'descricao': descricao,
      'data': Timestamp.fromDate(data),
    };
    String? novoCaminho;
    if (novaImagem != null) {
      if (extensao == null) {
        throw StateError('Formato de imagem inválido.');
      }
      final foto = await _storage.enviar(
        usuarioId: usuarioId, publicacaoId: publicacao.id,
        extensao: extensao, imagem: novaImagem);
      campos['imagemUrl'] = foto.url;
      campos['imagemCaminho'] = foto.caminho;
      novoCaminho = foto.caminho;
    }
    try {
      await _servico.atualizar(publicacao.id, campos);
    } catch (_) {
      if (novoCaminho != null) {
        try { await _storage.excluir(novoCaminho); } catch (_) {}
      }
      rethrow;
    }
    if (novoCaminho != null && publicacao.imagemCaminho != null) {
      try { await _storage.excluir(publicacao.imagemCaminho!); } catch (_) {}
    }
  }

  Future<void> atualizarStatus(Publicacao publicacao, String usuarioId,
      String status) async {
    if (publicacao.usuarioId != usuarioId) {
      throw StateError('Você só pode alterar suas publicações.');
    }
    if (!{'ativo', 'devolvido'}.contains(status) ||
        publicacao.status == status) {
      throw StateError('Transição de status inválida.');
    }
    final atual = await buscarPorId(publicacao.id);
    if (atual == null || atual.usuarioId != usuarioId ||
        atual.status != publicacao.status || atual.emDevolucao) {
      throw StateError('O status da publicação mudou. Atualize seus anúncios.');
    }
    await _servico.atualizarStatus(publicacao.id, status);
  }

  Future<String?> excluir(Publicacao publicacao, String usuarioId) async {
    if (publicacao.usuarioId != usuarioId) {
      throw StateError('Você só pode excluir suas publicações.');
    }
    if (publicacao.status != 'ativo') {
      throw StateError('Publicações devolvidas não podem ser excluídas.');
    }
    final atual = await buscarPorId(publicacao.id);
    if (atual == null || atual.usuarioId != usuarioId ||
        atual.status != 'ativo' || atual.emDevolucao) {
      throw StateError('Esta publicação não está mais disponível para exclusão.');
    }

    await _servico.excluir(atual.id);

    final caminho = atual.imagemCaminho;
    if (caminho != null && caminho.isNotEmpty) {
      try {
        await _storage.excluir(caminho);
      } catch (_) {
        return 'Publicação excluída, mas não foi possível remover a foto do Storage.';
      }
    }
    return null;
  }

  void _validar(String titulo, String local, String descricao, DateTime data) {
    if (titulo.isEmpty || titulo.length > 120 ||
        local.isEmpty || local.length > 180 || descricao.length > 1500) {
      throw StateError('Preencha os campos com tamanhos válidos.');
    }
    if (data.isAfter(DateTime.now().add(const Duration(days: 1)))) {
      throw StateError('A data não pode ser futura.');
    }
  }

  Publicacao? _converter(Map<String, dynamic>? dados) {
    if (dados == null) return null;
    final id = dados['id'];
    final titulo = dados['titulo'];
    final local = dados['local'];
    final criadoEm = dados['criadoEm'];
    final tipo = dados['tipo'];
    if (id is! String || titulo is! String || local is! String ||
        criadoEm is! DateTime || (tipo != 'achado' && tipo != 'perdido') ||
        titulo.trim().isEmpty) return null;
    return Publicacao(
      id: id, titulo: titulo.trim(),
      descricao: (dados['descricao'] as String?)?.trim() ?? '',
      local: local.trim(),
      tipo: tipo == 'achado' ? TipoPublicacao.achado : TipoPublicacao.perdido,
      criadoEm: criadoEm,
      usuarioId: (dados['usuarioId'] as String?) ?? '',
      nomePublicador: (dados['nomePublicador'] as String?)?.trim() ?? 'Membro da comunidade',
      imagemUrl: (dados['imagemUrl'] as String?)?.trim(),
      imagemCaminho: (dados['imagemCaminho'] as String?)?.trim(),
      data: dados['data'] is DateTime ? dados['data'] as DateTime : null,
      devolvidoEm: dados['devolvidoEm'] is DateTime
          ? dados['devolvidoEm'] as DateTime : null,
      status: dados['status'] == 'devolvido' ? 'devolvido' : 'ativo',
      solicitacaoAprovadaId: dados['solicitacaoAprovadaId'] as String?,
    );
  }
}
