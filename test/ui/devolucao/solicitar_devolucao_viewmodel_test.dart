import 'package:flutter_test/flutter_test.dart';

import 'package:acho_aplication/data/repositories/autenticacao_repository.dart';
import 'package:acho_aplication/data/repositories/devolucoes_repository.dart';
import 'package:acho_aplication/domain/models/publicacao.dart';
import 'package:acho_aplication/domain/models/usuario_autenticado.dart';
import 'package:acho_aplication/ui/devolucao/solicitar_devolucao_viewmodel.dart';

class _ContaTeste extends Fake implements AutenticacaoRepository {
  @override
  UsuarioAutenticado get usuarioAtual => const UsuarioAutenticado(
    uid: 'solicitante',
    email: 'teste@example.com',
    emailVerificado: true,
    telefoneVerificado: '+5500000000000',
  );
}

class _DevolucoesTeste extends Fake implements DevolucoesRepository {
  int envios = 0;
  bool falhar = false;

  @override
  Future<String> solicitar({
    required String publicacaoId,
    required String solicitanteId,
    required String mensagem,
    required String telefoneVerificado,
    required bool autorizaContato,
  }) async {
    envios++;
    if (falhar) throw StateError('Solicitação indisponível.');
    expect(autorizaContato, isTrue);
    expect(publicacaoId, 'objeto');
    expect(solicitanteId, 'solicitante');
    return 'objeto_0_solicitante';
  }
}

Publicacao _publicacao({String autor = 'publicador', String status = 'ativo'}) =>
    Publicacao(
      id: 'objeto',
      titulo: 'Garrafa',
      descricao: '',
      local: 'Biblioteca',
      tipo: TipoPublicacao.achado,
      criadoEm: DateTime(2026, 12, 7),
      usuarioId: autor,
      nomePublicador: 'Publicador',
      status: status,
    );

void main() {
  test('Exige mensagem, confirmação e autorização antes de enviar', () async {
    final repositorio = _DevolucoesTeste();
    final vm = SolicitarDevolucaoViewModel(
      repositorio, _ContaTeste(), _publicacao(),
    );
    addTearDown(vm.dispose);
    expect(await vm.enviar(), isNull);
    vm.alterarMensagem('Descrição para comprovar a propriedade');
    vm.confirmarPropriedade(true);
    expect(vm.podeEnviar, isFalse);
    expect(await vm.enviar(), isNull);
    vm.autorizarContato(true);
    expect(vm.podeEnviar, isTrue);
    expect(await vm.enviar(), 'objeto_0_solicitante');
    expect(repositorio.envios, 1);
  });

  test('Não permite solicitar objeto próprio ou devolvido', () async {
    for (final item in [
      _publicacao(autor: 'solicitante'),
      _publicacao(status: 'devolvido'),
    ]) {
      final repositorio = _DevolucoesTeste();
      final vm = SolicitarDevolucaoViewModel(repositorio, _ContaTeste(), item);
      addTearDown(vm.dispose);
      vm.alterarMensagem('Descrição do objeto');
      vm.confirmarPropriedade(true);
      vm.autorizarContato(true);
      expect(vm.podeEnviar, isFalse);
      expect(await vm.enviar(), isNull);
      expect(repositorio.envios, 0);
    }
  });

  test('Apresenta falha e permite tentar novamente', () async {
    final repositorio = _DevolucoesTeste()..falhar = true;
    final vm = SolicitarDevolucaoViewModel(
      repositorio, _ContaTeste(), _publicacao(),
    );
    addTearDown(vm.dispose);
    vm.alterarMensagem('Descrição do objeto');
    vm.confirmarPropriedade(true);
    vm.autorizarContato(true);
    expect(await vm.enviar(), isNull);
    expect(vm.erro, 'Solicitação indisponível.');
    expect(vm.enviando, isFalse);
    expect(vm.podeEnviar, isTrue);
  });
}
