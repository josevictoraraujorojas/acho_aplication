import 'package:cloud_firestore/cloud_firestore.dart';

class FirestorePublicacoesService {
  FirestorePublicacoesService(this._banco);
  final FirebaseFirestore _banco;

  CollectionReference<Map<String, dynamic>> get _colecao =>
      _banco.collection('publicacoes');

  String novoId() => _colecao.doc().id;

  Future<void> criar(String id, Map<String, dynamic> dados) =>
      _colecao.doc(id).set({...dados, 'criadoEm': FieldValue.serverTimestamp(),
        'atualizadoEm': FieldValue.serverTimestamp()});

  Future<void> atualizar(String id, Map<String, dynamic> dados) =>
      _colecao.doc(id).update({
        ...dados,
        'atualizadoEm': FieldValue.serverTimestamp(),
      });

  Future<void> atualizarStatus(String id, String status) {
    final campos = <String, dynamic>{
      'status': status,
      if (status == 'ativo') 'cicloDevolucao': FieldValue.increment(1),
      'atualizadoEm': FieldValue.serverTimestamp(),
      'devolvidoEm': status == 'devolvido'
          ? FieldValue.serverTimestamp()
          : FieldValue.delete(),
    };
    return _colecao.doc(id).update(campos);
  }

  Future<void> excluir(String id) => _colecao.doc(id).delete();

  Stream<List<Map<String, dynamic>>> observarRecentes({int limite = 40}) {
    return _colecao
        .where('status', isEqualTo: 'ativo')
        .orderBy('criadoEm', descending: true)
        .limit(limite)
        .snapshots()
        .map((resultado) => resultado.docs.map(_dados).toList());
  }

  Future<List<Map<String, dynamic>>> listarRecentes({int limite = 40}) async {
    final resultado = await _colecao.where('status', isEqualTo: 'ativo')
        .orderBy('criadoEm', descending: true)
        .limit(limite).get();
    return resultado.docs.map(_dados).toList();
  }

  Future<List<Map<String, dynamic>>> listarDoUsuario(String usuarioId) async {
    final resultado = await _colecao.where('usuarioId', isEqualTo: usuarioId)
        .get();
    final itens = resultado.docs.map(_dados).toList();
    itens.sort((a, b) {
      final dataA = a['criadoEm'] as DateTime?;
      final dataB = b['criadoEm'] as DateTime?;
      return (dataB ?? DateTime(1970)).compareTo(dataA ?? DateTime(1970));
    });
    return itens;
  }

  Future<int> contarDoUsuario(String usuarioId) async {
    final resultado = await _colecao.where('usuarioId', isEqualTo: usuarioId)
        .count().get();
    return resultado.count ?? 0;
  }

  Future<Map<String, dynamic>?> buscarPorId(String id) async {
    final documento = await _colecao.doc(id).get();
    return documento.exists ? _dados(documento) : null;
  }

  Map<String, dynamic> _dados(
    DocumentSnapshot<Map<String, dynamic>> documento,
  ) {
    final dados = documento.data() ?? <String, dynamic>{};
    return {
      ...dados,
      'id': documento.id,
      'criadoEm': dados['criadoEm'] is Timestamp
          ? (dados['criadoEm'] as Timestamp).toDate() : null,
      'data': dados['data'] is Timestamp
          ? (dados['data'] as Timestamp).toDate() : null,
      'devolvidoEm': dados['devolvidoEm'] is Timestamp
          ? (dados['devolvidoEm'] as Timestamp).toDate() : null,
    };
  }
}
