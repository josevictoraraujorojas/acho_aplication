import 'package:cloud_firestore/cloud_firestore.dart';

/// Leitura de documentos públicos no Firestore.
/// Cadastro, edição e exclusão de publicações serão implementados
/// na etapa de Publicações, com regras próprias de autorização.
class FirestorePublicacoesService {
  FirestorePublicacoesService(this._banco);
  final FirebaseFirestore _banco;

  CollectionReference<Map<String, dynamic>> get _colecao =>
      _banco.collection('publicacoes');

  /// Traz apenas as publicações mais recentes; evita leitura ilimitada.
  Future<List<Map<String, dynamic>>> listarRecentes({
    int limite = 40,
  }) async {
    final resultado = await _colecao
        .orderBy('criadoEm', descending: true)
        .limit(limite)
        .get();
    return resultado.docs.map((documento) => _dados(documento)).toList();
  }

  /// Quantidade real de anúncios de um usuário; não lê documentos privados.
  Future<int> contarDoUsuario(String usuarioId) async {
    final resultado = await _colecao
        .where('usuarioId', isEqualTo: usuarioId)
        .count()
        .get();
    return resultado.count ?? 0;
  }

  Future<Map<String, dynamic>?> buscarPorId(String id) async {
    final documento = await _colecao.doc(id).get();
    if (!documento.exists) return null;
    return _dados(documento);
  }

  Map<String, dynamic> _dados(
    DocumentSnapshot<Map<String, dynamic>> documento,
  ) {
    final dados = documento.data() ?? <String, dynamic>{};
    final criadoEm = dados['criadoEm'];
    return {
      ...dados,
      'id': documento.id,
      'criadoEm': criadoEm is Timestamp ? criadoEm.toDate() : null,
    };
  }
}
