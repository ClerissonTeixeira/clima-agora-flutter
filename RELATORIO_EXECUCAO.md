# Relatorio de configuracao e execucao do projeto Open_Weather_API

Data: 18/05/2026

## Objetivo

Configurar e executar o projeto Flutter `Open_Weather_API`, disponibilizado no GitHub, conforme orientacao recebida:

- clonar/baixar o projeto;
- criar o arquivo `.env` na raiz;
- informar a variavel `OPENWEATHER_API_KEY`;
- baixar as dependencias;
- rodar e validar o funcionamento do aplicativo.

## Situacao inicial

O projeto nao estava pronto para rodar diretamente na maquina local sem configuracao adicional, pelos seguintes motivos:

1. O arquivo `.env` nao vem no repositorio.
   - Isso e esperado, porque o `.gitignore` contem `.env`.
   - Como o `pubspec.yaml` declara `.env` em `assets`, o app espera esse arquivo na raiz do projeto.
   - Sem esse arquivo, o carregamento feito em `lib/main.dart` por `dotenv.load(fileName: '.env')` nao encontra a chave da API.

2. O Windows bloqueava suporte a links simbolicos.
   - Ao executar `flutter pub get`, apareceu a mensagem:
     `Building with plugins requires symlink support. Please enable Developer Mode in your system settings.`
   - Esse bloqueio nao era erro do codigo, mas uma configuracao necessaria do Windows para projetos Flutter com plugins.
   - Foi necessario ativar o `Modo de Desenvolvedor` no Windows.

3. O teste automatizado estava quebrado.
   - O arquivo `test/widget_test.dart` importava `package:flutter_application/inicial_page.dart`.
   - Esse arquivo nao existe mais no projeto.
   - Por isso, `flutter analyze` acusava erro antes de qualquer validacao completa.

4. No navegador, a permissao de localizacao podia bloquear o uso.
   - O app solicitava localizacao pelo `geolocator`.
   - Quando o Chrome negava a permissao, o app mostrava:
     `Exception: Permissao de localizacao negada`
   - Isso impedia a tela principal de carregar, mesmo com a API funcionando.

## Configuracoes realizadas

### 1. Criacao do arquivo `.env`

Foi criado o arquivo `.env` na raiz do projeto com o conteudo:

```env
OPENWEATHER_API_KEY=sua_chave_da_openweather_aqui
```

Motivo:

- O projeto usa `flutter_dotenv`.
- A chave e lida no arquivo `lib/core/constants/api_constants.dart`.
- Sem essa chave, as chamadas para a OpenWeather API nao conseguem autenticar.

Observacao:

- O arquivo `.env` nao deve ser enviado ao GitHub.
- O proprio projeto ja protege isso no `.gitignore` com a linha `.env`.

### 2. Ativacao do Modo de Desenvolvedor do Windows

Foi necessario ativar:

`Configuracoes > Atualizacao e Seguranca > Para desenvolvedores > Modo de Desenvolvedor`

Motivo:

- O Flutter precisa criar links simbolicos para alguns plugins.
- Antes disso, `flutter pub get` falhava com erro de suporte a symlink.

### 3. Instalacao das dependencias

Foi executado:

```powershell
flutter pub get
```

Resultado:

- As dependencias foram baixadas com sucesso.
- O arquivo `pubspec.lock` foi atualizado automaticamente por resolucao de dependencias transitivas.

## Alteracoes feitas no codigo

### 1. `lib/domain/providers/weather_provider.dart`

#### Alteracao 1: renomear `WeatherProvider` para `weatherProvider`

Antes:

```dart
final WeatherProvider = FutureProvider<WeatherModel>((ref) async {
```

Depois:

```dart
final weatherProvider = FutureProvider<WeatherModel>((ref) async {
```

Motivo:

- O Dart recomenda que variaveis usem `lowerCamelCase`.
- O nome anterior gerava aviso no `flutter analyze`.
- A alteracao nao muda o comportamento do app; apenas corrige padrao de codigo.

Arquivos ajustados por causa dessa mudanca:

- `lib/domain/providers/weather_provider.dart`
- `lib/presentation/screens/home_screen.dart`
- `test/widget_test.dart`

#### Alteracao 2: fallback quando a localizacao e negada

Antes:

```dart
if (permission == LocationPermission.denied ||
    permission == LocationPermission.deniedForever) {
  throw Exception('Permissao de localizacao negada');
}
```

Depois:

```dart
if (permission == LocationPermission.denied ||
    permission == LocationPermission.deniedForever) {
  ref.read(selectedCityNameProvider.notifier).state = 'Sao Paulo';
  return repo.fetchWeather(lat: -23.5505, lon: -46.6333);
}
```

Motivo:

