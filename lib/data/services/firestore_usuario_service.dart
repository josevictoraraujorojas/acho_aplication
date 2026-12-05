import 'package:cloud_firestore/cloud_firestore.dart';

/// Armazena exclusivamente perfis com e-mail e telefone verificados.
class FirestoreUsuarioService {
  FirestoreUsuarioService(this._firestore);

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _documento(String uid) =>
      _firestore.collection('usuarios').doc(uid);

  Future<Map<String, dynamic>?> buscar(String uid) async =>
      (await _documento(uid).get()).data();

  Future<void> criarPerfilConfirmado({
    required String uid,
    required String nome,
    required String email,
    required String telefone,
  }) async {
    await _documento(uid).set({
      'uid': uid,
      'nome': nome,
      'email': email,
      'telefone': telefone,
      'criadoEm': FieldValue.serverTimestamp(),
      'atualizadoEm': FieldValue.serverTimestamp(),
    });
  }

  /// Converte um perfil antigo/incompleto para a estrutura definitiva.
  /// Não altera a data original de criação nem a identidade do documento.
  Future<void> atualizarPerfilConfirmado({
    required String uid,
    required String nome,
    required String email,
    required String telefone,
  }) async {
    await _documento(uid).update({
      'nome': nome,
      'email': email,
      'telefone': telefone,
      'emailPendente': FieldValue.delete(),
      'telefonePendente': FieldValue.delete(),
      'atualizadoEm': FieldValue.serverTimestamp(),
    });
  }
}
