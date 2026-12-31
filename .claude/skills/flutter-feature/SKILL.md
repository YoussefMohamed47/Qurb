---
name: flutter-feature
description: Flutter Clean Architecture reference and feature scaffolding for this app. Use when creating features, endpoints, cubits, or asking about architecture patterns, layer boundaries, data flow, DI, networking, or project structure. Triggers on "create feature", "new feature", "how does X work", "architecture", "scaffold".
allowed-tools: Read Write Edit Bash(find *) Bash(grep *)
---

# Flutter Clean Architecture — Reference & Scaffolding

All code is in `lib/features/<feature>/{data,domain,presentation}` and `lib/core/` (find it in
`docs/FEATURE_MAP.md`). Real names: `Failure` in `lib/core/error/failure.dart`, `ErrorHandler` in
`lib/core/network/error_handler.dart`, `BaseResponse<T>` in `lib/core/network/base_response_dto.dart`,
`executeUseCase` in `lib/core/usecase/execute_use_case.dart`, DI in `lib/core/di/di.dart`, routes in
`lib/core/routing/`.

Read a migrated feature before scaffolding (`lib/features/comments/` is a small one) and copy its
shape. Check `lib/core/` for shared code first.

## Layers

```
Presentation → Domain ← Data
```

Domain depends on nothing (zero Flutter imports). Presentation and Data depend on Domain, never on each other.

```
Page → Cubit → UseCase → Repository (interface) → RepositoryImpl → RemoteDataSource → Retrofit Api → Dio
         ↓                                                                                   ↓
       State  ←  Entity  ←  Mapper  ←  Response model (json_serializable)  ←  JSON
```

## Feature Directory Structure

```
lib/features/{feature}/
├── data/
│   ├── api/
│   │   ├── {feature}_api.dart            (@RestApi, generates .g.dart)
│   │   └── endpoints.dart                ({Feature}Endpoints, const strings)
│   ├── data_sources/
│   │   └── {name}_remote_data_source.dart   (abstract + Impl in one file)
│   ├── mappers/
│   │   └── {name}_mapper.dart            (Response → Entity)
│   ├── models/
│   │   └── responses/ (and requests/ if POST/PUT)
│   └── repositories/
│       └── {name}_repository_impl.dart
├── domain/
│   ├── entities/
│   ├── repositories/
│   │   └── {name}_repository.dart
│   └── usecases/
│       └── {action}_usecase.dart
└── presentation/
    ├── cubit/
    │   ├── {name}_cubit.dart
    │   └── {name}_state.dart             (@freezed)
    ├── pages/
    │   └── {name}_screen.dart
    └── widgets/
```

Code used in 2+ features goes in `lib/core/` (check there first).

---

## Layer Patterns

### Endpoints
```dart
class {Feature}Endpoints {
  const {Feature}Endpoints._();

  static const String getThing = 'services/app/Thing/GetThing';
}
```

### Api (Retrofit)
```dart
part '{feature}_api.g.dart';

@RestApi()
abstract class {Feature}Api {
  factory {Feature}Api(Dio dio, {String? baseUrl}) = _{Feature}Api;

  @GET({Feature}Endpoints.getThing)
  Future<BaseResponse<ThingResponse>> getThing({@Query('Id') required String id});
}
```
Responses use `json_serializable`. After adding/changing any `@RestApi`, `@JsonSerializable` or `@freezed` class run:
`dart run build_runner build --delete-conflicting-outputs`

### Remote data source (unwraps `BaseResponse`, throws `Failure`)
```dart
abstract class ThingRemoteDataSource {
  Future<Thing> getThing(String id);
}

class ThingRemoteDataSourceImpl implements ThingRemoteDataSource {
  ThingRemoteDataSourceImpl(this._api);
  final {Feature}Api _api;

  @override
  Future<Thing> getThing(String id) async {
    final response = await _api.getThing(id: id);
    if (response.success != true || response.result == null) {
      throw Failure(
        code: response.error?.code ?? response.statusCode,
        type: FailureType.server,
        message: response.error?.message,
        fallbackMessage: AppStrings.defaultError,
        technicalDetails: 'GetThing returned an unsuccessful response',
      );
    }
    return response.result!.toEntity(); // mapper
  }
}
```

### Repository interface (Domain) / implementation (Data)
```dart
abstract class ThingRepository {
  Future<Either<Failure, Thing>> getThing(String id);
}

class ThingRepositoryImpl implements ThingRepository {
  ThingRepositoryImpl(this._dataSource);
  final ThingRemoteDataSource _dataSource;

  @override
  Future<Either<Failure, Thing>> getThing(String id) async {
    try {
      return Right(await _dataSource.getThing(id));
    } catch (error) {
      return Left(FailureMapper.map(error)); // core/network/failure_mapper.dart
    }
  }
}
```
`Either` comes from `dartz`; `Failure` from `core/network/failure.dart`. Exceptions are caught here, at the data boundary, nowhere else.

