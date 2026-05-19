# Clima Agora

Aplicativo Flutter para consulta de clima usando a API da OpenWeather.

O app permite:

- carregar clima pela localizacao do usuario;
- usar Sao Paulo como cidade padrao caso a permissao de localizacao seja negada;
- buscar cidades pelo nome;
- exibir temperatura atual, sensacao termica, umidade, vento e previsoes por hora/semana.

## Tecnologias

- Flutter
- Dart
- Riverpod
- Dio
- Geolocator
- flutter_dotenv
- OpenWeather API

## Como rodar o projeto

1. Instale as dependencias:

```powershell
flutter pub get
```

2. Crie um arquivo `.env` na raiz do projeto.

3. Copie o conteudo de `.env.example` para `.env` e informe sua chave da OpenWeather:

```env
OPENWEATHER_API_KEY=sua_chave_da_openweather_aqui
```

4. Rode o app no Chrome:

```powershell
flutter run -d chrome
```

## Observacao sobre a chave da API

O arquivo `.env` nao deve ser enviado para o GitHub, pois contem uma chave privada de API.

Este repositorio inclui apenas `.env.example`, que serve como modelo.

## Validacao

Comandos usados para validar o projeto:

```powershell
flutter analyze
flutter test
flutter build web
```

## Relatorios

O projeto inclui relatorios de apoio:

- `RELATORIO_EXECUCAO.md`: explica o que foi necessario configurar para rodar o projeto.
- `RELATORIO_ESTUDO_CODIGO.md`: explica a estrutura do codigo e como as partes se conectam.
