import 'package:flutter_test/flutter_test.dart';

import 'package:acho_aplication/data/repositories/autenticacao_repository.dart';
import 'package:acho_aplication/data/repositories/usuario_repository.dart';
import 'package:acho_aplication/domain/models/usuario_autenticado.dart';
import 'package:acho_aplication/ui/cadastro/cadastro_viewmodel.dart';

const _usuario = UsuarioAutenticado(
  uid: 'usuario-teste',
  email: 'teste@exemplo.com',
  emailVerificado: false,
);

class _AuthFake extends Fake implements AutenticacaoRepository {
  _AuthFake(this.eventos, {this.falharEnvio = false});
  final List<String> eventos;
  final bool falharEnvio;

  @override
  Future<UsuarioAutenticado> cadastrar({
    required String nome,
    required String email,
    required String senha,
  }) async {
    eventos.add('criarAuth');
    return _usuario;
  }

  @override
  Future<void> enviarVerificacaoEmail() async {
    eventos.add('enviarEmail');
    if (falharEnvio) throw StateError('falha de envio');
  }

  @override
  Future<void> atualizarNome(String nome) async {
    eventos.add('atualizarNome');
  }
}

class _UsuariosFake extends Fake implements UsuarioRepository {
  _UsuariosFake(this.eventos, {this.falharFirestore = false});
  final List<String> eventos;
  final bool falharFirestore;

  @override
  Future<void> garantirPerfil(
    UsuarioAutenticado usuario, {
    String? nome,
    String? telefonePendente,
  }) async {
    eventos.add('gravarFirestore');
    if (falharFirestore) throw StateError('Firestore indisponível');
  }
}

void main() {
  test('Envia link antes do Firestore e mantém conta mesmo se Firestore falhar',
      () async {
    final eventos = <String>[];
    final vm = CadastroViewModel(
      autenticacaoRepository: _AuthFake(eventos),
      usuarioRepository: _UsuariosFake(eventos, falharFirestore: true),
    )..definirAceiteTermos(true);

    final resultado = await vm.cadastrar(
      nome: 'Ana Silva',
      email: 'teste@exemplo.com',
      telefone: '64999999999',
      senha: 'senhaSegura123',
    );

    expect(resultado?.uid, 'usuario-teste');
    expect(eventos, ['criarAuth', 'enviarEmail', 'atualizarNome', 'gravarFirestore']);
    expect(vm.erro, isNull);
    expect(vm.aviso, contains('perfil'));
    vm.dispose();
  });

  test('Falha no envio de email mantém conta e orienta reenviar link', () async {
    final eventos = <String>[];
    final vm = CadastroViewModel(
      autenticacaoRepository: _AuthFake(eventos, falharEnvio: true),
      usuarioRepository: _UsuariosFake(eventos),
    )..definirAceiteTermos(true);

    final resultado = await vm.cadastrar(
      nome: 'Ana Silva',
      email: 'teste@exemplo.com',
      telefone: '64999999999',
      senha: 'senhaSegura123',
    );

    expect(resultado?.email, 'teste@exemplo.com');
    expect(vm.aviso, contains('Reenviar link'));
    expect(vm.carregando, isFalse);
    vm.dispose();
  });
}