### Use case
```dart
class GetThingUseCase {
  GetThingUseCase(this._repository);
  final ThingRepository _repository;

  Future<Either<Failure, Thing>> execute(String id) => _repository.getThing(id);
}
```

### State (`@freezed`) and Cubit
```dart
part '{name}_state.freezed.dart';

@freezed
abstract class {Name}State with _${Name}State {
  const factory {Name}State({
    @Default(false) bool isLoading,
    Thing? thing,
    Failure? failure,
  }) = _{Name}State;
}

class {Name}Cubit extends Cubit<{Name}State> {
  {Name}Cubit(this._getThing) : super(const {Name}State());
  final GetThingUseCase _getThing;

  Future<void> load(String id) async {
    emit(state.copyWith(isLoading: true, failure: null));
    final result = await _getThing.execute(id);
    result.fold(
      (failure) => emit(state.copyWith(isLoading: false, failure: failure)),
      (thing) => emit(state.copyWith(isLoading: false, thing: thing)),
    );
  }
}
```
Cubits depend only on use cases. Presentation maps `Failure` to a user-facing message (never show `technicalDetails`).

### Page
`BlocBuilder`/`BlocSelector` on the smallest widget that needs the state; handle loading, error, empty and data explicitly. Controllers/focus nodes live in `State` (`initState`/`dispose`), never in `build()`.

### DI (`lib/core/di/di.dart`, `instance` is the GetIt)
```dart
instance.registerLazySingleton<{Feature}Api>(() => {Feature}Api(instance<Dio>()));
instance.registerLazySingleton<ThingRemoteDataSource>(() => ThingRemoteDataSourceImpl(instance()));
instance.registerLazySingleton<ThingRepository>(() => ThingRepositoryImpl(instance()));
instance.registerLazySingleton(() => GetThingUseCase(instance()));
instance.registerLazySingleton<{Name}Cubit>(() => {Name}Cubit(instance()));
```
**Cubits are lazy singletons in this app** (decided in the refactor plan: actions are triggered from
other places, and logout resets everything via DI rebuild + `Phoenix.rebirth`). Follow the existing
registration order in `di.dart`. Provide the cubit with `BlocProvider.value` — never
`BlocProvider(create:)` around a singleton (it creates a second instance or closes the singleton).
Widgets read it with `context.read` / `BlocSelector`; `get_it` is used only outside the widget tree.

### Routes
1. Add the path constant to `lib/core/routing/routes.dart`:
```dart
static const String thingDetails = '/thing-details';
```
2. Add a `case` to the router (`app_router.dart`). The router provides the singleton and triggers
   the first load:
```dart
case Routes.thingDetails:
  final thingId = settings.arguments as String;

  return MaterialPageRoute(
    settings: settings,
    builder: (_) => BlocProvider<ThingDetailsCubit>.value(
      value: instance<ThingDetailsCubit>()..load(thingId),
      child: ThingDetailsScreen(thingId: thingId),
    ),
  );
```
   Match the route class the existing router uses.
3. Navigate with `Navigator.pushNamed(context, Routes.thingDetails, arguments: id)`.

### Tests
Domain and data logic need tests (`test/features/{feature}/...`, mirroring `lib/`). Mocks use `mockito` `@GenerateMocks` (generated `*.mocks.dart`); cubit tests use `bloc_test`.

---

## Layer Rules

1. Cubits depend only on use cases — never repositories or data sources
2. Domain has zero `package:flutter` imports
3. Entities never depend on response models or JSON
4. Repositories catch exceptions at the boundary and map them with `FailureMapper`
5. Use cases are single-purpose — one public method per class
6. Use cases and repositories return `Either<Failure, T>`

## Scaffolding Checklist

- [ ] Endpoint constants in the feature's `endpoints.dart`
- [ ] Api + response models, `build_runner` run
- [ ] Mapper converts responses to entities
- [ ] Repository impl catches and maps to `Failure`
- [ ] Cubit depends only on use cases; state is `@freezed`
- [ ] Loading, error, empty and data states handled in the page
- [ ] DI registered in `core/di/di.dart` (lazy singletons, cubit included; provided via `BlocProvider.value`)
- [ ] Refactor of an existing feature: behavior unchanged except listed Approved Fixes (plan §4); characterization tests pass before and after
- [ ] Route added
- [ ] Tests for use case, repository and cubit
