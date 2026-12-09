import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import '../../data/repositories/autenticacao_repository.dart';
import '../../data/repositories/usuario_repository.dart';
import '../core/utils/mensagem_erro.dart';

class EditarPerfilViewModel extends ChangeNotifier {
  EditarPerfilViewModel(this._auth, this._usuarios);
  final AutenticacaoRepository _auth;
  final UsuarioRepository _usuarios;
  final _seletor = ImagePicker();
  bool carregando = false;
  bool emailEnviado = false;
  bool _descartado = false;
  String? erro;
  Uint8List? foto;
  String? _extensao;

  bool get possuiSenha => _auth.usuarioAtual?.possuiSenha ?? false;

  String get nome => _auth.usuarioAtual?.nome ?? '';
  String get email => _auth.usuarioAtual?.email ?? '';
  String get telefone => _auth.usuarioAtual?.telefoneVerificado ?? '';

  @override
  void dispose() {
    _descartado = true;
    super.dispose();
  }

  void _avisar() {
    if (!_descartado) notifyListeners();
  }

  String? validarNome(String? valor) {
    final texto = valor?.trim() ?? '';
    return texto.isEmpty || texto.length > 120
        ? 'Informe um nome de até 120 caracteres.' : null;
  }

  String? validarEmail(String? valor) =>
      RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(valor?.trim() ?? '')
          ? null : 'Informe um e-mail válido.';

  String normalizarTelefone(String valor) {
    final digitos = valor.replaceAll(RegExp(r'\D'), '');
    final nacional = digitos.startsWith('55') && digitos.length == 13
        ? digitos.substring(2) : digitos;
    return '+55$nacional';
  }

  String? validarTelefone(String? valor) =>
      RegExp(r'^\+55\d{11}$').hasMatch(normalizarTelefone(valor ?? ''))
          ? null : 'Informe um celular com DDD e 11 dígitos.';

  Future<void> carregarFoto() async {
    final uid = _auth.usuarioAtual?.uid;
    if (uid == null || carregando) return;
    carregando = true;
    _avisar();
    try {
      foto = await _usuarios.buscarFoto(uid);
    } catch (falha) {
      erro = mensagemErro(falha);
    } finally {
      carregando = false;
      _avisar();
    }
  }

  Future<void> selecionarFoto() async {
    if (carregando) return;
    carregando = true;
    erro = null;
    _avisar();
    try {
      final arquivo = await _seletor.pickImage(source: ImageSource.gallery,
        maxWidth: 800, maxHeight: 800, imageQuality: 80);
      if (arquivo == null) return;
      final ext = arquivo.name.split('.').last.toLowerCase();
      if (!{'jpg','jpeg','png','webp'}.contains(ext)) {
        throw StateError('Selecione uma imagem JPG, PNG ou WebP.');
      }
      final bytes = await arquivo.readAsBytes();
      if (bytes.isEmpty || bytes.length > 5 * 1024 * 1024) {
        throw StateError('Selecione uma imagem de até 5 MB.');
      }
      foto = bytes;
      _extensao = ext;
    } catch (falha) {
      erro = falha is StateError ? falha.message : mensagemErro(falha);
    } finally {
      carregando = false;
      _avisar();
    }
  }

  Future<bool> salvar(String novoNome, String novoEmail, {
    String? senha, bool confirmarIdentidade = false,
  }) async {
    if (carregando) return false;
    final usuario = _auth.usuarioAtual;
    if (usuario == null) return false;
    carregando = true;
    erro = null;
    emailEnviado = false;
    _avisar();
    try {
      if (validarNome(novoNome) != null || validarEmail(novoEmail) != null) {
        throw StateError('Confira o nome e o e-mail.');
      }
      if (novoEmail.trim().toLowerCase() != usuario.email.toLowerCase() ||
          confirmarIdentidade) {
        await _auth.reautenticar(senha: senha);
      }
      if (novoNome.trim() != nome) await _auth.atualizarNome(novoNome.trim());
      await _auth.recarregarUsuario();
      final atual = _auth.usuarioAtual;
      if (atual == null || atual.uid != usuario.uid) {
        throw StateError('Sua sessão terminou. Entre novamente.');
      }
      await _usuarios.concluirCadastro(atual);
      if (foto != null && _extensao != null) {
        await _usuarios.salvarFoto(atual.uid, foto!, _extensao!);
        _extensao = null;
      }
      if (novoEmail.trim().toLowerCase() != atual.email.toLowerCase()) {
        await _auth.solicitarAlteracaoEmail(novoEmail.trim());
        emailEnviado = true;
      }
      return true;
    } catch (falha) {
      erro = falha is StateError ? falha.message : mensagemErro(falha);
      return false;
    } finally {
      carregando = false;
      _avisar();
    }
  }
}
