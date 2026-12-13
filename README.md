# projeto_atual

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Tela de consulta à API (teste)

Tela para testar a ligação do app com o backend: faz login com um usuário de exemplo,
lista os bebês dele (`GET /api/v1/babies`) e, ao tocar em um, mostra os dados, o progresso
e os próximos marcos (`GET /api/v1/babies/{id}/home`). Não usa dados locais: se a API
falhar, a tela mostra o erro, o código HTTP e a URL chamada.

1. Suba a API (branch `feature/backend`): `cd backend && docker compose up -d --build`
2. Rode o app abrindo direto na tela:

| Onde | Comando |
|---|---|
| Chrome | `flutter run -d chrome --dart-define=ROTA_INICIAL=/api-consulta` |
| Emulador Android | `flutter run --dart-define=ROTA_INICIAL=/api-consulta` (usa `10.0.2.2:8000` sozinho) |
| Celular de verdade | `flutter run --dart-define=ROTA_INICIAL=/api-consulta --dart-define=API_URL=http://IP_DO_PC:8000` |

No celular, PC e celular precisam estar na mesma rede Wi-Fi, e o firewall do Windows tem
que liberar a porta 8000. A rota também pode ser aberta de qualquer tela com
`Navigator.pushNamed(context, RoutesName.apiConsulta)`.

Usuários de teste (senha `senha123`): `maria@` (admin), `joao@` (editor), `lucia@` (só visualiza),
todos do Marcos, e `carla@`, de outra família, que não pode ver o Marcos.

Os arquivos ficam em `lib/app/modules/api_consulta/`, `lib/app/data/services/api_client.dart`
(login, token e `/api/v1`) e `lib/app/core/config/api_config.dart` (endereço da API).
