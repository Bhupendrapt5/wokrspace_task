# Team Workspace

A Flutter task management application built for authenticated teams to create, view, edit, and track project tasks — with offline support and real-time UI updates.

---

## Features

- Firebase email/password authentication with session persistence
- Paginated task dashboard with infinite scroll, pull-to-refresh, and retry
- Task detail view with optimistic status toggling (complete / reopen)
- Create and edit tasks (title, description, priority, due date, status)
- Search by title and filter by status and priority — combined
- Offline fallback: last-loaded task list served from Hive on cold start

---

## Requirements

- Flutter `>=3.x` (latest stable)
- Dart `>=3.12.0`
- Firebase project with Authentication enabled (Email/Password)
- FlutterFire CLI (`dart pub global activate flutterfire_cli`)

---

## Firebase Setup

1. Create a project at [console.firebase.google.com](https://console.firebase.google.com)
2. Enable **Authentication → Email/Password** sign-in method
3. In the project root, run:

```bash
flutterfire configure
```

This generates `lib/firebase_options.dart` and places `google-services.json` (Android) and `GoogleService-Info.plist` (iOS) in the correct platform folders.

> **Do not commit** `google-services.json`, `GoogleService-Info.plist`, or `lib/firebase_options.dart` — these contain project credentials.

---

## Getting Started

### 1. Install dependencies

```bash
flutter pub get
# or
make get
```

### 2. Run code generation

The project uses `freezed`, `json_serializable`, and `injectable` — all require build_runner.

```bash
make gen-clean
```

This wipes any stale generated files and rebuilds from scratch. Run this after every pull or when generated files are out of sync.

For active development, use watch mode instead:

```bash
make gen-watch
```

### 3. Set up environment config

The project uses Flutter flavors via `--dart-define-from-file`. Copy the example file and fill in your values:

```bash
cp .env.example.json .env.dev.json
cp .env.example.json .env.prod.json
```

`.env.example.json` shows the required keys:

```json
{
  "FLAVOR": "dev",
  "APP_NAME": "Workspace Dev",
  "BASE_URL": "https://dev-api.workspace.app"
}
```

> `.env.dev.json` and `.env.prod.json` are gitignored — never commit them.

### 4. Run the app

```bash
# dev flavor
make run-dev

# prod flavor
make run-prod

# or directly
flutter run --dart-define-from-file=.env.dev.json
```

---

## Flutter Flavors

Config is resolved at **compile time** via `--dart-define-from-file`. No runtime file loading, no extra packages.

`AppConfig` (`lib/core/config/app_config.dart`) exposes three constants:

| Key | Dev default | Prod default |
|---|---|---|
| `FLAVOR` | `dev` | `prod` |
| `APP_NAME` | `Workspace Dev` | `Team Workspace` |
| `BASE_URL` | `https://dev-api.workspace.app` | `https://api.workspace.app` |

These values are used by:
- `AppConstants.baseUrl` → `DioClient` base URL
- `MaterialApp.title` → app name in the task switcher
- `debugShowCheckedModeBanner` → shown in dev, hidden in prod

---

## Available Make Commands

| Command | Description |
|---|---|
| `make get` | `flutter pub get` |
| `make gen` | Run build_runner once |
| `make gen-watch` | Run build_runner in watch mode |
| `make gen-clean` | Wipe stale generated files, then rebuild |
| `make analyze` | `flutter analyze` |
| `make test` | `flutter test` |
| `make format` | `dart format lib test` |
| `make clean` | `flutter clean` |
| `make run` | `flutter run` (no flavor) |
| `make run-dev` | Run with dev flavor |
| `make run-prod` | Run with prod flavor |
| `make build-dev` | Build debug APK with dev flavor |
| `make build-prod` | Build release APK with prod flavor |
| `make ci` | `get → analyze → test` (mirrors CI pipeline) |

---

## Architecture

The project follows **Clean Architecture** with a **feature-first** folder structure.

```
lib/
├── core/
│   ├── di/           # GetIt + Injectable setup
│   ├── network/      # Dio client and interceptors
│   ├── router/       # GoRouter with auth-aware redirects
│   ├── result/       # Result<T> / Failure types (Freezed)
│   └── usecase/      # Base UseCase contract
│
└── features/
    ├── auth/
    │   ├── data/         # FirebaseAuthDatasource, AuthRepositoryImpl
    │   ├── domain/       # AuthRepository, Login / SignUp / Logout / GetAuthState usecases
    │   └── presentation/ # AuthBloc, LoginForm, SignupForm, SplashPage
    │
    └── task/
        ├── data/
        │   ├── datasources/  # DioTaskRemoteDataSource, LocalJsonDataSource, HiveTaskLocalDataSource
        │   ├── models/       # TaskModel (Freezed + json_serializable)
        │   └── repositories/ # TaskRepositoryImpl
        ├── domain/
        │   ├── entities/     # Task (Freezed)
        │   ├── repositories/ # TaskRepository (abstract)
        │   └── usecases/     # GetTasks, GetTaskById, CreateTask, UpdateTask, ToggleTaskStatus
        └── presentation/
            ├── bloc/         # TaskListBloc, TaskDetailBloc, TaskFormBloc
            ├── pages/        # DashboardPage, TaskDetailPage, TaskFormPage
            └── widgets/      # TaskCard, PriorityChip, StatusChip
```

Each layer depends only inward: presentation → domain ← data. BLoCs call usecases, usecases call the repository interface, the repository delegates to data sources.

---

## Packages Used

| Package | Purpose |
|---|---|
| `flutter_bloc` | State management |
| `freezed` + `freezed_annotation` | Immutable value types for entities, states, and events |
| `json_serializable` + `json_annotation` | JSON serialization for data models |
| `injectable` + `get_it` | Dependency injection with code generation |
| `firebase_core` + `firebase_auth` | Firebase Authentication |
| `dio` | HTTP client for REST API calls |
| `hive` + `hive_flutter` | Local offline cache |
| `go_router` | Declarative routing with auth-aware redirects |
| `path_provider` | Required by Hive for device storage path |
| `intl` | Date formatting |
| `bloc_test` | BLoC unit testing utilities |
| `mocktail` | Mock generation for tests |

---

## CI/CD

The project uses **GitHub Actions** with two jobs defined in `.github/workflows/main.yml`.

### Pipeline

```
push / PR to main
       │
       ▼
┌─────────────────────┐
│   analyze + test    │  format check → codegen → analyze → test
└─────────────────────┘

manual workflow_dispatch
       │
       ▼
┌─────────────────────┐
│   build android     │  inject google-services.json → codegen → build APK
└─────────────────────┘
```

**Job 1 — Analyze and Test** *(runs on every push and PR to `main`)*
- Installs dependencies and runs code generation (`build_runner`)
- Enforces formatting — a non-formatted file fails the build
- Runs `flutter analyze` and the full test suite

**Job 2 — Build Android APK** *(manual trigger only — Actions → Run workflow)*
- Only runs when manually dispatched via `workflow_dispatch`, not on every push
- Injects `google-services.json` from the `GOOGLE_SERVICES_JSON` repository secret (base64-encoded)
- Falls back to a mock `google-services.json` if the secret is not set, so the build still succeeds in forks
- Builds a debug APK to verify the project compiles end-to-end

### Setting up the secret

To enable real Firebase credentials in CI:

1. Base64-encode your `google-services.json`:
   ```bash
   base64 -i android/app/google-services.json
   ```
2. Add the output as a repository secret named `GOOGLE_SERVICES_JSON` in **Settings → Secrets and variables → Actions**

---

## Why Freezed + Hive instead of Equatable alone

### Freezed over Equatable

`Equatable` requires manually listing every field in `props` — a silent bug waiting to happen when a field is added and `props` is not updated. `Freezed` generates `==`, `hashCode`, `copyWith`, and `toString` at the class level from the constructor definition, so there is nothing to keep in sync by hand.

For BLoC states and events specifically, Freezed's `union` types (`@freezed` with multiple constructors) let you model `TaskListState` as a proper sealed type — `loading | loaded | error` — rather than a single class with nullable fields. The BLoC `when` / `maybeWhen` calls are exhaustive, so the compiler catches unhandled states.

The `json_serializable` integration is also first-class: one annotation generates both the immutable class and the `fromJson` / `toJson` methods, which Equatable cannot do.

### Hive for offline cache

Hive is a pure-Dart key-value store with no native dependencies and no generated TypeAdapters required when storing JSON strings — which keeps setup minimal. For this use case (caching a flat task list between sessions), it is simpler and lighter than SQLite (via `sqflite` or `drift`), which would introduce a schema, migrations, and query boilerplate for what is effectively a single read/write operation.

Hive's box model maps directly to the access pattern here: open once, write the serialized list on every successful remote fetch, read it on cold start if the network is unavailable.

---

## Assumptions

- The REST API follows standard pagination with `page` and `pageSize` query parameters. When no live API is available, the app falls back to a bundled `assets/mock/tasks.json` file served by `LocalJsonTaskRemoteDataSourceImpl`.
- Assigned user on a task is mock data; there is no user-lookup endpoint.
- Session persistence is handled entirely by Firebase — no additional local token storage is implemented.
- Offline support covers the read path only (cold-start fallback). Writes (create, edit, status toggle) require connectivity; the bonus sync queue is not implemented.
