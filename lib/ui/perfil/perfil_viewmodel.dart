import 'package:flutter/foundation.dart';

import '../../data/repositories/autenticacao_repository.dart';
import '../../data/repositories/devolucoes_repository.dart';
import '../../domain/models/solicitacao_devolucao.dart';
import '../../data/repositories/publicacoes_repository.dart';
import '../../data/repositories/usuario_repository.dart';
import '../../domain/models/usuario_autenticado.dart';
import '../../domain/models/usuario_perfil.dart';
import '../core/utils/mensagem_erro.dart';

class PerfilViewModel extends ChangeNotifier {
  PerfilViewModel(this._autenticacao, this._usuarios, this._publicacoes, [this._devolucoes]);

  final AutenticacaoRepository _autenticacao;
  final UsuarioRepository _usuarios;
  final PublicacoesRepository _publicacoes;
  final DevolucoesRepository? _devolucoes;
  Uint8List? _foto;
  int? _quantidadeDevolucoes;
  Uint8List? get foto => _foto;
  int? get quantidadeDevolucoes => _quantidadeDevolucoes;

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
      await _autenticacao.recarregarUsuario();
      final atual = usuario;
      if (atual == null || atual.uid != usuarioAtual.uid) {
        throw StateError('Sua sessão terminou. Entre novamente.');
      }
      _perfil = await _usuarios.buscar(atual.uid);
      if (atual.emailVerificado && atual.telefoneVerificado != null &&
          (_perfil == null || _perfil!.email != atual.email ||
           _perfil!.telefone != atual.telefoneVerificado)) {
        await _usuarios.concluirCadastro(atual);
        _perfil = await _usuarios.buscar(atual.uid);
      }
    } catch (falha) {
      _erro = mensagemErro(falha);
    }

    try {
      _foto = await _usuarios.buscarFoto(usuarioAtual.uid);
    } catch (_) {
      _foto = null;
    }
    try {
      final devolucoes = _devolucoes;
      if (devolucoes != null) {
        final listas = await Future.wait([
          devolucoes.observarRecebidas(usuarioAtual.uid).first,
          devolucoes.observarEnviadas(usuarioAtual.uid).first,
        ]);
        _quantidadeDevolucoes = listas.expand((lista) => lista)
            .where((item) => item.status == StatusSolicitacaoDevolucao.entregue)
            .map((item) => item.id).toSet().length;
      }
    } catch (_) {
      _quantidadeDevolucoes = null;
    }
    try {
      _quantidadePublicacoes = await _publicacoes.contarDoUsuario(
        usuarioAtual.uid,
      );
    } catch (_) {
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
      _quantidadeDevolucoes = null;
      _foto = null;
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
