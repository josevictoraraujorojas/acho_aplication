import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:acho_aplication/app/app.dart';
import 'package:acho_aplication/data/repositories/autenticacao_repository.dart';
import 'package:acho_aplication/data/repositories/usuario_repository.dart';
import 'package:acho_aplication/domain/models/usuario_autenticado.dart';

class AutenticacaoFake extends Fake implements AutenticacaoRepository {
  @override
  UsuarioAutenticado? get usuarioAtual => null;
}

class UsuariosFake extends Fake implements UsuarioRepository {}

/// Dependências substituídas para testar a UI sem acessar o Firebase.
Widget appDeTeste({
  AutenticacaoRepository? autenticacaoRepository,
}) => MultiProvider(
      providers: [
        Provider<AutenticacaoRepository>(
          create: (_) => autenticacaoRepository ?? AutenticacaoFake(),
        ),
        Provider<UsuarioRepository>(
          create: (_) => UsuariosFake(),
        ),
      ],
      child: const AchoApp(),
    );
