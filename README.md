<div align="center">

<img src="https://api.iconify.design/logos/flutter.svg" width="90" alt="Flutter logo" />

# DM

**A Flutter mobile app starter built on Clean Architecture**

Networking with **Dio** · Dependency injection with **get_it** · Navigation with **go_router**

<p>
  <img src="https://skillicons.dev/icons?i=flutter,dart,androidstudio,apple,github" alt="Tech icons" />
</p>

![Flutter](https://img.shields.io/badge/Flutter-3.50-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.14-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Android](https://img.shields.io/badge/Android-3DDC84?style=for-the-badge&logo=android&logoColor=white)
![iOS](https://img.shields.io/badge/iOS-000000?style=for-the-badge&logo=apple&logoColor=white)

![Dio](https://img.shields.io/badge/dio-5.11-4B8BBE?style=flat-square)
![get_it](https://img.shields.io/badge/get__it-9.3-8E44AD?style=flat-square)
![go_router](https://img.shields.io/badge/go__router-18.2-E67E22?style=flat-square)
![Architecture](https://img.shields.io/badge/architecture-clean-2ECC71?style=flat-square)

</div>

---

## <img src="https://api.iconify.design/lucide/sparkles.svg?color=%2302569B" width="24" align="top" alt="" /> Features

| | Feature | Details |
| :---: | --- | --- |
| <img src="https://api.iconify.design/lucide/layers.svg?color=%2302569B" width="22" alt="" /> | **Clean Architecture** | Each feature is split into `domain`, `data` and `presentation` layers |
| <img src="https://api.iconify.design/lucide/globe.svg?color=%2302569B" width="22" alt="" /> | **Dio HTTP client** | Base URL, timeouts, an auth interceptor and debug logging |
| <img src="https://api.iconify.design/lucide/syringe.svg?color=%2302569B" width="22" alt="" /> | **get_it** | All dependencies are registered in one place |
| <img src="https://api.iconify.design/lucide/route.svg?color=%2302569B" width="22" alt="" /> | **go_router** | Named routes, path parameters and a "page not found" screen |
| <img src="https://api.iconify.design/lucide/shield-check.svg?color=%2302569B" width="22" alt="" /> | **Typed error handling** | A `Result<T>` (`Ok` / `Err`) with `Failure` classes, no extra packages |
| <img src="https://api.iconify.design/lucide/refresh-cw.svg?color=%2302569B" width="22" alt="" /> | **Example feature** | Posts list and detail screens with loading, error, retry and pull-to-refresh |
| <img src="https://api.iconify.design/lucide/sun-moon.svg?color=%2302569B" width="22" alt="" /> | **Material 3** | Light and dark themes |
| <img src="https://api.iconify.design/lucide/flask-conical.svg?color=%2302569B" width="22" alt="" /> | **Unit tests** | Tests for the presentation logic, using a fake repository |

## <img src="https://api.iconify.design/lucide/blocks.svg?color=%2302569B" width="24" align="top" alt="" /> Architecture

```
┌──────────────────────────────────────────────┐
│  Presentation   pages · controllers           │
└───────────────────────┬──────────────────────┘
                        │ calls
┌───────────────────────▼──────────────────────┐
│  Domain         entities · use cases ·        │
│                 repository interfaces         │
└───────────────────────▲──────────────────────┘
                        │ implements
┌───────────────────────┴──────────────────────┐
│  Data           models · data sources (Dio) · │
│                 repository implementations    │
└──────────────────────────────────────────────┘
```

The **domain** layer is pure Dart and depends on nothing else. The **data** layer turns network errors into `Failure`s, so the UI only ever receives a `Result`.

## <img src="https://api.iconify.design/lucide/folder-tree.svg?color=%2302569B" width="24" align="top" alt="" /> Project structure

```
lib/
├── core/
│   ├── di/            # get_it setup (sl)
│   ├── error/         # exceptions & failures
│   ├── network/       # Dio client, interceptors, endpoints
│   ├── result/        # Result<T>: Ok / Err
│   ├── router/        # GoRouter & route names
│   └── usecase/       # UseCase base contract
├── features/
│   └── posts/
│       ├── data/          # models, remote data source, repository impl
│       ├── domain/        # entities, repository contract, use cases
│       └── presentation/  # controllers & pages
├── app.dart           # MaterialApp.router
└── main.dart          # entry point: sets up DI, then runApp
```

## <img src="https://api.iconify.design/lucide/rocket.svg?color=%2302569B" width="24" align="top" alt="" /> Getting started

**Prerequisites:** Flutter SDK 3.50+ and an Android emulator, iOS simulator or physical device.

```bash
git clone https://github.com/Gemeda4927/DM.git
cd DM
flutter pub get
flutter run
```

Run the tests and static analysis:

```bash
flutter test
flutter analyze
```

## <img src="https://api.iconify.design/lucide/settings.svg?color=%2302569B" width="24" align="top" alt="" /> Configuration

Set your API base URL in [`lib/core/network/api_endpoints.dart`](lib/core/network/api_endpoints.dart):

```dart
static const String baseUrl = 'https://your-api.com';
```

To add auth tokens, edit `AuthInterceptor` in [`lib/core/network/dio_client.dart`](lib/core/network/dio_client.dart).

## <img src="https://api.iconify.design/lucide/square-plus.svg?color=%2302569B" width="24" align="top" alt="" /> Adding a new feature

1. Copy `lib/features/posts` and rename it.
2. Define the **entity**, **repository interface** and **use cases** in `domain/`.
3. Implement the **model**, **data source** and **repository** in `data/`.
4. Build the **controller** and **pages** in `presentation/`.
5. Register everything in `core/di/injection.dart`.
6. Add the routes in `core/router/app_router.dart`.

## <img src="https://api.iconify.design/lucide/package.svg?color=%2302569B" width="24" align="top" alt="" /> Tech stack

| Package | Purpose |
| --- | --- |
| [dio](https://pub.dev/packages/dio) | HTTP client & interceptors |
| [get_it](https://pub.dev/packages/get_it) | Dependency injection / service locator |
| [go_router](https://pub.dev/packages/go_router) | Declarative routing |

## <img src="https://api.iconify.design/lucide/git-pull-request.svg?color=%2302569B" width="24" align="top" alt="" /> Contributing

Contributions are welcome. Fork the repo, create a branch, and open a pull request.

<div align="center">

<img src="https://api.iconify.design/logos/flutter.svg" width="20" align="center" alt="" /> Built with Flutter by [Gemeda4927](https://github.com/Gemeda4927)

</div>
