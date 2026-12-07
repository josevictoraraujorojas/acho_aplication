import 'package:flutter_test/flutter_test.dart';

import 'package:acho_aplication/data/repositories/autenticacao_repository.dart';
import 'package:acho_aplication/data/repositories/publicacoes_repository.dart';
import 'package:acho_aplication/domain/models/publicacao.dart';
import 'package:acho_aplication/domain/models/usuario_autenticado.dart';
import 'package:acho_aplication/ui/detalhes_objeto/detalhes_objeto_viewmodel.dart';

class _ContaTeste extends Fake implements AutenticacaoRepository {
  @override
  UsuarioAutenticado get usuarioAtual => const UsuarioAutenticado(
        uid: 'usuario-atual',
        email: 'usuario@exemplo.com',
        emailVerificado: true,
        telefoneVerificado: '+5564999999999',
      );
}

class _PublicacoesTeste extends Fake implements PublicacoesRepository {
  _PublicacoesTeste(this.publicacao);

  final Publicacao publicacao;

  @override
  Future<Publicacao?> buscarPorId(String id) async => publicacao;
}

Publicacao _anuncio({
  required String autor,
  TipoPublicacao tipo = TipoPublicacao.achado,
  String status = 'ativo',
}) =>
    Publicacao(
      id: 'anuncio',
      titulo: 'Chave encontrada',
      descricao: '',
      local: 'Biblioteca',
      tipo: tipo,
      criadoEm: DateTime(2026, 12, 7),
      usuarioId: autor,
      nomePublicador: 'Estudante',
      status: status,
    );

void main() {
  test('Não permite solicitar devolução do próprio anúncio', () async {
    final viewModel = DetalhesObjetoViewModel(
      _PublicacoesTeste(_anuncio(autor: 'usuario-atual')),
      _ContaTeste(),
      'anuncio',
    );
    await viewModel.carregar();
    expect(viewModel.podeSolicitarDevolucao, isFalse);
    viewModel.dispose();
  });

  test('Permite solicitar anúncio encontrado e ativo de outra pessoa', () async {
    final viewModel = DetalhesObjetoViewModel(
      _PublicacoesTeste(_anuncio(autor: 'outra-pessoa')),
      _ContaTeste(),
      'anuncio',
    );
    await viewModel.carregar();
    expect(viewModel.podeSolicitarDevolucao, isTrue);
    viewModel.dispose();
  });

  test('Não permite solicitar anúncio devolvido nem anúncio de perda', () async {
    for (final anuncio in [
      _anuncio(autor: 'outra-pessoa', status: 'devolvido'),
      _anuncio(autor: 'outra-pessoa', tipo: TipoPublicacao.perdido),
    ]) {
      final viewModel = DetalhesObjetoViewModel(
        _PublicacoesTeste(anuncio),
        _ContaTeste(),
        'anuncio',
      );
      await viewModel.carregar();
      expect(viewModel.podeSolicitarDevolucao, isFalse);
      viewModel.dispose();
    }
  });
}
