import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:acho_aplication/app/app.dart';
import 'package:acho_aplication/data/repositories/autenticacao_repository.dart';
import 'package:acho_aplication/data/repositories/usuario_repository.dart';

class AutenticacaoFake extends Fake implements AutenticacaoRepository {}
class UsuariosFake extends Fake implements UsuarioRepository {}

/// Dependências substituídas para testar a UI sem acessar o Firebase.
Widget appDeTeste() => MultiProvider(
      providers: [
        Provider<AutenticacaoRepository>(
          create: (_) => AutenticacaoFake(),
        ),
        Provider<UsuarioRepository>(
          create: (_) => UsuariosFake(),
        ),
      ],
      child: const AchoApp(),
    );
