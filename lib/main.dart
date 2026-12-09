import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app/app.dart';
import 'data/repositories/autenticacao_repository.dart';
import 'data/repositories/devolucoes_repository.dart';
import 'data/repositories/publicacoes_repository.dart';
import 'data/repositories/usuario_repository.dart';
import 'data/services/firebase_auth_service.dart';
import 'data/services/firestore_devolucoes_service.dart';
import 'data/services/firestore_publicacoes_service.dart';
import 'data/services/storage_publicacoes_service.dart';
import 'data/services/storage_perfil_service.dart';
import 'data/services/firestore_usuario_service.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    MultiProvider(
      providers: [
        Provider<FirebaseAuthService>(
          create: (_) => FirebaseAuthService(FirebaseAuth.instance),
        ),
        Provider<FirestoreDevolucoesService>(
          create: (_) => FirestoreDevolucoesService(FirebaseFirestore.instance),
        ),
        Provider<DevolucoesRepository>(
          create: (context) => DevolucoesRepository(
            context.read<FirestoreDevolucoesService>(),
          ),
        ),
        Provider<FirestoreUsuarioService>(
          create: (_) => FirestoreUsuarioService(FirebaseFirestore.instance),
        ),
        Provider<FirestorePublicacoesService>(
          create: (_) => FirestorePublicacoesService(FirebaseFirestore.instance),
        ),
        Provider<StoragePublicacoesService>(
          create: (_) => StoragePublicacoesService(FirebaseStorage.instance),
        ),
        Provider<StoragePerfilService>(
          create: (_) => StoragePerfilService(FirebaseStorage.instance),
        ),
        Provider<AutenticacaoRepository>(
          create: (context) => AutenticacaoRepository(
            context.read<FirebaseAuthService>(),
          ),
        ),
        Provider<UsuarioRepository>(
          create: (context) => UsuarioRepository(
            context.read<FirestoreUsuarioService>(),
            context.read<StoragePerfilService>(),
          ),
        ),
        Provider<PublicacoesRepository>(
          create: (context) => PublicacoesRepository(
            context.read<FirestorePublicacoesService>(),
            context.read<StoragePublicacoesService>(),
          ),
        ),
      ],
      child: const AchoApp(),
    ),
  );
}
