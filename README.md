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
- **Solicitar devolução:** o botão inicia o fluxo de envio, aprovação e entrega de um objeto encontrado.

O arquivo `firestore.rules` recebeu regras de **somente leitura** para
`publicacoes`, restrita a contas autenticadas com e-mail e telefone verificados.
**Revise e publique as regras no Firebase antes de testar as consultas.**
Não existem ainda permissões de escrita, pois a tela de Publicar não foi criada.

## Fluxo de cadastro e persistência

- **Criar conta:** formulário solicita nome, e-mail, senha, confirmação de senha e aceite de termos. O Authentication cria a conta e armazena o nome no `displayName`; não há escrita no Firestore.
- **Verificar e-mail:** envia link ao endereço do Authentication. A opção de corrigir endereço permanece na tela de cadastro, sem criar novo documento. Uma troca confirmada pode exigir renovar a sessão; nesse caso, a própria tela solicita a senha cadastrada.
- **Confirmar telefone:** somente nesta etapa solicita o número de celular com DDD; envia SMS e vincula o número à mesma conta no Authentication.
- **Concluir perfil:** quando o Authentication confirma os dois contatos, o repositório grava `usuarios/{uid}` com o nome, e-mail e telefone definitivos, sem campos pendentes.
- **Recuperação:** se o SMS foi confirmado mas o Firestore falhou, é possível tentar concluir o perfil sem solicitar outro SMS.
- **Login:** suporta e-mail/senha e Google; para contas já totalmente verificadas, tenta recuperar o perfil ausente ou legado. Contas sem um dos contatos confirmados continuam na etapa correspondente.
- **Principal:** após a conclusão, o usuário pode acessar Início, Buscar, Perfil e as abas de desenvolvimento futuro. O logout continua na tela de Perfil.

### Modelo definitivo do Firestore

```text
usuarios/{uid}
  uid: string
  nome: string
  email: string
  telefone: string
  criadoEm: timestamp
  atualizadoEm: timestamp
```

Não é criado nenhum documento `usuarios/{uid}` durante a verificação de e-mail. A senha nunca é gravada no Firestore. Perfis antigos com `emailPendente` ou `telefonePendente` podem ser migrados na conclusão, preservando o UID e a data de criação.

**Obrigatório:** publicar as novas regras de `firestore.rules` no Firebase Console antes de testar o cadastro. O código do GitHub não altera automaticamente as regras do projeto.

### Operações de autenticação adicionais

- A recuperação de senha envia um link ao e-mail. O deep link de `/nova-senha` ainda não foi conectado.
- A verificação de telefone vincula o número ao usuário existente; no Android pode exigir reCAPTCHA. O Firebase Authentication retém a conta mesmo antes da conclusão do Firestore.
- Em alteração de e-mail, a sessão antiga pode expirar e exigir autenticação novamente; a UI mantém essa operação na etapa de verificação.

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
- Integrar notificações push e revisar a limpeza de solicitações pendentes de objetos já devolvidos.
- Revisar tratamentos de falha parcial entre Auth e Firestore antes de produção.

## Fluxo de devolução

A aba Avisos acompanha solicitações recebidas e enviadas por meio de streams.
O solicitante descreve o objeto e autoriza o uso do telefone confirmado. O
publicador aprova ou recusa; a aprovação também exige consentimento de contato.
O telefone fica em `contatos_devolucao/{idSolicitacao}`, separado dos documentos
públicos, e somente participantes de solicitações aprovadas podem consultá-lo.

A coleção `solicitacoes_devolucao` armazena os participantes, a mensagem, o
objeto, o ciclo da devolução e o status (pendente, aprovada, recusada, cancelada
ou entregue). O ID é composto por publicação, ciclo e solicitante, evitando
duplicatas por ciclo. A aprovação usa uma transação que vincula somente uma
solicitação à publicação. A entrega altera ambos os documentos e remove o
contato na mesma transação. Uma publicação com aprovação em andamento não pode
ser editada, excluída ou marcada manualmente como devolvida. Reativar uma
publicação inicia um novo ciclo. As demais solicitações pendentes de um objeto
encerrado não podem ser aprovadas; podem ser recusadas ou canceladas.

A tela de contato oferece cópia do número, sem dependência externa para abrir
o discador. Recomenda-se a entrega em um local institucional supervisionado.
A aba Avisos é atualizada em tempo real; não envia notificações push.

Antes de testar, valide as regras no emulador do Firestore e publique
`firestore.rules` junto com a atualização do aplicativo. Execute `flutter analyze`
e `flutter test`. Verifique com duas contas de teste: envio, aprovação, acesso
restrito ao contato, recusa, cancelamento, entrega, reativação e tentativa de
aprovação simultânea. Os números dos documentos de contato não são públicos;
revogar o acesso não permite apagar cópias que já tenham sido feitas.