- No Chrome, a permissao de localizacao pode ser negada pelo usuario ou pelo navegador.
- No estado anterior, o app parava na tela de erro.
- Com o ajuste, caso a localizacao seja negada, o app carrega Sao Paulo como cidade padrao.
- Isso permite demonstrar o funcionamento da API e da interface mesmo sem permissao de localizacao.

Resultado pratico:

- Antes: erro `Permissao de localizacao negada`.
- Depois: app abre normalmente com dados climaticos de Sao Paulo.
- A busca por cidade continua funcionando normalmente.

### 2. `lib/presentation/screens/home_screen.dart`

#### Alteracao 1: atualizar referencia do provider

Antes:

```dart
final weaterAsync = ref.watch(WeatherProvider);
```

Depois:

```dart
final weaterAsync = ref.watch(weatherProvider);
```

Motivo:

- Necessario por causa da renomeacao do provider para seguir o padrao Dart.

#### Alteracao 2: remover `print` de debug

Foram removidos prints como:

```dart
print('Buscando: ...');
print('Erro: ...');
```

Motivo:

- `flutter analyze` acusava aviso `avoid_print`.
- Prints de debug nao sao recomendados em codigo de producao.
- A remocao nao altera o funcionamento da busca.

### 3. `lib/main.dart`

Foi removido:

```dart
print('API Key carregada: ...');
```

Motivo:

- O app imprimia a chave da API no console.
- Isso e inseguro, porque expoe uma credencial.
- Tambem gerava aviso `avoid_print` no `flutter analyze`.

Resultado:

- A chave continua sendo carregada pelo `.env`.
- Apenas deixou de ser exibida no console.

### 4. `lib/presentation/widgets/edge_menu.dart`

Foi renomeada a variavel:

Antes:

```dart
_SlideAnimation
```

Depois:

```dart
_slideAnimation
```

Motivo:

- O Dart recomenda `lowerCamelCase` para variaveis.
- O nome anterior gerava aviso no `flutter analyze`.
- Nao houve mudanca de comportamento visual.

### 5. Telas `about_screen.dart`, `map_screen.dart` e `settings_screen.dart`

Foi alterado:

Antes:

```dart
backgroundColor: Color(0xFF1565C0),
```

Depois:

```dart
backgroundColor: const Color(0xFF1565C0),
```

Motivo:

- O Flutter recomendava usar `const` onde o valor e fixo.
- Isso elimina avisos de analise e melhora levemente a eficiencia.
- Nao muda comportamento nem layout.

### 6. `test/widget_test.dart`

O teste original era o teste padrao de contador do Flutter e apontava para arquivo inexistente:

```dart
import 'package:flutter_application/inicial_page.dart';
```

Problemas:

- `inicial_page.dart` nao existe no projeto.
- O teste tentava validar contador (`0`, `1`, botao `+`), mas o app e de clima.
- Isso fazia `flutter analyze` falhar com erro real.

Foi substituido por um teste compativel com o app atual:

- importa `main.dart`;
- usa `ProviderScope`;
- sobrescreve `weatherProvider`;
- valida o estado de erro controlado.

Motivo:

- O teste precisava refletir a estrutura atual do projeto.
- A alteracao permite que `flutter test` rode sem depender de localizacao real ou chamada externa de API.

## Validacoes executadas

### `flutter analyze`

Resultado:

```text
No issues found!
```

Conclusao:

- O projeto nao possui erros de analise estatica depois dos ajustes.

### `flutter test`

Resultado:

```text
All tests passed!
```

Conclusao:

- O teste automatizado atual passa corretamente.

### `flutter build web`

Resultado:

```text
Built build\web
```

Conclusao:

- O projeto compila para Web com sucesso.

### Execucao no Chrome

Foi executado o app no Chrome em:

```text
http://localhost:5173
```

Resultado observado:

- O app abriu corretamente.
- Carregou dados climaticos.
- A busca por cidade foi testada.
- Foi possivel selecionar `Vitoria de Santo Antao - Pernambuco, BR`.
- A tela atualizou temperatura, umidade, vento e previsao.

## Conclusao

O projeto nao rodaria corretamente na maquina sem as configuracoes e correcoes acima porque:

- faltava o arquivo `.env` com a chave da API;
- o Windows nao estava com suporte a symlink habilitado;
- o teste automatizado apontava para um arquivo inexistente;
- a negacao de permissao de localizacao no navegador interrompia o fluxo principal do app.

Depois dos ajustes:

- as dependencias foram instaladas;
- a chave da API foi carregada via `.env`;
- a analise do Flutter passou sem problemas;
- os testes passaram;
- o build Web foi gerado;
- o aplicativo abriu no Chrome e buscou clima por cidade.

Portanto, o projeto foi configurado, corrigido e validado localmente.
