import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreDevolucoesService {
  FirestoreDevolucoesService(this._banco);
  final FirebaseFirestore _banco;

  CollectionReference<Map<String, dynamic>> get _solicitacoes =>
      _banco.collection('solicitacoes_devolucao');

  CollectionReference<Map<String, dynamic>> get _publicacoes =>
      _banco.collection('publicacoes');

  CollectionReference<Map<String, dynamic>> get _contatos =>
      _banco.collection('contatos_devolucao');

  Future<String> solicitar({
    required String publicacaoId,
    required String solicitanteId,
    required String mensagem,
    required String telefoneVerificado,
  }) async {
    final documento = await _publicacoes.doc(publicacaoId).get();
    final publicacao = documento.data();
    if (publicacao == null ||
        publicacao['status'] != 'ativo' ||
        publicacao['tipo'] != 'achado' ||
        publicacao['solicitacaoAprovadaId'] != null ||
        publicacao['usuarioId'] == solicitanteId) {
      throw StateError('Este objeto não está disponível para solicitação.');
    }
    final perfil = await _banco.collection('usuarios').doc(solicitanteId).get();
    final nome = perfil.data()?['nome'];
    if (nome is! String) {
      throw StateError('Não foi possível localizar seu perfil.');
    }
    final ciclo = publicacao['cicloDevolucao'] as int? ?? 0;
    final id = '${publicacaoId}_${ciclo}_$solicitanteId';
    final existentes = await _solicitacoes
        .where('solicitanteId', isEqualTo: solicitanteId)
        .get(const GetOptions(source: Source.server));
    if (existentes.docs.any((item) => item.id == id)) {
      throw StateError('Você já enviou uma solicitação para este objeto. Confira a aba Avisos.');
    }
    final lote = _banco.batch();
    lote.set(_solicitacoes.doc(id), {
      'publicacaoId': publicacaoId,
      'publicadorId': publicacao['usuarioId'],
      'solicitanteId': solicitanteId,
      'tituloPublicacao': publicacao['titulo'],
      'nomeSolicitante': nome,
      'mensagem': mensagem,
      'cicloDevolucao': ciclo,
      'status': 'pendente',
      'criadoEm': FieldValue.serverTimestamp(),
      'atualizadoEm': FieldValue.serverTimestamp(),
    });
    lote.set(_contatos.doc(id), {'telefoneSolicitante': telefoneVerificado});
    await lote.commit();
    return id;
  }

  Stream<List<Map<String, dynamic>>> observarRecebidas(String usuarioId) =>
      _observar('publicadorId', usuarioId);

  Stream<List<Map<String, dynamic>>> observarEnviadas(String usuarioId) =>
      _observar('solicitanteId', usuarioId);

  Stream<List<Map<String, dynamic>>> _observar(
    String campo,
    String usuarioId,
  ) =>
      _solicitacoes.where(campo, isEqualTo: usuarioId).snapshots().map(
        (resultado) => resultado.docs.map(_dados).toList(),
      );

  Stream<Map<String, dynamic>?> observarPorId(String id) =>
      _solicitacoes.doc(id).snapshots().map(
        (documento) => documento.exists ? _dados(documento) : null,
      );

  Future<void> aprovar({
    required String id,
    required String publicadorId,
    required String telefone,
  }) async {
    await _banco.runTransaction((transacao) async {
      final referencia = _solicitacoes.doc(id);
      final solicitacao = (await transacao.get(referencia)).data();
      if (solicitacao == null ||
          solicitacao['publicadorId'] != publicadorId ||
          solicitacao['status'] != 'pendente') {
        throw StateError('Esta solicitação não pode ser aprovada.');
      }
      final referenciaPublicacao =
          _publicacoes.doc(solicitacao['publicacaoId'] as String);
      final publicacao = (await transacao.get(referenciaPublicacao)).data();
      if (publicacao == null ||
          publicacao['usuarioId'] != publicadorId ||
          publicacao['status'] != 'ativo' ||
          publicacao['tipo'] != 'achado' ||
          publicacao['solicitacaoAprovadaId'] != null ||
          (publicacao['cicloDevolucao'] ?? 0) != solicitacao['cicloDevolucao']) {
        throw StateError('O objeto não está mais disponível para aprovação.');
      }
      transacao.update(referencia, {
        'status': 'aprovada',
        'atualizadoEm': FieldValue.serverTimestamp(),
      });
      transacao.update(referenciaPublicacao, {
        'solicitacaoAprovadaId': id,
        'atualizadoEm': FieldValue.serverTimestamp(),
      });
      transacao.update(_contatos.doc(id), {'telefonePublicador': telefone});
    });
  }

  Future<void> recusar(String id) => _encerrarPendente(id, 'recusada');

  Future<void> cancelarPendente(String id) => _encerrarPendente(id, 'cancelada');

  Future<void> _encerrarPendente(String id, String status) async {
    final lote = _banco.batch();
    lote.update(_solicitacoes.doc(id), {
      'status': status,
      'atualizadoEm': FieldValue.serverTimestamp(),
    });
    lote.delete(_contatos.doc(id));
    await lote.commit();
  }

  Future<String?> buscarContato(String id, {required bool publicador}) async {
    final documento = await _contatos.doc(id).get(
      const GetOptions(source: Source.server),
    );
    return documento.data()?[publicador ? 'telefoneSolicitante' : 'telefonePublicador'] as String?;
  }

  Future<void> confirmarEntrega(String id, String publicadorId) =>
      _encerrarAprovada(id, publicadorId, entregar: true);

  Future<void> cancelarAprovada(String id, String publicadorId) =>
      _encerrarAprovada(id, publicadorId, entregar: false);

  Future<void> _encerrarAprovada(
    String id,
    String publicadorId, {
    required bool entregar,
  }) async {
    await _banco.runTransaction((transacao) async {
      final referencia = _solicitacoes.doc(id);
      final solicitacao = (await transacao.get(referencia)).data();
      if (solicitacao == null ||
          solicitacao['publicadorId'] != publicadorId ||
          solicitacao['status'] != 'aprovada') {
        throw StateError('Esta solicitação não pode ser encerrada.');
      }
      final referenciaPublicacao =
          _publicacoes.doc(solicitacao['publicacaoId'] as String);
      final publicacao = (await transacao.get(referenciaPublicacao)).data();
      if (publicacao == null ||
          publicacao['solicitacaoAprovadaId'] != id ||
          publicacao['status'] != 'ativo') {
        throw StateError('A publicação não corresponde à solicitação.');
      }
      transacao.update(referencia, {
        'status': entregar ? 'entregue' : 'cancelada',
        'atualizadoEm': FieldValue.serverTimestamp(),
      });
      transacao.update(referenciaPublicacao, {
        'solicitacaoAprovadaId': FieldValue.delete(),
        'atualizadoEm': FieldValue.serverTimestamp(),
        if (entregar) 'status': 'devolvido',
        if (entregar) 'devolvidoEm': FieldValue.serverTimestamp(),
      });
      transacao.delete(_contatos.doc(id));
    });
  }

  Map<String, dynamic> _dados(
    DocumentSnapshot<Map<String, dynamic>> documento,
  ) {
    final dados = documento.data()!;
    return {
      ...dados,
      'id': documento.id,
      'criadoEm': (dados['criadoEm'] as Timestamp?)?.toDate(),
      'atualizadoEm': (dados['atualizadoEm'] as Timestamp?)?.toDate(),
    };
  }
}
