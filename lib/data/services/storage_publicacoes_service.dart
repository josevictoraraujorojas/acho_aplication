import 'dart:typed_data';
import 'package:firebase_storage/firebase_storage.dart';

class StoragePublicacoesService {
  StoragePublicacoesService(this._storage);
  final FirebaseStorage _storage;

  Reference referencia(String uid, String id, String extensao) =>
      _storage.ref('publicacoes/$uid/$id/imagem.$extensao');

  Future<String> enviar(String uid, String id, String extensao, Uint8List bytes) async {
    final tipo = extensao == 'png' ? 'image/png' : extensao == 'webp' ? 'image/webp' : 'image/jpeg';
    final ref = referencia(uid, id, extensao);
    await ref.putData(bytes, SettableMetadata(contentType: tipo));
    return ref.getDownloadURL();
  }

  Future<void> excluir(String caminho) => _storage.ref(caminho).delete();
}
