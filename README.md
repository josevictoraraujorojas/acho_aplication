# Achô — achados e perdidos (Flutter)

Aplicativo Flutter organizado conforme o [guia oficial de arquitetura](https://docs.flutter.dev/app-architecture/guide) (MVVM com Provider). Interface inspirada no protótipo do Achô no Figma.

## Estrutura

```text
lib/
├── main.dart                  # Firebase.initializeApp e injeção de dependências
├── firebase_options.dart      # gerado pelo FlutterFire
├── app/
│   ├── app.dart               # MaterialApp
│   └── app_router.dart        # rotas e Providers das telas
├── domain/models/
│   ├── usuario_autenticado.dart
│   └── usuario_perfil.dart
├── data/
│   ├── services/
│   │   ├── firebase_auth_service.dart
│   │   └── firestore_usuario_service.dart
│   └── repositories/
│       ├── autenticacao_repository.dart
│       └── usuario_repository.dart
└── ui/
    ├── core/                  # tema, widgets e tratamento de erros
    ├── boas_vindas/
    ├── cadastro/
    ├── login/
    ├── recuperar_senha/
    ├── verificar_email/
    ├── verificar_telefone/
    ├── conta_confirmada/
    └── nova_senha/
```

**View** apresenta o formulário e recebe interações. **ViewModel** controla carregamento, validação e comandos. **Repository** coordena dados. **Service** chama o SDK Firebase. Models representam os dados compartilhados. Os Providers dos ViewModels ficam no Router; os serviços/repositórios são fornecidos no `main.dart`.

## Convenções de código

- **Arquitetura:** seguir as responsabilidades MVVM do guia oficial do Flutter. Views não acessam Firebase diretamente; ViewModels dependem de Repositories; Repositories delegam operações aos Services.
- **Nomes:** preferir português para pastas, variáveis, métodos e classes de domínio criadas ou alteradas, por exemplo `verificarTelefone()`, `codigoEnviado`, `UsuarioRepository`. Preservar nomes exigidos pelo Flutter, SDK Firebase e APIs públicas, como `build`, `initState`, `Widget` e `ChangeNotifier`.
- **Mudanças graduais:** renomear identificadores existentes apenas quando o código relacionado for modificado, com testes para evitar quebrar imports, serialização e compatibilidade.

## Retorno do reCAPTCHA no Android

O `MainActivity` em `android/app/src/main/AndroidManifest.xml` **não define `android:taskAffinity=""`**. No FlutterFire, há relato confirmado de que esse atributo podia impedir o retorno do navegador ao aplicativo após a validação reCAPTCHA do Firebase Authentication. A configuração usa a afinidade de tarefa padrão do Android.

Ainda é necessário configurar SHA-1/SHA-256 no Console Firebase e utilizar uma imagem de emulador adequada. Caso o retorno continue falhando, inspecionar os logs e a URL que permanece aberta após o desafio.

## Navegação principal e perfil

A área autenticada utiliza **um único `Scaffold` com `BottomNavigationBar`** em
`ui/navegacao/navegacao_principal_view.dart`.
O `NavegacaoPrincipalViewModel` mantém a aba selecionada e usa `switch case`
para identificar os índices 0–4: Início, Buscar, Publicar, Avisos e Perfil.
A navegação não cria rotas novas para cada toque na barra; um `IndexedStack`
preserva o estado das abas já visitadas e carrega cada tela na primeira visita.

As abas mantêm Views separadas e seus ViewModels independentes:
- Início: `PrincipalView` / `PrincipalViewModel`;
- Buscar: `BuscarView` / `BuscarViewModel`;
- Perfil: `PerfilView` / `PerfilViewModel`;
- Publicar e Avisos: Views independentes com aviso de implementação futura.

**Perfil (Figma):** nome e telefone são obtidos da conta autenticada e do
documento privado `usuarios/{uid}`. A quantidade de publicações é uma contagem
real na coleção `publicacoes`; devoluções aparecem com "—" até essa
funcionalidade ter dados reais. Os atalhos Minhas publicações e Editar perfil
informam que ainda não foram desenvolvidos. Redefinir senha abre a recuperação
por e-mail já existente. A opção **Sair da conta** pede confirmação, executa
`AutenticacaoRepository.sair()` via ViewModel e limpa a navegação autenticada,
retornando às boas-vindas.

O `AppRouter` continua responsável pelas rotas externas (login, cadastro,
detalhe etc.) e pela injeção dos ViewModels com Provider. O Service do
Firebase permanece na camada Data.

## Seção principal (Figma)

Foram implementadas as telas **Início**, **Buscar e filtrar** e **Detalhes do objeto**.
Os resultados são buscados na coleção `publicacoes` do Firestore e
**não são preenchidos com exemplos fictícios**. Se não existirem registros,
aparecerá uma mensagem indicando que ainda não há publicações.

Estrutura dos documentos públicos esperados (coleção `publicacoes`):

```text
publicacoes/{idGeradoPeloFirestore}
  titulo: string
  descricao: string
  local: string
  tipo: "achado" | "perdido"
  usuarioId: string                    # UID do autor
  nomePublicador: string               # somente nome de exibição
  imagemUrl: string | null             # URL de imagem pública, se existir
  criadoEm: timestamp                  # Firestore Timestamp
```

Nunca inclua senha, e-mail, telefone nem informações privadas do usuário em
`publicacoes`. O perfil completo permanece na coleção `usuarios`.

- **Início:** lista até 10 publicações recentes, com opção de atualizar.
- **Buscar:** lista até 40 publicações recentes e filtra localmente por título,
  local e tipo (Todos/Achados/Perdidos). Não é pesquisa global nem paginada.
- **Detalhes:** consulta o documento por ID e mostra os campos públicos.
- **Barra inferior:** Início, Buscar e Perfil funcionam no contêiner compartilhado;
  Publicar e Avisos têm telas próprias de estado pendente.
- **Solicitar devolução:** o botão está presente no detalhe dos achados, mas
  a solicitação será implementada junto às regras de devolução e autorização.

O arquivo `firestore.rules` recebeu regras de **somente leitura** para
`publicacoes`, restrita a contas autenticadas com e-mail e telefone verificados.
**Revise e publique as regras no Firebase antes de testar as consultas.**
Não existem ainda permissões de escrita, pois a tela de Publicar não foi criada.

## Fluxos implementados

- **Cadastro:** nome, e-mail, celular com DDD, senha, confirmação e aceite dos termos. `FirebaseAuth.createUserWithEmailAndPassword` cria a conta e o Firestore salva o perfil em `usuarios/{uid}`. O número digitado fica em `telefonePendente` até o SMS ser confirmado.
- **Login:** e-mail/senha e Google (requer habilitar o provedor Google e configurar as assinaturas Android).
- **Recuperação:** envia e-mail de recuperação pelo Firebase. O link usa a página/ação configurada no Firebase; a rota `/nova-senha` recebe um `oobCode`, mas **deep linking ainda não está conectado** ao link enviado por e-mail.
- **Verificação de e-mail:** Firebase envia **link de confirmação**. O Figma desenha seis campos para um código; o Firebase Auth não gera esse código para verificação de e-mail nesse fluxo. A tela exibe o procedimento real com opção de conferir e reenviar link.
- **Verificação de telefone:** Firebase envia SMS real, recebe código de 6 dígitos e vincula o número à **mesma conta**. Não cria uma segunda conta de telefone. No Web, o Firebase pode solicitar reCAPTCHA.
- **Conta confirmada:** exibe conclusão. O botão volta para a tela inicial de boas-vindas porque a tela principal do Achô ainda não foi implementada.

O app não cria documentos públicos de perfis, objetos ou devoluções nesta etapa. O Cloud Storage já pode estar configurado, mas seu uso será implementado com as publicações.

## Corrigir e-mail digitado incorretamente

Na tela **Verificar e-mail**, o usuário pode tocar em **E-mail incorreto? Alterar e-mail**, informar um endereço válido e solicitar um link para ele.

- `VerificarEmailView`: mostra o campo e o estado da solicitação.
- `VerificarEmailViewModel`: valida e coordena a troca, reenvio e confirmação.
- `AutenticacaoRepository` / `FirebaseAuthService`: executam `verifyBeforeUpdateEmail`. O endereço só é modificado no Firebase Authentication após o usuário abrir o link no novo e-mail.
- `UsuarioRepository` / `FirestoreUsuarioService`: após confirmar o novo e-mail, sincronizam o campo `email` na coleção privada `usuarios/{uid}`.
- `firestore.rules`: permite atualizar apenas o e-mail e a data, desde que `request.auth.token.email_verified` seja verdadeiro e o endereço seja igual ao do Authentication. **Essas regras precisam ser revisadas e publicadas no Firebase Console ou deploy para funcionarem.**

A alteração não cria outra conta e mantém o UID. Se o link da troca ainda estiver pendente, **Reenviar link de verificação** volta a solicitar o link para o novo endereço durante a sessão atual. Se o aplicativo for reiniciado antes da confirmação, informe novamente o novo e-mail para solicitar o link: a alteração pendente não fica gravada no Firestore. Caso o SDK exija autenticação recente, saia e entre novamente com a conta existente.


### Concluir cadastro após corrigir e-mail

O usuário pode corrigir um e-mail digitado incorretamente **na própria tela
de verificação do cadastro**, sem voltar para o login.

1. `verifyBeforeUpdateEmail()` envia um link para o novo endereço.
2. Depois de abrir o link, o usuário toca em **Já confirmei meu e-mail**.
3. A tela de cadastro apresenta os campos **e-mail corrigido** e
   **senha do cadastro**. A senha é solicitada novamente apenas para
   atualizar a sessão, pois o Firebase pode invalidar a sessão anterior.
4. O `VerificarEmailViewModel` autentica temporariamente via
   `AutenticacaoRepository.entrar()` e compara o UID com o da conta
   iniciada no cadastro, sem criar outro usuário.
5. Só avança à etapa de telefone quando `emailVerificado` for verdadeiro.
   O `UsuarioRepository` tenta sincronizar o e-mail no Firestore sem
   bloquear o fluxo em caso de indisponibilidade do banco.

A senha não é armazenada pelo ViewModel nem persistida. Se a conta não
estiver verificada, o formulário continua na mesma tela de cadastro.
Se o usuário reabrir o app após confirmar o link, poderá informar o
endereço corrigido e a senha na etapa de confirmação, sem criar nova conta.

## E-mail pendente durante o cadastro

A coleção privada `usuarios/{uid}` diferencia o endereço ainda não verificado
(`emailPendente`) do endereço confirmado (`email`). Ao cadastrar:
`email = null` e `emailPendente = endereço digitado`; após a confirmação
no Authentication, a operação de atualização atribui `email` ao endereço
verificado e limpa `emailPendente` na mesma escrita. O número de telefone
mantém o comportamento equivalente.

Ao corrigir o e-mail na própria tela de cadastro, a solicitação de
`verifyBeforeUpdateEmail` é seguida do registro do novo
`emailPendente` no Firestore. O endereço confirmado anterior nunca é
substituído por um endereço não verificado. Contas antigas também são
atendidas, pois a promoção elimina o campo pendente mesmo se o documento
já existir no formato anterior.

**Importante:** o campo pendente não elimina a necessidade eventual de
renovar o token do Firebase Authentication: a troca do endereço no Auth
pode invalidar a sessão antiga. Quando necessário, o próprio formulário
de verificação solicita a senha do cadastro sem redirecionar ao login.
Não foi criado outro usuário. O botão de sair foi removido apenas da
etapa de confirmação de e-mail do cadastro; o Perfil continua com logout.

As regras atualizadas em `firestore.rules` precisam ser publicadas no
Firebase Console antes dos testes. Sem elas, o Firestore rejeitará a
criação ou atualização de `emailPendente`.

## Modelo do Firestore

Coleção privada `usuarios`:
```text
usuarios/{uid}
  uid: string
  nome: string
  email: string | null                   # confirmado no Firebase Auth
  emailPendente: string | null           # ainda não confirmado
  telefone: string | null               # só depois da verificação do Firebase Auth
  telefonePendente: string | null       # acesso privado, nunca exibir como contato público
  criadoEm: timestamp
  atualizadoEm: timestamp
```

A senha **nunca** é salva no Firestore. O e-mail e celular são verificados pelo **Firebase Authentication**; o Firestore apenas mantém os dados do perfil.

O arquivo `firestore.rules` contém regras de referência restritivas. **Elas ainda não foram publicadas no projeto Firebase.** Revise-as no Console/Emulator e publique somente depois de testar todas as operações. Por exemplo:
```bash
firebase deploy --only firestore:rules
```
Esse comando altera as regras do projeto remoto: não execute sem revisar as permissões.

## Preparação do Firebase Console

1. Authentication: ative **Email/Password**.
2. Authentication: ative **Google** para o botão Google; configure SHA-1/SHA-256 no Android, se solicitado, e gere novamente `google-services.json` / `flutterfire configure` caso necessário.
3. Authentication: ative **Phone** para SMS; configure verificação de aplicativo, domínios autorizados e testes com números de teste do Firebase. O envio real de SMS pode ter limites, requisitos regionais e cobrança.
4. Firestore: crie o banco e publique regras de acesso privadas apropriadas para `usuarios/{uid}`.
5. Deixe `firebase_options.dart` gerado pelo FlutterFire. **Não compartilhe** arquivos de conta de serviço, tokens secretos ou chaves privadas.

## Executar no Windows

```powershell
cd D:\FlutterProjects\acho_aplication
git pull origin main
flutter pub get
flutter analyze
flutter test
flutter run
```

Antes de puxar o GitHub, salve quaisquer alterações locais. `flutter pub get` instalará `google_sign_in` e atualizará `pubspec.lock`, que deve ser incluído em um commit posterior. Os testes automáticos de UI utilizam repositórios falsos; testes completos de Auth, SMS e Firestore exigem Firebase Emulator ou ambiente controlado.

## Pendências funcionais

- Conectar deep links de redefinição de senha à `/nova-senha`.
- Expandir telas de Perfil e Publicar, mantendo a navegação principal atual.
- Implementar publicação e imagens no Storage com regras próprias.
- Implementar regras, consentimento e fluxo explícito de compartilhamento do telefone **apenas após autorização**.
- Revisar tratamentos de falha parcial entre Auth e Firestore antes de produção.
