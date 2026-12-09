import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';

class StoragePerfilService {
  StoragePerfilService(this._storage);
  final FirebaseStorage _storage;

  static const _limite = 5 * 1024 * 1024;

  Reference _referencia(String uid) => _storage.ref('perfis/$uid/foto');

  Future<Uint8List?> buscar(String uid) async {
    try {
      return await _referencia(uid).getData(_limite);
    } on FirebaseException catch (erro) {
      if (erro.code == 'object-not-found') return null;
      rethrow;
    }
  }

  Future<void> salvar(String uid, Uint8List imagem, String extensao) async {
    if (imagem.isEmpty || imagem.length > _limite) {
      throw StateError('Selecione uma imagem de até 5 MB.');
    }
    final tipo = switch (extensao) {
      'jpg' || 'jpeg' => 'image/jpeg',
      'png' => 'image/png',
      'webp' => 'image/webp',
      _ => throw StateError('Selecione uma imagem JPG, PNG ou WebP.'),
    };
    await _referencia(uid).putData(imagem, SettableMetadata(contentType: tipo));
  }
}
