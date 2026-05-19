# Relatorio de estudo do codigo - Open_Weather_API

Data: 18/05/2026

Este relatorio foi preparado para ajudar na apresentacao/avaliacao do projeto. A ideia e explicar nao apenas o que foi feito, mas tambem como as partes do codigo se conectam.

## 1. Resumo do projeto

O projeto e um aplicativo Flutter de clima. Ele consulta a API da OpenWeather para mostrar:

- cidade atual ou cidade pesquisada;
- temperatura atual;
- sensacao termica;
- umidade;
- velocidade do vento;
- previsao por hora;
- previsao semanal.

As principais tecnologias usadas foram:

- Flutter: construcao da interface;
- Dart: linguagem de programacao;
- Riverpod: gerenciamento de estado;
- Dio: requisicoes HTTP para a API;
- flutter_dotenv: leitura da chave da API no arquivo `.env`;
- geolocator: permissao e leitura da localizacao do usuario;
- intl: formatacao de datas em portugues.

## 2. Como o projeto esta organizado

A pasta `lib` esta separada em camadas:

```text
lib/
  main.dart
  core/
    constants/
    errors/
    helpers/
    navigation/
  data/
    models/
    repositories/
  domain/
    providers/
  presentation/
    screens/
    widgets/
```

Essa separacao ajuda a organizar responsabilidades:

- `main.dart`: inicia o aplicativo.
- `core`: guarda coisas compartilhadas, como rotas, constantes, erros e helpers.
- `data`: cuida dos dados externos, como API e modelos.
- `domain`: controla o estado e a regra de busca do clima.
- `presentation`: contem as telas e widgets visuais.

## 3. Fluxo geral do aplicativo

O funcionamento principal pode ser explicado assim:

```text
main.dart
  carrega o .env
  inicia ProviderScope
  abre MyApp
  abre HomeScreen

HomeScreen
  observa weatherProvider

weatherProvider
  verifica se existe cidade selecionada
  se existir, usa latitude/longitude dessa cidade
  se nao existir, pede permissao de localizacao
  se permissao for negada, usa Sao Paulo como padrao
  chama WeatherRepository

WeatherRepository
  monta requisicao HTTP com Dio
  usa ApiConstants para pegar URL e API key
  recebe JSON da OpenWeather
  transforma JSON em WeatherModel

WeatherModel
  separa dados em current, hourly e daily

HomeScreen
  recebe WeatherModel
  desenha temperatura, cidade, umidade, vento e previsoes
```

Resposta curta para o professor:

> O app usa `main.dart` para iniciar e carregar variaveis de ambiente. A `HomeScreen` escuta um `FutureProvider` do Riverpod. Esse provider decide se usa a localizacao atual ou uma cidade pesquisada. Depois chama o repository, que faz a requisicao HTTP com Dio para a OpenWeather. O JSON recebido e convertido em models Dart e exibido na interface.

## 4. Arquivo `pubspec.yaml`

Esse arquivo declara o nome do projeto, versao do Dart/Flutter, dependencias e assets.

Pontos importantes:

```yaml
dependencies:
  dio: ^5.7.0
  flutter_riverpod: ^2.6.1
  geolocator: ^13.0.2
  flutter_dotenv: ^5.2.1
```

Explicacao:

- `dio`: usado para buscar dados na internet.
- `flutter_riverpod`: usado para gerenciar dados compartilhados entre telas/widgets.
- `geolocator`: usado para pedir permissao de localizacao e obter latitude/longitude.
- `flutter_dotenv`: usado para ler a chave da API de um arquivo `.env`.

Trecho importante:

```yaml
flutter:
  uses-material-design: true
  assets:
    - .env
```

Explicacao:

- `uses-material-design: true` permite usar componentes e icones do Material Design.
- `assets: - .env` informa ao Flutter que o arquivo `.env` deve ser empacotado junto com o app.
- Se o `.env` nao existir na raiz, o carregamento da chave falha.

## 5. Arquivo `.env`

Conteudo usado:

```env
OPENWEATHER_API_KEY=CHAVE_DA_API
```

Explicacao:

- A chave nao fica escrita diretamente no codigo.
- O app le essa chave em tempo de execucao.
- O `.gitignore` impede que o `.env` seja enviado ao GitHub.

Resposta curta para o professor:

> O `.env` foi usado para nao deixar a chave da API exposta dentro do codigo-fonte. O Flutter le esse arquivo com `flutter_dotenv`.

## 6. Arquivo `lib/main.dart`

