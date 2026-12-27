# Achô — Aplicativo de achados e perdidos

**Flutter · Dart · Firebase · MVVM · Provider**

[Funcionalidades](#3-funcionalidades) · [Arquitetura](#5-arquitetura-e-organização-do-código) · [Como reproduzir](#8-como-reproduzir-o-projeto) · [Testes](#9-testes-e-procedimentos-de-validação)

O Achô é um aplicativo móvel desenvolvido em Flutter para facilitar o registro, a localização e a devolução de objetos perdidos ou encontrados. A proposta surgiu da necessidade de organizar informações que, muitas vezes, circulam de maneira dispersa em grupos de mensagens, conversas informais e avisos presenciais. O projeto tem como contexto inicial a comunidade acadêmica do Instituto Federal Goiano, mas sua estrutura pode ser utilizada em outros ambientes.

A aplicação reúne em um único lugar as publicações de objetos, a busca por itens, as solicitações de devolução e o gerenciamento da conta. Além de facilitar o contato entre as pessoas envolvidas, procura reduzir a exposição desnecessária de informações pessoais.

## 1. Problema e objetivos

O problema que orientou o desenvolvimento foi: como centralizar as informações sobre objetos perdidos e encontrados e facilitar a comunicação entre os envolvidos, preservando a privacidade dos usuários?

O objetivo geral é desenvolver um aplicativo móvel que organize esse processo, desde o registro de uma publicação até a confirmação da devolução do objeto.

Os objetivos específicos são:

- Permitir o cadastro e a autenticação de usuários com confirmação de e-mail e telefone.
- Disponibilizar o registro, a consulta e o gerenciamento de publicações de objetos perdidos e encontrados.
- Implementar um fluxo de solicitação, aprovação e confirmação de devolução.
- Restringir o acesso aos dados pessoais e permitir o compartilhamento de contato apenas nas condições previstas pelo aplicativo.
- Organizar o código de forma modular, utilizando a arquitetura MVVM, para favorecer a manutenção e a evolução da aplicação.
- Disponibilizar procedimentos de configuração, execução e testes que permitam reproduzir o projeto em outro ambiente.

## 2. Metodologia de desenvolvimento

O trabalho apresenta caráter aplicado, pois resulta na construção de um software destinado a um problema prático. O desenvolvimento foi organizado em etapas que relacionam os requisitos funcionais, a prototipação da interface, as decisões arquiteturais, a implementação e a verificação do funcionamento.

| Etapa | Descrição |
| --- | --- |
| Definição do problema e do escopo | Identificação das funcionalidades necessárias para registrar, localizar e devolver objetos. |
| Prototipação | Organização das telas e dos fluxos de navegação no Figma, antes e durante a implementação. |
| Definição da arquitetura | Separação das responsabilidades da interface, da lógica de apresentação e do acesso aos dados, com base no MVVM. |
| Implementação | Desenvolvimento dos módulos de autenticação, publicações, busca, devoluções, avisos e perfil, integrados ao Firebase. |
| Verificação | Construção de testes unitários e de widgets, revisão das regras de segurança e execução de cenários funcionais no ambiente de desenvolvimento. |

A implementação foi realizada de maneira incremental, permitindo que os módulos fossem integrados à medida que suas funcionalidades eram desenvolvidas. O histórico de commits registra a evolução do código. A avaliação proposta é funcional e técnica: verifica o comportamento do sistema diante de entradas válidas, erros, mudanças de estado e restrições de acesso. Não foram apresentados neste README dados de uma pesquisa de campo, métricas de usabilidade ou resultados de um estudo com participantes.

### 2.1 Protótipo

O protótipo foi elaborado no Figma e serviu como referência para a identidade visual, a disposição dos componentes e a organização dos fluxos do aplicativo.

**[Acessar o protótipo do Achô no Figma](https://www.figma.com/design/0VM2Gb0Azx7QMpMgQLi53D/Ach%C3%B4-%E2%80%94-Prot%C3%B3tipo-Mobile-%7C-Achados-e-Perdidos?node-id=16-19&t=RdVefXvsvw3RRnpd-1)**

A interface implementada segue o tema visual do projeto, com componentes reutilizáveis, fundo predominantemente branco e verde como cor principal. As telas de confirmação e alteração de contatos incluem adaptações necessárias às exigências de segurança do Firebase.

## 3. Funcionalidades

| Módulo | Funcionalidades implementadas |
| --- | --- |
| Autenticação | Cadastro com e-mail e senha, login convencional e com Google, recuperação de senha por link, confirmação de e-mail e de telefone por SMS, retomada de cadastro incompleto e logout. |
| Início | Apresentação das dez publicações ativas mais recentes, com atualização em tempo real. |
| Busca | Pesquisa por título ou local e filtros para objetos perdidos, encontrados ou ambos, sobre as 40 publicações ativas mais recentes. |
| Publicações | Cadastro de objeto com foto, título, local, descrição, data e tipo; visualização dos detalhes. |
| Minhas publicações | Consulta dos anúncios do próprio usuário, filtros por status, edição, exclusão, marcação como devolvido e reativação, respeitando as restrições de cada estado. |
| Devoluções | Solicitação de devolução de objeto encontrado, aprovação, recusa, cancelamento, acesso autorizado ao contato e confirmação de entrega. |
| Avisos | Acompanhamento das solicitações recebidas e enviadas, atualizado por streams do Firestore. |
| Perfil e conta | Exibição do nome, telefone verificado e contadores; edição de nome, foto e contatos; alteração de senha e saída da conta. |

A área autenticada é organizada em cinco abas: **Início, Buscar, Publicar, Avisos e Perfil**. A barra inferior é compartilhada pela aplicação, e um IndexedStack preserva o estado das abas já visitadas.

### 3.1 Cadastro e autenticação

O cadastro começa no Firebase Authentication. O usuário confirma o e-mail por meio de um link e, em seguida, informa um telefone que será verificado por SMS. Somente depois das duas confirmações o perfil definitivo é persistido no Cloud Firestore, usando o UID da conta autenticada.

Ao retornar ao aplicativo com um cadastro incompleto, o usuário é encaminhado à etapa de verificação correspondente. Caso a gravação do perfil falhe depois da confirmação do telefone, é possível tentar novamente sem solicitar outro SMS.

### 3.2 Fluxo de devolução

Uma pessoa interessada em recuperar um objeto encontrado envia uma solicitação com uma mensagem e autoriza o compartilhamento do seu telefone verificado. O responsável pela publicação pode aprovar ou recusar a solicitação. Após a aprovação e o consentimento do responsável, os participantes podem consultar o contato correspondente.

A conclusão da entrega atualiza o estado da solicitação e da publicação e remove o documento de contato em uma transação do Firestore. Uma publicação pode ter apenas uma solicitação aprovada por vez. O autor não pode solicitar a devolução do próprio objeto, e publicações com uma devolução aprovada em andamento não podem ser editadas ou excluídas.

O fluxo controla os estados pendente, aprovada, recusada, cancelada e entregue. Ao reativar uma publicação, inicia-se um novo ciclo de devolução, permitindo novas solicitações sem confundir o histórico anterior.

A entrega é realizada fora do aplicativo; recomenda-se utilizar um local institucional supervisionado. O aplicativo não comprova por si só a propriedade do objeto.

### 3.3 Perfil e conta

As alterações de nome são sincronizadas entre Authentication e Firestore. A foto de perfil é armazenada no Firebase Storage. Os contadores utilizam os registros do usuário, considerando as publicações existentes e as solicitações com estado entregue nas quais ele participa.

A troca de e-mail exige confirmação por link e a troca de telefone exige confirmação por SMS. As alterações de contato passam por reautenticação com a senha atual ou com a conta Google vinculada. O UID é preservado, mantendo a associação com os registros existentes. A alteração direta de senha é destinada às contas que possuem o provedor de e-mail e senha; o aplicativo orienta as contas exclusivamente Google a gerenciar sua senha no respectivo provedor.

## 4. Tecnologias e ferramentas

As versões abaixo correspondem às restrições declaradas no [pubspec.yaml](pubspec.yaml). As versões efetivamente resolvidas das dependências estão registradas no [pubspec.lock](pubspec.lock).

| Tecnologia ou ferramenta | Versão/restrição | Finalidade |
| --- | --- | --- |
| Flutter | SDK compatível com o Dart exigido pelo projeto | Desenvolvimento da interface móvel e dos componentes da aplicação. |
| Dart | ^3.13.0 | Linguagem utilizada no projeto. |
| Provider | ^6.1.5+1 | Injeção de dependências e gerenciamento de estado com ChangeNotifier. |
| Firebase Core | ^5.2.0 | Inicialização e integração dos serviços Firebase. |
| Firebase Authentication | ^7.1.0 | Autenticação, verificação de contatos e reautenticação. |
| Cloud Firestore | ^7.2.0 | Persistência de documentos, consultas e atualização em tempo real. |
| Firebase Storage | ^14.1.0 | Armazenamento de imagens de objetos e fotos de perfil. |
| Google Sign-In | ^7.2.0 | Integração com o provedor de autenticação Google. |
| Image Picker | ^1.2.1 | Seleção de imagens da galeria. |
| Cupertino Icons | ^1.0.8 | Biblioteca de ícones disponível nas dependências. |
| Flutter Test | SDK Flutter | Testes unitários e de widgets. |
| Flutter Lints | ^6.0.0 | Regras de análise estática do código. |
| Java | 17 | Compatibilidade da configuração Android/Gradle. |
| Android Studio e emulador Android | Compatíveis com o Flutter utilizado | Execução e verificação do aplicativo Android. |
| Firebase CLI e FlutterFire CLI | Compatíveis com o SDK | Configuração do Firebase e publicação de regras e índices. |
| Figma | — | Prototipação da interface. |
| Git e GitHub | — | Versionamento e disponibilização do código-fonte. |

O aplicativo utiliza os SDKs do Firebase diretamente na camada de dados; não há necessidade de iniciar uma API REST própria nem um servidor de aplicação adicional.

## 5. Arquitetura e organização do código

O projeto utiliza o padrão **MVVM (Model-View-ViewModel)**, seguindo a organização recomendada no guia de arquitetura do Flutter. A adoção desse padrão busca reduzir o acoplamento entre a interface e os serviços externos, facilitar a substituição de dependências em testes e permitir a evolução das funcionalidades de forma modular.

```mermaid
flowchart LR
    U[Usuário] --> V[View]
    V --> VM[ViewModel]
    VM --> R[Repository]
    R --> S[Service]
    S --> A[Firebase Authentication]
    S --> F[Cloud Firestore]
    S --> T[Firebase Storage]
    R --> M[Models]
    M --> VM
```

A View apresenta os dados e recebe as interações. O ViewModel gerencia o estado da tela, valida as entradas e coordena as ações. O Repository organiza as operações e converte os dados em modelos de domínio. O Service encapsula as chamadas aos SDKs do Firebase. O Provider fornece as dependências e permite que alterações de estado sejam refletidas na interface.

Os serviços e repositórios são disponibilizados no arquivo `main.dart`. O `AppRouter` organiza as rotas e injeta os ViewModels associados a cada funcionalidade.

```text
lib/
├── main.dart
├── firebase_options.dart
├── app/
│   ├── app.dart
│   └── app_router.dart
├── domain/
│   └── models/
│       ├── usuario_autenticado.dart
│       ├── usuario_perfil.dart
│       ├── publicacao.dart
│       └── solicitacao_devolucao.dart
├── data/
│   ├── repositories/
│   └── services/
└── ui/
    ├── core/
    ├── boas_vindas/
    ├── cadastro/
    ├── login/
    ├── recuperar_senha/
    ├── nova_senha/
    ├── verificar_email/
    ├── verificar_telefone/
    ├── conta_confirmada/
    ├── navegacao/
    ├── principal/
    ├── buscar/
    ├── detalhes_objeto/
    ├── publicar/
    ├── editar_publicacao/
    ├── meus_anuncios/
    ├── devolucao/
    ├── avisos/
    └── perfil/
test/
├── app/
├── data/
├── domain/
├── helpers/
└── ui/
```

## 6. Persistência de dados

O Cloud Firestore utiliza quatro coleções principais:

| Coleção | Identificador | Conteúdo |
| --- | --- | --- |
| `usuarios` | UID do Authentication | Nome, e-mail, telefone verificado e datas de criação e atualização. |
| `publicacoes` | ID do objeto publicado | Autor, título, descrição, local, tipo, data, imagem, estado e controle do ciclo de devolução. |
| `solicitacoes_devolucao` | Publicação + ciclo + UID do solicitante | Participantes, mensagem, estado e datas da solicitação. |
| `contatos_devolucao` | ID da solicitação | Telefones compartilhados sob as condições de autorização do fluxo. |

### 6.1 Estrutura dos documentos

Os campos obrigatórios e as condições de escrita são definidos em [firestore.rules](firestore.rules). Abaixo está uma representação simplificada das estruturas atuais.

```text
usuarios/{uid}
  uid, nome, email, telefone
  criadoEm, atualizadoEm

publicacoes/{id}
  usuarioId, nomePublicador, titulo, descricao, local
  tipo: achado | perdido
  data, imagemUrl, imagemCaminho
  status: ativo | devolvido
  criadoEm, atualizadoEm
  cicloDevolucao, solicitacaoAprovadaId, devolvidoEm (quando aplicáveis)

solicitacoes_devolucao/{id}
  publicacaoId, publicadorId, solicitanteId
  tituloPublicacao, nomeSolicitante, mensagem, cicloDevolucao
  status: pendente | aprovada | recusada | cancelada | entregue
  criadoEm, atualizadoEm

contatos_devolucao/{id}
  telefoneSolicitante
  telefonePublicador (após aprovação)
```

As imagens são armazenadas separadamente no Firebase Storage:

```text
publicacoes/{uid}/{idPublicacao}/{arquivo}
perfis/{uid}/foto
```

Os arquivos de imagem aceitos são JPEG, PNG e WebP, com limite de 5 MB. O Firestore registra os metadados e a referência às imagens das publicações, evitando armazenar diretamente o conteúdo binário nos documentos.

O arquivo [firestore.indexes.json](firestore.indexes.json) contém o índice composto utilizado para consultar publicações por estado ativo e ordená-las pela data de criação decrescente.

## 7. Segurança e privacidade

A segurança da aplicação utiliza tanto as validações do código quanto as regras de acesso do Firebase. As validações na interface auxiliam o usuário, mas não substituem a autorização no servidor.

- O perfil privado pode ser consultado pelo próprio titular, e os contatos gravados devem corresponder aos verificados pelo Authentication.
- A leitura de publicações é destinada a contas autenticadas com e-mail e telefone verificados; somente o autor pode realizar as alterações permitidas.
- Os documentos de devolução são restritos aos participantes. O acesso ao contato depende de uma solicitação aprovada.
- A foto do perfil possui regras de acesso restritas ao proprietário da conta.
- Senhas não são armazenadas no Firestore. A autenticação é gerenciada pelo Firebase.
- Alterações de e-mail, telefone e senha utilizam os mecanismos de verificação e reautenticação do Authentication.
- As regras do Storage restringem tamanho e tipo das imagens e identificam o usuário responsável pelo arquivo.

As configurações de cliente do Firebase não equivalem a credenciais administrativas. Arquivos de conta de serviço, chaves privadas, tokens administrativos e dados pessoais reais não devem ser adicionados ao repositório. As URLs de download das imagens das publicações devem ser tratadas com cuidado, pois links com token podem conceder acesso a quem os possuir.

A configuração de segurança está versionada nos arquivos [firestore.rules](firestore.rules) e [storage.rules](storage.rules).

## 8. Como reproduzir o projeto

O procedimento a seguir utiliza o Android como plataforma de referência. É recomendável criar um projeto Firebase próprio, separado do ambiente original, para que o avaliador possa executar os testes sem acessar dados de outros usuários.

### 8.1 Pré-requisitos

Instale o Flutter SDK com Dart compatível com a restrição indicada no pubspec, o Git, o Android Studio com Android SDK e emulador (preferencialmente com Google Play Services), um JDK compatível com Java 17 e o Node.js com npm, necessário para instalar a Firebase CLI. Também é necessária uma conta com acesso ao Firebase Console.

Verifique o ambiente:

```bash
flutter --version
dart --version
flutter doctor -v
flutter doctor --android-licenses
```

### 8.2 Obter o código-fonte

```bash
git clone https://github.com/josevictoraraujorojas/acho_aplication.git
cd acho_aplication
git switch main
flutter pub get
```

### 8.3 Criar e configurar o Firebase

No [Firebase Console](https://console.firebase.google.com/), crie um projeto próprio. Registre um aplicativo Android utilizando o identificador atual `com.example.acho_aplication`, ou ajuste o identificador no Gradle e registre o correspondente.

No projeto Firebase:

1. Em Authentication, habilite os métodos E-mail/Senha, Google e Telefone. Para Google, configure o e-mail de suporte solicitado pelo console.
2. Crie um banco Cloud Firestore e configure o Firebase Storage.
3. Cadastre as impressões digitais SHA-1 e SHA-256 do aplicativo Android. Elas podem ser obtidas com o relatório de assinatura do Gradle. No Windows:

```powershell
cd android
.\gradlew.bat signingReport
cd ..
```

No Linux ou macOS, utilize `./gradlew signingReport` dentro da pasta android.

4. Configure a verificação do aplicativo, a região permitida para SMS e números de teste no Authentication. Para testes reproduzíveis, prefira os números fictícios e os códigos definidos no console, sem utilizar telefones pessoais de terceiros. Verifique os requisitos de faturamento e as cotas dos serviços antes de habilitar o envio real de mensagens e o Storage.
5. Instale as ferramentas de configuração e autentique a CLI:

```bash
npm install -g firebase-tools
firebase login
dart pub global activate flutterfire_cli
flutterfire configure --project=SEU_PROJECT_ID --platforms=android
```

Substitua SEU_PROJECT_ID pelo identificador do seu projeto. Caso o comando flutterfire não seja encontrado, adicione o diretório de executáveis globais do Dart ao PATH. O FlutterFire gera ou atualiza `lib/firebase_options.dart` e a configuração Android. Confira também o arquivo `android/app/google-services.json` e regenere ou baixe a versão correspondente ao projeto próprio se necessário.

O repositório contém configurações do ambiente original. Após a configuração, confira se os arquivos gerados apontam para o projeto de reprodução e não para o projeto original. Não é necessário possuir as credenciais administrativas do ambiente original.

### 8.4 Publicar regras e índices

Na raiz do repositório, publique os arquivos de configuração no **seu projeto de testes**:

```bash
firebase deploy --only firestore:rules,firestore:indexes,storage --project SEU_PROJECT_ID
```

O argumento --project evita depender do projeto padrão indicado em .firebaserc. Aguarde a conclusão da construção do índice no Firebase Console antes de executar as consultas. Se aparecer um erro FAILED_PRECONDITION relacionado a índices, confira seu estado.

### 8.5 Executar o aplicativo

Inicie um emulador Android ou conecte um aparelho de testes com a depuração USB habilitada:

```bash
flutter devices
flutter run
```

Caso seja necessário escolher um dispositivo específico, utilize `flutter run -d ID_DO_DISPOSITIVO`.

Em alguns ambientes Android, a autenticação telefônica utiliza reCAPTCHA. O manifesto atual mantém a afinidade padrão da MainActivity para permitir o retorno do navegador. Caso a autenticação falhe, confira o identificador do aplicativo, as impressões digitais cadastradas, o método de telefone e os logs do Firebase.

## 9. Testes e procedimentos de validação

A pasta [test](test) contém testes de modelos, repositórios, ViewModels, widgets, navegação e fluxos de autenticação. Os testes utilizam dependências simuladas para verificar o comportamento do código sem depender de SMS reais ou do banco de produção.

Para executar a análise estática e a suíte de testes:

```bash
flutter analyze
flutter test
```

Os testes automatizados não substituem a verificação dos serviços reais do Firebase. Para reproduzir a avaliação funcional de ponta a ponta, utilize duas contas de teste (A e B), objetos fictícios e imagens sem informações pessoais.

| Cenário | Procedimento | Resultado esperado |
| --- | --- | --- |
| Cadastro | Criar A e confirmar e-mail e telefone. | Perfil criado com o UID da conta e acesso à área principal. |
| Cadastro incompleto | Interromper antes de confirmar o telefone e reabrir. | Retomada da etapa pendente. |
| Publicação | Criar um objeto encontrado com A e acessar Início e Buscar com B. | Publicação ativa disponível nas consultas. |
| Pesquisa | Buscar pelo título ou local e alternar os filtros. | Exibição apenas dos resultados correspondentes no conjunto consultado. |
| Edição e exclusão | Alterar ou excluir uma publicação ativa sem aprovação em andamento. | Operações permitidas ao autor e não a outra conta. |
| Solicitação | Com B, solicitar a devolução do objeto de A. | Solicitação pendente, sem contato disponível antes da aprovação. |
| Aprovação | Aprovar com A e autorizar o contato. | Solicitação aprovada e acesso ao contato pelos participantes. |
| Entrega | Confirmar a entrega com A. | Solicitação entregue, publicação devolvida fora do feed ativo e acesso ao documento de contato removido. |
| Reativação | Reativar uma publicação devolvida. | Publicação ativa novamente, com novo ciclo de devolução. |
| Perfil | Alterar nome e foto e reiniciar o aplicativo. | Dados atualizados permanecem associados ao mesmo usuário. |
| E-mail e telefone | Alterar um contato, reautenticar e confirmar o link ou SMS. | Contato atualizado após confirmação, preservando o UID. |
| Senha e logout | Alterar a senha com a senha atual e sair da conta. | Nova senha válida e retorno à tela de boas-vindas. |
| Acesso indevido | Tentar consultar o perfil ou contato privado de outra conta sem autorização. | Operação rejeitada pelas regras. |

Também é importante verificar recusa, cancelamento, duplicidade de solicitações, aprovação concorrente, código SMS inválido e falhas de rede. Para testes de autorização que não podem ser reproduzidos somente pela interface, utilize o simulador de regras ou o Firebase Local Emulator Suite em ambiente controlado.

Os resultados da tabela são **resultados esperados**, não medições de uma execução específica. Para registrar uma reprodução, anote o commit utilizado, a versão do Flutter/Dart, o dispositivo ou emulador, a data de execução, o resultado obtido em cada cenário e os logs de eventuais falhas. A aprovação da suíte deve ser confirmada na execução do avaliador.

## 10. Resultados e limitações

O resultado do desenvolvimento é uma aplicação que reúne os principais fluxos de achados e perdidos, utilizando uma interface móvel, persistência em nuvem, autenticação de usuários e gerenciamento do processo de devolução. A organização por módulos e a disponibilização das regras de segurança e dos testes no repositório favorecem a manutenção e a reprodução do trabalho.

A versão atual possui algumas limitações: a busca é realizada sobre as 40 publicações ativas mais recentes, sem pesquisa global ou paginação; os avisos são apresentados dentro da aplicação, sem notificações push; e a recuperação de senha por link utiliza o fluxo do Firebase, sem integração completa de deep link com a tela interna NovaSenhaView. A alteração de telefone do perfil foi implementada para mobile e não para web. Não há módulo administrativo, exclusão definitiva de conta ou avaliação formal de usabilidade nesta versão. Também não foram apresentados ensaios de carga ou métricas de desempenho em larga escala.

A sincronização entre Authentication, Firestore e Storage envolve serviços distintos, portanto falhas parciais e retomada de operações merecem atenção em testes de integração. O compartilhamento de contatos é restrito pelo sistema, mas não permite apagar informações já copiadas pelos participantes.

Como continuidade, podem ser consideradas a pesquisa paginada, notificações push, moderação de publicações, gerenciamento do ciclo de vida das contas, testes de regras automatizados, melhorias de recuperação de falhas e avaliação de usabilidade em ambiente institucional.

## 11. Referências técnicas

A documentação oficial abaixo complementa as instruções de reprodução e fundamenta as escolhas de arquitetura e integração.

- Flutter. [Guide to app architecture](https://docs.flutter.dev/app-architecture/guide).
- Flutter. [Testing Flutter apps](https://docs.flutter.dev/testing/overview).
- Dart. [Dart documentation](https://dart.dev/guides).
- Provider. [Documentação do pacote](https://pub.dev/packages/provider).
- Firebase. [Add Firebase to your Flutter app](https://firebase.google.com/docs/flutter/setup).
- Firebase. [Firebase Authentication](https://firebase.google.com/docs/auth).
- Firebase. [Cloud Firestore](https://firebase.google.com/docs/firestore).
- Firebase. [Cloud Storage for Firebase](https://firebase.google.com/docs/storage).
- Firebase. [Firebase Security Rules](https://firebase.google.com/docs/rules).
- Firebase. [Firebase Local Emulator Suite](https://firebase.google.com/docs/emulator-suite).
- Google Sign-In. [Documentação do pacote Flutter](https://pub.dev/packages/google_sign_in).
- Image Picker. [Documentação do pacote Flutter](https://pub.dev/packages/image_picker).
- [Protótipo do Achô no Figma](https://www.figma.com/design/0VM2Gb0Azx7QMpMgQLi53D/Ach%C3%B4-%E2%80%94-Prot%C3%B3tipo-Mobile-%7C-Achados-e-Perdidos?node-id=16-19&t=RdVefXvsvw3RRnpd-1).
