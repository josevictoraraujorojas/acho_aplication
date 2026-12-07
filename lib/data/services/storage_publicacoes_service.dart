import 'dart:typed_data';
import 'package:firebase_storage/firebase_storage.dart';

class StoragePublicacoesService {
  StoragePublicacoesService(this._storage);
  final FirebaseStorage _storage;

  Future<({String url, String caminho})> enviar({
    required String usuarioId,
    required String publicacaoId,
    required String extensao,
    required Uint8List imagem,
  }) async {
    final tipo = extensao == 'png' ? 'image/png'
        : extensao == 'webp' ? 'image/webp' : 'image/jpeg';
    final caminho = 'publicacoes/$usuarioId/$publicacaoId/${DateTime.now().microsecondsSinceEpoch}.$extensao';
    final referencia = _storage.ref(caminho);
    await referencia.putData(imagem, SettableMetadata(contentType: tipo));
    return (url: await referencia.getDownloadURL(), caminho: caminho);
  }

  Future<void> excluir(String caminho) => _storage.ref(caminho).delete();
}
