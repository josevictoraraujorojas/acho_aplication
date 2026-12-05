import 'package:flutter/foundation.dart';

import '../../data/repositories/autenticacao_repository.dart';
import '../../data/repositories/publicacoes_repository.dart';
import '../../data/repositories/usuario_repository.dart';
import '../../domain/models/usuario_autenticado.dart';
import '../../domain/models/usuario_perfil.dart';
import '../core/utils/mensagem_erro.dart';

/// Coordena a leitura do perfil privado e o encerramento da sessão.
/// A View não importa nem acessa Firebase Auth ou Firestore diretamente.
class PerfilViewModel extends ChangeNotifier {
  PerfilViewModel(
    this._autenticacao,
    this._usuarios,
    this._publicacoes,
  );

  final AutenticacaoRepository _autenticacao;
  final UsuarioRepository _usuarios;
  final PublicacoesRepository _publicacoes;

  UsuarioPerfil? _perfil;
  bool _carregando = false;
  bool _saindo = false;
  int? _quantidadePublicacoes;
  String? _erro;

  UsuarioAutenticado? get usuario => _autenticacao.usuarioAtual;
  UsuarioPerfil? get perfil => _perfil;
  bool get carregando => _carregando;
  bool get saindo => _saindo;
  String? get erro => _erro;
  int? get quantidadePublicacoes => _quantidadePublicacoes;

  String get nome {
    final nomePerfil = _perfil?.nome.trim() ?? '';
    if (nomePerfil.isNotEmpty) return nomePerfil;
    final nomeAuth = usuario?.nome?.trim() ?? '';
    return nomeAuth.isNotEmpty ? nomeAuth : 'Membro do Achô';
  }

  String? get telefoneVerificado => usuario?.telefoneVerificado;

  Future<void> carregar() async {
    if (_carregando || _saindo) return;
    final usuarioAtual = usuario;
    if (usuarioAtual == null) {
      _erro = 'Sua sessão terminou. Entre novamente.';
      notifyListeners();
      return;
    }

    _carregando = true;
    _erro = null;
    notifyListeners();

    try {
      _perfil = await _usuarios.buscar(usuarioAtual.uid);
    } catch (falha) {
      _erro = mensagemErro(falha);
    }

    try {
      _quantidadePublicacoes = await _publicacoes.contarDoUsuario(
        usuarioAtual.uid,
      );
    } catch (_) {
      // Não inventar uma contagem quando não for possível consultá-la.
      _quantidadePublicacoes = null;
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }

  Future<bool> sairDaConta() async {
    if (_saindo) return false;
    _saindo = true;
    _erro = null;
    notifyListeners();
    try {
      await _autenticacao.sair();
      _perfil = null;
      _quantidadePublicacoes = null;
      return true;
    } catch (falha) {
      _erro = mensagemErro(falha);
      return false;
    } finally {
      _saindo = false;
      notifyListeners();
    }
  }
}
