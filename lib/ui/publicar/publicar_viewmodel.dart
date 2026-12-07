import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import '../../data/repositories/autenticacao_repository.dart';
import '../../data/repositories/publicacoes_repository.dart';
import '../../domain/models/publicacao.dart';
import '../core/utils/mensagem_erro.dart';

class PublicarViewModel extends ChangeNotifier {
  PublicarViewModel(this._publicacoes, this._autenticacao);
  final PublicacoesRepository _publicacoes;
  final AutenticacaoRepository _autenticacao;
  final ImagePicker _seletor = ImagePicker();

  TipoPublicacao tipo = TipoPublicacao.achado;
  Uint8List? imagem;
  String? extensao;
  DateTime data = DateTime.now();
  bool publicando = false;
  String? erro;

  void alterarTipo(TipoPublicacao valor) { tipo = valor; notifyListeners(); }
  void alterarData(DateTime valor) { data = valor; notifyListeners(); }

  Future<void> selecionarImagem() async {
    if (publicando) return;
    try {
      final arquivo = await _seletor.pickImage(source: ImageSource.gallery,
        maxWidth: 1600, maxHeight: 1600, imageQuality: 80);
      if (arquivo == null) return;
      final ext = arquivo.name.split('.').last.toLowerCase();
      if (!{'jpg','jpeg','png','webp'}.contains(ext)) {
        throw StateError('Selecione uma imagem JPG, PNG ou WebP.');
      }
      final bytes = await arquivo.readAsBytes();
      if (bytes.isEmpty || bytes.length > 5 * 1024 * 1024) {
        throw StateError('A imagem deve ter até 5 MB.');
      }
      imagem = bytes; extensao = ext; erro = null;
    } catch (falha) {
      erro = falha is StateError ? falha.message : mensagemErro(falha);
    }
    notifyListeners();
  }

  void removerImagem() { if (!publicando) { imagem = null; extensao = null; notifyListeners(); } }

  Future<bool> salvar(String titulo, String local, String descricao) async {
    if (publicando) return false;
    final usuario = _autenticacao.usuarioAtual;
    if (usuario == null || !usuario.emailVerificado ||
        usuario.telefoneVerificado == null) {
      erro = 'Confirme sua conta antes de publicar.';
      notifyListeners();
      return false;
    }
    if (imagem == null || extensao == null) {
      erro = 'Adicione uma foto do objeto.';
      notifyListeners();
      return false;
    }
    publicando = true; erro = null; notifyListeners();
    try {
      await _publicacoes.criar(
        usuarioId: usuario.uid,
        nomePublicador: (usuario.nome ?? '').trim().isEmpty
          ? 'Membro da comunidade' : usuario.nome!.trim(),
        titulo: titulo.trim(), local: local.trim(), descricao: descricao.trim(),
        tipo: tipo, data: data, imagem: imagem!, extensao: extensao!);
      imagem = null; extensao = null; data = DateTime.now();
      return true;
    } catch (falha) {
      erro = falha is StateError ? falha.message : mensagemErro(falha);
      return false;
    } finally { publicando = false; notifyListeners(); }
  }
}
