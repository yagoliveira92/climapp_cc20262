🌤️ Climapp
Projeto desenvolvido para a disciplina de Códigos de Alta Performance - Mobile (2026.2).

O Climapp é uma aplicação mobile desenvolvida em Flutter para consulta de informações meteorológicas de diferentes cidades. O aplicativo apresenta condições climáticas, previsões para os próximos dias e informações relacionadas às fases da lua. Ao longo dos checkpoints, foram adicionados recursos de notificações push, identificação do país, armazenamento local para consulta sem internet, cache de imagens e uma tela de mapa com bússola.

👥 Integrantes
- Victor César Silva Oliveira Souza — Matrícula: 16037431
- Kelvin Gabriel Oliveira Santana — Matrícula: 16034918
- Luis Felipe de Almeida Costa — Matrícula: 16036435

✅ Funcionalidades implementadas
📌 Unidade 1 — Checkpoint 1
- Consulta meteorológica: obtenção de dados climáticos por cidade utilizando a API HG Brasil.
- Previsão do tempo: exibição das informações atuais e da previsão diária, com ícones correspondentes às condições climáticas.
- Fases da lua: apresentação das informações e imagens relacionadas à fase lunar.
- Quatro cidades disponíveis: Aracaju, Itabaiana, Salvador e Curitiba.
- Pesquisa de cidades: campo de busca para localizar e filtrar as cidades apresentadas na lista.
- Identificação do país: obtenção da informação de país por meio de comunicação entre Flutter e código nativo Android (MethodChannel).
- Notificações push: integração com Firebase Cloud Messaging (FCM), com tratamento de mensagens nos estados de primeiro plano, segundo plano e aplicativo encerrado.
- Tratamento de conexão: tempo limite de 5 segundos para as requisições e apresentação de mensagens quando ocorre falha na comunicação ou ausência de internet.
- Organização do projeto: arquitetura MVC, utilizando ChangeNotifier, Provider e ListenableBuilder para gerenciamento e atualização da interface.

📌 Unidade 2 — Checkpoint 2
- Persistência local com SQLite: armazenamento das informações meteorológicas das cidades no banco de dados local.
- Consulta offline: quando a API não pode ser acessada, o aplicativo recupera os últimos dados salvos no SQLite, permitindo consultar as informações meteorológicas mesmo sem conexão com a internet.
- Atualização do cache: quando existe conexão, os dados são consultados na API e armazenados localmente para futuras consultas.
- Cache de imagens: utilização de CachedNetworkImage e flutter_cache_manager para armazenar imagens e ícones já carregados, reduzindo a necessidade de baixá-los novamente.
- Mapa e bússola: nova tela com mapa baseado em OpenStreetMap, localização atual do dispositivo e indicação de orientação por bússola.
- Localização do dispositivo: solicitação de permissão e obtenção da posição atual por meio do Geolocator.
Observação: a consulta meteorológica possui persistência offline. A visualização do mapa utiliza tiles do OpenStreetMap e, portanto, depende de conexão com a internet para carregar o mapa.

🏗️ Arquitetura do projeto
O Climapp utiliza uma organização baseada no padrão MVC (Model-View-Controller), com Provider e ChangeNotifier para compartilhar estados e atualizar a interface conforme os dados são carregados.
```mermaid
flowchart TD
    A[Interface - Screens e Widgets] --> B[Controller]
    B --> C[WeatherService]
    C --> D[API HG Brasil]
    B --> E[WeatherDatabaseService]
    E --> F[(SQLite)]
    A --> G[Serviços e recursos do dispositivo]
    G --> H[Localização e bússola]
    A --> I[Cache de imagens]
    J[Firebase Cloud Messaging] --> A
```
Organização dos componentes
- Models: representam e organizam os dados meteorológicos recebidos da API e recuperados do banco local.
- Views (Screens e Widgets): apresentam as informações e os componentes visuais do aplicativo.
- Controllers: coordenam a comunicação entre a interface, os serviços e os dados.
- Services: concentram as operações de acesso à API, banco de dados, informações do dispositivo e notificações.

📡 Origem dos dados
- HG Brasil API: fornece os dados meteorológicos e as previsões utilizados pelo aplicativo.
- OpenStreetMap: fornece os dados cartográficos exibidos na tela de mapa. O carregamento dos mapas depende de conexão com a internet.
- Firebase Cloud Messaging: serviço utilizado para o recebimento de notificações push.

🔑 Configuração da API
A chave da API deve ser informada na execução por meio de --dart-define, sem inserir a chave diretamente no código-fonte.
flutter pub get
flutter run --dart-define=API_KEY=SUA_CHAVE_AQUI
Substitua SUA_CHAVE_AQUI pela chave válida da HG Brasil API. Caso esteja utilizando um dispositivo específico, acrescente o parâmetro -d com o identificador correspondente.

🔥 Configuração do Firebase
Os arquivos de configuração do Firebase não são versionados no repositório. Para executar o projeto com as notificações push, configure um projeto Firebase próprio:
1. Crie um projeto no Firebase Console.
2. Registre um aplicativo Android utilizando o identificador de pacote br.dev.yago.climapp_cc20262.
3. Configure o Firebase no projeto Flutter utilizando o FlutterFire CLI (flutterfire configure).
4. Confira se os arquivos de configuração foram gerados para a plataforma Android e se lib/firebase_options.dart foi criado.
5. Execute flutter pub get novamente e inicie o aplicativo.
Os arquivos locais de configuração, como lib/firebase_options.dart e android/app/google-services.json, são ignorados pelo Git e devem ser gerados/configurados no ambiente de quem executar o projeto. Não publique chaves privadas, tokens FCM ou arquivos de credenciais.

