import 'dart:typed_data';

import '../../domain/models/usuario_autenticado.dart';
import '../../domain/models/usuario_perfil.dart';
import '../services/firestore_usuario_service.dart';
import '../services/storage_perfil_service.dart';

/// O Firestore recebe o perfil só após confirmar ambos os contatos no Auth.
class UsuarioRepository {
  UsuarioRepository(this._servico, [this._fotos]);

  final FirestoreUsuarioService _servico;
  final StoragePerfilService? _fotos;

  Future<Uint8List?> buscarFoto(String uid) async => await _fotos?.buscar(uid);

  Future<void> salvarFoto(String uid, Uint8List imagem, String extensao) async {
    final fotos = _fotos;
    if (fotos == null) throw StateError('Armazenamento indisponível.');
    await fotos.salvar(uid, imagem, extensao);
  }

  Future<UsuarioPerfil?> buscar(String uid) async {
    final dados = await _servico.buscar(uid);
    if (dados == null) return null;

    final email = dados['email'];
    final telefone = dados['telefone'];
    if (email is! String ||
        email.isEmpty ||
        telefone is! String ||
        telefone.isEmpty) {
      // Perfil legado ainda incompleto: não tratá-lo como concluído.
      return null;
    }

    return UsuarioPerfil(
      uid: uid,
      nome: dados['nome'] is String ? dados['nome'] as String : '',
      email: email,
      telefone: telefone,
    );
  }

  /// Conclui ou retoma o cadastro, preservando o UID do Authentication.
  /// Não cria documentos de perfis para contas não verificadas.
  Future<void> concluirCadastro(UsuarioAutenticado usuario) async {
    final telefone = usuario.telefoneVerificado;
    if (!usuario.emailVerificado ||
        usuario.email.trim().isEmpty ||
        telefone == null ||
        telefone.trim().isEmpty) {
      throw StateError(
        'Confirme o e-mail e o telefone antes de concluir o cadastro.',
      );
    }

    final dadosAtuais = await _servico.buscar(usuario.uid);
    final nomeAutenticacao = (usuario.nome ?? '').trim();
    final nomeAtual = dadosAtuais?['nome'];
    final nome = nomeAutenticacao.isNotEmpty
        ? nomeAutenticacao
        : (nomeAtual is String ? nomeAtual.trim() : '');

    if (dadosAtuais == null) {
      await _servico.criarPerfilConfirmado(
        uid: usuario.uid,
        nome: nome,
        email: usuario.email,
        telefone: telefone,
      );
      return;
    }

    final jaConcluido =
        dadosAtuais['email'] == usuario.email &&
        dadosAtuais['telefone'] == telefone &&
        dadosAtuais['nome'] == nome &&
        !dadosAtuais.containsKey('emailPendente') &&
        !dadosAtuais.containsKey('telefonePendente');

    if (!jaConcluido) {
      await _servico.atualizarPerfilConfirmado(
        uid: usuario.uid,
        nome: nome,
        email: usuario.email,
        telefone: telefone,
      );
    }
  }
}