Codigo principal:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_application/core/navigation/app_router.dart';
import 'package:flutter_application/presentation/screens/home_screen.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
```

Explicacao dos imports:

- `flutter/material.dart`: fornece os widgets principais, como `MaterialApp`, `Scaffold`, `Text`, `Container`.
- `app_router.dart`: importa o arquivo responsavel pelas rotas de navegacao.
- `home_screen.dart`: importa a tela inicial.
- `flutter_dotenv`: permite carregar o arquivo `.env`.
- `flutter_localizations`: permite usar localizacao em portugues.
- `flutter_riverpod`: permite usar `ProviderScope`, necessario para Riverpod funcionar.

```dart
Future<void> main() async {
```

Explicacao:

- `main` e o ponto de entrada do app.
- `async` permite usar `await`, porque carregar `.env` e uma operacao assincrona.

```dart
WidgetsFlutterBinding.ensureInitialized();
```

Explicacao:

- Garante que o Flutter esteja inicializado antes de carregar arquivos/assets.
- E necessario antes de `dotenv.load`.

```dart
await dotenv.load(fileName: '.env');
```

Explicacao:

- Carrega o arquivo `.env`.
- Depois disso, a chave fica disponivel em `dotenv.env['OPENWEATHER_API_KEY']`.

```dart
runApp(const ProviderScope(child: MyApp()));
```

Explicacao:

- Inicia o app.
- `ProviderScope` envolve o aplicativo inteiro para permitir que os providers do Riverpod sejam usados em qualquer tela.
- `MyApp` e o widget principal.

```dart
class MyApp extends StatelessWidget {
```

Explicacao:

- Define o widget raiz do app.
- `StatelessWidget` significa que esse widget nao tem estado interno mutavel.

```dart
return MaterialApp(
```

Explicacao:

- Cria a estrutura principal de um app Material Design.

Principais propriedades:

- `debugShowCheckedModeBanner: false`: remove a faixa "debug".
- `title: 'Weather App'`: nome do app.
- `theme: ThemeData(useMaterial3: true)`: usa o visual Material 3.
- `localizationsDelegates`: ativa suporte de idioma.
- `supportedLocales: const [Locale('pt', 'BR')]`: idioma suportado e portugues do Brasil.
- `locale: const Locale('pt', 'BR')`: forca a exibicao em pt-BR.
- `onGenerateRoute: AppRouter.generateRoute`: delega navegacao para o arquivo de rotas.
- `home: const HomeScreen()`: define a tela inicial.

## 7. Arquivo `lib/core/constants/api_constants.dart`

Codigo:

```dart
import 'package:flutter_dotenv/flutter_dotenv.dart';
```

Explicacao:

- Importa o pacote que permite ler variaveis do `.env`.

```dart
class ApiConstants {
```

Explicacao:

- Classe usada para centralizar informacoes da API.
- Evita espalhar URL e chave em varios arquivos.

```dart
static String get apiKey =>
    (dotenv.env['OPENWEATHER_API_KEY'] ?? '').trim().replaceAll('-', '');
```

Explicacao:

- Cria um getter chamado `apiKey`.
- Ele le `OPENWEATHER_API_KEY` do `.env`.
- Se nao encontrar nada, usa string vazia.
- `trim()` remove espacos antes/depois.
- `replaceAll('-', '')` remove hifens, caso a chave tenha sido digitada com separadores.

```dart
static const String baseUrl = 'https://api.openweathermap.org/data/3.0';
```

Explicacao:

- Define a URL base da API One Call 3.0 da OpenWeather.

```dart
static String oneCall({required double lat, required double lon}) =>
```

Explicacao:

- Metodo que monta a URL completa para buscar clima por latitude e longitude.
- `required` significa que `lat` e `lon` sao obrigatorios.

Parametros montados:

- `lat=$lat`: latitude.
- `lon=$lon`: longitude.
- `exclude=minutely`: remove previsao minuto a minuto.
- `appid=$apiKey`: envia a chave da API.
- `units=metric`: usa Celsius.
- `lang=pt_br`: retorna descricao em portugues.

## 8. Arquivo `lib/core/errors/exceptions.dart`

Codigo:

```dart
class WeatherExceptions implements Exception {
```

Explicacao:

- Cria uma excecao personalizada para erros ligados ao clima/API.
- `implements Exception` indica que ela se comporta como uma excecao Dart.

```dart
final String message;
```

Explicacao:

- Guarda a mensagem de erro.

```dart
WeatherExceptions(this.message);
```

Explicacao:

- Construtor que recebe a mensagem.

```dart
@override
String toString() => 'WeatherException: $message';
```

Explicacao:

- Define como o erro aparece quando convertido para texto.

## 9. Arquivo `lib/core/helpers/weather_icon_helper.dart`

Funcao do arquivo:

- Recebe o codigo do icone da OpenWeather.
- Converte esse codigo em um icone visual do Flutter.
- Tambem escolhe uma cor de acordo com o clima.

Exemplo:

```dart
case '01':
  return Icons.wb_sunny;
```

Explicacao:

- Quando a API retorna codigo iniciado por `01`, significa ceu limpo.
- O app mostra icone de sol.

Exemplo:

```dart
case '10':
  return Icons.umbrella;
```

Explicacao:

- Codigo `10` representa chuva.
- O app mostra icone de guarda-chuva.

Metodo `getColor`:

- Funciona parecido com `getIcon`.
- Para sol, retorna amarelo.
- Para chuva, retorna azul.
- Para tempestade, retorna roxo.
- Para neblina, retorna cinza.

Resposta curta para o professor:

> A API retorna codigos como `01d`, `10n`, `04d`. O helper pega os dois primeiros caracteres e transforma em icone e cor para a interface.

## 10. Arquivo `lib/data/models/weather_model.dart`

Esse arquivo transforma o JSON da API em objetos Dart.

Por que isso e importante:

- A API retorna dados em JSON.
- A interface Flutter trabalha melhor com objetos tipados.
- O model organiza os dados em classes.

### Classe `WeatherModel`

Campos:

- `lat`: latitude retornada pela API.
- `lon`: longitude retornada pela API.
- `timezone`: fuso/cidade aproximada.
- `current`: clima atual.
- `daily`: lista de previsao diaria.
- `hourly`: lista de previsao por hora.

Construtor:

```dart
WeatherModel({
  required this.lat,
  required this.lon,
  required this.timezone,
  required this.current,
  required this.daily,
  required this.hourly,
});
```

Explicacao:

- `required` obriga que todos os campos sejam informados.

Factory:

```dart
factory WeatherModel.fromJson(Map<String, dynamic> json) => WeatherModel(...)
```

Explicacao:

- `fromJson` recebe o mapa JSON da API e cria um objeto `WeatherModel`.

Trechos importantes:

```dart
current: CurrentWeather.fromJson(json['current'])
```

Explicacao:

- Pega o bloco `current` do JSON e transforma em `CurrentWeather`.

```dart
daily: (json['daily'] as List).map((e) => DailyWeather.fromJson(e)).toList()
```

Explicacao:

- Pega a lista diaria do JSON.
- Para cada item, cria um `DailyWeather`.
- Converte o resultado para lista.

```dart
hourly: (json['hourly'] as List).map((e) => HourlyWeather.fromJson(e)).toList()
```

Explicacao:

- Faz o mesmo para a previsao por hora.

### Classe `CurrentWeather`

Representa o clima atual.

Campos:

- `temp`: temperatura atual.
- `feelsLike`: sensacao termica.
- `humidity`: umidade.
- `windSpeed`: velocidade do vento.
- `description`: descricao do clima.
- `icon`: codigo do icone da OpenWeather.

Trecho:

```dart
final weather = (json['weather'] as List?)?.firstOrNull;
```

Explicacao:

- A API manda `weather` como lista.
- O app pega o primeiro item dessa lista.
- `?` evita erro se vier nulo.

Trecho:

```dart
temp: (json['temp'] as num).toDouble()
```

Explicacao:

- A API pode retornar numero inteiro ou decimal.
- `num` aceita os dois.
- `toDouble()` padroniza como decimal.

Trecho:

```dart
icon: weather?['icon'] as String? ?? '01d'
```

Explicacao:

- Tenta pegar o codigo do icone.
- Se nao existir, usa `01d` como padrao.

### Classe `DailyWeather`

Representa um dia da previsao semanal.

Trecho:

```dart
date: DateTime.fromMillisecondsSinceEpoch((json['dt'] as num).toInt() * 1000)
```

Explicacao:

- A API envia data em timestamp Unix em segundos.
- Dart trabalha com milissegundos.
- Por isso multiplica por `1000`.

Trechos:

```dart
tempMin: (json['temp']['min'] as num).toDouble()
tempMax: (json['temp']['max'] as num).toDouble()
```

Explicacao:

- Pega temperatura minima e maxima do dia.

### Classe `HourlyWeather`

Representa a previsao por hora.

Campos:

- `time`: horario.
- `temp`: temperatura.
- `icon`: icone.
- `description`: descricao.

Ligacao com a tela:

- `_HourlyView` usa `weather.hourly`.
- `_WeeklyView` usa `weather.daily`.
- `_BlueHeader` usa `weather.current`.

## 11. Arquivo `lib/data/repositories/weather_repository.dart`

Esse arquivo e responsavel por falar com a API.

### Classe `CitySuggestion`

Campos:

- `name`: nome da cidade.
- `state`: estado/regiao.
- `country`: pais.
- `lat`: latitude.
- `lon`: longitude.

Getter:

```dart
String get displayName {
  if (state.isNotEmpty) return '$name - $state, $country';
  return '$name, $country';
}
```

Explicacao:

- Monta o nome que aparece na lista de sugestoes.
- Se existir estado, mostra cidade, estado e pais.
- Se nao existir estado, mostra cidade e pais.

### Classe `WeatherRepository`

```dart
final Dio _dio;
WeatherRepository() : _dio = Dio();
```

Explicacao:

- Cria uma instancia do Dio.
- O Dio e usado para fazer requisicoes HTTP.

### Metodo `fetchWeather`

```dart
Future<WeatherModel> fetchWeather({required double lat, required double lon})
```

Explicacao:

- Busca o clima usando latitude e longitude.
- Retorna um `Future<WeatherModel>`, porque a resposta da internet demora.

Trecho:

```dart
final response = await _dio.get(ApiConstants.oneCall(lat: lat, lon: lon));
```

Explicacao:

- Monta a URL com `ApiConstants.oneCall`.
- Faz uma requisicao GET.
- Espera a resposta com `await`.

Trecho:

```dart
if (response.statusCode == 200) {
  return WeatherModel.fromJson(response.data);
}
```

Explicacao:

- HTTP 200 significa sucesso.
- Se deu certo, transforma JSON em `WeatherModel`.

Trecho:

```dart
throw WeatherExceptions('Erro ao buscar dados: ${response.statusCode}');
```

Explicacao:

- Se a API retornar outro status, dispara erro personalizado.

Trecho:

```dart
} on DioException catch (e) {
  throw WeatherExceptions(e.message ?? 'Erro de conexao');
}
```

Explicacao:

- Captura erros do Dio, como internet, timeout ou falha de servidor.
- Transforma em `WeatherExceptions`.

### Metodo `fetchCitySuggestions`

Funcao:

- Buscar sugestoes de cidades digitadas pelo usuario.

Trecho:

```dart
if (cityName.trim().isEmpty) return [];
```

Explicacao:

- Se o campo estiver vazio, nao chama a API.

Trecho:

```dart
_dio.get('https://api.openweathermap.org/geo/1.0/direct', queryParameters: ...)
```

Explicacao:

- Chama a API de geocoding da OpenWeather.
- Essa API transforma nome de cidade em latitude/longitude.

Parametros:

- `q`: cidade digitada.
- `limit: 5`: no maximo 5 sugestoes.
- `appid`: chave da API.

Trecho:

```dart
return (response.data as List).map((item) { ... }).toList();
```

Explicacao:

- A API retorna lista.
- Cada item vira um objeto `CitySuggestion`.

Ligacao com o app:

- `_SearchBar` chama `fetchCitySuggestions`.
- Ao selecionar cidade, salva lat/lon em `selectedLocationProvider`.
- `weatherProvider` percebe a mudanca e busca clima da nova cidade.

## 12. Arquivo `lib/domain/providers/weather_provider.dart`

Esse arquivo liga dados, estado e UI.

Imports:

- `weather_model.dart`: tipo de dado retornado.
- `weather_repository.dart`: classe que chama a API.
- `flutter_riverpod.dart`: providers.
- `geolocator.dart`: localizacao.

Provider:

```dart
final weatherRepositoryProvider = Provider((ref) => WeatherRepository());
```

Explicacao:

- Cria e disponibiliza o repository para outros providers/widgets.

Provider:

```dart
final selectedLocationProvider = StateProvider<Map<String, double>?>((ref) => null);
```

Explicacao:

- Guarda latitude e longitude da cidade escolhida.
- Comeca como `null`, porque no inicio nenhuma cidade foi escolhida.

Provider:

```dart
final selectedCityNameProvider = StateProvider<String?>((ref) => null);
```

Explicacao:

- Guarda o nome da cidade escolhida para exibir na tela.

Provider principal:

```dart
final weatherProvider = FutureProvider<WeatherModel>((ref) async { ... });
```

Explicacao:

- E um provider assincrono.
- Retorna um `WeatherModel` no futuro.
- A tela consegue tratar tres estados: carregando, erro e dados.

Trecho:

```dart
final selectedLocation = ref.watch(selectedLocationProvider);
```

Explicacao:

- Observa a localizacao selecionada.
- Quando ela muda, o provider executa novamente.

Trecho:

```dart
final repo = ref.read(weatherRepositoryProvider);
```

Explicacao:

- Pega o repository para chamar a API.

Trecho:

```dart
if (selectedLocation != null) {
  return repo.fetchWeather(...)
}
```

Explicacao:

- Se o usuario escolheu uma cidade, usa a latitude/longitude dessa cidade.

Trecho:

```dart
final permission = await Geolocator.requestPermission();
```

Explicacao:

- Pede permissao de localizacao ao usuario/navegador.

Trecho:

```dart
if (permission == LocationPermission.denied ||
    permission == LocationPermission.deniedForever) {
  ref.read(selectedCityNameProvider.notifier).state = 'Sao Paulo';
  return repo.fetchWeather(lat: -23.5505, lon: -46.6333);
}
```

Explicacao:

- Se a permissao for negada, o app nao quebra.
- Define Sao Paulo como nome exibido.
- Busca o clima de Sao Paulo usando coordenadas fixas.

Trecho:

```dart
final position = await Geolocator.getCurrentPosition();
return repo.fetchWeather(lat: position.latitude, lon: position.longitude);
```

Explicao:

- Se a permissao for aceita, pega a posicao real.
- Busca clima usando latitude e longitude reais.

Resposta curta para o professor:

> O `weatherProvider` e o centro do fluxo. Ele decide se o clima vem da localizacao atual, de uma cidade pesquisada ou do fallback Sao Paulo.

## 13. Arquivo `lib/presentation/screens/home_screen.dart`

Esse e o principal arquivo visual.

### `edgeMenuKey`

```dart
final GlobalKey<EdgeMenuState> edgeMenuKey = GlobalKey<EdgeMenuState>();
```

Explicacao:

- Permite que a `HomeScreen` abra o menu lateral chamando `edgeMenuKey.currentState?.open()`.

### Classe `HomeScreen`

```dart
class HomeScreen extends ConsumerWidget
```

Explicacao:

- `ConsumerWidget` e um widget do Riverpod.
- Ele permite acessar `WidgetRef ref`.

Trecho:

```dart
final weaterAsync = ref.watch(weatherProvider);
```

Explicacao:

- A tela observa o provider principal.
- O retorno e assincrono, entao pode estar carregando, com erro ou com dados.

Trecho:

```dart
weaterAsync.when(
  loading: () => const _LoadingView(),
  error: (e, _) => _ErrorView(message: e.toString()),
  data: (weather) => _WeatherView(weather: weather),
)
```

Explicacao:

- `loading`: mostra carregamento.
- `error`: mostra erro.
- `data`: mostra a tela com clima.

### `_LoadingView`

Mostra uma tela azul com `CircularProgressIndicator`.

### `_ErrorView`

Mostra a mensagem de erro no centro da tela.

### `_WeatherView`

E `StatefulWidget` porque controla estado local:

- `_showHourly`: alterna entre previsao por hora e semanal.
- `_headerHeight`: guarda altura do cabecalho para posicionar a busca.
- `_headerKey`: chave usada para medir o cabecalho.

Trecho:

```dart
WidgetsBinding.instance.addPostFrameCallback((_) { ... });
```

Explicacao:

- Espera a tela renderizar para medir a altura real do cabecalho.

### `_BlueHeader`

Mostra a parte azul superior:

- menu;
- hora;
- data;
- nome da cidade;
- temperatura;
- descricao;
- icone;
- umidade;
- vento;
- UV fixo.

Trecho:

```dart
final selectedName = ref.watch(selectedCityNameProvider);
```

Explicacao:

- Observa o nome da cidade selecionada.

Trecho:

```dart
final cityName =
    selectedName ?? weather.timezone.split('/').last.replaceAll('_', ' ');
```

Explicacao:

- Se o usuario selecionou cidade, usa esse nome.
- Se nao, tenta usar o timezone retornado pela API.

Trecho:

```dart
WeatherIconHelper.getIcon(weather.current.icon)
WeatherIconHelper.getColor(weather.current.icon)
```

Explicacao:

- Converte codigo da API em icone e cor.

### `_StatPill`

Widget pequeno que mostra informacoes como:

- umidade;
- vento;
- UV.

Ele recebe:

- `label`: texto menor;
- `value`: valor principal;
- `icon`: icone opcional.

### `_SearchBar`

E `ConsumerStatefulWidget` porque:

- tem estado local (`TextEditingController`, `FocusNode`, sugestoes, loading);
- tambem usa Riverpod para alterar cidade selecionada.

Trecho:

```dart
final _controller = TextEditingController();
```

Explicacao:

- Controla o texto digitado no campo.

Trecho:

```dart
final _focusNode = FocusNode();
```

Explicacao:

- Permite saber se o campo esta focado.

Trecho:

```dart
List<CitySuggestion> _suggestions = [];
```

Explicacao:

- Guarda a lista de cidades retornadas pela API de geocoding.

Metodo `_onTextChanged`:

- Executa sempre que o usuario digita.
- Se tiver menos de 2 caracteres, limpa sugestoes.
- Se tiver 2 ou mais, chama `repo.fetchCitySuggestions`.
- Atualiza a lista de sugestoes.

Metodo `_selectCity`:

```dart
ref.read(selectedLocationProvider.notifier).state = {
  'lat': city.lat,
  'lon': city.lon,
};
ref.read(selectedCityNameProvider.notifier).state = city.displayName;
```

Explicacao:

- Salva latitude/longitude da cidade escolhida.
- Salva o nome da cidade.
- Isso faz o `weatherProvider` rodar novamente e buscar o clima da nova cidade.

### `_BottomSheet`

Mostra a parte inferior:

- seletor "Por hora" / "Semanal";
- lista de previsoes.

Recebe:

- `weather`: dados do clima.
- `showHourly`: se deve mostrar por hora.
- `onTabChanged`: funcao para alternar abas.

### `_HourlyView`

Trecho:

```dart
final hours = weather.hourly.take(5).toList();
```

Explicacao:

- Pega somente as 5 primeiras previsoes por hora.

Trecho:

```dart
final label = i == 0 ? 'Agora' : DateFormat('HH\\'h\\'').format(h.time);
```

Explicacao:

- A primeira linha aparece como "Agora".
- As outras aparecem como horario, por exemplo `17h`.

### `_WeeklyView`

Trecho:

```dart
final days = weather.daily.skip(1).take(7).toList();
```

Explicacao:

- Ignora o dia atual.
- Mostra os proximos 7 dias.

Trecho:

```dart
final dayName = DateFormat('EEEE', 'pt_BR').format(d.date);
```

Explicacao:

- Formata o dia da semana em portugues.

### `_Tab`

Widget usado para alternar entre previsao por hora e semanal.

Usa:

- `GestureDetector` para detectar clique;
- `AnimatedContainer` para animar a mudanca visual;
- cor diferente quando esta ativo.

## 14. Arquivo `lib/presentation/widgets/edge_menu.dart`

Esse arquivo cria o menu lateral.

### `EdgeMenu`

Recebe:

```dart
final Widget child;
```

Explicacao:

- O menu envolve uma tela filha.
- No caso principal, a filha e a `Scaffold` da HomeScreen.

### `EdgeMenuState`

Possui:

- `_controller`: controla a animacao.
- `_slideAnimation`: define o movimento lateral.
- `_isOpen`: indica se o menu esta aberto.

Trecho:

```dart
with SingleTickerProviderStateMixin
```

Explicacao:

- Permite que o widget forneca sincronizacao para animacao.

Metodo `open`:

- Define `_isOpen = true`.
- Roda animacao para frente.

Metodo `close`:

- Roda animacao reversa.
- Depois define `_isOpen = false`.

Metodo `_navigate`:

- Fecha o menu.
- Espera 300 ms.
- Navega para a rota selecionada com `Navigator.pushNamed`.

### `_MenuPanel`

Desenha o painel azul claro do menu.

Inclui:

- botao fechar;
- Inicio;
- Mapa;
- Favoritos;
- Alertas;
- Configuracoes;
- Sobre.

### `_MenuItem`

Desenha cada item do menu.

Recebe:

- icone;
- texto;
- funcao `onTap`.

### `_MenuDivider`

Cria uma linha visual separando grupos do menu.

## 15. Arquivo `lib/core/navigation/app_router.dart`

Esse arquivo centraliza as rotas.

Constantes:

```dart
static const String home = '/';
static const String map = '/map';
static const String favorites = '/favorites';
static const String alerts = '/alerts';
static const String settings = '/settings';
static const String about = '/about';
```

Explicacao:

- Cada constante representa um caminho de navegacao.

Metodo:

```dart
static Route<dynamic> generateRoute(RouteSettings settings)
```

Explicacao:

- Recebe a rota solicitada.
- Usa `switch` para decidir qual tela abrir.

Exemplo:

```dart
case map:
  return MaterialPageRoute(builder: (_) => const MapScreen());
```

Explicacao:

- Se a rota for `/map`, abre `MapScreen`.

Default:

```dart
default:
  return MaterialPageRoute(builder: (_) => const HomeScreen());
```

Explicacao:

- Se a rota nao existir, volta para a tela inicial.

## 16. Telas secundarias

Arquivos:

- `about_screen.dart`
- `alerts_screen.dart`
- `favorites_screen.dart`
- `map_screen.dart`
- `settings_screen.dart`

Essas telas seguem o mesmo padrao:

- importam `flutter/material.dart`;
- criam uma classe `StatelessWidget`;
- retornam um `Scaffold`;
- mostram um `AppBar`;
- mostram um texto central informando que a funcionalidade esta em breve.

Exemplo:

```dart
return Scaffold(
  appBar: AppBar(...),
  body: const Center(child: Text('Mapa em Breve')),
);
```

Explicacao:

- `Scaffold` cria a estrutura da tela.
- `AppBar` mostra a barra superior.
- `Center` centraliza o texto.

Resposta curta para o professor:

> Essas telas foram criadas como placeholders. Elas ja estao ligadas ao menu e as rotas, mas ainda nao possuem funcionalidades completas.

## 17. Arquivo `test/widget_test.dart`

Objetivo:

- Verificar se o app consegue renderizar uma situacao controlada.

Trecho:

```dart
testWidgets('shows error state when weather is unavailable', (tester) async {
```

Explicacao:

- Cria um teste de widget Flutter.

Trecho:

```dart
ProviderScope(
  overrides: [
    weatherProvider.overrideWith((ref) async {
      throw Exception('Weather unavailable');
    }),
  ],
  child: const MyApp(),
)
```

Explicacao:

- Cria o app dentro de `ProviderScope`.
- Sobrescreve o `weatherProvider` para simular erro.
- Assim o teste nao depende de internet, API ou localizacao real.

Trecho:

```dart
expect(find.byType(CircularProgressIndicator), findsNothing);
expect(find.textContaining('Weather unavailable'), findsOneWidget);
```

Explicacao:

- Confirma que o loading saiu.
- Confirma que a mensagem de erro aparece.

## 18. Como as partes se interligam

### Ligacao 1: `.env` -> `ApiConstants`

```text
.env
  OPENWEATHER_API_KEY

api_constants.dart
  dotenv.env['OPENWEATHER_API_KEY']
```

Sem `.env`, a API key nao e carregada.

### Ligacao 2: `HomeScreen` -> `weatherProvider`

```text
HomeScreen
  ref.watch(weatherProvider)
```

A tela depende do provider para saber se mostra loading, erro ou dados.

### Ligacao 3: `weatherProvider` -> `WeatherRepository`

```text
weatherProvider
  repo.fetchWeather(...)
```

O provider decide quais coordenadas usar e pede os dados ao repository.

### Ligacao 4: `WeatherRepository` -> `ApiConstants`

```text
WeatherRepository
  ApiConstants.oneCall(lat, lon)
```

O repository monta a URL usando constantes e chave da API.

### Ligacao 5: `WeatherRepository` -> `WeatherModel`

```text
response.data
  WeatherModel.fromJson(response.data)
```

O JSON da API e convertido em objeto Dart.

### Ligacao 6: `WeatherModel` -> widgets visuais

```text
weather.current -> cabecalho
weather.hourly  -> previsao por hora
weather.daily   -> previsao semanal
```

Os widgets usam os dados ja organizados pelo model.

### Ligacao 7: Busca de cidade

```text
TextField
  _onTextChanged
  fetchCitySuggestions
  _selectCity
  selectedLocationProvider
  weatherProvider roda novamente
  fetchWeather nova cidade
```

Esse e o fluxo da pesquisa.

## 19. Perguntas provaveis do professor e respostas curtas

### Por que usar `.env`?

Para nao deixar a chave da API escrita diretamente no codigo e facilitar troca de chave sem alterar arquivos Dart.

### O que e Riverpod?

E uma biblioteca de gerenciamento de estado. Neste projeto ela permite compartilhar o clima atual, cidade selecionada e repository entre widgets.

### O que e `FutureProvider`?

E um provider do Riverpod usado para dados assincronos. Ele lida com loading, erro e sucesso.

### Por que usar Dio?

Para fazer requisicoes HTTP de forma organizada. O Dio busca os dados da OpenWeather.

### O que e repository?

E a classe responsavel por acessar dados externos. Neste projeto, `WeatherRepository` conversa com a API.

### O que e model?

E uma classe que representa os dados do sistema. `WeatherModel` representa o clima retornado pela API.

### Por que o app usa latitude e longitude?

A API One Call da OpenWeather busca clima por coordenadas geograficas, nao diretamente por nome de cidade.

### Entao como funciona a busca por nome?

Primeiro a API de geocoding transforma nome de cidade em latitude/longitude. Depois a One Call busca o clima dessas coordenadas.

### Por que foi criado fallback para Sao Paulo?

Porque no navegador o usuario pode negar permissao de localizacao. Antes o app quebrava; agora ele continua funcionando com uma cidade padrao.

### O que acontece quando seleciona uma cidade?

O app salva a latitude/longitude no `selectedLocationProvider`. Como o `weatherProvider` observa esse provider, ele executa novamente e atualiza a tela.

### Por que existe `setState` e Riverpod ao mesmo tempo?

Riverpod guarda estado compartilhado do clima/cidade. `setState` e usado apenas para estado local da tela, como mostrar sugestoes da busca e alternar aba por hora/semanal.

## 20. Roteiro de apresentacao de 2 minutos

1. O app inicia em `main.dart`, carrega o `.env` e abre o `ProviderScope`.
2. A tela inicial `HomeScreen` observa o `weatherProvider`.
3. O `weatherProvider` verifica se existe cidade escolhida. Se nao existir, tenta usar localizacao atual.
4. Se a localizacao for negada, usa Sao Paulo como padrao.
5. O `WeatherRepository` faz a chamada HTTP usando Dio.
6. A URL e montada em `ApiConstants`, incluindo a API key.
7. A resposta JSON e convertida em `WeatherModel`.
8. A interface usa `weather.current`, `weather.hourly` e `weather.daily` para mostrar os dados.
9. A busca de cidade usa geocoding para obter latitude/longitude e atualizar o clima.
10. O projeto foi validado com `flutter analyze`, `flutter test` e execucao no Chrome.

## 21. O que estudar para defender bem

Estudem nesta ordem:

1. Flutter basico: `MaterialApp`, `Scaffold`, `Widget`, `StatelessWidget`, `StatefulWidget`.
2. Dart basico: classes, construtores, `final`, `required`, `async/await`, `Future`.
3. JSON e models: como transformar `Map<String, dynamic>` em classe.
4. HTTP/API: metodo GET, status code 200, query parameters.
5. Riverpod: `ProviderScope`, `Provider`, `StateProvider`, `FutureProvider`, `ref.watch`, `ref.read`.
6. Geolocator: permissao de localizacao e coordenadas.
7. `.env`: variaveis de ambiente e seguranca da chave.
8. Navegacao: `Navigator.pushNamed` e rotas.

## 22. Links de estudo recomendados

Documentacao oficial:

- Flutter - buscar dados da internet: https://docs.flutter.dev/cookbook/networking/fetch-data
- Flutter - gerenciamento de estado: https://docs.flutter.dev/data-and-backend/state-mgmt/intro
- Riverpod - introducao/getting started: https://riverpod.dev/docs/introduction/getting_started
- Dio no pub.dev: https://pub.dev/packages/dio
- Geolocator no pub.dev: https://pub.dev/packages/geolocator
- flutter_dotenv no pub.dev: https://pub.dev/packages/flutter_dotenv
- OpenWeather One Call API 3.0: https://openweathermap.org/api/one-call-3
- OpenWeather Geocoding API: https://openweathermap.org/api/geocoding-api

Pesquisas prontas no YouTube:

- Flutter para iniciantes portugues: https://www.youtube.com/results?search_query=flutter+para+iniciantes+portugues
- Flutter API REST Dio portugues: https://www.youtube.com/results?search_query=flutter+api+rest+dio+portugues
- Flutter Riverpod portugues: https://www.youtube.com/results?search_query=flutter+riverpod+portugues
- Flutter geolocator portugues: https://www.youtube.com/results?search_query=flutter+geolocator+portugues
- Flutter dotenv API key: https://www.youtube.com/results?search_query=flutter+dotenv+api+key
- Dart async await Future portugues: https://www.youtube.com/results?search_query=dart+async+await+future+portugues

## 23. Conclusao

Para defender o projeto, o ponto principal e entender o fluxo:

```text
Usuario abre app
  -> Flutter inicia
  -> .env carrega API key
  -> Riverpod controla estado
  -> Provider decide localizacao/cidade
  -> Repository chama OpenWeather
  -> Model organiza JSON
  -> Interface mostra dados
```

Se conseguirem explicar esse fluxo, voces conseguem responder a maior parte das perguntas do professor.