📁 Estrutura principal do projeto
lib/
├── main.dart
└── src/
    ├── controller/
    │   └── list_city_controller.dart
    ├── enums/
    ├── models/
    │   ├── forecast_model.dart
    │   └── weather_forecast_model.dart
    ├── screens/
    │   ├── list_city_screen.dart
    │   ├── map_compass_screen.dart
    │   ├── weather_city_screen.dart
    │   └── welcome_screen.dart
    ├── services/
    │   ├── device_info_service.dart
    │   ├── notification_service.dart
    │   ├── weather_database_service.dart
    │   └── weather_service.dart
    └── widgets/
        ├── cached_svg_image.dart
        └── city_tile_widget.dart

📄 Detalhamento dos principais arquivos
Arquivo	Responsabilidade
main.dart	Inicializa o aplicativo, configura os serviços necessários e define a estrutura principal.
list_city_controller.dart	Gerencia a lista de cidades, consulta os dados meteorológicos e coordena a atualização e recuperação do cache local.
weather_service.dart	Realiza as requisições à HG Brasil API e converte as respostas em modelos utilizados pelo aplicativo.
weather_database_service.dart	Gerencia o banco SQLite, salvando e recuperando os dados meteorológicos armazenados localmente.
notification_service.dart	Configura e gerencia o recebimento de notificações push por meio do Firebase Cloud Messaging.
device_info_service.dart	Obtém informações do dispositivo e realiza a comunicação com o código nativo Android para identificação do país.
list_city_screen.dart	Apresenta a lista de cidades e os recursos de pesquisa e navegação.
weather_city_screen.dart	Exibe os detalhes meteorológicos e as previsões da cidade selecionada.
map_compass_screen.dart	Apresenta o mapa, a localização atual e a orientação da bússola.
city_tile_widget.dart	Componente visual utilizado para apresentar uma cidade na lista.
cached_svg_image.dart	Carrega imagens SVG com suporte a cache local.


📴 Funcionamento offline
Na Unidade 2, foi implementado o armazenamento local das previsões meteorológicas utilizando SQLite. O fluxo de consulta funciona da seguinte forma:
1. O aplicativo tenta obter os dados atualizados pela HG Brasil API.
2. Quando a consulta é realizada com sucesso, os dados recebidos são apresentados e salvos no banco local.
3. Quando ocorre uma falha na consulta, o aplicativo tenta recuperar os últimos dados armazenados no SQLite.
4. Se houver dados salvos, eles são apresentados como informações em cache. Caso contrário, o aplicativo informa que não foi possível carregar os dados.
Dessa forma, as previsões já consultadas podem continuar disponíveis após o fechamento e a reabertura do aplicativo, mesmo sem conexão com a internet.
🔔 Notificações push
A integração com Firebase Cloud Messaging permite tratar notificações recebidas durante os diferentes estados do aplicativo:
- Foreground: aplicativo aberto e em uso.
- Background: aplicativo minimizado.
- Terminated: aplicativo encerrado, com tratamento da mensagem inicial na abertura.
A configuração do Firebase é necessária para utilizar esse recurso em uma nova instalação do projeto.

🗺️ Mapa e bússola
A tela de mapa utiliza OpenStreetMap para exibir a região e um marcador da localização atual do dispositivo. O Geolocator é utilizado para solicitar a permissão de localização e obter as coordenadas, enquanto o recurso de bússola fornece a orientação utilizada para atualizar a rotação do mapa.

O mapa depende de internet para carregar os tiles do OpenStreetMap. O armazenamento offline implementado na Unidade 2 refere-se aos dados meteorológicos, não aos mapas.

▶️ Como executar o projeto
Pré-requisitos: Flutter SDK configurado, Android SDK/emulador ou dispositivo Android, chave da HG Brasil API e configuração Firebase para utilizar as notificações push.
# Instalar as dependências
flutter pub get

# Executar informando a chave da API
flutter run --dart-define=API_KEY=SUA_CHAVE_AQUI
Para executar no Chrome ou em outro dispositivo, utilize o identificador correspondente com -d, desde que a plataforma seja compatível com os recursos utilizados.

🧰 Tecnologias e bibliotecas
- Flutter e Dart: desenvolvimento da aplicação mobile.
- Provider e ChangeNotifier: gerenciamento de estado.
- HG Brasil API e HTTP: consulta de dados meteorológicos.
- Firebase Core e Firebase Cloud Messaging: integração e notificações push.
- MethodChannel: comunicação entre Flutter e código nativo Android.
- SQLite (sqflite e path): persistência local dos dados meteorológicos.
- CachedNetworkImage e Flutter Cache Manager: cache de imagens.
- Flutter Map e LatLong2: exibição do mapa e coordenadas geográficas.
- Geolocator: obtenção da localização do dispositivo.
- Flutter Compass: leitura da orientação da bússola.
- Flutter SVG: renderização de ícones vetoriais.

Climapp — Códigos de Alta Performance - Mobile | 2026.2