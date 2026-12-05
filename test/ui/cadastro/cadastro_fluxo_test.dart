import 'package:flutter_test/flutter_test.dart';

import 'package:acho_aplication/data/repositories/autenticacao_repository.dart';
import 'package:acho_aplication/domain/models/usuario_autenticado.dart';
import 'package:acho_aplication/ui/cadastro/cadastro_viewmodel.dart';

const usuarioTeste = UsuarioAutenticado(
  uid: 'usuario-teste',
  email: 'teste@exemplo.com',
  emailVerificado: false,
);

class _AutenticacaoTeste extends Fake implements AutenticacaoRepository {
  _AutenticacaoTeste(this.operacoes, {this.falhaNoEnvio = false});

  final List<String> operacoes;
  final bool falhaNoEnvio;

  @override
  Future<UsuarioAutenticado> cadastrar({
    required String nome,
    required String email,
    required String senha,
  }) async {
    operacoes.add('criarAuth');
    return usuarioTeste;
  }

  @override
  Future<void> enviarVerificacaoEmail() async {
    operacoes.add('enviarEmail');
    if (falhaNoEnvio) throw StateError('falha de envio');
  }

  @override
  Future<void> atualizarNome(String nome) async {
    operacoes.add('atualizarNome');
  }
}

void main() {
  test('Cadastro cria somente no Authentication e envia verificação', () async {
    final operacoes = <String>[];
    final viewModel = CadastroViewModel(
      autenticacaoRepository: _AutenticacaoTeste(operacoes),
    )..definirAceiteTermos(true);

    final usuario = await viewModel.cadastrar(
      nome: 'Ana Silva',
      email: 'teste@exemplo.com',
      senha: 'senhaSegura123',
    );

    expect(usuario?.uid, 'usuario-teste');
    expect(operacoes, ['criarAuth', 'enviarEmail', 'atualizarNome']);
    expect(viewModel.erro, isNull);
    viewModel.dispose();
  });

  test('Falha no envio mantém a conta e orienta reenviar', () async {
    final operacoes = <String>[];
    final viewModel = CadastroViewModel(
      autenticacaoRepository:
          _AutenticacaoTeste(operacoes, falhaNoEnvio: true),
    )..definirAceiteTermos(true);

    final usuario = await viewModel.cadastrar(
      nome: 'Ana Silva',
      email: 'teste@exemplo.com',
      senha: 'senhaSegura123',
    );

    expect(usuario?.email, 'teste@exemplo.com');
    expect(viewModel.aviso, contains('Reenviar link'));
    expect(viewModel.carregando, isFalse);
    viewModel.dispose();
  });
}
