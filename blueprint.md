# Plano de Refatoração do Projeto NASA NeoWs

## Visão Geral

O objetivo desta refatoração é aplicar os princípios de desacoplamento e o padrão de arquitetura MVC (Model-View-Controller) a um aplicativo Flutter existente. Atualmente, todo o código está contido em um único arquivo (`lib/main.dart`), misturando UI, lógica de negócios e manipulação de dados.

A nova estrutura irá separar essas preocupações, resultando em um código mais limpo, modular, fácil de manter e escalar.

## Estrutura do Projeto Alvo

A nova estrutura de diretórios será a seguinte:

```
lib/
├── core/
│   └── constants.dart         # Constantes globais (ex: API Key)
├── models/
│   └── neo_item.dart          # Modelo de dados para os asteroides (Model)
├── services/
│   └── nasa_api_service.dart  # Lógica para chamadas à API da NASA (Controller/Service)
├── views/
│   ├── home_screen.dart       # Tela principal com a navegação
│   ├── details/
│   │   └── details_screen.dart # Tela de detalhes do asteroide
│   └── tabs/
│       ├── browse_tab.dart    # View para a aba "Navegar"
│       ├── feed_tab.dart      # View para a aba "Feed"
│       └── lookup_tab.dart    # View para a aba "Pesquisa"
├── viewmodels/
│   └── neo_viewmodel.dart     # ViewModel para gerenciar o estado das views
└── main.dart                  # Ponto de entrada da aplicação
```

## Plano de Ação

1.  **Criar a Estrutura de Diretórios**: Implementar a estrutura de pastas descrita acima.
2.  **Adicionar Dependências**: Adicionar o pacote `provider` ao `pubspec.yaml` para gerenciamento de estado.
3.  **Mover o Modelo (`NEOItem`)**:
    *   Criar `lib/models/neo_item.dart`.
    *   Mover a classe `NEOItem` para este novo arquivo.
4.  **Criar o Serviço (`NasaApiService`)**:
    *   Criar `lib/services/nasa_api_service.dart`.
    *   Mover a constante `kNasaApiKey` para `lib/core/constants.dart`.
    *   Criar uma classe `NasaApiService` que encapsulará todas as chamadas `http` à API da NASA.
    *   Implementar os métodos:
        *   `Future<List<NEOItem>> fetchFeed(DateTime startDate)`
        *   `Future<NEOItem> lookupAsteroid(String id)`
        *   `Future<Map<String, dynamic>> browseAsteroids(int page)`
    *   Estes métodos serão responsáveis por construir as `URIs`, fazer as requisições, tratar erros de HTTP e decodificar o JSON, retornando os modelos de dados prontos (`NEOItem`).
5.  **Criar o ViewModel**:
    *   Criar `lib/viewmodels/neo_viewmodel.dart`.
    *   Criar uma classe `NeoViewModel` que estende `ChangeNotifier`.
    *   Esta classe irá utilizar o `NasaApiService` para buscar os dados e irá gerenciar o estado da UI (carregando, erro, dados).
6.  **Refatorar as Views**:
    *   Separar cada tela e aba (`HomePage`, `FeedTab`, `LookupTab`, `BrowseTab`, `LookupDetailsPage`) em seus próprios arquivos dentro da pasta `lib/views/`.
    *   As `StatefulWidgets` serão convertidas, sempre que possível, para `StatelessWidgets` que consomem os dados do `NeoViewModel` usando `Consumer` ou `Provider.of`.
    *   A lógica de `_fetchFeed`, `_lookup`, `_fetchBrowse` etc., será removida das views e substituída por chamadas aos métodos do `NeoViewModel`.
7.  **Atualizar `main.dart`**:
    *   Simplificar `main.dart` para conter apenas a inicialização do app (`runApp`).
    *   Configurar o `ChangeNotifierProvider` no topo da árvore de widgets para disponibilizar o `NeoViewModel` para todas as telas.

Este plano garantirá uma transição suave para uma arquitetura bem estruturada e robusta.
