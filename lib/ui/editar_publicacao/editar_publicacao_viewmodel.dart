import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import '../../data/repositories/autenticacao_repository.dart';
import '../../data/repositories/publicacoes_repository.dart';
import '../../domain/models/publicacao.dart';
import '../core/utils/mensagem_erro.dart';

class EditarPublicacaoViewModel extends ChangeNotifier {
  EditarPublicacaoViewModel(this._repositorio, this._autenticacao, this._id);
  final PublicacoesRepository _repositorio;
  final AutenticacaoRepository _autenticacao;
  final String _id;

  Publicacao? publicacao;
  Uint8List? imagem;
  String? extensao;
  bool carregando = false;
  bool salvando = false;
  String? erro;
  DateTime data = DateTime.now();

  Future<void> carregar() async {
    carregando = true; erro = null; publicacao = null; notifyListeners();
    try {
      final item = await _repositorio.buscarPorId(_id);
      if (item == null || item.usuarioId != _autenticacao.usuarioAtual?.uid) {
        throw StateError('Publicação indisponível para edição.');
      }
      if (item.emDevolucao) {
        throw StateError('Encerre a devolução em andamento antes de editar.');
      }
      if (item.status != 'ativo') {
        throw StateError('Reative a publicação antes de editar.');
      }
      publicacao = item;
      data = item.data ?? item.criadoEm;
    } catch (falha) {
      erro = falha is StateError ? falha.message : mensagemErro(falha);
    } finally { carregando = false; notifyListeners(); }
  }

  void alterarData(DateTime valor) { data = valor; notifyListeners(); }

  Future<void> selecionarImagem() async {
    if (salvando) return;
    try {
      final arquivo = await ImagePicker().pickImage(
        source: ImageSource.gallery, maxWidth: 1600,
        maxHeight: 1600, imageQuality: 80);
      if (arquivo == null) return;
      final ext = arquivo.name.split('.').last.toLowerCase();
      if (!{'jpg', 'jpeg', 'png', 'webp'}.contains(ext)) {
        throw StateError('Escolha uma imagem JPG, PNG ou WebP.');
      }
      final bytes = await arquivo.readAsBytes();
      if (bytes.isEmpty || bytes.length > 5 * 1024 * 1024) {
        throw StateError('A imagem deve ter até 5 MB.');
      }
      imagem = bytes;
      extensao = ext;
      erro = null;
    } catch (falha) {
      erro = falha is StateError ? falha.message : mensagemErro(falha);
    }
    notifyListeners();
  }

  Future<bool> salvar(String titulo, String local, String descricao) async {
    if (salvando || publicacao == null || publicacao!.status != 'ativo') {
      erro = 'Reative a publicação antes de editar.';
      notifyListeners();
      return false;
    }
    salvando = true; erro = null; notifyListeners();
    try {
      final uid = _autenticacao.usuarioAtual?.uid;
      if (uid == null) throw StateError('Entre na sua conta.');
      await _repositorio.editar(
        publicacao: publicacao!, usuarioId: uid,
        titulo: titulo.trim(), local: local.trim(),
        descricao: descricao.trim(), data: data,
        novaImagem: imagem, extensao: extensao);
      return true;
    } catch (falha) {
      erro = falha is StateError ? falha.message : mensagemErro(falha);
      return false;
    } finally { salvando = false; notifyListeners(); }
  }
}
