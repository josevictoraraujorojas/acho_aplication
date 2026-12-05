import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreUsuarioService {
  FirestoreUsuarioService(this._firestore);
  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      _firestore.collection('usuarios').doc(uid);

  Future<Map<String, dynamic>?> buscar(String uid) async =>
      (await _doc(uid).get()).data();

  Future<void> criar({
    required String uid,
    required String nome,
    required String? email,
    String? emailPendente,
    String? telefonePendente,
  }) async {
    await _doc(uid).set({
      'uid': uid,
      'nome': nome,
      'email': email,
      'emailPendente': emailPendente,
      'telefone': null,
      'telefonePendente': telefonePendente,
      'criadoEm': FieldValue.serverTimestamp(),
      'atualizadoEm': FieldValue.serverTimestamp(),
    });
  }

  /// Guarda apenas o endereço cuja confirmação ainda está pendente.
  Future<void> atualizarEmailPendente(String uid, String novoEmail) async {
    await _doc(uid).update({
      'emailPendente': novoEmail,
      'atualizadoEm': FieldValue.serverTimestamp(),
    });
  }

  /// Promove o endereço confirmado e limpa o valor pendente na mesma operação.
  Future<void> atualizarEmailVerificado(String uid, String novoEmail) async {
    await _doc(uid).update({
      'email': novoEmail,
      'emailPendente': null,
      'atualizadoEm': FieldValue.serverTimestamp(),
    });
  }

  Future<void> confirmarTelefone(String uid, String telefone) async {
    await _doc(uid).update({
      'telefone': telefone,
      'telefonePendente': null,
      'atualizadoEm': FieldValue.serverTimestamp(),
    });
  }
}
